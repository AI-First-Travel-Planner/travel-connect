import '../../../core/l10n/l10n_context.dart';
import '../../../core/shared/community/state/community_providers.dart';
import '../../../core/shared/trip_list/domain/trip_manage.dart';
import '../../../core/shared/trip_expense/presentation/expense_inputs.dart' show expenseSavedText;
import '../../../core/shared/trip_members/domain/trip_access.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app.dart' show AppTripSource;
import '../../../app/app_state.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/models/models.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/result/failure.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_icons.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/async_state_view.dart';
import '../../expense/presentation/expense_tab.dart';
import '../../expense/presentation/quick_expense_flow.dart' show openDayExpense;
import '../../trip_create/presentation/trip_info_screen.dart';
import '../../trips/presentation/trip_manage_screen.dart';
import '../domain/itinerary_optimization.dart';
import '../state/activity_detail_controller.dart' show expenseAvailableProvider;
import '../state/itinerary_optimize_controller.dart';
import '../state/itinerary_trip_controller.dart';
import '../state/saved_itinerary_controller.dart';
import 'day_plan_view.dart';
import 'itinerary_plan_days.dart';
import 'leg_sheet.dart';
import 'optimize_screen.dart';

/// Lịch trình đã lưu của một chuyến (RD-63, trạng thái itinerary) kèm các tab
/// Chi tiêu, Kỷ niệm, Ghi chú của chuyến (RD-22, RD-11).
///
/// Hai nhánh: [trip] là chuyến trong `AppState` (các lối vào cũ); [serverTripId] là chuyến trên máy chủ,
/// đọc lịch qua `GET itinerary` (TASK-051).
class ItineraryScreen extends StatefulWidget {
  const ItineraryScreen({super.key, required Trip this.trip})
    : serverTripId = null,
      title = null,
      city = null,
      cityNames = const {},
      role = null,
      readTrip = false,
      localTrip = null,
      initialTab = 'itinerary';

  /// Chuyến trên máy chủ, mở từ RD-11.
  ItineraryScreen.summary({super.key, required TripSummary summary, this.localTrip, this.initialTab = 'itinerary'})
    : trip = null,
      serverTripId = summary.id,
      title = summary.title,
      city = _firstDestination(summary),
      cityNames = _namesOf(summary),
      // Máy chủ cũ không trả vai trò: chuyến là của mình.
      role = summary.myRole ?? TripRole.owner,
      readTrip = false;

  /// Chuyến trên máy chủ theo [tripId], vd ngay sau khi chọn phương án ở RD-62. Không có [title] thì màn tự đọc tên
  /// và nơi đến của chuyến (BUG-050).
  const ItineraryScreen.server({
    super.key,
    required String tripId,
    this.title,
    this.city,
    this.cityNames = const {},
    this.role,
    this.readTrip = false,
    this.localTrip,
  }) : trip = null,
       serverTripId = tripId,
       initialTab = 'itinerary';

  final Trip? trip;
  final String? serverTripId;
  final String? title;
  final String? city;

  /// Tên các điểm đến theo `destinationId`; rỗng khi nơi gọi chỉ biết [city].
  final Map<String, String> cityNames;

  /// Vai trò của tài khoản trong chuyến; `null` khi nơi gọi không biết. Chuyến phải đọc mới biết ([readTrip], hoặc
  /// không có [title]) thì chỉ cho xem tới khi đọc được.
  final TripRole? role;

  /// Nơi gọi chỉ biết [title], [city]: hiện ngay hai chữ đó rồi đọc chuyến để có đủ [cityNames].
  final bool readTrip;

  /// Bản chép trong phiên của chuyến trên máy chủ, do nơi gọi truyền vào. Màn không còn dùng: RD-31 đọc chuyến theo
  /// [serverTripId] nên "Thông tin chuyến" và "Quản lý chuyến đi" luôn hiện (Sang chốt 24/12, thay chốt ẩn 23/12).
  final Trip? localTrip;

