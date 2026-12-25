/// Lựa chọn quán ăn, chỗ ở máy chủ gợi ý (`itinerary-api.md` §3.7), dùng chung cho lịch đã lưu và phương án.
library;

/// `PlacePrice.unit`. Giá trị lạ hoặc vắng thành [unknown]: chỉ ghi số tiền.
enum StayPriceUnit { perPerson, perRoomNight, unknown }

class StayChoice {
  const StayChoice({
    required this.id,
    required this.name,
    this.isUsedForCost = false,
    this.priceVnd,
    this.priceUnit = StayPriceUnit.unknown,
    this.rating,
    this.ratingCount,
    this.distanceMeters,
  });

  final String id;
  final String name;

  /// Máy chủ dùng lựa chọn này để tính chi phí; không suy từ thứ hạng.
  final bool isUsedForCost;

  /// `null` là chưa biết; 0 là miễn phí có xác nhận (BR-01).
  final int? priceVnd;
  final StayPriceUnit priceUnit;
  final double? rating;
  final int? ratingCount;

  /// `null` là chưa biết. Quán ăn chưa có trong contract.
  final int? distanceMeters;
}

extension StayChoiceList on List<StayChoice> {
  /// Các lựa chọn dùng để tính chi phí; không có thì lấy lựa chọn đầu.
  List<StayChoice> get shown {
    final used = where((c) => c.isUsedForCost).toList();
    return used.isEmpty ? take(1).toList() : used;
  }
}
