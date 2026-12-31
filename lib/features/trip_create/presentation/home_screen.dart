import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app_state.dart';
import '../../../app/app.dart' show AppTripSource;
import '../../../app/shell/app_tab_bar.dart';
import '../../../app/shell/ask_la_ca_button.dart';
import '../../../core/di/account_display_name.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/network/uuid_v7.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_overlay.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/widgets/place_image.dart';
import '../../../core/widgets/async_state_view.dart';
import '../../../core/shared/home_prompt/home_prompt_provider.dart';
import '../../../core/shared/community/state/community_providers.dart';
import '../../../core/shared/trip_list/domain/trip_manage.dart';
import '../../../core/shared/notifications/state/unread_count_controller.dart';
import '../../../core/shared/trip_list/state/trip_list_controller.dart';
import '../../../core/shared/trip_members/domain/trip_access.dart';
import '../../assistant/presentation/assistant_screen.dart';
import '../../assistant/state/assistant_chat_controller.dart'
    show assistantClockProvider, assistantMaxLength, nextVietnamMidnight;
import '../../explore/presentation/explore_screen.dart';
import '../../itinerary/presentation/itinerary_screen.dart';
import '../../itinerary_options/presentation/options_screen.dart';
import '../../itinerary_options/presentation/planning_screen.dart';
import '../../notifications/presentation/notifications_screen.dart';
import '../../profile/presentation/me_screen.dart';
import '../../trips/presentation/trips_screen.dart';
import '../state/home_shared_trips_controller.dart';
import 'home_pinned_trip.dart';
import 'home_shared_trips.dart';
import 'trip_info_screen.dart';

/// Màn của một chuyến trong danh sách máy chủ. Lượt AI mới đang chạy hoặc chờ chọn mà không có trong phiên: vẫn mở lịch
/// đã lưu. Chưa có lịch thì mở thông tin chuyến theo mã máy chủ (BUG-028 AC 3, Sang chốt 28/12); chỉ Trưởng nhóm sửa
/// được thông tin chuyến nên vai trò khác vẫn vào RD-63.
Widget tripSummaryScreen(TripSummary trip) {
  return tripHasItinerary(trip) || !trip.myRole.canManageTrip
      ? ItineraryScreen.summary(summary: trip)
      : TripInfoScreen.server(tripId: trip.id);
}

