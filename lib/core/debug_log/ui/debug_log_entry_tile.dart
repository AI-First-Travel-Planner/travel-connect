import 'package:travel_connect/core/design_system/tokens/app_dimens.dart';
import 'package:flutter/material.dart';
import 'package:travel_connect/core/debug_log/format/log_format.dart';
import 'package:travel_connect/core/debug_log/model/debug_log_entry.dart';
import 'package:travel_connect/core/debug_log/ui/debug_log_style.dart';

/// Một entry = một section **rút gọn** trong list; ấn vào mở màn chi tiết
///.
///
/// Chỉ vạch màu mức + dòng giờ/method/status/duration + path (tối đa 2 dòng)
/// — KHÔNG dựng body, nên list 500+ entry vẫn mượt.
class DebugLogEntryTile extends StatelessWidget {
  /// Tạo tile.
  const DebugLogEntryTile({
    required this.entry,
    required this.onTap,
    super.key,
  });

  /// Entry.
  final DebugLogEntry entry;

  /// Ấn vào ⇒ mở màn chi tiết.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final mono = DebugLogStyle.mono(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          left: BorderSide(
            color: DebugLogStyle.level(cs, entry.level),
            width: AppSpace.s1,
          ),
          bottom: BorderSide(color: cs.outlineVariant, width: 0.5),
        ),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.s2),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _meta(entry),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: mono.copyWith(color: cs.outline),
                    ),
                    Text(
                      _headline(entry),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: mono,
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: cs.outline),
            ],
          ),
        ),
      ),
    );
  }

  /// `10:22:31.120  GET  200  142ms` · `10:22:31.120  ERROR  FormatException`.
  static String _meta(DebugLogEntry e) {
    final time = LogFormat.time(e.timestamp);
    final n = e.network;
    if (n != null) {
      final status = n.isPending
          ? '…'
          : (n.statusCode?.toString() ?? n.errorType ?? '-');
      final duration = n.durationMs == null ? '' : '  ${n.durationMs}ms';
      return '$time  ${n.method}  $status$duration';
    }
    final kind = e.errorType ?? e.tag ?? e.category.name;
    return '$time  ${e.level.name.toUpperCase()}  $kind';
  }

  static String _headline(DebugLogEntry e) {
    final n = e.network;
    return n == null ? e.title : LogFormat.pathOf(n.url);
  }
}
