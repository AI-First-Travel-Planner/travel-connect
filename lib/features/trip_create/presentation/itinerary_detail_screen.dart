import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../home/presentation/home_screen.dart';
import '../../map/presentation/trip_map_screen.dart';
import '../domain/itinerary_ops.dart';
import '../domain/sample_itinerary.dart';
import '../domain/saved_trip.dart';
import '../domain/saved_trip_store.dart';
import '../domain/trip_request.dart';
import 'activity_form_sheet.dart';
import 'trip_save_flow.dart';

class ItineraryDetailScreen extends StatefulWidget {
  const ItineraryDetailScreen({
    super.key,
    required this.trip,
    required this.optionName,
    this.travelers,
    this.estimate,
    this.savedTrip,
    this.onTripUpdated,
  });

  final TripRequest trip;
  final String optionName;
  final int? travelers;
  final int? estimate;
  final SavedTrip? savedTrip;
  final ValueChanged<SavedTrip>? onTripUpdated;

  @override
  State<ItineraryDetailScreen> createState() => _ItineraryDetailScreenState();
}

class _ItineraryDetailScreenState extends State<ItineraryDetailScreen> {
  static const _muted = Color(0xFF64748B);
  static const _warningSubtle = Color(0xFFFFFBEB);
  static const _warning = Color(0xFFB45309);
  static const _border = Color(0xFFE2E8F0);
  static const _body = Color(0xFF475569);

  int _selectedDay = 0;
  final Map<int, List<ItineraryActivity>> _plans = {};
  final Map<int, List<ItineraryActivity>> _baseline = {};
  bool _isEditing = false;

  bool get _isSavedTrip => widget.savedTrip != null;

  bool get _editable => !_isSavedTrip || _isEditing;

  bool get _hasChanges {
    if (_plans.length != _baseline.length) return true;
    for (final entry in _plans.entries) {
      final original = _baseline[entry.key];
      if (original == null || original.length != entry.value.length) {
        return true;
      }
      for (var i = 0; i < entry.value.length; i++) {
        final a = entry.value[i];
        final b = original[i];
        if (a.id != b.id ||
            a.title != b.title ||
            a.place != b.place ||
            a.start != b.start ||
            a.durationMinutes != b.durationMinutes) {
          return true;
        }
      }
    }
    return false;
  }

  String get _draftKey => itineraryKey(
        destinations: widget.trip.destinations,
        departDate: widget.trip.departDate,
        returnDate: widget.trip.returnDate,
        optionName: widget.optionName,
      );

  @override
  void initState() {
    super.initState();
    final store = ItineraryDraftStore.instance;
    for (var i = 0; i < _days.length; i++) {
      final saved = store.read(key: _draftKey, dayIndex: i);
      if (saved != null) _plans[i] = List.of(saved);
    }
    for (var i = 0; i < _days.length; i++) {
      _planFor(i);
    }
    _snapshotBaseline();
  }

  void _snapshotBaseline() {
    _baseline
      ..clear()
      ..addAll({
        for (final entry in _plans.entries)
          entry.key: List.of(entry.value),
      });
  }

  void _startEditing() {
    setState(() {
      _snapshotBaseline();
      _isEditing = true;
    });
  }

  void _cancelEditing() {
    setState(() {
      _plans
        ..clear()
        ..addAll({
          for (final entry in _baseline.entries)
            entry.key: List.of(entry.value),
        });
      _isEditing = false;
    });
  }

