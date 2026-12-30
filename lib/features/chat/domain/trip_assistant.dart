/// Cuộc La Cà của từng chuyến đã có lịch, theo `assistant-api.md` v0.6 §2.4, §3.9 (TASK-209).
library;

import '../../../core/result/result.dart';

/// Số chuyến mỗi trang (§2.4).
const tripAssistantPageSize = 20;

/// Số chuyến hiện khi chưa bấm "Xem thêm chuyến" (Sang chốt 31/12/2026).
const tripAssistantPreview = 3;

enum TripAssistantReply {
  /// Có câu để hiện; gồm cả câu báo không làm được và trạng thái bản này chưa biết.
  answered,
  pending,
  failed,
}

class TripAssistantMessage {
  const TripAssistantMessage({required this.isMine, required this.state, this.text});

  final bool isMine;
  final TripAssistantReply state;

  /// Dữ liệu cá nhân: không ghi log (NFR-02).
  final String? text;
}

class TripAssistant {
  const TripAssistant({
    required this.tripId,
    required this.destinationNames,
    this.startDate,
    this.photoUrl,
    required this.last,
    required this.lastAt,
  });

  final String tripId;

  /// Đúng thứ tự đi.
  final List<String> destinationNames;
  final DateTime? startDate;
  final String? photoUrl;

  /// Chưa nhắn câu nào thì là lời chào.
  final TripAssistantMessage last;
  final DateTime lastAt;
}

class TripAssistantPage {
  const TripAssistantPage({required this.items, required this.total, int? received}) : received = received ?? items.length;

  final List<TripAssistant> items;
  final int total;

  /// Số dòng máy chủ trả, tính cả dòng đã bỏ vì hỏng; vị trí trang tiếp tính theo số này.
  final int received;
}

abstract interface class TripAssistantRepository {
  /// Chuyến có tin gần nhất trước.
  Future<Result<TripAssistantPage>> listTrips({int limit = tripAssistantPageSize, int offset = 0});
}
