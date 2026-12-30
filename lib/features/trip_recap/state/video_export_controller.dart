import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../../../core/video/video_exporter.dart';
import '../domain/video_export.dart';

/// Nơi cho khung hình. Bản thật ở presentation vì phải dựng widget; tầng này chỉ biết giao diện (rule 03 luật 1).
abstract interface class VideoFrameSource {
  /// Chờ mọi thứ sẵn sàng để dựng khung đầu.
  Future<Result<void>> prepare();

  /// Điểm ảnh RGBA của khung thứ [index]. Gọi tuần tự từ 0.
  Future<Result<Uint8List>> frame(int index);

  void dispose();
}

sealed class VideoExportState {
  const VideoExportState();
}

final class VideoIdle extends VideoExportState {
  const VideoIdle();
}

final class VideoMaking extends VideoExportState {
  const VideoMaking(this.percent, {this.saving = false});

  final int percent;

  /// Đã dựng xong mọi khung, đang lưu vào Thư viện ảnh: không huỷ được nữa.
  final bool saving;
}

/// Đã lưu vào Thư viện ảnh. [path] là bản tạm để chia sẻ, còn tới lúc rời màn.
final class VideoMade extends VideoExportState {
  const VideoMade({required this.fileName, required this.path});

  final String fileName;
  final String path;
}

enum VideoExportOutcome { made, cancelled, failed }

/// Lượt xuất video của RD-15. Rời màn thì provider bị bỏ, lượt đang dở dừng và tệp tạm bị xoá.
final videoExportControllerProvider = NotifierProvider.autoDispose<VideoExportController, VideoExportState>(
  VideoExportController.new,
);

class VideoExportController extends Notifier<VideoExportState> {
  late VideoExporter _exporter;

  /// Hoàn thành khi người dùng huỷ hoặc rời màn; `null` khi không có lượt nào.
  Completer<void>? _stop;
  bool _used = false;

  @override
  VideoExportState build() {
    final exporter = _exporter = ref.watch(videoExporterProvider);
    ref.onDispose(() {
      cancel();
      if (_used) unawaited(exporter.cancel());
    });
    return const VideoIdle();
  }

  void cancel() {
    final stop = _stop;
    if (stop != null && !stop.isCompleted) stop.complete();
  }

  /// Dựng xong mới trả về. Đang có lượt khác thì không làm gì.
  Future<VideoExportOutcome> make({
    required VideoSpec spec,
    required String fileName,
    required VideoFrameSource frames,
  }) async {
    if (_stop != null) {
      frames.dispose();
      return VideoExportOutcome.cancelled;
    }
    final stop = _stop = Completer<void>();
    _used = true;
    state = const VideoMaking(0);
    Result<String> result;
    try {
      result = await _run(spec, fileName, frames, stop);
    } catch (_) {
      // Vẽ khung có thể ném nhiều kiểu lỗi (hết bộ nhớ ảnh, GPU); người dùng chỉ cần biết là chưa tạo được.
      result = const Err(UnsupportedFailure());
    } finally {
      frames.dispose();
      _stop = null;
    }
    if (result case Ok(value: final path)) {
      if (ref.mounted) state = VideoMade(fileName: fileName, path: path);
      return VideoExportOutcome.made;
    }
    await _exporter.cancel();
    if (ref.mounted) state = const VideoIdle();
    return stop.isCompleted ? VideoExportOutcome.cancelled : VideoExportOutcome.failed;
  }

  Future<Result<String>> _run(VideoSpec spec, String fileName, VideoFrameSource frames, Completer<void> stop) async {
    const stopped = Err<Never>(UnsupportedFailure());
    // Chờ bản đồ có thể lâu: huỷ thì thôi chờ ngay.
    final ready = await Future.any([frames.prepare(), stop.future.then<Result<void>>((_) => stopped)]);
    if (ready case Err(:final failure)) return Err(failure);
    final started = await _exporter.start(width: spec.width, height: spec.height, fps: videoFps);
    if (started case Err(:final failure)) return Err(failure);

    final count = spec.frameCount;
    for (var i = 0; i < count; i++) {
      if (stop.isCompleted) return stopped;
      final frame = await frames.frame(i);
      if (stop.isCompleted) return stopped;
      switch (frame) {
        case Err(:final failure):
          return Err(failure);
        case Ok(value: final rgba):
          final added = await _exporter.addFrame(rgba);
          if (added case Err(:final failure)) return Err(failure);
      }
      if (!stop.isCompleted) _report((i + 1) * 100 ~/ count);
    }
    if (stop.isCompleted) return stopped;
    state = const VideoMaking(100, saving: true);
    return _exporter.finish(fileName);
  }

  /// Nhiều khung cùng một phần trăm: chỉ báo khi số đổi.
  void _report(int percent) {
    if (state case VideoMaking(percent: final shown) when shown != percent) state = VideoMaking(percent);
  }
}
