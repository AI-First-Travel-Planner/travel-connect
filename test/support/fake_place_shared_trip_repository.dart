import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/domain/community_models.dart';
import 'package:travel_connect/features/place/domain/place_shared_trips.dart';

SharedTripSummary sharedTrip(
  String id, {
  List<String> destinations = const ['Đà Nẵng', 'Hội An'],
  String author = 'Minh Anh',
  int days = 3,
  bool isMine = false,
}) => SharedTripSummary(
  id: id,
  author: AuthorRef(accountId: 'a-$id', displayName: author),
  destinationNames: destinations,
  dayCount: days,
  activityCount: 9,
  isMine: isMine,
  publishedAt: DateTime.utc(2026, 12, 1),
);

/// [count] chuyến `t0`, `t1`…
List<SharedTripSummary> sharedTrips(int count) => [for (var i = 0; i < count; i++) sharedTrip('t$i', author: 'Người $i')];

/// Lịch trình công khai giả: cắt trang từ [trips], ghi lại `offset` từng lời gọi.
class FakePlaceSharedTripRepository implements PlaceSharedTripRepository {
  FakePlaceSharedTripRepository([this.trips = const []]);

  List<SharedTripSummary> trips;

  /// Có thì trả lời thay [trips]; nhận `offset` và số thứ tự lời gọi, tính từ 1.
  Future<Result<CommunityPage<SharedTripSummary>>> Function(int offset, int call)? onFetch;

  final offsets = <int>[];

  CommunityPage<SharedTripSummary> page(int offset, {int limit = 20}) =>
      CommunityPage(items: trips.skip(offset).take(limit).toList(), total: trips.length);

  @override
  Future<Result<CommunityPage<SharedTripSummary>>> fetch(
    String placeId, {
    required int limit,
    required int offset,
  }) async {
    offsets.add(offset);
    if (onFetch case final answer?) return answer(offset, offsets.length);
    return Ok(page(offset, limit: limit));
  }
}
