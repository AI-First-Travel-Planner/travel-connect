import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/models.dart';
import '../../../core/shared/community/state/community_providers.dart';
import '../../../core/shared/destinations/state/destination_catalog_provider.dart';
import '../../../core/shared/trip_list/domain/trip_manage.dart';
import '../../../core/shared/trip_list/state/trip_list_controller.dart';

/// Chờ danh sách chuyến tối đa ngần này rồi mở mục đầu danh mục (FR-T134-1).
const _tripWait = Duration(seconds: 2);
const _maxRecents = 5;

/// Các chuyến đang đi có điểm đến, ngày đi sớm nhất trước, bằng nhau thì theo mã (TASK-134 §6.1).
List<TripSummary> _ongoing(Iterable<TripSummary> trips) => [
  for (final t in trips)
    if (t.phase == TripPhase.ongoing && !t.isPending && (t.destinations?.isNotEmpty ?? false)) t,
]..sort((a, b) {
  final byStart = (a.startDate ?? '').compareTo(b.startDate ?? '');
  return byStart != 0 ? byStart : a.id.compareTo(b.id);
});

/// Chuyến đang đi có qua [destinationId]; `null` là không có.
TripSummary? ongoingTripAt(Iterable<TripSummary> trips, String destinationId) =>
    _ongoing(trips).where((t) => t.destinations!.any((d) => d.destinationId == destinationId)).firstOrNull;

/// Các điểm đến mở được trên bản đồ: mục không có mã thì không hỏi máy chủ được.
List<Destination> exploreCities(List<Destination> catalog) => [
  for (final d in catalog)
    if (d.id != null) d,
];

/// Điểm đến đầu của chuyến đang đi, quyết một lần cho mỗi lần mở màn: danh sách chuyến về muộn hay đổi sau đó không
/// đổi thành phố đang xem. `null` là không có chuyến, danh sách lỗi, hoặc quá [_tripWait].
final _startCityIdProvider = FutureProvider.autoDispose.family<String?, LocalTripSource>((ref, source) {
  final start = Completer<String?>();
  void finish(String? id) {
    if (!start.isCompleted) start.complete(id);
  }

  final timer = Timer(_tripWait, () => finish(null));
  ref.onDispose(timer.cancel);
  ref.listen(tripListControllerProvider(source), fireImmediately: true, (_, trips) {
    if (trips.value case final list?) {
      final stops = [...?_ongoing(list.items).firstOrNull?.destinations]..sort((a, b) => a.order.compareTo(b.order));
      finish(stops.firstOrNull?.destinationId);
    } else if (trips.hasError && !trips.isLoading) {
      // Lỗi mà đang tải lại thì vẫn chờ, trong hạn [_tripWait].
      finish(null);
    }
  });
  return start.future;
});

/// Mã thành phố người dùng tự chọn trong lần mở màn này.
final _pickedCityIdProvider = NotifierProvider.autoDispose<_PickedCityId, String?>(_PickedCityId.new);

class _PickedCityId extends Notifier<String?> {
  @override
  String? build() => null;

  void pick(String? id) => state = id;
}

/// Thành phố đang xem ở RD-02: nơi người dùng chọn, không thì điểm đến của chuyến đang đi, không thì mục đầu danh mục.
/// Lỗi là lỗi của danh mục; `null` là danh mục rỗng.
final exploreCityControllerProvider = NotifierProvider.autoDispose
    .family<ExploreCityController, AsyncValue<Destination?>, LocalTripSource>(ExploreCityController.new);

class ExploreCityController extends Notifier<AsyncValue<Destination?>> {
  ExploreCityController(this.source);

  final LocalTripSource source;

  @override
  AsyncValue<Destination?> build() {
    final catalog = ref.watch(destinationCatalogProvider);
    final start = ref.watch(_startCityIdProvider(source));
    final picked = ref.watch(_pickedCityIdProvider);
    if (catalog.isLoading) return const AsyncLoading();
    if (catalog.hasError) return AsyncError(catalog.error!, catalog.stackTrace ?? StackTrace.empty);
    final cities = exploreCities(catalog.requireValue);
    Destination? byId(String? id) => id == null ? null : cities.where((c) => c.id == id).firstOrNull;
    if (byId(picked) case final city?) return AsyncData(city);
    if (start.isLoading) return const AsyncLoading();
    return AsyncData(byId(start.value) ?? cities.firstOrNull);
  }

  void select(Destination city) {
    final from = state.value;
    if (city.id == from?.id) return;
    if (from != null) ref.read(recentCitiesProvider.notifier).leave(from, city);
    ref.read(_pickedCityIdProvider.notifier).pick(city.id);
  }
}

/// "Tìm gần đây" của tấm Đổi thành phố, chỉ trong bộ nhớ; hết phiên đăng nhập thì rỗng (FR-T134-3).
final recentCitiesProvider = NotifierProvider<RecentCitiesController, List<Destination>>(RecentCitiesController.new);

class RecentCitiesController extends Notifier<List<Destination>> {
  @override
  List<Destination> build() {
    ref.watch(communitySessionProvider);
    return const [];
  }

  /// Rời [from] sang [to]: [from] lên đầu, [to] không nằm trong danh sách.
  void leave(Destination from, Destination to) => state = [
    from,
    for (final c in state)
      if (c.id != from.id && c.id != to.id) c,
  ].take(_maxRecents).toList();

  void clear() => state = const [];
}
