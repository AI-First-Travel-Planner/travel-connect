import 'package:flutter/widgets.dart';

import '../core/models/models.dart';
import '../core/models/travel_profile.dart';

/// Trạng thái chung của app trong một phiên chạy: các chuyến, lượt AI đang chạy
/// và phương án đang chờ chọn. Dữ liệu nằm trong bộ nhớ; nối backend thì thay
/// phần lưu trữ ở tầng data của từng feature.
class AppState extends ChangeNotifier {
  final List<Trip> trips = [];

  /// Hồ sơ du lịch (RD-73): chuyến mới không chọn riêng thì dùng hồ sơ.
  final TravelProfile profile = TravelProfile();

  void saveProfile(TravelProfile edited) {
    profile.setFrom(edited);
    notifyListeners();
  }

  /// Lượt lên lịch đang chạy (mỗi lúc một lượt, như prototype).
  PlanningJob? running;

  /// Kết quả AI gần nhất, chờ người dùng chọn phương án.
  PlanningJob? results;

  int _nextId = 1;
  int nextStopId = 1;

  int nextTripId() => _nextId++;

  /// Lượt lên lịch đang chạy: kết quả chờ ở Trang chủ.
  bool get isPlanning => running != null;

  Trip addTrip(TripDraft draft) {
    final trip = _buildTrip(draft);
    trips.add(trip);
    notifyListeners();
    return trip;
  }

  /// Chuyến tạm để dựng màn chờ AI trước khi thêm vào danh sách
  /// (tránh phát notifyListeners giữa lúc build).
  Trip previewTrip(TripDraft draft) => _buildTrip(draft);

  Trip _buildTrip(TripDraft draft) {
    final now = DateTime.now();
    final start = draft.start ?? DateTime(now.year, now.month, now.day).add(const Duration(days: 7));
    final end = draft.end ?? start.add(Duration(days: draft.dayCount - 1));
    return Trip(
      id: nextTripId(),
      destinations: List.of(draft.destinations),
      start: start,
      end: end,
      budget: draft.budget,
      people: draft.people,
    );
  }

  void updateTrip(Trip trip, TripDraft draft) {
    // Chỉ sửa được điểm đến và ngày; sửa khi đã có lịch trình thì báo chưa khớp.
    trip.destinations
      ..clear()
      ..addAll(draft.destinations);
    if (draft.start != null && draft.end != null) {
      trip = _replaceDates(trip, draft.start!, draft.end!);
    }
    notifyListeners();
  }

  Trip _replaceDates(Trip trip, DateTime start, DateTime end) {
    final index = trips.indexOf(trip);
    final copy = Trip(
      id: trip.id,
      destinations: List.of(trip.destinations),
      start: start,
      end: end,
      budget: trip.budget,
      people: trip.people,
      planName: trip.planName,
      days: trip.days,
    );
    trips[index] = copy;
    return copy;
  }

  void deleteTrip(Trip trip) {
    trips.remove(trip);
    notifyListeners();
  }

  void savePlan(Trip trip, PlanOption option) {
    trip
      ..days.clear()
      ..days.addAll(option.days)
      ..planName = option.name;
    results = null;
    notifyListeners();
  }
}

/// Một lượt lên lịch: nháp chuyến đi kèm chuyến đã tạo và các phương án trả về.
class PlanningJob {
  PlanningJob({required this.draft, required this.trip});

  final TripDraft draft;
  final Trip trip;
  List<PlanOption> options = const [];
  bool done = false;
  int round = 0;
  List<String> wishes = const [];
}

/// Truy cập [AppState] từ widget con.
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child}) : super(notifier: state);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope chưa có ở trên cây widget');
    return scope!.notifier!;
  }

  /// Đọc không đăng ký theo dõi thay đổi (dùng trong callback).
  static AppState read(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope chưa có ở trên cây widget');
    return scope!.notifier!;
  }
}


