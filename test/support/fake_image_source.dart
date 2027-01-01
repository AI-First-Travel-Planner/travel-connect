import 'dart:async';
import 'dart:math';
import 'dart:typed_data';

import 'package:travel_connect/core/media/image_sanitizer.dart';
import 'package:travel_connect/core/media/image_source_client.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/media/domain/media_object.dart';
import 'package:travel_connect/core/shared/media/domain/media_repository.dart';
import 'package:travel_connect/features/checkin/data/photo_renderer.dart';
import 'package:travel_connect/features/checkin/domain/photo_look.dart';

/// Thư viện ảnh và máy ảnh giả của test (TASK-151): trả [outcome], đợi [gate] nếu có. Mặc định đã có quyền máy ảnh.
class FakeImageSource implements ImageSourceClient {
  FakeImageSource([this.outcome = const ImagePicked('/cache/anh.jpg')]);

  bool cameraGranted = true;
  Completer<void>? permissionGate;
  var permissionReads = 0;

  ImagePickOutcome outcome;
  Completer<void>? gate;
  final origins = <ImageOrigin>[];

  /// Kết quả [pickMany] (TASK-190): rỗng là đã đóng, `null` là không mở được.
  List<String>? many = const [];
  final limits = <int>[];

  @override
  Future<ImagePickOutcome> pick(ImageOrigin origin) async {
    origins.add(origin);
    await gate?.future;
    return outcome;
  }

  @override
  Future<List<String>?> pickMany({required int limit}) async {
    limits.add(limit);
    await gate?.future;
    return many;
  }

  @override
  Future<bool> hasCameraPermission() async {
    permissionReads++;
    await permissionGate?.future;
    return cameraGranted;
  }
}

/// Bước làm sạch giả: trả [outcome], đợi [gate] nếu có, ghi đường dẫn đã nhận.
class FakeImageSanitizer implements ImageSanitizer {
  FakeImageSanitizer(this.outcome);

  ImageSanitizeOutcome outcome;

  /// Kết quả riêng của từng đường dẫn; không có thì dùng [outcome].
  final outcomes = <String, ImageSanitizeOutcome>{};
  Completer<void>? gate;
  final paths = <String>[];

  @override
  Future<ImageSanitizeOutcome> sanitize(String path) async {
    paths.add(path);
    await gate?.future;
    return outcomes[path] ?? outcome;
  }

  /// Ảnh đã dựng, đưa vào để nén.
  final encoded = <Uint8List>[];

  @override
  Future<ImageSanitizeOutcome> encode(Uint8List image) async {
    encoded.add(image);
    return outcome;
  }
}

/// Bước dựng ảnh giả (TASK-194). Ảnh gốc [n] byte dựng xong có `100 × n + số thứ tự bộ lọc` byte, để nhận ra ở kho.
class FakePhotoRenderer implements PhotoRenderer {
  final calls = <({int source, PhotoLook look, PhotoCaption caption})>[];

  /// Kết quả của các lượt tới; hết thì dựng được.
  final outcomes = <ImageSanitizeOutcome>[];

  /// Lượt thứ mấy thì chờ.
  final gates = <int, Completer<void>>{};
  var _running = 0;
  var mostAtOnce = 0;

  @override
  Future<ImageSanitizeOutcome> render(
    Uint8List source, {
    required PhotoLook look,
    required PhotoCaption caption,
  }) async {
    calls.add((source: source.length, look: look, caption: caption));
    final outcome = outcomes.isEmpty
        ? SanitizedImage(Uint8List(100 * source.length + look.filter.index))
        : outcomes.removeAt(0);
    mostAtOnce = max(mostAtOnce, ++_running);
    await gates[calls.length]?.future;
    _running--;
    return outcome;
  }
}

/// Backend và kho ảnh giả cho nhiều ảnh cùng lúc (TASK-190): mỗi lần ký cấp `m1`, `m2`… Mặc định ảnh nào cũng `ready`.
class FakeMediaRepository implements MediaRepository {
  final signKeys = <String>[];
  final signs = <({MediaKind kind, int sizeBytes})>[];

  /// Cỡ các ảnh đã gửi lên kho, theo thứ tự bắt đầu gửi.
  final sent = <int>[];
  final fetches = <String>[];

  /// Trả lời của các lần ký tới; hết hoặc `null` thì cấp chữ ký.
  final signReplies = <Result<({MediaObject media, MediaUploadTicket ticket})>?>[];

  /// Theo cỡ ảnh: chờ khi gửi lên kho, và lỗi của kho (dùng một lần).
  final sendGates = <int, Completer<void>>{};
  final sendErrors = <int, MediaUploadError>{};

