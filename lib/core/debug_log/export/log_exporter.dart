import 'dart:convert';

import '../../export/file_export_service.dart';
import '../../result/result.dart';
import '../format/log_format.dart';
import '../model/debug_log_entry.dart';
import '../shake/debug_tools_channel.dart';

/// Ghi log ra tệp `applogs_yyyyMMdd_HHmmss.txt` (nội dung Markdown) rồi mở bảng chia sẻ của điện thoại.
class LogExporter {
  const LogExporter({
    required this.flavorName,
    this.channel = const DebugToolsChannel(),
    this.files = const FileExportService(),
  });

  final String flavorName;
  final DebugToolsChannel channel;
  final FileExportService files;

  /// `false` khi không mở được bảng chia sẻ.
  Future<bool> share(List<DebugLogEntry> entries, {DateTime? now}) async {
    final exportedAt = now ?? DateTime.now();
    final device = await channel.deviceInfo();
    final text = LogFormat.exportMarkdown(
      entries: entries,
      header: {
        'App': 'Travel Connect',
        'Version': device.appVersion,
        'Flavor': flavorName,
        'OS': device.osVersion,
        'Device': device.model,
      },
      exportedAt: exportedAt,
    );
    final result = await files.share(LogFormat.exportFileName(exportedAt), utf8.encode(text), 'text/plain');
    return result is Ok;
  }
}
