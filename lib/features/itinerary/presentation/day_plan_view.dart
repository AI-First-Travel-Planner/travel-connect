import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/l10n_context.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../../../core/shared/trip_list/domain/trip_manage.dart';
import '../../../core/models/models.dart';
import '../../../app/shell/placeholder_screen.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_icons.dart';
import '../../../core/design_system/tokens/app_overlay.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/place_image.dart';
import '../../assistant/presentation/assistant_screen.dart';
import '../../map/presentation/trip_map_screen.dart';
import '../../share/presentation/share_trip_sheet.dart';
import '../../trip_export/presentation/export_sheet.dart';
import '../domain/itinerary.dart' show ActivityKind, UnscheduledSuggestion;
import '../domain/itinerary_save.dart';
import '../domain/itinerary_sheet_mapper.dart';
import '../state/activity_detail_controller.dart';
import '../state/add_to_itinerary_controller.dart';
import '../state/itinerary_optimize_controller.dart';
import '../state/saved_itinerary_controller.dart';
import 'activity_detail_screen.dart';
import 'add_to_itinerary_sheet.dart';
import 'cost_estimate_screen.dart';
import 'stay_choices_section.dart';
import 'unscheduled_section.dart';

/// Khung chung của màn lịch từng ngày (RD-63), dùng cho hai lúc:
/// [saved] = false là phương án đang xem/sửa (detail), true là lịch trình đã lưu (itinerary).
class DayPlanView extends StatefulWidget {
  const DayPlanView({
    super.key,
    required this.days,
    required this.city,
    required this.planName,
    required this.start,
    required this.people,
    required this.saved,
    this.onTabs,
    this.coverKey,
    this.onChoose,
    this.choosing = false,
    this.onRedo,
    this.tripId,
    this.serverBacked = false,
    this.title,
    this.onManageTrip,
    this.onCostEstimate,
    this.onOptimize,
  });

  final List<PlanDay> days;
  final String city;
  final String planName;
  final DateTime start;
  final int people;
  final bool saved;

  /// Bấm tab Lịch trình / Chi tiêu / Kỷ niệm / Ghi chú (chỉ lịch đã lưu).
  final ValueChanged<String>? onTabs;
  final String? coverKey;

  /// Chọn lịch này / lên lịch lại từ màn đang xem phương án.
  final VoidCallback? onChoose;
  final VoidCallback? onRedo;

  /// Đang gửi lựa chọn: khoá nút "Chọn lịch này", có vòng chờ.
  final bool choosing;

  /// Có khi là lịch đã lưu: bấm một nơi mở RD-57 (TASK-028).
  final String? tripId;

  /// Lịch đọc từ máy chủ, đã lưu (TASK-051) hoặc phương án đang xem (BUG-024): sửa thẳng trên
  /// màn này chỉ báo "chưa hỗ trợ" và giữ nguyên lịch; RD-57 ẩn các hàng chưa có dữ liệu. Lịch đã lưu thì thêm nơi
  /// (TASK-032) và sửa trong RD-57 (TASK-120) ghi được.
  final bool serverBacked;

  /// Tên chuyến hiện trên thanh trên khi đã cuộn qua ảnh bìa; vắng thì dùng [city].
  final String? title;

  /// Mục "Quản lý chuyến đi" của menu chuyến (RD-31); `null` thì ẩn mục (TASK-052 §11 Q1).
  final VoidCallback? onManageTrip;

  /// Nút "Chi phí ước tính" trên thanh trên của phương án đang xem (RD-63e, TASK-097); `null` thì ẩn nút.
  final VoidCallback? onCostEstimate;

  /// Nút "Tối ưu" ở chân lịch đã lưu (RD-65, TASK-123): mở RD-65, trả kết quả khi đã áp dụng. `null` thì ẩn nút.
  final Future<OptimizeApplied?> Function()? onOptimize;

  @override
  State<DayPlanView> createState() => DayPlanViewState();
}

class DayPlanViewState extends State<DayPlanView> {
  int _day = 0;

  ProviderSubscription<PendingNotices>? _notices;

  /// Đóng snackbar RD-65h đúng lúc bản hoàn tác hết hạn (TASK-123 FR-T123-6).
  Timer? _undoExpiry;

  /// Lịch đã lưu trên máy chủ: thêm nơi ghi thật.
  bool get _canAdd => widget.saved && widget.serverBacked && widget.tripId != null;

