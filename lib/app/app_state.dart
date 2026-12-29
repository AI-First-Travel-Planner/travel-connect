import 'dart:async';

import 'package:flutter/widgets.dart';

import '../core/l10n/strings.dart';
import '../core/models/me_content.dart';
import '../core/models/me_profile.dart';
import '../core/models/models.dart';
import '../core/models/notice.dart';
import '../core/models/travel_profile.dart';
import '../core/utils/format.dart';
import '../features/assistant/data/assistant_data.dart';
import '../features/itinerary/presentation/rd63/rd63_editor.dart';
import '../features/itinerary_options/data/mock_planner.dart';

/// Trạng thái chung của app trong một phiên chạy: các chuyến, lượt AI đang chạy
/// và phương án đang chờ chọn. Dữ liệu nằm trong bộ nhớ; nối backend thì thay
/// phần lưu trữ ở tầng data của từng feature.
class AppState extends ChangeNotifier {
  AppState({bool seedNotices = true}) {
    if (seedNotices) _seedNotices();
  }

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

  void resetMe() {
    me.setFrom(MeProfile());
    notifyListeners();
  }

  /// Theo dõi / bỏ theo dõi một người ở tấm người theo dõi (RD-36).
  void syncItinerary(Trip trip, ItineraryEditor editor) {
    if (!identical(trip.days, editor.days)) {
      trip.days
        ..clear()
        ..addAll(editor.days);
    }
    trip.ideas
      ..clear()
      ..addAll(editor.ideas);
    trip.spare
      ..clear()
      ..addAll(editor.spare);
    trip.desc = editor.desc;
    trip.stayIndex = editor.stayIndex;
    nextStopId = editor.nextStopId;
    if (trips.contains(trip)) notifyListeners();
  }

  void refresh() => notifyListeners();

  void toggleFollow(String name) {
    if (!me.following.remove(name)) me.following.add(name);
    notifyListeners();
  }

  /// Người đã chặn (RD-47 e/f).
  final Set<String> blocked = {};

  /// Bong bóng gợi ý của nút trợ lý đã hiện một lần trong phiên chạy (RD-63).
  bool assistantHintShown = false;

  /// Các cuộc trò chuyện với La Cà (RD-28i) giữ trong phiên chạy. Mỗi cuộc gắn
  /// một chuyến (hoặc null là hỏi chung) nên nội dung không trộn giữa các chuyến.
  final List<AssistantChat> chats = [];

  AssistantChat chatFor(int? tripId) {
    for (final c in chats.reversed) {
      if (c.tripId == tripId) return c;
    }
    final chat = AssistantChat(tripId: tripId);
    chats.add(chat);
    return chat;
  }

  AssistantChat newChat(int? tripId, {String tripTitle = ''}) {
    final chat = AssistantChat(tripId: tripId, tripTitle: tripTitle);
    chats.add(chat);
    return chat;
  }

  void notifyChats() => notifyListeners();

  /// Ghi nhận đề xuất sửa lịch đã đồng ý lên đúng chuyến; false khi lịch đã
  /// khác lúc đề xuất hoặc chuyến không còn.
  bool applyPlanEdit(int tripId, PlanEdit edit) {
    final trip = trips.where((t) => t.id == tripId).firstOrNull;
    if (trip == null || !edit.apply(trip)) return false;
    notifyListeners();
    return true;
  }

  /// Vị trí nút trợ lý đã kéo, lưu theo tỉ lệ khung màn (RD-63). Null là vị trí mặc định.
  Offset? assistantButtonSpot;

  void keepAssistantSpot(Offset? spot) {
    assistantButtonSpot = spot;
  }

  void block(String name) {
    blocked.add(name);
    notifyListeners();
  }

  void unblock(String name) {
    blocked.remove(name);
    notifyListeners();
  }

  /// Tab Khám phá đang chọn (RD-09); cập nhật sau khi đăng check-in (RD-50).
  int feedTab = 1;

  /// Bài check-in của mình (RD-36, RD-50) và các mục Đã lưu.
  final List<Checkin> checkins = [];
  final List<SavedItem> saved = [];

