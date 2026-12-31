import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_icons.dart';
import '../../../core/design_system/tokens/app_overlay.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/format/date_time_format.dart';
import '../../../core/format/money_format.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/result/failure.dart';
import '../../../core/shared/community/domain/community_models.dart';
import '../../../core/shared/community/presentation/comment_thread.dart';
import '../../../core/shared/community/presentation/community_sheets.dart';
import '../../../core/shared/community/presentation/community_widgets.dart';
import '../../../core/shared/community/presentation/trip_photo.dart';
import '../../../core/shared/community/presentation/trip_photo_pages.dart';
import '../../../core/shared/community/state/community_interactions.dart';
import '../../../core/shared/community/state/community_providers.dart';
import '../../../core/shared/community/state/shared_post_revision.dart';
import '../../../core/shared/destinations/state/destination_photos_provider.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/async_state_view.dart';
import '../../../core/widgets/state_view.dart';
import '../state/shared_trip_controller.dart';
import 'adjust_trip_screen.dart';
import 'use_trip_sheets.dart';
import 'widgets/shared_day_view.dart';

const double _photoHeight = 340;

/// Vé thông tin đè lên đáy ảnh.
const double _ticketOverlap = 112;

/// Cuộn quá mức này thì thanh trên có nền và tên chuyến.
const double _pastOffset = 196;

/// Chuyến được chia sẻ (RD-10).
class SharedTripScreen extends ConsumerStatefulWidget {
  const SharedTripScreen({super.key, required this.sharedTripId, this.openUse = false});

  /// Mở từ "Dùng lịch này" ở RD-01: tải xong thì hiện sẵn tấm dùng lịch, một lần.
  final bool openUse;

  final String sharedTripId;

  @override
  ConsumerState<SharedTripScreen> createState() => _SharedTripScreenState();
}

class _SharedTripScreenState extends ConsumerState<SharedTripScreen> {
  final _scroll = ScrollController();
  final _composer = FocusNode();
  final _commentsKey = GlobalKey();
  bool _past = false;
  bool _brief = false;

  /// Mã chuyến vừa chép, dùng ngay khi chưa tải lại được chuyến.
  String? _copiedTripId;

  String get _id => widget.sharedTripId;

