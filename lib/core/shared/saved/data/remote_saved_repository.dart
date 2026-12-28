import '../../../result/failure.dart';
import '../../../result/result.dart';
import '../../community/data/community_mapper.dart';
import '../../community/domain/community_models.dart';
import '../domain/saved_models.dart';
import '../domain/saved_repository.dart';
import 'dto/saved_dto.dart';
import 'saved_api.dart';

/// Đã lưu qua `travel-backend` (community-api v0.1.3 §2.10, TASK-148).
class RemoteSavedRepository implements SavedRepository {
  const RemoteSavedRepository(this._api);

  final SavedApi _api;

  @override
  Future<Result<CommunityPage<SavedPlace>>> fetchPlaces({required int limit, required int offset}) async =>
      switch (await _api.list(kind: 'place', limit: limit, offset: offset)) {
        Ok(:final value) => Ok(CommunityPage(
            items: [for (final item in value.items) ?toSavedPlace(item)],
            total: value.total,
          )),
        Err(:final failure) => Err(failure),
      };

  @override
  Future<Result<CommunityPage<SavedTrip>>> fetchTrips({required int limit, required int offset}) async =>
      switch (await _api.list(kind: 'shared_trip', limit: limit, offset: offset)) {
        Ok(:final value) => Ok(CommunityPage(
            items: [
              for (final item in value.items)
                if (item case SavedItemDto(kind: 'shared_trip', :final sharedTrip?))
                  SavedTrip(post: toFeedPost(sharedTrip) as SharedTripPost, savedAt: item.savedAt),
            ],
            total: value.total,
          )),
        Err(:final failure) => Err(failure),
      };

  @override
  Future<Result<SavedPlace>> savePlace(String placeId, String? note) async =>
      switch (await _api.putPlace(placeId, trimNote(note))) {
        // Contract: `place` khác `null` khi kind là `place`; thiếu thì là sai hình dạng.
        Ok(:final value) => switch (toSavedPlace(value)) {
            final place? => Ok(place),
            null => const Err(ServerFailure()),
          },
        Err(:final failure) => Err(failure),
      };

  @override
  Future<Result<void>> unsavePlace(String placeId) => _api.deletePlace(placeId);
}

/// `null` khi không phải nơi hoặc `place` vắng (TC-T148-3).
SavedPlace? toSavedPlace(SavedItemDto item) => switch (item) {
      SavedItemDto(kind: 'place', :final place?) => SavedPlace(
          id: place.id,
          type: place.type,
          name: place.name,
          address: place.address,
          category: place.category,
          diningCategory: place.diningCategory,
          note: trimNote(item.note),
          savedAt: item.savedAt,
        ),
      _ => null,
    };
