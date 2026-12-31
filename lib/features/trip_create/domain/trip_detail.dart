/// Chuyến đã có trên máy chủ (`Trip`, trip-api v0.2 §3.4, chỉ phần app dùng) và merge patch sửa chuyến (§2.5).
library;

import 'dart:convert';

import '../../../core/shared/trip_list/domain/trip_manage.dart';

class TripStop {
  const TripStop({required this.destinationId, required this.name, required this.order});

  final String destinationId;
  final String name;
  final int order;
}

/// Lượt lên lịch chưa kết thúc vòng đời: đang chạy, hoặc còn phương án chờ chọn.
class TripPlanning {
  const TripPlanning({required this.jobId, required this.jobStatus, required this.optionsPending});

  final String jobId;
  final String jobStatus;
  final bool optionsPending;
}

class TripDetail {
  const TripDetail({
    required this.id,
    required this.version,
    required this.destinations,
    required this.startDate,
    required this.endDate,
    required this.budgetVnd,
    this.goTime,
    this.backTime,
    this.travelerCount,
    this.interests = const [],
    this.preferredTransport,
    this.intercityTransport,
    required this.hasItinerary,
    required this.itineraryMismatch,
    this.planning,
    this.myRole,
  });

  final String id;

  /// Gửi lại trong `PATCH` để máy chủ phát hiện sửa từ hai thiết bị.
  final int version;

  /// Đã xếp theo `order`.
  final List<TripStop> destinations;
  final DateTime startDate;
  final DateTime endDate;
  final int budgetVnd;

  /// `departureTime`, `returnTime` đổi ra số phút từ 0 giờ như `TripDraft`; `null` là chưa có.
  final int? goTime;
  final int? backTime;
  final int? travelerCount;
  final List<String> interests;
  final String? preferredTransport;
  final String? intercityTransport;
  final bool hasItinerary;

  /// Máy chủ tính (AC-AI-23.2, 23.3); banner ở RD-63 thuộc phiếu lịch trình.
  final bool itineraryMismatch;
  final TripPlanning? planning;

  /// Vai trò của tài khoản trong chuyến.
  final TripRole? myRole;
}

/// Merge patch: field vắng là giữ nguyên, giá trị `null` là xoá. Nên giữ dạng map, tên khoá theo contract.
class TripPatch {
  const TripPatch({required this.version, required this.changes});

  final int version;
  final Map<String, Object?> changes;

  Map<String, Object?> toJson() => {'version': version, ...changes};

  /// Đổi ngày hoặc điểm đến: lịch đã có sẽ không khớp (AC-AI-23.1).
  bool get changesSchedule => const ['destinationIds', 'startDate', 'endDate'].any(changes.containsKey);

  /// Đổi thứ làm máy chủ huỷ lượt đang chạy và phương án chờ (AC-AI-23.5).
  bool get changesPlanInputs =>
      changesSchedule || changes.containsKey('budgetVnd') || changes.containsKey('travelerCount');

  bool sameAs(TripPatch? other) => other != null && jsonEncode(toJson()) == jsonEncode(other.toJson());
}
