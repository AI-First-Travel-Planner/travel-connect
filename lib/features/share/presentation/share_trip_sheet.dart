import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_overlay.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/export/file_export_service.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../../../core/shared/community/state/community_providers.dart';
import '../../../core/shared/community/state/shared_post_revision.dart';
import '../../../core/shared/trip_list/domain/trip_manage.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/state_view.dart';
import '../domain/trip_share.dart';
import '../state/trip_share_controller.dart';
import 'publish_post_screen.dart';

/// Kết quả đóng tấm mà màn mở cần xử lý.
enum ShareSheetExit {
  /// Máy chủ trả `404 TRIP_NOT_FOUND`: chuyến không còn hoặc không phải của mình.
  tripGone,
}

/// Mở tấm "Chia sẻ chuyến đi" (RD-14) cho một chuyến mình làm chủ.
Future<ShareSheetExit?> showShareTripSheet(BuildContext context, TripSummary trip) =>
    showFramedShareSheet<ShareSheetExit>(context, (_) => ShareTripSheet(trip: trip));

/// Không dùng `showAppSheet`: tấm cần `ScaffoldMessenger` riêng để snackbar (kèm Hoàn tác) hiện trên tấm,
/// không nằm ở màn dưới sau lớp mờ.
Future<T?> showFramedShareSheet<T>(BuildContext context, WidgetBuilder builder) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  backgroundColor: AppOverlay.transparent,
  elevation: 0,
  builder: (sheetContext) => _SheetFrame(child: builder(sheetContext)),
);

class _SheetFrame extends StatelessWidget {
  const _SheetFrame({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => ScaffoldMessenger(
    child: Scaffold(
      backgroundColor: AppOverlay.transparent,
      body: Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              onTap: () => Navigator.of(context).maybePop(),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Material(
              color: AppColors.surface,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
              clipBehavior: Clip.antiAlias,
              child: SafeArea(top: false, child: SingleChildScrollView(child: child)),
            ),
          ),
        ],
      ),
    ),
  );
}

/// Khung tấm Chia sẻ khi chưa có nội dung: đang tải, lỗi. Giữ tiêu đề và nút đóng.
class ShareSheetPlaceholder extends StatelessWidget {
  const ShareSheetPlaceholder({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => _SheetColumn(body: SizedBox(height: 320, child: child));
}

class _SheetColumn extends StatelessWidget {
  const _SheetColumn({required this.body});

  final Widget body;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const _SheetHeader(title: L10n.shareTitle, subtitle: L10n.mePrivacyTitle),
      body,
    ],
  );
}

class _SheetHeader extends StatelessWidget {
  const _SheetHeader({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(AppSpace.s4 + AppSpace.s1, AppSpace.s3, AppSpace.s2, AppSpace.s1),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title, style: AppTypography.titleMd),
              Text(subtitle, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
            ],
          ),
        ),
        IconButton(
          tooltip: L10n.close,
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.close),
        ),
      ],
    ),
  );
}

void _snack(BuildContext context, String message, {SnackBarAction? action}) {
  final messenger = ScaffoldMessenger.of(context);
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message), action: action, persist: false));
}

/// Chuyến không còn: đóng tấm. Tấm đang trượt ra thì không đóng nữa vì sẽ đóng nhầm màn dưới, chỉ báo bảng tin đọc lại.
void _closeAsGone(BuildContext context) {
  if (ModalRoute.of(context)?.isActive ?? false) {
    Navigator.of(context).pop(ShareSheetExit.tripGone);
  } else {
    ProviderScope.containerOf(context, listen: false).read(sharedPostRevisionProvider.notifier).bump();
  }
}

/// Tấm "Chia sẻ chuyến đi": RD-14, RD-14b, RD-14g, trạng thái cờ tắt (TASK-049 §4); RD-14e (TASK-050).
class ShareTripSheet extends ConsumerWidget {
  const ShareTripSheet({super.key, required this.trip});

  final TripSummary trip;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = tripShareControllerProvider(trip.id);
    ref.listen(provider, (_, next) {
      if (next case AsyncError(error: ApiFailure(code: 'TRIP_NOT_FOUND'))) _closeAsGone(context);
    });
    final value = ref.watch(provider);
    // Lỗi xét trước giá trị: đọc lại lỗi thì Riverpod vẫn giữ giá trị cũ, không được hiện dữ liệu cũ thiếu Thử lại.
    if (value.hasError && !value.isLoading) {
      return ShareSheetPlaceholder(child: StateView.failure(value.error!, onRetry: () => ref.invalidate(provider)));
    }
    if (!value.hasValue) return const ShareSheetPlaceholder(child: StateView.loading());
    return _SheetColumn(body: _ShareBody(trip: trip, state: value.requireValue));
  }
}

