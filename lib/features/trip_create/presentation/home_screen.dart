import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app_state.dart';
import '../../../app/app.dart' show AppTripSource;
import '../../../app/shell/app_bottom_nav.dart';
import '../../../app/shell/placeholder_screen.dart';
import '../../../core/di/account_display_name.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/models/models.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_overlay.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/widgets/place_image.dart';
import '../../../core/widgets/async_state_view.dart';
import '../../../core/shared/trip_list/domain/trip_manage.dart';
import '../../../core/shared/trip_list/state/trip_list_controller.dart';
import '../../assistant/presentation/assistant_screen.dart';
import '../../explore/presentation/explore_screen.dart';
import '../../itinerary/presentation/itinerary_screen.dart';
import '../../itinerary_options/presentation/options_screen.dart';
import '../../itinerary_options/presentation/planning_screen.dart';
import '../../notifications/presentation/notifications_screen.dart';
import '../../profile/presentation/me_screen.dart';
import '../../trips/presentation/trips_screen.dart';
import '../state/trip_submit_controller.dart';
import 'trip_info_screen.dart';

/// Trang chủ (RD-01): kể một câu để AI lên lịch, chuyến của bạn, ý tưởng.
/// Thanh dưới dẫn tới các mục khác.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _text = TextEditingController();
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
        if (mounted) _reloadTrips();
      });
    }
    _onTop = onTop;
  }

  /// Khác `null` khi RD-31 mở từ câu kể còn trong ngăn: nghe tín hiệu tạo chuyến và chặn mở màn thứ hai.
  ProviderSubscription<TripSubmitState>? _composing;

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
    _composing?.close();
    _text.dispose();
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

  /// Chỉ số người là số thật mới điền; "Nhóm bạn", "Cả nhà" không đoán.
  int? _peopleFromChip() => switch (_people) {
    'Một mình' => 1,
    '2 người' => 2,
    _ => null,
  };

  /// Máy chủ chưa nhận câu kể (B-14): mở RD-31 điền sẵn, chưa tạo chuyến hay lượt AI (Sang chốt 24/12).
  Future<void> _plan() async {
    final prompt = _text.text.trim();
    if (prompt.isEmpty || _composing != null) return;
    final draft = TripDraft.fromPrompt(prompt: prompt, people: _peopleFromChip());
    // Xoá ô kể theo tín hiệu tạo chuyến, không theo việc màn đóng: quay lại khi chưa tạo thì câu kể còn nguyên.
    _composing = ProviderScope.containerOf(context, listen: false).listen<TripSubmitState>(
      tripSubmitControllerProvider,
      (_, next) {
        if (next is TripSubmitCreated) _clearComposer();
      },
    );
    final closed = Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => TripInfoScreen(initialDraft: draft)));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(draft.destinations.isEmpty ? L10n.homePromptUnknown : L10n.homePromptFilled)),
      );
    await closed;
    _composing?.close();
    _composing = null;
  }

  void _clearComposer() {
    if (!mounted) return;
    setState(() {
      _text.clear();
      _days = _people = _budget = '';
    });
  }

  void _navTo(int index) {
    setState(() => _nav = index);
    final screen = switch (index) {
      1 => const ExploreScreen(),
      3 => const PlaceholderScreen(code: 'RD-03', title: L10n.navSocial, note: 'Màn Cộng đồng sẽ làm sau luồng tạo chuyến và lịch trình.'),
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

  void _openNotices() {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const NotificationsScreen()));
  }

  /// RD-28 hỏi chung (TASK-121 FR-T121-6).
  void _openAskLaCa() {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const AssistantScreen()));
  }

  void _openDetail(TripSummary trip) {
    // Lượt AI mới đang chạy hoặc chờ chọn mà không có trong phiên: vẫn mở lịch đã lưu.
    final hasItinerary = trip.hasItinerary ??
        (trip.scheduleStatus == ScheduleStatus.saved || trip.scheduleStatus == ScheduleStatus.mismatch);
    // Chưa có lịch thì mở thông tin chuyến theo mã máy chủ (BUG-028 AC 3, Sang chốt 28/12).
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => hasItinerary
          ? ItineraryScreen.summary(summary: trip)
          : TripInfoScreen.server(tripId: trip.id),
    ));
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
      bottomNavigationBar: AppBottomNav(
        index: _nav,
        onSelect: _navTo,
        onCreate: () => _showCreateSheet(),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: AppMetrics.bottomNav + 40),
        children: [
          // Tên lấy qua `core` cùng nguồn với tab Tài khoản; chưa có tên thì "Chào bạn".
          Consumer(
            builder: (context, ref, _) => _Header(
              name: ref.watch(accountDisplayNameProvider),
              onAccount: () => _navTo(4),
              onBell: _openNotices,
              onAskLaCa: _openAskLaCa,
              unread: state.unreadNotices,
            ),
          ),
          _Composer(
            controller: _text,
            days: _days,
            people: _people,
            budget: _budget,
            onPick: _pickOption,
            onPlan: _plan,
            onChanged: () => setState(() {}),
          ),
          _TripSection(
            trips: trips,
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
        ],
      ),
    );
  }

  void _showCreateSheet() {
    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 36,
              height: 4,
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(AppMetrics.pill)),
            ),
            ListTile(
              leading: Icon(Icons.auto_awesome, color: AppColors.primary),
              title: const Text(L10n.tellAi),
              onTap: () {
                Navigator.pop(ctx);
                FocusScope.of(context).requestFocus(FocusNode());
              },
            ),
            ListTile(
              leading: Icon(Icons.edit_outlined, color: AppColors.primary),
              title: const Text(L10n.fillInfo),
              onTap: () {
                Navigator.pop(ctx);
                Navigator.of(context).push(MaterialPageRoute(builder: (_) => const TripInfoScreen()));
              },
            ),
            ListTile(
              leading: Icon(Icons.key_outlined, color: AppColors.primary),
              title: const Text(L10n.joinByCode),
              subtitle: const Text('Sẽ làm ở màn Đi cùng nhau (RD-13)'),
              enabled: false,
              onTap: () {},
            ),
          ],
        ),
      ),
    );
  }
}

