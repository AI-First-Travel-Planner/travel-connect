import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/l10n_context.dart';
import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../../../core/shared/trip_list/domain/trip_manage.dart';
import '../../../core/widgets/app_widgets.dart';
import '../state/trip_deletion_controller.dart';

/// Xoá một chuyến, dùng chung cho menu RD-11 và RD-11d: xem trước, hộp hỏi RD-11f, `DELETE`, câu báo.
///
/// `Ok`: chuyến không còn trên máy chủ. `null`: người dùng huỷ, chuyến đang có lượt xoá khác, hoặc màn gọi không
/// còn trên cùng. [onDialog] báo lúc hộp hỏi mở (`true`) và đóng (`false`).
Future<Result<DeletedTrip?>?> confirmAndDeleteTrip(
  BuildContext context,
  WidgetRef ref, {
  required LocalTripSource source,
  required String tripId,
  required String? title,
  ValueChanged<bool>? onDialog,
}) async {
  final l = context.l10n;
  bool onTop() => context.mounted && ModalRoute.of(context)?.isCurrent == true;

  final result = await ref.read(tripDeletionControllerProvider(source)).request(tripId, (preview) async {
    if (!context.mounted || !onTop()) return false;
    final d = preview.willDelete;
    final counts = [d.activityCount, d.expenseCount, d.memoryCount, d.noteCount, d.pollCount];
    final message = [
      l.tripsDeleteDialogMessage,
      if (counts.any((n) => n > 0))
        l.tripsDeleteCounts(d.activityCount, d.expenseCount, d.memoryCount, d.noteCount, d.pollCount),
      if (preview.otherMemberCount > 0) l.tripsDeleteGroupWarning(preview.otherMemberCount),
      if (preview.planningInProgress) l.tripsDeletePlanningWarning,
    ].join('\n\n');
    onDialog?.call(true);
    final agreed = await showAppDialog(
      context: context,
      title: l.tripsDeleteDialogTitle(title ?? l.notDetermined),
      message: message,
      cancel: l.tripsCancel,
      confirm: l.tripsDeleteConfirm,
      destructive: true,
    );
    onDialog?.call(false);
    return agreed == true;
  });
  if (result == null || !context.mounted || !onTop()) return null;
  final message = switch (result) {
    Ok() => l.tripsDeletedToast,
    Err(failure: OfflineFailure()) => l.stateOfflineMessage,
    Err(failure: ApiFailure(code: 'TRIP_NOT_OWNER')) => l.tripNotOwner,
    Err(failure: ApiFailure(code: 'TRIP_NOT_FOUND')) => l.tripNotFound,
    _ => l.stateErrorMessage,
  };
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  return result;
}
