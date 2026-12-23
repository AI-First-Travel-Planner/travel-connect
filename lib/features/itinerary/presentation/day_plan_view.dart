import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../../../app/app_state.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/models/models.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_overlay.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_mascot.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/place_image.dart';
import '../../../core/widgets/time_wheel.dart';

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
    this.onRedo,
    this.onAssistant,
    this.mismatch = false,
    this.bleed = false,
    this.onBack,
    this.onBarAction,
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

  final bool bleed;
  final VoidCallback? onBack;
  final ValueChanged<String>? onBarAction;

  /// Mở trợ lý La Cà cho chuyến đang xem (RD-28 trạng thái 28d).
  final VoidCallback? onAssistant;

  final bool mismatch;

  @override
  State<DayPlanView> createState() => DayPlanViewState();
}

class DayPlanViewState extends State<DayPlanView> {
  int _day = 0;

  final _dayRail = ScrollController();
  final _dayKeys = <GlobalKey>[];

  Offset? _dragSpot;
  bool _hint = false;
  bool _hintScheduled = false;
  bool _dragging = false;
  Timer? _hintTimer;

  @override
  void initState() {
    super.initState();
    _dayKeys.addAll(List.generate(widget.days.length, (_) => GlobalKey()));
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeHint());
  }

  void _maybeHint() {
    if (!mounted || _hintScheduled || widget.onAssistant == null) return;
    final state = context.getInheritedWidgetOfExactType<AppScope>()?.notifier;
    if (state == null || state.assistantHintShown) return;
    _hintScheduled = true;
    state.assistantHintShown = true;
    setState(() => _hint = true);
    _hintTimer = Timer(const Duration(seconds: 4), _hideHint);
  }

  void _hideHint() {
    _hintTimer?.cancel();
    _hintTimer = null;
    if (!mounted || !_hint) return;
    setState(() => _hint = false);
  }

  @override
  void dispose() {
    _hintTimer?.cancel();
    _dayRail.dispose();
    super.dispose();
  }

  GlobalKey _dayKey(int i) {
    while (_dayKeys.length <= i) {
      _dayKeys.add(GlobalKey());
    }
    return _dayKeys[i];
  }

  void _selectDay(int i) {
    setState(() => _day = i);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = _dayKey(i).currentContext;
      if (ctx == null || !mounted) return;
      Scrollable.ensureVisible(
        ctx,
        alignment: 0.5,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    });
  }

  List<PlanDay> get _days => widget.days;
  PlanDay get _current => _days[_day.clamp(0, _days.length - 1)];

  static const double _assistSize = 48;
  static const double _fabSize = 56;
  static const double _mascotBase = 48;  Offset _clampAssist(Offset center, Size area, double fabBottom) {
    final media = MediaQuery.of(context);
    final minX = AppSpace.s4 + _assistSize / 2;
    final maxX = area.width - AppSpace.s4 - _assistSize / 2;
    final minY = media.padding.top + AppSize.touchMin + AppSpace.s2 + _assistSize / 2;
    final maxY = area.height - media.padding.bottom - media.viewInsets.bottom - AppSpace.s5 - _assistSize / 2;
    var dx = center.dx.clamp(minX, math.max(minX, maxX)).toDouble();
    var dy = center.dy.clamp(minY, math.max(minY, maxY)).toDouble();
    final fab = Rect.fromLTWH(area.width - AppSpace.s4 - _fabSize, area.height - fabBottom - _fabSize, _fabSize, _fabSize).inflate(AppSpace.s2);
    if (fab.overlaps(Rect.fromCircle(center: Offset(dx, dy), radius: _assistSize / 2))) {
      dy = math.max(minY, fab.top - _assistSize / 2).toDouble();
    }
    return Offset(dx, dy);
  }

  Offset _defaultAssist(Size area, double fabBottom) =>
      Offset(area.width - AppSpace.s4 - _fabSize / 2, area.height - fabBottom - _fabSize - AppSpace.s3 - _assistSize / 2);

  void _snapAssist(Size area, double fabBottom) {
    final spot = _dragSpot;
    if (spot == null) return;
    final app = context.getInheritedWidgetOfExactType<AppScope>()?.notifier;
    final right = area.width - AppSpace.s4 - _assistSize / 2;
    final left = AppSpace.s4 + _assistSize / 2;
    final snapped = Offset(spot.dx < area.width / 2 ? left : right, spot.dy);
    app?.keepAssistantSpot(Offset(snapped.dx / area.width, snapped.dy / area.height));
    setState(() {
      _dragSpot = snapped;
      _dragging = false;
    });
  }

  void _flipAssist(Size area, double fabBottom) {
    final app = context.getInheritedWidgetOfExactType<AppScope>()?.notifier;
    final base = _dragSpot ?? _defaultAssist(area, fabBottom);
    final right = area.width - AppSpace.s4 - _assistSize / 2;
    final left = AppSpace.s4 + _assistSize / 2;
    final next = Offset(base.dx < area.width / 2 ? right : left, base.dy);
    app?.keepAssistantSpot(Offset(next.dx / area.width, next.dy / area.height));
    setState(() => _dragSpot = next);
  }

  Widget _assistantLayer(double fabBottom) {
    final app = context.getInheritedWidgetOfExactType<AppScope>()?.notifier;
    final savedSpot = app?.assistantButtonSpot;
    return Positioned.fill(
      child: LayoutBuilder(
        builder: (context, box) {
          final area = box.biggest;
          final base = _dragSpot ??
              (savedSpot == null ? _defaultAssist(area, fabBottom) : Offset(savedSpot.dx * area.width, savedSpot.dy * area.height));
          final center = _clampAssist(base, area, fabBottom);
          final rightSide = center.dx > area.width / 2;
          final bubbleWidth = math.min(220.0, area.width - AppSpace.s6);
          return Stack(
            clipBehavior: Clip.none,
            children: [
              AnimatedPositioned(
                duration: _dragging ? Duration.zero : const Duration(milliseconds: 180),
                curve: Curves.easeOut,
                left: center.dx - _assistSize / 2,
                top: center.dy - _assistSize / 2,
                child: _assistantButton(area, fabBottom),
              ),
              if (_hint)
                AnimatedPositioned(
                  duration: _dragging ? Duration.zero : const Duration(milliseconds: 180),
                  curve: Curves.easeOut,
                  bottom: (area.height - (center.dy - _assistSize / 2) + AppSpace.s2)
                      .clamp(AppSpace.s2, math.max(AppSpace.s2, area.height - MediaQuery.paddingOf(context).top - AppSize.touchMin - 140))
                      .toDouble(),
                  left: rightSide ? null : AppSpace.s4,
                  right: rightSide ? AppSpace.s4 : null,
                  child: _hintBubble(bubbleWidth, rightSide),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _assistantButton(Size area, double fabBottom) {
    final border = BorderSide(color: AppColors.primary, width: 2);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        _hideHint();
        widget.onAssistant!();
      },
      onPanStart: (_) {
        _hideHint();
        setState(() {
          _dragging = true;
          _dragSpot ??= _defaultAssist(area, fabBottom);
        });
      },
      onPanUpdate: (d) {
        setState(() {
          _dragSpot = _clampAssist(_dragSpot! + d.delta, area, fabBottom);
        });
      },
      onPanEnd: (_) => _snapAssist(area, fabBottom),
      child: Semantics(
        button: true,
        label: L10n.askEditPlan,
        customSemanticsActions: {
          CustomSemanticsAction(label: L10n.assistantResetSpot): () => _flipAssist(area, fabBottom),
        },        child: SizedBox(
          key: const ValueKey('assistantFab63'),
          width: _assistSize,
          height: _assistSize,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Material(
                key: const ValueKey('assistantMascot63'),
                color: AppColors.surface,
                shape: CircleBorder(side: border),
                elevation: AppElevation.dialog,
                shadowColor: AppColors.textPrimary.withValues(alpha: 0.26),
                clipBehavior: Clip.antiAlias,
                child: SizedBox(
                  width: _assistSize,
                  height: _assistSize,
                  child: ClipOval(
                    child: RepaintBoundary(
                      key: const ValueKey('assistantFace63'),
                      child: ColoredBox(
                        color: AppColors.primaryContainer,
                        child: Transform.scale(
                          key: const ValueKey('assistantZoom63'),
                          scale: 1.1,
                          alignment: Alignment.topCenter,
                          child: const AppMascot(size: _mascotBase),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: -3,
                right: -3,
                child: Container(
                  key: const ValueKey('assistantBadge63'),
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.surface, width: 1.5),
                  ),
                  child: Icon(Icons.auto_awesome, size: 12, color: AppColors.onPrimary),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _hintBubble(double maxWidth, bool rightSide) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: Column(
        crossAxisAlignment: rightSide ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            key: const ValueKey('assistantHint63'),
            onTap: () {
              _hideHint();
              widget.onAssistant!();
            },
            child: TapRegion(
              onTapOutside: (_) => _hideHint(),
              child: Container(
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.s3, vertical: AppSpace.s2),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(color: AppColors.border),
                boxShadow: AppShadows.card,
              ),
              child: Text(
                L10n.assistantHint,
                style: AppTypography.bodySm.copyWith(color: AppColors.textPrimary),
              ),
            ),
            ),
          ),
          Padding(
            padding: EdgeInsets.only(left: rightSide ? 0 : AppSpace.s5, right: rightSide ? AppSpace.s5 : 0),
            child: CustomPaint(size: const Size(12, 6), painter: _BubbleTail(color: AppColors.surface)),
          ),
        ],
      ),
    );
  }

  DateTime _dateOf(int i) => widget.start.add(Duration(days: i));
  String _dayName(int i) =>
      widget.saved ? '${_dateOf(i).day} ${monthName(_dateOf(i))}' : '${L10n.dayN} ${i + 1}';

  static const _legMinutes = 15;

  static const _legKm = [0.6, 3.1, 4.8];

  double _kmOf(Stop from, Stop to) => _legKm[(from.id + to.id) % _legKm.length];

  int _legTime(Stop from, Stop to) {
    final leg = from.leg;
    if (leg == null) return _estimateLeg(from, to);
    final m = leg.minutesFor(_kmOf(from, to));
    return m > 0 ? m : _estimateLeg(from, to);
  }

  List<String> _warnings(Stop s, List<Stop> day) {
    final clash = day.where((x) => x.id != s.id && s.time < x.time + x.length && x.time < s.time + s.length).map((x) => x.name);
    return [
      for (final c in clash) '${L10n.clash} $c',
      if (s.time + s.length > 22 * 60) 'Hoạt động kết thúc sau 22:00',
    ];
  }

  void _editStop(Stop s) {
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
          onDelete: () => _deleteStop(s),
        ),
      );
    });
  }

  void _deleteStop(Stop s) {
    setState(() => _current.stops.remove(s));
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã xoá')));
  }

  void _holdStop(Stop s) {
    final canMove = _days.length > 1;
    showAppSheet<void>(
      context: context,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpace.s2, AppSpace.s2, AppSpace.s2, AppSpace.s3),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpace.s3, 0, 0, AppSpace.s1),
              child: Text(s.name, style: AppTypography.titleMd, maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
            _PopAction(
              icon: Icons.navigation_outlined,
              label: L10n.directions,
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Chỉ đường: màn bản đồ (RD-56) sẽ làm ở bước bản đồ.')));
              },
            ),
            _PopAction(
              icon: Icons.calendar_month_outlined,
              label: L10n.moveDay,
              enabled: canMove,
              onTap: () {
                Navigator.pop(context);
                _moveDaySheet();
              },
            ),
            _PopAction(
              icon: Icons.push_pin_outlined,
              label: s.pinned ? L10n.unpin : L10n.pin,
              onTap: () {
                setState(() => s.pinned = !s.pinned);
                Navigator.pop(context);
              },
            ),
            _PopAction(
              icon: Icons.delete_outline,
              label: L10n.delete,
              danger: true,
              onTap: () async {
                Navigator.pop(context);
                final ok = await showAppDialog(
                  context: context,
                  title: L10n.deleteActivity,
                  message: L10n.deleteActivityBody,
                  confirm: L10n.delete,
                  destructive: true,
                );
                if (ok != true || !mounted) return;
                setState(() => _current.stops.remove(s));
              },
            ),
          ],
        ),
      ),
    );
  }

  void _editLeg(Stop from, Stop to) {
    final km = _kmOf(from, to);
    showAppSheet<void>(
      context: context,
      child: Builder(
        builder: (ctx) {
          final current = from.leg;
          final minutes = current == null ? _estimateLeg(from, to) : current.minutesFor(km);
          final cost = current?.costFor(km);
          return Padding(
            padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s2, AppSpace.s4, AppSpace.s3),
            child: SingleChildScrollView(
              child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(from.name, style: AppTypography.titleMd, maxLines: 1, overflow: TextOverflow.ellipsis)),
                    IconButton(onPressed: () => Navigator.pop(ctx), tooltip: L10n.close, icon: const Icon(Icons.close)),
                  ],
                ),
                Text(
                  '${clock(from.time + from.length)} → ${clock(to.time)} · ${to.name}',
                  style: AppTypography.captionSm.copyWith(color: AppColors.textSecondary),
                ),
                Row(
                  children: [
                    Expanded(child: _Fact(label: L10n.timeShort, value: '$minutes ${L10n.minutesShort}')),
                    Expanded(child: _Fact(label: L10n.kmShort, value: '${km.toString().replaceAll('.', ',')} km')),
                    Expanded(child: _Fact(label: L10n.costShort, value: cost == null ? L10n.legUnknown : cost == 0 ? L10n.freeShort : money(cost))),
                  ],
                ),
                const SizedBox(height: AppSpace.s2),
                Text(L10n.inCity, style: AppTypography.captionSm.copyWith(color: AppColors.textSecondary, fontWeight: FontWeight.w600)),
                Wrap(
                  spacing: AppSpace.s2,
                  runSpacing: AppSpace.s2,
                  children: [
                    for (final m in LegMode.cityOrder)
                      AppChip(
                        label: _legName(m),
                        selected: current == m,
                        onPressed: () {
                          from.leg = m;
                          Navigator.pop(ctx);
                          setState(() {});
                        },
                      ),
                  ],
                ),
                const SizedBox(height: AppSpace.s2),
                Text(L10n.goFar, style: AppTypography.captionSm.copyWith(color: AppColors.textSecondary, fontWeight: FontWeight.w600)),
                Wrap(
                  spacing: AppSpace.s2,
                  runSpacing: AppSpace.s2,
                  children: [
                    for (final m in LegMode.farOrder)
                      AppChip(
                        label: _legName(m),
                        selected: current == m,
                        onPressed: () {
                          from.leg = m;
                          Navigator.pop(ctx);
                          setState(() {});
                        },
                      ),
                  ],
                ),
                const SizedBox(height: AppSpace.s2),
                Text(L10n.legEstimate, style: AppTypography.captionSm.copyWith(color: AppColors.textMuted)),
                const SizedBox(height: AppSpace.s3),
                AppButton(
                  label: L10n.seeLeg,
                  variant: AppButtonVariant.tonal,
                  icon: Icons.route,
                  block: true,
                  onPressed: () {
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Xem chặng: màn bản đồ (RD-56) sẽ làm ở bước bản đồ.')));
                  },
                ),
              ],
            ),
            ),
          );
        },
      ),
    );
  }

  static String _legName(LegMode m) => switch (m) {
        LegMode.walk => 'Đi bộ',
        LegMode.motorbike => 'Xe máy',
        LegMode.car => 'Ô tô',
        LegMode.coach => 'Xe khách',
        LegMode.train => 'Tàu hoả',
        LegMode.boat => 'Tàu thuỷ',
        LegMode.plane => 'Máy bay',
        LegMode.taxi => 'Taxi, xe công nghệ',
      };

  void _swapStop(Stop s) {
    if (s.kind != StopKind.eat) return;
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
    setState(() {
      _days.add(PlanDay(date: _dateOf(_days.length), stops: []));
      _day = _days.length - 1;
    });
  }

  void _removeDay() {
    setState(() {
      _days.removeAt(_day);
      if (_days.isEmpty) _days.add(PlanDay(date: _dateOf(0), stops: []));
      _day = (_day - 1).clamp(0, _days.length - 1);
    });
  }

  void _dayMenu() {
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

  void _tripMenu() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.payments_outlined),
              title: const Text(L10n.estimateCost),
              onTap: () {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Màn Chi phí ước tính (RD-64) sẽ làm sau.')),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.tune),
              title: const Text(L10n.infoTripInfo),
              onTap: () {
                Navigator.pop(ctx);
                widget.onBarAction?.call('manage');
              },
            ),
            ListTile(
              leading: const Icon(Icons.ios_share),
              title: const Text('Chia sẻ chuyến đi'),
              onTap: () {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Chia sẻ chuyến đi sẽ làm ở bước sau.')),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.group_outlined),
              title: const Text('Thành viên'),
              onTap: () {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Mời thành viên sẽ làm ở bước sau.')),
                );
              },
            ),
          ],
        ),
        ),
      ),
    );
  }

  void _addMenu() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (icon, label) in [
              (Icons.place_outlined, 'Địa điểm tham quan'),
              (Icons.tour_outlined, 'Tìm tour'),
              (Icons.hotel_outlined, 'Khách sạn, nơi lưu trú'),
              (Icons.restaurant_outlined, 'Nhà hàng'),
              (Icons.directions_bus_outlined, L10n.travelTime),
              (Icons.account_balance_wallet_outlined, L10n.tabsSpend),
              (Icons.document_scanner_outlined, 'Quét hoá đơn'),
              (Icons.add_location_alt_outlined, 'Check-in'),
            ])
              ListTile(
                leading: Icon(icon, color: AppColors.primary),
                title: Text(label),
                onTap: () {
                  Navigator.pop(ctx);
                  if (label == 'Địa điểm tham quan') {
                    _addActivitySheet();
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$label sẽ làm ở bước sau.')));
                  }
                },
              ),
          ],
        ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final day = _current;
    final cover = widget.coverKey ?? PlaceImage.keyFor(widget.city);
    final end = widget.start.add(Duration(days: _days.length - 1));

    return Column(
      children: [
        Expanded(
          child: NotificationListener<ScrollNotification>(
            onNotification: (_) {
              if (_hint) _hideHint();
              return false;
            },
            child: Stack(
            children: [
              CustomScrollView(
                slivers: [
                  if (widget.bleed)
                    SliverPersistentHeader(
                      pinned: true,
                      delegate: _CoverHeaderDelegate(
                        top: MediaQuery.paddingOf(context).top,
                        builder: (height, f) => _Cover(
                          city: widget.city,
                          planName: widget.planName,
                          cover: cover,
                          saved: widget.saved,
                          range: dateRange(widget.start, end),
                          people: widget.people,
                          activities: _days.fold(0, (t, d) => t + d.stops.length),
                          onMap: () => ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Màn Bản đồ chuyến đi (RD-56) sẽ làm ở bước bản đồ.')),
                          ),
                          onAssistant: widget.onAssistant,
                          onTab: widget.onTabs,
                          bleed: true,
                          height: height,
                          collapse: f,
                          onBack: widget.onBack ?? () => Navigator.of(context).maybePop(),
                          onMenu: _tripMenu,
                        ),
                      ),
                    )
                  else
                    SliverToBoxAdapter(
                      child: _Cover(
                        city: widget.city,
                        planName: widget.planName,
                        cover: cover,
                        saved: widget.saved,
                        range: widget.saved ? dateRange(widget.start, end) : '${_days.length} ngày',
                        people: widget.people,
                        activities: _days.fold(0, (t, d) => t + d.stops.length),
                        onMap: () => ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Màn Bản đồ chuyến đi (RD-56) sẽ làm ở bước bản đồ.')),
                        ),
                        onAssistant: widget.onAssistant,
                        onTab: widget.onTabs,
                        bleed: false,
                        onBack: widget.onBack ?? () => Navigator.of(context).maybePop(),
                        onMenu: _tripMenu,
                      ),
                    ),
                  SliverList(
                    delegate: SliverChildListDelegate([
              if (widget.saved && widget.mismatch) _MismatchBanner(onRedo: widget.onRedo),
              if (widget.saved)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
                  child: TextField(
                    style: AppTypography.body.copyWith(color: AppColors.textPrimary),
                    decoration: InputDecoration(
                      hintText: 'Thêm mô tả',
                      hintStyle: AppTypography.body.copyWith(color: AppColors.textMuted),
                      isDense: true,
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: SizedBox(
                  height: 56,
                  child: ListView(
                    controller: _dayRail,
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: [
                      for (var i = 0; i < _days.length; i++) ...[
                        Padding(
                          key: _dayKey(i),
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            key: ValueKey('dayChip$i'),
                            label: Text(_dayName(i)),
                            selected: i == _day,
                            onSelected: (_) => _selectDay(i),
                            selectedColor: AppColors.primary,
                            backgroundColor: AppColors.surfaceVariant,
                            labelStyle: AppTypography.bodySm.copyWith(
                              fontWeight: FontWeight.w600,
                              color: i == _day ? AppColors.onPrimary : AppColors.textSecondary,
                            ),
                            side: BorderSide.none,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                          ),
                        ),
                        if (i == _day)
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: Semantics(
                              button: true,
                              label: '${L10n.dayMenu} ${_dayName(_day)}',
                              child: IconButton(
                                key: const ValueKey('dayMenu63'),
                                onPressed: _dayMenu,
                                icon: const Icon(Icons.more_vert),
                              ),
                            ),
                          ),
                      ],
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ActionChip(
                          avatar: const Icon(Icons.add, size: 18),
                          label: const Text(L10n.addDay),
                          onPressed: _addDay,
                          backgroundColor: AppColors.surfaceVariant,
                          side: BorderSide.none,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (day.stops.isEmpty)
                Padding(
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
                        onPressed: _addActivitySheet,
                      ),
                      if (widget.saved)
                        TextButton(
                          onPressed: _days.length < 2 ? null : _removeDay,
                          child: const Text(L10n.removeDay),
                        ),
                    ],
                  ),
                )
              else
                for (var i = 0; i < day.stops.length; i++)
                  _StopRow(
                    stop: day.stops[i],
                    warnings: _warnings(day.stops[i], day.stops),
                    timeToNext: i < day.stops.length - 1 ? _legTime(day.stops[i], day.stops[i + 1]) : null,
                    legMode: day.stops[i].leg,
                    saved: widget.saved,
                    onTap: () => _editStop(day.stops[i]),
                    onLongPress: () => _holdStop(day.stops[i]),
                    onLegTap: i < day.stops.length - 1 ? () => _editLeg(day.stops[i], day.stops[i + 1]) : null,
                    onSwap: day.stops[i].kind == StopKind.eat ? () => _swapStop(day.stops[i]) : null,
                  ),
              if (day.stops.isNotEmpty && _day < _days.length - 1)
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 0, 16, 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(
                        width: 52,
                        child: Padding(
                          padding: EdgeInsets.only(top: 20),
                          child: Text('Đêm', style: AppTypography.captionSm),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Container(
                          key: const ValueKey('night63'),
                          padding: const EdgeInsets.fromLTRB(16, 12, 15, 12),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: AppShadows.card,
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: AppColors.primaryContainer,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Icon(Icons.bed_outlined, color: AppColors.primary),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Khách sạn trung tâm', maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.subtitle.copyWith(fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                                    Text('Trung tâm, ${widget.city}, Việt Nam', maxLines: 2, overflow: TextOverflow.ellipsis, style: AppTypography.captionSm.copyWith(color: AppColors.textSecondary)),
                                  ],
                                ),
                              ),
                              Semantics(
                                button: true,
                                label: L10n.swapStay,
                                child: IconButton(
                                  onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Đổi chỗ ở sẽ làm ở bước sau.')),
                                  ),
                                  icon: Icon(Icons.swap_horiz, size: 18, color: AppColors.textMuted),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              if (!widget.saved && _days.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  child: Row(
                    children: [
                      if (_day < _days.length - 1)
                        Expanded(
                          child: AppButton(
                            label: L10n.optimize,
                            icon: Icons.route,
                            variant: AppButtonVariant.tonal,
                            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Màn Tối ưu lịch trình (RD-65) sẽ làm sau.')),
                            ),
                          ),
                        ),
                      if (_day < _days.length - 1) const SizedBox(width: 8),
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
                ),
              const AppSection(title: L10n.popular, sub: L10n.popularSub),
              SizedBox(
                height: 168,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(16, 2, 16, 8),
                  itemCount: _nearby.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 12),
                  itemBuilder: (_, i) {
                    final (name, photo) = _nearby[i];
                    return SizedBox(
                      width: 150,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          PlaceImage(name: photo, width: 150, height: 92, borderRadius: AppRadius.md),
                          const SizedBox(height: 4),
                          Text(name, style: AppTypography.captionSm.copyWith(fontWeight: FontWeight.w600), maxLines: 1, overflow: TextOverflow.ellipsis),
                          Text('4.6 ★ · 2 km', style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 150),
                  ],
                ),
                  ),
                ],
              ),
              Positioned(
                right: AppSpace.s4,
                bottom: widget.saved ? AppSpace.s5 : 100,
                child: Semantics(
                  button: true,
                  label: '${L10n.addActivity} ${_day + 1}',
                  child: FloatingActionButton(
                    key: const ValueKey('fab63'),
                    onPressed: _addMenu,
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.onPrimary,
                    elevation: AppElevation.dialog,
                    shape: const CircleBorder(),
                    child: const Icon(Icons.add_rounded, size: 24),
                  ),
                ),
              ),
              if (widget.onAssistant != null) _assistantLayer(widget.saved ? AppSpace.s5 : 100),
            ],
          ),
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

  List<(String, String)> get _nearby => switch (widget.city) {
        'Hội An' => [('Biển Mỹ Khê', 'mykhe'), ('Bảo tàng Chăm', 'cham'), ('Phố cổ', 'hoianst')],
        'Vũng Tàu' => [('Tượng Chúa Kitô', 'tuongchua'), ('Hải đăng', 'haidang'), ('Bãi Sau', 'baisau')],
        'Đà Nẵng' => [('Biển Mỹ Khê', 'mykhe'), ('Bán đảo Sơn Trà', 'sontra'), ('Bảo tàng Chăm', 'cham')],
        'Huế' => [('Đại Nội', 'hue'), ('Chùa Thiên Mụ', 'hue'), ('Sông Hương', 'hue')],
        _ => [('Trung tâm', 'palms'), ('Chợ sáng', 'palms'), ('Công viên ven sông', 'palms')],
      };

  int _estimateLeg(Stop from, Stop to) => ((to.time - from.time - from.length).clamp(5, 60));

  /// Thêm hoạt động từ gợi ý (dùng cho màn kết quả AI).
  void addSuggestion(String name) {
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


class _BubbleTail extends CustomPainter {
  const _BubbleTail({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _BubbleTail oldDelegate) => oldDelegate.color != color;
}

class _Cover extends StatelessWidget {
  const _Cover({
    required this.city,
    required this.planName,
    required this.cover,
    required this.saved,
    required this.range,
    required this.people,
    required this.activities,
    required this.onMap,
    required this.bleed,
    required this.onBack,
    required this.onMenu,
    this.onAssistant,
    this.onTab,
    this.height,
    this.collapse = 0,
  });

  final String city;
  final String planName;
  final String cover;
  final bool saved;
  final String range;
  final int people;
  final int activities;
  final VoidCallback onMap;
  final bool bleed;
  final VoidCallback onBack;
  final VoidCallback onMenu;
  final VoidCallback? onAssistant;
  final ValueChanged<String>? onTab;
  final double? height;
  final double collapse;

  static const double _tabsHeight = 42;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    final tabs = saved && onTab != null;
    final title = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            text: city,
            children: [
              TextSpan(
                text: '  $planName',
                style: AppTypography.bodySm.copyWith(fontWeight: FontWeight.w500),
              ),
            ],
          ),
          key: const ValueKey('coverTitle63'),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.titleXl.copyWith(color: AppColors.onPrimary),
        ),
        const SizedBox(height: 2),
        Row(
          children: [
            Icon(Icons.calendar_today_outlined, size: 13, color: AppColors.onPrimary.withValues(alpha: 0.7)),
            const SizedBox(width: 4),
            Flexible(child: Text(range, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.bodySm.copyWith(color: AppColors.onPrimary))),
            const SizedBox(width: 8),
            Icon(Icons.group_outlined, size: 13, color: AppColors.onPrimary.withValues(alpha: 0.7)),
            const SizedBox(width: 4),
            Text('$people', style: AppTypography.bodySm.copyWith(color: AppColors.onPrimary)),
            const SizedBox(width: 8),
            Flexible(child: Text('· $activities ${L10n.activities}', maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.bodySm.copyWith(color: AppColors.onPrimary))),
          ],
        ),
      ],
    );
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(child: title),
            const SizedBox(width: 8),
            SizedBox(
              width: AppSize.touchMin,
              height: AppSize.touchMin,
              child: Semantics(
                button: true,
                label: L10n.meOpenBigMap,
                child: IconButton(
                  onPressed: onMap,
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.surface,
                    foregroundColor: AppColors.primary,
                    minimumSize: const Size(AppSize.touchMin, AppSize.touchMin),
                  ),
                  icon: const Icon(Icons.route, size: 22),
                ),
              ),
            ),
          ],
        ),
        if (tabs) ...[
          const SizedBox(height: 6),
          Container(
            key: const ValueKey('tabs63'),
            height: _tabsHeight,
            decoration: BoxDecoration(
              color: AppOverlay.bar,
              borderRadius: BorderRadius.circular(_tabsHeight / 2),
              border: Border.all(color: AppOverlay.hairline),
            ),
            clipBehavior: Clip.antiAlias,
            child: Row(
              children: [
                for (final (key, label) in [
                  ('itinerary', L10n.tabsItinerary),
                  ('spend', L10n.tabsSpend),
                  ('memory', L10n.tabsMemory),
                  ('notes', L10n.tabsNotes),
                ])
                  Expanded(
                    child: InkWell(
                      onTap: key == 'itinerary' ? null : () => onTab!(key),
                      child: Center(
                        child: Container(
                          height: _tabsHeight - 4,
                          margin: const EdgeInsets.symmetric(horizontal: 1),
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: key == 'itinerary' ? AppColors.primary : AppOverlay.transparent,
                            borderRadius: BorderRadius.circular(_tabsHeight / 2 - 2),
                          ),
                          child: Text(
                            key == 'itinerary' ? '${label.substring(0, 1)}${label.substring(1)}' : label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: AppTypography.bodySm.copyWith(
                              fontWeight: FontWeight.w600,
                              color: AppColors.onPrimary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
    final bar = Padding(
      padding: EdgeInsets.fromLTRB(4, top + 4, 4, 0),
      child: Row(
        children: [
          _RoundButton(
            key: const ValueKey('coverBack'),
            icon: Icons.arrow_back,
            label: L10n.askBack,
            onTap: onBack,
          ),
          const Spacer(),
          _RoundButton(
            key: const ValueKey('coverMenu'),
            icon: Icons.more_vert,
            label: L10n.tripMenu,
            onTap: onMenu,
          ),
        ],
      ),
    );
    if (!bleed) {
      return SizedBox(
        key: const ValueKey('cover63'),
        height: 216,
        child: Stack(
          children: [
            Positioned.fill(child: PlaceImage(name: cover, width: double.infinity, height: 216)),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: AppOverlay.scrim,
                    stops: const [0, 0.6, 1],
                  ),
                ),
              ),
            ),
            Positioned(left: 0, right: 0, top: 0, child: bar),
            Positioned(left: 11, right: 11, bottom: 8, child: content),
          ],
        ),
      );
    }
    final coverHeight = height ?? 248 + top;
    return SizedBox(
      key: const ValueKey('cover63'),
      height: coverHeight,
      child: Stack(
        children: [
          Positioned.fill(child: PlaceImage(name: cover, width: double.infinity, height: coverHeight)),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: AppOverlay.scrim,
                  stops: const [0, 0.6, 1],
                ),
              ),
            ),
          ),
          Positioned(
            left: 11,
            right: 11,
            bottom: 8,
            child: Opacity(opacity: (1 - collapse).clamp(0, 1), child: content),
          ),
          Positioned(left: 0, right: 0, top: 0, child: bar),
        ],
      ),
    );
  }
}

class _CoverHeaderDelegate extends SliverPersistentHeaderDelegate {
  _CoverHeaderDelegate({required this.top, required this.builder});

  final double top;
  final Widget Function(double height, double collapse) builder;

  static const double _full = 248;

  @override
  double get minExtent => top + AppSize.touchMin + 4;

  @override
  double get maxExtent => top + _full;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    final height = (maxExtent - shrinkOffset).clamp(minExtent, maxExtent);
    final collapse = ((maxExtent - height) / (maxExtent - minExtent)).clamp(0.0, 1.0);
    return builder(height, collapse);
  }

  @override
  bool shouldRebuild(_CoverHeaderDelegate old) => old.top != top;
}


class _RoundButton extends StatelessWidget {
  const _RoundButton({super.key, required this.label, required this.onTap, this.icon});

  final String label;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: AppSize.touchMin,
          height: AppSize.touchMin,
          child: Center(
            child: Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: AppOverlay.bar, shape: BoxShape.circle),
              child: Icon(icon, size: 19, color: AppColors.onPrimary),
            ),
          ),
        ),
      ),
    );
  }
}

