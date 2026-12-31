import 'package:flutter/material.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_widgets.dart';
import '../state/expense_tab_controller.dart';

/// Tấm "Ở đâu" (RD-22): chọn một hoạt động trong lịch, hoặc không gắn nơi nào. Đóng tấm mà không chọn thì trả `null`.
Future<({String? activityId})?> showExpensePlaceSheet(
  BuildContext context, {
  required List<ExpensePlace> places,
  required String? selected,
  required DateTime day,
}) => showAppSheet(context: context, child: _PlaceSheet(places: places, selected: selected, day: day));

class _PlaceSheet extends StatefulWidget {
  const _PlaceSheet({required this.places, required this.selected, required this.day});

  final List<ExpensePlace> places;
  final String? selected;

  /// Ngày đang chọn ở "Ngày chi": tấm mở ra cuộn tới ngày này.
  final DateTime day;

  @override
  State<_PlaceSheet> createState() => _PlaceSheetState();
}

class _PlaceSheetState extends State<_PlaceSheet> {
  final _target = GlobalKey();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final row = _target.currentContext;
      if (row != null) Scrollable.ensureVisible(row);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final places = [...widget.places]
      ..sort((a, b) {
        final byDay = a.date.compareTo(b.date);
        return byDay != 0 ? byDay : a.startTime.compareTo(b.startTime);
      });
    final target = places.where((p) => DateUtils.isSameDay(p.date, widget.day)).firstOrNull;
    return SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.7),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpace.s4 + AppSpace.s1, AppSpace.s4, AppSpace.s4, AppSpace.s2),
              child: Text(L10n.expenseWhere, style: AppTypography.titleMd),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: AppSpace.s4),
                child: Column(
                  children: [
                    _option(l10n.expenseNoPlace, null),
                    for (final place in places)
                      _option(
                        place.name,
                        place.activityId,
                        key: identical(place, target) ? _target : null,
                        when: l10n.expensePlaceWhen(dayMonth(place.date), clock(place.startTime)),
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

  Widget _option(String label, String? activityId, {Key? key, String? when}) {
    final selected = activityId == widget.selected;
    return ListTile(
      key: key,
      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpace.s4 + AppSpace.s1),
      title: Text(label, style: AppTypography.body),
      subtitle: when == null
          ? null
          : Text(when, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
      selected: selected,
      trailing: selected ? Icon(Icons.check, color: AppColors.primary) : null,
      onTap: () => Navigator.of(context).pop((activityId: activityId)),
    );
  }
}
