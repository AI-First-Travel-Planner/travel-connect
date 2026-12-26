import 'package:travel_connect/core/design_system/tokens/app_dimens.dart';
import 'package:flutter/material.dart';
import 'package:travel_connect/core/debug_log/format/log_format.dart';
import 'package:travel_connect/core/debug_log/logger/debug_logger.dart';
import 'package:travel_connect/core/debug_log/model/debug_log_entry.dart';
import 'package:travel_connect/core/debug_log/ui/debug_log_style.dart';
import 'package:travel_connect/core/debug_log/ui/debug_log_widgets.dart';

/// Màn chi tiết một mục.
///
/// Chia section gập/mở: overview · header request/response · body (JSON thụt
/// 2 cách, tô màu) · message · stack trace (đơn cách, cuộn ngang). Copy từng
/// section, copy cả entry (Markdown) và copy cURL.
///
/// Nghe [logger] theo [entryId]: request đang chờ mà response về lúc màn đang
/// mở thì màn tự cập nhật; entry bị đè/xoá thì báo thay vì crash.
class DebugLogDetailScreen extends StatelessWidget {
  /// Tạo màn.
  const DebugLogDetailScreen({
    required this.logger,
    required this.entryId,
    super.key,
  });

  /// Nguồn log.
  final DebugLogger logger;

  /// Id entry.
  final int entryId;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: logger,
    builder: (context, _) {
      final entry = _find();
      return Scaffold(
        appBar: AppBar(
          title: Text(
            entry == null ? DebugLogStrings.evicted : LogFormat.summary(entry),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        body: entry == null
            ? const Center(child: Text(DebugLogStrings.evicted))
            : _EntryDetails(entry: entry),
      );
    },
  );

  DebugLogEntry? _find() {
    for (final e in logger.entries) {
      if (e.id == entryId) return e;
    }
    return null;
  }
}

class _EntryDetails extends StatelessWidget {
  const _EntryDetails({required this.entry});

  final DebugLogEntry entry;

  @override
  Widget build(BuildContext context) {
    final n = entry.network;
    return ListView(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.s2),
          child: Wrap(
            spacing: AppSpace.s2,
            children: [
              TextButton.icon(
                icon: const Icon(Icons.copy_all),
                label: const Text(DebugLogStrings.copyAll),
                onPressed: () =>
                    copyToClipboard(context, LogFormat.entryMarkdown(entry)),
              ),
              if (n != null)
                TextButton.icon(
                  icon: const Icon(Icons.terminal),
                  label: const Text(DebugLogStrings.copyCurl),
                  onPressed: () => copyToClipboard(context, LogFormat.curl(n)),
                ),
            ],
          ),
        ),
        ...switch (n) {
          final NetworkDetail n => _networkSections(n),
          null => _plainSections(),
        },
      ],
    );
  }

  List<Widget> _networkSections(NetworkDetail n) {
    final overview = <String, String>{
      'Lúc': LogFormat.timestamp(entry.timestamp),
      'Phương thức': n.method,
      'Địa chỉ': n.url,
      'Trạng thái': n.isPending ? DebugLogStrings.pending : '${n.statusCode ?? '-'}',
      if (n.durationMs != null) 'Thời gian': '${n.durationMs} ms',
      if (n.errorType != null) 'Lỗi': n.errorType ?? '',
      if (n.errorMessage != null) 'Chi tiết': n.errorMessage ?? '',
    };
    return [
      CollapsibleSection(
        title: DebugLogStrings.overview,
        copyText: overview.entries
            .map((e) => '${e.key}: ${e.value}')
            .join('\n'),
        child: KeyValueTable(overview),
      ),
      if (n.requestHeaders.isNotEmpty)
        CollapsibleSection(
          title: DebugLogStrings.requestHeaders,
          copyText: LogFormat.headers(n.requestHeaders),
          initiallyExpanded: false,
          child: KeyValueTable(n.requestHeaders),
        ),
      if (n.requestBody case final String body)
        _bodySection(DebugLogStrings.requestBody, body),
      if (n.responseHeaders.isNotEmpty)
        CollapsibleSection(
          title: DebugLogStrings.responseHeaders,
          copyText: LogFormat.headers(n.responseHeaders),
          initiallyExpanded: false,
          child: KeyValueTable(n.responseHeaders),
        ),
      if (n.responseBody case final String body)
        _bodySection(DebugLogStrings.responseBody, body),
    ];
  }

  Widget _bodySection(String title, String body) => CollapsibleSection(
    title: title,
    copyText: body,
    child: PayloadBlock(body, selectable: true),
  );

  List<Widget> _plainSections() => [
    CollapsibleSection(
      title: DebugLogStrings.overview,
      child: KeyValueTable({
        'Lúc': LogFormat.timestamp(entry.timestamp),
        'Mức': entry.level.name,
        'Nguồn': entry.category.name,
        if (entry.tag case final String tag) 'Nhãn': tag,
        if (entry.errorType case final String type) 'Kiểu': type,
      }),
    ),
    CollapsibleSection(
      title: DebugLogStrings.message,
      copyText: entry.detail,
      child: PayloadBlock(entry.detail, selectable: true),
    ),
    if (entry.stackTrace case final String stack)
      CollapsibleSection(
        title: DebugLogStrings.stackTrace,
        copyText: stack,
        child: CodeBlock(stack),
      ),
  ];
}
