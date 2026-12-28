import '../../../core/result/result.dart';

/// Một ảnh của nơi. [url] là URL ký: không lưu xuống máy, không ghi nhật ký (ADR-E11 mục 5).
class MapPhoto {
  const MapPhoto({required this.url, this.width, this.height});

  final Uri url;
  final int? width;
  final int? height;
}

/// Ảnh của nơi cho tấm dưới RD-56 (TASK-145).
abstract interface class TripMapPhotosRepository {
  /// Tối đa 5 ảnh `https`, giữ thứ tự máy chủ trả; không có ảnh là danh sách rỗng.
  Future<Result<List<MapPhoto>>> load(String placeId);
}
