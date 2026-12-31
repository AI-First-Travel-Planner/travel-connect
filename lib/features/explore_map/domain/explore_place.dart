import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../../../core/map/map_types.dart';

/// Loại nơi hỏi máy chủ, đúng giá trị `type` của `place-api.md` §3.1.
enum ExplorePlaceKind {
  attraction('attraction'),
  dining('dining');

  const ExplorePlaceKind(this.wire);
  final String wire;
}

/// Lớp của bản đồ khám phá, theo thứ tự ở hàng lớp. [colorIndex] là thứ tự lớp trong prototype (`man-02.js`), chọn màu
/// ghim ở `AppColors.mapDay`.
enum ExploreLayer {
  recommended(0),
  friends(1),
  events(2),
  attractions(3),
  dining(4),
  tours(5),
  itineraries(6);

  const ExploreLayer(this.colorIndex);
  final int colorIndex;

  /// Lớp chỉ hiện khi bản chạy gắn dữ liệu mẫu, tức dev và staging (FR-T164-1). Tour đã đọc máy chủ, vẫn ẩn ở prod theo
  /// AC-T164-4.
  bool get needsSample => this == events || this == tours;
}

/// Một nơi trên bản đồ khám phá. Field `null` là máy chủ chưa biết, không phải 0 (BR-01).
@immutable
class ExplorePlace {
  const ExplorePlace({
    required this.id,
    required this.kind,
    required this.name,
    this.address,
    this.category,
    this.diningCategory,
    this.position,
    this.rating,
    this.ratingCount,
    this.photoUrl,
  });

  final String id;
  final ExplorePlaceKind kind;
  final String name;
  final String? address;

  /// Chữ của máy chủ, chỉ dùng để chọn biểu tượng; giá trị lạ thì dùng biểu tượng chung.
  final String? category;
  final String? diningCategory;

  /// `null` là không định vị được: không có ghim, vẫn có thẻ.
  final MapLatLng? position;
  final double? rating;
  final int? ratingCount;

  /// `coverPhoto.url`, URL ký: không lưu xuống máy, không ghi nhật ký (TASK-138 §6.4). `null` là không có ảnh dùng được.
  final Uri? photoUrl;
}

/// Nhiều lượt đánh giá trước, thiếu thì cuối; bằng nhau giữ thứ tự máy chủ (`List.sort` không ổn định).
List<ExplorePlace> sortByPopularity(Iterable<ExplorePlace> places) {
  final rows = places.indexed.toList()
    ..sort((a, b) {
      final byCount = (b.$2.ratingCount ?? -1).compareTo(a.$2.ratingCount ?? -1);
      return byCount != 0 ? byCount : a.$1.compareTo(b.$1);
    });
  return [for (final (_, place) in rows) place];
}

/// Bán kính quanh tâm các ghim được tính vào khung nhìn (TASK-133 §6.3, §11 A3).
const double _frameRadiusKm = 15;
const double _kmPerDegree = 111.32;

/// Các điểm dùng để canh khung: bỏ nơi quá xa để bản đồ không thu nhỏ cả tỉnh. Không điểm nào gần tâm thì giữ tất cả.
List<MapLatLng> framePoints(List<MapLatLng> points) {
  if (points.length < 2) return points;
  final lat = _median([for (final p in points) p.lat]);
  final lng = _median([for (final p in points) p.lng]);
  final near = [
    for (final p in points)
      if (_distanceKm(p, lat, lng) <= _frameRadiusKm) p,
  ];
  return near.isEmpty ? points : near;
}

double _median(List<double> values) {
  values.sort();
  final mid = values.length ~/ 2;
  return values.length.isOdd ? values[mid] : (values[mid - 1] + values[mid]) / 2;
}

double _distanceKm(MapLatLng p, double lat, double lng) {
  final dy = (p.lat - lat) * _kmPerDegree;
  final dx = (p.lng - lng) * _kmPerDegree * math.cos(lat * math.pi / 180);
  return math.sqrt(dx * dx + dy * dy);
}
