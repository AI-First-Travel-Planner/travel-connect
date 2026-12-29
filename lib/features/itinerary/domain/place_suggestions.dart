import '../../../core/result/result.dart';
import 'itinerary.dart';

/// Một nơi trong dải gợi ý của RD-63 (journal 2026-12-29-rd-63-dai-goi-y).
class SuggestedPlace {
  const SuggestedPlace({required this.place, this.distanceMeters, this.photoUrl});

  final ActivityPlace place;

  /// Đường chim bay tới nơi làm mốc; `null` khi không có mốc.
  final int? distanceMeters;

  /// `Place.coverPhoto.url`, URL ký: không lưu xuống máy, không ghi nhật ký (ADR-E11 mục 5). `null` là chưa có ảnh.
  final Uri? photoUrl;
}

abstract interface class PlaceSuggestionRepository {
  /// Các nơi trong 15 km quanh [placeId], gần trước (`place-api.md` v0.4 §2.3).
  Future<Result<List<SuggestedPlace>>> nearPlace(String placeId, ActivityKind type);

  /// Các nơi của cả điểm đến, thứ tự của máy chủ (§2.1).
  Future<Result<List<SuggestedPlace>>> inDestination(String destinationId, ActivityKind type);
}
