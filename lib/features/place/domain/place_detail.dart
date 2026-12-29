import 'package:flutter/foundation.dart';

/// Loại nơi theo `place-api.md` §3.1 `type`.
enum PlaceKind {
  attraction('attraction'),
  lodging('lodging'),
  dining('dining');

  const PlaceKind(this.wire);

  /// Giá trị gửi lên và nhận về từ máy chủ.
  final String wire;
}

/// Loại nơi tham quan để chọn nhãn (`place-api.md` v0.2 §3.1 `category`).
enum PlaceCategory { beach, museum, templeChurch, parkNature, marketShopping, bridge, entertainment, landmark }

/// Loại quán ăn (`place-api.md` v0.4 §3.1 `diningCategory`, CR-014 §5.1). Chỉ có ở nơi `dining`.
enum DiningCategory { restaurant, cafe, streetFood, seafood, dessertDrinks, bar }

/// Đơn vị giá (`PlacePrice.unit`).
enum PriceUnit { perPerson, perRoomNight }

@immutable
class PlaceCoordinates {
  const PlaceCoordinates({required this.lat, required this.lng});
  final double lat;
  final double lng;
}

/// Một ca mở cửa, giờ `HH:mm` theo giờ địa phương của điểm đến.
@immutable
class PlacePeriod {
  const PlacePeriod(this.open, this.close);
  final String open;
  final String close;
}

@immutable
class PlaceDayHours {
  const PlaceDayHours({required this.dayOfWeek, required this.isClosed, this.periods = const []});

  /// 1 thứ Hai → 7 Chủ nhật (ISO 8601).
  final int dayOfWeek;
  final bool isClosed;
  final List<PlacePeriod> periods;
}

/// Giờ mở cửa của hôm nay: chưa biết, đóng cửa, hoặc các ca mở.
sealed class TodayHours {
  const TodayHours();
}

final class TodayHoursUnknown extends TodayHours {
  const TodayHoursUnknown();
}

final class TodayHoursClosed extends TodayHours {
  const TodayHoursClosed();
}

final class TodayHoursOpen extends TodayHours {
  const TodayHoursOpen(this.periods);
  final List<PlacePeriod> periods;
}

@immutable
class PlaceOpeningHours {
  const PlaceOpeningHours({required this.isKnown, this.weekly, this.closedDates = const []});

  /// `status = known`.
  final bool isKnown;
  final List<PlaceDayHours>? weekly;

  /// Ngày đóng cửa cụ thể, `YYYY-MM-DD`.
  final List<String> closedDates;

  static const _vietnamOffset = Duration(hours: 7);

  /// Giờ của hôm nay theo giờ Việt Nam (`place-api.md` §3.2), không theo múi giờ máy (TASK-114 §6.1).
  /// Không đoán: thiếu dữ liệu cho hôm nay thì trả [TodayHoursUnknown].
  TodayHours today(DateTime utcNow) {
    final week = weekly;
    if (!isKnown || week == null) return const TodayHoursUnknown();
    final local = utcNow.toUtc().add(_vietnamOffset);
    final date = '${local.year.toString().padLeft(4, '0')}-${_two(local.month)}-${_two(local.day)}';
    if (closedDates.contains(date)) return const TodayHoursClosed();
    for (final day in week) {
      if (day.dayOfWeek != local.weekday) continue;
      if (day.isClosed) return const TodayHoursClosed();
      return day.periods.isEmpty ? const TodayHoursUnknown() : TodayHoursOpen(day.periods);
    }
    return const TodayHoursUnknown();
  }

  static String _two(int n) => n.toString().padLeft(2, '0');
}

@immutable
class PlaceVisitDuration {
  const PlaceVisitDuration({required this.minutes, required this.isKnown, this.source});

  /// Nhãn nguồn khi thời lượng là mức đặt sẵn theo loại (`place-api.md` v0.2 §3.3, CR-012).
  static const typeEstimateSource = 'ước tính theo loại địa điểm';

  final int? minutes;
  final bool isKnown;
  final String? source;

  bool get isTypeEstimate => source == typeEstimateSource;
}

@immutable
class PlacePrice {
  const PlacePrice({required this.amountVnd, required this.isKnown, required this.unit, this.updatedAt});

  /// VND số nguyên; `null` là thiếu giá, không phải 0.
  final int? amountVnd;
  final bool isKnown;
  final PriceUnit unit;
  final DateTime? updatedAt;
}

/// Một ảnh địa điểm (`Photo`, `place-api.md` v0.4 §3.7). [url] là URL ký: không lưu xuống máy, không ghi nhật ký.
/// Ảnh đội tự chụp có [license], [licenseUrl], [sourceUrl] đều `null`.
@immutable
class PlaceImage {
  const PlaceImage({
    required this.url,
    required this.width,
    required this.height,
    required this.author,
    this.license,
    this.licenseUrl,
    this.sourceUrl,
  });

  final Uri url;
  final int width;
  final int height;
  final String author;
  final String? license;
  final Uri? licenseUrl;
  final Uri? sourceUrl;
}

/// Một địa điểm (`Place`, `place-api.md` §3.1), chỉ phần RD-06 dùng.
@immutable
class PlaceInfo {
  const PlaceInfo({
    required this.id,
    required this.kind,
    required this.name,
    required this.address,
    required this.category,
    required this.coordinates,
    required this.dishes,
    required this.openingHours,
    required this.visitDuration,
    required this.price,
    required this.rating,
    required this.ratingCount,
    required this.updatedAt,
    this.diningCategory,
    this.coverPhoto,
    this.providerUrl,
  });

  final String id;
  final PlaceKind kind;
  final String name;
  final String? address;

  /// Chỉ nơi tham quan; giá trị app chưa biết thì là `null`.
  final PlaceCategory? category;

  /// Chỉ quán ăn; vắng, lạ, hoặc nơi không phải `dining` thì là `null` (nhãn và biểu tượng chung).
  final DiningCategory? diningCategory;
  final PlaceCoordinates? coordinates;

  /// Chỉ quán ăn.
  final List<String>? dishes;
  final PlaceOpeningHours openingHours;
  final PlaceVisitDuration visitDuration;
  final PlacePrice price;
  final double? rating;
  final int? ratingCount;
  final DateTime? updatedAt;

  /// Bản thu nhỏ cho thẻ; trang chi tiết dùng [PlaceDetail.photos].
  final PlaceImage? coverPhoto;

  /// Trang nhà cung cấp, đã qua luật liên kết mở được; `null` thì ẩn dòng liên kết.
  final Uri? providerUrl;
}

/// Trang chi tiết (`PlaceDetail`, §3.5). [introduction] là chữ của bài giới thiệu, `null` thì ẩn phần đó.
/// [phone] là chuỗi máy chủ trả đã cắt khoảng trắng hai đầu; `null` thì ẩn dòng Điện thoại.
/// [photos] tối đa 5 ảnh, rỗng thì hiện khung theo loại.
@immutable
class PlaceDetail {
  const PlaceDetail({
    required this.place,
    this.introduction,
    this.introductionSourceUrl,
    this.phone,
    this.photos = const [],
  });
  final PlaceInfo place;
  final String? introduction;
  final Uri? introductionSourceUrl;
  final String? phone;
  final List<PlaceImage> photos;
}

/// Một nơi gần (`NearbyPlace`, §3.6). Khoảng cách đường chim bay, mét.
@immutable
class NearbyPlace {
  const NearbyPlace({required this.place, required this.distanceMeters});
  final PlaceInfo place;
  final int distanceMeters;
}