  Future<void> _confirmDiscard() async {
    if (!_hasChanges) {
      _cancelEditing();
      return;
    }
    final discard = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Bỏ thay đổi?'),
        content: const Text('Các thay đổi chưa lưu sẽ bị mất.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Tiếp tục chỉnh sửa'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Bỏ thay đổi'),
          ),
        ],
      ),
    );
    if (discard == true && mounted) _cancelEditing();
  }

  void _saveChanges() {
    final saved = widget.savedTrip;
    if (saved == null) return;
    final store = ItineraryDraftStore.instance;
    final days = <SavedTripDay>[];
    for (var i = 0; i < _days.length; i++) {
      final activities = _planFor(i);
      store.write(key: _draftKey, dayIndex: i, activities: activities);
      days.add(SavedTripDay(index: i, activities: activities));
    }
    final updated = SavedTripStore.instance.save(
      saved.copyWith(days: days),
    );
    widget.onTripUpdated?.call(updated);
    setState(() {
      _snapshotBaseline();
      _isEditing = false;
    });
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      const SnackBar(
        content: Text('Đã cập nhật lịch trình'),
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.all(16),
      ),
    );
  }

  bool get _hasUnsavedWork => !_isSavedTrip || _hasChanges;

  Future<void> _goHome() async {
    if (_hasUnsavedWork) {
      final leave = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Rời khỏi lịch trình?'),
          content: const Text('Những thay đổi chưa lưu sẽ bị mất.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Ở lại'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Về trang chủ'),
            ),
          ],
        ),
      );
      if (leave != true || !mounted) return;
    }
    final navigator = Navigator.of(context);
    HomeScreen.requestedTab.value = 0;
    if (HomeScreen.isMounted) {
      navigator.popUntil(
        (route) =>
            route.settings.name == HomeScreen.routeName || route.isFirst,
      );
    } else {
      navigator.pushAndRemoveUntil(
        MaterialPageRoute<void>(
          settings: const RouteSettings(name: HomeScreen.routeName),
          builder: (_) => const HomeScreen(),
        ),
        (route) => false,
      );
    }
  }

  void _saveItinerary() {
    saveTripAndOpen(
      context,
      trip: widget.trip,
      optionName: widget.optionName,
      estimate: widget.estimate,
      travelers: widget.travelers,
    );
  }

  List<DateTime> get _days {
    final from = widget.trip.depart;
    final to = widget.trip.returns;
    if (from == null || to == null || to.isBefore(from)) return const [];
    return [
      for (var d = from; !d.isAfter(to); d = d.add(const Duration(days: 1))) d,
    ];
  }

  List<ItineraryActivity> _planFor(int index) {
    return _plans.putIfAbsent(
      index,
      () => sampleOptionPlan(
        trip: widget.trip,
        optionName: widget.optionName,
        dayNumber: index + 1,
      ).days.first.activities,
    );
  }

  void _openMap() {
    final days = _days;
    if (days.isEmpty) return;
    final index = _selectedDay.clamp(0, days.length - 1);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TripMapScreen(
          title: widget.optionName,
          destinationNames: widget.trip.destinations,
          dateRange: tripDateRange(widget.trip),
          initialDayIndex: index,
          days: mapDaysFromTrip(widget.trip, [
            for (var i = 0; i < days.length; i++) _planFor(i),
          ]),
        ),
      ),
    );
  }

  void _commit(int dayIndex, List<ItineraryActivity> activities) {
    _plans[dayIndex] = activities;
    ItineraryDraftStore.instance.write(
      key: _draftKey,
      dayIndex: dayIndex,
      activities: activities,
    );
  }

  String _two(int v) => v.toString().padLeft(2, '0');

  String _short(DateTime d) => '${_two(d.day)}/${_two(d.month)}';

  String _long(DateTime d) => '${_two(d.day)}/${_two(d.month)}/${d.year}';

  String _timeLabel(ItineraryActivity activity) {
    final start = parseClock(activity.start);
    final duration = activity.durationMinutes;
    if (start == null || duration == null) return '';
    final end = formatClock(start + duration);
    final hours = duration ~/ 60;
    final mins = duration % 60;
    final span = [
      if (hours > 0) '$hours giờ',
      if (mins > 0) '$mins phút',
    ].join(' ');
    return '${activity.start} – $end · $span';
  }

  void _deleteActivity(int dayIndex, ItineraryActivity activity) {
    setState(() {
      _commit(dayIndex, deleteActivity(_planFor(dayIndex), activity.id));
    });
  }

  void _reorder(int dayIndex, int oldIndex, int newIndex) {
    setState(() {
      _commit(
        dayIndex,
        applyReorder(_planFor(dayIndex), oldIndex, newIndex),
      );
    });
  }

  Future<void> _editActivity(
    int dayIndex,
    ItineraryActivity activity,
  ) async {
    final draft = await showActivityFormSheet(context, activity: activity);
    if (draft == null || !mounted) return;
    final updated = activity.copyWith(
      title: draft.title,
      place: draft.place,
      start: draft.start,
      clearStart: draft.start == null,
      durationMinutes: draft.durationMinutes,
      clearDuration: draft.durationMinutes == null,
    );
    setState(() {
      _commit(dayIndex, replaceActivity(_planFor(dayIndex), updated));
    });
  }

  Future<void> _addActivity(int dayIndex) async {
    final draft = await showActivityFormSheet(context);
    if (draft == null || !mounted) return;
    setState(() {
      _commit(
        dayIndex,
        addActivity(
          _planFor(dayIndex),
          ItineraryActivity(
            id: 'new-${ItineraryDraftStore.instance.nextId}',
            title: draft.title,
            place: draft.place,
            start: draft.start,
            durationMinutes: draft.durationMinutes,
          ),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final days = _days;
    final index = days.isEmpty ? 0 : _selectedDay.clamp(0, days.length - 1);
    final plan = _planFor(index);

    return PopScope(
      canPop: !(_isEditing && _hasChanges),
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _confirmDiscard();
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.surface,
          leading: IconButton(
            onPressed: () {
              if (_isEditing && _hasChanges) {
                _confirmDiscard();
              } else {
                Navigator.of(context).maybePop();
              }
            },
            icon: const Icon(Icons.arrow_back),
          ),
          title: Text(
            widget.optionName,
            style: (textTheme.bodyMedium ?? const TextStyle()).copyWith(
              color: AppColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          actions: [
            if (_editable)
              IconButton(
                onPressed: days.isEmpty ? null : () => _editDayTitle(index),
                icon: const Icon(Icons.edit_outlined),
                color: AppColors.textPrimary,
              ),
            IconButton(
              onPressed: _goHome,
              icon: const Icon(Icons.home_outlined),
              iconSize: 24,
              color: AppColors.textPrimary,
              tooltip: 'Về trang chủ',
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints.tightFor(width: 48, height: 48),
            ),
          ],
        ),
        body: Column(
          children: [
            Expanded(
              child: ReorderableListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                buildDefaultDragHandles: false,
                itemCount: plan.length,
                onReorderItem: _editable
                    ? (oldIndex, newIndex) => _reorder(index, oldIndex, newIndex)
                    : (oldIndex, newIndex) {},
                proxyDecorator: (child, i, animation) {
                  return AnimatedBuilder(
                    animation: animation,
                    builder: (context, child) {
                      final t = Curves.easeOutCubic.transform(animation.value);
                      return Transform.scale(
                        scale: 1 + 0.02 * t,
                        child: Material(
                          color: Colors.transparent,
                          elevation: 10 * t,
                          shadowColor: const Color(0x400F172A),
                          borderRadius: BorderRadius.circular(12),
                          child: child,
                        ),
                      );
                    },
                    child: child,
                  );
                },
                header: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (days.isNotEmpty)
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            for (var i = 0; i < days.length; i++) ...[
                              if (i > 0) const SizedBox(width: 8),
                              _DayChip(
                                label: 'Ngày ${i + 1}',
                                date: _short(days[i]),
                                selected: i == index,
                                onTap: () => setState(() => _selectedDay = i),
                              ),
                            ],
                          ],
                        ),
                      ),
                    const SizedBox(height: 12),
                    if (days.isNotEmpty)
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Ngày ${index + 1} · ${_long(days[index])}',
                              style:
                                  (textTheme.bodyMedium ?? const TextStyle())
                                      .copyWith(
                                color: AppColors.textPrimary,
                                fontSize: 18,
                                height: 24 / 18,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    if (days.isNotEmpty && _editable) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.touch_app_outlined,
                            size: 14,
                            color: _muted,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Nhấn giữ và kéo để sắp xếp',
                            style: (textTheme.bodySmall ?? const TextStyle())
                                .copyWith(color: _muted, fontSize: 12),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 12),
                  ],
                ),
                footer: _editable
                    ? Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: OutlinedButton(
                          onPressed:
                              days.isEmpty ? null : () => _addActivity(index),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 48),
                            foregroundColor: AppColors.primary,
                            side: const BorderSide(color: AppColors.primary),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.add, size: 20),
                              SizedBox(width: 8),
                              Text('Thêm hoạt động'),
                            ],
                          ),
                        ),
                      )
                    : null,
                itemBuilder: (context, i) {
                  final activity = plan[i];
                  return Padding(
                    key: ValueKey(activity.id),
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _ActivityCard(
                          activity: activity,
                          dragIndex: i,
                          draggable: _editable,
                          border: _border,
                          body: _body,
                          warning: _warning,
                          warningSubtle: _warningSubtle,
                          timeLabel: _timeLabel(activity),
                          onEdit: _editable
                              ? () => _editActivity(index, activity)
                              : null,
                          onDelete: _editable
                              ? () => _deleteActivity(index, activity)
                              : null,
                        ),
                        if (activity.travelToNext != null)
                          _TravelRow(travel: activity.travelToNext!),
                      ],
                    ),
                  );
                },
              ),
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(top: BorderSide(color: Color(0xFFF1F5F9))),
              ),
              child: SafeArea(
                top: false,
                child: Row(
                  children: [
                    SizedBox(
                      height: 48,
                      child: OutlinedButton(
                        onPressed: days.isEmpty ? null : _openMap,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.primary,
                          side: const BorderSide(color: AppColors.primary),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('Xem bản đồ'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SizedBox(
                        height: 48,
                        child: _bottomPrimary(days),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bottomPrimary(List<DateTime> days) {
    if (!_isSavedTrip) {
      return FilledButton(
        onPressed: days.isEmpty ? null : _saveItinerary,
        child: const Text('Lưu lịch trình'),
      );
    }
    if (!_isEditing) {
      return FilledButton(
        onPressed: days.isEmpty ? null : _startEditing,
        child: const Text('Chỉnh sửa lịch trình'),
      );
    }
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: _confirmDiscard,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: const BorderSide(color: AppColors.primary),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Hủy'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: FilledButton(
            onPressed: _hasChanges ? _saveChanges : null,
            child: const Text('Lưu thay đổi'),
          ),
        ),
      ],
    );
  }

  Future<void> _editDayTitle(int index) async {
    final days = _days;
    if (days.isEmpty) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Ngày ${index + 1} · ${_long(days[index])}'),
      ),
    );
  }
}