class _ShareBody extends ConsumerWidget {
  const _ShareBody({required this.trip, required this.state});

  final TripSummary trip;
  final TripShareState state;

  static const _levels = [
    (ShareLevel.private, Icons.lock_outline, L10n.mePrivate, L10n.mePrivacyMeHint),
    (ShareLevel.link, Icons.link, L10n.meLinkOnly, L10n.mePrivacyLinkHint),
    (ShareLevel.public, Icons.public, L10n.mePublic, L10n.mePrivacyAllHint),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final enabled = ref.watch(shareLevelsEnabledProvider);
    final share = state.share;
    final current = share.level;
    final noSchedule = _noSchedule;
    // Đang chia sẻ mà chuyến không còn lịch trình: không đưa link ra, chỉ cho về Riêng tư (AC-16).
    final linkTools = enabled && share.levelKnown && current != ShareLevel.private && !noSchedule;
    final url = share.linkUrl;

    bool canPick(ShareLevel level) {
      if (state.writing || !share.levelKnown || level == current) return false;
      if (!enabled) return level == ShareLevel.private;
      return level == ShareLevel.private || !noSchedule;
    }

    String? lockReason(ShareLevel level) {
      if (!enabled && level != ShareLevel.private) return L10n.shareLevelHidden;
      if (noSchedule && level != ShareLevel.private) return L10n.shareNoSchedule;
      return null;
    }

    final hint = _levels.firstWhere((l) => l.$1 == current).$4;
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpace.s4 + AppSpace.s1, 0, AppSpace.s4 + AppSpace.s1, AppSpace.s4 + AppSpace.s1),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Chữ dài xuống dòng ở cỡ chữ lớn thì ba ô vẫn cao bằng nhau.
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpace.s2,
              children: [
                for (final (level, icon, title, _) in _levels)
                  if (enabled || level == ShareLevel.private || level == current)
                    Expanded(
                      child: _LevelOption(
                        level: level,
                        icon: icon,
                        title: title,
                        selected: level == current,
                        sending: state.sendingLevel == level,
                        // Mức đang chọn mà bị khoá vẫn có mô tả lý do: cờ tắt (AC-11), mất lịch trình (AC-16).
                        lockReason: level == current && enabled && !noSchedule ? null : lockReason(level),
                        // Công khai chưa gửi gì: mở màn Đăng, đóng màn thì mức giữ như cũ (TASK-050 AC-01).
                        onTap: !canPick(level)
                            ? null
                            : level == ShareLevel.public
                            ? () => _openPost(context, ref)
                            : () => _pick(context, ref, level),
                      ),
                    ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.s3),
          Text(hint, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
          if (!share.levelKnown) ...[
            const SizedBox(height: AppSpace.s2),
            Text(context.l10n.stateErrorMessage, style: AppTypography.bodySm.copyWith(color: AppColors.error)),
          ],
          if (noSchedule) ...[
            const SizedBox(height: AppSpace.s2),
            Text(L10n.shareNoSchedule, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
          ],
          if (linkTools) ...[
            const SizedBox(height: AppSpace.s2),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text(L10n.shareViewerRow),
              subtitle: Text(L10n.shareViewerParts(dates: state.showDates, cost: state.showCost)),
              trailing: const Icon(Icons.chevron_right),
              // Đang ghi thì không mở: lượt ghi trả 404 sẽ đóng tấm trên cùng, mở thêm tấm thì đóng nhầm.
              onTap: state.writing ? null : () => showFramedShareSheet<void>(context, (_) => _ViewerSheet(trip: trip)),
            ),
            if (current == ShareLevel.public) ...[
              if (share.sharedTripId case final postId?) _ViewPostRow(postId: postId, enabled: !state.writing),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text(L10n.sharePostEditTitle),
                trailing: const Icon(Icons.chevron_right),
                onTap: state.writing ? null : () => _openPost(context, ref),
              ),
            ],
            if (url != null) ...[
              Text(url, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
              const SizedBox(height: AppSpace.s3),
              Row(
                children: [
                  Expanded(
                    child: AppButton(
                      label: L10n.shareCopyLink,
                      variant: AppButtonVariant.secondary,
                      block: true,
                      onPressed: () => _copy(context, url),
                    ),
                  ),
                  const SizedBox(width: AppSpace.s3),
                  Expanded(
                    child: AppButton(label: L10n.shareSendLink, block: true, onPressed: () => _send(context, ref, url)),
                  ),
                ],
              ),
            ],
            const SizedBox(height: AppSpace.s2),
            AppButton(
              label: L10n.shareRotateLink,
              variant: AppButtonVariant.text,
              onPressed: state.writing ? null : () => _rotate(context, ref),
            ),
          ],
        ],
      ),
    );
  }

  TripShareController _controller(WidgetRef ref) => ref.read(tripShareControllerProvider(trip.id).notifier);

  bool get _noSchedule => trip.scheduleStatus == ScheduleStatus.none || state.notShareable;

  Future<void> _pick(BuildContext context, WidgetRef ref, ShareLevel level) async {
    final previous = state.share;
    final unpublish = previous.level == ShareLevel.public && level == ShareLevel.link;
    // Không Hoàn tác khi: cờ tắt, từ Công khai về Riêng tư (§6), chuyến không còn lịch trình (Hoàn tác sẽ nhận 409, AC-16).
    final undoable =
        ref.read(shareLevelsEnabledProvider) &&
        previous.levelKnown &&
        (previous.level != ShareLevel.public || unpublish) &&
        !_noSchedule;
    final result = await _controller(ref).setLevel(level);
    if (result == null || !context.mounted) return;
    switch (result) {
      case Ok():
        final message = switch (level) {
          ShareLevel.private => L10n.shareLinkGone,
          _ when unpublish => L10n.sharePostRemoved,
          _ => L10n.shareLinkOn,
        };
        _snack(
          context,
          message,
          action: undoable
              ? SnackBarAction(label: L10n.undo, onPressed: () => _undo(context, _controller(ref).restore(previous)))
              : null,
        );
      case Err(:final failure):
        _onWriteFailure(context, failure);
    }
  }

  /// Mở màn Đăng, hoặc Sửa bài khi đang Công khai; báo kết quả trên tấm này (TASK-050).
  Future<void> _openPost(BuildContext context, WidgetRef ref) async {
    // Chạm hai lần liền chỉ mở một màn.
    if (!(ModalRoute.of(context)?.isCurrent ?? true)) return;
    final previous = state.share;
    final result = await await Navigator.of(context).push(
      MaterialPageRoute<Future<Result<TripShare>?>>(
        fullscreenDialog: true,
        builder: (_) => PublishPostScreen(trip: trip, share: previous),
      ),
    );
    if (result == null || !context.mounted) return;
    switch (result) {
      case Ok():
        _snack(
          context,
          previous.level == ShareLevel.public ? L10n.sharePostSaved : L10n.sharePosted,
          action: SnackBarAction(
            label: L10n.undo,
            onPressed: () => _undo(context, _controller(ref).restorePost(previous)),
          ),
        );
      case Err(:final failure):
        _onWriteFailure(context, failure);
    }
  }

  Future<void> _undo(BuildContext context, Future<Result<TripShare>?> restoring) async {
    final result = await restoring;
    if (result case Err(:final failure) when context.mounted) _onWriteFailure(context, failure);
  }

  /// Lỗi khi ghi: chuyến không còn thì đóng tấm, chưa có lịch trình thì tấm tự chuyển sang RD-14g theo state,
  /// còn lại báo trên tấm.
  void _onWriteFailure(BuildContext context, Failure failure) {
    switch (failure) {
      case ApiFailure(code: 'TRIP_NOT_FOUND'):
        _closeAsGone(context);
      case ApiFailure(code: 'COMMUNITY_TRIP_NOT_SHAREABLE'):
        break;
      default:
        _snack(context, shareFailureText(context, failure));
    }
  }

  Future<void> _copy(BuildContext context, String url) async {
    await Clipboard.setData(ClipboardData(text: url));
    if (context.mounted) _snack(context, L10n.shareLinkCopied);
  }

  Future<void> _send(BuildContext context, WidgetRef ref, String url) async {
    final result = await ref.read(textShareServiceProvider).shareText(url, subject: trip.title);
    if (result is Err && context.mounted) _snack(context, context.l10n.stateErrorMessage);
  }

  Future<void> _rotate(BuildContext context, WidgetRef ref) async {
    final result = await _controller(ref).rotateLink();
    if (result == null || !context.mounted) return;
    switch (result) {
      case Ok():
        _snack(context, L10n.shareLinkGone);
      case Err(failure: ApiFailure(code: 'TRIP_NOT_FOUND')):
        _closeAsGone(context);
      case Err(:final failure):
        _snack(context, shareFailureText(context, failure));
    }
  }
}