  /// Tab mở sẵn: `spend` khi bấm "Xem" sau khi ghi chi tiêu nhanh (TASK-229).
  final String initialTab;

  static String? _firstDestination(TripSummary summary) {
    final list = [...?summary.destinations]..sort((a, b) => a.order.compareTo(b.order));
    return list.firstOrNull?.name;
  }

  static Map<String, String> _namesOf(TripSummary summary) => {
    for (final d in summary.destinations ?? const <TripDestinationRef>[]) d.destinationId: d.name,
  };

  @override
  State<ItineraryScreen> createState() => _ItineraryScreenState();
}

class _ItineraryScreenState extends State<ItineraryScreen> {
  String _tab = 'itinerary';

  @override
  Widget build(BuildContext context) {
    final serverTripId = widget.serverTripId;
    if (serverTripId != null) {
      return _ServerItinerary(
        tripId: serverTripId,
        title: widget.title,
        city: widget.city,
        cityNames: widget.cityNames,
        role: widget.role,
        readTrip: widget.readTrip,
        initialTab: widget.initialTab,
      );
    }
    // Theo dõi thay đổi lịch trình (lên lịch lại, sửa tay).
    final state = AppScope.of(context);
    final original = widget.trip!;
    final trip = state.trips.where((t) => t.id == original.id).firstOrNull ?? original;

    if (!trip.hasPlan) {
      return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(trip.title)),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.event_note, size: 48, color: AppColors.textMuted),
                const SizedBox(height: 12),
                Text(L10n.tripIdle, style: AppTypography.body.copyWith(fontWeight: FontWeight.w600)),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => TripInfoScreen(existingTrip: trip)),
                  ),
                  child: const Text(L10n.infoTripInfo),
                ),
              ],
            ),
          ),
        ),
      );
    }

    void manage() => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => TripInfoScreen(existingTrip: trip)));

    // Tab Lịch trình: ảnh bìa có thanh trên riêng, không có AppBar (TASK-052 FR-T052-1). Ba tab còn lại giữ AppBar.
    if (_tab == 'itinerary') {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: DayPlanView(
          days: trip.days,
          city: trip.destinations.isEmpty ? 'Chuyến mới' : trip.destinations.first.name,
          cityNames: trip.cityNames,
          title: trip.title,
          planName: trip.planName ?? '',
          start: trip.start,
          people: trip.people ?? 1,
          saved: true,
          tripId: trip.id.toString(),
          onTabs: (t) => setState(() => _tab = t),
          onManageTrip: manage,
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(trip.title)),
      body: switch (_tab) {
        'spend' => _SpendTab(trip: trip),
        'memory' => _MemoryTab(trip: trip),
        _ => _NotesTab(trip: trip),
      },
    );
  }
}

/// RD-63 nhánh server (TASK-051 §4): đang tải, có lịch, chưa có lịch, lỗi, chuyến không còn, mất mạng.
class _ServerItinerary extends ConsumerStatefulWidget {
  const _ServerItinerary({
    required this.tripId,
    required this.title,
    required this.city,
    required this.cityNames,
    required this.role,
    required this.readTrip,
    required this.initialTab,
  });

  final String tripId;
  final String? title;
  final String? city;
  final Map<String, String> cityNames;
  final TripRole? role;
  final bool readTrip;
  final String initialTab;

  @override
  ConsumerState<_ServerItinerary> createState() => _ServerItineraryState();
}

class _ServerItineraryState extends ConsumerState<_ServerItinerary> {
  late String _tab = widget.initialTab;

  /// Lịch đã hiện thì đọc lại tên không được thay lịch bằng khung tải: sẽ mất ngày đang chọn.
  bool _planShown = false;

  /// Đọc chuyến khi nơi mở không đưa tên, hoặc sau khi thông tin chuyến có thể đã đổi: tên đọc được thay tên đã đưa.
  late bool _readTrip = widget.readTrip || widget.title == null;

