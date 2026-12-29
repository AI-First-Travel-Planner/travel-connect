import 'package:flutter/material.dart';

import '../../../app/app_state.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/models/me_content.dart';
import '../../../core/widgets/app_mascot.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/place_image.dart';
import '../../community/data/rd04_data.dart';
import '../../community/data/rd25_data.dart';
import '../../community/presentation/rd25/rd25_event_screen.dart';

/// Đã lưu (`SCREEN.saved`): địa điểm, bài viết, lịch trình, sự kiện.
class SavedScreen extends StatefulWidget {
  const SavedScreen({super.key});

  @override
  State<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends State<SavedScreen> {
  int _tab = 0;

  static const _kinds = [SavedKind.place, SavedKind.post, SavedKind.plan, SavedKind.event];

  static const _empty = [
    (L10n.savedEmptyPlace, L10n.savedEmptyPlaceHint),
    (L10n.savedEmptyPost, L10n.savedEmptyPostHint),
    (L10n.savedEmptyPlan, L10n.savedEmptyPlanHint),
    (L10n.savedEmptyEvent, L10n.savedEmptyEventHint),
  ];

  void _remove(SavedItem item) {
    final state = AppScope.read(context);
    if (item.kind == SavedKind.event) {
      Rd25Data.removeSavedEntry(state, item);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          content: const Text(L10n.meSavedUndo),
          action: SnackBarAction(label: L10n.meUndo, onPressed: () => Rd25Data.restoreSavedEntry(state, item)),
        ));
      return;
    }
    final removed = state.removeSaved(item);
    if (removed == null) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: const Text(L10n.meSavedUndo),
        action: SnackBarAction(label: L10n.meUndo, onPressed: () => state.restoreSaved(removed)),
      ));
  }

  Rd04Event? _eventOf(SavedItem item) {
    final index = int.tryParse(item.id.replaceFirst('ev', ''));
    if (index != null && index >= 0 && index < Rd04Data.events.length) {
      return Rd04Data.events[index];
    }
    for (final event in Rd04Data.events) {
      if (event.name == item.title) return event;
    }
    return null;
  }

  Future<void> _openEvent(SavedItem item) async {
    final event = _eventOf(item);
    if (event == null) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => Rd25EventScreen(
          event: event,
          onChanged: () {
            if (mounted) setState(() {});
          },
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final labels = [L10n.savedPlaces, L10n.savedPosts, L10n.savedPlans, L10n.savedEvents];
    final counts = [
      for (final kind in _kinds) state.saved.where((s) => s.kind == kind).length,
    ];
    final items = state.saved.where((s) => s.kind == _kinds[_tab]).toList()
      ..sort((a, b) => b.savedAt.compareTo(a.savedAt));

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            AppHeader(title: L10n.savedTitle, onBack: () => Navigator.of(context).pop()),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  for (var i = 0; i < labels.length; i++)
                    Expanded(
                      child: Semantics(
                        selected: i == _tab,
                        button: true,
                        child: InkWell(
                          onTap: () => setState(() => _tab = i),
                          child: Container(
                            constraints: const BoxConstraints(minHeight: 48),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              border: i == _tab
                                  ? Border(bottom: BorderSide(color: AppColors.textPrimary, width: 3))
                                  : null,
                            ),
                            child: Text(
                              counts[i] > 0 ? '${labels[i]} ${counts[i]}' : labels[i],
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.bodySm.copyWith(
                                fontWeight: FontWeight.w700,
                                color: i == _tab ? AppColors.textPrimary : AppColors.textMuted,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: items.isEmpty
                  ? _Empty(
                      title: _empty[_tab].$1,
                      body: _empty[_tab].$2,
                      onTap: () => Navigator.of(context).pop(),
                    )
                  : _tab == 0
                      ? ListView.separated(
                          padding: const EdgeInsets.fromLTRB(8, AppSpace.s2, 8, AppSpace.s5),
                          itemCount: items.length,
                          separatorBuilder: (_, _) => const Divider(height: 1, indent: 20, endIndent: 20),
                          itemBuilder: (_, i) => _PlaceRow(item: items[i], onRemove: () => _remove(items[i])),
                        )
                      : _tab == 3
                          // Sự kiện là dòng danh sách như địa điểm (`.pl36`), không phải lưới ảnh.
                          ? ListView.separated(
                              padding: const EdgeInsets.fromLTRB(8, AppSpace.s2, 8, AppSpace.s5),
                              itemCount: items.length,
                              separatorBuilder: (_, _) => const Divider(height: 1, indent: 20, endIndent: 20),
                              itemBuilder: (_, i) => _PlaceRow(
                                item: items[i],
                                onRemove: () => _remove(items[i]),
                                onTap: () => _openEvent(items[i]),
                              ),
                            )
                          : GridView.builder(
                          padding: const EdgeInsets.fromLTRB(16, AppSpace.s2, 16, AppSpace.s5),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            childAspectRatio: 0.78,
                          ),
                          itemCount: items.length,
                          itemBuilder: (_, i) => _PhotoTile(item: items[i], onRemove: () => _remove(items[i])),
                        ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Một địa điểm đã lưu (`.pl36`): ảnh, tên, địa chỉ, ghi chú lúc lưu.
class _PlaceRow extends StatelessWidget {
  const _PlaceRow({required this.item, required this.onRemove, this.onTap});

  final SavedItem item;
  final VoidCallback onRemove;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, AppSpace.s2, 0, AppSpace.s2),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: SizedBox(
                      width: 84,
                      height: 84,
                      child: item.photo == null
                          ? ColoredBox(
                              color: AppColors.surfaceVariant,
                              child: Icon(Icons.place_outlined, color: AppColors.primary),
                            )
                          : PlaceImage(name: item.photo!),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(item.title, style: AppTypography.titleMd, maxLines: 1, overflow: TextOverflow.ellipsis),
                        Text(item.sub.isEmpty ? L10n.meSavedAddressUnknown : item.sub,
                            style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
                        if (item.note != null && item.note!.trim().isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(item.note!, style: AppTypography.bodySm.copyWith(color: AppColors.textPrimary)),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        AppIconButton(
          icon: Icons.bookmark,
          label: '${L10n.meSavedRemove} ${item.title}',
          onPressed: onRemove,
        ),
      ],
    );
  }
}

/// Bài viết / lịch trình / sự kiện đã lưu (`.gr36`): ảnh lớn kèm tên.
class _PhotoTile extends StatelessWidget {
  const _PhotoTile({required this.item, required this.onRemove});

  final SavedItem item;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: Stack(
        fit: StackFit.expand,
        children: [
          item.photo == null
              ? ColoredBox(color: AppColors.surfaceVariant)
              : PlaceImage(name: item.photo!),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(14, 44, 14, 12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.textPrimary.withValues(alpha: 0),
                    AppColors.textPrimary.withValues(alpha: 0.82),
                  ],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    item.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodySm.copyWith(fontWeight: FontWeight.w700, color: AppColors.onPrimary),
                  ),
                  if (item.sub.isNotEmpty)
                    Text(
                      item.sub,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.captionSm.copyWith(color: AppColors.onPrimary),
                    ),
                ],
              ),
            ),
          ),
          Positioned(
            right: 4,
            top: 4,
            child: IconButton(
              onPressed: onRemove,
              tooltip: '${L10n.meSavedRemove} ${item.title}',
              style: IconButton.styleFrom(
                backgroundColor: AppColors.surface.withValues(alpha: 0.9),
                foregroundColor: AppColors.primary,
              ),
              icon: const Icon(Icons.bookmark, size: 19),
            ),
          ),
        ],
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.title, required this.body, required this.onTap});

  final String title;
  final String body;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(32, 0, 32, AppSpace.s6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const AppMascot(size: 96),
            const SizedBox(height: AppSpace.s3),
            Text(title, textAlign: TextAlign.center, style: AppTypography.subtitle.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: AppSpace.s1),
            Text(body, textAlign: TextAlign.center, style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary)),
            const SizedBox(height: AppSpace.s3),
            AppButton(label: L10n.savedOpenExplore, icon: Icons.explore_outlined, onPressed: onTap),
          ],
        ),
      ),
    );
  }
}