/// Phần thẻ nhập đè lên nền xanh đầu trang (RD-01).
const double _composerOverlap = 72;

/// Đệm từ chữ "Bạn muốn đi đâu?" tới mép nền xanh, tính cả phần thẻ đè lên.
const double _headerBottomGap = 96;

class _Header extends StatelessWidget {
  const _Header({required this.onAccount, required this.onBell, required this.onAskLaCa, this.name, this.unread = 0});

  /// Tên hiển thị; `null` khi chưa có (đang tải, lỗi, chưa đặt tên).
  final String? name;
  final VoidCallback onAccount;
  final VoidCallback onBell;
  final VoidCallback onAskLaCa;
  final int unread;

  @override
  Widget build(BuildContext context) {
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
                              child: Icon(Icons.person, size: 24, color: AppColors.textPrimary),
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
                      label: Text('$unread'),
                      child: Icon(Icons.notifications_none, color: AppColors.onPrimary),
                    ),
                  ),
                ],
              ),
              // Tiêu đề bên trái, La Cà xách vali kèm nút "Hỏi La Cà" bên phải, đáy nút ngang dòng "đi đâu?".
              Padding(
                padding: const EdgeInsets.only(top: AppSpace.s1, right: AppSpace.s3),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Text(
                        L10n.homeQuestion,
                        style: AppTypography.display.copyWith(color: AppColors.onPrimary),
                      ),
                    ),
                    _AskLaCa(onTap: onAskLaCa),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Nút "Hỏi La Cà": nhãn trắng bo tròn đè lên chân La Cà xách vali (RD-01).
class _AskLaCa extends StatelessWidget {
  const _AskLaCa({required this.onTap});

  final VoidCallback onTap;

  static const double _mascotWidth = 88;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: L10n.homeAskAi,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          width: 152,
          height: 104,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                right: 0,
                top: 0,
                child: Image.asset(
                  'assets/mascot/la_ca_vali.png',
                  width: _mascotWidth,
                  excludeFromSemantics: true,
                ),
              ),
              Positioned(
                left: 0,
                bottom: AppSpace.s1,
                child: Container(
                  constraints: const BoxConstraints(minHeight: AppSize.touchMin),
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppMetrics.pill),
                    boxShadow: AppShadows.card,
                  ),
                  child: Text(
                    L10n.homeAskAi,
                    style: AppTypography.body.copyWith(fontWeight: FontWeight.w700, color: AppColors.textPrimary),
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
    required this.days,
    required this.people,
    required this.budget,
    required this.onPick,
    required this.onPlan,
    required this.onChanged,
  });

  final TextEditingController controller;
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
            minLines: 2,
            maxLines: 3,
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
    required this.pending,
    required this.onOpenTrip,
    required this.onOpenJob,
    required this.onSeeAll,
    required this.onRetry,
  });

  final AsyncValue<TripListResult> trips;
  final List<PlanningJob> pending;
  final ValueChanged<TripSummary> onOpenTrip;
  final ValueChanged<PlanningJob> onOpenJob;
  final VoidCallback onSeeAll;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final pendingIds = {for (final job in pending) job.serverTripId};
    final recent = trips.whenData((page) {
      final rows = page.items
          .where(
            (trip) =>
                !trip.isPending &&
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
    final status = switch (trip.scheduleStatus) {
      ScheduleStatus.saved => L10n.homeTripSaved,
      ScheduleStatus.none => L10n.tripIdle,
      ScheduleStatus.planning => l.tripsStatusPlanning,
      ScheduleStatus.optionsReady => l.tripsStatusOptionsReady,
      ScheduleStatus.failed => l.tripsStatusFailed,
      ScheduleStatus.mismatch => l.tripsStatusMismatch,
      _ => l.notDetermined,
    };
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
                        status,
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