/// Trang chủ (RD-01): kể một câu để AI lên lịch, chuyến của bạn, ý tưởng, lịch trình mọi người đã đi.
/// Thanh dưới dẫn tới các mục khác.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key, this.now = vietnamTime});

  /// Giờ Việt Nam hiện tại, tiêm được để test không phụ thuộc đồng hồ máy.
  final DateTime Function() now;

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _text = TextEditingController();
  final _textFocus = FocusNode();
  final _scroll = ScrollController();
  int _nav = 0;
  String _days = '';
  String _people = '';
  String _budget = '';

  AppTripSource get _tripSource => AppTripSource.of(AppScope.read(context));
  void _reloadTrips() => ref.invalidate(tripListControllerProvider(_tripSource));

  /// Trang chủ vừa nằm trên cùng trở lại (đóng lịch, danh sách, màn chọn phương án…): đọc lại backend (AC 4).
  bool _onTop = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final onTop = ModalRoute.isCurrentOf(context) ?? true;
    // Đang dựng cây nên không làm mới provider ngay; đợi hết khung hình.
    if (onTop && !_onTop) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _reloadTrips();
        ref.invalidate(homeSharedTripsProvider);
      });
    }
    _onTop = onTop;
  }

  /// RD-28 mở từ câu kể còn trong ngăn: chặn mở màn thứ hai (phím Enter lặp).
  bool _asking = false;

  /// Câu gửi La Cà lần gần nhất và `Idempotency-Key` của nó, giữ tới khi máy chủ nhận hoặc từ chối. Quay lại sớm rồi
  /// bấm lại cùng câu thì cùng key: không gửi trùng, không mất thêm lượt (BUG-049). [_askedLife] sau lần gửi, hoặc
  /// sang ngày mới, thì bỏ: máy chủ sẽ trả lại cuộc đã hết phiên (2 giờ), hoặc lỗi hết lượt của hôm trước.
  ({String text, String key, DateTime until})? _asked;
  static const _askedLife = Duration(hours: 1);

  /// App trở lại màn hình thì hỏi lại số chưa đọc (TASK-150 FR-T150-5, contract §2.4). Trang chủ nằm dưới mọi màn
  /// trong phiên nên chỉ nghe ở đây, không thêm vào `app.dart` để khỏi gọi trùng.
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () {
        _refreshUnread();
        // Mở lại sang ngày mới thì thẻ ghim tính lại số ngày còn lại.
        setState(() {});
      },
    );
  }

  void _refreshUnread() => ref.read(unreadCountControllerProvider.notifier).refresh();

  /// Phần máy chủ của chuông: đang tải hoặc chưa biết thì 0 (FR-T150-4). Dọn khi đổi phiên rồi dựng lại thì riverpod
  /// giữ giá trị cũ lúc đang tải, nên không đọc `value` khi đó, kẻo hiện số của tài khoản trước. `refresh()`, `set()`
  /// không đặt đang tải nên lúc gọi lại chuông vẫn giữ số cũ, không nháy về 0.
  static int _serverUnread(AsyncValue<int?> count) => count.isLoading ? 0 : count.value ?? 0;

  static const _pick = {
    'days': (L10n.homeDays, ['1 ngày', '2 ngày', '3 ngày', '4 ngày', '5 ngày', '1 tuần']),
    'people': (L10n.homePeople, ['Một mình', '2 người', 'Nhóm bạn', 'Cả nhà']),
    'budget': (L10n.homeBudget, ['Tiết kiệm', 'Vừa phải', 'Thoải mái']),
  };

  static const _ideas = [
    ('Đà Lạt', '3 ngày, 2 người', 'dalat', 'Đà Lạt, thích cà phê và đi bộ', '3 ngày', '2 người'),
    ('Hội An', '2 ngày, một mình', 'hoianst', 'Hội An, đi chậm, ăn món địa phương', '2 ngày', 'Một mình'),
    ('Vũng Tàu', '2 ngày, cả nhà', 'vungtau', 'Vũng Tàu, có trẻ nhỏ, gần biển', '2 ngày', 'Cả nhà'),
    ('Huế', '3 ngày, nhóm bạn', 'hue', 'Huế, xem di tích và ăn vặt', '3 ngày', 'Nhóm bạn'),
  ];

  @override
  void dispose() {
    _lifecycle.dispose();
    _text.dispose();
    _textFocus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _pickOption(String key) async {
    final (title, values) = _pick[key]!;
    final current = switch (key) {
      'days' => _days,
      'people' => _people,
      _ => _budget,
    };
    final chosen = await showModalBottomSheet<String>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (_) => _OptionSheet(title: title, values: values, current: current),
    );
    if (chosen == null || !mounted) return;
    setState(() {
      final value = chosen == current ? '' : chosen;
      if (key == 'days') _days = value;
      if (key == 'people') _people = value;
      if (key == 'budget') _budget = value;
    });
  }

  /// Câu gửi La Cà: lời nhờ lên lịch, câu kể, rồi các lựa chọn đã bấm. La Cà chỉ gom thông tin chuyến khi được nhờ
  /// lên lịch (assistant-api §3.8), nên câu kể chưa có lời nhờ thì thêm vào.
  String _question(String prompt) {
    final asked = prompt.toLowerCase().contains(L10n.homePlanRequest.toLowerCase());
    final request = asked ? prompt : '${L10n.homePlanRequest} $prompt';
    final picks = [
      if (_days.isNotEmpty) _days,
      if (_people.isNotEmpty) _people,
      if (_budget.isNotEmpty) L10n.homeBudgetPicked(_budget),
    ].map((pick) => pick.toLowerCase()).join(', ');
    if (picks.isEmpty) return request;
    return RegExp(r'[.,;:!?…]$').hasMatch(request) ? '$request $picks' : '$request, $picks';
  }

  /// Máy chủ chưa nhận câu kể để tạo chuyến (B-14): mở RD-28 và gửi ngay câu đó cho La Cà (Sang chốt 31/12).
  /// Ô kể chỉ xoá khi máy chủ nhận câu; gửi không được mà quay lại thì còn nguyên.
  Future<void> _plan() async {
    final prompt = _text.text.trim();
    if (prompt.isEmpty || _asking) return;
    _asking = true;
    final question = _question(prompt);
    final now = ref.read(assistantClockProvider).now();
    var asked = _asked;
    if (asked == null || asked.text != question || !now.isBefore(asked.until)) {
      final midnight = nextVietnamMidnight(now);
      final expiry = now.add(_askedLife);
      asked = (text: question, key: generateUuidV7(), until: expiry.isBefore(midnight) ? expiry : midnight);
    }
    _asked = asked;
    final (:text, :key, until: _) = asked;
    final route = MaterialPageRoute<void>(
      builder: (_) => AssistantScreen(
        firstMessage: text,
        firstMessageKey: key,
        onFirstMessageSent: _clearComposer,
        onFirstMessageRejected: () => _asked = null,
      ),
    );
    unawaited(Navigator.of(context).push(route));
    // Chờ màn đóng hẳn, không chỉ lúc bấm quay lại: màn thứ hai mở khi màn cũ còn đó thì dùng chung cuộc với nó.
    await route.completed;
    _asking = false;
  }

  void _clearComposer() {
    _asked = null;
    if (!mounted) return;
    setState(() {
      _text.clear();
      _days = _people = _budget = '';
    });
  }

  /// Chữ điền sẵn từ bản đồ khám phá (TASK-134 FR-T134-6): thay chữ đang có, bỏ ba lựa chọn cũ để chúng không đi vào
  /// chuyến mới, rồi đưa con trỏ về cuối chữ. Chờ hết khung hình vì Trang chủ còn nằm dưới màn đang đóng.
  void _takePrompt() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final prompt = ref.read(homePromptProvider.notifier).take();
      if (prompt == null) return;
      setState(() {
        _text.value = TextEditingValue(text: prompt, selection: TextSelection.collapsed(offset: prompt.length));
        _days = _people = _budget = '';
      });
      if (_scroll.hasClients) _scroll.jumpTo(0);
      _textFocus.requestFocus();
    });
  }

  void _navTo(int index) {
    if (index == 3) {
      ref.read(communityNavigatorProvider).openChats(context);
      return;
    }
    setState(() => _nav = index);
    final screen = switch (index) {
      1 => const ExploreScreen(),
      4 => const MeScreen(),
      _ => null,
    };
    if (screen != null) {
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
      setState(() => _nav = 0);
    }
  }

  void _openTrips() {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const TripsScreen()));
  }

  Future<void> _openNotices() async {
    await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const NotificationsScreen()));
    if (mounted) _refreshUnread();
  }

  void _openDetail(TripSummary trip) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => tripSummaryScreen(trip)));
  }

  void _openJob(PlanningJob job) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => job.done ? OptionsScreen(job: job) : PlanningScreen(draft: job.draft, existingJob: job),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final trips = ref.watch(tripListControllerProvider(_tripSource));
    // Đọc ở màn, không ở mục: mục nằm cuối danh sách, cuộn khỏi khung thì không tải lại.
    final sharedTrips = ref.watch(homeSharedTripsProvider);
    ref.listen(homePromptProvider, (_, prompt) {
      if (prompt != null) _takePrompt();
    });
    final running = state.running;
    final results = state.results;
    // Đang gửi lượt mới cho chuyến đang chờ chọn: chỉ một dòng "AI đang lên lịch trình"; gửi lỗi thì dòng cũ hiện lại.
    final replacing = running?.serverTripId != null && running?.serverTripId == results?.serverTripId;
    final pending = [?running, if (!replacing) ?results];

    return Scaffold(
      backgroundColor: AppColors.background,
      // Thanh nổi trên nội dung. Đặt ở bottomNavigationBar để bàn phím mở thì thanh nằm yên dưới bàn phím,
      // chỉ thân màn co lại (BUG-023); đặt trong body thì thanh trồi lên theo bàn phím.
      extendBody: true,
      bottomNavigationBar: AppTabBar(index: _nav, onSelect: _navTo),
      floatingActionButton: const AskLaCaButton(),
      floatingActionButtonLocation: AskLaCaButton.location,
      body: ListView(
        controller: _scroll,
        padding: EdgeInsets.only(
          bottom: AppMetrics.bottomNav + AskLaCaButton.clearance + MediaQuery.viewPaddingOf(context).bottom,
        ),
        children: [
          // Tên lấy qua `core` cùng nguồn với tab Tài khoản; chưa có tên thì "Chào bạn".
          Consumer(
            builder: (context, ref, _) => _Header(
              name: ref.watch(accountDisplayNameProvider),
              photoUrl: ref.watch(accountAvatarProvider)?.url,
              onAccount: () => _navTo(4),
              onBell: _openNotices,
              // Số máy chủ cộng dòng tính trên máy (nhắc lịch); hai nguồn không trùng nhau (TASK-150 §6.3).
              unread: state.unreadNotices + _serverUnread(ref.watch(unreadCountControllerProvider)),
            ),
          ),
          _Composer(
            controller: _text,
            focusNode: _textFocus,
            days: _days,
            people: _people,
            budget: _budget,
            onPick: _pickOption,
            onPlan: _plan,
            onChanged: () => setState(() {}),
          ),
          _TripSection(
            trips: trips,
            today: widget.now(),
            pending: pending,
            onOpenTrip: _openDetail,
            onOpenJob: _openJob,
            onSeeAll: _openTrips,
            onRetry: _reloadTrips,
          ),
          const _SectionHeader(title: L10n.homeIdeas),
          SizedBox(
            height: 196,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              itemCount: _ideas.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (_, i) {
                final (name, sub, photo, prompt, days, people) = _ideas[i];
                return _IdeaCard(
                  name: name,
                  sub: sub,
                  photo: photo,
                  onTap: () => setState(() {
                    _text.text = prompt;
                    _days = days;
                    _people = people;
                  }),
                );
              },
            ),
          ),
          HomeSharedTrips(value: sharedTrips),
        ],
      ),
    );
  }

}

