/// Đưa tệp ra khỏi app: lưu vào nơi người dùng chọn, mở bảng chia sẻ. Tệp duy nhất import `share_plus`,
/// `path_provider` và gọi kênh `vn.travelconnect.app/files` (rule 03 luật 4). Không log tên tệp, đường dẫn.
library;

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../result/failure.dart';
import '../result/result.dart';

final fileExportServiceProvider = Provider<FileExportService>((_) => const FileExportService());

/// Gửi một đoạn chữ (link chia sẻ chuyến RD-14, mã mời RD-13) qua bảng chia sẻ của điện thoại.
/// Dùng chung với TASK-037; test thay [textShareServiceProvider] bằng bản giả.
abstract class TextShareService {
  /// `Ok` nghĩa là bảng đã mở, không phải chữ đã được gửi. Lỗi plugin trả `Err`, không throw.
  Future<Result<void>> shareText(String text, {String? subject});
}

class DeviceTextShareService implements TextShareService {
  const DeviceTextShareService();

  @override
  Future<Result<void>> shareText(String text, {String? subject}) async {
    try {
      await SharePlus.instance.share(ShareParams(text: text, subject: subject));
      return const Ok(null);
    } on Exception {
      return const Err(UnsupportedFailure());
    }
  }
}

final textShareServiceProvider = Provider<TextShareService>((_) => const DeviceTextShareService());

sealed class SaveOutcome {
  const SaveOutcome();
}

/// Đã ghi xong; [fileName] là tên thật, hệ thống có thể thêm số khi trùng.
final class Saved extends SaveOutcome {
  const Saved(this.fileName);

  final String fileName;
}

/// Người dùng thoát hộp thoại lưu.
final class SaveCancelled extends SaveOutcome {
  const SaveCancelled();
}

final class SaveFailed extends SaveOutcome {
  const SaveFailed();
}

class FileExportService {
  const FileExportService();

  static const _channel = MethodChannel('vn.travelconnect.app/files');

  /// Mở hộp thoại lưu của hệ thống rồi ghi [bytes] vào nơi được chọn.
  Future<SaveOutcome> save(String fileName, Uint8List bytes, String mimeType) async {
    try {
      final saved = await _channel.invokeMethod<String>('save', {
        'fileName': fileName,
        'bytes': bytes,
        'mimeType': mimeType,
      });
      return saved == null ? const SaveCancelled() : Saved(saved);
    } on PlatformException {
      return const SaveFailed();
    } on MissingPluginException {
      return const SaveFailed();
    }
  }

  /// Chia sẻ một tệp đã có trên máy theo đường dẫn, không đọc cả tệp vào bộ nhớ (video của RD-15, TASK-044).
  Future<Result<void>> shareFile(String path, String mimeType) async {
    try {
      await SharePlus.instance.share(ShareParams(files: [XFile(path, mimeType: mimeType)]));
      return const Ok(null);
    } on Exception {
      return const Err(UnsupportedFailure());
    }
  }

  /// Mở bảng chia sẻ của điện thoại. `Ok` nghĩa là bảng đã mở, không phải tệp đã được gửi.
  Future<Result<void>> share(String fileName, Uint8List bytes, String mimeType) async {
    try {
      final folder = Directory('${(await getTemporaryDirectory()).path}/exports');
      // Dọn tệp của lần trước ở đây, không dọn khi bảng vừa đóng: ứng dụng nhận có thể còn đang đọc.
      if (folder.existsSync()) await folder.delete(recursive: true);
      await folder.create(recursive: true);
      final file = File('${folder.path}/$fileName');
      await file.writeAsBytes(bytes, flush: true);
      await SharePlus.instance.share(ShareParams(files: [XFile(file.path, mimeType: mimeType)]));
      return const Ok(null);
    } on Exception {
      return const Err(UnsupportedFailure());
    }
  }
}
