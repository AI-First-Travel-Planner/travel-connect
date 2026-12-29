import 'package:flutter/material.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/strings.dart';
import '../../../../core/models/models.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../data/expense_models.dart';
import 'rd22_widgets.dart';

abstract final class Rd22Sheets {
  static Future<String?> addMember(BuildContext context) {
    var name = '';
    return showAppSheet<String>(
      context: context,
      child: StatefulBuilder(
        builder: (ctx, setState) => Container(
          padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s3, AppSpace.s4, AppSpace.s5),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.sheet)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Rd22Widgets.sheetHeader(
                L10n.rd22AddMemberTitle,
                subtitle: L10n.rd22AddMemberBody,
                onClose: () => Navigator.pop(ctx),
              ),
              const SizedBox(height: AppSpace.s3),
              TextField(
                maxLength: 30,
                onChanged: (value) => setState(() => name = value.trim()),
                style: AppTypography.body.copyWith(color: AppColors.textPrimary),
                decoration: InputDecoration(
                  hintText: L10n.rd22MemberNameHint,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
                ),
              ),
              const SizedBox(height: AppSpace.s3),
              AppButton(
                label: L10n.rd22AddMember,
                block: true,
                onPressed: name.isEmpty ? null : () => Navigator.pop(ctx, name),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static Future<int?> pickDate(
    BuildContext context, {
    required Trip trip,
    required int current,
    required DateTime today,
  }) {
    final options = <int>[-1, for (var i = 0; i < trip.days.length; i++) i];
    return showAppSheet<int>(
      context: context,
      child: Rd22Widgets.sheet(
        context: context,
        title: L10n.expenseDateLabel,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final d in options)
              Rd22Widgets.sheetRow(
                leading: Icon(Icons.calendar_today_outlined, color: AppColors.primary),
                title: Rd22Format.when(trip, d, today: today),
                subtitle: d < 0 ? L10n.rd22DepositHint : L10n.rd22DayTitle(d),
                selected: d == current,
                onTap: () => Navigator.pop(context, d),
              ),
          ],
        ),
      ),
    );
  }

  static Future<(int?, String?)?> pickPlace(
    BuildContext context, {
    required Trip trip,
    required int? currentId,
    required String currentName,
  }) {
    final stops = <(int, String, String, int)>[];
    for (var d = 0; d < trip.days.length; d++) {
      for (final s in trip.days[d].stops) {
        stops.add((s.id, s.name, '${L10n.rd22DayTitle(d)}, ${clock(s.time)}', d));
      }
    }
    return showAppSheet<(int?, String?)>(
      context: context,
      child: Rd22Widgets.sheet(
        context: context,
        title: L10n.expensePlaceLabel,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (currentId != null || currentName.isNotEmpty)
              Rd22Widgets.sheetRow(
                leading: Icon(Icons.remove_circle_outline, color: AppColors.textSecondary),
                title: L10n.rd22NoPlace,
                selected: currentId == null && currentName.isEmpty,
                onTap: () => Navigator.pop(context, (null, '')),
              ),
            for (final s in stops)
              Rd22Widgets.sheetRow(
                leading: Icon(Icons.location_on_outlined, color: AppColors.primary),
                title: s.$2,
                subtitle: s.$3,
                selected: s.$1 == currentId,
                onTap: () => Navigator.pop(context, (s.$1, s.$2)),
              ),
          ],
        ),
      ),
    );
  }

  static Future<bool?> confirmLeave(BuildContext context) {
    return showAppDialog(
      context: context,
      title: L10n.rd22LeaveTitle,
      cancel: L10n.rd22Stay,
      confirm: L10n.rd22Discard,
      destructive: true,
    );
  }
}
