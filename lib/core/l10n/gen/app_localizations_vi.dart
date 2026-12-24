// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get navHome => 'Trang chủ';

  @override
  String get navExplore => 'Khám phá';

  @override
  String get navNew => 'Tạo mới';

  @override
  String get navSocial => 'Cộng đồng';

  @override
  String get navMe => 'Tài khoản';

  @override
  String get notBuilt => 'Màn này chưa được xây dựng';

  @override
  String get stateLoading => 'Đang tải';

  @override
  String get stateLoadingLong => 'Đang tải, vui lòng chờ…';

  @override
  String get stateEmptyDefault => 'Chưa có gì ở đây';

  @override
  String get stateErrorMessage => 'Đã có lỗi xảy ra. Vui lòng thử lại.';

  @override
  String stateErrorReference(String correlationId) {
    return 'Mã tham chiếu: $correlationId';
  }

  @override
  String get stateOfflineMessage =>
      'Không có kết nối mạng. Kiểm tra kết nối rồi thử lại.';

  @override
  String get stateRetry => 'Thử lại';

  @override
  String get authLegalOpenFailed =>
      'Không mở được tài liệu. Bạn có thể mở đường dẫn bằng trình duyệt.';

  @override
  String get authCopyLegalLink => 'Sao chép đường dẫn';

  @override
  String get tripsTitle => 'Chuyến đi của tôi';

  @override
  String get tripsGoing => 'Đang đi';

  @override
  String get tripsNext => 'Sắp đi';

  @override
  String get tripsPast => 'Đã đi';

  @override
  String get tripsGroupUnknown => 'chưa xác định';

  @override
  String get tripsEmpty => 'Bạn chưa có chuyến đi nào';

  @override
  String get tripsEmptyHint => 'Kể nơi bạn muốn đến, AI sẽ lên lịch.';

  @override
  String get tripsPlanWithAi => 'Lên lịch với AI';

  @override
  String get tripsFillManually => 'Tự điền thông tin';

  @override
  String get tripsNewFab => 'Lên lịch chuyến mới';

  @override
  String get tripsOptions => 'Tuỳ chọn';

  @override
  String get tripsDeleteAction => 'Xoá chuyến đi';

  @override
  String get tripsLeaveAction => 'Rời chuyến đi';

  @override
  String get tripsLeavePlaceholder =>
      'Rời chuyến sẽ làm ở màn Đi cùng nhau (RD-13)';

  @override
  String get tripsTellAi => 'Kể cho AI';

  @override
  String get tripsTellAiSubtitle => 'Kể một câu, AI gợi ý lịch';

  @override
  String get tripsJoinByCode => 'Nhập mã tham gia';

  @override
  String get tripsJoinByCodeSubtitle => 'Sẽ làm ở màn Đi cùng nhau (RD-13)';

  @override
  String tripsPendingTitle(String name) {
    return 'Chuyến của $name';
  }

  @override
  String tripsPendingSubtitle(String name) {
    return 'Chờ $name đồng ý';
  }

  @override
  String tripsDayOf(int day, int total) {
    return 'Ngày $day/$total';
  }

  @override
  String tripsNextActivity(String time, String place) {
    return '$time $place';
  }

  @override
  String get tripsNoActivitiesToday => 'Hôm nay không còn hoạt động';

  @override
  String get tripsStatusNone => 'Chưa có lịch trình';

  @override
  String get tripsStatusPlanning => 'AI đang lên lịch trình';

  @override
  String get tripsStatusOptionsReady => 'Có 3 phương án, chọn một';

  @override
  String get tripsStatusFailed => 'Chưa lên được lịch trình';

  @override
  String get tripsStatusMismatch => 'Lịch trình chưa khớp';

  @override
  String get tripsDayLabel => 'Ngày';

  @override
  String get notDetermined => 'chưa xác định';

  @override
  String tripsDeleteDialogTitle(String name) {
    return 'Xoá chuyến $name?';
  }

  @override
  String get tripsDeleteDialogMessage =>
      'Chuyến đi, lịch trình và các phương án chờ chọn của chuyến đi này sẽ bị xoá và không khôi phục được.';

  @override
  String tripsDeleteCounts(
    int activities,
    int expenses,
    int memories,
    int notes,
    int polls,
  ) {
    return 'Sẽ xoá: $activities hoạt động, $expenses khoản chi, $memories kỷ niệm, $notes ghi chú, $polls bình chọn.';
  }

  @override
  String tripsDeleteGroupWarning(int count) {
    return 'Cả nhóm $count người khác cũng sẽ mất chuyến đi này.';
  }

  @override
  String get tripsDeletePlanningWarning =>
      'Lượt AI đang lên lịch trình sẽ bị dừng và lượt đó được trả lại.';

  @override
  String get tripsCancel => 'Huỷ';

  @override
  String get tripsDeleteConfirm => 'Xoá';

  @override
  String get tripsDeletedToast => 'Đã xoá chuyến đi.';

  @override
  String get tripNotFound => 'Không tìm thấy chuyến đi.';

  @override
  String get tripNotOwner => 'Chỉ chủ chuyến mới sửa được thông tin chuyến đi.';

  @override
  String get tripsManage => 'Quản lý chuyến đi';

  @override
  String authVerificationResentTo(String email) {
    return 'Đã gửi lại email xác minh tới $email.';
  }

  @override
  String get authEmailAlreadyVerified => 'Email đã được xác minh.';

  @override
  String get authEmailSendFailed => 'Chưa gửi được email, vui lòng thử lại.';

  @override
  String get commonRateLimited =>
      'Bạn thao tác quá nhanh, vui lòng thử lại sau.';

  @override
  String get commonServiceUnavailable =>
      'Dịch vụ tạm thời gián đoạn, vui lòng thử lại.';

  @override
  String get commonIdempotencyInProgress =>
      'Yêu cầu trước đang được xử lý, vui lòng chờ.';

  @override
  String get itineraryEditUnsupported =>
      'Chưa sửa được lịch trình trên máy chủ. Tính năng sẽ có ở bản sau.';

  @override
  String get itineraryAskLaCa => 'Nhờ La Cà sửa lịch trình';

  @override
  String get itineraryTripOptions => 'Tuỳ chọn chuyến đi';

  @override
  String get itineraryMenuEstimate => 'Chi phí ước tính';

  @override
  String get itineraryMenuShare => 'Chia sẻ chuyến đi';

  @override
  String get itineraryMenuMembers => 'Thành viên';

  @override
  String get itineraryMenuManage => 'Quản lý chuyến đi';

  @override
  String get itineraryMapRoute => 'Xem đường đi trên bản đồ';

  @override
  String get itineraryAddDescription => 'Thêm mô tả';

  @override
  String get itineraryDescriptionUnsupported =>
      'Chưa thêm được mô tả. Tính năng sẽ có ở bản sau.';

  @override
  String itineraryDayOptions(String day) {
    return 'Tuỳ chọn $day';
  }

  @override
  String itineraryAddToDay(int n) {
    return 'Thêm vào ngày $n';
  }

  @override
  String get addMenuAttraction => 'Địa điểm tham quan';

  @override
  String get addMenuTour => 'Tìm tour';

  @override
  String get addMenuLodging => 'Khách sạn, nơi lưu trú';

  @override
  String get addMenuDining => 'Nhà hàng';

  @override
  String get placeCategoryAttraction => 'Địa điểm';

  @override
  String get placeCategoryDining => 'Quán ăn';

  @override
  String get placeCategoryLodging => 'Chỗ ở';

  @override
  String get placeCategoryTour => 'Tour';

  @override
  String placeSheetTitle(String category, String destination) {
    return '$category tại $destination';
  }

  @override
  String get placeSheetClose => 'Đóng';

  @override
  String get placeSearchHint => 'Nhập tên địa điểm';

  @override
  String get placeSearchClear => 'Xoá chữ đang tìm';

  @override
  String get placeChipAttraction => 'Tham quan';

  @override
  String get placeChipDining => 'Ăn uống';

  @override
  String get placeChipLodging => 'Chỗ ở';

  @override
  String get placeChipTour => 'Tour';

  @override
  String get placeSuggestedAttraction => 'Nơi gợi ý';

  @override
  String get placeSuggestedDining => 'Quán ăn gợi ý';

  @override
  String get placeSuggestedLodging => 'Chỗ ở gợi ý';

  @override
  String get placeSuggestedTour => 'Tour gợi ý';

  @override
  String get placeRecent => 'Tìm gần đây';

  @override
  String get placeRecentClear => 'Xoá hết';

  @override
  String get placeSearchTooShort => 'Nhập ít nhất 2 ký tự để tìm.';

  @override
  String placeNoData(String destination) {
    return 'Chưa có dữ liệu của $destination.';
  }

  @override
  String placeNotFound(String destination) {
    return 'Không tìm thấy địa điểm phù hợp trong dữ liệu của $destination.';
  }

  @override
  String get placeThisDestination => 'điểm đến này';

  @override
  String placeOpens(String hours) {
    return 'Mở cửa $hours';
  }

  @override
  String get placeNoOpeningHours => 'Chưa có giờ mở cửa';

  @override
  String placeClosedOnDay(int n) {
    return 'Đóng cửa ngày $n';
  }

  @override
  String placePerNight(String price) {
    return '$price một đêm';
  }

  @override
  String get placeNoDuration => 'Chưa có thời lượng';

  @override
  String placeAlreadyInDay(int n) {
    return 'Đã có trong ngày $n';
  }

  @override
  String get placePin => 'Ghim vị trí';

  @override
  String get placeManual => 'Nhập thủ công';

  @override
  String get placeLodgingUnsupported =>
      'Chưa đổi được chỗ ở. Tính năng sẽ có ở bản sau.';

  @override
  String get placePinUnsupported =>
      'Chưa ghim vị trí được. Tính năng sẽ có ở bản sau.';

  @override
  String get placeManualUnsupported =>
      'Chưa nhập thủ công được. Tính năng sẽ có ở bản sau.';

  @override
  String get scheduleTitle => 'Thêm vào chuyến đi';

  @override
  String get scheduleTrip => 'Chuyến đi';

  @override
  String get scheduleChooseDay => 'Chọn ngày';

  @override
  String get scheduleStartTime => 'Giờ bắt đầu';

  @override
  String get scheduleEarlier => 'Lùi 15 phút';

  @override
  String get scheduleLater => 'Tiến 15 phút';

  @override
  String get scheduleStayLength => 'Ở lại bao lâu?';

  @override
  String get scheduleMissingDuration =>
      'Chưa có thời lượng tham quan, bạn chọn giúp nhé.';

  @override
  String get scheduleMissingHours =>
      'Chưa có giờ mở cửa — hãy kiểm tra trước khi đi';

  @override
  String itineraryAdded(String day) {
    return 'Đã thêm vào $day';
  }

  @override
  String itineraryAddedEarlier(String name, String day, String time) {
    return '$name đã được thêm vào $day lúc $time.';
  }

  @override
  String itineraryAddUnclear(String name) {
    return 'Chưa rõ $name đã được thêm hay chưa.';
  }

  @override
  String get communityLike => 'Thích';

  @override
  String get communitySave => 'Lưu';

  @override
  String get communitySend => 'Gửi cho bạn bè';

  @override
  String get communityOptions => 'Tuỳ chọn';

  @override
  String get communityFollow => 'Theo dõi';

  @override
  String get communityFollowing => 'Đang theo dõi';

  @override
  String get communityUndo => 'Hoàn tác';

  @override
  String get communityHidePost => 'Ẩn bài này';

  @override
  String get communityPostHidden => 'Đã ẩn bài này';

  @override
  String get communityReport => 'Báo cáo';

  @override
  String get communityReportSent => 'Đã gửi báo cáo';

  @override
  String get communityReportPostTitle => 'Báo cáo bài này?';

  @override
  String get communityActionFailed => 'Chưa làm được. Bạn thử lại nhé.';

  @override
  String get communityUnsupported => 'Tính năng này sẽ có ở bản sau.';

  @override
  String communityHideAuthor(String name) {
    return 'Ẩn bài của $name';
  }

  @override
  String communityAuthorHidden(String name) {
    return 'Đã ẩn mọi bài của $name';
  }

  @override
  String communityReportPostBody(String name) {
    return 'Bài của $name sẽ được gửi đi kiểm duyệt. Người đăng không biết ai báo cáo.';
  }

  @override
  String get exploreTitle => 'Khám phá';

  @override
  String get postTitle => 'Bình luận';

  @override
  String get postClose => 'Đóng';

  @override
  String get postBack => 'Quay lại';

  @override
  String get postLikeLabel => 'Thích bài';

  @override
  String get postReportLabel => 'Báo cáo bài';

  @override
  String postCommentsButton(int count) {
    return 'Bình luận, $count';
  }

  @override
  String postPhotoLabel(String place) {
    return 'Ảnh chụp tại $place';
  }

  @override
  String get postAddressUnknown => 'Địa chỉ: chưa xác định';

  @override
  String postDistance(String km) {
    return '$km km';
  }

  @override
  String postRatingCount(String count) {
    return '($count)';
  }

  @override
  String postMarksLabel(String name) {
    return 'Điểm $name chấm';
  }

  @override
  String get postMarkFood => 'Đồ ăn';

  @override
  String get postMarkPrice => 'Giá cả';

  @override
  String get postMarkSpace => 'Không gian';

  @override
  String get postMarkService => 'Dịch vụ';

  @override
  String get postGone => 'Bài này không còn nữa';

  @override
  String get postAddToTrip => 'Thêm vào chuyến đi';

  @override
  String get postPickTripTitle => 'Thêm vào chuyến nào?';

  @override
  String get postTripHasPlace => 'Đã có nơi này';

  @override
  String get postNoTrips => 'Bạn chưa có chuyến nào sắp đi.';

  @override
  String get postPlanWithAi => 'Lên lịch với AI';

  @override
  String postPlaceAdded(String trip) {
    return 'Đã thêm vào chuyến $trip, phần Chưa xếp giờ';
  }

  @override
  String get postSendTitle => 'Gửi cho ai?';

  @override
  String postSendGroup(int count) {
    return 'Nhóm $count người';
  }

  @override
  String get postSendFriend => 'Bạn bè';

  @override
  String get postSendEmpty => 'Chưa có ai để gửi.';

  @override
  String get postCopyLink => 'Chép link';

  @override
  String get postSendOther => 'Gửi cách khác';

  @override
  String get postSend => 'Gửi';

  @override
  String postSendMany(int count) {
    return 'Gửi $count nơi';
  }

  @override
  String postSentOne(String name) {
    return 'Đã gửi cho $name';
  }

  @override
  String postSentMany(int count) {
    return 'Đã gửi tới $count nơi';
  }

  @override
  String commentCountTitle(int count) {
    return '$count bình luận';
  }

  @override
  String get commentEmptyTitle => 'Chưa có bình luận nào';

  @override
  String get commentEmptyLine => 'Chưa có bình luận nào.';

  @override
  String get commentReply => 'Trả lời';

  @override
  String get commentDelete => 'Xoá';

  @override
  String get commentDeleted => 'Đã xoá bình luận';

  @override
  String commentLikeLabel(String name) {
    return 'Thích bình luận của $name';
  }

  @override
  String get commentHint => 'Viết bình luận';

  @override
  String get commentSend => 'Gửi';

  @override
  String commentReplyingTo(String name) {
    return 'Trả lời $name';
  }

  @override
  String get commentReplyingToMine => 'Trả lời bình luận của bạn';

  @override
  String get commentStopReply => 'Thôi trả lời';

  @override
  String get commentJustNow => 'Vừa xong';

  @override
  String commentDate(int day, int month) {
    return '$day thg $month';
  }

  @override
  String commentDateTime(String time, String date) {
    return '$time, $date';
  }

  @override
  String get commentReportTitle => 'Báo cáo bình luận này?';

  @override
  String get commentReportBody =>
      'Bình luận sẽ được gửi đi kiểm duyệt và ẩn khỏi máy bạn. Người viết không biết ai báo cáo.';

  @override
  String get personTitle => 'Trang cá nhân';

  @override
  String get sharedTripTitle => 'Chuyến được chia sẻ';
}