  /// Cộng dồn, không thay: đổi điểm đến thì chuyến có mã mới, còn các ngày của lịch cũ vẫn mang mã cũ.
  late Map<String, String> _cityNames = widget.cityNames;

  @override
  Widget build(BuildContext context) {
    final tripId = widget.tripId;
    final provider = savedItineraryProvider(tripId);
    final value = ref.watch(provider);
    // Đọc chuyến lỗi thì vẫn hiện lịch với tên nơi mở đã đưa; không có tên nào thì ghi "chưa xác định" (BUG-050).
    final tripProvider = itineraryTripProvider((source: AppTripSource.of(AppScope.read(context)), tripId: tripId));
    final named = _readTrip ? ref.watch(tripProvider) : null;
    final naming = widget.title == null && named != null && named.isLoading && !named.hasValue && !_planShown;
    final trip = named?.value;
    final title = trip?.title ?? widget.title;
    // Mở từ lời mời, thông báo, La Cà mà chưa đọc được chuyến: chưa rõ vai trò thì chỉ cho xem.
    final unread = trip == null && (widget.readTrip || widget.title == null);
    final role = trip?.myRole ?? widget.role ?? (unread ? TripRole.unknown : null);
    final city = (trip == null ? null : ItineraryScreen._firstDestination(trip)) ?? widget.city;
    final cityNames = _cityNames = {..._cityNames, ...widget.cityNames, if (trip != null) ...ItineraryScreen._namesOf(trip)};
    final error = value.hasError && !value.isLoading ? value.error : null;
    // Đọc lại lỗi mạng hay máy chủ mà còn lịch đang xem: giữ lịch, chỉ báo là có thể đã cũ.
    ref.listen(provider, (_, next) {
      if (next.isLoading || !next.hasError || !_isTransient(next.error)) return;
      if (next.value?.days.isEmpty ?? true) return;
      final offline = next.error is! ServerFailure;
      final message = offline ? context.l10n.stateOfflineMessage : context.l10n.stateErrorMessage;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    });
    void rereadTrip() {
      ref.invalidate(tripProvider);
      setState(() => _readTrip = true);
    }

    Future<void> openTripInfo() async {
      await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => TripInfoScreen.server(tripId: tripId)));
      // Thông tin chuyến có thể đã đổi trên máy chủ (TASK-026): đọc lại lịch, không giữ bản cũ.
      if (!context.mounted) return;
      ref.invalidate(provider);
      rereadTrip();
    }

    Future<void> openManage() async {
      final navigator = Navigator.of(context);
      final exit = await navigator.push(
        MaterialPageRoute<TripManageExit>(builder: (_) => TripManageScreen(tripId: tripId, title: title)),
      );
      if (!context.mounted) return;
      if (exit == TripManageExit.deleted || exit == TripManageExit.left) return navigator.pop();
      ref.invalidate(provider);
      rereadTrip();
    }

    Future<void> openMembers() async {
      await ref.read(communityNavigatorProvider).openTripMembers(context, tripId, title: title);
      // Vai trò có thể vừa đổi (chuyển quyền Trưởng nhóm).
      if (!context.mounted) return;
      ref.invalidate(provider);
      rereadTrip();
    }

    final noItinerary = _NoItinerary(onTripInfo: role.canManageTrip ? openTripInfo : null);
    // Đang đọc lại thì giữ lịch đang xem. Máy chủ đã báo chuyến hoặc lịch không còn thì bỏ bản cũ, kể cả lúc
    // đang đọc lần nữa.
    final plan = value.error == null || _isTransient(value.error) ? value.value : null;
    final now = ref.watch(itineraryClockProvider)();
    if (plan != null && plan.days.isNotEmpty && !naming) {
      _planShown = true;
      // Nơi gắn được khoản chi ở tab Chi tiêu: mọi hoạt động đang có trong lịch.
      final places = [
        for (final d in plan.days)
          for (final a in d.activities)
            ExpensePlace(activityId: a.id, name: a.place.name, date: a.date, startTime: a.startTime),
      ];
      Future<void> addExpense(DateTime day) async {
        final messenger = ScaffoldMessenger.of(context);
        final added = await openDayExpense(
          context,
          tripId: tripId,
          firstDay: plan.days.first.date,
          lastDay: plan.days.last.date,
          day: day,
          places: places,
          onDenied: rereadTrip,
        );
        if (added == null || !messenger.mounted) return;
        messenger.showSnackBar(SnackBar(content: Text(expenseSavedText(added))));
      }

      // Có lịch: ảnh bìa có thanh trên riêng, không có AppBar (TASK-052 FR-T052-1).
      final view = DayPlanView(
        days: itineraryPlanDays(plan),
        city: city ?? context.l10n.notDetermined,
        cityNames: cityNames,
        title: title,
        planName: '',
        start: plan.days.first.date,
        // `TripSummary` chưa có số người: hiện 1 như dòng "Chưa có số người" của page spec.
        people: 1,
        saved: true,
        tripId: tripId,
        serverBacked: true,
        role: role,
        tab: _tab,
        tabBody: switch (_tab) {
          'itinerary' => null,
          'spend' => ExpenseTab(
            tripId: tripId,
            firstDay: plan.days.first.date,
            lastDay: plan.days.last.date,
            places: places,
            canEdit: role.canEditItinerary,
            canSetBudget: role.canManageTrip,
            onDenied: rereadTrip,
          ),
          _ => _TabSoon(tab: _tab),
        },
        onTabs: (tab) => setState(() => _tab = tab),
        onManageTrip: openManage,
        onMembers: openMembers,
        onAddExpense: role.canEditItinerary && ref.watch(expenseAvailableProvider) ? addExpense : null,
        // FR-T123-3: lịch không lệch và còn ngày sau hôm nay.
        onOptimize: !plan.isMismatched && hasUpcomingDay(plan, now) ? () => openOptimize(context, tripId) : null,
        onOpenLeg: (activityId) {
          final day = plan.days.where((d) => d.activities.any((a) => a.id == activityId)).firstOrNull;
          if (day != null) showLegSheet(context, day: day, activityId: activityId);
        },
      );
      return Scaffold(
        backgroundColor: AppColors.background,
        // Luôn bọc Stack để đổi tab không mất ngày đang chọn.
        body: Stack(
          children: [
            view,
            // Nút "+" của tab Chi tiêu, đúng chỗ nút cộng của tab Lịch trình. Nằm trong thân để câu báo đè lên nút như
            // tab kia, không bị nút che (BUG-065).
            if (_tab == 'spend' && role.canEditItinerary)
              Positioned(
                right: AppSpace.s4,
                bottom: AppSpace.s4,
                child: ExpenseAddButton(
                  tripId: tripId,
                  firstDay: plan.days.first.date,
                  lastDay: plan.days.last.date,
                  places: places,
                  onDenied: rereadTrip,
                ),
              ),
          ],
        ),
      );
    }
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(title ?? (naming ? '' : context.l10n.notDetermined))),
      body: switch (error) {
        ApiFailure(code: 'ITINERARY_NOT_FOUND') => noItinerary,
        ApiFailure(code: 'TRIP_NOT_FOUND') => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(context.l10n.tripNotFound, style: AppTypography.body, textAlign: TextAlign.center),
          ),
        ),
        _ => AsyncStateView(
          // Có lịch mà tên chưa về: vẫn là đang tải.
          value: naming && plan != null ? const AsyncLoading() : value,
          isEmpty: (_) => false,
          onRetry: () {
            ref.invalidate(provider);
            ref.invalidate(tripProvider);
          },
          // Lịch không có ngày nào cũng là chuyến chưa có lịch: cùng khối với `ITINERARY_NOT_FOUND`.
          // Lịch có ngày đã vẽ ở nhánh trên.
          data: (_) => noItinerary,
        ),
      },
    );
  }
}

