import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Trần của kho ảnh, tính trên byte đã làm sạch (`media-api.md` §1.3).
const maxUploadBytes = 10485760;

/// Cạnh dài tối đa, bằng mức kho thu nhỏ (§1.3).
const _maxEdge = 2048;

/// Chất lượng JPEG lần đầu, rồi lần thử lại khi còn quá [maxUploadBytes].
const _qualities = [85, 70];

enum ImageSanitizeError {
  /// Nén lại hai lần vẫn quá [maxUploadBytes].
  tooLarge,

  /// Máy không đọc được tệp (vd HEIC trên Android 8).
  unsupported,

  /// Byte ra vẫn còn khối `APP1`.
  metadataNotRemoved,
}

sealed class ImageSanitizeOutcome {
  const ImageSanitizeOutcome();
}

/// JPEG không còn EXIF, XMP, sẵn sàng tải.
final class SanitizedImage extends ImageSanitizeOutcome {
  const SanitizedImage(this.bytes);

  final Uint8List bytes;

  String get contentType => 'image/jpeg';
  int get sizeBytes => bytes.length;
}

final class ImageNotSanitized extends ImageSanitizeOutcome {
  const ImageNotSanitized(this.error);

  final ImageSanitizeError error;
}

/// Bỏ EXIF, GPS và thu nhỏ ảnh ngay trên máy, trước khi có lời gọi mạng nào (CQ-M02). Không ném lỗi.
abstract interface class ImageSanitizer {
  Future<ImageSanitizeOutcome> sanitize(String path);

  /// Nén ảnh app vừa vẽ ra thành JPEG sẵn sàng tải, cùng trần cỡ và bước kiểm như [sanitize] (TASK-194).
  Future<ImageSanitizeOutcome> encode(Uint8List image);
}

final imageSanitizerProvider = Provider<ImageSanitizer>(
  (ref) => throw UnimplementedError('Gắn ImageSanitizer ở data_overrides.dart'),
);

typedef CompressFile =
    Future<Uint8List?> Function(String path, {required int minWidth, required int minHeight, required int quality});
typedef CompressBytes =
    Future<Uint8List> Function(Uint8List bytes, {required int minWidth, required int minHeight, required int quality});

/// Mã hoá lại bằng bộ giải mã của Android. File duy nhất import `flutter_image_compress`.
class DeviceImageSanitizer implements ImageSanitizer {
  const DeviceImageSanitizer({this._compressFile = _nativeFile, this._compressBytes = _nativeBytes});

  final CompressFile _compressFile;
  final CompressBytes _compressBytes;

  @override
  Future<ImageSanitizeOutcome> sanitize(String path) =>
      _clean((quality) => _compressFile(path, minWidth: _maxEdge, minHeight: _maxEdge, quality: quality));

  @override
  Future<ImageSanitizeOutcome> encode(Uint8List image) =>
      _clean((quality) => _compressBytes(image, minWidth: _maxEdge, minHeight: _maxEdge, quality: quality));

  Future<ImageSanitizeOutcome> _clean(Future<Uint8List?> Function(int quality) compress) async {
    try {
      for (final quality in _qualities) {
        final first = await compress(quality);
        if (first == null) return const ImageNotSanitized(ImageSanitizeError.unsupported);
        var bytes = _withoutGainmap(first);
        var header = readJpegHeader(bytes);
        if (header == null) return const ImageNotSanitized(ImageSanitizeError.unsupported);

        // Package giữ cả hai cạnh ≥ mốc, nên ảnh không vuông còn cạnh dài quá trần sau lượt một.
        final target = secondPassMinimum(header.width, header.height);
        if (target != null) {
          bytes = _withoutGainmap(
            await _compressBytes(bytes, minWidth: target.width, minHeight: target.height, quality: quality),
          );
          header = readJpegHeader(bytes);
          if (header == null) return const ImageNotSanitized(ImageSanitizeError.unsupported);
        }

        if (header.hasApp1) return const ImageNotSanitized(ImageSanitizeError.metadataNotRemoved);
        if (bytes.length <= maxUploadBytes) return SanitizedImage(bytes);
      }
      return const ImageNotSanitized(ImageSanitizeError.tooLarge);
    } catch (_) {
      return const ImageNotSanitized(ImageSanitizeError.unsupported);
    }
  }

  static Future<Uint8List?> _nativeFile(
    String path, {
    required int minWidth,
    required int minHeight,
    required int quality,
  }) => FlutterImageCompress.compressWithFile(
    path,
    minWidth: minWidth,
    minHeight: minHeight,
    quality: quality,
    keepExif: false,
  );

  static Future<Uint8List> _nativeBytes(
    Uint8List bytes, {
    required int minWidth,
    required int minHeight,
    required int quality,
  }) => FlutterImageCompress.compressWithList(
    bytes,
    minWidth: minWidth,
    minHeight: minHeight,
    quality: quality,
    keepExif: false,
  );
}