  /// Đồng bộ bài check-in mới/sửa/xoá (RD-50).
  void syncCheckins(List<Checkin> items) {
    checkins
      ..clear()
      ..addAll(items);
    notifyListeners();
  }

  /// Xoá tài khoản (RD-74): bỏ hết dữ liệu cục bộ của tài khoản.
  void wipe() {
    trips.clear();
    checkins.clear();
    saved.clear();
    blocked.clear();
    me.following.clear();
    notices.clear();
    invites.clear();
    requests.clear();
    sentRequests.clear();
    notifyListeners();
  }

  final List<Notice> notices = [];
  final List<TripInvite> invites = [];
  final List<JoinRequest> requests = [];
  final List<SentRequest> sentRequests = [];

  void _seedNotices() {
    final now = DateTime.now();
    DateTime ago(int minutes) => now.subtract(Duration(minutes: minutes));
    notices.addAll([
      Notice(
        id: 'n-plan',
        kind: NoticeKind.plan,
        who: '',
        title: 'Có phương án mới',
        detail: 'Chuyến Đà Lạt, chọn một để lưu',
        at: ago(25),
        unread: true,
      ),
      Notice(
        id: 'n-clash',
        kind: NoticeKind.clash,
        who: 'Quốc Huy',
        title: 'Hai người cùng sửa',
        detail: 'Giờ ở Chợ đêm, giữ bản nào?',
        at: ago(60),
        unread: true,
      ),
      Notice(
        id: 'n-expense',
        kind: NoticeKind.expense,
        who: 'Minh Anh',
        title: 'Minh Anh · Hội An',
        detail: 'Đã ghi 250.000 ₫',
        at: ago(180),
      ),
      Notice(
        id: 'n-rain',
        kind: NoticeKind.rain,
        who: '',
        title: 'Chiều nay có thể mưa',
        detail: 'Cầu Rồng, xem cách đổi',
        at: ago(240),
      ),
      Notice(
        id: 'n-late',
        kind: NoticeKind.late,
        who: '',
        title: 'Có thể trễ 20 phút',
        detail: 'Bãi biển Mỹ Khê, xem cách điều chỉnh',
        at: ago(300),
      ),
      Notice(
        id: 'n-msg',
        kind: NoticeKind.message,
        who: 'Thu Hà',
        title: 'Thu Hà',
        detail: 'đã nhắn tin cho bạn',
        at: ago(1440),
      ),
      Notice(
        id: 'n-follow',
        kind: NoticeKind.follow,
        who: 'Nam Phong',
        title: 'Nam Phong',
        detail: 'đã theo dõi bạn',
        at: ago(2880),
      ),
      Notice(
        id: 'n-post',
        kind: NoticeKind.post,
        who: 'Minh Anh',
        title: 'Minh Anh',
        detail: 'đã check-in ở Phố cổ Hội An',
        at: ago(4320),
      ),
    ]);
    invites.add(TripInvite(
      id: 'i-quochuy',
      from: 'Quốc Huy',
      city: 'Hội An',
      photo: 'hoianst',
      start: DateTime(now.year, now.month, now.day).add(const Duration(days: 7)),
      end: DateTime(now.year, now.month, now.day).add(const Duration(days: 8)),
      people: 3,
    ));
    requests.add(JoinRequest(id: 'q-namphong', from: 'Nam Phong', tripTitle: 'Đà Nẵng 3 ngày'));
    sentRequests.add(SentRequest(code: 'NT8Q2M', owner: 'Nam Phong'));
  }

  int get unreadNotices => feed.where((n) => n.unread).length;

  bool get hasUnread => unreadNotices > 0;

  Trip? get ongoingTrip {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    for (final trip in trips) {
      final start = DateTime(trip.start.year, trip.start.month, trip.start.day);
      if (!today.isBefore(start) && today.isBefore(start.add(Duration(days: trip.dayCount)))) return trip;
    }
    return null;
  }