  late bool _useWaiting = widget.openUse;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) dropFailedDestinationPhotos(ProviderScope.containerOf(context, listen: false));
    });
    _scroll.addListener(() {
      final past = _scroll.offset > _pastOffset;
      if (past != _past) setState(() => _past = past);
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    _composer.dispose();
    super.dispose();
  }

  /// Thao tác lỗi thì trạng thái đã được trả lại, ở đây chỉ báo.
  Future<void> _run(Future<Failure?> action) async {
    final failure = await action;
    if (failure != null && mounted) showCommunitySnack(context, communityFailureText(context, failure));
  }

  Future<void> _hide(SharedTripSummary trip, {required bool wholeAuthor}) async {
    final interactions = ref.read(communityInteractionsProvider.notifier);
    final messenger = rootMessengerOf(context);
    final navigator = Navigator.of(context);
    final route = ModalRoute.of(context);
    final l10n = context.l10n;
    Future<Failure?> set(bool hidden) => wholeAuthor
        ? interactions.setAuthorHidden(trip.author.accountId, hidden)
        : interactions.setPostHidden(trip.id, hidden);

    final sameSession = interactions.sessionGuard();
    final failure = await set(true);
    if (failure != null) return showCommunityFailure(messenger, failure);
    if (!sameSession()) return;
    // Đã bấm quay lại trong lúc chờ thì không đóng thêm màn dưới.
    if (route?.isCurrent ?? false) navigator.pop();
    if (!messenger.mounted) return;
    showUndoSnack(
      messenger,
      text: wholeAuthor ? l10n.communityAuthorHidden(trip.author.displayName) : l10n.sharedTripHidden,
      undoLabel: l10n.communityUndo,
      onUndo: () async {
        final undone = await set(false);
        if (undone != null) showCommunityFailure(messenger, undone);
      },
    );
  }

  Future<void> _report(SharedTripSummary trip) async {
    final reason = await showReportPostSheet(context, trip.author.displayName);
    if (reason == null || !mounted) return;
    final messenger = rootMessengerOf(context);
    final failure = await ref
        .read(communityInteractionsProvider.notifier)
        .report(ReportTarget.post, trip.id, reason);
    if (failure != null) return showCommunityFailure(messenger, failure);
    if (!mounted) return;
    showCommunitySnack(context, context.l10n.communityReportSent);
  }

  Future<void> _useTrip(SharedTripSummary trip) async {
    final copiedTripId = _copiedTripId ?? trip.copiedTripId;
    final choice = await showUseTripSheet(context, trip, copied: copiedTripId != null);
    if (!mounted || choice == null) return;
    switch (choice) {
      case UseTripChoice.copy:
        final copied = await showCopyTripSheet(context, trip);
        if (copied == null || !mounted) return;
        _copiedTripId = copied.tripId;
        // Đã chép từ trước (`isNew = false`) thì chỉ mở lại chuyến cũ, không báo (R-08.5).
        if (copied.isNew) showCommunitySnack(context, context.l10n.sharedTripCopied);
        // Không `await` trước khi báo: ở app thật việc mở chuyến chỉ xong khi người dùng đóng màn lịch.
        unawaited(ref.read(communityNavigatorProvider).openMyTrip(context, copied.tripId));
      case UseTripChoice.openCopy:
        final navigator = ref.read(communityNavigatorProvider);
        await (copiedTripId == null ? navigator.openMyTrips(context) : navigator.openMyTrip(context, copiedTripId));
      case UseTripChoice.adjust:
        await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => AdjustTripScreen(trip: trip)));
    }
  }

  /// Mở lịch trình, tấm Chia sẻ hoặc màn sửa của bài mình. Đóng rồi thì đọc lại bài: sửa lịch, hoặc đổi phần người xem
  /// thấy trên bài Chỉ link, không làm [sharedPostRevisionProvider] tăng (TASK-236 §6 luật 6).
  Future<void> _openOwn(Future<void> Function(BuildContext context, String sharedTripId) open) async {
    // Chạm hai lần liền thì lần sau rơi vào lúc màn kia đã mở.
    if (!(ModalRoute.of(context)?.isCurrent ?? true)) return;
    final sameSession = ref.read(communityInteractionsProvider.notifier).sessionGuard();
    await open(context, _id);
    // Đóng vì hết phiên thì màn này cũng đang đóng, không đọc lại.
    if (mounted && sameSession()) ref.invalidate(sharedTripProvider(_id));
  }

  void _showComments() {
    _composer.requestFocus();
    final target = _commentsKey.currentContext;
    if (target != null) {
      // Chừa chỗ cho thanh trên cố định.
      Scrollable.ensureVisible(target, duration: AppMotion.base, alignment: 0.15);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = sharedTripProvider(_id);
    final value = ref.watch(provider);
    // Đang tải lại, kể cả tải lại lỗi, thì vẫn giữ nội dung đang xem. Riêng bài của mình đọc lại mà không còn thì bỏ.
    final read = value.value;
    final detail = (read?.summary.isMine ?? false) && isSharedTripGone(value.error) ? null : read;
    ref.listen(sharedPostRevisionProvider, (_, _) {
      // Đang tải lần đầu thì bản sắp về có thể đã cũ.
      if (detail?.summary.isMine ?? value.isLoading) ref.invalidate(provider);
    });
    if (_useWaiting && detail != null) {
      _useWaiting = false;
      // Cùng điều kiện với nút "Dùng lịch này" bên dưới: chuyến không còn lịch thì không có gì để dùng.
      if (!detail.summary.isMine && (detail.days?.isNotEmpty ?? false)) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          // Đã bấm quay lại trong lúc chờ thì không mở tấm đè lên Trang chủ.
          if (mounted && (ModalRoute.of(context)?.isCurrent ?? false)) _useTrip(detail.summary);
        });
      }
    }
    return detail == null ? _pending(context, value) : _content(context, detail);
  }

  /// Đang tải, lỗi, mất mạng, chuyến không còn: luôn có đường quay lại.
  Widget _pending(BuildContext context, AsyncValue<SharedTripDetail> value) {
    final l10n = context.l10n;
    final error = value.error;
    final gone = !value.isLoading && isSharedTripGone(error);
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpace.s2),
              child: Align(
                alignment: Alignment.centerLeft,
                child: AppIconButton(
                  icon: AppIcons.arrowLeft,
                  label: l10n.sharedTripBack,
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
              ),
            ),
            Expanded(
              child: gone
                  ? StateView.empty(
                      message: (error! as Failure).displayMessage ?? l10n.sharedTripGone,
                      actionLabel: l10n.sharedTripBack,
                      onAction: () => Navigator.of(context).maybePop(),
                    )
                  : AsyncStateView<SharedTripDetail>(
                      value: value,
                      data: (_) => const SizedBox.shrink(),
                      isEmpty: (_) => false,
                      onRetry: () => ref.invalidate(sharedTripProvider(_id)),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _content(BuildContext context, SharedTripDetail detail) {
    final l10n = context.l10n;
    final trip = detail.summary;
    final days = detail.days ?? const <SharedDay>[];
    final post = SharedTripPost(trip);
    final navigator = ref.read(communityNavigatorProvider);
    final interactions = ref.watch(communityInteractionsProvider);
    final actions = ref.read(communityInteractionsProvider.notifier);
    final translation = ref.watch(tripTranslationProvider(trip.id));
    final caption = trip.caption;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final photos = _photos(context, trip);
    // Trên ảnh thì biểu tượng thanh hệ thống màu sáng.
    final overlay = dark || (!_past && photos != null) ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlay,
      child: Scaffold(
        // Snackbar nằm trên ô viết, không che chữ đang gõ.
        bottomNavigationBar: CommentComposer(post: post, focusNode: _composer),
        body: Stack(
          children: [
            SingleChildScrollView(
              key: const Key('sharedTripScroll'),
              controller: _scroll,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _header(context, trip, photos, interactions, actions),
                  _reactions(context, post, interactions, actions),
                  if (caption != null && caption.isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 6, 20, 0),
                      child: Text(
                        translation.shown ? translation.text! : caption,
                        style: AppTypography.body.copyWith(color: AppColors.textPrimary),
                      ),
                    ),
                    if (trip.sourceLanguage != null)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: AppSpace.s2),
                          child: TextButton(
                            onPressed: () => _run(ref.read(tripTranslationProvider(trip.id).notifier).toggle()),
                            child: Text(
                              translation.shown ? l10n.sharedTripOriginal : l10n.sharedTripTranslate,
                              style: AppTypography.label.copyWith(color: AppColors.primary),
                            ),
                          ),
                        ),
                      ),
                  ],
                  Padding(
                    padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s3, AppSpace.s4, 0),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 10,
                          child: _MainButton(
                            icon: AppIcons.filmSlate,
                            label: l10n.sharedTripVideo,
                            onPressed: () => navigator.openTripVideo(context, trip.id),
                          ),
                        ),
                        const SizedBox(width: AppSpace.s2),
                        Expanded(
                          flex: 11,
                          child: _MainButton(
                            icon: AppIcons.mapTrifold,
                            label: l10n.sharedTripMap,
                            onPressed: () => navigator.openTripMap(context, trip.id),
                          ),
                        ),
                        if (trip.isMine || days.isNotEmpty) ...[
                          const SizedBox(width: AppSpace.s2),
                          Expanded(
                            flex: 12,
                            child: _MainButton(
                              label: trip.isMine ? l10n.sharedTripOpenItinerary : l10n.sharedTripUse,
                              primary: true,
                              onPressed: () =>
                                  trip.isMine ? _openOwn(navigator.openSharedTripItinerary) : _useTrip(trip),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (days.isEmpty)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, AppSpace.s6, 20, 0),
                      child: Text(
                        l10n.sharedTripNoItinerary,
                        textAlign: TextAlign.center,
                        style: AppTypography.body.copyWith(color: AppColors.textSecondary),
                      ),
                    )
                  else ...[
                    _stopCounts(context, trip),
                    _viewSwitch(context),
                    for (final (i, day) in days.indexed)
                      SharedDayView(
                        day: day,
                        isLast: i == days.length - 1,
                        brief: _brief,
                        onPlace: (a) => navigator.openPlace(context, placeId: a.placeId, name: a.name),
                      ),
                  ],
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, AppSpace.s6, 20, AppSpace.s5),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Semantics(
                          key: _commentsKey,
                          header: true,
                          child: Text(l10n.sharedTripComments, style: AppTypography.titleSm),
                        ),
                        const SizedBox(height: AppSpace.s2),
                        CommentThread(post: post, composerFocus: _composer),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Positioned(top: 0, left: 0, right: 0, child: _topBar(context, trip)),
          ],
        ),
      ),
    );
  }

  Widget _topBar(BuildContext context, SharedTripSummary trip) {
    final l10n = context.l10n;
    final navigator = ref.read(communityNavigatorProvider);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: _past ? AppColors.background : AppOverlay.transparent,
        border: Border(bottom: BorderSide(color: _past ? AppColors.surfaceVariant : AppOverlay.transparent)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.s2),
          child: Row(
            children: [
              AppIconButton(
                icon: AppIcons.arrowLeft,
                label: l10n.sharedTripBack,
                filled: true,
                onPressed: () => Navigator.of(context).maybePop(),
              ),
              Expanded(
                child: _past
                    ? Padding(
                        padding: const EdgeInsets.symmetric(horizontal: AppSpace.s2),
                        child: Text(
                          trip.title,
                          key: const Key('sharedTripBarTitle'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.subtitle.copyWith(fontWeight: FontWeight.w700),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
              AppIconButton(
                icon: AppIcons.shareNetwork,
                label: l10n.sharedTripShare,
                filled: true,
                onPressed: () =>
                    trip.isMine ? _openOwn(navigator.openSharedTripAudience) : navigator.openSend(context, trip.id),
              ),
              const SizedBox(width: AppSpace.s1),
              PopupMenuButton<VoidCallback>(
                tooltip: l10n.communityOptions,
                icon: Icon(AppIcons.dotsThree, color: AppColors.textPrimary),
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.surface,
                  minimumSize: const Size.square(AppSize.touchMin),
                ),
                onSelected: (action) => action(),
                // Ẩn và báo cáo không áp cho bài của mình.
                itemBuilder: (_) => trip.isMine
                    ? [
                        if (navigator.canEditSharedTrip(context))
                          _menuItem(AppIcons.notePencil, L10n.sharePostEditTitle,
                              () => _openOwn(navigator.openSharedTripEditor)),
                        _menuItem(AppIcons.eye, L10n.shareAudience, () => _openOwn(navigator.openSharedTripAudience)),
                      ]
                    : [
                        _menuItem(AppIcons.eyeSlash, l10n.sharedTripHide, () => _hide(trip, wholeAuthor: false)),
                        _menuItem(AppIcons.userMinus, l10n.communityHideAuthor(trip.author.displayName),
                            () => _hide(trip, wholeAuthor: true)),
                        _menuItem(AppIcons.flag, l10n.communityReport, () => _report(trip)),
                      ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  PopupMenuItem<VoidCallback> _menuItem(IconData icon, String label, VoidCallback onTap) => PopupMenuItem(
        value: onTap,
        child: Row(
          children: [
            Icon(icon, size: 20, color: AppColors.textSecondary),
            const SizedBox(width: AppSpace.s3),
            Flexible(child: Text(label)),
          ],
        ),
      );

  /// Băng ảnh đầu trang: ảnh riêng của chuyến, không có thì ảnh điểm đến. `null` khi không có ảnh nào.
  Widget? _photos(BuildContext context, SharedTripSummary trip) {
    final own = trip.photos;
    if (own.isNotEmpty) return _Photos(count: own.length, builder: (_, i) => CommunityImage(photo: own[i]));
    final catalog = ref.watch(destinationPhotosProvider).value ?? const [];
    final pages = tripPhotoPages(trip, catalog);
    if (!hasTripPhoto(pages, catalog)) return null;
    // Nút thông tin ảnh nằm ngay dưới thanh trên, thẳng hàng với nút của thanh.
    final barHeight = MediaQuery.paddingOf(context).top + AppSize.touchMin + AppSpace.s2 * 2;
    return _Photos(
      count: pages.length,
      builder: (_, i) => TripPhoto(
        page: pages[i],
        height: _photoHeight,
        infoInset: EdgeInsets.only(top: barHeight, right: AppSpace.s2),
      ),
    );
  }

  /// Ảnh vuốt ngang, vé thông tin đè lên đáy ảnh.
  Widget _header(
    BuildContext context,
    SharedTripSummary trip,
    Widget? photos,
    CommunityInteractions interactions,
    CommunityInteractionsController actions,
  ) {
    final top = photos != null
        ? _photoHeight - _ticketOverlap
        // Không có ảnh thì chừa chỗ cho thanh trên.
        : MediaQuery.paddingOf(context).top + AppSize.touchMin + AppSpace.s4;
    return Stack(
      children: [
        if (photos != null) Positioned(top: 0, left: 0, right: 0, height: _photoHeight, child: photos),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(height: top),
            _ticket(context, trip, interactions, actions),
          ],
        ),
      ],
    );
  }

  Widget _ticket(
    BuildContext context,
    SharedTripSummary trip,
    CommunityInteractions interactions,
    CommunityInteractionsController actions,
  ) {
    final l10n = context.l10n;
    final secondary = AppTypography.bodySm.copyWith(color: AppColors.textSecondary);
    final start = trip.startDate;
    final end = trip.endDate;
    final cost = trip.totalCostVnd;
    // Người đăng không cho xem thì ẩn, không ghi 0.
    final facts = [
      if (start != null)
        end == null || end == start
            ? formatCalendarDate(start)
            : l10n.sharedTripDateRange(formatCalendarDate(start).substring(0, 5), formatCalendarDate(end)),
      if (cost != null) l10n.sharedTripEstimate(formatVnd(cost)),
      if (trip.isCostIncomplete) l10n.sharedTripCostIncomplete,
    ];
    const radius = Radius.circular(AppRadius.lg);
    final following = interactions.isFollowing(trip.author.accountId, fallback: trip.author.isFollowing);
    final published = trip.publishedAt.toLocal();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4),
      child: DecoratedBox(
        decoration: BoxDecoration(borderRadius: const BorderRadius.all(radius), boxShadow: AppShadows.card),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: const BorderRadius.vertical(top: radius),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: Text(trip.title, style: AppTypography.headlineXs.copyWith(color: AppColors.textPrimary)),
                  ),
                  if (facts.isNotEmpty)
                    Padding(
                      key: const Key('sharedTripDateCost'),
                      padding: const EdgeInsets.only(top: AppSpace.s1),
                      child: Wrap(
                        spacing: AppSpace.s2,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          for (final (i, fact) in facts.indexed) ...[
                            if (i > 0)
                              ExcludeSemantics(
                                child: Container(
                                  width: 4,
                                  height: 4,
                                  decoration: BoxDecoration(color: AppColors.textMuted, shape: BoxShape.circle),
                                ),
                              ),
                            Text(fact, style: secondary),
                          ],
                        ],
                      ),
                    ),
                  const SizedBox(height: AppSpace.s3),
                  Wrap(
                    spacing: AppSpace.s6,
                    runSpacing: AppSpace.s2,
                    children: [
                      _stat('days', l10n.sharedTripDays, trip.dayCount),
                      _stat('stops', l10n.sharedTripStops, trip.activityCount),
                      if (trip.travelerCount != null) _stat('people', l10n.sharedTripPeople, trip.travelerCount!),
                    ],
                  ),
                  const SizedBox(height: AppSpace.s1),
                ],
              ),
            ),
            const _Tear(),
            Material(
              color: AppColors.surface,
              borderRadius: const BorderRadius.vertical(bottom: radius),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, AppSpace.s1, AppSpace.s4, AppSpace.s3),
                child: Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        onTap: () => ref
                            .read(communityNavigatorProvider)
                            .openPerson(context, trip.author.accountId, isMe: trip.isMine),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 56),
                          child: Row(
                            children: [
                              CommunityAvatar(name: trip.author.displayName, photo: trip.author.avatar),
                              const SizedBox(width: AppSpace.s3),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      trip.isMine ? l10n.sharedTripYou : trip.author.displayName,
                                      style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary),
                                    ),
                                    Text(
                                      formatCalendarDate('${published.year}-${_two(published.month)}-${_two(published.day)}'),
                                      style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    if (!trip.isMine) ...[
                      const SizedBox(width: AppSpace.s2),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 160),
                        child: AppButton(
                          label: following ? l10n.communityFollowing : l10n.communityFollow,
                          variant: following ? AppButtonVariant.secondary : AppButtonVariant.tonal,
                          onPressed: () => _run(actions.setFollowing(trip.author.accountId, !following)),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _two(int n) => n.toString().padLeft(2, '0');

  Widget _stat(String name, String label, int value) => Column(
        key: Key('sharedTripStat-$name'),
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
          Text('$value', style: AppTypography.titleLg.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
        ],
      );

  Widget _reactions(
    BuildContext context,
    SharedTripPost post,
    CommunityInteractions interactions,
    CommunityInteractionsController actions,
  ) {
    final l10n = context.l10n;
    final trip = post.trip;
    final liked = interactions.isLiked(post);
    final saved = interactions.isSaved(post);
    final comments = interactions.commentCount(post);
    final uses = trip.useCount;
    final views = trip.viewCount;
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpace.s2, AppSpace.s2, 20, 0),
      child: Row(
        children: [
          _Reaction(
            icon: liked ? AppIcons.heartFill : AppIcons.heart,
            label: l10n.communityLike,
            count: interactions.likeCount(post),
            pressed: liked,
            color: liked ? AppColors.error : null,
            onTap: () => _run(actions.toggleLike(post)),
          ),
          _Reaction(
            icon: AppIcons.chatCircle,
            label: l10n.sharedTripCommentsCount(comments),
            count: comments,
            onTap: _showComments,
          ),
          if (!trip.isMine)
            _Reaction(
              icon: saved ? AppIcons.bookmarkSimpleFill : AppIcons.bookmarkSimple,
              label: l10n.communitySave,
              pressed: saved,
              color: saved ? AppColors.primary : null,
              onTap: () => _run(actions.toggleSave(post)),
            ),
          Expanded(
            child: Text(
              [
                if (uses != null) l10n.sharedTripUses(uses),
                if (views != null) l10n.sharedTripViews(views),
              ].join('\n'),
              textAlign: TextAlign.end,
              style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _stopCounts(BuildContext context, SharedTripSummary trip) {
    final l10n = context.l10n;
    final counts = trip.stopCounts.where((c) => c.count > 0).toList()..sort((a, b) => b.count.compareTo(a.count));
    if (counts.isEmpty) return const SizedBox.shrink();
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: l10n.sharedTripStopKinds(trip.activityCount),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
        child: Wrap(
          spacing: AppSpace.s4,
          runSpacing: 6,
          children: [
            for (final c in counts)
              MergeSemantics(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(stopTypeIcon(c.type), size: 18, color: AppColors.primary),
                    const SizedBox(width: 6),
                    Text('${c.count}', style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary)),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        l10n.sharedTripStopType(c.type.name),
                        style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _viewSwitch(BuildContext context) {
    final l10n = context.l10n;
    Widget tab(String label, bool brief) {
      final selected = _brief == brief;
      return Expanded(
        child: Semantics(
          button: true,
          selected: selected,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.lg),
              boxShadow: selected ? AppShadows.card : null,
            ),
            child: Material(
              color: selected ? AppColors.surface : AppOverlay.transparent,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              child: InkWell(
                borderRadius: BorderRadius.circular(AppRadius.lg),
                onTap: () => setState(() => _brief = brief),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: AppSize.touchMin),
                  child: Center(
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      style: AppTypography.bodyMd.copyWith(
                        fontWeight: FontWeight.w600,
                        color: selected ? AppColors.primary : AppColors.textSecondary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s5, AppSpace.s4, 0),
      padding: const EdgeInsets.all(AppSpace.s1),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(AppMetrics.pill),
      ),
      child: Row(children: [tab(l10n.sharedTripStory, false), tab(l10n.sharedTripBrief, true)]),
    );
  }
}

/// Ảnh bìa vuốt ngang, có chấm.
class _Photos extends StatefulWidget {
  const _Photos({required this.count, required this.builder});

  final int count;
  final IndexedWidgetBuilder builder;

  @override
  State<_Photos> createState() => _PhotosState();
}

class _PhotosState extends State<_Photos> {
  int _page = 0;

  @override
  void didUpdateWidget(_Photos old) {
    super.didUpdateWidget(old);
    // Số ảnh giảm thì PageView tự lùi trang nhưng không gọi `onPageChanged`.
    _page = math.min(_page, math.max(0, widget.count - 1));
  }

  @override
  Widget build(BuildContext context) => Stack(
        fit: StackFit.expand,
        children: [
          PageView.builder(
            itemCount: widget.count,
            onPageChanged: (i) => setState(() => _page = i),
            itemBuilder: widget.builder,
          ),
          // Lớp tối phía trên để thanh hệ thống còn đọc được.
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 100,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [AppOverlay.photoInk.withValues(alpha: 0.5), AppOverlay.transparent],
                  ),
                ),
              ),
            ),
          ),
          if (widget.count > 1)
            Positioned(
              left: 0,
              right: 0,
              bottom: _ticketOverlap + AppSpace.s3,
              child: IgnorePointer(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < widget.count; i++)
                      Container(
                        width: 8,
                        height: 8,
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppOverlay.photoWhite.withValues(alpha: i == _page ? 1 : 0.5),
                        ),
                      ),
                  ],
                ),
              ),
            ),
        ],
      );
}

/// Đường xé của vé: khuyết hai bên và một vạch đứt.
class _Tear extends StatelessWidget {
  const _Tear();

  @override
  Widget build(BuildContext context) => ClipPath(
        clipper: const _NotchClipper(),
        child: ColoredBox(
          color: AppColors.surface,
          child: CustomPaint(size: const Size(double.infinity, 20), painter: _DashPainter(AppColors.surfaceVariant)),
        ),
      );
}

class _NotchClipper extends CustomClipper<Path> {
  const _NotchClipper();

  @override
  Path getClip(Size size) => Path.combine(
        PathOperation.difference,
        Path()..addRect(Offset.zero & size),
        Path()
          ..addOval(Rect.fromCircle(center: Offset(0, size.height / 2), radius: 10))
          ..addOval(Rect.fromCircle(center: Offset(size.width, size.height / 2), radius: 10)),
      );

  @override
  bool shouldReclip(_NotchClipper oldClipper) => false;
}

class _DashPainter extends CustomPainter {
  const _DashPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2;
    for (var x = 20.0; x < size.width - 20; x += 14) {
      final end = x + 8 > size.width - 20 ? size.width - 20 : x + 8;
      canvas.drawLine(Offset(x, size.height / 2), Offset(end, size.height / 2), paint);
    }
  }

  @override
  bool shouldRepaint(_DashPainter old) => old.color != color;
}

