/// Nội dung của Trang cá nhân (RD-36): bài check-in của mình và các mục Đã lưu.
/// Prototype: `man-36.js` (`MY50`, `kept36`).
library;

/// Một bài check-in của mình (RD-50), hiện ở tab Bài của mình và ở Đã lưu.
class Checkin {
  Checkin({
    required this.id,
    required this.place,
    required this.at,
    this.city,
    this.photo,
    this.text = '',
    this.rating = 0,
    this.km = 0,
  });

  final String id;
  final String place;
  final DateTime at;

  /// Thành phố của nơi check-in để lên bản đồ đã tới; `null` là chưa rõ.
  final String? city;

  /// Khoá ảnh trong `assets/photos`; `null` thì hiện ô chữ thay ảnh.
  final String? photo;

  /// Cảm nghĩ lúc check-in.
  final String text;

  /// Điểm trung bình của bốn mặt (đồ ăn, giá cả, không gian, dịch vụ);
  /// 0 là chưa chấm.
  final double rating;

  /// Cách nơi đang đứng bao nhiêu km lúc check-in.
  final int km;
}
