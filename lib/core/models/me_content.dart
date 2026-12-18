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

/// Bốn tab của màn Đã lưu (`kept36` của prototype).
enum SavedKind { place, post, plan, event }

/// Một mục đã lưu: địa điểm, bài viết, lịch trình hoặc sự kiện.
class SavedItem {
  SavedItem({
    required this.id,
    required this.kind,
    required this.title,
    required this.sub,
    this.photo,
    this.note,
    DateTime? savedAt,
  }) : savedAt = savedAt ?? DateTime.now();

  final String id;
  final SavedKind kind;
  final String title;

  /// Dòng phụ: địa chỉ, người đăng, thời gian…
  final String sub;

  /// Khoá ảnh trong `assets/photos`.
  final String? photo;

  /// Lý do muốn tới, ghi lúc lưu địa điểm.
  final String? note;

  final DateTime savedAt;
}
