import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app_state.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/result/failure.dart';
import '../../../core/shared/trip_members/domain/trip_access.dart';
import '../../../core/widgets/async_state_view.dart';
import '../../itinerary/presentation/itinerary_screen.dart';
import '../../itinerary_options/presentation/options_screen.dart';
import '../../trip_create/domain/trip_detail.dart';
import '../../trip_create/domain/trip_patch_builder.dart';
import '../../trip_create/state/trip_edit_controller.dart';

/// Mở lại RD-62 cho chuyến còn phương án chờ chọn khi phiên không còn `AppState.results` (BUG-029, AC-F14.8).
/// Đọc chuyến từ máy chủ để lấy `planning.jobId`; chính RD-62 đọc các phương án theo `jobId` và có đủ trạng thái
/// tải, lỗi (Thử lại), mất mạng.
class ReopenOptionsScreen extends ConsumerStatefulWidget {
  const ReopenOptionsScreen({super.key, required this.tripId, this.title});

  final String tripId;
  final String? title;

  @override
  ConsumerState<ReopenOptionsScreen> createState() => _ReopenOptionsScreenState();
}

class _ReopenOptionsScreenState extends ConsumerState<ReopenOptionsScreen> {
  PlanningJob? _job;

  /// Một lượt cho mỗi `jobId`: dựng lại mỗi lần build sẽ làm RD-62 mất phương án đang xem.
  PlanningJob _jobFor(TripDetail detail, TripPlanning planning) {
    final current = _job;
    if (current != null && current.jobId == planning.jobId) return current;
    final draft = draftFromTrip(detail);
    return _job = PlanningJob(
      draft: draft,
      trip: AppScope.read(context).previewTrip(draft),
      serverTripId: detail.id,
      jobId: planning.jobId,
    )..done = true;
  }

  @override
  Widget build(BuildContext context) {
    final provider = tripEditControllerProvider(widget.tripId);
    final value = ref.watch(provider);
    // Chuyến đã bị xoá ở nơi khác: Thử lại sẽ 404 mãi, nên báo và về danh sách (BUG-029 AC-4).
    ref.listen(provider, (_, next) {
      final error = next.error;
      if (error is ApiFailure && error.code == 'TRIP_NOT_FOUND') {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.tripNotFound)));
        Navigator.of(context).pop();
      }
    });
    final planning = value.value?.planning;
    final role = value.value?.myRole;
    final canChoose =
        role.canManageTrip && planning != null && planning.jobStatus == 'succeeded' && planning.optionsPending;
    // Chuyến đã được chọn ở nơi khác, hết phương án chờ, hoặc không còn là Trưởng nhóm: đọc lịch từ máy chủ như thường.
    if (value.hasValue && !canChoose) {
      final trip = AppScope.read(context).previewTrip(draftFromTrip(value.requireValue));
      return ItineraryScreen.server(
        tripId: widget.tripId,
        title: trip.title,
        city: trip.destinations.firstOrNull?.name,
        cityNames: trip.cityNames,
        role: role,
      );
    }
    if (value.hasValue) {
      // Khoá theo `jobId`: lượt khác thì State cũ không được giữ, vì RD-62 chỉ nghe phương án một lần ở `initState`.
      return OptionsScreen(key: ValueKey(planning!.jobId), job: _jobFor(value.requireValue, planning));
    }
    return Scaffold(
      appBar: AppBar(title: Text(widget.title ?? '')),
      body: AsyncStateView<TripDetail>(
        value: value,
        isEmpty: (_) => false,
        onRetry: () => ref.invalidate(provider),
        data: (_) => const SizedBox.shrink(),
      ),
    );
  }
}