/// Độ dài tối đa của câu kể: chừa 50 ký tự cho lời nhờ và ba lựa chọn được ghép thêm khi gửi.
const int _promptMaxLength = assistantMaxLength - 50;

/// Phần thẻ nhập đè lên nền xanh đầu trang (RD-01).
const double _composerOverlap = 72;

/// Đệm từ chữ "Bạn muốn đi đâu?" tới mép nền xanh, tính cả phần thẻ đè lên.
const double _headerBottomGap = 96;

class _Header extends StatelessWidget {
  const _Header({required this.onAccount, required this.onBell, this.name, this.photoUrl, this.unread = 0});

  /// Tên hiển thị; `null` khi chưa có (đang tải, lỗi, chưa đặt tên).
  final String? name;

  /// Ảnh đại diện; `null` hoặc tải lỗi thì hiện icon người (TASK-170).
  final String? photoUrl;
  final VoidCallback onAccount;
  final VoidCallback onBell;
  final int unread;

  @override
  Widget build(BuildContext context) {
    final placeholder = Icon(Icons.person, size: 24, color: AppColors.textPrimary);
    // Nền xanh kéo xuống thêm [_composerOverlap] dưới ô của header (Clip.none) để thẻ nhập đè lên nền.
    // Thẻ nằm trong bố cục thật ngay dưới header nên nhận chạm cả thẻ; dịch bằng Transform thì phần
    // lên trên nằm ngoài vùng chạm (BUG-010).
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          bottom: -_composerOverlap,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(AppRadius.lg)),
            ),
            child: CustomPaint(painter: _RoutePainter(AppColors.border)),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 38, 8, _headerBottomGap - _composerOverlap),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // spaceBetween thay Spacer: Flexible và Spacer chia đôi chỗ trống nên tên bị cắt sớm.
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Chạm ảnh đại diện hoặc lời chào mở tab Tài khoản (RD-01 dòng 18).
                  Flexible(
                    child: InkWell(
                      onTap: onAccount,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: AppColors.border,
                                shape: BoxShape.circle,
                                border: Border.all(color: AppColors.onPrimary, width: 2),
                              ),
                              child: switch (photoUrl) {
                                null => placeholder,
                                final url => ClipOval(
                                  child: Image.network(
                                    url,
                                    fit: BoxFit.cover,
                                    gaplessPlayback: true,
                                    excludeFromSemantics: true,
                                    errorBuilder: (_, _, _) => placeholder,
                                  ),
                                ),
                              },
                            ),
                            const SizedBox(width: 10),
                            Flexible(
                              child: Text(
                                name == null ? L10n.homeGreetingYou : L10n.homeGreetingNamed(name!),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.body.copyWith(fontWeight: FontWeight.w600, color: AppColors.onPrimary),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: onBell,
                    tooltip: L10n.noticeTitle,
                    icon: Badge(
                      isLabelVisible: unread > 0,
                      backgroundColor: AppColors.error,
                      textColor: AppColors.onPrimary,
                      // Contract §2.4: quá 99 thì "99+".
                      label: Text(unread > 99 ? '99+' : '$unread'),
                      child: Icon(Icons.notifications_none, color: AppColors.onPrimary),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(top: AppSpace.s1, right: AppSpace.s3),
                child: Text(L10n.homeQuestion, style: AppTypography.display.copyWith(color: AppColors.onPrimary)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RoutePainter extends CustomPainter {
  _RoutePainter(this.color);

  /// Màu đọc lúc dựng widget, để đổi sáng/tối thì vẽ lại (BUG-030).
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..color = color.withValues(alpha: 0.8);

    // Đường nét đứt kiểu hành trình, vẽ lại path "M-10 196C60 150 96 214 168 176S236 60 372 84"
    // trên khung 360x230 của prototype.
    final sx = size.width / 360;
    final sy = size.height / 230;
    final path = Path()
      ..moveTo(-10 * sx, 196 * sy)
      ..cubicTo(60 * sx, 150 * sy, 96 * sx, 214 * sy, 168 * sx, 176 * sy)
      ..cubicTo(236 * sx, 140 * sy, 236 * sx, 60 * sy, 372 * sx, 84 * sy);

    for (final metric in path.computeMetrics()) {
      var d = 0.0;
      while (d < metric.length) {
        canvas.drawPath(metric.extractPath(d, d + 1), paint);
        d += 12;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _RoutePainter oldDelegate) => oldDelegate.color != color;
}

class _Composer extends StatelessWidget {
  const _Composer({
    required this.controller,
    required this.focusNode,
    required this.days,
    required this.people,
    required this.budget,
    required this.onPick,
    required this.onPlan,
    required this.onChanged,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final String days;
  final String people;
  final String budget;
  final ValueChanged<String> onPick;
  final VoidCallback onPlan;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final canSend = controller.text.trim().isNotEmpty;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.fromLTRB(12, 18, 12, 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: AppShadows.dialog,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: controller,
            focusNode: focusNode,
            minLines: 2,
            maxLines: 3,
            maxLength: _promptMaxLength,
            // Chỉ hiện khi chạm giới hạn, để thấy là phần dán thêm đã bị cắt.
            buildCounter: (_, {required currentLength, required isFocused, required maxLength}) =>
                currentLength < _promptMaxLength
                ? null
                : Text('$currentLength/$maxLength', style: AppTypography.caption.copyWith(color: AppColors.textMuted)),
            onChanged: (_) => onChanged(),
            decoration: InputDecoration(
              hintText: L10n.homeComposerHint,
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(horizontal: 8),
              hintStyle: TextStyle(color: AppColors.textMuted),
            ),
            style: AppTypography.bodyLg.copyWith(color: AppColors.textPrimary),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _PickChip(label: days.isEmpty ? L10n.homeDays : days, on: days.isNotEmpty, onTap: () => onPick('days')),
              const SizedBox(width: 8),
              _PickChip(label: people.isEmpty ? L10n.homePeople : people, on: people.isNotEmpty, onTap: () => onPick('people')),
              const SizedBox(width: 8),
              _PickChip(label: budget.isEmpty ? L10n.homeBudget : budget, on: budget.isNotEmpty, onTap: () => onPick('budget')),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 54,
            child: FilledButton.icon(
              onPressed: canSend ? onPlan : null,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                disabledBackgroundColor: AppColors.surfaceVariant,
                disabledForegroundColor: AppColors.textMuted,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
                textStyle: AppTypography.body.copyWith(fontWeight: FontWeight.w600),
              ),
              icon: const Icon(Icons.auto_awesome, size: 20),
              label: const Text(L10n.homePlan),
            ),
          ),
        ],
      ),
    );
  }
}

class _PickChip extends StatelessWidget {
  const _PickChip({required this.label, required this.on, required this.onTap});

  final String label;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: AppColors.surfaceVariant,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          side: on ? BorderSide(color: AppColors.primary) : BorderSide.none,
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.s2),
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.bodySm.copyWith(
                fontWeight: FontWeight.w600,
                color: on ? AppColors.primary : AppColors.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OptionSheet extends StatelessWidget {
  const _OptionSheet({required this.title, required this.values, required this.current});

  final String title;
  final List<String> values;
  final String current;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.85),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 36,
              height: 4,
              margin: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(AppMetrics.pill)),
            ),
            Row(
              children: [
                Expanded(child: Text(title, style: AppTypography.titleMd)),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  tooltip: L10n.close,
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(top: 8),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final v in values)
                      ChoiceChip(
                        label: Text(v),
                        selected: v == current,
                        onSelected: (_) => Navigator.pop(context, v),
                        selectedColor: AppColors.surfaceVariant,
                        backgroundColor: AppColors.surface,
                        side: BorderSide(color: v == current ? AppColors.primary : AppColors.border),
                        labelStyle: AppTypography.bodySm.copyWith(
                          fontWeight: v == current ? FontWeight.w600 : FontWeight.w500,
                        ),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
                      ),
                  ],
                ),
              ),
            ),
            SafeArea(top: false, child: const SizedBox(height: AppSpace.s4)),
          ],
        ),
      ),
    );
  }
}