  Notice? get nextReminder {
    final trip = ongoingTrip;
    if (trip == null) return null;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final minutes = now.hour * 60 + now.minute;
    for (final day in trip.days) {
      if (day.date.year != today.year || day.date.month != today.month || day.date.day != today.day) continue;
      for (final stop in day.stops) {
        if (stop.time <= minutes) continue;
        final at = DateTime(now.year, now.month, now.day, (stop.time - 30) ~/ 60, (stop.time - 30) % 60);
        final id = 'r-${stop.id}-${at.millisecondsSinceEpoch}';
        return Notice(
          id: id,
          kind: NoticeKind.reminder,
          who: '',
          title: stop.name,
          detail: L10n.noticeReminderDetail(clock(stop.time)),
          at: at,
          unread: !_readReminders.contains(id),
        );
      }
    }
    return null;
  }

  final Set<String> _readReminders = {};

  List<TripInvite> get shownInvites => invites.where((x) => !blocked.contains(x.from)).toList();

  List<JoinRequest> get shownRequests => requests.where((x) => !blocked.contains(x.from)).toList();

  final Set<String> _readActions = {};

  List<Notice> get feed {
    final now = DateTime.now();
    final extra = <Notice>[
      for (final x in shownInvites)
        Notice(
          id: 'v${x.id}',
          kind: NoticeKind.invite,
          who: x.from,
          title: x.from,
          detail: L10n.noticeFeedInvite(x.city, dateRange(x.start, x.end)),
          at: now,
          unread: !_readActions.contains('v${x.id}'),
        ),
      for (final x in shownRequests)
        Notice(
          id: 'q${x.id}',
          kind: NoticeKind.request,
          who: x.from,
          title: x.from,
          detail: L10n.noticeFeedRequest(x.tripTitle),
          at: now,
          unread: !_readActions.contains('q${x.id}'),
        ),
    ];
    return ([...notices, ...extra, ?nextReminder])..sort((a, b) => b.at.compareTo(a.at));
  }

  void readNotice(Notice notice) {
    if (notice.kind == NoticeKind.invite || notice.kind == NoticeKind.request) {
      if (_readActions.add(notice.id)) notifyListeners();
      return;
    }
    if (notice.kind == NoticeKind.reminder) {
      _readReminders.add(notice.id);
      notifyListeners();
      return;
    }
    if (!notice.unread) return;
    notice.unread = false;
    notifyListeners();
  }

  List<String> readAllNotices() {
    final was = [for (final n in feed) if (n.unread) n.id];
    for (final n in notices) {
      n.unread = false;
    }
    _readActions.addAll(feed.map((n) => n.id));
    if (nextReminder case final r?) _readReminders.add(r.id);
    notifyListeners();
    return was;
  }

  void restoreUnread(Iterable<String> ids) {
    final set = ids.toSet();
    for (final n in notices) {
      n.unread = set.contains(n.id);
    }
    for (final id in ids) {
      _readActions.remove(id);
      _readReminders.remove(id);
    }
    notifyListeners();
  }

  TripInvite? _declineInvite(String id) {
    final index = invites.indexWhere((x) => x.id == id);
    if (index < 0) return null;
    final invite = invites.removeAt(index);
    notifyListeners();
    return invite;
  }

  void restoreInvite(TripInvite invite, {int at = 0}) {
    invites.insert(at.clamp(0, invites.length), invite);
    notifyListeners();
  }

  Trip? _acceptInvite(String id) {
    final index = invites.indexWhere((x) => x.id == id);
    if (index < 0) return null;
    final invite = invites.removeAt(index);
    final trip = Trip(
      id: nextTripId(),
      destinations: [Destination(name: invite.city, province: invite.city)],
      start: invite.start,
      end: invite.end,
      people: invite.people,
      planName: L10n.tripOf(invite.from),
    );
    trips.add(trip);
    notifyListeners();
    return trip;
  }

  JoinRequest? _answerRequest(String id, {required bool accept}) {
    final index = requests.indexWhere((x) => x.id == id);
    if (index < 0) return null;
    final request = requests.removeAt(index);
    if (accept) {
      for (final trip in trips) {
        if (trip.title == request.tripTitle) {
          trip.people = (trip.people ?? 1) + 1;
          break;
        }
      }
    }
    notifyListeners();
    return accept ? null : request;
  }