/// Tab chưa có API trên máy chủ (B-35): trạng thái rỗng theo RD-11, không nhận dữ liệu chưa lưu được.
class _TabSoon extends StatelessWidget {
  const _TabSoon({required this.tab});

  final String tab;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (icon, title, message) = switch (tab) {
      'memory' => (AppIcons.camera, l10n.tripMemoryEmpty, l10n.tripMemoryEmptyHint),
      _ => (Icons.sticky_note_2_outlined, l10n.tripNotesEmpty, l10n.tripNotesEmptyHint),
    };
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.s5),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: AppColors.textMuted),
            const SizedBox(height: AppSpace.s3),
            Text(title, style: AppTypography.titleMd, textAlign: TextAlign.center),
            const SizedBox(height: AppSpace.s1),
            Text(
              message,
              style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpace.s3),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.s3, vertical: AppSpace.s1),
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(AppMetrics.pill),
              ),
              child: Text(l10n.quickSoon, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
            ),
          ],
        ),
      ),
    );
  }
}

/// Mất mạng, quá giờ, 5xx: lịch đã đọc vẫn dùng được, khác với máy chủ trả lời là không còn.
bool _isTransient(Object? error) => error is OfflineFailure || error is NetworkFailure || error is ServerFailure;

/// Khối "chuyến chưa có lịch" hiện có của RD-63: biểu tượng, câu, nút Thông tin chuyến (chỉ Trưởng nhóm).
class _NoItinerary extends StatelessWidget {
  const _NoItinerary({required this.onTripInfo});

