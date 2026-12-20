import 'package:flutter/widgets.dart';

import '../core/models/me_content.dart';
import '../core/models/me_profile.dart';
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

  /// Trang cá nhân (RD-36): tên, ảnh đại diện, giới thiệu, người theo dõi.
  final MeProfile me = MeProfile();

  void saveMe(MeProfile edited) {
    me.setFrom(edited);
    notifyListeners();
  }

  void changeMePhoto(String? photo) {
    me.photo = photo;
    notifyListeners();
  }

  /// Theo dõi / bỏ theo dõi một người ở tấm người theo dõi (RD-36).
  void toggleFollow(String name) {
    if (!me.following.remove(name)) me.following.add(name);
    notifyListeners();
  }

  /// Người đã chặn (RD-47 e/f).
  final Set<String> blocked = {};

  void block(String name) {
    blocked.add(name);
    notifyListeners();
  }

  void unblock(String name) {
    blocked.remove(name);
    notifyListeners();
  }

  /// Bài check-in của mình (RD-36, RD-50) và các mục Đã lưu.
  final List<Checkin> checkins = [];
  final List<SavedItem> saved = [];

  /// Xoá tài khoản (RD-74): bỏ hết dữ liệu cục bộ của tài khoản.
  void wipe() {
    trips.clear();
    checkins.clear();
    saved.clear();
    blocked.clear();
    me.following.clear();
    notifyListeners();
  }

  /// Ai xem được chuyến, đổi từ thẻ chuyến ở Trang cá nhân (RD-36).
  void setTripPrivacy(Trip trip, TripPrivacy see) {
    trip.see = see;
    notifyListeners();
  }

  /// Bỏ một mục khỏi Đã lưu; trả lại mục đó để hoàn tác.
  SavedItem? removeSaved(SavedItem item) {
    if (!saved.remove(item)) return null;
    notifyListeners();
    return item;
  }

  void restoreSaved(SavedItem item) {
    saved.add(item);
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
    // Thay cả đối tượng chuyến trong danh sách thay vì sửa tại chỗ: danh sách
    // điểm đến có thể là danh sách chỉ đọc, và màn khác đang giữ chuyến cũ.
    final index = trips.indexOf(trip);
    if (index < 0) return;
    trips[index] = Trip(
      id: trip.id,
      destinations: List.of(draft.destinations),
      start: draft.start ?? trip.start,
      end: draft.end ?? trip.end,
      budget: draft.budget ?? trip.budget,
      people: draft.people ?? trip.people,
      planName: trip.planName,
      see: trip.see,
      days: trip.days,
    );
    notifyListeners();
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