  @override
  void initState() {
    super.initState();
    if (!_canAdd) return;
    // Sau khung hình đầu mới có ScaffoldMessenger để báo.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _notices = ProviderScope.containerOf(
        context,
        listen: false,
      ).listen(itineraryNoticeProvider(widget.tripId!), (_, _) => _showNotice(), fireImmediately: true);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Tấm hay màn che phía trên vừa đóng: nói nốt những gì đang chờ.
    if (_canAdd && (ModalRoute.of(context)?.isCurrent ?? true)) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _showNotice());
    }
  }

  @override
  void dispose() {
    _notices?.close();
    _undoExpiry?.cancel();
    super.dispose();
  }

  var _takingNotices = false;

  /// Lần lưu chưa rõ được giải quyết khi không còn tấm nào để báo (TASK-032 §6 luật 6). Đang bị tấm hay màn
  /// khác che thì người dùng không thấy câu báo: giữ lại, chưa lấy.
  void _showNotice() {
    if (!mounted || _takingNotices || !(ModalRoute.of(context)?.isCurrent ?? true)) return;
    final tripId = widget.tripId!;
    final container = ProviderScope.containerOf(context, listen: false);
    final queue = container.read(itineraryNoticeProvider(tripId).notifier);
    // Lấy ra cũng làm provider báo đổi, gọi lại hàm này.
    _takingNotices = true;
    final notices = <SaveNotice>[];
    for (var notice = queue.take(); notice != null; notice = queue.take()) {
      notices.add(notice);
    }
    _takingNotices = false;

    final l10n = context.l10n;
    final bars = [
      for (final notice in notices)
        ?switch (notice) {
          SaveConfirmed(:final record) => SnackBar(
            content: Text(l10n.itineraryAddedEarlier(record.placeName, dayMonth(record.date), clock(record.startTime))),
          ),
          // Đã đối chiếu xong trong lúc câu còn chờ thì bỏ.
          SaveStillUnclear(:final record) when container.read(unclearSavesProvider(tripId)).contains(record) =>
            SnackBar(
              content: Text(l10n.itineraryAddUnclear(record.placeName)),
              action: SnackBarAction(label: L10n.reload, onPressed: () => _recheck(container, tripId, record)),
            ),
          SaveStillUnclear() => null,
        },
    ];
    if (bars.isEmpty) return;
    // Câu mới thay câu "Chưa rõ" cũ còn đang hiện.
    final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
    bars.forEach(messenger.showSnackBar);
  }

  /// "Tải lại" trên câu "Chưa rõ": lần đọc thấy đã vào lịch thì câu chờ báo tự hiện.
  Future<void> _recheck(ProviderContainer container, String tripId, UnclearSave record) async {
    final outcome = await container.read(addToItineraryProvider(tripId)).sheetClosed(record.key, null);
    if (outcome case AddStay(record: final unclear?)) {
      container.read(itineraryNoticeProvider(tripId).notifier).stillUnclear(unclear);
    }
  }

  /// Nút cộng và nút của ngày trống: lịch máy chủ đi RD-63l → RD-18, còn lại giữ tấm cũ.
  Future<void> _addActivity() async {
    if (!_canAdd) return _addActivitySheet();
    final date = _current.date;
    final type = await showAddMenu(context);
    if (type == null || !mounted) return;
    final outcome = await showAddPlaceSheet(
      context,
      tripId: widget.tripId!,
      tripName: widget.title ?? widget.city,
      date: date,
      type: type,
    );
    _afterAdd(outcome);
  }

  /// "Đưa vào lịch" ở mục "Chưa xếp giờ": mở thẳng tấm chọn ngày giờ RD-63m cho nơi đó (TASK-088 FR-T088-3).
  Future<void> _addSuggestion(UnscheduledSuggestion suggestion) async {
    if (!_canAdd) return;
    final outcome = await showAddPlaceSheet(
      context,
      tripId: widget.tripId!,
      tripName: widget.title ?? widget.city,
      date: _current.date,
      type: ActivityKind.attraction,
      suggestion: suggestion,
    );
    _afterAdd(outcome);
  }

  /// Đã thêm được một nơi: sang ngày của nơi đó và báo.
  void _afterAdd(AddOutcome? outcome) {
    if (!mounted || outcome is! AddDone) return;
    final record = outcome.record;
    ProviderScope.containerOf(context, listen: false).read(itineraryNoticeProvider(widget.tripId!).notifier).clear();
    final index = _days.indexWhere((d) => isSameDate(d.date, record.date));
    if (index >= 0) setState(() => _day = index);
    final day = dayMonth(record.date);
    _snack(
      outcome.asChosen
          ? context.l10n.itineraryAdded(day)
          : context.l10n.itineraryAddedEarlier(record.placeName, day, clock(record.startTime)),
    );
  }

  List<PlanDay> get _days => widget.days;
  PlanDay get _current => _days[_day.clamp(0, _days.length - 1)];

  DateTime _dateOf(int i) => widget.start.add(Duration(days: i));
  String _dayName(int i) =>
      widget.saved ? '${_dateOf(i).day} ${monthName(_dateOf(i))}' : '${L10n.dayN} ${i + 1}';

  static const _legMinutes = 15;

  /// Lịch trên máy chủ chưa sửa được (TASK-051 FR-T051-5): báo rồi trả `true` để bỏ thao tác.
  bool _blockedEdit() {
    if (!widget.serverBacked) return false;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(context.l10n.itineraryEditUnsupported)));
    return true;
  }

  /// RD-57: sửa đi qua repository, lịch máy chủ thì qua [savedItineraryProvider]; khi quay lại vẽ lại từ dữ liệu đã đổi, kết quả xoá hiện kèm Hoàn tác.
  Future<void> _openDetail(Stop s) async {
    final tripId = widget.tripId!;
    final result = await Navigator.of(context).push<ActivityDetailResult>(
      MaterialPageRoute(
        builder: (_) => ActivityDetailScreen(
          tripId: tripId,
          activityId: s.activityId ?? '${s.id}',
          city: widget.city,
          serverBacked: widget.serverBacked,
        ),
      ),
    );
    if (!mounted) return;
    setState(() {});
    if (result == null) return;
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final container = ProviderScope.containerOf(context, listen: false);
    showUndoSnack(
      messenger,
      container.read(itineraryEditorProvider(tripId).notifier),
      message: result.message,
      token: result.undoToken,
      serverBacked: widget.serverBacked,
      onUndone: (undone) {
        if (mounted) setState(() {});
        if (undone case Err(:final failure)) {
          showUndoFailure(
            messenger,
            l10n,
            failure,
            reload: () => container.read(savedItineraryProvider(tripId).notifier).reload(),
          );
        }
      },
    );
  }

  List<String> _warnings(Stop s, List<Stop> day) {
    final clash = day.where((x) => x.id != s.id && s.time < x.time + x.length && x.time < s.time + s.length).map((x) => x.name);
    return [
      for (final c in clash) '${L10n.clash} $c',
      if (s.time + s.length > 22 * 60) 'Hoạt động kết thúc sau 22:00',
    ];
  }

  void _editStop(Stop s) {
    if (widget.saved && widget.tripId != null) {
      _openDetail(s);
      return;
    }
    if (_blockedEdit()) return;
    setState(() {
      final day = _current.stops;
      final index = day.indexOf(s);
      showAppSheet<void>(
        context: context,
        child: _EditStopSheet(
          stop: s,
          dayName: _dayName(_day),
          canUp: index > 0,
          canDown: index < day.length - 1,
          warnings: () => _warnings(s, day),
          onOpenHours: () => ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Giờ mở cửa lấy từ dữ liệu địa điểm: sẽ nối backend.')),
          ),
          onChanged: () => setState(() {}),
          onPin: () => setState(() => s.pinned = !s.pinned),
          onMove: (by) => setState(() {
            final x = day.removeAt(index);
            day.insert((index + by).clamp(0, day.length), x);
          }),
          onDelete: () {
            setState(() => day.remove(s));
            Navigator.of(context).pop();
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã xoá')));
          },
        ),
      );
    });
  }

  void _swapStop(Stop s) {
    if (s.kind != StopKind.eat || _blockedEdit()) return;
    final alternatives = ['Cao lầu Cô Sáu', 'Cơm gà Bà Lành', 'Mì Quảng Chú Năm', 'Bánh khọt Dì Tư']
        .where((n) => n != s.name)
        .toList();
    showAppSheet<void>(
      context: context,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(L10n.whereEat, style: AppTypography.titleMd)),
                IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
              ],
            ),
            for (final a in alternatives)
              ListTile(
                leading: Icon(Icons.restaurant, color: AppColors.primary),
                title: Text(a),
                onTap: () {
                  setState(() => s
                    ..name = a
                    ..mine = true);
                  Navigator.pop(context);
                },
              ),
          ],
        ),
      ),
    );
  }

  void _addDay() {
    if (_blockedEdit()) return;
    setState(() {
      _days.add(PlanDay(date: _dateOf(_days.length), stops: []));
      _day = _days.length - 1;
    });
  }

  void _removeDay() {
    if (_blockedEdit()) return;
    setState(() {
      _days.removeAt(_day);
      if (_days.isEmpty) _days.add(PlanDay(date: _dateOf(0), stops: []));
      _day = (_day - 1).clamp(0, _days.length - 1);
    });
  }

  void _dayMenu() {
    if (_blockedEdit()) return;
    final one = _days.length < 2;
    showAppSheet<void>(
      context: context,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.arrow_upward),
              title: const Text(L10n.addDayBefore),
              onTap: () {
                setState(() {
                  _days.insert(_day, PlanDay(date: _dateOf(_day), stops: []));
                });
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.arrow_downward),
              title: const Text(L10n.addDayAfter),
              onTap: () {
                setState(() {
                  _days.insert(_day + 1, PlanDay(date: _dateOf(_day + 1), stops: []));
                  _day += 1;
                });
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.swap_vert),
              title: const Text(L10n.moveDayTo),
              enabled: !one,
              onTap: () {
                Navigator.pop(context);
                _moveDaySheet();
              },
            ),
            ListTile(
              leading: const Icon(Icons.sort),
              title: const Text(L10n.sortDays),
              enabled: !one,
              onTap: () {
                Navigator.pop(context);
                _sortDaysSheet();
              },
            ),
            ListTile(
              leading: Icon(Icons.delete_outline, color: AppColors.error),
              title: Text(L10n.deleteDay, style: TextStyle(color: AppColors.error)),
              enabled: !one,
              onTap: () async {
                Navigator.pop(context);
                final ok = await showAppDialog(
                  context: context,
                  title: '${L10n.deleteDayTitle} (${_dayName(_day)})',
                  message: L10n.deleteDayBody,
                  confirm: L10n.delete,
                  destructive: true,
                );
                if (ok == true && mounted) _removeDay();
              },
            ),
          ],
        ),
      ),
    );
  }

  void _moveDaySheet() {
    showAppSheet<void>(
      context: context,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < _days.length; i++)
              if (i != _day)
                ListTile(
                  title: Text('${L10n.dayN} ${i + 1}'),
                  subtitle: Text('${_days[i].stops.length} ${L10n.activities}'),
                  onTap: () {
                    setState(() {
                      final x = _days.removeAt(_day);
                      _days.insert(i, x);
                      _day = i;
                    });
                    Navigator.pop(context);
                  },
                ),
          ],
        ),
      ),
    );
  }

  void _sortDaysSheet() {
    showAppSheet<void>(
      context: context,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Các ngày của chuyến đi', style: AppTypography.titleMd),
            const SizedBox(height: 8),
            for (var i = 0; i < _days.length; i++)
              Row(
                children: [
                  Expanded(
                    child: Text('${L10n.dayN} ${i + 1} · ${_days[i].stops.length} ${L10n.activities}'),
                  ),
                  IconButton(
                    onPressed: i == 0 ? null : () => setState(() {
                      final x = _days.removeAt(i);
                      _days.insert(i - 1, x);
                      if (_day == i) _day = i - 1;
                    }),
                    icon: const Icon(Icons.keyboard_arrow_up),
                    tooltip: 'Đưa ngày ${i + 1} lên',
                  ),
                  IconButton(
                    onPressed: i == _days.length - 1 ? null : () => setState(() {
                      final x = _days.removeAt(i);
                      _days.insert(i + 1, x);
                      if (_day == i) _day = i + 1;
                    }),
                    icon: const Icon(Icons.keyboard_arrow_down),
                    tooltip: 'Đưa ngày ${i + 1} xuống',
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  void _addActivitySheet() {
    if (_blockedEdit()) return;
    final ideas = ['Cà phê ven sông', 'Chợ đêm', 'Bảo tàng địa phương', 'Bãi biển'];
    showAppSheet<void>(
      context: context,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${L10n.addActivity} ${_day + 1}', style: AppTypography.titleMd),
            const SizedBox(height: 8),
            for (final t in ideas)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.add_circle_outline, color: AppColors.primary),
                title: Text(t),
                onTap: () {
                  setState(() {
                    final last = _current.stops.isEmpty ? null : _current.stops.last;
                    _current.stops.add(Stop(
                      id: DateTime.now().microsecondsSinceEpoch,
                      name: t,
                      time: last == null ? 540 : (last.time + last.length + _legMinutes).clamp(0, 1320),
                      length: 60,
                      kind: StopKind.spot,
                      address: 'Trung tâm, Việt Nam',
                    ));
                  });
                  Navigator.pop(context);
                },
              ),
          ],
        ),
      ),
    );
  }

  /// RD-63 → RD-56 (FR-T086-5). Chỉ lịch đã lưu trên máy chủ có bản đồ; chuyến chỉ có trong máy báo "chưa có bản đồ";
  /// phương án đang xem giữ câu báo cũ vì staging chưa có endpoint bản đồ cho phương án.
  void _openMap() {
    final tripId = widget.tripId;
    if (!widget.saved) {
      _snack(context.l10n.mapPlanOptionNoMap);
      return;
    }
    if (!widget.serverBacked || tripId == null) {
      _snack(context.l10n.mapNoMapForTrip);
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TripMapScreen(
          tripId: tripId,
          title: widget.city,
          initialDate: _dateOf(_day),
          onOpenActivity: (activityId) => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => ActivityDetailScreen(
                tripId: tripId,
                activityId: activityId,
                city: widget.city,
                serverBacked: widget.serverBacked,
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _snack(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  void _openPlaceholder(String code, String title) => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => PlaceholderScreen(code: code, title: title)),
      );

  /// RD-28 theo chuyến khi lịch đã lưu trên máy chủ; chưa có `tripId` thì hỏi chung (TASK-121 FR-T121-6, §11 A4).
  /// Cuộc theo chuyến được áp đề xuất vào lịch này; RD-28 đóng bằng "Xem lịch trình" thì chuyển sang ngày có thay đổi
  /// đầu tiên, `null` thì giữ tab (TASK-122 FR-T122-6).
  Future<void> _openAskLaCa() async {
    final tripId = widget.tripId;
    final onServer = widget.saved && widget.serverBacked && tripId != null;
    final container = ProviderScope.containerOf(context, listen: false);
    final result = await Navigator.of(context).push<Object?>(
      MaterialPageRoute<Object?>(
        builder: (_) => onServer
            ? AssistantScreen(
                tripId: tripId,
                destinationName: widget.city,
                applier: ItineraryProposalApplier(() => container.read(savedItineraryProvider(tripId).notifier)),
              )
            : const AssistantScreen(),
      ),
    );
    if (!mounted || result is! DateTime) return;
    final index = _days.indexWhere((d) => isSameDate(d.date, result));
    if (index >= 0) setState(() => _day = index);
  }

  /// Xuất lịch đang xem (TASK-041): chụp một lần từ lịch đã đọc, không gọi thêm API.
  Future<void> _openExport() async {
    final l10n = context.l10n;
    final container = ProviderScope.containerOf(context, listen: false);
    final itinerary = container.read(savedItineraryProvider(widget.tripId!)).value;
    if (itinerary == null || itinerary.days.isEmpty) {
      _snack(l10n.stateErrorMessage);
      return;
    }
    // RD-63 truyền nhãn "chưa xác định" khi thiếu nơi đến.
    final city = widget.city == l10n.notDetermined ? null : widget.city;
    await showExportSheet(context, itinerarySheetFrom(itinerary, title: widget.title, city: city));
  }

  /// Tấm Chia sẻ chuyến đi (RD-14) của lịch đang xem.
  Future<void> _openShare(String tripId) async {
    final l10n = context.l10n;
    final container = ProviderScope.containerOf(context, listen: false);
    // Lịch lệch với chuyến thì ngày của lịch không phải ngày của chuyến: để trống, không hiện sai.
    final mismatched = container.read(savedItineraryProvider(tripId)).value?.isMismatched ?? false;
    String isoDate(DateTime date) => date.toIso8601String().substring(0, 10);
    final exit = await showShareTripSheet(
      context,
      TripSummary(
        id: tripId,
        title: widget.title,
        // RD-63 truyền nhãn "chưa xác định" khi thiếu nơi đến.
        destinations: widget.city == l10n.notDetermined
            ? null
            : [TripDestinationRef(destinationId: '', name: widget.city, order: 1)],
        startDate: mismatched ? null : isoDate(_days.first.date),
        endDate: mismatched ? null : isoDate(_days.last.date),
        calendarDays: mismatched ? null : _days.length,
        membership: const TripMembership(status: MembershipStatus.active),
      ),
    );
    if (!mounted || exit != ShareSheetExit.tripGone) return;
    _snack(l10n.tripNotFound);
    container.invalidate(savedItineraryProvider(tripId));
  }

  /// Menu ba chấm của chuyến (TASK-052 §11 Q1): mục chưa có màn mở màn chờ; "Quản lý chuyến đi" chỉ có khi
  /// có [DayPlanView.onManageTrip].
  Future<void> _openTripMenu(BuildContext anchor) async {
    final l10n = context.l10n;
    final box = anchor.findRenderObject()! as RenderBox;
    final overlay = Overlay.of(context).context.findRenderObject()! as RenderBox;
    final position = RelativeRect.fromRect(
      Rect.fromPoints(
        box.localToGlobal(box.size.bottomLeft(Offset.zero), ancestor: overlay),
        box.localToGlobal(box.size.bottomRight(Offset.zero), ancestor: overlay),
      ),
      Offset.zero & overlay.size,
    );
    final manage = widget.onManageTrip;
    final picked = await showMenu<String>(
      context: context,
      position: position,
      items: [
        PopupMenuItem(value: 'RD-64', child: Text(l10n.itineraryMenuEstimate)),
        PopupMenuItem(value: 'RD-14', child: Text(l10n.itineraryMenuShare)),
        PopupMenuItem(value: 'RD-13', child: Text(l10n.itineraryMenuMembers)),
        if (manage != null) PopupMenuItem(value: 'RD-31', child: Text(l10n.itineraryMenuManage)),
        if (_canAdd && _days.isNotEmpty) PopupMenuItem(value: 'RD-16', child: Text(l10n.itineraryMenuExport)),
      ],
    );
    if (!mounted) return;
    switch (picked) {
      case 'RD-64':
        final tripId = widget.tripId;
        // Chi phí tính ở máy chủ, chuyến cục bộ chưa có.
        if (widget.serverBacked && tripId != null) {
          await Navigator.of(
            context,
          ).push(MaterialPageRoute<void>(builder: (_) => CostEstimateScreen(tripId: tripId)));
        } else {
          _openPlaceholder('RD-64', l10n.itineraryMenuEstimate);
        }
      case 'RD-14':
        final tripId = widget.tripId;
        // Mức chia sẻ nằm ở máy chủ, chuyến cục bộ chưa có.
        if (widget.serverBacked && tripId != null) {
          await _openShare(tripId);
        } else {
          _openPlaceholder('RD-14', l10n.itineraryMenuShare);
        }
      case 'RD-13':
        _openPlaceholder('RD-13', l10n.itineraryMenuMembers);
      case 'RD-31':
        manage?.call();
      case 'RD-16':
        await _openExport();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final day = _current;
    final cover = widget.coverKey ?? PlaceImage.keyFor(widget.city);
    final end = widget.start.add(Duration(days: _days.length - 1));
    final tabs = widget.saved ? widget.onTabs : null;

    return Column(
      children: [
        Expanded(
          child: Stack(
            children: [
              CustomScrollView(
                slivers: [
                  SliverPersistentHeader(
                    pinned: true,
                    delegate: _CoverHeader(
                      topInset: MediaQuery.paddingOf(context).top,
                      title: widget.title ?? widget.city,
                      city: widget.city,
                      planName: widget.planName,
                      cover: cover,
                      range: widget.saved ? dateRange(widget.start, end) : '${_days.length} ngày',
                      people: widget.people,
                      activities: _days.fold(0, (t, d) => t + d.stops.length),
                      onBack: () => Navigator.of(context).maybePop(),
                      onMap: _openMap,
                      onAskLaCa: widget.saved ? _openAskLaCa : null,
                      onTripMenu: widget.saved ? _openTripMenu : null,
                      onCostEstimate: widget.saved ? null : widget.onCostEstimate,
                      onTab: tabs,
                    ),
                  ),
                  if (widget.saved)
                    SliverToBoxAdapter(
                      child: InkWell(
                        onTap: () => _snack(l10n.itineraryDescriptionUnsupported),
                        child: ConstrainedBox(
                          // Vùng chạm ≥ 48dp (rule 04).
                          constraints: const BoxConstraints(minHeight: AppSize.touchMin),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s3, AppSpace.s4, AppSpace.s1),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                l10n.itineraryAddDescription,
                                style: AppTypography.body.copyWith(color: AppColors.textMuted),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  SliverToBoxAdapter(child: _dayRow()),
                  if (day.stops.isEmpty)
                    SliverToBoxAdapter(child: _emptyDay())
                  else
                    SliverList.list(
                      children: [
                        for (var i = 0; i < day.stops.length; i++)
                          _StopRow(
                            key: ValueKey('rd63-stop-$i'),
                            stop: day.stops[i],
                            first: i == 0,
                            city: widget.city,
                            warnings: _warnings(day.stops[i], day.stops),
                            onTap: () => _editStop(day.stops[i]),
                            onSwap: day.stops[i].kind == StopKind.eat ? () => _swapStop(day.stops[i]) : null,
                          ),
                      ],
                    ),
                  // Chuyến cục bộ không có lựa chọn của máy chủ (TASK-096 AC-07).
                  if (widget.serverBacked)
                    SliverToBoxAdapter(child: StayChoicesSection(dining: day.dining, lodging: day.lodging)),
                  // Chỉ lịch đã lưu trên máy chủ (TASK-088 §1); mục đọc thẳng lịch đã lưu, rỗng thì ẩn.
                  if (_canAdd)
                    SliverToBoxAdapter(
                      child: Consumer(
                        builder: (context, ref, _) => UnscheduledSection(
                          suggestions:
                              ref.watch(savedItineraryProvider(widget.tripId!)).value?.unscheduledSuggestions ??
                              const [],
                          variant: UnscheduledVariant.page,
                          onPick: _addSuggestion,
                        ),
                      ),
                    ),
                  if (!widget.saved && _days.isNotEmpty) SliverToBoxAdapter(child: _planFooter()),
                  if (widget.saved && widget.onOptimize != null && widget.tripId != null)
                    SliverToBoxAdapter(child: _optimizeFooter()),
                  // Chừa chỗ cho nút cộng nổi để không che dòng cuối.
                  const SliverToBoxAdapter(child: SizedBox(height: 96)),
                ],
              ),
              Positioned(
                right: AppSpace.s4,
                bottom: AppSpace.s4,
                child: FloatingActionButton(
                  heroTag: null,
                  onPressed: _addActivity,
                  tooltip: l10n.itineraryAddToDay(_day + 1),
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.onPrimary,
                  shape: const CircleBorder(),
                  child: const Icon(AppIcons.plus, size: 28),
                ),
              ),
            ],
          ),
        ),
        if (!widget.saved)
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              decoration: BoxDecoration(
                color: AppColors.surface,
                boxShadow: AppShadows.sheet,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: AppButton(
                      label: L10n.redo,
                      icon: Icons.auto_awesome,
                      variant: AppButtonVariant.tonal,
                      onPressed: widget.onRedo ?? () => Navigator.of(context).pop('redo'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: AppButton(
                      label: L10n.chooseThisPlan,
                      busy: widget.choosing,
                      onPressed: widget.onChoose ?? () => Navigator.of(context).pop('choose'),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  /// Hàng ngày trượt ngang: ba chấm ngay sau chip đang chọn, "Thêm ngày" ở cuối (TASK-052 FR-T052-3).
  Widget _dayRow() {
    Widget chip(int i) {
      final selected = i == _day;
      return ChoiceChip(
        label: Text(_dayName(i)),
        selected: selected,
        showCheckmark: false,
        onSelected: (_) => setState(() => _day = i),
        selectedColor: AppColors.primary,
        backgroundColor: AppColors.surfaceVariant,
        labelStyle: AppTypography.bodySm.copyWith(
          fontWeight: FontWeight.w600,
          color: selected ? AppColors.onPrimary : AppColors.textSecondary,
        ),
        side: BorderSide.none,
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.s3),
      );
    }

    return SizedBox(
      height: 64,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4, vertical: AppSpace.s2),
        children: [
          for (var i = 0; i < _days.length; i++) ...[
            Center(child: chip(i)),
            if (i == _day)
              IconButton(
                onPressed: _dayMenu,
                tooltip: context.l10n.itineraryDayOptions(_dayName(i)),
                icon: Icon(Icons.more_vert, color: AppColors.textSecondary),
              )
            else
              const SizedBox(width: AppSpace.s2),
          ],
          Center(
            child: ActionChip(
              avatar: Icon(Icons.add, size: 18, color: AppColors.textSecondary),
              label: const Text(L10n.addDay),
              labelStyle: AppTypography.bodySm.copyWith(fontWeight: FontWeight.w600, color: AppColors.textSecondary),
              onPressed: _addDay,
              backgroundColor: AppColors.surfaceVariant,
              side: BorderSide.none,
              shape: const StadiumBorder(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyDay() => Padding(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
        child: Column(
          children: [
            Icon(Icons.event_available_outlined, size: 48, color: AppColors.textSecondary),
            const SizedBox(height: 8),
            Text(L10n.emptyDay, style: AppTypography.titleMd),
            const SizedBox(height: 12),
            AppButton(
              label: '${L10n.addActivity} ${_day + 1}',
              variant: AppButtonVariant.tonal,
              onPressed: _addActivity,
            ),
            if (widget.saved)
              TextButton(
                onPressed: _days.length < 2 ? null : _removeDay,
                child: const Text(L10n.removeDay),
              ),
          ],
        ),
      );

  /// Chân danh sách của phương án đang xem: giữ như trước TASK-052 (§1 ngoài phạm vi).
  Widget _planFooter() => Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        child: Row(
          children: [
            Expanded(
              child: AppButton(
                label: L10n.redo,
                icon: Icons.auto_awesome,
                variant: AppButtonVariant.tonal,
                onPressed: widget.onRedo ?? () => Navigator.of(context).pop('redo'),
              ),
            ),
          ],
        ),
      );

  /// Chân lịch đã lưu: "Tối ưu" mở RD-65 (TASK-123 FR-T123-3).
  Widget _optimizeFooter() => Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        child: AppButton(
          label: L10n.optimize,
          icon: Icons.route,
          variant: AppButtonVariant.tonal,
          block: true,
          onPressed: _optimize,
        ),
      );

  /// RD-65h: về ngày đầu được áp dụng, snackbar kèm Hoàn tác trong thời gian còn lại của bản hoàn tác.
  Future<void> _optimize() async {
    final applied = await widget.onOptimize!();
    if (!mounted || applied == null) return;
    final index = _days.indexWhere((d) => isSameDate(d.date, applied.firstAppliedDate));
    if (index >= 0) setState(() => _day = index);
    final tripId = widget.tripId!;
    final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
    final l10n = context.l10n;
    final container = ProviderScope.containerOf(context, listen: false);
    final editor = container.read(itineraryEditorProvider(tripId).notifier);
    final token = applied.undoToken;
    final left = token == null ? Duration.zero : editor.remaining(token);
    if (token == null || left == Duration.zero) {
      messenger.showSnackBar(const SnackBar(content: Text(L10n.optimizeApplied)));
      return;
    }
    final bar = messenger.showSnackBar(
      SnackBar(
        content: const Text(L10n.optimizeApplied),
        duration: left,
        persist: false,
        action: SnackBarAction(
          label: L10n.undo,
          onPressed: () async {
            final result = await undoOptimization(container, tripId, token);
            if (mounted) setState(() {});
            if (result case Err(:final failure) when messenger.mounted) {
              // FR-T123-6: báo một câu, không "Tải lại", không "Thử lại"; lịch đã được đọc lại.
              messenger
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(
                    content: Text(switch (failure) {
                      _ when isVersionConflict(failure) => failure.displayMessage ?? L10n.itineraryChangedElsewhere,
                      OfflineFailure() => l10n.stateOfflineMessage,
                      // `422`: câu của trường sai, vắng thì câu ngoài (TASK-123 bảng mã lỗi).
                      ApiFailure(:final fieldErrors, :final displayMessage) =>
                        switch (fieldErrors.firstOrNull?.messageVi.trim()) {
                          final String field when field.isNotEmpty => field,
                          _ => displayMessage ?? l10n.stateErrorMessage,
                        },
                      _ => l10n.stateErrorMessage,
                    }),
                  ),
                );
            }
          },
        ),
      ),
    );
    // `duration` chỉ bắt đầu đếm sau khi snackbar hiện xong: tự đóng đúng lúc bản hoàn tác hết hạn.
    _undoExpiry?.cancel();
    final expiry = _undoExpiry = Timer(left, bar.close);
    bar.closed.then((reason) {
      expiry.cancel();
      if (reason != SnackBarClosedReason.action) editor.discard(token);
    });
  }

  /// Thêm hoạt động từ gợi ý (dùng cho màn kết quả AI).
  void addSuggestion(String name) {
    if (_blockedEdit()) return;
    setState(() {
      final last = _current.stops.isEmpty ? null : _current.stops.last;
      _current.stops.add(Stop(
        id: DateTime.now().microsecondsSinceEpoch,
        name: name,
        time: last == null ? 540 : (last.time + last.length + _legMinutes).clamp(0, 1320),
        length: 60,
        kind: StopKind.spot,
        address: 'Trung tâm, Việt Nam',
      ));
    });
  }
}

/// Ảnh bìa ghim (TASK-052 FR-T052-1, 2): thanh trên đè ảnh; cuộn qua ảnh thì thanh nền sáng có tên chuyến;
/// bốn tab viên thuốc ở đáy và ở lại dưới thanh trên khi cuộn.
class _CoverHeader extends SliverPersistentHeaderDelegate {
  _CoverHeader({
    required this.topInset,
    required this.title,
    required this.city,
    required this.planName,
    required this.cover,
    required this.range,
    required this.people,
    required this.activities,
    required this.onBack,
    required this.onMap,
    this.onAskLaCa,
    this.onTripMenu,
    this.onCostEstimate,
    this.onTab,
  });

  final double topInset;
  final String title;
  final String city;
  final String planName;
  final String cover;
  final String range;
  final int people;
  final int activities;
  final VoidCallback onBack;
  final VoidCallback onMap;
  final VoidCallback? onAskLaCa;
  final ValueChanged<BuildContext>? onTripMenu;
  final VoidCallback? onCostEstimate;
  final ValueChanged<String>? onTab;

  static const _bar = 56.0;
  /// Thanh tab cao 56 trong khung 64: mỗi ô tab còn 48dp sau lề trong 4 (rule 04).
  static const _tabs = 64.0;

  double get _tabsHeight => onTab == null ? 0 : _tabs;

  @override
  double get maxExtent => topInset + 200 + _tabsHeight;

  @override
  double get minExtent => topInset + _bar + _tabsHeight;

  @override
  bool shouldRebuild(_CoverHeader old) => true;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    final span = maxExtent - minExtent;
    final t = span <= 0 ? 1.0 : (shrinkOffset / span).clamp(0.0, 1.0);
    final collapsed = t >= 0.98;
    final ink = collapsed ? AppColors.textPrimary : AppOverlay.photoWhite;
    final circle = collapsed ? AppOverlay.transparent : AppOverlay.photoInk.withValues(alpha: 0.35);
    final onTab = this.onTab;

    ButtonStyle round(Color background) => IconButton.styleFrom(
          backgroundColor: background,
          minimumSize: const Size.square(AppSize.touchMin),
        );

    return ClipRect(
      child: Stack(
        fit: StackFit.expand,
        children: [
          ColoredBox(color: AppColors.surface),
          Opacity(
            opacity: 1 - t,
            child: Stack(
              fit: StackFit.expand,
              children: [
                PlaceImage(name: cover, width: double.infinity, height: maxExtent),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: AppOverlay.photoScrim,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Tên điểm đến, dòng phụ và nút bản đồ: mờ dần khi cuộn, nằm ngay trên thanh tab.
          Positioned(
            left: AppSpace.s4,
            right: AppSpace.s4,
            bottom: _tabsHeight + AppSpace.s2,
            child: IgnorePointer(
              ignoring: t > 0.5,
              child: Opacity(
                opacity: (1 - t * 2).clamp(0.0, 1.0),
                child: Row(
                  key: const ValueKey('rd63-cover-info'),
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text.rich(
                            TextSpan(
                              text: city,
                              children: [
                                if (planName.isNotEmpty)
                                  TextSpan(
                                    text: '  $planName',
                                    style: AppTypography.bodySm.copyWith(fontWeight: FontWeight.w600),
                                  ),
                              ],
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.titleXl.copyWith(color: AppOverlay.photoWhite),
                          ),
                          const SizedBox(height: AppSpace.s1),
                          Wrap(
                            spacing: AppSpace.s2,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              _meta(Icons.calendar_today_outlined, range),
                              _meta(Icons.group_outlined, '$people'),
                              Text(
                                '· $activities ${L10n.activities}',
                                style: AppTypography.captionSm.copyWith(color: AppOverlay.photoWhite),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpace.s2),
                    IconButton(
                      onPressed: onMap,
                      tooltip: context.l10n.itineraryMapRoute,
                      style: round(AppOverlay.photoWhite),
                      icon: Icon(Icons.route, color: AppColors.primary),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Thanh trên.
          Positioned(
            left: AppSpace.s2,
            right: AppSpace.s2,
            top: topInset,
            height: _bar,
            child: Row(
              children: [
                IconButton(
                  onPressed: onBack,
                  tooltip: L10n.back,
                  style: round(circle),
                  icon: Icon(Icons.arrow_back, color: ink),
                ),
                const SizedBox(width: AppSpace.s2),
                Expanded(
                  child: collapsed
                      ? Text(
                          key: const ValueKey('rd63-bar-title'),
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.titleMd.copyWith(color: ink),
                        )
                      : const SizedBox.shrink(),
                ),
                if (onAskLaCa case final ask?)
                  IconButton(
                    onPressed: ask,
                    tooltip: context.l10n.itineraryAskLaCa,
                    padding: EdgeInsets.zero,
                    icon: ClipOval(
                      child: Image.asset('assets/mascot/la_ca_hi.png', width: 40, height: 40, fit: BoxFit.cover),
                    ),
                  ),
                if (onCostEstimate case final estimate?)
                  IconButton(
                    onPressed: estimate,
                    tooltip: context.l10n.itineraryMenuEstimate,
                    style: round(circle),
                    icon: Icon(Icons.receipt_long_outlined, color: ink),
                  ),
                if (onTripMenu case final menu?)
                  Builder(
                    builder: (anchor) => IconButton(
                      onPressed: () => menu(anchor),
                      tooltip: context.l10n.itineraryTripOptions,
                      style: round(circle),
                      icon: Icon(Icons.more_vert, color: ink),
                    ),
                  ),
              ],
            ),
          ),
          if (onTab != null)
            Positioned(
              left: AppSpace.s3,
              right: AppSpace.s3,
              bottom: AppSpace.s1,
              height: _tabs - AppSpace.s2,
              child: _PillTabs(onTab: onTab),
            ),
        ],
      ),
    );
  }

  Widget _meta(IconData icon, String text) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppOverlay.photoWhite),
          const SizedBox(width: AppSpace.s1),
          // Cỡ chữ 130% trên màn 360dp: chữ xuống dòng thay vì tràn (MASTER §9).
          Flexible(child: Text(text, style: AppTypography.captionSm.copyWith(color: AppOverlay.photoWhite))),
        ],
      );
}

/// Bốn tab viên thuốc của lịch đã lưu; tab Lịch trình luôn là tab đang chọn trên màn này.
class _PillTabs extends StatelessWidget {
  const _PillTabs({required this.onTab});

  final ValueChanged<String> onTab;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppOverlay.photoInk.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(AppMetrics.pill),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.s1),
        child: Row(
          children: [
            for (final (key, label) in [
              ('itinerary', L10n.tabsItinerary),
              ('spend', L10n.tabsSpend),
              ('memory', L10n.tabsMemory),
              ('notes', L10n.tabsNotes),
            ])
              Expanded(
                child: Material(
                  color: key == 'itinerary' ? AppColors.primary : AppOverlay.transparent,
                  shape: const StadiumBorder(),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: key == 'itinerary' ? null : () => onTab(key),
                    child: Center(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.bodySm.copyWith(
                          fontWeight: FontWeight.w700,
                          color: key == 'itinerary' ? AppColors.onPrimary : AppOverlay.photoWhite,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Một dòng hoạt động theo artboard (TASK-052 FR-T052-5): cột trái chặng tới nơi này rồi giờ; thẻ trắng bên phải.
class _StopRow extends StatelessWidget {
  const _StopRow({
    super.key,
    required this.stop,
    required this.first,
    required this.city,
    required this.warnings,
    required this.onTap,
    this.onSwap,
  });

  final Stop stop;

  /// Nơi đầu ngày: không có chặng, chỉ có giờ (§6 luật 2).
  final bool first;
  final String city;
  final List<String> warnings;
  final VoidCallback onTap;
  final VoidCallback? onSwap;

  static IconData _icon(StopTravel mode) => switch (mode) {
        StopTravel.walking => AppIcons.travelWalking,
        StopTravel.motorbike => AppIcons.travelMotorbike,
        StopTravel.taxi => AppIcons.travelTaxi,
        StopTravel.car => AppIcons.travelCar,
        StopTravel.coach => AppIcons.travelCoach,
        StopTravel.train => AppIcons.travelTrain,
        StopTravel.ferry => AppIcons.travelFerry,
        StopTravel.plane => AppIcons.travelPlane,
      };

  static String _label(StopTravel mode) => switch (mode) {
        StopTravel.walking => L10n.transportWalking,
        StopTravel.motorbike => L10n.transportMotorbike,
        StopTravel.taxi => L10n.transportTaxi,
        StopTravel.car => L10n.transportCar,
        StopTravel.coach => L10n.transportCoach,
        StopTravel.train => L10n.transportTrain,
        StopTravel.ferry => L10n.transportFerry,
        StopTravel.plane => L10n.transportPlane,
      };

  @override
  Widget build(BuildContext context) {
    final meters = stop.legMeters;
    final mode = stop.legMode;
    final muted = AppTypography.captionSm.copyWith(color: AppColors.textSecondary);
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s2, AppSpace.s4, AppSpace.s2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 64,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!first) ...[
                  // Thiếu quãng đường ghi "chưa xác định", không hiện 0 (AC-LT-24.4).
                  Text(meters == null ? context.l10n.notDetermined : km(meters), textAlign: TextAlign.center, style: muted),
                  if (mode != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Icon(_icon(mode), size: 18, color: AppColors.primary, semanticLabel: _label(mode)),
                    ),
                ],
                Text(clock(stop.time), style: AppTypography.body.copyWith(fontWeight: FontWeight.w700)),
              ],
            ),
          ),
          const SizedBox(width: AppSpace.s2),
          Expanded(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                boxShadow: AppShadows.card,
              ),
              child: Material(
                color: AppOverlay.transparent,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: onTap,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s3, AppSpace.s1, AppSpace.s3),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(stop.name, style: AppTypography.body.copyWith(fontWeight: FontWeight.w700)),
                                  ),
                                  if (stop.pinned) ...[
                                    const SizedBox(width: AppSpace.s1),
                                    Icon(Icons.push_pin, size: 16, color: AppColors.primary),
                                  ],
                                ],
                              ),
                              // Máy chủ chưa có địa chỉ thì ghi tên thành phố (page spec "Dữ liệu hiển thị").
                              Text(
                                stop.address.isEmpty ? city : stop.address,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                              ),
                              for (final w in warnings)
                                Padding(
                                  padding: const EdgeInsets.only(top: 2),
                                  child: Row(
                                    children: [
                                      Icon(Icons.warning_amber_rounded, size: 14, color: AppColors.warning),
                                      const SizedBox(width: 4),
                                      Expanded(
                                        child: Text(
                                          w,
                                          style: AppTypography.captionSm.copyWith(color: AppColors.warning, fontWeight: FontWeight.w600),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ),
                        if (onSwap != null)
                          IconButton(
                            onPressed: onSwap,
                            tooltip: L10n.swapEatery,
                            icon: Icon(Icons.swap_horiz, size: 20, color: AppColors.textSecondary),
                          )
                        else
                          const SizedBox(width: AppSpace.s3),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EditStopSheet extends StatefulWidget {
  const _EditStopSheet({
    required this.stop,
    required this.dayName,
    required this.canUp,
    required this.canDown,
    required this.onChanged,
    required this.onPin,
    required this.onMove,
    required this.onDelete,
    required this.onOpenHours,
    required this.warnings,
  });

  final Stop stop;
  final String dayName;
  final bool canUp;
  final bool canDown;
  final VoidCallback onChanged;
  final VoidCallback onPin;
  final ValueChanged<int> onMove;
  final VoidCallback onDelete;
  final VoidCallback onOpenHours;
  final List<String> Function() warnings;

  @override
  State<_EditStopSheet> createState() => _EditStopSheetState();
}

class _EditStopSheetState extends State<_EditStopSheet> {
  @override
  Widget build(BuildContext context) {
    final s = widget.stop;
    final warn = widget.warnings();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(s.name, style: AppTypography.titleMd, maxLines: 1, overflow: TextOverflow.ellipsis)),
              IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close), tooltip: 'Đóng, không đổi'),
            ],
          ),
          _stepper('Ngày', widget.dayName, canMinus: false, canPlus: false, onMinus: () {}, onPlus: () {}),
          _stepper(
            L10n.startTime,
            clock(s.time),
            canMinus: s.time > 0,
            canPlus: s.time + s.length < 1425,
            onMinus: () => setState(() {
              s.time = (s.time - 15).clamp(0, 1425);
              s.mine = true;
              widget.onChanged();
            }),
            onPlus: () => setState(() {
              s.time = (s.time + 15).clamp(0, 1425);
              s.mine = true;
              widget.onChanged();
            }),
          ),
          _stepper(
            L10n.stayFor,
            long(s.length),
            canMinus: s.length > 15,
            canPlus: s.time + s.length < 1425,
            onMinus: () => setState(() {
              s.length = (s.length - 15).clamp(15, 1425);
              s.mine = true;
              widget.onChanged();
            }),
            onPlus: () => setState(() {
              s.length = (s.length + 15).clamp(15, 1425);
              s.mine = true;
              widget.onChanged();
            }),
          ),
          if (warn.isNotEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: AppColors.warningContainer, borderRadius: BorderRadius.circular(AppRadius.md)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final w in warn)
                    Text(w, style: AppTypography.captionSm.copyWith(color: AppColors.onWarningContainer, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          const SizedBox(height: 8),
          Row(
            children: [
              _tool(icon: Icons.push_pin, label: s.pinned ? L10n.unpin : L10n.pin, on: s.pinned, onTap: widget.onPin),
              _tool(icon: Icons.keyboard_arrow_up, label: L10n.up, on: null, enabled: widget.canUp, onTap: () => widget.onMove(-1)),
              _tool(icon: Icons.keyboard_arrow_down, label: L10n.down, on: null, enabled: widget.canDown, onTap: () => widget.onMove(1)),
              _tool(icon: Icons.delete_outline, label: L10n.delete, on: null, onTap: widget.onDelete),
            ],
          ),
          const SizedBox(height: 12),
          AppButton(
            label: L10n.done,
            block: true,
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  Widget _stepper(
    String label,
    String value, {
    required bool canMinus,
    required bool canPlus,
    required VoidCallback onMinus,
    required VoidCallback onPlus,
  }) {
    return SizedBox(
      height: 56,
      child: Row(
        children: [
          Expanded(child: Text(label)),
          IconButton.filledTonal(
            onPressed: canMinus ? onMinus : null,
            tooltip: 'Giảm $label',
            icon: const Icon(Icons.remove),
          ),
          SizedBox(
            width: 72,
            child: Text(value, textAlign: TextAlign.center, style: AppTypography.body.copyWith(fontWeight: FontWeight.w700)),
          ),
          IconButton.filledTonal(
            onPressed: canPlus ? onPlus : null,
            tooltip: 'Tăng $label',
            icon: const Icon(Icons.add),
          ),
        ],
      ),
    );
  }

  Widget _tool({required IconData icon, required String label, required bool? on, required VoidCallback onTap, bool enabled = true}) {
    final active = on == true;
    return Expanded(
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            children: [
              Icon(
                icon,
                size: 22,
                color: !enabled ? AppColors.textMuted : active ? AppColors.primary : AppColors.textSecondary,
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: AppTypography.captionSm.copyWith(
                  color: !enabled ? AppColors.textMuted : active ? AppColors.primary : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