class _Reaction extends StatelessWidget {
  const _Reaction({required this.icon, required this.label, required this.onTap, this.count, this.pressed, this.color});

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final int? count;
  final bool? pressed;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final tint = color ?? AppColors.textPrimary;
    return MergeSemantics(
      child: Semantics(
        button: true,
        toggled: pressed,
        label: label,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: AppSize.touchMin, minHeight: AppSize.touchMin),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.s2),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 25, color: tint),
                  if (count != null) ...[
                    const SizedBox(width: 6),
                    ExcludeSemantics(
                      child: Text('$count', style: AppTypography.bodyMd.copyWith(color: tint, fontWeight: FontWeight.w600)),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Ba nút chính của chuyến; lề hẹp hơn `AppButton` để đủ chỗ một hàng.
class _MainButton extends StatelessWidget {
  const _MainButton({required this.label, required this.onPressed, this.icon, this.primary = false});

  final String label;
  final VoidCallback onPressed;
  final IconData? icon;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final foreground = primary ? AppColors.onPrimary : AppColors.onPrimaryContainer;
    return Semantics(
      button: true,
      child: Material(
        color: primary ? AppColors.primary : AppColors.primaryContainer,
        borderRadius: BorderRadius.circular(AppRadius.md),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52),
            child: Padding(
              padding: const EdgeInsets.all(AppSpace.s2),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) ...[Icon(icon, size: 20, color: foreground), const SizedBox(width: 6)],
                  Flexible(
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      style: AppTypography.label.copyWith(color: foreground, fontWeight: FontWeight.w600),
                    ),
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
