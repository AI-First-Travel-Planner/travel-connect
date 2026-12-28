/// Lựa chọn quán ăn, chỗ ở máy chủ gợi ý (`itinerary-api.md` §3.7), dùng chung cho lịch đã lưu và phương án.
library;

import '../../../map/map_types.dart';

/// `PlacePrice.unit`. Giá trị lạ hoặc vắng thành [unknown]: chỉ ghi số tiền.
enum StayPriceUnit { perPerson, perRoomNight, unknown }

/// `DiningOption.meal` (§3.7). Tên trùng chuỗi máy chủ gửi.
enum DiningMeal { lunch, dinner, cafe }

class StayChoice {
  const StayChoice({
    required this.id,
    required this.name,
    this.meal,
    this.isSelected = false,
    this.isUsedForCost = false,
    this.priceVnd,
    this.priceUnit = StayPriceUnit.unknown,
    this.rating,
    this.ratingCount,
    this.distanceMeters,
    this.address,
    this.position,
  });

  final String id;
  final String name;

  /// Bữa của quán ăn; `null` với chỗ ở hoặc giá trị lạ (TASK-124 §11 A3).
  final DiningMeal? meal;

  /// Quán đang chọn cho bữa của nó (§3.7 `isSelected`); vắng là `false`.
  final bool isSelected;

  /// Máy chủ dùng lựa chọn này để tính chi phí; không suy từ thứ hạng.
  final bool isUsedForCost;

  /// `null` là chưa biết; 0 là miễn phí có xác nhận (BR-01).
  final int? priceVnd;
  final StayPriceUnit priceUnit;
  final double? rating;
  final int? ratingCount;

  /// `null` là chưa biết. Quán ăn chưa có trong contract.
  final int? distanceMeters;

  /// `Place.address`, `Place.coordinates`; `null` là chưa biết.
  final String? address;
  final MapLatLng? position;
}

extension StayChoiceList on List<StayChoice> {
  /// Các lựa chọn dùng để tính chi phí; không có thì lấy lựa chọn đầu.
  List<StayChoice> get shown {
    final used = where((c) => c.isUsedForCost).toList();
    return used.isEmpty ? take(1).toList() : used;
  }
}
