import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../../../core/shared/community/domain/community_models.dart';
import '../../../core/shared/community/domain/community_repository.dart';
import '../../../core/shared/community/state/community_providers.dart';
import '../../../core/shared/community/state/request_keys.dart';

T _unwrap<T>(Result<T> result) => switch (result) {
      Ok(:final value) => value,
      Err(:final failure) => throw failure,
    };

Failure? _failureOf(Result<Object?> result) => switch (result) { Ok() => null, Err(:final failure) => failure };

final postProvider = FutureProvider.autoDispose.family<FeedPost, String>(
    (ref, postId) async => _unwrap(await ref.watch(feedRepositoryProvider).fetchPost(postId)));

/// `autoDispose`: mở lại tấm thì đọc lại, thấy được chuyến đã có nơi này.
final tripsForPlaceProvider = FutureProvider.autoDispose.family<List<TripPick>, String>(
    (ref, placeId) async => _unwrap(await ref.watch(feedRepositoryProvider).fetchTripsForPlace(placeId)));

final sendTargetsProvider = FutureProvider.autoDispose<List<SendTarget>>(
    (ref) async => _unwrap(await ref.watch(feedRepositoryProvider).fetchSendTargets()));

/// Thao tác ghi của màn bài; `null` là xong.
class PostActions {
  PostActions(this._repository);

  final FeedRepository _repository;
  final _keys = RequestKeys();

  Future<Failure?> _send(Object payload, Future<Result<void>> Function(String key) call) async {
    final failure = _failureOf(await call(_keys.of(payload)));
    if (failure == null) _keys.done(payload);
    return failure;
  }

  Future<Failure?> addPlace({required String placeId, required String tripId}) => _send(
      ('place', placeId, tripId),
      (key) => _repository.addPlaceToTrip(placeId: placeId, tripId: tripId, idempotencyKey: key));

  Future<Failure?> removePlace({required String placeId, required String tripId}) async =>
      _failureOf(await _repository.removePlaceFromTrip(placeId: placeId, tripId: tripId));

  Future<Failure?> send(String postId, List<String> targetIds) => _send(
      ('send', postId, ([...targetIds]..sort()).join(',')),
      (key) => _repository.sendPost(postId, targetIds, idempotencyKey: key));
}

final postActionsProvider = Provider<PostActions>((ref) => PostActions(ref.watch(feedRepositoryProvider)));