/// Dòng "Xem bài đăng" (RD-14e): mở RD-10 đúng bài, quay lại là về tấm.
class _ViewPostRow extends ConsumerStatefulWidget {
  const _ViewPostRow({required this.postId, required this.enabled});

  final String postId;
  final bool enabled;

  @override
  ConsumerState<_ViewPostRow> createState() => _ViewPostRowState();
}

class _ViewPostRowState extends ConsumerState<_ViewPostRow> {
  /// Từ lúc chạm tới khi đóng bài, để chạm hai lần liền chỉ mở một màn.
  bool _open = false;

  Future<void> _view() async {
    if (_open) return;
    _open = true;
    await ref.read(communityNavigatorProvider).openSharedTrip(context, widget.postId);
    _open = false;
  }

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    title: const Text(L10n.sharePostView),
    subtitle: const Text(L10n.sharePostViewHint),
    trailing: const Icon(Icons.chevron_right),
    onTap: widget.enabled ? _view : null,
  );
}

class _LevelOption extends StatelessWidget {
  const _LevelOption({
    required this.level,
    required this.icon,
    required this.title,
    required this.selected,
    required this.sending,
    required this.lockReason,
    required this.onTap,
  });

  final ShareLevel level;
  final IconData icon;
  final String title;
  final bool selected;
  final bool sending;
  final String? lockReason;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected
        ? AppColors.onPrimaryContainer
        : onTap == null
        ? AppColors.textMuted
        : AppColors.textPrimary;
    final radius = BorderRadius.circular(AppRadius.lg);
    return Semantics(
      key: ValueKey('share-level-${level.name}-semantics'),
      selected: selected,
      // Android chỉ đọc nhóm chọn một khi có trạng thái checked.
      checked: selected,
      inMutuallyExclusiveGroup: true,
      button: true,
      enabled: onTap != null,
      hint: lockReason,
      child: Ink(
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryContainer : AppColors.surfaceVariant,
          borderRadius: radius,
          border: Border.all(width: 2, color: selected ? AppColors.primary : AppOverlay.transparent),
        ),
        child: InkWell(
          key: ValueKey('share-level-${level.name}'),
          onTap: onTap,
          borderRadius: radius,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 92),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpace.s2, horizontal: AppSpace.s1),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: AppSpace.s2,
                children: [
                  SizedBox.square(
                    dimension: 26,
                    child: sending
                        ? const CircularProgressIndicator(strokeWidth: 2)
                        : Icon(icon, size: 26, color: color),
                  ),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: AppTypography.label.copyWith(fontWeight: FontWeight.w600, color: color),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Tấm "Người xem thấy gì?" (RD-14c). Dùng chung state với tấm Chia sẻ đang mở bên dưới.
class _ViewerSheet extends ConsumerWidget {
  const _ViewerSheet({required this.trip});

  final TripSummary trip;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = tripShareControllerProvider(trip.id);
    final state = ref.watch(provider).value;
    if (state == null) return const SizedBox.shrink();
    final controller = ref.read(provider.notifier);

    Future<void> toggle(Future<Failure?> pending) async {
      final failure = await pending;
      if (failure == null || !context.mounted) return;
      if (failure case ApiFailure(code: 'TRIP_NOT_FOUND')) {
        // Đọc lại để tấm Chia sẻ bên dưới nhận 404 và tự đóng, làm mới RD-11 (§7).
        ref.invalidate(provider);
        Navigator.of(context).pop();
        return;
      }
      if (failure case ApiFailure(code: 'COMMUNITY_TRIP_NOT_SHAREABLE')) {
        // Công tắc đã về vị trí cũ; tấm Chia sẻ bên dưới hiện câu RD-14g và khoá (§4, AC-16).
        Navigator.of(context).pop();
        return;
      }
      _snack(context, shareFailureText(context, failure));
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _SheetHeader(title: L10n.shareViewerTitle, subtitle: L10n.shareViewerSubtitle),
        SwitchListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: AppSpace.s4 + AppSpace.s1),
          title: const Text(L10n.shareDates),
          subtitle: Text(shareDatesHint(trip)),
          value: state.showDates,
          onChanged: (v) => toggle(controller.setShowDates(v)),
        ),
        // Dòng phụ chi phí để trống: RD-11 chưa có số tiền của chuyến, không hiện 0 (§11 A5).
        SwitchListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: AppSpace.s4 + AppSpace.s1),
          title: const Text(L10n.shareCost),
          value: state.showCost,
          onChanged: (v) => toggle(controller.setShowCost(v)),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpace.s4 + AppSpace.s1, AppSpace.s2, AppSpace.s4 + AppSpace.s1, AppSpace.s3),
          child: Text(L10n.shareNeverShown, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpace.s4 + AppSpace.s1, 0, AppSpace.s4 + AppSpace.s1, AppSpace.s4 + AppSpace.s1),
          child: AppButton(label: L10n.done, block: true, onPressed: () => Navigator.of(context).pop()),
        ),
      ],
    );
  }
}
