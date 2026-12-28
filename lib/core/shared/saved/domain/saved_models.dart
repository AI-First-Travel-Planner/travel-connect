import 'package:flutter/foundation.dart';

import '../../community/domain/community_models.dart';

/// Một nơi đã lưu (`SavedItem` kind `place`, `community-api.md` v0.1.3 §3.9) kèm phần `Place` app đọc (TASK-148 §5).
/// [type], [category], [diningCategory] giữ nguyên chữ máy chủ để mỗi feature tự chọn icon, `core` không biết enum
/// của feature (rule 03 luật 3).
@immutable
class SavedPlace {
  const SavedPlace({
    required this.id,
    required this.type,
    required this.name,
    required this.savedAt,
    this.address,
    this.category,
    this.diningCategory,
    this.note,
  });

  final String id;

  /// `attraction`, `lodging`, `dining`.
  final String type;
  final String name;
  final String? address;
  final String? category;
  final String? diningCategory;

  /// Ghi chú lúc lưu, đã cắt khoảng trắng hai đầu; `null` là không có.
  final String? note;
  final DateTime savedAt;

  SavedPlace copyWith({String? note, required DateTime savedAt}) => SavedPlace(
        id: id,
        type: type,
        name: name,
        address: address,
        category: category,
        diningCategory: diningCategory,
        note: note,
        savedAt: savedAt,
      );
}

/// Một lịch trình đã lưu (`SavedItem` kind `shared_trip`).
@immutable
class SavedTrip {
  const SavedTrip({required this.post, required this.savedAt});

  final SharedTripPost post;
  final DateTime savedAt;
}

/// Ghi chú đã cắt khoảng trắng hai đầu; rỗng thì `null` (FR-T148-5, như `SavedPlaceService` của Backend).
String? trimNote(String? note) {
  final trimmed = note?.trim();
  return trimmed == null || trimmed.isEmpty ? null : trimmed;
}
