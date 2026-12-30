import '../../../core/location/location_service.dart';
import '../../../core/result/result.dart';

enum CheckinPlaceType { attraction, dining, lodging, other }

/// Nơi có trong dữ liệu địa điểm, chọn được cho bài check-in.
class CheckinPlace {
  const CheckinPlace({
    required this.id,
    required this.name,
    required this.type,
    required this.destinationName,
    this.address,
    this.distanceMeters,
    this.isDistanceKnown = true,
  });

  final String id;
  final String name;
  final CheckinPlaceType type;
  final String destinationName;
  final String? address;

  /// Máy chủ tính; `null` khi không gửi vị trí hoặc nơi thiếu toạ độ.
  final int? distanceMeters;

  /// `false`: chưa hỏi được máy chủ theo toạ độ đang có, khác với nơi thiếu toạ độ.
  final bool isDistanceKnown;

  /// Toạ độ vừa đổi: khoảng cách đã đo không còn đúng.
  CheckinPlace withoutDistance() => CheckinPlace(
    id: id,
    name: name,
    type: type,
    destinationName: destinationName,
    address: address,
    isDistanceKnown: false,
  );
}

/// [today]: nơi trong lịch trình hôm nay. [nearby]: nơi trong 2 km quanh vị trí đã gửi.
class CheckinSuggestions {
  const CheckinSuggestions({required this.today, required this.nearby});

  final List<CheckinPlace> today;
  final List<CheckinPlace> nearby;

  CheckinSuggestions withoutDistances() => CheckinSuggestions(
    today: [for (final place in today) place.withoutDistance()],
    nearby: [for (final place in nearby) place.withoutDistance()],
  );
}

abstract interface class CheckinRepository {
  Future<Result<CheckinSuggestions>> suggestPlaces({GeoPoint? near});

  /// Tìm theo tên, không phân biệt hoa thường và dấu. [query] từ 2 ký tự.
  Future<Result<List<CheckinPlace>>> searchPlaces(String query, {GeoPoint? near});
}

/// "180 m" khi dưới 1 km, còn lại "1,3 km" làm tròn nửa lên (TASK-191 §6.6).
String formatCheckinDistance(int meters) {
  if (meters < 1000) return '$meters m';
  final tenths = (meters + 50) ~/ 100;
  return '${tenths ~/ 10},${tenths % 10} km';
}
