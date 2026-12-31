import 'dart:math';

import '../../../models/models.dart';
import '../../../widgets/place_image.dart';
import '../../destinations/state/destination_photos_provider.dart';
import '../domain/community_models.dart';

/// Ảnh thứ [index] của một điểm đến, là một trang trong băng ảnh của chuyến chia sẻ.
typedef TripPhotoPage = ({String? destinationId, String name, int index});

/// Máy chủ không trả ảnh của chuyến chia sẻ nên dùng ảnh điểm đến (BUG-052). Nhiều nơi: ảnh đầu của từng nơi. Một nơi:
/// mọi ảnh của nơi đó, bắt đầu từ ảnh chọn theo mã chuyến để các bài cùng nơi trên bảng tin đỡ giống nhau.
/// Nơi chưa có ảnh trong [catalog] vẫn có một trang, để nơi gọi vẽ ảnh đóng gói.
List<TripPhotoPage> tripPhotoPages(SharedTripSummary trip, List<Destination> catalog) {
  final names = trip.destinationNames;
  if (names.length != 1) {
    return [
      for (final (i, name) in names.indexed)
        (destinationId: trip.destinationIds.elementAtOrNull(i), name: name, index: 0),
    ];
  }
  final id = trip.destinationIds.firstOrNull;
  final name = names.single;
  final count = max(1, destinationWithPhotos(catalog, id: id, name: name)?.photos.length ?? 0);
  final start = trip.id.codeUnits.fold(0, (sum, unit) => sum + unit) % count;
  return [for (var i = 0; i < count; i++) (destinationId: id, name: name, index: (start + i) % count)];
}

/// Có ít nhất một ảnh để vẽ trong [pages]: ảnh đóng gói, hoặc ảnh máy chủ trong [catalog].
bool hasTripPhoto(List<TripPhotoPage> pages, List<Destination> catalog) => pages.any(
  (p) =>
      PlaceImage.photoKeyOf(p.name) != null ||
      (destinationWithPhotos(catalog, id: p.destinationId, name: p.name)?.photos.isNotEmpty ?? false),
);
