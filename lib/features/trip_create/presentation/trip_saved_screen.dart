import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../domain/budget_status.dart';
import '../domain/itinerary_ops.dart';
import '../domain/saved_trip.dart';
import '../domain/saved_trip_store.dart';
import '../../map/domain/map_day.dart';
import '../../map/presentation/trip_map_screen.dart';
import 'itinerary_detail_screen.dart';

const String tripSavedMessage = 'Đã lưu lịch trình vào tài khoản';

const _pill = Color(0xFFD9F2EE);
const _border = Color(0xFFE2E8F0);
const _infoSubtle = Color(0xFFEFF6FF);
const _infoBorder = Color(0xFFBFDBFE);
const _infoText = Color(0xFF1E3A8A);
const _infoIcon = Color(0xFF1D4ED8);
const _snackbar = Color(0xFF0F172A);
const _statusWithin = Color(0xFF15803D);
const _statusOver = Color(0xFFB91C1C);

class TripSavedScreen extends StatefulWidget {
  const TripSavedScreen({
    super.key,
    required this.savedTrip,
    this.justSaved = false,
  });

  final SavedTrip savedTrip;
  final bool justSaved;

  @override
  State<TripSavedScreen> createState() => _TripSavedScreenState();
}

class _TripSavedScreenState extends State<TripSavedScreen> {
  late SavedTrip _trip = widget.savedTrip;

