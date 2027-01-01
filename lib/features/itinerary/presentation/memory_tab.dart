import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/result/failure.dart';
import '../../../core/shared/community/domain/community_models.dart';
import '../../../core/shared/community/presentation/community_widgets.dart';
import '../../../core/shared/community/state/community_providers.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/async_state_view.dart';
import '../../../core/widgets/state_view.dart';
import '../domain/trip_memory.dart';
import '../state/trip_memory_controller.dart';

const int _columns = 3;

/// Tab Kỷ niệm của chuyến trên máy chủ (RD-11i): ảnh từ các bài check-in gắn chuyến, chỉ xem.
///
/// Nằm trong `SliverFillRemaining` của RD-63 nên là cột thường: không tự cuộn, không dùng `GridView`.
class MemoryTab extends ConsumerWidget {
  const MemoryTab({super.key, required this.tripId});

  final String tripId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final provider = tripMemoryProvider(tripId);
    final value = ref.watch(provider);
    if (value case AsyncError(error: ApiFailure(code: 'TRIP_NOT_FOUND'), isLoading: false)) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.s5),
          child: Text(l10n.tripNotFound, style: AppTypography.body, textAlign: TextAlign.center),
        ),
      );
    }
    return AsyncStateView(
      value: value,
      isEmpty: (_) => false,
      onRetry: () => ref.invalidate(provider),
      data: (list) => list.items.isEmpty && !list.hasMore
          ? StateView.empty(message: l10n.tripMemoryEmpty, detail: l10n.tripMemoryEmptyHint)
          : _content(context, ref, list),
    );
  }

  Widget _content(BuildContext context, WidgetRef ref, TripMemoryList list) {
    final days = <DateTime, List<TripMemory>>{};
    for (final memory in list.items) {
      (days[memory.visitedOn] ??= []).add(memory);
    }
    return Padding(
      // Chừa thanh điều hướng của máy để không che nút "Xem thêm ảnh".
      padding: EdgeInsets.fromLTRB(
        AppSpace.s4,
        0,
        AppSpace.s4,
        AppSpace.s5 + MediaQuery.paddingOf(context).bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final MapEntry(key: day, value: items) in days.entries) ...[
            Padding(
              padding: const EdgeInsets.only(top: AppSpace.s4, bottom: AppSpace.s2),
              child: Text(_dayLabel(day), style: AppTypography.titleSm),
            ),
            for (var i = 0; i < items.length; i += _columns)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpace.s1),
                child: Row(
                  spacing: AppSpace.s1,
                  children: [
                    for (var j = i; j < i + _columns; j++)
                      Expanded(
                        child: AspectRatio(
                          aspectRatio: 1,
                          child: j < items.length
                              ? _Cell(memory: items[j], onTap: () => _open(context, ref, items[j]))
                              : null,
                        ),
                      ),
                  ],
                ),
              ),
          ],
          if (list.hasMore)
            Padding(
              padding: const EdgeInsets.only(top: AppSpace.s3),
              child: Center(
                child: AppButton(
                  label: context.l10n.tripMemoryMore,
                  variant: AppButtonVariant.tonal,
                  busy: list.isLoadingMore,
                  onPressed: () => _loadMore(context, ref),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _loadMore(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final failure = await ref.read(tripMemoryProvider(tripId).notifier).loadMore();
    if (failure == null || !messenger.mounted) return;
    final message = failure is OfflineFailure ? l10n.stateOfflineMessage : l10n.stateErrorMessage;
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _open(BuildContext context, WidgetRef ref, TripMemory memory) async {
    final navigator = ref.read(communityNavigatorProvider);
    final openPost = await showAppSheet<bool>(context: context, child: _MemorySheet(memory: memory));
    final checkInId = memory.checkInId;
    if (openPost != true || checkInId == null || !context.mounted) return;
    await navigator.openCheckin(context, checkInId);
  }
}

String _dayLabel(DateTime day) => '${weekdayLong(day)}, ${dayMonth(day)}';

class _Cell extends StatelessWidget {
  const _Cell({required this.memory, required this.onTap});

  final TripMemory memory;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Semantics(
      container: true,
      button: true,
      label: l10n.tripMemoryPhoto(memory.placeName ?? l10n.notDetermined, dayMonthYear(memory.visitedOn)),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.sm),
        child: Stack(
          fit: StackFit.expand,
          children: [
            ExcludeSemantics(
              child: switch (memory.thumb) {
                final CommunityPhoto photo => CommunityImage(photo: photo, placeholder: const _NoPhoto()),
                null => const _NoPhoto(),
              },
            ),
            Material(
              type: MaterialType.transparency,
              child: InkWell(onTap: onTap),
            ),
          ],
        ),
      ),
    );
  }
}

/// Khung lúc ảnh đang tải, tải lỗi hoặc máy chủ không trả địa chỉ ảnh.
class _NoPhoto extends StatelessWidget {
  const _NoPhoto();

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: AppColors.surfaceVariant,
    child: Center(child: Icon(Icons.image_outlined, color: AppColors.textMuted)),
  );
}

/// Tấm "Kỷ niệm" (RD-11k), bản chỉ xem: máy chủ chưa có tiêu đề và lời kể (B-35). Trả `true` khi chọn xem bài.
class _MemorySheet extends StatelessWidget {
  const _MemorySheet({required this.memory});

  final TripMemory memory;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpace.s4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(L10n.tabsMemory, style: AppTypography.titleMd),
            const SizedBox(height: AppSpace.s3),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.md),
              child: SizedBox(
                height: MediaQuery.sizeOf(context).height * 0.5,
                child: ColoredBox(
                  color: AppColors.surfaceVariant,
                  child: switch (memory.photo?.url) {
                    // Hiện trọn ảnh, không cắt như ở lưới.
                    final url? => Image.network(
                      url,
                      fit: BoxFit.contain,
                      excludeFromSemantics: true,
                      frameBuilder: (_, child, frame, _) => frame == null ? const _NoPhoto() : child,
                      errorBuilder: (_, _, _) => const _NoPhoto(),
                    ),
                    null => const _NoPhoto(),
                  },
                ),
              ),
            ),
            const SizedBox(height: AppSpace.s3),
            Text(memory.placeName ?? l10n.notDetermined, style: AppTypography.titleSm),
            const SizedBox(height: AppSpace.s1),
            Text(
              '${_dayLabel(memory.visitedOn)} · ${memory.author.displayName}',
              style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
            ),
            if (memory.checkInId != null) ...[
              const SizedBox(height: AppSpace.s4),
              AppButton(
                label: l10n.tripMemoryOpenPost,
                variant: AppButtonVariant.tonal,
                onPressed: () => Navigator.pop(context, true),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
