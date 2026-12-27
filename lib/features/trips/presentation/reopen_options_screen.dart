import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app_state.dart';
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
    final planning = value.value?.planning;
    // Chuyến đã được chọn ở nơi khác hoặc hết phương án chờ: đọc lịch từ máy chủ như thường.
    if (value.hasValue && !(planning != null && planning.jobStatus == 'succeeded' && planning.optionsPending)) {
      return ItineraryScreen.server(tripId: widget.tripId, title: widget.title);
    }
    if (value.hasValue) {
      return OptionsScreen(job: _jobFor(value.requireValue, planning!));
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