class _StopRow extends StatelessWidget {
  const _StopRow({
    required this.stop,
    required this.warnings,
    required this.timeToNext,
    required this.saved,
    required this.onTap,
    required this.onLongPress,
    this.legMode,
    this.onLegTap,
    this.onSwap,
  });

  final Stop stop;
  final List<String> warnings;
  final int? timeToNext;
  final bool saved;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final LegMode? legMode;
  final VoidCallback? onLegTap;
  final VoidCallback? onSwap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 0, 16, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            key: const ValueKey('axis63'),
            width: 52,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 20),
                  child: Text(
                    clock(stop.time),
                    style: AppTypography.bodySm.copyWith(fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                  ),
                ),
                if (timeToNext != null)
                  Semantics(
                    button: onLegTap != null,
                    label: legMode == null
                        ? '${L10n.legUnknown}. $timeToNext ${L10n.minutesShort}. ${L10n.changeLeg}'
                        : '${_legLabel(legMode!)}. $timeToNext ${L10n.minutesShort}. ${L10n.changeLeg}',
                    child: InkWell(
                      onTap: onLegTap,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minWidth: 52, minHeight: AppSize.touchMin),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(_legIcon(legMode), size: 18, color: AppColors.primary),
                            Text(
                              '$timeToNext ${L10n.minutesShort}',
                              style: AppTypography.micro.copyWith(color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Container(
              key: const ValueKey('stopCard63'),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                boxShadow: AppShadows.card,
              ),
              clipBehavior: Clip.antiAlias,
              child: Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: onTap,
                      onLongPress: onLongPress,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 0, 12),
                        child: Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: AppColors.primaryContainer,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Icon(_kindIcon(stop.kind), color: AppColors.primary),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Row(
                                    children: [
                                      Flexible(
                                        child: Text(
                                          stop.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: AppTypography.subtitle.copyWith(fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                                        ),
                                      ),
                                      if (stop.pinned) ...[
                                        const SizedBox(width: 6),
                                        Icon(Icons.push_pin, size: 15, color: AppColors.primary),
                                      ],
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    fullAddress(stop.address),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.captionSm.copyWith(color: AppColors.textSecondary),
                                  ),
                                  if (warnings.isNotEmpty)
                                    Container(
                                      key: const ValueKey('warn63'),
                                      margin: const EdgeInsets.only(top: 6),
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                      decoration: BoxDecoration(
                                        color: AppColors.warningContainer,
                                        borderRadius: BorderRadius.circular(AppRadius.md),
                                      ),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          for (final w in warnings)
                                            Row(
                                              children: [
                                                Icon(Icons.warning_amber_rounded, size: 17, color: AppColors.warning),
                                                const SizedBox(width: 6),
                                                Expanded(
                                                  child: Text(
                                                    w,
                                                    style: AppTypography.captionSm.copyWith(
                                                      color: AppColors.onWarningContainer,
                                                      fontWeight: FontWeight.w600,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                        ],
                                      ),
                                    ),
                                  Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: Text(
                                      '${clock(stop.time)} – ${clock(stop.time + stop.length)} · ${long(stop.length)}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTypography.captionSm.copyWith(color: AppColors.textMuted),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (onSwap != null)
                    Padding(
                      padding: const EdgeInsets.only(right: 7),
                      child: Semantics(
                        button: true,
                        label: L10n.swapEatery,
                        child: IconButton(
                          onPressed: onSwap,
                          icon: Icon(Icons.swap_horiz, size: 18, color: AppColors.textMuted),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  static IconData _kindIcon(StopKind kind) => switch (kind) {
        StopKind.eat => Icons.restaurant,
        StopKind.bed => Icons.bed_outlined,
        StopKind.move => Icons.directions_bus_outlined,
        StopKind.spot => Icons.place_outlined,
      };

  static String _legLabel(LegMode m) => switch (m) {
        LegMode.walk => 'Đi bộ',
        LegMode.motorbike => 'Xe máy',
        LegMode.car => 'Ô tô',
        LegMode.coach => 'Xe khách',
        LegMode.train => 'Tàu hoả',
        LegMode.boat => 'Tàu thuỷ',
        LegMode.plane => 'Máy bay',
        LegMode.taxi => 'Taxi, xe công nghệ',
      };

  static IconData _legIcon(LegMode? m) => switch (m) {
        null || LegMode.walk => Icons.directions_walk,
        LegMode.motorbike => Icons.two_wheeler,
        LegMode.car => Icons.directions_car,
        LegMode.coach => Icons.directions_bus,
        LegMode.train => Icons.train,
        LegMode.boat => Icons.directions_boat,
        LegMode.plane => Icons.flight,
        LegMode.taxi => Icons.local_taxi,
      };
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
          _timeRow(),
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

  Widget _timeRow() {
    final s = widget.stop;
    return SizedBox(
      height: 56,
      child: Row(
        children: [
          Expanded(child: Text(L10n.startTime)),
          TextButton.icon(
            onPressed: () async {
              final picked = await showTimeWheel(context, initial: s.time);
              if (picked == null || picked < 0) return;
              setState(() {
                s.time = picked.clamp(0, 1425);
                s.mine = true;
                widget.onChanged();
              });
            },
            icon: const Icon(Icons.access_time),
            label: Text(clock(s.time), style: AppTypography.body.copyWith(fontWeight: FontWeight.w700)),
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
        borderRadius: BorderRadius.circular(12),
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

class _MismatchBanner extends StatelessWidget {
  const _MismatchBanner({this.onRedo});

  final VoidCallback? onRedo;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s4, AppSpace.s4, 0),
      padding: const EdgeInsets.all(AppSpace.s4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.warning_amber_rounded, size: 22, color: AppColors.warning),
              const SizedBox(width: AppSpace.s2),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(L10n.itineraryMismatch, style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary)),
                    const SizedBox(height: 2),
                    Text(L10n.itineraryMismatchBody, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.s3),
          AppButton(
            label: L10n.redo,
            icon: Icons.auto_awesome,
            variant: AppButtonVariant.tonal,
            block: true,
            onPressed: onRedo,
          ),
        ],
      ),
    );
  }
}

class _PopAction extends StatelessWidget {
  const _PopAction({required this.icon, required this.label, required this.onTap, this.enabled = true, this.danger = false});

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool enabled;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final fg = !enabled ? AppColors.textMuted : danger ? AppColors.error : AppColors.textPrimary;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.s1),
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(AppMetrics.pill),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSize.touchMin),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                margin: const EdgeInsets.all(AppSpace.s1),
                decoration: BoxDecoration(color: AppColors.surfaceVariant, shape: BoxShape.circle),
                child: Icon(icon, size: 20, color: fg),
              ),
              const SizedBox(width: AppSpace.s2),
              Expanded(child: Text(label, style: AppTypography.body.copyWith(fontWeight: FontWeight.w600, color: fg))),
            ],
          ),
        ),
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpace.s2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTypography.captionSm.copyWith(color: AppColors.textSecondary)),
          Text(value, style: AppTypography.bodySm.copyWith(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
