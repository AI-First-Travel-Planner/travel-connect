import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../../../core/shared/trip_cost/domain/cost_estimate.dart';
import '../../../core/shared/trip_cost/presentation/cost_estimate_view.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/async_state_view.dart';
import '../../../core/widgets/state_view.dart';
import '../../trip_create/presentation/trip_info_screen.dart';
import '../domain/itinerary.dart';
import '../state/saved_itinerary_controller.dart';

/// Các bản lịch mà lần đọc lại sau đó bị lỗi: số có thể đã cũ. Gắn với chính bản lịch để rời màn rồi mở lại vẫn
/// còn báo, và tự hết khi máy chủ trả bản mới.
final _outdated = Expando<bool>();

/// RD-64: chi phí ước tính của lịch đã lưu trên máy chủ. Dùng chung [savedItineraryProvider] với RD-63 nên mở
/// từ RD-63 không đọc thêm.
class CostEstimateScreen extends ConsumerStatefulWidget {
  const CostEstimateScreen({super.key, required this.tripId});

  final String tripId;

  @override
  ConsumerState<CostEstimateScreen> createState() => _CostEstimateScreenState();
}

class _CostEstimateScreenState extends ConsumerState<CostEstimateScreen> {
  Future<void>? _reading;

  bool get _reloading => _reading != null;

  /// Lỗi của lần đọc lại gần nhất; số đang hiện có thể đã cũ.
  Failure? _reloadFailure;

  Future<void> _reload() async {
    if (_reloading) return;
    final reading = _read();
    setState(() {
      _reading = reading;
    });
    await reading;
  }

  Future<void> _read() async {
    final provider = savedItineraryProvider(widget.tripId);
    final shown = ref.read(provider).value;
    final result = await ref.read(provider.notifier).reload();
    if (shown != null && result is Err) _outdated[shown] = true;
    if (!mounted) return;
    setState(() {
      _reading = null;
      _reloadFailure = switch (result) {
        Ok() => null,
        Err(:final failure) => failure,
      };
    });
  }

  /// Ngân sách, số người sửa ở RD-31. Quay lại thì đọc lại, kể cả khi không lưu gì.
  Future<void> _editTrip() async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => TripInfoScreen.server(tripId: widget.tripId)));
    // Lần đọc bắt đầu trước khi sửa trả số cũ: chờ xong rồi đọc lại.
    await _reading;
    if (mounted) await _reload();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final provider = savedItineraryProvider(widget.tripId);
    final value = ref.watch(provider);
    final error = value.error;
    final itinerary = value.value;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(l10n.itineraryMenuEstimate)),
      body: Column(
        children: [
          if (_reloading || (value.isLoading && itinerary != null)) const LinearProgressIndicator(),
          Expanded(
            // Chuyến hoặc lịch không còn: bỏ số cũ.
            child: error is Failure && isItineraryGone(error)
                ? _Gone(message: (error as ApiFailure).code == 'TRIP_NOT_FOUND' ? l10n.tripNotFound : L10n.tripIdle)
                // Có bản cũ thì giữ, kể cả khi lần đọc sau bị lỗi.
                : itinerary != null
                ? _content(itinerary, error)
                : AsyncStateView(
                    value: value,
                    skeleton: const CostEstimateSkeleton(),
                    isEmpty: (_) => false,
                    onRetry: () => ref.invalidate(provider),
                    data: (itinerary) => _content(itinerary, null),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _content(Itinerary itinerary, Object? error) {
    final l10n = context.l10n;
    // Lịch không có ngày nào cũng là chuyến chưa có lịch, như RD-63.
    if (itinerary.days.isEmpty) return const _Gone(message: L10n.tripIdle);
    final cost = itinerary.costEstimate;
    final failure = _reloadFailure ?? error;
    if (cost == null) {
      // Không có số cũ để giữ: đọc lại lỗi thì báo lỗi.
      if (failure != null) return StateView.failure(failure, onRetry: _reload);
      return StateView.empty(message: l10n.costUndetermined, actionLabel: l10n.stateRetry, onAction: _reload);
    }
    return CostEstimateView(
      estimate: cost,
      dayCount: itinerary.days.length,
      onEditTrip: _editTrip,
      banner: error == null && _outdated[itinerary] != true
          ? null
          : Semantics(
              liveRegion: true,
              child: AppBanner(
                tone: AppBannerTone.warning,
                text: l10n.costStale,
                action: TextButton(
                  onPressed: _reloading ? null : _reload,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.onWarningContainer,
                    minimumSize: const Size(AppSize.touchMin, AppSize.touchMin),
                  ),
                  child: Text(l10n.stateRetry),
                ),
              ),
            ),
    );
  }
}

/// RD-64 của phương án đang xem (TASK-097): chỉ xem. Chi phí đã nằm trong phương án lúc đọc RD-62 nên màn không
/// gọi mạng; không có lối sửa ngân sách, số người vì đổi thông tin chuyến lúc này ảnh hưởng tới phương án đang chờ
/// chọn (TASK-097 §11 A1).
class OptionCostEstimateScreen extends StatelessWidget {
  const OptionCostEstimateScreen({super.key, required this.estimate, required this.dayCount});

  final CostEstimate estimate;
  final int dayCount;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    appBar: AppBar(title: Text(context.l10n.itineraryMenuEstimate)),
    body: CostEstimateView(estimate: estimate, dayCount: dayCount),
  );
}

class _Gone extends StatelessWidget {
  const _Gone({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(AppSpace.s5),
      child: Semantics(
        liveRegion: true,
        child: Text(message, style: AppTypography.body, textAlign: TextAlign.center),
      ),
    ),
  );
}
