import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/l10n_context.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../../../core/models/models.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_overlay.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/place_image.dart';
import '../state/activity_detail_controller.dart';
import 'activity_detail_screen.dart';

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
    this.tripId,
    this.serverBacked = false,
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

  /// Có khi là lịch đã lưu: bấm một nơi mở RD-57 (TASK-028).
  final String? tripId;

  /// Lịch đọc từ máy chủ (TASK-051): máy chủ chưa có route sửa, nên thao tác sửa trên màn này chỉ báo
  /// "chưa hỗ trợ" và giữ nguyên lịch; RD-57 ẩn các hàng chưa có dữ liệu.
  final bool serverBacked;

  @override
  State<DayPlanView> createState() => DayPlanViewState();
}

class DayPlanViewState extends State<DayPlanView> {
  int _day = 0;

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

  /// RD-57: sửa đi qua repository; khi quay lại vẽ lại từ dữ liệu đã đổi, kết quả xoá hiện kèm Hoàn tác.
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
    final token = result.undoToken;
    final editor = ProviderScope.containerOf(context, listen: false).read(itineraryEditorProvider);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(result.message),
        duration: activityUndoDuration,
        action: token == null
            ? null
            : SnackBarAction(
                label: L10n.undo,
                onPressed: () async {
                  final undone = await editor.undo(tripId, token);
                  if (!mounted) return;
                  setState(() {});
                  if (undone case Err(:final failure)) {
                    // Hết hạn, lịch đã đổi tiếp: máy chủ gửi câu riêng (TASK-028 §7).
                    final text = failure is OfflineFailure
                        ? context.l10n.stateOfflineMessage
                        : failure.displayMessage ?? context.l10n.stateErrorMessage;
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
                  }
                },
              ),
      ));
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

  @override
  Widget build(BuildContext context) {
    final day = _current;
    final cover = widget.coverKey ?? PlaceImage.keyFor(widget.city);
    final end = widget.start.add(Duration(days: _days.length - 1));

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.only(bottom: 32),
            children: [
              _Cover(
                city: widget.city,
                planName: widget.planName,
                cover: cover,
                saved: widget.saved,
                range: widget.saved
                    ? dateRange(widget.start, end)
                    : '${_days.length} ngày',
                people: widget.people,
                activities: _days.fold(0, (t, d) => t + d.stops.length),
                onMap: () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Màn Bản đồ chuyến đi (RD-56) sẽ làm ở bước bản đồ.')),
                ),
                onTab: widget.onTabs,
              ),
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: SizedBox(
                  height: 56,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: [
                      for (var i = 0; i < _days.length; i++)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(_dayName(i)),
                            selected: i == _day,
                            onSelected: (_) => setState(() => _day = i),
                            selectedColor: AppColors.primary,
                            backgroundColor: AppColors.surface,
                            labelStyle: AppTypography.bodySm.copyWith(
                              fontWeight: FontWeight.w600,
                              color: i == _day ? AppColors.onPrimary : AppColors.textPrimary,
                            ),
                            side: BorderSide.none,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                          ),
                        ),
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ActionChip(
                          avatar: const Icon(Icons.add, size: 18),
                          label: const Text(L10n.addDay),
                          onPressed: _addDay,
                          backgroundColor: AppColors.surface,
                          side: BorderSide.none,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
                        ),
                      ),
                      IconButton(
                        onPressed: _dayMenu,
                        tooltip: '${L10n.dayMenu} ${_dayName(_day)}',
                        icon: const Icon(Icons.more_vert),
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
                    index: i,
                    dayColor: AppColors.mapDay[_day % AppColors.mapDay.length],
                    warnings: _warnings(day.stops[i], day.stops),
                    timeToNext: i < day.stops.length - 1 ? _estimateLeg(day.stops[i], day.stops[i + 1]) : null,
                    saved: widget.saved,
                    onTap: () => _editStop(day.stops[i]),
                    onSwap: day.stops[i].kind == StopKind.eat ? () => _swapStop(day.stops[i]) : null,
                  ),
              if (day.stops.isNotEmpty && _day < _days.length - 1)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: Row(
                    children: [
                      const Text('Đêm', style: AppTypography.captionSm),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(AppRadius.md)),
                          child: Row(
                            children: [
                              Icon(Icons.bed_outlined, color: AppColors.primary),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('Khách sạn trung tâm', style: TextStyle(fontWeight: FontWeight.w600)),
                                    Text('Trung tâm, ${widget.city}, Việt Nam', style: AppTypography.captionSm.copyWith(color: AppColors.textSecondary)),
                                  ],
                                ),
                              ),
                              Icon(Icons.swap_horiz, size: 20, color: AppColors.textSecondary),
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
    this.onTab,
  });

  final String city;
  final String planName;
  final String cover;
  final bool saved;
  final String range;
  final int people;
  final int activities;
  final VoidCallback onMap;
  final ValueChanged<String>? onTab;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        PlaceImage(name: cover, width: double.infinity, height: 216),
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [AppColors.textPrimary.withValues(alpha: 0.35), AppColors.textPrimary.withValues(alpha: 0.7)],
              ),
            ),
          ),
        ),
        Positioned(
          left: 16,
          right: 8,
          bottom: 0,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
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
                          style: AppTypography.titleXl.copyWith(color: AppColors.onPrimary),
                        ),
                        const SizedBox(height: 4),
                        // Màn hẹp hoặc chữ lớn: xuống dòng theo cụm thay vì tràn (BUG-019).
                        Wrap(
                          spacing: 8,
                          runSpacing: 2,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.calendar_today_outlined, size: 14, color: AppColors.onPrimary),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(range, style: AppTypography.captionSm.copyWith(color: AppColors.onPrimary)),
                                ),
                              ],
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.group_outlined, size: 14, color: AppColors.onPrimary),
                                const SizedBox(width: 4),
                                Text('$people', style: AppTypography.captionSm.copyWith(color: AppColors.onPrimary)),
                              ],
                            ),
                            Text('· $activities ${L10n.activities}', style: AppTypography.captionSm.copyWith(color: AppColors.onPrimary)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: onMap,
                    tooltip: 'Xem đường đi trên bản đồ',
                    icon: Icon(Icons.route, color: AppColors.onPrimary),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (saved && onTab != null)
                Row(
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
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              border: Border(
                                bottom: BorderSide(
                                  color: key == 'itinerary' ? AppColors.onPrimary : AppOverlay.transparent,
                                  width: 3,
                                ),
                              ),
                            ),
                            child: Text(
                              label,
                              textAlign: TextAlign.center,
                              style: AppTypography.bodySm.copyWith(
                                fontWeight: key == 'itinerary' ? FontWeight.w700 : FontWeight.w500,
                                color: key == 'itinerary' ? AppColors.onPrimary : AppColors.onPrimary.withValues(alpha: 0.7),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StopRow extends StatelessWidget {
  const _StopRow({
    required this.stop,
    required this.index,
    required this.dayColor,
    required this.warnings,
    required this.timeToNext,
    required this.saved,
    required this.onTap,
    this.onSwap,
  });

  final Stop stop;
  final int index;
  final Color dayColor;
  final List<String> warnings;
  final int? timeToNext;
  final bool saved;
  final VoidCallback onTap;
  final VoidCallback? onSwap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 48,
                child: Padding(
                  padding: const EdgeInsets.only(top: 14),
                  child: Text(clock(stop.time), style: AppTypography.bodySm.copyWith(fontWeight: FontWeight.w700)),
                ),
              ),
              SizedBox(
                width: 20,
                child: Column(
                  children: [
                    const SizedBox(height: 16),
                    Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(color: dayColor, shape: BoxShape.circle),
                      alignment: Alignment.center,
                      child: Text('${index + 1}', style: AppTypography.micro.copyWith(color: AppColors.onPrimary)),
                    ),
                    Container(
                      width: 2,
                      height: 70,
                      color: index == 0 ? AppOverlay.transparent : dayColor.withValues(alpha: 0.6),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: InkWell(
                  onTap: onTap,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      stop.name,
                                      style: AppTypography.body.copyWith(fontWeight: FontWeight.w700),
                                    ),
                                  ),
                                  if (stop.pinned) ...[
                                    const SizedBox(width: 4),
                                    Icon(Icons.push_pin, size: 14, color: AppColors.primary),
                                  ],
                                ],
                              ),
                              Text(
                                stop.address,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.captionSm.copyWith(color: AppColors.textSecondary),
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
                              Text(
                                '${clock(stop.time)} – ${clock(stop.time + stop.length)} · ${long(stop.length)}',
                                style: AppTypography.captionSm.copyWith(color: AppColors.textMuted),
                              ),
                            ],
                          ),
                        ),
                        if (onSwap != null)
                          IconButton(
                            onPressed: onSwap,
                            tooltip: L10n.swapEatery,
                            icon: Icon(Icons.swap_horiz, size: 20, color: AppColors.textSecondary),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (timeToNext != null)
            Padding(
              padding: const EdgeInsets.only(left: 76, bottom: 8),
              child: Row(
                children: [
                  Icon(Icons.directions_walk, size: 16, color: AppColors.textSecondary),
                  const SizedBox(width: 4),
                  Text('$timeToNext phút', style: AppTypography.captionSm.copyWith(color: AppColors.textSecondary)),
                ],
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
