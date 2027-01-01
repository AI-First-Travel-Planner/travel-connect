import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/shared/trip_list/domain/trip_manage.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/state_view.dart';
import '../../state/checkin_trips.dart';
import 'checkin_sheet.dart';

/// Tấm "Gắn với chuyến nào?" (RD-50k, TASK-237). Trả chuyến đã chọn, `trip: null` là không gắn; đóng tấm thì `null`.
/// [selected]: đọc mã chuyến đang gắn, theo dõi suốt lúc tấm mở vì app có thể gắn sẵn khi danh sách vừa về.
/// [none]: có mục "Không gắn chuyến". [costVnd]: chi phí của bài, sẽ ghi vào Chi tiêu của chuyến.
Future<({TripSummary? trip})?> showCheckinTripSheet(
  BuildContext context, {
  required int? costVnd,
  bool none = false,
  String? Function(WidgetRef ref)? selected,
}) => openCheckinSheet<({TripSummary? trip})>(context, _TripSheet(costVnd: costVnd, none: none, selected: selected));

class _TripSheet extends ConsumerWidget {
  const _TripSheet({required this.costVnd, required this.none, required this.selected});

  final int? costVnd;
  final bool none;
  final String? Function(WidgetRef ref)? selected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final value = ref.watch(checkinTripsProvider);
    final trips = value.isLoading ? null : value.value;
    if (value.hasError && !value.isLoading) {
      return CheckinSheet(
        title: l10n.checkinTripTitle,
        children: [StateView.failure(value.error!, onRetry: () => ref.invalidate(checkinTripsProvider))],
      );
    }
    if (trips == null) {
      return CheckinSheet(
        title: l10n.checkinTripTitle,
        children: const [
          Padding(
            padding: EdgeInsets.all(AppSpace.s6),
            child: Center(child: CircularProgressIndicator()),
          ),
        ],
      );
    }
    if (trips.isEmpty) {
      return CheckinSheet(title: l10n.checkinTripTitle, children: [CheckinSheetNote(l10n.checkinTripEmpty)]);
    }
    final chosenId = selected?.call(ref);
    final chosen = trips.where((trip) => trip.id == chosenId).firstOrNull;
    return CheckinOptionSheet<({TripSummary? trip})>(
      title: l10n.checkinTripTitle,
      notes: [l10n.checkinTripPhotosNote, if (costVnd case final cost?) l10n.checkinTripCostNote(money(cost))],
      // Chuyến đang gắn không còn trong danh sách thì không đánh dấu "Không gắn chuyến".
      selected: chosenId != null && chosen == null ? null : (trip: chosen),
      options: [
        for (final trip in trips) ((trip: trip), trip.title ?? l10n.notDetermined, _dates(trip)),
        if (none) ((trip: null), l10n.checkinTripNone, null),
      ],
    );
  }

  static String? _dates(TripSummary trip) => switch ((trip.startDate, trip.endDate)) {
    (final start?, final end?) => dateRange(DateTime.parse(start), DateTime.parse(end)),
    _ => null,
  };
}