class _TripSection extends StatelessWidget {
  const _TripSection({
    required this.trips,
    required this.today,
    required this.pending,
    required this.onOpenTrip,
    required this.onOpenJob,
    required this.onSeeAll,
    required this.onRetry,
  });

  final AsyncValue<TripListResult> trips;
  final DateTime today;
  final List<PlanningJob> pending;
  final ValueChanged<TripSummary> onOpenTrip;
  final ValueChanged<PlanningJob> onOpenJob;
  final VoidCallback onSeeAll;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final pendingIds = {for (final job in pending) job.serverTripId};
    // Hiện cùng lúc với các dòng bên dưới: [AsyncStateView] báo lỗi thì thẻ cũng ẩn.
    final shown = trips.hasValue && (!trips.hasError || trips.isLoading);
    final pinned = shown ? pickPinnedTrip(trips.requireValue.items, today) : null;
    final recent = trips.whenData((page) {
      final rows = page.items
          .where(
            (trip) =>
                !trip.isPending &&
                trip.id != pinned?.id &&
                trip.phase != TripPhase.past &&
                !pendingIds.contains(trip.id),
          )
          .toList();
      // RD-01 lấy chuyến mới nhất, khác thứ tự nhóm/ngày của RD-11.
      final order = {for (final (index, trip) in rows.indexed) trip.id: index};
      // So theo thời điểm, không so chuỗi: "10:00:00Z" và "10:00:00.500Z" lệch thứ tự khi so ký tự.
      final epoch = DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
      DateTime at(TripSummary t) => DateTime.tryParse(t.updatedAt ?? '') ?? epoch;
      rows.sort((a, b) {
        final updated = at(b).compareTo(at(a));
        return updated != 0 ? updated : order[a.id]!.compareTo(order[b.id]!);
      });
      return rows.take(2).toList();
    });
    // Ẩn khối chỉ khi chưa có chuyến nào; chỉ còn chuyến đã đi thì giữ tiêu đề và nút xem tất cả. Xét theo dữ liệu
    // đang giữ, không theo cờ đang tải: đọc lại một danh sách rỗng không làm tiêu đề hiện rồi mất.
    if (trips.hasValue &&
        !trips.hasError &&
        trips.requireValue.items.isEmpty &&
        pending.isEmpty) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            20,
            AppSpace.s4,
            AppSpace.s2,
            AppSpace.s1,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(L10n.homeMyTrips, style: AppTypography.titleSm),
              ),
              IconButton(
                onPressed: onSeeAll,
                tooltip: L10n.homeSeeTrips,
                icon: Icon(Icons.arrow_forward, color: AppColors.primary),
              ),
            ],
          ),
        ),
        if (pinned != null)
          PinnedTripCard(
            trip: pinned,
            today: today,
            status: pinned.scheduleStatus == ScheduleStatus.saved ? null : _scheduleLabel(context, pinned),
            onTap: () => onOpenTrip(pinned),
          ),
        for (final job in pending)
          _JobRow(job: job, onTap: () => onOpenJob(job)),
        AsyncStateView<List<TripSummary>>(
          value: recent,
          isEmpty: (_) => false,
          onRetry: onRetry,
          data: (items) => Column(
            children: [
              for (final trip in items)
                _TripRow(trip: trip, onTap: () => onOpenTrip(trip)),
            ],
          ),
        ),
      ],
    );
  }
}