  final VoidCallback? onTripInfo;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.event_note, size: 48, color: AppColors.textMuted),
          const SizedBox(height: 12),
          Text(L10n.tripIdle, style: AppTypography.body.copyWith(fontWeight: FontWeight.w600)),
          if (onTripInfo != null) ...[
            const SizedBox(height: 12),
            FilledButton(onPressed: onTripInfo, child: const Text(L10n.infoTripInfo)),
          ],
        ],
      ),
    ),
  );
}

/// RD-22 rút gọn: đã chi trên ngân sách, còn lại, cảnh báo 80% và 100%.
class _SpendTab extends StatelessWidget {
  const _SpendTab({required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    // Tổng ước tính từ lịch trình (giá vé + bữa ăn mẫu), chưa có khoản chi thật.
    final spent = trip.days.fold<int>(0, (t, d) => t + d.stops.fold(0, (x, s) => x + (s.entryFee ?? (s.kind == StopKind.eat ? 80000 : 30000))));
    final budget = trip.budget;
    final ratio = budget == null ? 0.0 : (spent / budget).clamp(0.0, 1.0);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.md),
            boxShadow: AppShadows.card,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Đã chi (ước tính)', style: AppTypography.captionSm.copyWith(color: AppColors.textSecondary)),
              const SizedBox(height: 4),
              Text(money(spent), style: AppTypography.titleLg),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(AppMetrics.pill),
                child: LinearProgressIndicator(
                  value: ratio,
                  minHeight: 8,
                  backgroundColor: AppColors.primaryContainer,
                  color: ratio >= 1 ? AppColors.warning : AppColors.primary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                budget == null
                    ? 'Chưa có ngân sách cho chuyến này'
                    : ratio >= 1
                        ? 'Đã hết ngân sách · vượt ${money(spent - budget)}'
                        : 'Còn lại ${money(budget - spent)} / ${money(budget)}',
                style: AppTypography.bodySm.copyWith(color: ratio >= 1 ? AppColors.warning : AppColors.textSecondary),
              ),
            ],
          ),
        ),
        if (ratio >= 0.8)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: AppBanner(
              tone: AppBannerTone.warning,
              text: ratio >= 1 ? 'Đã dùng hết ngân sách của chuyến đi.' : 'Đã dùng 80% ngân sách của chuyến đi.',
            ),
          ),
        Padding(
          padding: const EdgeInsets.only(top: 24),
          child: Text(
            'Ghi, sửa, xoá khoản chi và chia tiền giữa các thành viên sẽ làm ở RD-22 đầy đủ.',
            style: AppTypography.bodySm.copyWith(color: AppColors.textMuted),
          ),
        ),
      ],
    );
  }
}

