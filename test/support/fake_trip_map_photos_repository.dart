// Bản giả của TASK-145: chỉ test dùng, không nằm trong lib/.
import 'dart:async';

import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/map/domain/trip_map_photos.dart';

List<MapPhoto> samplePhotos(int count) => [
  for (var i = 1; i <= count; i++) MapPhoto(url: Uri.parse('https://anh.test/$i.png?sig=bi-mat')),
];

class FakeTripMapPhotosRepository implements TripMapPhotosRepository {
  FakeTripMapPhotosRepository([this.photos = const []]);

  List<MapPhoto> photos;

  /// Trả riêng cho từng nơi, thắng [photos].
  final byPlace = <String, FutureOr<Result<List<MapPhoto>>>>{};
  final loaded = <String>[];

  @override
  Future<Result<List<MapPhoto>>> load(String placeId) async {
    loaded.add(placeId);
    return await (byPlace[placeId] ?? Ok(photos));
  }
}
