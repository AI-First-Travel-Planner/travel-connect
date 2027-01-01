import '../../../core/shared/trip_cost/domain/cost_estimate.dart';
import '../../../core/shared/trip_export/domain/itinerary_sheet.dart';
import '../../../core/utils/format.dart';
import 'itinerary.dart';

/// Chụp [itinerary] (có ít nhất một ngày) thành bảng để xuất.
ItinerarySheet itinerarySheetFrom(Itinerary itinerary, {String? title, String? city}) {
  final cost = itinerary.costEstimate;
  return ItinerarySheet(
    name: _nonBlank(title) ?? _nonBlank(city),
    fileName: _fileName(city),
    start: itinerary.days.first.date,
    end: itinerary.days.last.date,
    days: [
      for (final day in itinerary.days)
        SheetDay(
          index: day.dayIndex,
          date: day.date,
          stops: [
            for (final activity in day.activities)
              SheetStop(
                startTime: activity.startTime,
                name: activity.place.name,
                cost: _cost(activity, cost?.travelerCountUsed),
              ),
          ],
        ),
    ],
    cost: cost == null
        ? null
        : SheetCostSummary(
            totalVnd: cost.totalVnd,
            contingencyVnd: cost.groups.where((g) => g.category == CostCategory.contingency).firstOrNull?.amountVnd,
            travelerCount: cost.travelerCountUsed,
            isTravelerCountAssumed: cost.isTravelerCountAssumed,
            isIncomplete: cost.isIncomplete,
            excludesIntercityTransport: cost.excludesIntercityTransport,
          ),
  );
}

/// Có giá mà chưa nhân ra tiền cả nhóm được thì "chưa xác định", khác với nơi chưa có giá ("chưa gồm").
SheetCost _cost(ItineraryActivity activity, int? travelers) => switch (activity.plannedVnd(travelers)) {
  0 => const SheetFree(),
  final amount? => SheetAmount(amount),
  null when activity.place.price.status == DataStatus.known && activity.place.price.amountVnd != null =>
    const SheetUndetermined(),
  null => const SheetNotIncluded(),
};

String? _nonBlank(String? text) => text == null || text.trim().isEmpty ? null : text;

final _combiningMarks = RegExp('[\u0300-\u036f]');
final _separators = RegExp('[^A-Za-z0-9]+');

/// "Đà Nẵng" thành `Lich-trinh-Da-Nang.pdf`. [bare] đổi hết sang chữ thường nên bỏ dấu từng chữ để giữ hoa.
String _fileName(String? city) {
  final plain = (city ?? '').replaceAll(_combiningMarks, '').split('').map((char) {
    final bareChar = bare(char);
    return char == char.toLowerCase() ? bareChar : bareChar.toUpperCase();
  }).join();
  final name = ['Lich-trinh', ...plain.split(_separators).where((part) => part.isNotEmpty)].join('-');
  return '$name.pdf';
}
