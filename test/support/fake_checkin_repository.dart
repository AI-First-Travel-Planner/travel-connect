import 'dart:async';

import 'package:travel_connect/core/location/location_service.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/checkin/domain/checkin_repository.dart';

CheckinPlace checkinPlace(
  String id, {
  String? name,
  CheckinPlaceType type = CheckinPlaceType.attraction,
  String? address = '1 Bạch Đằng',
  int? distanceMeters,
  DestinationPhoto? photo,
  String? destinationId,
  String? plannedTripId,
  String? suggestedTripId,
}) => CheckinPlace(
  id: id,
  name: name ?? 'Nơi $id',
  type: type,
  address: address,
  destinationName: 'Đà Nẵng',
  distanceMeters: distanceMeters,
  photo: photo,
  destinationId: destinationId,
  plannedTripId: plannedTripId,
  suggestedTripId: suggestedTripId,
);

/// Máy chủ check-in giả của test (TASK-191 → 193). Mặc định không có gợi ý, không tìm thấy gì.
class FakeCheckinRepository implements CheckinRepository {
  /// Vị trí gửi kèm từng lần tải gợi ý.
  final suggested = <GeoPoint?>[];
  final searched = <({String query, GeoPoint? near})>[];

  /// Trả lời của các lần tới, dùng hết thì theo [suggestions], [found].
  final suggestReplies = <Result<CheckinSuggestions>>[];
  final searchReplies = <Result<List<CheckinPlace>>>[];

  CheckinSuggestions Function(GeoPoint? near) suggestions = (_) => const CheckinSuggestions(today: [], nearby: []);
  final found = <String, List<CheckinPlace>>{};

  /// Các bài đã gửi, gồm cả lần bị lỗi. Mặc định đăng được, mã `bai-1`, `bai-2`…
  final posts = <({CheckinDraft draft, String key})>[];
  final postReplies = <Result<String>>[];
  Completer<void>? postGate;

  /// Các lần sửa, xoá bài, gồm cả lần bị lỗi. Mặc định đều được.
  final edits = <({String postId, CheckinEdit edit})>[];
  final editReplies = <Result<void>>[];
  Completer<void>? editGate;
  final deleted = <String>[];
  final deleteReplies = <Result<void>>[];
  Completer<void>? deleteGate;

  /// Các lần gắn (`tripId`), gỡ (`null`) chuyến của bài đã đăng.
  final tripChanges = <({String postId, String? tripId})>[];
  final tripReplies = <Result<void>>[];

  Completer<void>? suggestGate;
  final searchGates = <String, Completer<void>>{};

  @override
  Future<Result<CheckinSuggestions>> suggestPlaces({GeoPoint? near}) async {
    suggested.add(near);
    final reply = suggestReplies.isEmpty ? Ok(suggestions(near)) : suggestReplies.removeAt(0);
    await suggestGate?.future;
    return reply;
  }

  @override
  Future<Result<List<CheckinPlace>>> searchPlaces(String query, {GeoPoint? near}) async {
    searched.add((query: query, near: near));
    final reply = searchReplies.isEmpty ? Ok(found[query] ?? const <CheckinPlace>[]) : searchReplies.removeAt(0);
    await searchGates[query]?.future;
    return reply;
  }

  @override
  Future<Result<String>> createPost(CheckinDraft draft, {required String idempotencyKey}) async {
    posts.add((draft: draft, key: idempotencyKey));
    final reply = postReplies.isEmpty ? Ok('bai-${posts.length}') : postReplies.removeAt(0);
    await postGate?.future;
    return reply;
  }

  @override
  Future<Result<void>> updatePost(String postId, CheckinEdit edit) async {
    edits.add((postId: postId, edit: edit));
    final reply = editReplies.isEmpty ? const Ok<void>(null) : editReplies.removeAt(0);
    await editGate?.future;
    return reply;
  }

  @override
  Future<Result<void>> deletePost(String postId) async {
    deleted.add(postId);
    final reply = deleteReplies.isEmpty ? const Ok<void>(null) : deleteReplies.removeAt(0);
    await deleteGate?.future;
    return reply;
  }

  @override
  Future<Result<void>> attachTrip(String postId, String tripId) => _changeTrip(postId, tripId);

  @override
  Future<Result<void>> detachTrip(String postId) => _changeTrip(postId, null);

  Future<Result<void>> _changeTrip(String postId, String? tripId) async {
    tripChanges.add((postId: postId, tripId: tripId));
    return tripReplies.isEmpty ? const Ok(null) : tripReplies.removeAt(0);
  }
}
