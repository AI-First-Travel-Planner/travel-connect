import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/shell/app_tab_bar.dart';
import '../../../app/shell/placeholder_screen.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_icons.dart';
import '../../../core/design_system/tokens/app_overlay.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/result/failure.dart';
import '../../../core/shared/community/presentation/community_widgets.dart';
import '../../../core/shared/community/state/community_providers.dart';
import '../../../core/theme/app_spacing.dart' show AppShadows;
import '../../../core/widgets/app_mascot.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/state_view.dart';
import '../domain/chat_models.dart';
import '../domain/trip_assistant.dart';
import '../state/chat_list_controller.dart';
import '../state/chat_search_controller.dart';
import '../state/trip_assistant_controller.dart';
import 'chat_search_view.dart';
import 'chat_thread_screen.dart';
import 'widgets/conversation_row.dart';
import 'widgets/new_chat_sheet.dart';

/// Trò chuyện (RD-03), mục "Cộng đồng" ở thanh đáy. Prototype: `spikes/design/man-03.js` (`SCREEN.social`).
class ChatListScreen extends ConsumerStatefulWidget {
  const ChatListScreen({super.key});

  @override
  ConsumerState<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends ConsumerState<ChatListScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: ChatTab.values.length, vsync: this);
  late final AppLifecycleListener _lifecycle;
  bool _searching = false;

  /// Có màn hoặc tấm khác nằm trên.
  bool _covered = false;

  @override
  void initState() {
    super.initState();
    // `onShow` là từ nền trở lại; kéo thanh thông báo rồi thả thì không gọi.
    _lifecycle = AppLifecycleListener(onShow: () {
      if (!_covered) _refreshQuietly();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final covered = !(ModalRoute.isCurrentOf(context) ?? true);
    if (_covered && !covered) {
      // Đang dựng thì chưa được đổi trạng thái.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_covered) _refreshQuietly();
      });
    }
    _covered = covered;
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _tabs.dispose();
    super.dispose();
  }

  // Nhóm chuyến: TASK-137.
  void _open(Conversation c) => Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => switch (c.kind) {
          ConversationKind.tripGroup => PlaceholderScreen(code: 'RD-03b', title: c.title),
          ConversationKind.direct => ChatThreadScreen.thread(c.thread),
        },
      ));

  /// Trở về màn này: lấy lại danh sách và kết quả tìm đang hiện, hỏng thì giữ bản cũ (TASK-196 §6 quy tắc 3, 4).
  void _refreshQuietly() {
    unawaited(_refreshLists());
    if (_searching) ref.read(chatSearchControllerProvider.notifier).refresh();
  }

  Future<void> _newChat() async {
    final conversation = await showNewChatSheet(context);
    if (!mounted) return;
    ref.read(chatListControllerProvider.notifier).stopOpening();
    if (conversation != null) _open(conversation);
  }

  /// Danh sách người và các dòng La Cà theo chuyến; hỏng cả hai thì trả một lỗi, để chỉ báo một câu (TASK-209 §4).
  /// Phần chuyến hỏng ở thẻ không có các dòng này thì không báo.
  Future<Failure?> _refreshLists() async {
    final (people, trips) = await (
      ref.read(chatListControllerProvider.notifier).refresh(),
      ref.read(tripAssistantControllerProvider.notifier).refresh(),
    ).wait;
    if (people != null || !mounted) return people;
    return ref.read(chatListControllerProvider).tab == ChatTab.all ? trips : null;
  }

  Future<void> _refresh() async {
    final failure = await _refreshLists();
    if (failure != null && mounted) showCommunitySnack(context, communityFailureText(context, failure));
  }

  @override
  Widget build(BuildContext context) {
    // Hết phiên thì trạng thái về thẻ đầu, hàng thẻ đi theo.
    ref.listen(chatListControllerProvider.select((s) => s.tab), (_, tab) => _tabs.index = tab.index);
    final state = ref.watch(chatListControllerProvider);
    // Giữ các dòng La Cà theo chuyến khi khối đó bị gỡ lúc tìm hoặc đổi thẻ (TASK-209 §6 quy tắc 3).
    ref.listen(tripAssistantControllerProvider, (_, _) {});
    return PopScope(
      canPop: !_searching,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _searching = false);
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        // Thanh đáy nổi trên nội dung, như ở Khám phá.
        extendBody: true,
        bottomNavigationBar: _searching
            ? null
            : AppTabBar(
                index: 3,
                onSelect: (i) {
                  if (i != 3) Navigator.of(context).pop();
                },
              ),
        body: SafeArea(
          bottom: false,
          child: _searching
              ? ChatSearchView(onClose: () => setState(() => _searching = false), onOpen: _open)
              : Column(
                  children: [
                    _header(context),
                    _searchBox(context),
                    _tabBar(context),
                    Expanded(
                      child: RefreshIndicator(
                        onRefresh: _refresh,
                        child: _ConversationList(state: state, onOpen: _open),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(chatGutter, AppSpace.s2, AppSpace.s2, 0),
        child: Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  context.l10n.chatTitle,
                  style: AppTypography.headlineXs.copyWith(color: AppColors.textPrimary),
                ),
              ),
            ),
            AppIconButton(
              icon: AppIcons.users,
              label: context.l10n.findPersonTitle,
              onPressed: () => ref.read(communityNavigatorProvider).openFindPerson(context),
            ),
            AppIconButton(icon: AppIcons.notePencil, label: context.l10n.chatNew, onPressed: _newChat),
          ],
        ),
      );

  /// Trông như ô tìm, chạm thì mở màn tìm có con trỏ sẵn.
  Widget _searchBox(BuildContext context) {
    void open() => setState(() => _searching = true);
    final radius = BorderRadius.circular(AppRadius.lg);
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s2, AppSpace.s4, AppSpace.s1),
      child: Semantics(
        button: true,
        label: context.l10n.chatSearchOpen,
        excludeSemantics: true,
        onTap: open,
        child: DecoratedBox(
          decoration: BoxDecoration(color: AppColors.surface, borderRadius: radius, boxShadow: AppShadows.card),
          child: Material(
            color: AppOverlay.transparent,
            child: InkWell(
              onTap: open,
              borderRadius: radius,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: AppSize.touchMin),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpace.s3),
                  child: Row(
                    children: [
                      Icon(AppIcons.magnifyingGlass, color: AppColors.textSecondary),
                      const SizedBox(width: AppSpace.s3),
                      Expanded(
                        child: Text(
                          context.l10n.chatSearchHint,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.body.copyWith(color: AppColors.textMuted),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _tabBar(BuildContext context) {
    final l10n = context.l10n;
    final style = AppTypography.bodyLg.copyWith(fontWeight: FontWeight.w700);
    return Align(
      alignment: Alignment.centerLeft,
      child: TabBar(
        controller: _tabs,
        onTap: (i) => ref.read(chatListControllerProvider.notifier).select(ChatTab.values[i]),
        isScrollable: true,
        tabAlignment: TabAlignment.start,
        // Lề và khoảng cách thẻ theo prototype: 20 và 22.
        padding: const EdgeInsets.symmetric(horizontal: chatGutter - 11),
        labelPadding: const EdgeInsets.symmetric(horizontal: 11),
        labelColor: AppColors.textPrimary,
        unselectedLabelColor: AppColors.textMuted,
        labelStyle: style,
        unselectedLabelStyle: style,
        dividerHeight: 0,
        indicatorSize: TabBarIndicatorSize.label,
        indicatorColor: AppColors.textPrimary,
        indicatorWeight: 3,
        tabs: [
          for (final label in [l10n.chatTabAll, l10n.chatTabUnread, l10n.chatTabGroup])
            Tab(height: AppSize.touchMin, text: label),
        ],
      ),
    );
  }
}

class _ConversationList extends ConsumerWidget {
  const _ConversationList({required this.state, required this.onOpen});

  final ChatListState state;
  final ValueChanged<Conversation> onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final controller = ref.read(chatListControllerProvider.notifier);
    final bottom = MediaQuery.paddingOf(context).bottom + AppSpace.s4;
    final rows = state.visible;
    return CustomScrollView(
      key: ValueKey(state.tab),
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        const SliverToBoxAdapter(child: SizedBox(height: AppSpace.s2)),
        if (state.tab == ChatTab.all) ...[
          SliverToBoxAdapter(
            child: ChatRow(
              avatar: ColoredBox(
                color: AppColors.primaryContainer,
                child: Image.asset('assets/mascot/la_ca_dau.png', fit: BoxFit.cover),
              ),
              title: l10n.assistantName,
              subtitle: l10n.chatLaCaSubtitle,
              onTap: () => ref.read(communityNavigatorProvider).openAssistant(context),
            ),
          ),
          const SliverToBoxAdapter(child: _TripAssistants()),
        ],
        ...switch (state.list) {
          AsyncData(value: final list) when rows.isNotEmpty || list.hasMore => [
              SliverList.builder(
                itemCount: rows.length + (list.hasMore ? 1 : 0),
                itemBuilder: (_, i) => i < rows.length
                    ? ConversationRow(conversation: rows[i], onTap: () => onOpen(rows[i]))
                    : ChatMoreFooter(list: list, message: l10n.chatMoreFailed, onLoadMore: controller.loadMore),
              ),
              SliverToBoxAdapter(child: SizedBox(height: bottom)),
            ],
          AsyncData() => [_fill(bottom, _empty(context))],
          AsyncError(:final error) => [_fill(bottom, StateView.failure(error, onRetry: controller.retry))],
          _ => const [SliverToBoxAdapter(child: StateView.loading(skeleton: ChatSkeleton()))],
        },
      ],
    );
  }

  /// Khối giữa phần còn trống, phía trên thanh đáy.
  static Widget _fill(double bottom, Widget child) => SliverFillRemaining(
        hasScrollBody: false,
        child: Padding(padding: EdgeInsets.only(bottom: bottom), child: Center(child: child)),
      );

  Widget _empty(BuildContext context) {
    final l10n = context.l10n;
    final (title, body) = switch (state.tab) {
      ChatTab.all => (l10n.chatEmptyAll, l10n.chatEmptyAllBody),
      ChatTab.unread => (l10n.chatEmptyUnread, null),
      ChatTab.group => (l10n.chatEmptyGroup, l10n.chatEmptyGroupBody),
    };
    return ChatNotice(mood: MascotMood.hi, title: title, body: body);
  }
}

/// Các dòng La Cà theo chuyến, ngay dưới dòng La Cà hỏi chung (TASK-209 §4).
class _TripAssistants extends ConsumerWidget {
  const _TripAssistants();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final state = ref.watch(tripAssistantControllerProvider);
    final controller = ref.read(tripAssistantControllerProvider.notifier);
    return switch (state.list) {
      null => const SizedBox.shrink(),
      AsyncData(value: final list) => Column(
          children: [
            for (final trip in state.visible) TripAssistantRow(trip: trip, onTap: () => _open(context, ref, trip)),
            if (list.loadingMore)
              const Padding(padding: EdgeInsets.all(AppSpace.s3), child: CircularProgressIndicator())
            else if (list.moreFailure != null && state.expanded)
              _failed(context, controller.showMore)
            else if (state.canShowMore)
              AppButton(label: l10n.chatTripsMore, variant: AppButtonVariant.text, onPressed: controller.showMore),
          ],
        ),
      AsyncError() => _failed(context, controller.retry),
      // Khung xương có bốn dòng, ở đây chỉ cần hai.
      _ => const ClipRect(
          key: ValueKey('tripAssistantSkeleton'),
          child: Align(alignment: Alignment.topCenter, heightFactor: 0.5, child: ChatSkeleton()),
        ),
    };
  }

  static void _open(BuildContext context, WidgetRef ref, TripAssistant trip) =>
      ref.read(communityNavigatorProvider).openTripAssistant(
            context,
            trip.tripId,
            destinationName: trip.destinationNames.firstOrNull,
            tripName: TripAssistantRow.nameOf(context, trip),
          );

  static Widget _failed(BuildContext context, VoidCallback onRetry) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: chatGutter, vertical: AppSpace.s2),
        child: Column(
          children: [
            Text(
              context.l10n.chatTripsFailed,
              textAlign: TextAlign.center,
              style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
            ),
            AppButton(label: context.l10n.stateRetry, variant: AppButtonVariant.text, onPressed: onRetry),
          ],
        ),
      );
}
