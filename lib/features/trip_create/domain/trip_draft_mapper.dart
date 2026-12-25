import '../../../core/data/destination_catalog.dart';
import '../../../core/models/models.dart';
import '../../../core/utils/format.dart';
import 'trip_input.dart';

/// Đổi nháp RD-31 thành `TripInput` (FR-T025-2). Hàm thuần: không gọi mạng, không đọc hồ sơ.
///
/// Nơi chưa có `id` (đến từ câu kể ở RD-01) lấy `id` của nơi cùng tên trong [catalog]; không khớp đúng một nơi thì
/// trả [TripInputUnsupported]. Nháp phải đủ ngày đi, ngày về và ngân sách (nút gửi chỉ bật khi đủ).
TripInputResult tripInputFromDraft(TripDraft draft, List<Destination> catalog) {
  final ids = <String>[];
  final missing = <String>[];
  for (final d in draft.destinations) {
    final id = d.id ?? destinationIdByName(d.name, catalog);
    if (id == null) {
      missing.add(d.name);
    } else {
      ids.add(id);
    }
  }
  if (missing.isNotEmpty) return TripInputUnsupported(missing);

  final start = draft.start;
  final end = draft.end;
  final budget = draft.budget;
  if (start == null || end == null || budget == null) {
    throw StateError('Nháp thiếu ngày hoặc ngân sách: nút gửi không được bật');
  }

  return TripInputReady(
    TripInput(
      destinationIds: ids,
      startDate: _day(start),
      endDate: _day(end),
      budgetVnd: budget,
      departureTime: _time(draft.goTime),
      returnTime: _time(draft.backTime),
      travelerCount: draft.people,
      interests: _codes(draft.likes, interestCodes),
      preferredTransport: _codes(draft.near, nearTransportCodes)?.first,
      intercityTransport: draft.destinations.length < 2 ? null : _codes(draft.far, farTransportCodes)?.first,
    ),
  );
}

/// Giờ về bằng hoặc trước giờ đi; thiếu một giờ thì không tính.
bool isBackNotAfterGo(int? go, int? back) => go != null && back != null && back <= go;

/// Ngày đi trùng ngày về. Chưa có ngày thì chưa biết, trả `false`.
bool isSameDayTrip(TripDraft draft) {
  final start = draft.start;
  final end = draft.end;
  return start != null &&
      end != null &&
      start.year == end.year &&
      start.month == end.month &&
      start.day == end.day;
}

/// Đi trong ngày mà giờ về không sau giờ đi (AC-AI-17.4). Từ hai ngày thì giờ về sớm hơn giờ đi vẫn đúng.
bool hasReversedTimes(TripDraft draft) => isSameDayTrip(draft) && isBackNotAfterGo(draft.goTime, draft.backTime);

String? _time(int? minutes) => minutes == null ? null : clock(minutes);

/// Ngày lịch như người dùng chọn, không đổi múi giờ.
String _day(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// Chỉ số đã chọn → mã theo thứ tự bảng; không chọn thì `null` (contract cấm mảng rỗng).
List<String>? _codes(Set<int> picked, List<String> table) {
  final codes = [
    for (var i = 0; i < table.length; i++)
      if (picked.contains(i)) table[i],
  ];
  return codes.isEmpty ? null : codes;
}

/// `id` của đúng một nơi trong [catalog] trùng tên với [name] sau khi bỏ dấu.
///
/// `searchIn` khớp chuỗi con trên "tên tỉnh"; dựng cả hai phía với tỉnh rỗng rồi đòi khớp cả hai chiều thì hai tên
/// đã bỏ dấu phải bằng nhau ("Hà" không khớp "Hà Nội"). Dùng lại cách bỏ dấu của danh mục, không viết bản thứ hai.
String? destinationIdByName(String name, List<Destination> catalog) {
  final matches = [
    for (final c in DestinationCatalog.searchIn(catalog, name))
      if (c.id != null && DestinationCatalog.searchIn([Destination(name: name, province: '')], c.name).isNotEmpty &&
          DestinationCatalog.searchIn([Destination(name: c.name, province: '')], name).isNotEmpty)
        c,
  ];
  return matches.length == 1 ? matches.single.id : null;
}