  /// Trả lời `complete` theo cỡ ảnh, dùng một lần.
  final completeReplies = <int, Result<MediaObject>>{};
  final _sizes = <String, int>{};

  static MediaObject media(String id, MediaStatus status, {RejectionReason? rejection, FailureReason? failure}) =>
      MediaObject(
        mediaId: id,
        kind: MediaKind.checkin,
        status: status,
        moderation: null,
        rejectionReason: rejection,
        failureReason: failure,
        width: null,
        height: null,
        url: null,
        thumbUrl: null,
      );

  @override
  Future<Result<({MediaObject media, MediaUploadTicket ticket})>> requestUpload({
    required MediaKind kind,
    required String contentType,
    required int sizeBytes,
    required String idempotencyKey,
  }) async {
    signKeys.add(idempotencyKey);
    signs.add((kind: kind, sizeBytes: sizeBytes));
    final reply = signReplies.isEmpty ? null : signReplies.removeAt(0);
    if (reply != null) return reply;
    final id = 'm${_sizes.length + 1}';
    _sizes[id] = sizeBytes;
    return Ok((
      media: media(id, MediaStatus.awaitingUpload),
      ticket: MediaUploadTicket(
        url: 'https://upload.test/$id',
        method: 'POST',
        fileField: 'file',
        fields: const {},
        expiresAt: DateTime.now().add(const Duration(minutes: 15)),
      ),
    ));
  }

  @override
  Future<MediaUploadError?> sendBytes(MediaUploadTicket ticket, Uint8List bytes) async {
    sent.add(bytes.length);
    await sendGates[bytes.length]?.future;
    return sendErrors.remove(bytes.length);
  }

  @override
  Future<Result<MediaObject>> complete(String mediaId, {required String idempotencyKey}) async =>
      completeReplies.remove(_sizes[mediaId]) ?? Ok(media(mediaId, MediaStatus.ready));

  @override
  Future<Result<MediaObject>> fetch(String mediaId) async {
    fetches.add(mediaId);
    return Ok(media(mediaId, MediaStatus.processing));
  }
}

const jpegExif = [0x45, 0x78, 0x69, 0x66, 0, 0]; // "Exif\0\0"
final jpegXmp = [...'http://ns.adobe.com/xap/1.0/'.codeUnits, 0];

/// JPEG tối thiểu: SOI, APP0, APP1 (nếu có), SOF0, SOS, [padding] byte dữ liệu, EOI. Chỉ đủ cho hàm quét khối.
Uint8List sampleJpeg({List<int>? app1, int width = 1600, int height = 1200, int padding = 0, int sof = 0xC0}) =>
    Uint8List.fromList([
      0xFF, 0xD8,
      ..._segment(0xE0, [...'JFIF'.codeUnits, 0, 1, 1, 0, 0, 1, 0, 1, 0, 0]),
      if (app1 != null) ..._segment(0xE1, app1),
      ..._segment(sof, [8, height >> 8, height & 0xFF, width >> 8, width & 0xFF, 1, 1, 0x11, 0]),
      ..._segment(0xDA, [1, 1, 0, 0, 0x3F, 0]),
      ...Uint8List(padding),
      0xFF, 0xD9,
    ]);

/// Ảnh Ultra HDR như Android 14 trở lên nén ra: ảnh chính có EXIF, XMP `hdrgm`, ICC, MPF, rồi một JPEG gainmap nối sau
/// `EOI`, có XMP riêng. [scan] là dữ liệu ảnh chính.
Uint8List sampleUltraHdrJpeg({List<int> scan = const [1, 2, 3], int width = 1600, int height = 1200}) {
  final plain = sampleJpeg(width: width, height: height);
  return Uint8List.fromList([
    0xFF, 0xD8,
    ..._segment(0xE1, jpegExif),
    ..._segment(0xE1, [...jpegXmp, ...'<x hdrgm:Version="1.0"/>'.codeUnits]),
    ..._segment(0xE2, [...'ICC_PROFILE'.codeUnits, 0, 1, 1]),
    ..._segment(0xE2, [...'MPF'.codeUnits, 0, 9, 9]),
    ...plain.sublist(2, plain.length - 2),
    ...scan,
    0xFF, 0xD9,
    ...sampleJpeg(app1: [...jpegXmp, ...'hdrgm'.codeUnits], width: 400, height: 300),
  ]);
}

List<int> _segment(int marker, List<int> body) =>
    [0xFF, marker, (body.length + 2) >> 8, (body.length + 2) & 0xFF, ...body];
