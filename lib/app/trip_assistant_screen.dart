import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/result/failure.dart';
import '../core/result/result.dart';
import '../core/shared/assistant_proposal/domain/change_proposal.dart';
import '../core/shared/trip_members/domain/trip_access.dart';
import '../features/assistant/presentation/assistant_screen.dart';
import '../features/assistant/state/assistant_chat_controller.dart';
import '../features/itinerary/presentation/itinerary_screen.dart';
import '../features/itinerary/state/itinerary_trip_controller.dart';
import '../features/itinerary/state/saved_itinerary_controller.dart';
import 'app.dart' show AppTripSource;
import 'app_state.dart';

/// La Cà (RD-28) của một chuyến khi mở từ Trò chuyện (TASK-209). RD-63 không nằm dưới như khi mở từ lịch trình, nên
/// màn này tự giữ lịch của chuyến để áp đề xuất (§6 quy tắc 7 → 11).
class TripAssistantScreen extends ConsumerStatefulWidget {
  const TripAssistantScreen({super.key, required this.tripId, this.destinationName, this.tripName});

  final String tripId;

  /// Điểm đến đầu, `null` khi máy chủ không trả tên.
  final String? destinationName;

  /// Tên ghép các điểm đến, làm tiêu đề RD-63.
  final String? tripName;

  @override
  ConsumerState<TripAssistantScreen> createState() => _TripAssistantScreenState();
}

class _TripAssistantScreenState extends ConsumerState<TripAssistantScreen> {
  late final _itinerary = savedItineraryProvider(widget.tripId);

  /// Một bản cho cả lần mở: nó nhớ lần gửi chưa rõ kết quả.
  late final ProposalApplier _applier = _HoldingApplier(ProviderScope.containerOf(context, listen: false), widget.tripId);
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onShow: _reloadIfFailed);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _reloadIfFailed() {
    final value = ref.read(_itinerary);
    if (value.hasError && !value.isLoading) unawaited(ref.read(_itinerary.notifier).reload());
  }

  void _onChat(AssistantChatState? previous, AssistantChatState next) {
    final firstPage = previous?.phase == AssistantHistoryPhase.loading && next.phase == AssistantHistoryPhase.ready;
    final olderPage = (previous?.isLoadingOlder ?? false) && !next.isLoadingOlder && next.olderFailure == null;
    if (firstPage || olderPage) _reloadIfFailed();
  }

  /// "Xem lịch trình": RD-63 nằm trên La Cà. Quay về thì đọc lại lịch một lần; chuyến đã bị xoá thì đóng La Cà.
  Future<void> _openItinerary() async {
    final navigator = Navigator.of(context);
    final route = ModalRoute.of(context);
    await navigator.push(
      MaterialPageRoute<void>(
        builder: (_) => ItineraryScreen.server(
          tripId: widget.tripId,
          title: widget.tripName,
          city: widget.destinationName,
          readTrip: true,
        ),
      ),
    );
    if (!mounted) return;
    final result = await ref.read(_itinerary.notifier).reload();
    if (!mounted || route == null || !route.isActive) return;
    if (result case Err(failure: ApiFailure(code: 'TRIP_NOT_FOUND'))) {
      route.isCurrent ? navigator.pop() : navigator.removeRoute(route);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Lịch đổi thì dựng lại La Cà: đề xuất cũ còn nút hay không tuỳ `version` của lịch.
    ref.watch(_itinerary);
    ref.listen(assistantChatControllerProvider(widget.tripId), _onChat);
    // Người xem của chuyến không áp được đề xuất. Đang đọc vai trò thì chưa mở; đọc lỗi thì để máy chủ chặn.
    final trip = ref.watch(
      itineraryTripProvider((source: AppTripSource.of(AppScope.read(context)), tripId: widget.tripId)),
    );
    final canApply = !trip.isLoading && (trip.value?.myRole).canEditItinerary;
    return AssistantScreen(
      tripId: widget.tripId,
      destinationName: widget.destinationName,
      applier: canApply ? _applier : null,
      onViewItinerary: _openItinerary,
    );
  }
}

/// Giữ lịch sống tới khi lời gọi xong, kể cả khi La Cà đã đóng (§6 quy tắc 9).
class _HoldingApplier implements ProposalApplier {
  _HoldingApplier(this._container, this._tripId);

  final ProviderContainer _container;
  final String _tripId;
  late final _applier = ItineraryProposalApplier(() => _container.read(savedItineraryProvider(_tripId).notifier));

  @override
  int? get currentVersion => _applier.currentVersion;

  @override
  Future<ProposalApplyResult> apply(ChangeProposal proposal) => _hold(() => _applier.apply(proposal));

  @override
  Future<ProposalUndoResult> undo(AppliedProposalHandle handle) => _hold(() => _applier.undo(handle));

  Future<T> _hold<T>(Future<T> Function() send) async {
    final hold = _container.listen(savedItineraryProvider(_tripId), (_, _) {});
    try {
      return await send();
    } finally {
      hold.close();
    }
  }
}
