/// Bảng lịch trình để xuất (RD-16): bản chụp bất biến, dùng chung cho xem trước, lưu và chia sẻ.
library;

import '../../../export/pdf_document_builder.dart';
import '../../../utils/format.dart';

class ItinerarySheet {
  const ItinerarySheet({
    required this.name,
    required this.fileName,
    required this.start,
    required this.end,
    required this.days,
    this.cost,
  });

  /// Tên chuyến hoặc nơi đến; `null` là chưa xác định.
  final String? name;
  final String fileName;
  final DateTime start;
  final DateTime end;
  final List<SheetDay> days;

  /// `null` khi máy chủ chưa gửi chi phí.
  final SheetCostSummary? cost;

  PdfPageSpec toPdfSpec({required bool includeCost, required ItinerarySheetLabels labels}) {
    final cost = this.cost;
    // Số người tạm tính chỉ ghi khi có dòng "Tạm tính 1 người" ở cuối trang giải thích.
    final people = cost == null || (cost.isTravelerCountAssumed && !includeCost) ? null : cost.travelerCount;
    return PdfPageSpec(
      header: [
        PdfLine(labels.title(name ?? labels.undetermined), style: PdfLineStyle.title),
        PdfLine([dateRange(start, end), if (people != null) labels.people(people)].join(' · ')),
      ],
      columns: [
        PdfColumn(labels.time, flex: 15),
        PdfColumn(labels.stop, flex: includeCost ? 50 : 85),
        if (includeCost) PdfColumn(labels.cost, flex: 35, alignEnd: true),
      ],
      rows: [
        for (final day in days) ...[
          PdfGroupRow(labels.day(day.index, dm(day.date))),
          for (final stop in day.stops)
            PdfCellRow([PdfCell(clock(stop.startTime)), PdfCell(stop.name), if (includeCost) _cell(stop.cost, labels)]),
        ],
      ],
      footer: includeCost ? _footer(labels) : const [],
    );
  }

  static PdfCell _cell(SheetCost cost, ItinerarySheetLabels labels) => switch (cost) {
    SheetAmount(:final vnd) => PdfCell(money(vnd)),
    SheetFree() => PdfCell(labels.free),
    SheetNotIncluded() => PdfCell(labels.notIncluded, italic: true),
    SheetUndetermined() => PdfCell(labels.undetermined, italic: true),
  };

  List<PdfLine> _footer(ItinerarySheetLabels labels) {
    final cost = this.cost;
    final contingency = cost?.contingencyVnd ?? 0;
    return [
      PdfLine(cost == null ? labels.costUndetermined : labels.total(money(cost.totalVnd)), style: PdfLineStyle.strong),
      if (cost != null && cost.isIncomplete) PdfLine(labels.incomplete),
      if (days.any((d) => d.stops.any((s) => s.cost is SheetNotIncluded))) PdfLine(labels.somePricesMissing),
      if (contingency > 0) PdfLine(labels.contingency(money(contingency))),
      if (cost != null && cost.excludesIntercityTransport) PdfLine(labels.noIntercity),
      if (cost != null && cost.isTravelerCountAssumed) PdfLine(labels.assumedOneTraveler),
    ];
  }
}

class SheetDay {
  const SheetDay({required this.index, required this.date, required this.stops});

  final int index;
  final DateTime date;
  final List<SheetStop> stops;
}

class SheetStop {
  const SheetStop({required this.startTime, required this.name, required this.cost});

  /// Số phút sau nửa đêm.
  final int startTime;
  final String name;
  final SheetCost cost;
}

/// Ô chi phí của một điểm dừng.
sealed class SheetCost {
  const SheetCost();
}

/// Số tiền cho cả nhóm.
final class SheetAmount extends SheetCost {
  const SheetAmount(this.vnd);

  final int vnd;
}

/// Nguồn xác nhận 0 đ.
final class SheetFree extends SheetCost {
  const SheetFree();
}

/// Chưa có giá.
final class SheetNotIncluded extends SheetCost {
  const SheetNotIncluded();
}

/// Có giá nhưng chưa quy được ra số tiền của cả nhóm.
final class SheetUndetermined extends SheetCost {
  const SheetUndetermined();
}

/// Chép nguyên từ `costEstimate` của máy chủ, app không cộng lại.
class SheetCostSummary {
  const SheetCostSummary({
    required this.totalVnd,
    required this.contingencyVnd,
    required this.travelerCount,
    required this.isTravelerCountAssumed,
    required this.isIncomplete,
    required this.excludesIntercityTransport,
  });

  final int totalVnd;
  final int? contingencyVnd;
  final int travelerCount;
  final bool isTravelerCountAssumed;
  final bool isIncomplete;
  final bool excludesIntercityTransport;
}

/// Chữ trong bảng, do tầng presentation dựng từ l10n (rule 03 luật 5).
class ItinerarySheetLabels {
  const ItinerarySheetLabels({
    required this.title,
    required this.people,
    required this.time,
    required this.stop,
    required this.cost,
    required this.day,
    required this.free,
    required this.notIncluded,
    required this.undetermined,
    required this.total,
    required this.costUndetermined,
    required this.incomplete,
    required this.somePricesMissing,
    required this.contingency,
    required this.noIntercity,
    required this.assumedOneTraveler,
  });

  final String Function(String name) title;
  final String Function(int count) people;
  final String time;
  final String stop;
  final String cost;
  final String Function(int index, String date) day;
  final String free;
  final String notIncluded;
  final String undetermined;
  final String Function(String amount) total;
  final String costUndetermined;
  final String incomplete;
  final String somePricesMissing;
  final String Function(String amount) contingency;
  final String noIntercity;
  final String assumedOneTraveler;
}
