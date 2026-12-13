import '../../../core/formatting/money_input_formatter.dart';
import 'budget_status.dart';
import 'trip_request.dart';

class RequestAdjustment {
  const RequestAdjustment({
    required this.request,
    required this.reason,
    required this.suggestion,
  });

  final String request;
  final String reason;
  final String suggestion;
}

class AlternativePlan {
  const AlternativePlan({
    required this.optionName,
    required this.trip,
    required this.estimate,
    required this.notice,
    required this.adjustments,
  });

  final String optionName;
  final TripRequest trip;
  final int estimate;
  final String notice;
  final List<RequestAdjustment> adjustments;

  int? get dayCount => trip.dayCount;

  int? get nightCount {
    final days = dayCount;
    return days == null ? null : (days - 1).clamp(0, days);
  }

  String get durationLabel {
    final days = dayCount;
    final nights = nightCount;
    if (days == null || nights == null) return 'Thời lượng: chưa xác định';
    return '$days ngày $nights đêm';
  }

  BudgetStatus get budgetStatus =>
      budgetStatusFor(estimate: estimate, budget: trip.budget);
}

int _mockEstimate(TripRequest request, int? travelers) {
  final days = request.dayCount ?? 1;
  final people = travelers ?? 1;
  final extraDestinations = (request.destinations.length - 1).clamp(0, 99);
  return days * 1850000 + extraDestinations * 650000 + people * 320000;
}

AlternativePlan sampleAlternativePlan({
  required TripRequest request,
  int? travelers,
  String? dailyWindow,
  Set<String> interests = const {},
  Set<String> tripTypes = const {},
  Set<String> vehicles = const {},
}) {
  final estimate = _mockEstimate(request, travelers);
  final days = request.dayCount;
  final adjustments = <RequestAdjustment>[];

  final over = estimate - request.budget;
  if (over > 0) {
    adjustments.add(
      RequestAdjustment(
        request: 'Ngân sách ${formatThousands(request.budget)} ₫',
        reason:
            'Chi phí dự kiến của phương án khả dĩ là '
            '≈ ${formatThousands(estimate)} ₫, vượt '
            '${formatThousands(over)} ₫ so với ngân sách bạn nhập.',
        suggestion:
            'Tăng ngân sách lên khoảng ${formatThousands(estimate)} ₫ '
            'hoặc giảm số ngày để chi phí thấp hơn.',
      ),
    );
  }

  if (request.destinations.length >= 2 && (days == null || days <= 3)) {
    adjustments.add(
      RequestAdjustment(
        request:
            '${request.destinations.join(', ')}'
            '${days == null ? '' : ' trong $days ngày'}',
        reason:
            'AI chưa sắp được đủ hoạt động cho tất cả điểm đến trong '
            'thời lượng này.',
        suggestion:
            'Bớt một điểm đến hoặc thêm ngày để mỗi điểm có nhiều '
            'thời gian hơn.',
      ),
    );
  }

  if (dailyWindow != null) {
    adjustments.add(
      RequestAdjustment(
        request: 'Khung giờ hoạt động $dailyWindow',
        reason:
            'Quỹ thời gian mỗi ngày có hạn nên một số hoạt động không '
            'xếp được.',
        suggestion: 'Mở rộng khung giờ hoạt động mỗi ngày nếu bạn có thể.',
      ),
    );
  }

  if (interests.isNotEmpty) {
    adjustments.add(
      RequestAdjustment(
        request: 'Sở thích: ${interests.join(', ')}',
        reason:
            'AI chưa tìm được hoạt động phù hợp cho tất cả sở thích bạn '
            'chọn trong thời lượng này.',
        suggestion:
            'Bỏ bớt một sở thích hoặc thêm điểm đến khác để có nhiều '
            'lựa chọn hơn.',
      ),
    );
  }

  final style = [
    if (tripTypes.isNotEmpty) 'Loại chuyến: ${tripTypes.join(', ')}',
    if (vehicles.isNotEmpty) 'Phương tiện: ${vehicles.join(', ')}',
  ];
  if (style.isNotEmpty) {
    adjustments.add(
      RequestAdjustment(
        request: style.join(' · '),
        reason:
            'Các lựa chọn này thu hẹp số hoạt động phù hợp mà AI có thể '
            'xếp cho bạn.',
        suggestion: 'Thử bỏ một lựa chọn để có thêm phương án.',
      ),
    );
  }

  return AlternativePlan(
    optionName: 'Phương án thay thế',
    trip: TripRequest(
      destinations: request.destinations,
      departDate: request.departDate,
      returnDate: request.returnDate,
      budget: request.budget,
    ),
    estimate: estimate,
    notice:
        'Chưa tìm được lịch trình đáp ứng đầy đủ yêu cầu của bạn. '
        'Hãy tham khảo phương án thay thế dưới đây.',
    adjustments: adjustments,
  );
}