class _JobRow extends StatelessWidget {
  const _JobRow({required this.job, required this.onTap});

  final PlanningJob job;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final trip = job.trip;
    final label = job.failed
        ? L10n.planningFailedTitle
        : !job.done
        ? L10n.tripWaitingAi
        : trip.hasPlan
            ? L10n.homeTripSaved
            : 'Có 3 phương án, chọn một';
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(color: AppColors.surfaceVariant, borderRadius: BorderRadius.circular(AppRadius.md)),
                  child: Icon(
                    job.failed
                        ? Icons.error_outline
                        : job.done
                        ? Icons.auto_awesome
                        : Icons.hourglass_top,
                    color: job.failed ? AppColors.error : AppColors.primary,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(trip.title, style: AppTypography.titleMd, maxLines: 1, overflow: TextOverflow.ellipsis),
                      Text(label, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: AppColors.textSecondary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Trạng thái lịch của một chuyến ở Trang chủ (RD-01).
String _scheduleLabel(BuildContext context, TripSummary trip) {
  final l = context.l10n;
  return switch (trip.scheduleStatus) {
    ScheduleStatus.saved => L10n.homeTripSaved,
    ScheduleStatus.none => L10n.tripIdle,
    ScheduleStatus.planning => l.tripsStatusPlanning,
    ScheduleStatus.optionsReady => l.tripsStatusOptionsReady,
    ScheduleStatus.failed => l.tripsStatusFailed,
    ScheduleStatus.mismatch => l.tripsStatusMismatch,
    _ => l.notDetermined,
  };
}

class _TripRow extends StatelessWidget {
  const _TripRow({required this.trip, required this.onTap});

  final TripSummary trip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final cover = PlaceImage.keyFor(trip.destinations?.firstOrNull?.name ?? '');
    final title = trip.title ?? l.notDetermined;
    final days = trip.calendarDays;
    // RD-01: tên "{điểm đến}, {số ngày}" và dòng trạng thái thay cho khoảng ngày.
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          child: Padding(
            padding: const EdgeInsets.all(AppSpace.s2),
            child: Row(
              children: [
                PlaceImage(
                  name: cover,
                  width: 56,
                  height: 56,
                  borderRadius: AppRadius.md,
                ),
                const SizedBox(width: AppSpace.s3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        days == null ? title : '$title, ${L10n.planningDays(days)}',
                        style: AppTypography.titleMd,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        _scheduleLabel(context, trip),
                        style: AppTypography.bodySm.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: AppColors.primary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 8),
      child: Text(title, style: AppTypography.titleSm),
    );
  }
}

class _IdeaCard extends StatelessWidget {
  const _IdeaCard({required this.name, required this.sub, required this.photo, required this.onTap});

  final String name;
  final String sub;
  final String photo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 148,
      height: 184,
      child: Material(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Stack(
            fit: StackFit.expand,
            children: [
              PlaceImage(name: photo),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(14, 36, 14, 12),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: AppOverlay.scrim,
                      stops: [0, 0.5, 1],
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(name, style: AppTypography.subtitle.copyWith(fontWeight: FontWeight.w700, color: AppColors.onPrimary)),
                      Text(sub, style: AppTypography.caption.copyWith(color: AppColors.onPrimary)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
