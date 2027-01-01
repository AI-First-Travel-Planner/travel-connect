import 'package:flutter/widgets.dart';

import '../../assistant_proposal/domain/partial_trip.dart';
import '../../assistant_proposal/domain/planned_trip.dart';
import '../../saved/domain/saved_models.dart';
import '../../trip_list/domain/trip_manage.dart';
import 'community_models.dart';

/// Đường đi giữa các màn cộng đồng. Feature gọi qua đây để không import nội bộ feature khác (rule 03 luật 3);
/// bản thật ở `lib/app/community_navigator.dart`, test dùng bản giả.
abstract interface class CommunityNavigator {
  /// Bài check-in mở RD-09, chuyến chia sẻ mở RD-10.
  Future<void> openPost(BuildContext context, FeedPost post);

  /// Tấm bình luận RD-09 trên màn đang mở.
  Future<void> openComments(BuildContext context, FeedPost post);

  /// Tấm "Gửi cho ai?" RD-09f.
  Future<void> openSend(BuildContext context, String postId);

  /// Tấm "Gửi cho ai?" cho một địa điểm (RD-06). Bản chưa có trò chuyện thì nơi gọi ẩn lối vào ([canOpenTripChat]).
  Future<void> openSendPlace(BuildContext context, SavedPlace place);

  /// RD-08; của mình thì mở Trang cá nhân RD-36.
  Future<void> openPerson(BuildContext context, String accountId, {bool isMe = false});
  /// [use]: mở sẵn tấm "Dùng lịch này" của RD-10.
  Future<void> openSharedTrip(BuildContext context, String sharedTripId, {bool use = false});

  /// Bản này có cho sửa bài chuyến đi của mình không (cờ mở mức Công khai).
  bool canEditSharedTrip(BuildContext context);

  /// Màn Sửa bài đăng (RD-14d) của bài chuyến đi của mình, tự tra ra chuyến.
  Future<void> openSharedTripEditor(BuildContext context, String sharedTripId);

  /// Tấm Chia sẻ chuyến đi (RD-14) của bài chuyến đi của mình, tự tra ra chuyến.
  Future<void> openSharedTripAudience(BuildContext context, String sharedTripId);

  /// Lịch trình của bài chuyến đi của mình, tự tra ra chuyến; chuyến không còn lịch thì mở thông tin chuyến.
  Future<void> openSharedTripItinerary(BuildContext context, String sharedTripId);

  /// Về màn gốc rồi mở Khám phá (RD-60), như chạm tab ở Trang chủ.
  Future<void> openExplore(BuildContext context);

  /// Danh sách chuyến của mình (RD-11).
  Future<void> openMyTrips(BuildContext context);

  /// Lịch trình một chuyến của mình.
  Future<void> openMyTrip(BuildContext context, String tripId);

  /// Thành viên của một chuyến (RD-13). [title] là tên chuyến nơi gọi đã biết.
  Future<void> openTripMembers(BuildContext context, String tripId, {String? title});

  /// Màn nhập mã tham gia (RD-13k).
  Future<void> openJoinTrip(BuildContext context);

  /// Bản này có trò chuyện không. Chưa có thì nơi gọi ẩn lối vào [openTripChat].
  bool canOpenTripChat(BuildContext context);

  /// Nhóm trò chuyện của một chuyến (RD-03).
  Future<void> openTripChat(BuildContext context, String tripId);

  /// Một chuyến lấy từ danh sách chuyến của máy chủ: có lịch thì mở lịch trình, chưa có thì mở thông tin chuyến.
  Future<void> openTripSummary(BuildContext context, TripSummary trip);

  /// Về Trang chủ (RD-01) với [prompt] điền sẵn ở ô kể cho AI.
  Future<void> openHomeWithPrompt(BuildContext context, String prompt);

  /// Màn nhập thông tin chuyến mới (RD-31).
  Future<void> openCreateTrip(BuildContext context);

  /// La Cà (RD-28) của một chuyến đã có lịch, mở từ RD-03 (TASK-209). [destinationName] là điểm đến đầu, [tripName] là
  /// tên ghép các điểm đến; `null` khi máy chủ không trả tên.
  Future<void> openTripAssistant(BuildContext context, String tripId, {String? destinationName, String? tripName});

  /// RD-31 điền sẵn thông tin La Cà đã gom; người dùng tự bấm tạo (TASK-210).
  Future<void> openPlannedTrip(BuildContext context, PlannedTrip plan);

  /// RD-31 điền sẵn phần đã có ở cuộc hỏi chung, phần thiếu để trống (TASK-211).
  Future<void> openPartialTrip(BuildContext context, PartialTrip trip);

  /// Màn chưa dựng thì mở màn chờ: RD-03, RD-15, RD-56, RD-19, RD-25, RD-42; RD-04 chỉ ở bản prod.
  Future<void> openPlace(BuildContext context, {required String placeId, required String name});
  Future<void> openExploreMap(BuildContext context);
  Future<void> openSearch(BuildContext context);
  Future<void> openChat(BuildContext context, String accountId);

  /// Danh sách trò chuyện (RD-03); bản prod mở màn chờ.
  Future<void> openChats(BuildContext context);

  /// Tìm bạn bè theo tên hoặc tên người dùng (RD-03o).
  Future<void> openFindPerson(BuildContext context);

  /// Trợ lý La Cà hỏi chung (RD-28).
  Future<void> openAssistant(BuildContext context);
  Future<void> openTripVideo(BuildContext context, String sharedTripId);
  Future<void> openTripMap(BuildContext context, String sharedTripId);

  /// Bài check-in RD-09 khi chỉ có mã bài.
  Future<void> openCheckin(BuildContext context, String postId);

  /// Màn sửa bài check-in của mình (RD-50p).
  Future<void> openCheckinEditor(BuildContext context, CheckinPost post);

  /// Tấm "Ai xem được bài này?" của bài check-in của mình; chọn mức khác thì lưu ngay. Xong khi đã lưu.
  Future<void> changeCheckinAudience(BuildContext context, CheckinPost post);

  /// Chọn chuyến rồi gắn bài check-in của mình vào.
  Future<void> attachCheckinTrip(BuildContext context, CheckinPost post);

  /// Hỏi lại rồi gỡ bài check-in của mình khỏi chuyến đang gắn.
  Future<void> detachCheckinTrip(BuildContext context, CheckinPost post);

  /// Hỏi lại rồi xoá bài check-in của mình. `true` khi đã xoá.
  Future<bool> deleteCheckin(BuildContext context, CheckinPost post);
  Future<void> openTour(BuildContext context, String tourId);
  Future<void> openEvent(BuildContext context, String eventId);

  /// Đóng góp địa điểm RD-42.
  Future<void> openContribution(BuildContext context);
}
