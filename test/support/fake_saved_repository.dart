import 'dart:async';

import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/domain/community_models.dart';
import 'package:travel_connect/core/shared/saved/domain/saved_models.dart';
import 'package:travel_connect/core/shared/saved/domain/saved_repository.dart';

/// Đã lưu giả cho test: giữ nơi, lịch trình trong bộ nhớ, ghi lại từng lời gọi.
class FakeSavedRepository implements SavedRepository {
  FakeSavedRepository({
    List<SavedPlace> places = const [],
    List<SavedTrip> trips = const [],
    int? tripTotal,
    Map<String, SavedPlace> catalog = const {},
  })  : places = [...places],
        trips = [...trips],
        tripTotal = tripTotal ?? trips.length,
        catalog = {for (final p in places) p.id: p, ...catalog};

  final List<SavedPlace> places;
  final List<SavedTrip> trips;
  int tripTotal;

  /// Nơi máy chủ biết, để `PUT` trả `SavedItem` có `place`.
  final Map<String, SavedPlace> catalog;

  /// Mỗi lời gọi, vd `places:0`, `trips:20`, `put:p1:Ghi chú`, `put:p1:`, `delete:p1`.
  final calls = <String>[];

  /// Lỗi trả cho lời gọi kế tiếp cùng loại, dùng một lần.
  Failure? placesFailure;
  Failure? tripsFailure;
  Failure? saveFailure;
  Failure? removeFailure;

  /// Khác `null` thì lời gọi lưu, bỏ lưu chờ tới khi hoàn tất.
  Completer<void>? gate;

  /// Khác `null` thì lời gọi tải danh sách nơi chờ tới khi hoàn tất.
  Completer<void>? placesGate;

  /// Khác `null` thì lời gọi tải danh sách chuyến chờ tới khi hoàn tất.
  Completer<void>? tripsGate;

  DateTime _clock = DateTime.utc(2026, 12, 28, 3);

  static Failure? _take(Failure? failure, void Function() clear) {
    clear();
    return failure;
  }

  @override
  Future<Result<CommunityPage<SavedPlace>>> fetchPlaces({required int limit, required int offset}) async {
    calls.add('places:$offset');
    await placesGate?.future;
    if (_take(placesFailure, () => placesFailure = null) case final f?) return Err(f);
    final sorted = [...places]..sort((a, b) => b.savedAt.compareTo(a.savedAt));
    return Ok(CommunityPage(items: sorted.skip(offset).take(limit).toList(), total: sorted.length));
  }

  @override
  Future<Result<CommunityPage<SavedTrip>>> fetchTrips({required int limit, required int offset}) async {
    calls.add('trips:$offset');
    await tripsGate?.future;
    if (_take(tripsFailure, () => tripsFailure = null) case final f?) return Err(f);
    return Ok(CommunityPage(items: trips.skip(offset).take(limit).toList(), total: tripTotal));
  }

  @override
  Future<Result<SavedPlace>> savePlace(String placeId, String? note) async {
    calls.add('put:$placeId:${note ?? ''}');
    await gate?.future;
    if (_take(saveFailure, () => saveFailure = null) case final f?) return Err(f);
    _clock = _clock.add(const Duration(minutes: 1));
    final saved = (catalog[placeId] ?? savedPlace(placeId)).copyWith(note: note, savedAt: _clock);
    places
      ..removeWhere((p) => p.id == placeId)
      ..add(saved);
    return Ok(saved);
  }

  @override
  Future<Result<void>> unsavePlace(String placeId) async {
    calls.add('delete:$placeId');
    await gate?.future;
    if (_take(removeFailure, () => removeFailure = null) case final f?) return Err(f);
    places.removeWhere((p) => p.id == placeId);
    return const Ok(null);
  }
}

SavedPlace savedPlace(
  String id, {
  String name = 'Bãi biển Mỹ Khê',
  String type = 'attraction',
  String? address = 'Võ Nguyên Giáp, Đà Nẵng',
  String? category,
  String? diningCategory,
  String? note,
  DateTime? savedAt,
}) =>
    SavedPlace(
      id: id,
      type: type,
      name: name,
      address: address,
      category: category,
      diningCategory: diningCategory,
      note: note,
      savedAt: savedAt ?? DateTime.utc(2026, 12, 20),
    );

SavedTrip savedTrip(String id, {List<String> destinations = const ['Hội An'], String author = 'Thu Hà'}) => SavedTrip(
      post: SharedTripPost(SharedTripSummary(
        id: id,
        author: AuthorRef(accountId: 'a-$id', displayName: author),
        destinationNames: destinations,
        dayCount: 3,
        activityCount: 9,
        isSaved: true,
        publishedAt: DateTime.utc(2026, 12, 1),
      )),
      savedAt: DateTime.utc(2026, 12, 21),
    );