/// RD-11 tab Kỷ niệm: chưa có ảnh thì hướng dẫn, có thì lưới ảnh.
class _MemoryTab extends StatelessWidget {
  const _MemoryTab({required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(AppRadius.lg)),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton.filledTonal(
                    onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Chọn ảnh từ máy: cần plugin ảnh, sẽ nối sau.')),
                    ),
                    icon: const Icon(Icons.photo_library_outlined),
                    tooltip: 'Chọn ảnh từ máy',
                  ),
                  const SizedBox(width: 12),
                  IconButton.filled(
                    onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Chụp ảnh: cần quyền camera, sẽ nối sau.')),
                    ),
                    icon: const Icon(Icons.camera_alt),
                    tooltip: 'Chụp ảnh',
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text('Thêm ảnh cho chuyến đi', style: AppTypography.body.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text(
                'Chụp ngay hoặc chọn ảnh có sẵn. Mỗi ảnh có tiêu đề và lời kể riêng.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textMuted),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// RD-11 tab Ghi chú: một ô gõ, nút trái đổi giữa ghi chú và việc cần làm.
class _NotesTab extends StatefulWidget {
  const _NotesTab({required this.trip});

  final Trip trip;

  @override
  State<_NotesTab> createState() => _NotesTabState();
}

class _NotesTabState extends State<_NotesTab> {
  final _items = <(String, bool, bool)>[]; // nội dung, là việc cần làm, đã xong
  final _input = TextEditingController();
  bool _task = false;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _add() {
    final text = _input.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _items.add((text, _task, false));
      _input.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final todo = _items.where((x) => x.$2).toList();
    final txt = _items.where((x) => !x.$2).toList();
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (_items.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 64),
                  child: Column(
                    children: [
                      Icon(Icons.sticky_note_2_outlined, size: 48, color: AppColors.textMuted),
                      const SizedBox(height: 12),
                      Text('Chưa có ghi chú nào', style: AppTypography.body.copyWith(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 4),
                      Text('Ghi điều cần nhớ, hoặc lập danh sách việc cần làm.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.textMuted)),
                    ],
                  ),
                ),
              if (todo.isNotEmpty) ...[
                Text(
                  'Việc cần làm · Xong ${todo.where((x) => x.$3).length}/${todo.length}',
                  style: AppTypography.body.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                for (final item in todo)
                  CheckboxListTile(
                    value: item.$3,
                    onChanged: (_) => setState(() {
                      final i = _items.indexOf(item);
                      _items[i] = (item.$1, item.$2, !item.$3);
                    }),
                    title: Text(item.$1, style: TextStyle(decoration: item.$3 ? TextDecoration.lineThrough : null)),
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                  ),
              ],
              if (txt.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text('Ghi chú', style: AppTypography.body.copyWith(fontWeight: FontWeight.w700)),
                for (final item in txt)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.sticky_note_2_outlined),
                    title: Text(item.$1),
                  ),
              ],
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Container(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
            decoration: BoxDecoration(
              color: AppColors.surface,
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: Row(
              children: [
                IconButton(
                  onPressed: () => setState(() => _task = !_task),
                  isSelected: _task,
                  tooltip: 'Thêm việc cần làm',
                  icon: const Icon(Icons.checklist),
                ),
                Expanded(
                  child: TextField(
                    controller: _input,
                    onChanged: (_) => setState(() {}),
                    onSubmitted: (_) => _add(),
                    decoration: InputDecoration(
                      hintText: _task ? 'Thêm việc cần làm' : 'Viết ghi chú',
                      border: InputBorder.none,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: _input.text.trim().isEmpty ? null : _add,
                  tooltip: 'Thêm',
                  icon: const Icon(Icons.send),
                  color: AppColors.primary,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