/// Mốc nhỏ nhất cho lượt nén hai để cạnh dài còn 2.048; `null` khi ảnh đã đủ nhỏ.
/// Làm tròn xuống cả hai: làm tròn lên cạnh ngắn thì cạnh dài vượt trần.
({int width, int height})? secondPassMinimum(int width, int height) {
  final longest = max(width, height);
  if (longest <= _maxEdge) return null;
  return (width: width * _maxEdge ~/ longest, height: height * _maxEdge ~/ longest);
}

/// Đọc các khối JPEG đứng trước dữ liệu ảnh: kích thước ở `SOF`, và có khối `APP1` (EXIF hoặc XMP, cả hai đều mang được
/// GPS) hay không. `null` khi không phải JPEG hoặc bị cụt.
({bool hasApp1, int width, int height})? readJpegHeader(Uint8List bytes) {
  final parsed = _parseHeader(bytes);
  if (parsed == null) return null;
  ({int width, int height})? size;
  for (final s in parsed.segments) {
    // SOF0 đến SOF15, trừ C4 (DHT), C8 (JPG), CC (DAC).
    if (s.marker < 0xC0 || s.marker > 0xCF || const {0xC4, 0xC8, 0xCC}.contains(s.marker)) continue;
    if (s.end - s.start < 9) return null;
    size = (
      width: bytes[s.start + 7] << 8 | bytes[s.start + 8],
      height: bytes[s.start + 5] << 8 | bytes[s.start + 6],
    );
  }
  if (size == null) return null;
  return (hasApp1: parsed.segments.any((s) => s.marker == _app1), width: size.width, height: size.height);
}

const _app1 = 0xE1;
const _app2 = 0xE2;
const _sos = 0xDA;
const _eoi = 0xD9;

/// Một khối `FF marker length …`; [start] ở byte `FF`, [end] ngay sau khối.
typedef _Segment = ({int marker, int start, int end});

/// Các khối từ sau `SOI` tới trước `SOS`; `null` khi không phải JPEG hoặc bị cụt.
({List<_Segment> segments, int sos})? _parseHeader(Uint8List bytes) {
  if (bytes.length < 4 || bytes[0] != 0xFF || bytes[1] != 0xD8) return null;
  final segments = <_Segment>[];
  var i = 2;
  while (i + 3 < bytes.length) {
    if (bytes[i] != 0xFF) return null;
    final marker = bytes[i + 1];
    if (marker == 0xFF) {
      i++; // byte đệm
      continue;
    }
    if (marker == _sos) return (segments: segments, sos: i);
    final length = bytes[i + 2] << 8 | bytes[i + 3];
    final end = i + 2 + length;
    if (length < 2 || end > bytes.length) return null;
    segments.add((marker: marker, start: i, end: end));
    i = end;
  }
  return null;
}

/// Bỏ phần HDR mà Android 14 trở lên tự ghi khi nén lại ảnh Ultra HDR: XMP `hdrgm`, EXIF tối thiểu, chỉ mục `MPF` và
/// JPEG gainmap nối sau ảnh chính. Bộ nén vừa sinh các khối này nên không có GPS, nhưng để nguyên thì bước kiểm `APP1`
/// chặn mọi ảnh Ultra HDR. Chỉ cắt khi nhận ra gainmap; ảnh còn `APP1` vì lý do khác giữ nguyên để bước kiểm từ chối.
Uint8List _withoutGainmap(Uint8List bytes) {
  final parsed = _parseHeader(bytes);
  if (parsed == null) return bytes;
  String body(_Segment s) => String.fromCharCodes(bytes, s.start + 4, s.end);
  final isUltraHdr = parsed.segments.any((s) => s.marker == _app1 && body(s).contains('hdrgm'));
  final end = isUltraHdr ? _endOfImage(bytes, parsed.sos) : null;
  if (end == null) return bytes;

  final out = BytesBuilder(copy: false)..add(const [0xFF, 0xD8]);
  for (final s in parsed.segments) {
    final drop = s.marker == _app1 || (s.marker == _app2 && !body(s).startsWith('ICC_PROFILE'));
    if (!drop) out.add(Uint8List.sublistView(bytes, s.start, s.end));
  }
  return (out..add(Uint8List.sublistView(bytes, parsed.sos, end))).takeBytes();
}

/// Vị trí ngay sau `EOI` của ảnh có `SOS` ở [sos]; `null` khi bị cụt.
int? _endOfImage(Uint8List bytes, int sos) {
  var i = sos;
  while (i + 1 < bytes.length) {
    if (bytes[i] != 0xFF) {
      i++;
      continue;
    }
    final marker = bytes[i + 1];
    if (marker == _eoi) return i + 2;
    if (marker == 0xFF) {
      i++;
    } else if (marker == 0 || (marker >= 0xD0 && marker <= 0xD7)) {
      i += 2; // byte FF của dữ liệu ảnh, hoặc mốc RST
    } else {
      // Khối nằm giữa các lượt quét của ảnh progressive.
      if (i + 3 >= bytes.length) return null;
      i += 2 + (bytes[i + 2] << 8 | bytes[i + 3]);
    }
  }
  return null;
}