  @override
  void initState() {
    super.initState();
    if (widget.justSaved) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _showSavedNotice());
    }
  }

  void _showSavedNotice() {
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.check_circle_outline, size: 20, color: Colors.white),
            SizedBox(width: 12),
            Expanded(child: Text(tripSavedMessage)),
          ],
        ),
        backgroundColor: _snackbar,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _openItinerary() {
    final store = ItineraryDraftStore.instance;
    for (final day in widget.savedTrip.days) {
      store.write(
        key: widget.savedTrip.key,
        dayIndex: day.index,
        activities: day.activities,
      );
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ItineraryDetailScreen(
          trip: widget.savedTrip.trip,
          optionName: widget.savedTrip.optionName,
          travelers: _trip.travelers,
          estimate: _trip.estimate,
          savedTrip: _trip,
          onTripUpdated: (updated) {
            if (mounted) setState(() => _trip = updated);
          },
        ),
      ),
    );
  }

  Future<void> _editTravelers() async {
    final current = _trip.travelers;
    final count = await showTravelersSheet(context, initial: current);
    if (count == null || !mounted) return;
    final updated = SavedTripStore.instance.save(
      _trip.copyWith(travelers: count, savedAt: DateTime.now()),
    );
    setState(() => _trip = updated);
  }

  void _openMap() {
    final days = _trip.days;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TripMapScreen(
          title: _trip.optionName,
          destinationNames: _trip.destinations,
          dateRange: _trip.dateRangeLabel,
          initialDayIndex: 0,
          days: [
            for (var i = 0; i < days.length; i++)
              MapDay(
                date: _trip.trip.depart?.add(Duration(days: i)),
                activities: days[i].activities,
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final trip = _trip;
    final estimate = trip.estimate;
    final budgetStatus = estimate == null || trip.budget <= 0
        ? null
        : budgetStatusFor(estimate: estimate, budget: trip.budget);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        leading: IconButton(
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.arrow_back),
        ),
        title: Text(
          'Chuyến đi',
          style: (textTheme.bodyMedium ?? const TextStyle()).copyWith(
            color: AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            trip.name,
                            style: (textTheme.headlineSmall ??
                                    const TextStyle())
                                .copyWith(
                              fontSize: 26,
                              height: 36 / 26,
                              letterSpacing: -0.3,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          margin: const EdgeInsets.only(top: 6),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: _pill,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            trip.status,
                            style: const TextStyle(
                              fontSize: 12,
                              height: 16 / 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _InfoCard(
                      rows: [
                        _InfoRow(
                          Icons.place_outlined,
                          trip.destinations.join(', '),
                        ),
                        _InfoRow(
                          Icons.calendar_month_outlined,
                          trip.dateLabel,
                        ),
                        _InfoRow(
                          Icons.account_balance_wallet_outlined,
                          trip.budgetLabel,
                        ),
                        _InfoRow(
                          Icons.payments_outlined,
                          trip.estimateLabel,
                        ),
                        if (budgetStatus != null)
                          _InfoRow(
                            Icons.compare_arrows,
                            budgetStatus.comparisonLabel,
                            budgetStatus.withinBudget
                                ? _statusWithin
                                : _statusOver,
                          ),
                        _InfoRow(
                          Icons.groups_outlined,
                          trip.travelersLabel,
                        ),
                        _InfoRow(Icons.star_outline, trip.optionLabel),
                      ],
                    ),
                    if (trip.travelers == null) ...[
                      const SizedBox(height: 16),
                      _InfoNotice(
                        text: 'Chưa nhập số người. Bổ sung để tính các chi phí '
                            'phụ thuộc số người.',
                        actionLabel: 'Bổ sung số người',
                        onAction: _editTravelers,
                      ),
                    ],
                  ],
                ),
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
                        onPressed: _openMap,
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
                        child: FilledButton(
                          onPressed: _openItinerary,
                          child: const Text('Mở lịch trình'),
                        ),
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
}

class _InfoRow {
  const _InfoRow(this.icon, this.text, [this.color]);

  final IconData icon;
  final String text;
  final Color? color;
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.rows});

  final List<_InfoRow> rows;

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(
      fontSize: 14,
      height: 20 / 14,
      color: AppColors.textPrimary,
    );
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(rows[i].icon, size: 20, color: AppColors.textSecondary),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    rows[i].text,
                    style: rows[i].color == null
                        ? style
                        : style.copyWith(
                            color: rows[i].color,
                            fontWeight: FontWeight.w600,
                          ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _InfoNotice extends StatelessWidget {
  const _InfoNotice({
    required this.text,
    this.actionLabel,
    this.onAction,
  });

  final String text;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _infoSubtle,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _infoBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.info_outline, size: 16, color: _infoIcon),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  text,
                  style: const TextStyle(
                    fontSize: 12,
                    height: 18 / 12,
                    color: _infoText,
                  ),
                ),
              ),
            ],
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: onAction,
                style: TextButton.styleFrom(
                  foregroundColor: _infoIcon,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  minimumSize: const Size(0, 36),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  textStyle: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                child: Text(actionLabel!),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

Future<int?> showTravelersSheet(
  BuildContext context, {
  int? initial,
}) {
  return showModalBottomSheet<int>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: const Color(0x800F172A),
    builder: (_) => _TravelersSheet(initial: initial),
  );
}

class _TravelersSheet extends StatefulWidget {
  const _TravelersSheet({this.initial});

  final int? initial;

  @override
  State<_TravelersSheet> createState() => _TravelersSheetState();
}

class _TravelersSheetState extends State<_TravelersSheet> {
  static const _muted = Color(0xFF64748B);
  static const _helper = Color(0xFF94A3B8);

  late int _count = widget.initial ?? 1;

  @override
  Widget build(BuildContext context) {
    const labelStyle = TextStyle(
      fontSize: 15,
      height: 20 / 15,
      color: AppColors.textPrimary,
    );
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        16 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Số người đi',
                    style: labelStyle.copyWith(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 4),
            const Text(
              'Chi phí phụ thuộc số người chỉ được tính khi đã nhập số người.',
              style: TextStyle(
                fontSize: 13,
                height: 18 / 13,
                color: _muted,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text('Số người', style: labelStyle),
                  ),
                  IconButton(
                    onPressed: _count > 1
                        ? () => setState(() => _count--)
                        : null,
                    icon: const Icon(Icons.remove),
                  ),
                  SizedBox(
                    width: 40,
                    child: Center(
                      child: Text(
                        '$_count',
                        style: labelStyle.copyWith(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => setState(() => _count++),
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Chi phí dự kiến giữ nguyên, không tự tính lại theo số người.',
              style: TextStyle(
                fontSize: 12,
                height: 16 / 12,
                color: _helper,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 48,
              child: FilledButton(
                onPressed: () => Navigator.of(context).pop(_count),
                child: const Text('Lưu số người'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