class _DayChip extends StatelessWidget {
  const _DayChip({
    required this.label,
    required this.date,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String date;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 72,
        height: 56,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border:
              selected ? null : Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.clip,
              style: TextStyle(
                fontSize: 14,
                height: 20 / 14,
                fontWeight: FontWeight.w500,
                color: selected ? AppColors.onPrimary : AppColors.textPrimary,
              ),
            ),
            Text(
              date,
              maxLines: 1,
              overflow: TextOverflow.clip,
              style: TextStyle(
                fontSize: 12,
                height: 16 / 12,
                color: selected ? AppColors.onPrimary : const Color(0xFF475569),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TravelRow extends StatelessWidget {
  const _TravelRow({required this.travel});

  final ItineraryTravel travel;

  @override
  Widget build(BuildContext context) {
    final unknown = !travel.known;
    return Padding(
      padding: const EdgeInsets.fromLTRB(60, 4, 0, 0),
      child: Row(
        children: [
          Icon(
            unknown ? Icons.error_outline : Icons.route_outlined,
            size: 16,
            color: unknown ? const Color(0xFFB45309) : const Color(0xFF475569),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              travel.label,
              style: TextStyle(
                fontSize: 12,
                height: 16 / 12,
                color:
                    unknown ? const Color(0xFFB45309) : const Color(0xFF475569),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActivityCard extends StatelessWidget {
  const _ActivityCard({
    required this.activity,
    required this.dragIndex,
    required this.draggable,
    required this.border,
    required this.body,
    required this.warning,
    required this.warningSubtle,
    required this.timeLabel,
    required this.onEdit,
    required this.onDelete,
  });

  final ItineraryActivity activity;
  final int dragIndex;
  final bool draggable;
  final Color border;
  final Color body;
  final Color warning;
  final Color warningSubtle;
  final String timeLabel;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  Widget get _cardBody => Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 8, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              activity.title,
              style: const TextStyle(
                fontSize: 18,
                height: 24 / 18,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            if (activity.place.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                activity.place,
                style: TextStyle(
                  fontSize: 13,
                  height: 18 / 13,
                  color: body,
                ),
              ),
            ],
            if (timeLabel.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                timeLabel,
                style: TextStyle(
                  fontSize: 12,
                  height: 16 / 12,
                  color: body,
                ),
              ),
            ],
            if (activity.durationMinutes == null) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: warningSubtle,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Chưa có thời lượng – thêm giờ thủ công',
                  style: TextStyle(
                    fontSize: 12,
                    height: 16 / 12,
                    color: warning,
                  ),
                ),
              ),
            ],
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final missing = activity.durationMinutes == null;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 48,
          child: Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Text(
              activity.start ?? '--:--',
              style: TextStyle(
                fontSize: 14,
                height: 20 / 14,
                fontWeight: FontWeight.w500,
                color: activity.start == null ? body : AppColors.textPrimary,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: missing ? warning : border),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: draggable
                      ? ReorderableDelayedDragStartListener(
                          index: dragIndex,
                          child: _cardBody,
                        )
                      : _cardBody,
                ),
                if (onEdit != null || onDelete != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4, right: 4, bottom: 4),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (onEdit != null)
                          _CardAction(
                            icon: Icons.edit_outlined,
                            tooltip: 'Sửa hoạt động',
                            onTap: onEdit!,
                          ),
                        if (onDelete != null)
                          _CardAction(
                            icon: Icons.delete_outline,
                            tooltip: 'Xóa hoạt động',
                            onTap: onDelete!,
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _CardAction extends StatelessWidget {
  const _CardAction({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onTap,
      icon: Icon(icon),
      iconSize: 20,
      color: const Color(0xFF64748B),
      tooltip: tooltip,
      constraints: const BoxConstraints.tightFor(width: 44, height: 44),
      padding: EdgeInsets.zero,
      style: IconButton.styleFrom(tapTargetSize: MaterialTapTargetSize.padded),
    );
  }
}
