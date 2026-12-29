import 'package:flutter/material.dart';

import '../../../../app/app_state.dart';
import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/strings.dart';
import '../../../../core/models/models.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/app_mascot.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../../core/widgets/place_image.dart';
import '../../../trips/data/rd11_data.dart';
import '../../data/expense_models.dart';
import 'rd22_expense_screen.dart';
import 'rd22_spend_tab.dart';
import 'rd22_widgets.dart';

class Rd22WalletScreen extends StatefulWidget {
  const Rd22WalletScreen({super.key});

  static Future<void> open(BuildContext context) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const Rd22WalletScreen()),
    );
  }

  @override
  State<Rd22WalletScreen> createState() => _Rd22WalletScreenState();
}

class _Rd22WalletScreenState extends State<Rd22WalletScreen> {
  void _refresh() => setState(() {});

  List<Trip> _tripsWithExpenses() {
    final state = AppScope.read(context);
    for (final trip in state.trips) {
      Rd22Repository.syncFromStops(trip);
    }
    return state.trips.where((t) => Rd22Repository.spent(t.id) > 0).toList()
      ..sort((a, b) => b.start.compareTo(a.start));
  }

  List<Trip> _allTrips() {
    final state = AppScope.read(context);
    return state.trips.toList()..sort((a, b) => b.start.compareTo(a.start));
  }

  Future<void> _openNew() async {
    final trips = _allTrips();
    if (trips.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(L10n.rd22NoTripAvailable)));
      return;
    }
    Trip? chosen = trips.length == 1 ? trips.first : null;
    chosen ??= await showAppSheet<Trip>(
      context: context,
      child: Rd22Widgets.sheet(
        context: context,
        title: L10n.rd22ChooseTrip,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final t in trips)
              Rd22Widgets.sheetRow(
                leading: Icon(Icons.calendar_today_outlined, color: AppColors.primary),
                title: t.title,
                subtitle: dateRange(t.start, t.end),
                onTap: () => Navigator.pop(context, t),
              ),
          ],
        ),
      ),
    );
    if (!mounted || chosen == null) return;
    await Rd22ExpenseScreen.open(
      context,
      Rd22ExpenseArgs(trip: chosen, onSaved: _refresh, onDeleted: _refresh),
    );
    if (mounted) _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final trips = _tripsWithExpenses();
    final all = trips.fold<int>(0, (t, x) => t + Rd22Repository.spent(x.id));
    final mine = trips.fold<int>(0, (t, x) => t + Rd22Split.myPart(x.id));
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Stack(
          children: [
            ListView(
              padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s2, AppSpace.s4, 120),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpace.s1, AppSpace.s2, AppSpace.s1, AppSpace.s5),
                  child: Row(
                    children: [
                      AppIconButton(icon: Icons.arrow_back, label: L10n.back, onPressed: () => Navigator.of(context).maybePop()),
                      const SizedBox(width: AppSpace.s2),
                      Expanded(child: Text(L10n.rd22WalletTitle, style: AppTypography.titleLg.copyWith(color: AppColors.textPrimary))),
                    ],
                  ),
                ),
                if (trips.isEmpty)
                  Rd22Widgets.emptyState(
                    mood: MascotMood.hi,
                    title: L10n.rd22WalletEmpty,
                    body: L10n.rd22WalletEmptyBody,
                  )
                else ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(AppSpace.s1, 0, AppSpace.s1, AppSpace.s5),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          L10n.rd22WalletTotal(trips.length),
                          style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: AppSpace.s1),
                        Text(money(all), style: AppTypography.display.copyWith(color: AppColors.textPrimary)),
                        if (mine != all) ...[
                          const SizedBox(height: AppSpace.s2),
                          Text(
                            '${L10n.rd22WalletYourPart} ${money(mine)}',
                            style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
                          ),
                        ],
                      ],
                    ),
                  ),
                  for (final t in trips) ...[
                    _TripCard(trip: t, onTap: () async {
                      await Rd22SpendTab.openStandalone(context, t);
                      if (mounted) _refresh();
                    }),
                    const SizedBox(height: AppSpace.s3),
                  ],
                ],
              ],
            ),
            if (_allTrips().isNotEmpty)
              Positioned(
                right: AppSpace.s4,
                bottom: AppSpace.s5,
                child: FloatingActionButton(
                  heroTag: 'rd22WalletFab',
                  tooltip: L10n.rd22AddExpenseFab,
                  onPressed: _openNew,
                  child: const Icon(Icons.add),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TripCard extends StatelessWidget {
  const _TripCard({required this.trip, required this.onTap});

  final Trip trip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final spent = Rd22Repository.spent(trip.id);
    final budget = Rd22Repository.budgetOf(trip);
    final mine = Rd22Split.myPart(trip.id);
    final ratio = Rd22Format.progress(spent, budget);
    final over = budget != null && budget > 0 && spent > budget;
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.card),
      elevation: AppElevation.card,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.card),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpace.s3, AppSpace.s3, AppSpace.s4, AppSpace.s3),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.lg + 2),
                child: PlaceImage(
                  name: Rd11Data.coverOf(trip),
                  width: 92,
                  height: 116,
                ),
              ),
              const SizedBox(width: AppSpace.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      trip.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary),
                    ),
                    const SizedBox(height: AppSpace.s1),
                    Text(dateRange(trip.start, trip.end), style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
                    const SizedBox(height: AppSpace.s2),
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(text: money(spent), style: AppTypography.money.copyWith(color: AppColors.textPrimary)),
                          if (budget != null && budget > 0)
                            TextSpan(text: ' / ${money(budget)}', style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
                        ],
                      ),
                    ),
                    if (budget != null && budget > 0) ...[
                      const SizedBox(height: AppSpace.s2),
                      Rd22Widgets.progressBar(ratio, over ? AppColors.error : AppColors.primary),
                    ],
                    if (mine != spent) ...[
                      const SizedBox(height: AppSpace.s1),
                      Text(
                        '${L10n.rd22WalletYourPart} ${money(mine)}',
                        style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