  NoticeOutcome? handleNoticeAction(NoticeAction action) {
    switch (action) {
      case NoticeAcceptInvite(:final id):
        final trip = _acceptInvite(id);
        return trip == null ? null : NoticeOutcome('${L10n.noticeInviteJoined}${trip.title}', trip: trip);
      case NoticeDeclineInvite(:final id):
        final invite = _declineInvite(id);
        return invite == null
            ? null
            : NoticeOutcome(
                '${L10n.noticeInviteDeclined}${invite.from}',
                undo: () => restoreInvite(invite),
              );
      case NoticeAcceptRequest(:final id):
        final request = requests.where((x) => x.id == id).firstOrNull;
        if (request == null) return null;
        _answerRequest(id, accept: true);
        return NoticeOutcome('${L10n.noticeRequestAccepted}${request.from}');
      case NoticeDeclineRequest(:final id):
        final request = _answerRequest(id, accept: false);
        return request == null
            ? null
            : NoticeOutcome(
                '${L10n.noticeRequestDeclined}${request.from}',
                undo: () => restoreRequest(request),
              );
    }
  }

  void restoreRequest(JoinRequest request, {int at = 0}) {
    requests.insert(at.clamp(0, requests.length), request);
    notifyListeners();
  }

  void withdrawRequest(String code) {
    sentRequests.removeWhere((x) => x.code == code);
    notifyListeners();
  }

  void addSentRequest(SentRequest request) {
    sentRequests.add(request);
    notifyListeners();
  }

  void restoreSentRequest(SentRequest request, {int at = 0}) {
    sentRequests.insert(at.clamp(0, sentRequests.length), request);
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

  Timer? _planTimer;

  static const planDelay = Duration(seconds: 2);

  PlanningJob? pendingFor(Trip trip) {
    for (final job in [running, results]) {
      if (job != null && job.trip.id == trip.id) return job;
    }
    return null;
  }

  void startPlanning(PlanningJob job) {
    _planTimer?.cancel();
    running = job;
    _planTimer = Timer(planDelay, () => completePlanning(job));
    notifyListeners();
  }

  void completePlanning(PlanningJob job) {
    if (!identical(running, job)) return;
    _planTimer?.cancel();
    _planTimer = null;
    job
      ..options = MockPlanner.plan(job.draft, round: job.round, wish: job.wishes)
      ..done = true;
    running = null;
    results = job;
    notifyListeners();
  }

  void cancelPlanning(PlanningJob job) {
    if (!identical(running, job)) return;
    _planTimer?.cancel();
    _planTimer = null;
    running = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _planTimer?.cancel();
    super.dispose();
  }

  void dropPending() {
    final job = running ?? results;
    if (job != null) cancelPlanning(job);
    results = null;
    notifyListeners();
  }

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
      goTime: draft.goTime,
      backTime: draft.backTime,
      likes: draft.likes,
      far: draft.far,
      near: draft.near,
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
      goTime: draft.goTime ?? trip.goTime,
      backTime: draft.backTime ?? trip.backTime,
      likes: Set.of(draft.likes),
      far: Set.of(draft.far),
      near: Set.of(draft.near),
      planName: trip.planName,
      see: trip.see,
      days: trip.days,
      planStart: trip.planStart,
      planEnd: trip.planEnd,
      planDestinations: trip.planDestinations,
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
      ..planName = option.name
      ..planStart = trip.start
      ..planEnd = trip.end
      ..planDestinations = List.of(trip.destinations)
      ..desc = option.desc
      ..stayIndex = option.stayIndex
      ..ideas
      ..ideas.clear()
      ..ideas.addAll(option.ideas)
      ..spare
      ..spare.clear()
      ..spare.addAll(option.spare);
    results = null;
    notifyListeners();
  }

  void redoPlan(Trip trip, PlanOption option) {
    final pinned = trip.days.expand((d) => d.stops).where((s) => s.pinned).toList();
    trip
      ..days.clear()
      ..days.addAll(option.days)
      ..planName = option.name
      ..planStart = trip.start
      ..planEnd = trip.end
      ..planDestinations = List.of(trip.destinations);
    final has = trip.days.expand((d) => d.stops);
    for (final s in pinned) {
      if (!has.any((x) => x.name == s.name)) trip.days.first.stops.add(s);
    }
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


