import 'package:flutter/foundation.dart';

import '../../../core/models/models.dart';

/// Điểm đến chọn được ở RD-19. [name] `null` khi nơi mở chưa biết tên.
typedef TourDestination = ({String id, String? name});

/// Một tour trong danh sách (`TourSummary`, `tour-api.md` §3.1). Trường `null` là máy chủ chưa có dữ liệu.
@immutable
class TourSummary {
  const TourSummary({
    required this.id,
    required this.destinationId,
    required this.name,
    required this.providerName,
    required this.cover,
    required this.priceVnd,
    required this.durationMinutes,
    required this.isSample,
  });

  final String id;
  final String destinationId;
  final String name;
  final String? providerName;
  final DestinationPhoto? cover;

  /// Giá mỗi khách; 0 là miễn phí.
  final int? priceVnd;
  final int? durationMinutes;

  /// Dữ liệu mẫu: phải ghi nhãn cạnh nhà cung cấp.
  final bool isSample;
}

/// Chi tiết một tour (`Tour` §3.2).
@immutable
class Tour {
  const Tour({
    required this.id,
    required this.destinationId,
    required this.name,
    required this.providerName,
    required this.providerUrl,
    required this.photos,
    required this.priceVnd,
    required this.durationMinutes,
    required this.includes,
    required this.excludes,
    required this.isSample,
  });

  final String id;
  final String destinationId;
  final String name;
  final String? providerName;

  /// Trang của nhà cung cấp, đã qua luật liên kết mở được.
  final Uri? providerUrl;
  final List<DestinationPhoto> photos;
  final int? priceVnd;
  final int? durationMinutes;

  /// Rỗng là chưa xác định, không phải "không gồm gì".
  final List<String> includes;
  final List<String> excludes;
  final bool isSample;
}

/// Một trang danh sách; [total] là số tour khớp ở máy chủ.
@immutable
class TourPage {
  const TourPage({required this.items, required this.total});

  final List<TourSummary> items;
  final int total;
}
