import '../../domain/trip_map_photos.dart';

const int _maxPhotos = 5;

/// Phần `photos` của `PlaceDetail` (`place-api.md` v0.5 §3.5, §3.7); field khác bỏ qua. Một ảnh sai hình dạng, không
/// phải `https` hoặc thiếu máy chủ thì chỉ bỏ ảnh đó, không làm hỏng cả lời gọi.
List<MapPhoto> mapPhotosFromPlaceDetail(Object? data) {
  final raw = data is Map<String, dynamic> ? data['photos'] : null;
  if (raw is! List) return const [];
  final photos = <MapPhoto>[];
  for (final item in raw) {
    if (photos.length == _maxPhotos) break;
    if (item is! Map<String, dynamic>) continue;
    final value = item['url'];
    final url = value is String ? Uri.tryParse(value) : null;
    if (url == null || url.scheme != 'https' || url.host.isEmpty) continue;
    photos.add(MapPhoto(url: url, width: _positive(item['width']), height: _positive(item['height'])));
  }
  return photos;
}

int? _positive(Object? value) => value is int && value > 0 ? value : null;
