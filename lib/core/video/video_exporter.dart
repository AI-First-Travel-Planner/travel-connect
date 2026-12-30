/// Ghép khung hình thành MP4 trên máy và lưu vào Thư viện ảnh (TASK-044, ADR-AP-05). Tệp duy nhất gọi kênh
/// `vn.travelconnect.app/video`; phía Android ở `VideoExportBridge.kt`. Không log tên tệp, đường dẫn.
library;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../result/failure.dart';
import '../result/result.dart';

final videoExporterProvider = Provider<VideoExporter>((_) => const VideoExporter());

class VideoExporter {
  const VideoExporter();

  static const _channel = MethodChannel('vn.travelconnect.app/video');

  /// Lưu được ngay, không phải hỏi quyền. Chỉ Android 8, 9 mới có lúc trả `false`.
  Future<bool> canSave() => _ask('canSave');

  /// Mở hộp quyền của hệ thống. Chỉ gọi sau khi đã giải thích vì sao cần (rule 04).
  Future<bool> requestSavePermission() => _ask('requestSavePermission');

  Future<bool> _ask(String method) async =>
      switch (await _call<bool>(method)) {
        Ok(:final value) => value ?? false,
        Err() => false,
      };

  /// Mở lượt mới; tệp tạm của lượt trước bị xoá.
  Future<Result<void>> start({required int width, required int height, required int fps}) =>
      _call<void>('start', {'width': width, 'height': height, 'fps': fps});

  /// [rgba] đủ `width × height × 4` byte, từng hàng từ trên xuống.
  Future<Result<void>> addFrame(Uint8List rgba) => _call<void>('addFrame', rgba);

  /// Đóng tệp, lưu vào Thư viện ảnh. Trả đường dẫn bản tạm mang tên [fileName] để chia sẻ; bản tạm còn tới [cancel]
  /// hoặc lượt sau.
  Future<Result<String>> finish(String fileName) async => switch (await _call<String>('finish', fileName)) {
    Ok(value: final path?) => Ok(path),
    Ok() => const Err(UnsupportedFailure()),
    Err(:final failure) => Err(failure),
  };

  /// Dừng lượt đang dở nếu có và xoá tệp tạm. Video đã lưu trong Thư viện ảnh không bị đụng tới.
  Future<void> cancel() => _call<void>('cancel');

  Future<Result<T?>> _call<T>(String method, [Object? arguments]) async {
    try {
      return Ok(await _channel.invokeMethod<T>(method, arguments));
    } on PlatformException {
      return const Err(UnsupportedFailure());
    } on MissingPluginException {
      return const Err(UnsupportedFailure());
    }
  }
}
