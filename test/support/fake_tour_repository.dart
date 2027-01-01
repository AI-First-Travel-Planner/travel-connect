import 'dart:async';

import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/tour/domain/tour.dart';
import 'package:travel_connect/features/tour/domain/tour_repository.dart';

typedef TourCall = ({String destinationId, String? q, int limit, int offset});

/// Máy chủ tour giả: lọc theo điểm đến và chữ có trong tên, cắt trang theo `limit`, `offset`.
class FakeTourRepository implements TourRepository {
  FakeTourRepository({this.tours = const [], this.details = const {}});

  List<TourSummary> tours;
  Map<String, Tour> details;

  /// Có giá trị thì mọi lần đọc danh sách trả lỗi này.
  Failure? failure;

  /// Lỗi riêng của trang bắt đầu ở `offset` này.
  final failuresAt = <int, Failure>{};
  Failure? detailFailure;

  /// Có giá trị thì mọi lời gọi đợi tới khi completer xong.
  Completer<void>? gate;

  final calls = <TourCall>[];
  final detailCalls = <String>[];

  @override
  Future<Result<TourPage>> fetchTours(String destinationId, {String? q, int limit = 20, int offset = 0}) async {
    calls.add((destinationId: destinationId, q: q, limit: limit, offset: offset));
    await gate?.future;
    if (failuresAt[offset] ?? failure case final failure?) return Err(failure);
    final found = [
      for (final t in tours)
        if (t.destinationId == destinationId && (q == null || t.name.toLowerCase().contains(q.toLowerCase()))) t,
    ];
    return Ok(TourPage(items: found.skip(offset).take(limit).toList(), total: found.length));
  }

  @override
  Future<Result<Tour>> fetchTour(String tourId) async {
    detailCalls.add(tourId);
    await gate?.future;
    if (detailFailure case final failure?) return Err(failure);
    final tour = details[tourId];
    if (tour == null) return const Err(ApiFailure(code: 'TOUR_NOT_FOUND', messageVi: 'Tour này không còn.'));
    return Ok(tour);
  }
}

DestinationPhoto tourPhoto(String author, {String? license = 'CC BY-SA 4.0'}) => DestinationPhoto(
  url: Uri.parse('https://media.example.com/${Uri.encodeComponent(author)}.jpg?sig=x'),
  width: 400,
  height: 400,
  author: author,
  license: license,
  licenseUrl: license == null ? null : Uri.parse('https://creativecommons.org/licenses/by-sa/4.0'),
  sourceUrl: Uri.parse('https://commons.wikimedia.org/wiki/File:A.jpg'),
);

TourSummary tourSummary(
  String id, {
  String destinationId = 'dn',
  String? name,
  String? providerName = 'Nhà cung cấp mẫu',
  DestinationPhoto? cover,
  int? priceVnd = 390000,
  int? durationMinutes = 240,
  bool isSample = true,
}) => TourSummary(
  id: id,
  destinationId: destinationId,
  name: name ?? 'Tour $id',
  providerName: providerName,
  cover: cover,
  priceVnd: priceVnd,
  durationMinutes: durationMinutes,
  isSample: isSample,
);

Tour tourDetail(
  String id, {
  String destinationId = 'dn',
  String? name,
  String? providerName = 'Nhà cung cấp mẫu',
  Uri? providerUrl,
  List<DestinationPhoto> photos = const [],
  int? priceVnd = 390000,
  int? durationMinutes = 240,
  List<String> includes = const ['Xe đưa đón', 'Hướng dẫn viên'],
  List<String> excludes = const ['Bữa trưa'],
  bool isSample = true,
}) => Tour(
  id: id,
  destinationId: destinationId,
  name: name ?? 'Tour $id',
  providerName: providerName,
  providerUrl: providerUrl,
  photos: photos,
  priceVnd: priceVnd,
  durationMinutes: durationMinutes,
  includes: includes,
  excludes: excludes,
  isSample: isSample,
);
