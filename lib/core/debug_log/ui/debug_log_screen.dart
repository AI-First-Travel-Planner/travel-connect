import 'package:travel_connect/core/design_system/tokens/app_dimens.dart';
import 'package:flutter/material.dart';
import 'package:travel_connect/core/debug_log/capture/screen_tracker.dart';
import 'package:travel_connect/core/debug_log/export/log_exporter.dart';
import 'package:travel_connect/core/debug_log/logger/debug_logger.dart';
import 'package:travel_connect/core/debug_log/model/debug_log_entry.dart';
import 'package:travel_connect/core/debug_log/ui/debug_log_detail_screen.dart';
import 'package:travel_connect/core/debug_log/ui/debug_log_entry_tile.dart';
import 'package:travel_connect/core/debug_log/ui/debug_log_style.dart';

/// Danh sách log, mới nhất trên cùng — mỗi entry một section rút gọn, ấn vào
/// mở màn chi tiết; mặc định chỉ hiện log của màn đang xem; lọc nguồn · mức · chữ, xoá, share.
class DebugLogScreen extends StatefulWidget {
  /// Tạo màn.
  const DebugLogScreen({
    required this.logger,
    required this.exporter,
    super.key,
  });

  /// Nguồn log.
  final DebugLogger logger;

  /// Ghi file + share.
  final LogExporter exporter;

  @override
  State<DebugLogScreen> createState() => _DebugLogScreenState();
}

class _DebugLogScreenState extends State<DebugLogScreen> {
  final TextEditingController _search = TextEditingController();
  DebugLogCategory? _category;
  DebugLogLevel _minLevel = DebugLogLevel.verbose;
  bool _wholeApp = false;

  @override
  void initState() {
    super.initState();
    widget.logger.addListener(_onLogChanged);
    _search.addListener(_onLogChanged);
  }

  @override
  void dispose() {
    widget.logger.removeListener(_onLogChanged);
    _search.dispose();
    super.dispose();
  }

  void _onLogChanged() => setState(() {});

  List<DebugLogEntry> _visible(List<DebugLogEntry> all) {
    final query = _search.text.trim().toLowerCase();
    return [
      for (final e in all)
        if ((_category == null || e.category == _category) &&
            e.level.index >= _minLevel.index &&
            (query.isEmpty || e.searchText.contains(query)))
          e,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final everything = widget.logger.entries;
    final screen = widget.logger.currentScreen;
    final all = _wholeApp ? everything : [for (final e in everything) if (e.screen == screen) e];
    final visible = _visible(all);
    return Scaffold(
      appBar: AppBar(
        title: Text(DebugLogStrings.title(visible.length, all.length)),
        actions: [
          PopupMenuButton<DebugLogLevel>(
            tooltip: DebugLogStrings.levelFilter,
            icon: const Icon(Icons.filter_list),
            initialValue: _minLevel,
            onSelected: (level) => setState(() => _minLevel = level),
            itemBuilder: (_) => [
              for (final level in DebugLogLevel.values)
                PopupMenuItem(
                  value: level,
                  child: Text(DebugLogStrings.minLevel(level)),
                ),
            ],
          ),
          _ShareButton(
            onShare: ({required everything}) => _share(everything ? widget.logger.entries : visible),
            filteredCount: visible.length,
            totalCount: everything.length,
          ),
          IconButton(
            tooltip: DebugLogStrings.clear,
            icon: const Icon(Icons.delete_sweep_outlined),
            onPressed: everything.isEmpty ? null : _confirmClear,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.s4,
              AppSpace.s2,
              AppSpace.s4,
              0,
            ),
            child: TextField(
              controller: _search,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: DebugLogStrings.search,
                isDense: true,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s2, AppSpace.s4, 0),
            child: SizedBox(
              width: double.infinity,
              child: SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(value: false, label: Text(DebugLogStrings.scopeScreen)),
                  ButtonSegment(value: true, label: Text(DebugLogStrings.scopeApp)),
                ],
                selected: {_wholeApp},
                onSelectionChanged: (value) => setState(() => _wholeApp = value.single),
              ),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpace.s4,
              vertical: AppSpace.s2,
            ),
            child: Row(
              children: [
                _chip(DebugLogStrings.chipAll(all.length), null),
                for (final c in DebugLogCategory.values)
                  _chip(
                    DebugLogStrings.chip(
                      c,
                      all.where((e) => e.category == c).length,
                    ),
                    c,
                  ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: visible.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpace.s4),
                      child: Text(
                        all.isEmpty && everything.isNotEmpty ? DebugLogStrings.emptyScreen : DebugLogStrings.empty,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                // builder: chỉ dựng dòng đang thấy — 500+ entry vẫn mượt; dòng
                // rút gọn không dựng body, body đầy đủ ở màn chi tiết.
                : ListView.builder(
                    itemCount: visible.length,
                    itemBuilder: (context, i) {
                      final entry = visible[i];
                      return DebugLogEntryTile(
                        key: ValueKey<int>(entry.id),
                        entry: entry,
                        onTap: () => _openDetail(entry.id),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _chip(String label, DebugLogCategory? category) => Padding(
    padding: const EdgeInsets.only(right: AppSpace.s2),
    child: ChoiceChip(
      label: Text(label),
      selected: _category == category,
      onSelected: (_) => setState(() => _category = category),
    ),
  );

  /// Đẩy màn chi tiết, giữ theme tối của màn debug (route mới không nằm dưới
  /// `Theme` bọc màn list).
  Future<void> _openDetail(int id) {
    final theme = Theme.of(context);
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        settings: const RouteSettings(name: '${ScreenTracker.logRoutePrefix}/detail'),
        builder: (_) => Theme(
          data: theme,
          child: DebugLogDetailScreen(logger: widget.logger, entryId: id),
        ),
      ),
    );
  }

  Future<void> _share(List<DebugLogEntry> entries) async {
    final messenger = ScaffoldMessenger.of(context);
    if (await widget.exporter.share(entries)) return;
    messenger.showSnackBar(const SnackBar(content: Text(DebugLogStrings.shareFailed)));
  }

  Future<void> _confirmClear() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: const Text(DebugLogStrings.clearConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(DebugLogStrings.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(DebugLogStrings.clear),
          ),
        ],
      ),
    );
    if (ok ?? false) widget.logger.clear();
  }
}

/// Nút share: menu "đang lọc" / "tất cả".
class _ShareButton extends StatelessWidget {
  const _ShareButton({
    required this.onShare,
    required this.filteredCount,
    required this.totalCount,
  });

  final void Function({required bool everything}) onShare;
  final int filteredCount;
  final int totalCount;

  @override
  Widget build(BuildContext context) => PopupMenuButton<bool>(
    tooltip: DebugLogStrings.export,
    icon: const Icon(Icons.share),
    enabled: totalCount > 0,
    onSelected: (everything) => onShare(everything: everything),
    itemBuilder: (_) => [
      PopupMenuItem(
        value: false,
        enabled: filteredCount > 0,
        child: Text(DebugLogStrings.exportFiltered(filteredCount)),
      ),
      PopupMenuItem(
        value: true,
        child: Text(DebugLogStrings.exportAll(totalCount)),
      ),
    ],
  );
}
