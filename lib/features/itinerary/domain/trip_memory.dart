import '../../../core/result/result.dart';
import '../../../core/shared/community/domain/community_models.dart';

/// Một ảnh Kỷ niệm của chuyến (`community-api.md` §3.17).
class TripMemory {
  const TripMemory({
    required this.id,
    required this.visitedOn,
    required this.author,
    this.thumb,
    this.photo,
    this.checkInId,
    this.placeName,
  });

  final String id;

  /// Ngày ghé nơi, không có giờ.
  final DateTime visitedOn;
  final AuthorRef author;

  /// Ảnh nhỏ cho lưới và ảnh lớn cho tấm xem; `null` khi máy chủ không trả địa chỉ ảnh.
  final CommunityPhoto? thumb;
  final CommunityPhoto? photo;

  /// Bài check-in có ảnh này; `null` khi người xem không được xem bài.
  final String? checkInId;
  final String? placeName;
}

/// Một trang ảnh. [rowCount] là số dòng máy chủ trả, gồm cả dòng app bỏ qua vì `source` lạ, để tính `offset` trang kế.
class TripMemoryPage {
  const TripMemoryPage({required this.items, required this.rowCount, required this.total});

  final List<TripMemory> items;
  final int rowCount;
  final int total;
}

abstract interface class TripMemoryRepository {
  /// Ngày ghé gần nhất trước, trong một bài theo thứ tự ảnh.
  Future<Result<TripMemoryPage>> fetchMemories(String tripId, {required int limit, required int offset});
}
