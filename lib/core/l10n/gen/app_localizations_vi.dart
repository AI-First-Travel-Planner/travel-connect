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
  String get quickCheckIn => 'Check-in';

  @override
  String get quickAddExpense => 'Thêm chi tiêu';

  @override
  String get quickJoinTrip => 'Tham gia chuyến đi';

  @override
  String get quickCreateTrip => 'Tạo lịch trình';

  @override
  String get quickClose => 'Đóng';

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
  String get tripsTellAi => 'Kể cho AI';

  @override
  String get tripsTellAiSubtitle => 'Kể một câu, AI gợi ý lịch';

  @override
  String get tripsJoinByCode => 'Nhập mã hoặc dán link';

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
  String get tripsShare => 'Chia sẻ chuyến đi';

  @override
  String get tripManageInfo => 'Điểm đến và ngày đi';

  @override
  String get tripManageRetell => 'Kể lại chuyến đi';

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
  String get tripSpendEmpty => 'Chưa có chi tiêu nào';

  @override
  String get tripSpendEmptyHint => 'Thêm khoản chi đầu tiên nhé.';

  @override
  String get tripMemoryEmpty => 'Chưa có kỷ niệm nào';

  @override
  String get tripMemoryEmptyHint =>
      'Ảnh từ bài check-in gắn với chuyến đi này sẽ nằm ở đây.';

  @override
  String get tripMemoryMore => 'Xem thêm ảnh';

  @override
  String get tripMemoryOpenPost => 'Xem bài check-in';

  @override
  String tripMemoryPhoto(String place, String date) {
    return 'Ảnh, $place, $date';
  }

  @override
  String get tripNotesEmpty => 'Chưa có ghi chú nào';

  @override
  String get tripNotesEmptyHint => 'Điều cần nhớ và việc cần làm sẽ nằm ở đây.';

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
  String get addMenuExpense => 'Chi tiêu';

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
  String get unscheduledTitle => 'Chưa xếp giờ';

  @override
  String get unscheduledHint => 'Chọn ngày và giờ để đưa vào lịch';

  @override
  String get unscheduledAction => 'Đưa vào lịch';

  @override
  String unscheduledActionFor(String name) {
    return 'Đưa $name vào lịch';
  }

  @override
  String unscheduledRemoveTitle(String name) {
    return 'Xoá $name khỏi Chưa xếp giờ?';
  }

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
  String get placeLodgingNotChangeable => 'Điểm đến này chưa đổi được chỗ ở.';

  @override
  String get placePinUnsupported =>
      'Chưa ghim vị trí được. Tính năng sẽ có ở bản sau.';

  @override
  String get manualBack => 'Quay lại tìm kiếm';

  @override
  String get manualNameLabel => 'Tên hoạt động';

  @override
  String get manualNameHint => 'Nhập tên hoạt động';

  @override
  String get manualChipWalk => 'Đi dạo';

  @override
  String get manualChipShop => 'Mua sắm';

  @override
  String get manualChipFriends => 'Gặp bạn bè';

  @override
  String get manualChooseTime => 'Chọn ngày và giờ';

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
  String costPeopleDays(int people, int days) {
    return '$people người, $days ngày';
  }

  @override
  String get costIncomplete => 'Ước tính chưa đủ';

  @override
  String get costNoIntercity => 'Chưa gồm chi phí di chuyển liên tỉnh';

  @override
  String get costWithinBudget => 'Trong ngân sách';

  @override
  String get costKnownPartWithinBudget => 'Phần đã tính nằm trong ngân sách';

  @override
  String costRemaining(String amount) {
    return 'Còn $amount';
  }

  @override
  String costOverBudget(String amount) {
    return 'Vượt ngân sách $amount';
  }

  @override
  String costBudget(String amount) {
    return 'Ngân sách $amount';
  }

  @override
  String get costEditBudget => 'Sửa ngân sách';

  @override
  String get costAssumedOneTraveler => 'Tạm tính 1 người';

  @override
  String get costEnterTravelers => 'Nhập số người để tính đúng hơn';

  @override
  String get costGroupTransport => 'Di chuyển';

  @override
  String get costGroupLodging => 'Lưu trú';

  @override
  String get costGroupDining => 'Ăn uống';

  @override
  String get costGroupTickets => 'Vé tham quan';

  @override
  String get costGroupParking => 'Gửi xe';

  @override
  String get costGroupContingency => 'Dự phòng';

  @override
  String get costNotIncluded => 'chưa gồm';

  @override
  String get costPartial => 'Có khoản chưa gồm';

  @override
  String get costBasedOnTopChoice => 'Tính theo lựa chọn dùng để tính chi phí';

  @override
  String get costTransportNote => 'Chưa tính đường từ nhà tới điểm đến và về.';

  @override
  String get costContingencyNote =>
      '10% các khoản đã biết, làm tròn lên 1.000 đ.';

  @override
  String costSource(String name) {
    return 'Nguồn: $name';
  }

  @override
  String costSourceUpdated(String name, String date) {
    return 'Nguồn: $name, cập nhật $date';
  }

  @override
  String get costStale => 'Chi phí có thể đã cũ.';

  @override
  String get costUndetermined => 'Chi phí ước tính: chưa xác định';

  @override
  String get costFootnote => 'Chi phí ước tính, không phải giá đặt dịch vụ.';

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
  String get communityReportImpersonation => 'Giả làm người khác';

  @override
  String get communityReportOffensive => 'Nội dung xúc phạm hoặc phản cảm';

  @override
  String get communityReportSpam => 'Quảng cáo, làm phiền';

  @override
  String get communityReportWrongPlace => 'Thông tin sai về địa điểm';

  @override
  String get communityClose => 'Đóng';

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
  String get exploreTabNearby => 'Gần bạn';

  @override
  String exploreTripCity(String city) {
    return 'Đang xem bài ở $city theo chuyến đang đi.';
  }

  @override
  String get exploreLocationEnable => 'Bật vị trí';

  @override
  String get exploreLocationEmpty =>
      'Bật vị trí để xem bài quanh bạn. Khi có chuyến đang đi, tab này hiện bài ở thành phố của chuyến.';

  @override
  String get exploreLocationTitle => 'Dùng vị trí để xem bài quanh bạn';

  @override
  String get exploreLocationBody =>
      'App đọc vị trí gần đúng một lần khi bạn mở tab này, không lưu lại. Bạn tắt được ở Quyền riêng tư.';

  @override
  String get exploreLocationContinue => 'Tiếp tục';

  @override
  String get exploreLocationLater => 'Để sau';

  @override
  String get exploreTabForYou => 'Dành cho bạn';

  @override
  String get exploreTabFollowing => 'Bạn bè';

  @override
  String get exploreMap => 'Bản đồ';

  @override
  String get exploreSearch => 'Tìm';

  @override
  String get exploreEmptyTitle => 'Hết bài để xem';

  @override
  String exploreEmptyNearby(String city) {
    return 'Không còn bài nào quanh $city.';
  }

  @override
  String get exploreEmptyForYou =>
      'Check-in và chuyến đi công khai của mọi người sẽ hiện ở đây.';

  @override
  String get exploreEmptyFollowingTitle => 'Bạn bè chưa có bài nào';

  @override
  String get exploreEmptyFollowingBody =>
      'Những người bạn theo dõi chưa chia sẻ check-in hay lịch trình công khai. Theo dõi thêm người để tab này có nội dung.';

  @override
  String get exploreEnd => 'Bạn đã xem hết bài';

  @override
  String get exploreMoreFailed => 'Chưa tải được thêm bài.';

  @override
  String postCardWhenAt(String time, String date) {
    return '$time, $date';
  }

  @override
  String postCardSharedTrip(String date) {
    return 'Chia sẻ chuyến đi · $date';
  }

  @override
  String postCardOptions(String name) {
    return 'Tuỳ chọn bài của $name';
  }

  @override
  String postCardOpenPhoto(int index, String name) {
    return 'Mở ảnh $index của $name';
  }

  @override
  String postCardDistance(String distance) {
    return '$distance km';
  }

  @override
  String postCardDays(int count) {
    return '$count ngày';
  }

  @override
  String postCardStops(int count) {
    return '$count điểm dừng';
  }

  @override
  String postCardPeople(int count) {
    return '$count người';
  }

  @override
  String get postCardLocation => 'Vị trí của bài';

  @override
  String get postCardVerified => 'Đã xác thực vị trí';

  @override
  String get postCardUnverified => 'Chưa xác thực vị trí';

  @override
  String get postCardComments => 'Bình luận';

  @override
  String get postCardTranslate => 'Dịch sang tiếng Việt';

  @override
  String postCardTranslatedFrom(String language) {
    return 'Đã dịch từ $language';
  }

  @override
  String get postCardShowOriginal => 'Xem bản gốc';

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
  String postVisitedOn(String date) {
    return 'Đi ngày $date';
  }

  @override
  String postSpent(String amount) {
    return 'Đã chi $amount';
  }

  @override
  String get postAudiencePublic => 'Công khai';

  @override
  String get postAudienceFollowers => 'Bạn bè';

  @override
  String get postAudiencePrivate => 'Chỉ mình tôi';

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
  String get postSendEmpty => 'Chưa có ai để gửi.';

  @override
  String get postSend => 'Gửi';

  @override
  String postSentOne(String name) {
    return 'Đã gửi cho $name';
  }

  @override
  String postSendCount(int count) {
    return 'Gửi cho $count người';
  }

  @override
  String get postSendSave => 'Lưu và gửi';

  @override
  String postSendSaveCount(int count) {
    return 'Lưu và gửi cho $count người';
  }

  @override
  String get postSendSaveNote =>
      'Cần lưu nơi này trước khi gửi. Nơi này sẽ nằm trong Đã lưu của bạn.';

  @override
  String get postSendMessage => 'Thêm lời nhắn';

  @override
  String postSendLimit(int count) {
    return 'Mỗi lần gửi được tối đa $count người.';
  }

  @override
  String postSentCount(int count) {
    return 'Đã gửi cho $count người';
  }

  @override
  String get postSentRow => 'Đã gửi';

  @override
  String get postNotSentRow => 'Chưa gửi được';

  @override
  String postNotSent(String names) {
    return 'Chưa gửi được cho $names.';
  }

  @override
  String postSentSome(int count, String names) {
    return 'Đã gửi cho $count người. Chưa gửi được cho $names.';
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
  String get personBack => 'Quay lại';

  @override
  String get personFollowsYou => 'Đang theo dõi bạn';

  @override
  String get personFollowerUnit => 'người theo dõi';

  @override
  String get personLikeUnit => 'lượt thích';

  @override
  String get personPrivate => 'Tài khoản riêng tư';

  @override
  String get personMessage => 'Nhắn tin';

  @override
  String get personTogetherNow => 'Đi cùng bạn';

  @override
  String get personTogetherPast => 'Từng đi cùng bạn';

  @override
  String personTogetherOne(String city) {
    return 'Chuyến $city';
  }

  @override
  String personTogetherMany(int count, String city) {
    return '$count chuyến, gần nhất là $city';
  }

  @override
  String personVisited(int count) {
    return 'Đã tới $count thành phố';
  }

  @override
  String personMapTitle(String name, int count) {
    return '$name · $count thành phố';
  }

  @override
  String get personTabAll => 'Tất cả';

  @override
  String personTabCheckins(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Check-in $count',
      zero: 'Check-in',
    );
    return '$_temp0';
  }

  @override
  String personTabTrips(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Chuyến đi $count',
      zero: 'Chuyến đi',
    );
    return '$_temp0';
  }

  @override
  String get personEmptyTitle => 'Chưa có bài công khai';

  @override
  String personEmptyFollow(String name) {
    return 'Theo dõi để thấy bài mới của $name.';
  }

  @override
  String personEmptyFollowing(String name) {
    return 'Khi $name đăng bài, bạn sẽ thấy ở tab Bạn bè.';
  }

  @override
  String personNoCheckins(String name) {
    return '$name chưa chia sẻ check-in nào.';
  }

  @override
  String personNoTrips(String name) {
    return '$name chưa chia sẻ chuyến đi nào.';
  }

  @override
  String get personNotFound => 'Không tìm thấy người này';

  @override
  String get findPersonTitle => 'Tìm bạn bè';

  @override
  String get findPersonGuide =>
      'Gõ tên hoặc tên người dùng của bạn mình, như hoai_an. Tài khoản riêng tư thì phải gõ đủ tên người dùng.';

  @override
  String get findPersonField => 'Tên hoặc tên người dùng';

  @override
  String get findPersonTooShort => 'Cần ít nhất 2 ký tự';

  @override
  String get findPersonNotFoundBody =>
      'Kiểm tra lại tên người dùng rồi tìm lại.';

  @override
  String personSharedKind(String date) {
    return 'Chia sẻ chuyến đi · $date';
  }

  @override
  String get personTripDays => 'Ngày';

  @override
  String get personTripStops => 'Điểm dừng';

  @override
  String get personTripPeople => 'Người';

  @override
  String get personMenuInvite => 'Mời vào chuyến đi';

  @override
  String personMenuShow(String name) {
    return 'Hiện lại bài của $name';
  }

  @override
  String personMenuBlock(String name) {
    return 'Chặn $name';
  }

  @override
  String personHidden(String name) {
    return 'Đã ẩn bài của $name khỏi bảng tin';
  }

  @override
  String personShown(String name) {
    return 'Bài của $name sẽ hiện lại ở bảng tin';
  }

  @override
  String personInviteTitle(String name) {
    return 'Mời $name đi cùng';
  }

  @override
  String get personInviteSubtitle =>
      'Đồng ý rồi mới xem và sửa được lịch trình';

  @override
  String get personInviteJoined => 'Đã tham gia';

  @override
  String get personInvitePending => 'Đã mời, đang chờ trả lời';

  @override
  String get personInviteEmpty => 'Bạn chưa có chuyến nào sắp đi.';

  @override
  String get personInvitePlan => 'Lên lịch với AI';

  @override
  String personInvited(String name, String city) {
    return 'Đã mời $name vào chuyến $city';
  }

  @override
  String personBlockTitle(String name) {
    return 'Chặn $name?';
  }

  @override
  String personBlockBody(String name) {
    return 'Hai bạn sẽ không thấy trang, bài và không nhắn tin cho nhau. $name không được báo.';
  }

  @override
  String get personBlockKeepTrips => 'Chuyến đang đi chung vẫn giữ nguyên.';

  @override
  String get personBlockConfirm => 'Chặn';

  @override
  String personBlocked(String name) {
    return 'Đã chặn $name';
  }

  @override
  String personBlockedTitle(String name) {
    return 'Bạn đã chặn $name';
  }

  @override
  String get personBlockedBody => 'Hai bạn không thấy bài của nhau.';

  @override
  String get personUnblock => 'Bỏ chặn';

  @override
  String personUnblocked(String name) {
    return 'Đã bỏ chặn $name';
  }

  @override
  String personReportTitle(String name) {
    return 'Báo cáo $name';
  }

  @override
  String get personReportSubtitle => 'Người này không biết ai báo cáo';

  @override
  String get sharedTripTitle => 'Chuyến được chia sẻ';

  @override
  String get sharedTripBack => 'Quay lại';

  @override
  String get sharedTripShare => 'Chia sẻ';

  @override
  String get sharedTripHide => 'Ẩn chuyến này';

  @override
  String get sharedTripHidden => 'Đã ẩn chuyến này';

  @override
  String get sharedTripDays => 'Ngày';

  @override
  String get sharedTripStops => 'Điểm dừng';

  @override
  String get sharedTripPeople => 'Người';

  @override
  String sharedTripDateRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String sharedTripEstimate(String amount) {
    return 'Ước tính $amount';
  }

  @override
  String get sharedTripYou => 'Bạn';

  @override
  String sharedTripCommentsCount(int count) {
    return 'Bình luận, $count';
  }

  @override
  String sharedTripUses(int count) {
    return '$count lượt dùng';
  }

  @override
  String sharedTripViews(int count) {
    return '$count lượt xem';
  }

  @override
  String get sharedTripTranslate => 'Dịch sang tiếng Việt';

  @override
  String get sharedTripOriginal => 'Xem bản gốc';

  @override
  String get sharedTripVideo => 'Video';

  @override
  String get sharedTripMap => 'Bản đồ';

  @override
  String get sharedTripUse => 'Dùng lịch này';

  @override
  String get sharedTripOpenItinerary => 'Mở lịch trình';

  @override
  String sharedTripStopKinds(int count) {
    return '$count điểm dừng theo loại';
  }

  @override
  String sharedTripStopType(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'dining': 'Ăn uống',
      'lodging': 'Chỗ ở',
      'beach': 'Bãi biển',
      'attraction': 'Điểm đến',
      'shopping': 'Mua sắm',
      'spiritual': 'Tâm linh',
      'nature': 'Thiên nhiên',
      'entertainment': 'Giải trí',
      'other': 'Khác',
    });
    return '$_temp0';
  }

  @override
  String get sharedTripStory => 'Câu chuyện';

  @override
  String get sharedTripBrief => 'Lịch trình gọn';

  @override
  String sharedTripDayTitle(int day) {
    return 'Ngày $day';
  }

  @override
  String get sharedTripStamp => 'NGÀY';

  @override
  String sharedTripWeekday(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      '1': 'Thứ hai',
      '2': 'Thứ ba',
      '3': 'Thứ tư',
      '4': 'Thứ năm',
      '5': 'Thứ sáu',
      '6': 'Thứ bảy',
      'other': 'Chủ nhật',
    });
    return '$_temp0';
  }

  @override
  String sharedTripDayDate(String weekday, String date) {
    return '$weekday, $date';
  }

  @override
  String sharedTripDaySummary(int count, String from, String to) {
    return '$count điểm dừng, $from – $to';
  }

  @override
  String get sharedTripDayEmpty => 'Chưa có hoạt động';

  @override
  String sharedTripLodging(String name) {
    return 'Nghỉ đêm: $name';
  }

  @override
  String get sharedTripComments => 'Bình luận';

  @override
  String get sharedTripNoItinerary => 'Chuyến này không còn lịch trình.';

  @override
  String get sharedTripCostIncomplete => 'Ước tính chưa đủ';

  @override
  String get sharedTripDateRequired => 'Chọn ngày đi.';

  @override
  String get sharedTripBudgetRequired => 'Nhập ngân sách cả chuyến.';

  @override
  String get sharedTripGone => 'Chuyến này không còn được chia sẻ';

  @override
  String get sharedTripLinkGoneDetail =>
      'Chuyến này đã đổi link hoặc không còn chia sẻ. Bạn xin người gửi link mới nhé.';

  @override
  String get sharedTripClose => 'Đóng';

  @override
  String get sharedTripCopy => 'Chép nguyên lịch';

  @override
  String get sharedTripCopyHint => 'Thành chuyến của bạn, sửa thoải mái';

  @override
  String get sharedTripOpenCopy => 'Mở chuyến đã chép';

  @override
  String get sharedTripOpenCopyHint => 'Bạn đã chép lịch này';

  @override
  String get sharedTripAdjustHint => 'Theo số ngày, số người và ngân sách';

  @override
  String get sharedTripStartDate => 'Ngày đi';

  @override
  String get sharedTripPickDate => 'Chọn ngày';

  @override
  String get sharedTripBudget => 'Ngân sách cả chuyến';

  @override
  String get sharedTripTravelers => 'Số người';

  @override
  String get sharedTripOptional => 'Không bắt buộc';

  @override
  String get sharedTripCopySubmit => 'Chép lịch này';

  @override
  String get sharedTripCopied => 'Đã chép vào Chuyến đi của tôi';

  @override
  String get adjustTripTitle => 'Nhờ AI chỉnh';

  @override
  String adjustTripFrom(String name) {
    return 'Lịch của $name';
  }

  @override
  String get adjustTripDaysQuestion => 'Mấy ngày?';

  @override
  String adjustTripDayCount(int count) {
    return '$count ngày';
  }

  @override
  String get adjustTripLessDays => 'Bớt một ngày';

  @override
  String get adjustTripMoreDays => 'Thêm một ngày';

  @override
  String get adjustTripCompanionsQuestion => 'Đi với ai?';

  @override
  String get adjustTripSolo => 'Một mình';

  @override
  String get adjustTripCouple => '2 người';

  @override
  String get adjustTripFriends => 'Nhóm bạn';

  @override
  String get adjustTripFamily => 'Cả nhà';

  @override
  String get adjustTripWishQuestion => 'Bạn muốn đổi gì?';

  @override
  String get adjustTripWishRelaxed => 'Thong thả hơn';

  @override
  String get adjustTripWishCheaper => 'Tiết kiệm hơn';

  @override
  String get adjustTripWishFood => 'Thêm món ngon';

  @override
  String get adjustTripWishLessTravel => 'Ít di chuyển';

  @override
  String get adjustTripNote => 'Hoặc kể thêm cho AI';

  @override
  String get adjustTripSubmit => 'Lên lịch với AI';

  @override
  String get itineraryMenuExport => 'Xuất lịch trình';

  @override
  String get exportTableTitle => 'Bảng lịch trình';

  @override
  String get exportTableHint =>
      'PDF như bảng tính: từng ngày, giờ, điểm dừng, chi phí. Để xem lại hoặc gửi cho bạn đồng hành.';

  @override
  String get exportIncludeCost => 'Gồm chi phí ước tính';

  @override
  String get exportIncludeCostHint => 'Tắt nếu chỉ cần ngày giờ và điểm dừng';

  @override
  String get exportPreviewLabel => 'Xem trước bảng lịch trình';

  @override
  String exportDocumentTitle(String name) {
    return 'Lịch trình $name';
  }

  @override
  String exportPeople(int count) {
    return '$count người';
  }

  @override
  String get exportColumnTime => 'Giờ';

  @override
  String get exportColumnStop => 'Điểm dừng';

  @override
  String get exportColumnCost => 'Chi phí ước tính';

  @override
  String exportDay(int index, String date) {
    return 'Ngày $index · $date';
  }

  @override
  String get exportFree => 'Miễn phí';

  @override
  String exportTotal(String amount) {
    return 'Tổng ước tính $amount';
  }

  @override
  String get exportSomePricesMissing =>
      'Một số điểm dừng chưa có giá chi tiết.';

  @override
  String exportContingency(String amount) {
    return 'Đã cộng $amount dự phòng.';
  }

  @override
  String get exportSend => 'Gửi';

  @override
  String get exportDownloadPdf => 'Tải PDF';

  @override
  String get exportCreatingPdf => 'Đang tạo PDF…';

  @override
  String exportSaved(String fileName) {
    return 'Đã lưu \"$fileName\".';
  }

  @override
  String get exportSendTitle => 'Gửi bảng lịch trình';

  @override
  String get exportOtherApp => 'Ứng dụng khác';

  @override
  String get exportOtherAppHint => 'Mở bảng chia sẻ của điện thoại';

  @override
  String get exportShareOpened => 'Đã mở bảng chia sẻ của điện thoại.';

  @override
  String get stayDiningTitle => 'Ăn uống trong ngày';

  @override
  String staySeeDining(int count) {
    return 'Xem $count quán gợi ý';
  }

  @override
  String get stayDiningSheet => 'Quán ăn gợi ý';

  @override
  String get stayLodgingSheet => 'Chỗ ở gợi ý';

  @override
  String get stayLodgingAllNights => 'Áp dụng cho mọi đêm ở điểm đến này.';

  @override
  String stayLodgingSwapped(String place) {
    return 'Đã đổi chỗ ở sang $place';
  }

  @override
  String get stayUsedForCost => 'Dùng để tính chi phí';

  @override
  String get stayLunch => 'Trưa';

  @override
  String get stayDinner => 'Tối';

  @override
  String get stayMealPlanned => 'dự kiến';

  @override
  String get stayCheckIn => 'Nhận phòng';

  @override
  String stayCheckInAt(String place) {
    return 'Nhận phòng · $place';
  }

  @override
  String get stayCheckInHint =>
      'Giờ nhận phòng thường từ 14:00, hỏi lại khách sạn';

  @override
  String get stayNight => 'Đêm';

  @override
  String get stayLodgingUnknown => 'Chỗ ở: chưa xác định';

  @override
  String stayPricePerPerson(String price) {
    return '$price/người';
  }

  @override
  String stayPricePerRoomNight(String price) {
    return '$price/phòng/đêm';
  }

  @override
  String get stayPriceFree => 'Miễn phí';

  @override
  String get stayPriceUnknown => 'Giá: chưa xác định';

  @override
  String get stayRatingLabel => 'Đánh giá';

  @override
  String get stayRatingUnknown => 'Đánh giá: chưa xác định';

  @override
  String stayDistance(String distance) {
    return 'Khoảng cách: $distance';
  }

  @override
  String get stayDistanceUnknown => 'Khoảng cách: chưa xác định';

  @override
  String get mapLoadFailed => 'Không tải được bản đồ.';

  @override
  String get mapSemanticsLabel => 'Bản đồ, kéo để di chuyển';

  @override
  String mapPinSemantics(String label, String title) {
    return 'Điểm $label, $title';
  }

  @override
  String get mapBack => 'Quay lại';

  @override
  String get mapFitAll => 'Thấy hết các nơi';

  @override
  String get mapTabAll => 'Tất cả';

  @override
  String mapSheetPosition(int k, int n) {
    return '$k/$n · Lịch trình';
  }

  @override
  String get mapPrevPlace => 'Nơi trước';

  @override
  String get mapNextPlace => 'Nơi sau';

  @override
  String mapStopDay(int n, String date) {
    return 'Ngày $n · $date';
  }

  @override
  String mapRatingWithCount(String rating, int count) {
    return '$rating ($count)';
  }

  @override
  String mapRatingOnly(String rating) {
    return '$rating';
  }

  @override
  String get mapRatingUnknown => 'Đánh giá: chưa xác định';

  @override
  String get mapTypeAttraction => 'Điểm đến';

  @override
  String get mapTypeDining => 'Ăn uống';

  @override
  String get mapTypeLodging => 'Chỗ ở';

  @override
  String get mapTypeUnknown => 'chưa xác định';

  @override
  String get mapUnlocatable => 'Không định vị được trên bản đồ';

  @override
  String mapPhotoSemantics(int index, int total, String name) {
    return 'Ảnh $index trong $total của $name';
  }

  @override
  String get mapPhotosLoading => 'Đang tải ảnh';

  @override
  String get mapOpenDetail => 'Xem chi tiết';

  @override
  String get mapDirections => 'Chỉ đường';

  @override
  String get mapDirectionsLater => 'Chỉ đường sẽ có ở bản sau.';

  @override
  String get mapDayEmpty => 'Ngày này chưa có hoạt động.';

  @override
  String get mapNoLocatable => 'Chưa có địa điểm nào định vị được trên bản đồ.';

  @override
  String get mapViewList => 'Xem dạng danh sách';

  @override
  String get mapItineraryNotFound => 'Chuyến đi chưa có lịch trình.';

  @override
  String get mapPlanOptionNoMap =>
      'Màn Bản đồ chuyến đi (RD-56) sẽ làm ở bước bản đồ.';

  @override
  String get mapNoMapForTrip => 'Chuyến này chưa có bản đồ.';

  @override
  String mapStopSemantics(int i, int n, String name) {
    return 'Nơi $i, ngày $n: $name';
  }

  @override
  String get mapSheetExpand => 'Xem danh sách chặng';

  @override
  String get mapSheetCollapse => 'Thu gọn';

  @override
  String get mapLegNoRoute => 'Không có dữ liệu tuyến đường';

  @override
  String get mapLegDurationUnknown => 'thời gian chưa xác định';

  @override
  String get mapLegZeroMinutes => '0 phút';

  @override
  String mapUnlocatableCount(int count) {
    return 'Không định vị được ($count)';
  }

  @override
  String mapUnlocatablePlace(int i, int n) {
    return 'Nơi thứ $i của ngày $n';
  }

  @override
  String get mapLegsEstimate => 'Thời gian và quãng đường là ước tính.';

  @override
  String mapLegsSource(String names) {
    return 'Nguồn: $names';
  }

  @override
  String get mapOsmCredit => '© OpenStreetMap contributors';

  @override
  String get placeDetailOpeningHours => 'Giờ mở cửa';

  @override
  String get placeDetailClosedToday => 'Hôm nay đóng cửa';

  @override
  String get placeDetailVisitDuration => 'Thời lượng tham quan';

  @override
  String get placeDetailNoDuration =>
      'Chưa có thời lượng — nằm trong Gợi ý chưa xếp giờ';

  @override
  String get placeDetailTypeEstimate => 'ước tính theo loại địa điểm';

  @override
  String get placeDetailDishes => 'Món';

  @override
  String get placeDetailTicket => 'Vé tham quan';

  @override
  String get placeDetailCostPerPerson => 'Chi phí mỗi người';

  @override
  String get placeDetailRoomPerNight => 'Phòng mỗi đêm';

  @override
  String get placeDetailFree => 'Miễn phí';

  @override
  String get placeDetailAddressUnknown => 'Địa chỉ: chưa xác định';

  @override
  String get placeDetailRatingUnknown => 'Đánh giá: Không có';

  @override
  String get placeDetailCostNoteNoDate => 'Chi phí là ước tính.';

  @override
  String get placeDetailMap => 'Bản đồ';

  @override
  String get placeDetailNoCoordinates => 'Không định vị được trên bản đồ.';

  @override
  String get placeDetailNearbyAttractions => 'Tham quan gần đây';

  @override
  String get placeDetailNearbyDining => 'Ăn uống gần đây';

  @override
  String placeDetailCostNote(String date) {
    return 'Chi phí là ước tính. Cập nhật $date.';
  }

  @override
  String placeDetailNearbySemantics(String name, String distance) {
    return '$name, cách $distance';
  }

  @override
  String get placeDetailPhone => 'Điện thoại';

  @override
  String get placeDetailPhoneCopy => 'Chép số điện thoại';

  @override
  String get placeDetailPhoneCopied => 'Đã chép số điện thoại';

  @override
  String placeDetailPhotoCredit(String author, String license) {
    return 'Ảnh: $author · $license';
  }

  @override
  String placeDetailPhotoCreditOwn(String author) {
    return 'Ảnh: $author';
  }

  @override
  String placeDetailPhotoSemantics(String name) {
    return 'Ảnh $name';
  }

  @override
  String placeDetailPhotoSemanticsOf(int index, int count, String name) {
    return 'Ảnh $index trên $count, $name';
  }

  @override
  String placeDetailPhotoCounter(int index, int count) {
    return '$index/$count';
  }

  @override
  String get placeDetailPhotoInfo => 'Thông tin ảnh';

  @override
  String get placeDetailPhotoAuthor => 'Tác giả';

  @override
  String get placeDetailPhotoLicense => 'Giấy phép';

  @override
  String get placeDetailPhotoSource => 'Xem ảnh gốc';

  @override
  String destinationPhotoInfo(String name) {
    return 'Thông tin ảnh $name';
  }

  @override
  String get placeDetailIntroductionSource => 'Xem nguồn bài viết';

  @override
  String get placeDetailProvider => 'Xem trên trang nhà cung cấp';

  @override
  String get placeDetailProviderNote =>
      'Ứng dụng không đặt chỗ hay thanh toán.';

  @override
  String get placeDetailDirections => 'Chỉ đường';

  @override
  String get placeDetailDirectionsGoogle => 'Chỉ đường bằng Google Maps';

  @override
  String get placeDetailLinkFailed => 'Không mở được trang này.';

  @override
  String placeDetailKind(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'lodging': 'Chỗ ở',
      'dining': 'Ăn uống',
      'restaurant': 'Quán ăn',
      'cafe': 'Cà phê',
      'street_food': 'Quán vỉa hè',
      'seafood': 'Hải sản',
      'dessert_drinks': 'Kem, chè, đồ uống',
      'bar': 'Quán bar',
      'beach': 'Bãi biển',
      'spiritual': 'Tâm linh',
      'nature': 'Thiên nhiên',
      'shopping': 'Mua sắm',
      'entertainment': 'Giải trí',
      'other': 'Điểm đến',
    });
    return '$_temp0';
  }

  @override
  String get searchHint => 'Tìm người, nơi, tour, sự kiện';

  @override
  String get searchBack => 'Quay lại';

  @override
  String get searchClear => 'Xoá chữ đang tìm';

  @override
  String get searchRecent => 'Tìm gần đây';

  @override
  String get searchRecentClear => 'Xoá hết';

  @override
  String get searchSuggest => 'Đi đâu, ăn gì?';

  @override
  String get searchWelcomeTitle => 'Tìm mọi thứ cho chuyến đi';

  @override
  String get searchWelcomeBody =>
      'Người để theo dõi, địa điểm, chỗ ở, tour, sự kiện, bài check-in và lịch trình được chia sẻ công khai. Gõ không dấu cũng được.';

  @override
  String get searchAll => 'Tất cả';

  @override
  String searchType(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'person': 'Người dùng',
      'post': 'Bài viết',
      'tripPost': 'Lịch trình',
      'place': 'Địa điểm',
      'lodging': 'Lưu trú',
      'tour': 'Tour',
      'event': 'Sự kiện',
      'other': 'Khác',
    });
    return '$_temp0';
  }

  @override
  String searchTypeCount(String type, String count) {
    return '$type · $count';
  }

  @override
  String get searchEnd => 'Đã hiện hết kết quả';

  @override
  String get searchMoreFailed => 'Chưa tải được thêm kết quả.';

  @override
  String searchEmptyTitle(String q) {
    return 'Không thấy kết quả cho “$q”';
  }

  @override
  String get searchEmptyBody => 'Thử tên thành phố, tên quán hoặc tên người.';

  @override
  String get searchContribute => 'Đóng góp địa điểm';

  @override
  String searchFollowPerson(String name) {
    return 'Theo dõi $name';
  }

  @override
  String searchFollowingPerson(String name) {
    return 'Đang theo dõi $name';
  }

  @override
  String get chatTitle => 'Trò chuyện';

  @override
  String get chatSearchOpen => 'Tìm trong trò chuyện';

  @override
  String get chatNew => 'Nhắn tin mới';

  @override
  String get chatTabAll => 'Tất cả';

  @override
  String get chatTabUnread => 'Chưa đọc';

  @override
  String get chatTabGroup => 'Nhóm';

  @override
  String get chatLaCaSubtitle => 'Trợ lý AI của riêng bạn';

  @override
  String chatTripAssistant(String places) {
    return 'La Cà · $places';
  }

  @override
  String chatTripAssistantDate(String date) {
    return ', $date';
  }

  @override
  String chatTripPlaces(String first, String second) {
    return '$first, $second';
  }

  @override
  String chatTripPlacesMore(String first, String second, int count) {
    return '$first, $second và $count nơi';
  }

  @override
  String get chatTripsMore => 'Xem thêm chuyến';

  @override
  String get chatTripsFailed => 'Chưa tải được các chuyến.';

  @override
  String get chatMe => 'Bạn';

  @override
  String chatSaid(String name, String text) {
    return '$name: $text';
  }

  @override
  String get chatToday => 'Hôm nay';

  @override
  String get chatYesterday => 'Hôm qua';

  @override
  String chatUnreadLabel(String count) {
    return '$count tin chưa đọc';
  }

  @override
  String get chatMuted => 'Đã tắt thông báo';

  @override
  String get chatInfo => 'Thông tin';

  @override
  String get chatMute => 'Tắt thông báo';

  @override
  String get chatMuteHint => 'Tin mới vẫn vào, không rung máy';

  @override
  String get chatMoreFailed => 'Chưa tải được thêm cuộc trò chuyện.';

  @override
  String get chatEmptyAll => 'Chưa có cuộc trò chuyện nào';

  @override
  String get chatEmptyAllBody =>
      'Mỗi chuyến đi chung có một nhóm chat. Mời người đi cùng để bắt đầu.';

  @override
  String get chatEmptyUnread => 'Bạn đã đọc hết';

  @override
  String get chatEmptyGroup => 'Chưa có nhóm nào';

  @override
  String get chatEmptyGroupBody =>
      'Mời người đi cùng, chuyến đó sẽ có nhóm chat.';

  @override
  String get chatSearchHint => 'Tìm tên hoặc tin nhắn';

  @override
  String get chatSearchClose => 'Thôi tìm';

  @override
  String get chatSearchConversations => 'Cuộc trò chuyện';

  @override
  String get chatSearchMessages => 'Tin nhắn';

  @override
  String get chatSearchEmpty => 'Không tìm thấy';

  @override
  String get chatSearchEmptyBody => 'Thử một tên hoặc từ khác nhé.';

  @override
  String get chatNewTitle => 'Nhắn cho ai?';

  @override
  String get chatNewEmpty => 'Chưa có ai để nhắn';

  @override
  String get chatThreadBack => 'Quay lại';

  @override
  String get chatGreeting => 'Gửi lời chào để bắt đầu.';

  @override
  String chatDayWithYear(String date, String year) {
    return '$date, $year';
  }

  @override
  String get chatOlderFailed => 'Chưa tải được tin cũ.';

  @override
  String get chatSending => 'Đang gửi';

  @override
  String get chatSendFailed => 'Chưa gửi được';

  @override
  String chatSendFailedReason(String reason) {
    return 'Chưa gửi được. $reason';
  }

  @override
  String get chatResend => 'Gửi lại';

  @override
  String get chatRecalled => 'Tin nhắn đã thu hồi';

  @override
  String get chatSentImage => 'Đã gửi một ảnh';

  @override
  String chatSentPlace(String name) {
    return 'Đã gửi $name';
  }

  @override
  String get chatSentUnknownPlace => 'Đã gửi một địa điểm';

  @override
  String get chatSentPost => 'Đã gửi một bài viết';

  @override
  String get chatUnknownKind => 'Tin nhắn không hiển thị được ở phiên bản này';

  @override
  String get chatRecipientGone => 'Người này không còn dùng ứng dụng.';

  @override
  String get chatInputHint => 'Nhắn tin';

  @override
  String get chatSend => 'Gửi';

  @override
  String chatMessageLabel(String name, String text, String time) {
    return '$name: $text, $time';
  }

  @override
  String get chatHeart => 'Thả tim';

  @override
  String get chatUnheart => 'Bỏ tim';

  @override
  String get chatCopy => 'Sao chép';

  @override
  String get chatCopied => 'Đã sao chép';

  @override
  String get chatRecall => 'Thu hồi';

  @override
  String get chatRecallTitle => 'Thu hồi tin nhắn này?';

  @override
  String get chatRecallBody =>
      'Mọi người trong cuộc trò chuyện sẽ không còn thấy tin này. Thu hồi rồi không lấy lại được.';

  @override
  String get chatRecallDone => 'Đã thu hồi tin nhắn';

  @override
  String get chatMessageHint => 'mở thao tác với tin nhắn';

  @override
  String chatReplySpoken(String quote) {
    return 'trả lời $quote';
  }

  @override
  String chatHeartsSpoken(String message, int count) {
    return '$message, $count lượt thả tim';
  }

  @override
  String get assistantName => 'La Cà';

  @override
  String get assistantGreeting => 'Mình là La Cà, bạn cần gì nào?';

  @override
  String assistantTripGreeting(String destination) {
    return 'Chuyến $destination, bạn muốn đổi gì?';
  }

  @override
  String get assistantSuggestWeekend => 'Gợi ý nơi đi cuối tuần';

  @override
  String get assistantSuggestBeach => 'Tháng này đi biển ở đâu?';

  @override
  String get assistantSuggestLaterStart => 'Ngày 2 bắt đầu muộn hơn';

  @override
  String get assistantSuggestChangeDining => 'Đổi quán ăn ngày 1';

  @override
  String get assistantSuggestLighterDay => 'Ngày 2 đi nhẹ hơn';

  @override
  String get assistantThinking => 'La Cà đang nghĩ';

  @override
  String get assistantThinkingTrip => 'La Cà đang xem lịch trình';

  @override
  String get assistantInputHint => 'Hỏi La Cà';

  @override
  String get assistantInputHintTrip => 'Nhờ La Cà sửa lịch';

  @override
  String get assistantPrivacyNote => 'Đừng gõ thông tin riêng tư';

  @override
  String get assistantSend => 'Gửi';

  @override
  String get assistantReplyFailed =>
      'La Cà chưa trả lời được câu này. Bạn thử lại nhé.';

  @override
  String get assistantQuotaHint => 'Bạn vẫn tự sửa lịch trình được.';

  @override
  String assistantPlaceSemantics(String name, String reason) {
    return '$name. $reason';
  }

  @override
  String get assistantReviewTrip => 'Xem lại thông tin chuyến';

  @override
  String get assistantCreateTrip => 'Tạo chuyến';

  @override
  String assistantCreateTripTo(String places) {
    return 'Tạo chuyến $places';
  }

  @override
  String get assistantNoDestination => 'Chưa có nơi đến';

  @override
  String get assistantPickDestinationLater => 'Chọn ở bước sau';

  @override
  String assistantTravelers(int count) {
    return '$count người';
  }

  @override
  String get tripPrefilledByLaCa =>
      'Mình điền sẵn rồi nè. Bạn xem lại rồi bấm tạo nhé!';

  @override
  String get assistantProposalTitle => 'Đề xuất thay đổi';

  @override
  String get assistantProposalPast => 'Đề xuất trước đó';

  @override
  String get assistantProposalApplied => 'Đã đổi lịch trình';

  @override
  String get assistantProposalKept => 'Lịch trình giữ nguyên';

  @override
  String get assistantProposalKeep => 'Giữ nguyên';

  @override
  String get assistantProposalAccept => 'Đồng ý';

  @override
  String get assistantProposalView => 'Xem lịch trình';

  @override
  String get assistantProposalExpired =>
      'Đề xuất này đã quá giờ. Bạn nhờ La Cà lại nhé';

  @override
  String get assistantProposalConflict =>
      'Lịch trình đã khác lúc đề xuất. Bạn nhờ La Cà lại nhé';

  @override
  String get assistantProposalBusy =>
      'Lịch trình đang được lưu. Bạn thử lại sau một chút nhé.';

  @override
  String get assistantProposalUndo => 'Hoàn tác';

  @override
  String get assistantProposalUndone => 'Đã hoàn tác';

  @override
  String get assistantProposalUndoConflict =>
      'Lịch trình vừa được sửa ở thiết bị khác. Vui lòng tải lại.';

  @override
  String assistantProposalLess(String amount) {
    return 'Bớt $amount, ước tính';
  }

  @override
  String assistantProposalMore(String amount) {
    return 'Thêm $amount, ước tính';
  }

  @override
  String get assistantProposalCostUnknown => 'Chênh lệch: chưa xác định';

  @override
  String assistantProposalHoursUnknown(String name) {
    return '$name: chưa có giờ mở cửa — hãy kiểm tra trước khi đi';
  }

  @override
  String assistantChangeAdd(String name) {
    return 'Thêm $name';
  }

  @override
  String assistantChangeRemove(String name) {
    return 'Bỏ $name';
  }

  @override
  String get assistantChangeLunch => 'Quán ăn trưa';

  @override
  String get assistantChangeDinner => 'Quán ăn tối';

  @override
  String get assistantChangeCafe => 'Cà phê';

  @override
  String get assistantChangeLodging => 'Chỗ ở';

  @override
  String get assistantChangeNotChosen => 'chưa chọn';

  @override
  String get assistantChangeDropDining => 'bỏ quán';

  @override
  String assistantChangeSemantics(String before, String after) {
    return 'trước: $before, sau: $after';
  }

  @override
  String get placeSaveFab => 'Lưu hoặc thêm vào chuyến đi';

  @override
  String get placeSaveSheetTitle => 'Lưu hoặc thêm';

  @override
  String get placeSaveNoteLabel => 'Ghi chú cho nơi này';

  @override
  String get placeSaveNoteHint =>
      'Vì sao bạn lưu nơi này? Món nên thử, ai giới thiệu…';

  @override
  String get placeSaveAction => 'Lưu lại';

  @override
  String get placeSaveActionHint => 'Giữ lại để xem sau';

  @override
  String get placeSavedAction => 'Đã lưu';

  @override
  String get placeSavedActionHint => 'Chạm để bỏ lưu';

  @override
  String get placeSavedSnack => 'Đã lưu nơi này';

  @override
  String get placeSaveStatusFailed => 'Chưa tải được trạng thái lưu.';

  @override
  String placeSaveSemantics(String name) {
    return 'Lưu $name';
  }

  @override
  String get savedRemoved => 'Đã bỏ lưu';

  @override
  String savedRemoveSemantics(String name) {
    return 'Bỏ lưu $name';
  }

  @override
  String get exploreMapLayerRecommended => 'Đề xuất';

  @override
  String get exploreMapLayerAttractions => 'Tham quan';

  @override
  String get exploreMapLayerDining => 'Ăn uống';

  @override
  String get exploreMapSearch => 'Tìm địa điểm';

  @override
  String get exploreMapExpand => 'Mở rộng';

  @override
  String get exploreMapCollapse => 'Thu gọn';

  @override
  String get exploreMapMorning => 'Sáng nay đi đâu?';

  @override
  String get exploreMapChipCoffee => 'Cà phê';

  @override
  String get exploreMapChipBreakfast => 'Ăn sáng';

  @override
  String exploreMapFeatured(String city) {
    return 'Nổi bật quanh $city';
  }

  @override
  String exploreMapAround(String layer, String city) {
    return '$layer quanh $city';
  }

  @override
  String exploreMapEmptyAttractions(String city) {
    return 'Chưa có dữ liệu nơi tham quan ở $city';
  }

  @override
  String exploreMapEmptyDining(String city) {
    return 'Chưa có dữ liệu quán ăn ở $city';
  }

  @override
  String get exploreMapEmptyBody =>
      'Bạn vẫn có thể kể cho AI để được gợi ý nơi đi ở đây.';

  @override
  String get exploreMapAddressUnknown => 'Địa chỉ chưa xác định';

  @override
  String get exploreMapChangeCity => 'Đổi thành phố';

  @override
  String get exploreMapCitySearch => 'Tìm tỉnh, thành phố';

  @override
  String get exploreMapCityRecent => 'Tìm gần đây';

  @override
  String get exploreMapCityRecentClear => 'Xoá hết';

  @override
  String get exploreMapCitySuggested => 'Điểm đến gợi ý';

  @override
  String get exploreMapCityCountry => 'Việt Nam';

  @override
  String get exploreMapCityCurrent => 'đang chọn';

  @override
  String exploreMapCityNotFound(String query, int count) {
    return 'Chưa có “$query”. Ứng dụng đang có $count điểm đến trong nước.';
  }

  @override
  String get exploreMapOngoing => 'Đang đi';

  @override
  String exploreMapPlanTitle(String city) {
    return 'Lên lịch ở $city cùng AI';
  }

  @override
  String get exploreMapPlanBody =>
      'Kể ngày đi và sở thích, AI gợi ý tới 3 phương án.';

  @override
  String get exploreMapPlanAction => 'Lên lịch với AI';

  @override
  String exploreMapPlaceSaved(String name) {
    return 'Đã lưu $name.';
  }

  @override
  String get exploreMapPlaceUnsaved => 'Đã bỏ lưu.';

  @override
  String get exploreMapLayerFriends => 'Bạn bè';

  @override
  String get exploreMapLayerEvents => 'Sự kiện';

  @override
  String get exploreMapLayerTours => 'Tour & vé';

  @override
  String get exploreMapLayerItineraries => 'Lịch trình';

  @override
  String exploreMapAt(String layer, String city) {
    return '$layer tại $city';
  }

  @override
  String exploreMapFriends(String city) {
    return 'Bạn bè ở $city';
  }

  @override
  String exploreMapFriendsCount(int count) {
    return '$count lịch trình';
  }

  @override
  String get exploreMapFriendsNoneTitle =>
      'Theo dõi bạn bè để xem họ đã đi đâu';

  @override
  String get exploreMapFriendsNoneBody =>
      'Check-in và lịch trình công khai của người bạn theo dõi sẽ hiện trên bản đồ.';

  @override
  String exploreMapFriendsEmptyTitle(String city) {
    return 'Bạn bè chưa chia sẻ chuyến nào ở $city';
  }

  @override
  String get exploreMapFriendsEmptyBody =>
      'Theo dõi thêm người để thấy nhiều nơi hơn.';

  @override
  String get exploreMapFriendsFind => 'Tìm bạn bè';

  @override
  String exploreMapEmptyEvents(String city) {
    return 'Chưa có dữ liệu sự kiện ở $city';
  }

  @override
  String exploreMapEmptyTours(String city) {
    return 'Chưa có dữ liệu tour ở $city';
  }

  @override
  String exploreMapEmptyItineraries(String city) {
    return 'Chưa có dữ liệu lịch trình ở $city';
  }

  @override
  String exploreMapEventCount(int count) {
    return '$count sự kiện';
  }

  @override
  String get exploreMapEventAll => 'Tất cả';

  @override
  String get exploreMapToday => 'Hôm nay';

  @override
  String get exploreMapTomorrow => 'Ngày mai';

  @override
  String get exploreMapEventWeekend => 'Cuối tuần';

  @override
  String get exploreMapEventMonth => 'Tháng này';

  @override
  String get exploreMapEventOngoing => 'Đang diễn ra';

  @override
  String get exploreMapEventUpcoming => 'Sắp tới';

  @override
  String get exploreMapEventUndated => 'Chưa rõ ngày';

  @override
  String get exploreMapEventNone => 'Không có sự kiện nào trong thời gian này.';

  @override
  String get exploreMapEventFree => 'Miễn phí';

  @override
  String get exploreMapEventTicketUnknown => 'Vé chưa xác định';

  @override
  String get exploreMapEventTimeUnknown => 'Giờ chưa xác định';

  @override
  String get itineraryAskRearrange => 'Nhờ La Cà xếp lại';

  @override
  String suggestAttractionTitle(String city) {
    return 'Điểm đến quanh $city';
  }

  @override
  String suggestAttractionNear(String place) {
    return 'Các điểm tham quan gần $place';
  }

  @override
  String get suggestAttractionAll => 'Các điểm tham quan ở điểm đến này';

  @override
  String suggestDiningTitle(String city) {
    return 'Quán ăn quanh $city';
  }

  @override
  String suggestDiningNear(String place) {
    return 'Các quán ăn gần $place';
  }

  @override
  String get suggestDiningAll => 'Các quán ăn ở điểm đến này';

  @override
  String suggestTripsTitle(String city) {
    return 'Lịch trình đi $city';
  }

  @override
  String get suggestTripsHint => 'Chuyến đi công khai của người khác';

  @override
  String suggestTripDays(int days) {
    return '$days ngày';
  }

  @override
  String suggestTripPeople(int people) {
    return '$people người';
  }

  @override
  String suggestTripShared(String date) {
    return 'đã chia sẻ chuyến đi · $date';
  }

  @override
  String suggestSeeAll(String title) {
    return 'Xem tất cả: $title';
  }

  @override
  String get stayCafe => 'Cà phê';

  @override
  String get mealChangeLunch => 'Đổi quán bữa trưa';

  @override
  String get mealChangeDinner => 'Đổi quán bữa tối';

  @override
  String get mealChangeCafe => 'Đổi quán cà phê';

  @override
  String get mealChange => 'Đổi quán';

  @override
  String get mealCurrent => 'Đang chọn';

  @override
  String get mealOthers => 'Gợi ý khác cho bữa này';

  @override
  String get mealNearby => 'Quán khác gần đây';

  @override
  String mealRemoveThis(String place) {
    return 'Xoá $place';
  }

  @override
  String mealRemoveTitle(String place) {
    return 'Xoá $place khỏi lịch?';
  }

  @override
  String get mealRemoveLunch =>
      'Ngày này sẽ không còn quán gợi ý cho bữa trưa. Các nơi khác giữ nguyên giờ.';

  @override
  String get mealRemoveDinner =>
      'Ngày này sẽ không còn quán gợi ý cho bữa tối. Các nơi khác giữ nguyên giờ.';

  @override
  String get mealRemoveCafe =>
      'Ngày này sẽ không còn quán cà phê gợi ý. Các nơi khác giữ nguyên giờ.';

  @override
  String get mealNoOther => 'Chưa có quán khác để đổi.';

  @override
  String get placeChoose => 'Chọn';

  @override
  String placeChooseThis(String place) {
    return 'Chọn $place';
  }

  @override
  String get suggestAdd => 'Thêm vào lịch';

  @override
  String suggestReplaceTitle(int day) {
    return 'Hoặc thay một nơi trong ngày $day';
  }

  @override
  String get suggestReplace => 'Thay';

  @override
  String suggestReplaceThis(String place) {
    return 'Thay $place';
  }

  @override
  String get suggestDetail => 'Xem chi tiết';

  @override
  String suggestReplaced(String from, String to) {
    return 'Đã đổi $from thành $to';
  }

  @override
  String get suggestSaving => 'Đang lưu lịch trình…';

  @override
  String get suggestStale => 'Lịch vừa thay đổi. Bạn chọn lại nhé.';

  @override
  String get suggestThisPlace => 'nơi này';

  @override
  String get meProfilePublicTitle => 'Hồ sơ công khai';

  @override
  String get meProfilePublicOff =>
      'Người khác mở trang của bạn chỉ thấy ảnh, tên và tên người dùng.';

  @override
  String get meProfilePublicOn =>
      'Người khác xem được giới thiệu, người theo dõi, lượt thích và chuyến bạn để công khai.';

  @override
  String get legTitle => 'Di chuyển';

  @override
  String get legOpen => 'Xem chặng di chuyển';

  @override
  String legDoneAt(String time) {
    return 'Xong lúc $time';
  }

  @override
  String legStartsAt(String time) {
    return 'Bắt đầu $time';
  }

  @override
  String legLate(String time, String late) {
    return 'Tới nơi lúc $time, trễ $late';
  }

  @override
  String get legDuration => 'Thời gian';

  @override
  String get legZeroMinutes => '0 phút';

  @override
  String get legDistance => 'Quãng đường';

  @override
  String get legCost => 'Chi phí';

  @override
  String get legFree => 'Miễn phí';

  @override
  String get legEstimated => 'Ước tính theo dữ liệu bản đồ';

  @override
  String get avatarChange => 'Đổi ảnh đại diện';

  @override
  String get avatarStop => 'Dừng tải ảnh';

  @override
  String get avatarPickLibrary => 'Chọn từ thư viện';

  @override
  String get avatarPickCamera => 'Chụp ảnh';

  @override
  String get avatarUseDefault => 'Dùng hình mặc định';

  @override
  String get avatarAudience =>
      'Mọi người đều thấy ảnh này, kể cả khi hồ sơ riêng tư.';

  @override
  String get avatarUploading => 'Đang tải ảnh lên';

  @override
  String get avatarRemoved => 'Đã về hình mặc định';

  @override
  String get avatarAppliesNow => 'Ảnh đổi ngay, không cần bấm Lưu.';

  @override
  String get avatarPickOther => 'Chọn ảnh khác';

  @override
  String get avatarRejected => 'Ảnh này không phù hợp quy tắc cộng đồng.';

  @override
  String get avatarTooBig => 'Ảnh quá 10 MB. Hãy chọn ảnh nhỏ hơn.';

  @override
  String get avatarUnsupported => 'Định dạng ảnh này chưa được hỗ trợ.';

  @override
  String get avatarUnusable =>
      'Ảnh này không dùng được ở đây. Hãy chọn lại ảnh.';

  @override
  String get avatarPickerFailed => 'Không mở được thư viện hoặc máy ảnh.';

  @override
  String get cameraPermissionTitle => 'Cho phép dùng máy ảnh';

  @override
  String get cameraPermissionBody =>
      'Travel Connect cần quyền máy ảnh để bạn chụp ảnh. App chỉ mở máy ảnh khi bạn bấm “Chụp ảnh”.';

  @override
  String get permissionContinue => 'Tiếp tục';

  @override
  String get permissionLater => 'Để sau';

  @override
  String get permissionOpenSettings => 'Mở Cài đặt';

  @override
  String get cameraDenied => 'Chưa có quyền dùng máy ảnh.';

  @override
  String get photosPermissionTitle => 'Cho phép xem ảnh';

  @override
  String get photosPermissionBody =>
      'Travel Connect cần quyền xem ảnh để hiện ảnh trong máy ngay tại đây. Chỉ ảnh bạn chọn mới được tải lên.';

  @override
  String get photosPermissionSkip => 'Chọn ảnh mà không cấp quyền';

  @override
  String get photoGridTitle => 'Chọn ảnh';

  @override
  String get photoGridLoading => 'Đang tải ảnh trong máy';

  @override
  String photoGridItem(int number) {
    return 'Ảnh $number';
  }

  @override
  String photoGridLimited(int count) {
    return 'Bạn đang cho app xem $count ảnh.';
  }

  @override
  String get photoGridSelectMore => 'Chọn thêm';

  @override
  String get photoGridEmptyTitle => 'Chưa có ảnh nào trong máy';

  @override
  String get photoGridErrorTitle => 'Không đọc được ảnh trong máy';

  @override
  String get photoGridErrorHint =>
      'Thử lại, hoặc chọn bằng trình chọn ảnh của điện thoại.';

  @override
  String get photoGridOpenPicker => 'Mở trình chọn ảnh';

  @override
  String get avatarGridEmptyHint => 'Chụp một tấm để dùng làm ảnh đại diện.';

  @override
  String get placeReviewOverall => 'Tổng quan đánh giá';

  @override
  String placeReviewCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString đánh giá';
  }

  @override
  String get placeReviewInvite => 'Xếp hạng và đánh giá';

  @override
  String get placeReviewInviteHint =>
      'Chia sẻ trải nghiệm để giúp người đi sau.';

  @override
  String get placeReviewMine => 'Đánh giá của bạn';

  @override
  String get placeReviewEdit => 'Sửa đánh giá';

  @override
  String placeReviewStars(String stars) {
    return '$stars sao';
  }

  @override
  String placeReviewStarWord(String stars) {
    String _temp0 = intl.Intl.selectLogic(stars, {
      '1': 'Tệ',
      '2': 'Chưa ổn',
      '3': 'Tạm được',
      '4': 'Thích',
      'other': 'Rất thích',
    });
    return '$_temp0';
  }

  @override
  String get placeReviewVisibility =>
      'Mọi người dùng app đều xem được đánh giá này';

  @override
  String get placeReviewContentHint => 'Kể thêm nếu bạn muốn';

  @override
  String get placeReviewSubmit => 'Gửi đánh giá';

  @override
  String get placeReviewSave => 'Lưu';

  @override
  String get placeReviewDelete => 'Xoá đánh giá';

  @override
  String get placeReviewSent => 'Cảm ơn bạn đã đánh giá';

  @override
  String get placeReviewUpdated => 'Đã lưu đánh giá';

  @override
  String get placeReviewRemoved => 'Đã xoá đánh giá';

  @override
  String get placeReviewJustNow => 'Vừa xong';

  @override
  String placeReviewMinutesAgo(int count) {
    return '$count phút trước';
  }

  @override
  String placeReviewHoursAgo(int count) {
    return '$count giờ trước';
  }

  @override
  String placeReviewDaysAgo(int count) {
    return '$count ngày trước';
  }

  @override
  String placeReviewWeeksAgo(int count) {
    return '$count tuần trước';
  }

  @override
  String placeReviewMonthsAgo(int count) {
    return '$count tháng trước';
  }

  @override
  String placeReviewYearsAgo(int count) {
    return '$count năm trước';
  }

  @override
  String photoGridRemaining(int count) {
    return 'Còn chọn được $count ảnh';
  }

  @override
  String photoGridAdd(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Thêm $count ảnh',
      zero: 'Thêm ảnh',
    );
    return '$_temp0';
  }

  @override
  String photoGridItemChosen(int number, int order) {
    return 'Ảnh $number, đã chọn, thứ $order';
  }

  @override
  String get checkinPhotosEmpty => 'Thêm ít nhất một ảnh nơi bạn đang ở';

  @override
  String get checkinPickExisting => 'Chọn ảnh có sẵn';

  @override
  String get checkinAddPhoto => 'Thêm ảnh';

  @override
  String checkinPhotoPosition(int index, int total) {
    return 'Ảnh $index/$total';
  }

  @override
  String get checkinPhotosFull => 'Đủ 6 ảnh cho một bài';

  @override
  String get checkinPhotosMax => 'Mỗi bài tối đa 6 ảnh.';

  @override
  String get checkinPhotoRemove => 'Xoá ảnh này';

  @override
  String get checkinPhotoRemoved => 'Đã xoá ảnh';

  @override
  String checkinPhotosNext(int count) {
    return 'Tiếp ($count)';
  }

  @override
  String get checkinPhotoPreparing => 'đang chuẩn bị';

  @override
  String get checkinPhotoUploading => 'đang tải lên';

  @override
  String get checkinPhotoChecking => 'đang kiểm tra';

  @override
  String get checkinPhotoFailed => 'chưa tải được';

  @override
  String get checkinPhotoViewing => 'đang xem';

  @override
  String get checkinFrame => 'Khung ảnh';

  @override
  String get checkinFrameNone => 'Không khung';

  @override
  String get checkinFrameInstant => 'Ảnh lấy liền';

  @override
  String get checkinFramePlaceCard => 'Thẻ địa điểm';

  @override
  String get checkinFrameFilm => 'Cuộn phim';

  @override
  String get checkinFramePlace => 'Tên nơi';

  @override
  String get checkinFilterTravel => 'Du lịch';

  @override
  String get checkinFilterTone => 'Tông màu';

  @override
  String get checkinFilterFilm => 'Phim';

  @override
  String get checkinFilterMono => 'Đen trắng';

  @override
  String get checkinFilterOriginal => 'Gốc';

  @override
  String get checkinFilterSea => 'Biển';

  @override
  String get checkinFilterDalat => 'Đà Lạt';

  @override
  String get checkinFilterOldTown => 'Phố cổ';

  @override
  String get checkinFilterFood => 'Món ngon';

  @override
  String get checkinFilterWarm => 'Ấm';

  @override
  String get checkinFilterCool => 'Lạnh';

  @override
  String get checkinFilterVivid => 'Tươi';

  @override
  String get checkinFilterClear => 'Trong';

  @override
  String get checkinFilterOldFilm => 'Phim cũ';

  @override
  String get checkinFilterFaded => 'Phai màu';

  @override
  String get checkinFilterNight => 'Đêm';

  @override
  String get checkinFilterHighContrast => 'Tương phản';

  @override
  String get checkinFilterSepia => 'Nâu xưa';

  @override
  String get checkinLookFailed =>
      'Không áp được bộ lọc hoặc khung cho ảnh này.';

  @override
  String get checkinUseOriginal => 'Dùng ảnh gốc';

  @override
  String get checkinUploadNotReceived => 'Chưa nhận được ảnh. Hãy tải lại.';

  @override
  String get checkinUploadFailed => 'Ảnh chưa tải lên được.';

  @override
  String get checkinUploadOffline => 'Không có mạng. Ảnh chưa tải lên.';

  @override
  String get checkinCheckTimeout => 'Ảnh chưa kiểm tra xong. Hãy thử lại.';

  @override
  String get checkinDiscardTitle => 'Bỏ những gì bạn đã nhập?';

  @override
  String get checkinDiscardBody =>
      'Những gì bạn vừa nhập sẽ không lấy lại được.';

  @override
  String get checkinDiscardStay => 'Ở lại';

  @override
  String get checkinDiscardLeave => 'Bỏ';

  @override
  String get checkinGridEmptyHint => 'Chụp một tấm để thêm vào bài check-in.';

  @override
  String get checkinPlaceTitle => 'Bạn đang ở đâu?';

  @override
  String get checkinPlaceSearchHint => 'Tìm quán, địa danh, địa chỉ';

  @override
  String get checkinUseLocation => 'Dùng vị trí hiện tại';

  @override
  String get checkinToday => 'Lịch trình hôm nay';

  @override
  String get checkinNearby => 'Gần bạn';

  @override
  String get checkinApproximate =>
      'Đang dùng vị trí gần đúng nên bài có thể không được xác thực.';

  @override
  String get checkinUsePrecise => 'Dùng vị trí chính xác';

  @override
  String get checkinLocationUnreadable => 'Chưa đọc được vị trí của bạn.';

  @override
  String get checkinNoSuggestions => 'Chưa có gợi ý. Hãy tìm theo tên nơi.';

  @override
  String get checkinNothingNearby =>
      'Không có nơi nào trong 2 km quanh bạn. Hãy tìm theo tên nơi.';

  @override
  String get checkinYourLocation => 'Vị trí của bạn';

  @override
  String checkinLocationAccuracy(String accuracy) {
    return ', sai số khoảng $accuracy';
  }

  @override
  String get checkinLocating => 'Đang tìm vị trí của bạn';

  @override
  String get checkinRereadLocation => 'Đọc lại vị trí';

  @override
  String get checkinMapLabel => 'Bản đồ quanh vị trí của bạn';

  @override
  String checkinNoResults(String query) {
    return 'Không tìm thấy nơi nào tên “$query”.';
  }

  @override
  String get checkinNoResultsHint =>
      'Chỉ check-in được nơi đã có trong ứng dụng.';

  @override
  String checkinResultCount(int count) {
    return '$count kết quả';
  }

  @override
  String checkinDistanceAway(String distance) {
    return 'cách $distance';
  }

  @override
  String get checkinLocationTitle => 'Cho phép dùng vị trí';

  @override
  String get checkinLocationBody =>
      'Travel Connect dùng vị trí để gợi ý nơi gần bạn và xác nhận bạn đang ở đó. Vị trí gửi lên máy chủ lúc bạn chọn nơi và đăng bài, không được lưu lại. Bản đồ do Vietmap cung cấp nên Vietmap biết khu vực bạn đang đứng.';

  @override
  String get checkinHere => 'Bạn đang ở đây';

  @override
  String checkinFar(String distance) {
    return 'Bạn đang cách địa điểm này $distance. Bài sẽ ghi “Chưa xác thực vị trí”.';
  }

  @override
  String get checkinPlaceUnmapped =>
      'Nơi này chưa có vị trí trên bản đồ. Bài sẽ ghi “Chưa xác thực vị trí”.';

  @override
  String get checkinDistanceUnknown =>
      'Chưa biết bạn cách địa điểm này bao xa. Bài có thể ghi “Chưa xác thực vị trí”.';

  @override
  String get checkinLocationOff =>
      'Chưa bật vị trí. Bài sẽ ghi “Chưa xác thực vị trí”.';

  @override
  String get checkinPastDay =>
      'Check-in cho ngày đã qua. Bài sẽ ghi “Chưa xác thực vị trí”.';

  @override
  String get checkinAddressUnknown => 'Địa chỉ: chưa xác định';

  @override
  String get checkinChangePlace => 'Đổi nơi';

  @override
  String get checkinEditPhotos => 'Sửa ảnh';

  @override
  String get checkinPhotosUnusable => 'Có ảnh chưa dùng được';

  @override
  String get checkinRateTitle => 'Đánh giá trải nghiệm';

  @override
  String get checkinStoryHint => 'Cảm nghĩ của bạn thế nào về địa điểm này?';

  @override
  String get checkinBold => 'In đậm';

  @override
  String get checkinItalic => 'In nghiêng';

  @override
  String get checkinList => 'Danh sách';

  @override
  String checkinMark(String aspect, int value) {
    return '$aspect, $value trên 5';
  }

  @override
  String checkinMarkNone(String aspect) {
    return '$aspect, chưa chấm';
  }

  @override
  String get checkinAddCost => 'Ghi chi phí';

  @override
  String get checkinPost => 'Đăng check-in';

  @override
  String get checkinSave => 'Lưu check-in';

  @override
  String checkinSendingPhotos(int current, int total) {
    return 'Đang tải ảnh $current/$total';
  }

  @override
  String get checkinSending => 'Đang đăng bài';

  @override
  String get checkinSendingBody => 'Bài đang được gửi, có thể vẫn được đăng.';

  @override
  String get checkinPostOffline =>
      'Không có mạng. Bài vẫn còn ở đây, bấm để đăng lại.';

  @override
  String get checkinPhotosReloading =>
      'Ảnh đang được tải lại. Hãy bấm đăng lại.';

  @override
  String get checkinMaybePosted =>
      'Bài có thể đã được đăng. Hãy xem ở trang của bạn.';

  @override
  String get checkinSeeProfile => 'Xem';

  @override
  String get checkinPhotoInOtherPost => 'Ảnh này đã nằm trong một bài khác.';

  @override
  String get checkinOtherPlace => 'Chọn nơi khác';

  @override
  String get checkinPosted => 'Đã đăng check-in';

  @override
  String get checkinSaved => 'Đã lưu check-in';

  @override
  String get checkinDayTitle => 'Check-in ngày nào?';

  @override
  String get checkinYesterday => 'Hôm qua';

  @override
  String get checkinThisDay => 'Hôm nay';

  @override
  String get checkinAudienceTitle => 'Ai xem được bài này?';

  @override
  String get checkinAudiencePublic => 'Mọi người xem được ở Khám phá';

  @override
  String get checkinAudienceFollowers => 'Người đang theo dõi bạn xem được';

  @override
  String get checkinAudiencePrivate => 'Không ai khác thấy bài này';

  @override
  String get checkinCostTitle => 'Bạn đã chi bao nhiêu?';

  @override
  String get checkinCostNote => 'Ai xem được bài cũng thấy số tiền này.';

  @override
  String get checkinCostRemove => 'Bỏ chi phí';

  @override
  String get checkinEditTitle => 'Sửa bài';

  @override
  String get checkinDelete => 'Xoá bài';

  @override
  String get checkinEditSave => 'Lưu bài';

  @override
  String get checkinEditSaving => 'Đang lưu bài';

  @override
  String get checkinEditSaved => 'Đã lưu bài';

  @override
  String get checkinEditOffline =>
      'Không có mạng. Những gì bạn sửa vẫn còn ở đây.';

  @override
  String get checkinEditDiscardTitle => 'Bỏ các thay đổi?';

  @override
  String get checkinEditSendingBody =>
      'Thay đổi đang được gửi, có thể vẫn được lưu.';

  @override
  String get checkinReload => 'Tải lại';

  @override
  String get checkinDeleteTitle => 'Xoá bài này?';

  @override
  String get checkinDeleteBody =>
      'Bài cùng lượt thích và bình luận sẽ mất, không lấy lại được.';

  @override
  String get checkinDeleteKeep => 'Giữ lại';

  @override
  String get checkinDeleted => 'Đã xoá bài';

  @override
  String get checkinTripAttach => 'Gắn vào chuyến';

  @override
  String get checkinTripDetach => 'Gỡ khỏi chuyến';

  @override
  String get checkinTripTitle => 'Gắn với chuyến nào?';

  @override
  String get checkinTripNone => 'Không gắn chuyến';

  @override
  String get checkinTripPhotosNote =>
      'Cả nhóm của chuyến xem được ảnh trong bài, kể cả khi bài chỉ mình bạn xem.';

  @override
  String checkinTripCostNote(String amount) {
    return 'Chi phí $amount cũng được ghi vào Chi tiêu của chuyến.';
  }

  @override
  String get checkinTripEmpty =>
      'Chưa có chuyến nào gắn được. Bạn gắn được chuyến đã bắt đầu mà bạn là Trưởng nhóm hoặc Người sửa.';

  @override
  String get checkinOtherTrip => 'Chọn chuyến khác';

  @override
  String checkinTripAttached(String trip) {
    return 'Đã gắn vào chuyến $trip';
  }

  @override
  String get checkinTripDetached => 'Đã gỡ khỏi chuyến';

  @override
  String get checkinTripDetachTitle => 'Gỡ bài khỏi chuyến?';

  @override
  String get checkinTripDetachBody =>
      'Ảnh của bài sẽ không còn ở Kỷ niệm của chuyến. Khoản chi ghi từ bài này cũng bị xoá, kể cả khi bạn đã sửa. Bài đăng vẫn còn.';

  @override
  String get checkinCostTripNote =>
      'Số tiền này cũng được ghi vào Chi tiêu của chuyến đã gắn.';

  @override
  String get checkinCostTripEditNote =>
      'Khoản chi ở Chi tiêu của chuyến đổi theo, trừ khi bạn đã sửa hoặc xoá khoản đó.';

  @override
  String get checkinDeleteTripBody =>
      'Bài cùng lượt thích và bình luận sẽ mất, không lấy lại được. Ảnh ở Kỷ niệm và khoản chi ghi từ bài này ở chuyến cũng mất.';

  @override
  String get recapTitle => 'Nhìn lại chuyến đi';

  @override
  String recapDay(int n) {
    return 'Ngày $n';
  }

  @override
  String get recapArrived => 'Đã đến';

  @override
  String get recapHeading => 'Đang đến';

  @override
  String get recapMoving => 'Di chuyển';

  @override
  String get recapPlay => 'Phát';

  @override
  String get recapPause => 'Tạm dừng';

  @override
  String get recapReplay => 'Xem lại';

  @override
  String get recapSeekLabel => 'Thời điểm trong phim';

  @override
  String get recapEmptyTitle => 'Chưa có gì để nhìn lại';

  @override
  String get recapEmptyBody =>
      'Thêm vài địa điểm có vị trí vào lịch trình để La Cà cùng bạn đi lại chuyến này nhé.';

  @override
  String get recapOpenItinerary => 'Mở lịch trình';

  @override
  String get recapOpenItineraryHint =>
      'Mở tab Lịch trình để thêm địa điểm có vị trí.';

  @override
  String get recapOptions => 'Tuỳ chọn phim';

  @override
  String get recapSpeed => 'Tốc độ';

  @override
  String get recapSpeedSlow => '0.5x';

  @override
  String get recapSpeedNormal => '1x';

  @override
  String get recapSpeedFast => '1.5x';

  @override
  String get recapScope => 'Xem';

  @override
  String get recapWholeTrip => 'Cả chuyến';

  @override
  String get recapExport => 'Xuất video';

  @override
  String get recapFrame => 'Khung hình';

  @override
  String get recapPortrait => 'Dọc 9:16';

  @override
  String get recapSquare => 'Vuông 1:1';

  @override
  String get recapExportNote =>
      'Video gồm bản đồ, ảnh, tên, địa chỉ các nơi, giờ đến, phương tiện và quãng đường, cùng tên và ảnh đại diện của bạn. Không gồm chi phí và người đi cùng.';

  @override
  String recapPhotoCredit(String credit) {
    return 'Ảnh: $credit';
  }

  @override
  String get recapMake => 'Tạo video';

  @override
  String get recapMaking => 'Đang tạo video';

  @override
  String get recapProgressLabel => 'Tiến độ tạo video';

  @override
  String recapMakingHint(String length) {
    return 'Giữ ứng dụng mở trong lúc tạo, khoảng $length.';
  }

  @override
  String get recapCancelled => 'Đã huỷ tạo video.';

  @override
  String get recapMade => 'Đã tạo video';

  @override
  String recapSaved(String file) {
    return 'Đã lưu \"$file\" vào Thư viện ảnh.';
  }

  @override
  String get recapShare => 'Chia sẻ';

  @override
  String get recapShared => 'Đã mở bảng chia sẻ của điện thoại.';

  @override
  String get recapDone => 'Xong';

  @override
  String get recapSaveTitle => 'Cho phép lưu video';

  @override
  String get recapSaveBody =>
      'Travel Connect cần quyền này để lưu video vào Thư viện ảnh.';

  @override
  String get recapSaveDenied => 'Chưa có quyền lưu video vào Thư viện ảnh.';

  @override
  String get recapMapCredit => '© Vietmap · © OpenStreetMap contributors';

  @override
  String recapDays(int n) {
    return '$n ngày';
  }

  @override
  String get recapFarewell => 'Hẹn gặp lại ở chuyến đi sau!';

  @override
  String get recapStatDays => 'Ngày';

  @override
  String get recapStatPlaces => 'Địa điểm';

  @override
  String get recapStatKm => 'Km';

  @override
  String get recapMadeWith => 'Tạo bằng Travel Connect';

  @override
  String placeSharedTripsCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Có trong $countString lịch trình';
  }

  @override
  String get placeSharedTripsTitle => 'Lịch trình công khai';

  @override
  String get placeSharedTripsHint =>
      'Chỉ hiện các lịch trình được chia sẻ công khai.';

  @override
  String get placeSharedTripsMine => 'Chuyến của bạn';

  @override
  String get placeReviewsTitle => 'Đánh giá';

  @override
  String placeReviewsMore(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Xem thêm đánh giá ($countString)';
  }

  @override
  String get placeReviewsEmpty => 'Chưa có đánh giá nào.';

  @override
  String get placeReviewExpand => 'Xem thêm';

  @override
  String placeReviewOptions(String name) {
    return 'Tuỳ chọn cho đánh giá của $name';
  }

  @override
  String placeReviewOptionsTitle(String name) {
    return 'Đánh giá của $name';
  }

  @override
  String placeReviewViewAuthor(String name) {
    return 'Xem trang của $name';
  }

  @override
  String placeReviewReportAuthor(String name) {
    return 'Báo cáo $name';
  }

  @override
  String get homeSharedTrips => 'Lịch trình mọi người đã đi';

  @override
  String get chatDeletedUser => 'Người dùng đã xoá';

  @override
  String get chatHiddenByBlock => 'Tin nhắn từ người bạn đã chặn';

  @override
  String get collabMembers => 'Thành viên';

  @override
  String get collabMe => 'Bạn';

  @override
  String get collabRoleOwner => 'Trưởng nhóm';

  @override
  String get collabRoleEditor => 'Người sửa';

  @override
  String get collabRoleViewer => 'Người xem';

  @override
  String collabRoleAndHandle(String role, String username) {
    return '$role, @$username';
  }

  @override
  String get collabNoAccount => 'Chưa có tài khoản';

  @override
  String get collabAdd => 'Thêm người';

  @override
  String get collabAddNamed => 'Người chưa có tài khoản';

  @override
  String get collabInviteByUsername => 'Mời bằng tên người dùng';

  @override
  String get collabInviteByCode => 'Mời bằng mã';

  @override
  String get collabAlone => 'Rủ thêm người đi cùng';

  @override
  String get collabAloneBody =>
      'Mọi người cùng sửa lịch, bình chọn và chia tiền.';

  @override
  String collabWantsToJoin(String name) {
    return '$name muốn tham gia chuyến đi';
  }

  @override
  String collabJoined(String name) {
    return '$name đã vào chuyến';
  }

  @override
  String collabRejected(String name) {
    return 'Đã từ chối $name';
  }

  @override
  String get collabViewProfile => 'Xem trang cá nhân';

  @override
  String get collabRoleTitle => 'Vai trò';

  @override
  String get collabEditorHint => 'Sửa được lịch trình';

  @override
  String get collabViewerHint => 'Chỉ xem lịch trình';

  @override
  String collabRoleChanged(String name, String role) {
    return '$name giờ là $role';
  }

  @override
  String get collabTransfer => 'Chuyển quyền trưởng nhóm';

  @override
  String collabTransferTitle(String name) {
    return 'Chuyển quyền trưởng nhóm cho $name?';
  }

  @override
  String collabTransferBody(String name) {
    return '$name sẽ quyết định ai được vào và sửa chuyến. Bạn thành Người sửa. Bài chia sẻ của chuyến chuyển về Riêng tư.';
  }

  @override
  String get collabTransferConfirm => 'Chuyển quyền';

  @override
  String get collabRemove => 'Đưa ra khỏi chuyến';

  @override
  String collabRemoveTitle(String name) {
    return 'Đưa $name ra khỏi chuyến?';
  }

  @override
  String collabRemoveBody(String name) {
    return '$name sẽ không xem và sửa được lịch trình nữa.';
  }

  @override
  String get collabRemoveConfirm => 'Đưa ra';

  @override
  String get collabRemoveNamed => 'Bỏ khỏi chuyến';

  @override
  String collabRemoveNamedTitle(String name) {
    return 'Bỏ $name?';
  }

  @override
  String get collabRemoveNamedBody => 'Tên này sẽ không còn trong chuyến đi.';

  @override
  String get collabRemoveNamedConfirm => 'Bỏ';

  @override
  String collabRemoved(String name) {
    return 'Đã bỏ $name khỏi chuyến';
  }

  @override
  String get collabInviteNamed => 'Mời vào chuyến đi';

  @override
  String get collabAddNamedTitle => 'Thêm người chưa có tài khoản';

  @override
  String get collabAddNamedBody =>
      'Để chia tiền và tính số người. Người này không xem được chuyến đi.';

  @override
  String get collabNameLabel => 'Tên';

  @override
  String get collabAddConfirm => 'Thêm';

  @override
  String collabAdded(String name) {
    return 'Đã thêm $name';
  }

  @override
  String get collabInviteTitle => 'Mời ai đi cùng?';

  @override
  String get collabInviteField => 'Tên hoặc tên người dùng';

  @override
  String get collabInviteStart => 'Gõ đúng tên người dùng để tìm.';

  @override
  String get collabInviteAction => 'Mời';

  @override
  String collabInviteLabel(String name) {
    return 'Mời $name';
  }

  @override
  String get collabAlreadyIn => 'Đã tham gia';

  @override
  String get collabInvited => 'Đã mời';

  @override
  String get collabInviteNotFoundBody =>
      'Kiểm tra lại tên người dùng, hoặc mời bằng mã.';

  @override
  String get collabInvitedHint => 'Chưa nhận lời thì chưa xem được lịch trình';

  @override
  String get collabStatusPending => 'Chờ trả lời';

  @override
  String get collabStatusDeclined => 'Đã từ chối';

  @override
  String get collabStatusExpired => 'Lời mời đã hết hạn';

  @override
  String get collabRemind => 'Nhắc lại';

  @override
  String collabReminded(String name) {
    return 'Đã gia hạn lời mời của $name';
  }

  @override
  String get collabInviteAgain => 'Mời lại';

  @override
  String collabInvitedName(String name) {
    return 'Đã mời $name';
  }

  @override
  String get collabRevoke => 'Thu hồi lời mời';

  @override
  String get collabRevoked => 'Đã thu hồi lời mời';

  @override
  String get collabForget => 'Xoá khỏi danh sách';

  @override
  String get collabForgotten => 'Đã xoá';

  @override
  String get collabCodeBody =>
      'Ai nhập mã này cũng cần bạn đồng ý mới vào được';

  @override
  String collabCodeDays(int days) {
    return 'Dùng được trong $days ngày';
  }

  @override
  String get collabCodeCopy => 'Sao chép';

  @override
  String get collabCodeCopied => 'Đã sao chép mã';

  @override
  String get collabCodeSend => 'Gửi mã';

  @override
  String collabCodeMessage(String code, String url) {
    return 'Mời bạn vào chuyến đi của mình. Mã tham gia: $code\n$url';
  }

  @override
  String get collabCodeRenew => 'Đổi mã khác';

  @override
  String get collabCodeRenewed => 'Mã cũ không dùng được nữa';

  @override
  String collabCostNow(int count) {
    return 'Chi phí đang tính cho $count người';
  }

  @override
  String collabCostFor(int count) {
    return 'Tính cho $count người';
  }

  @override
  String collabCostDone(int count) {
    return 'Chi phí tính cho $count người';
  }

  @override
  String collabCostAskTitle(int count) {
    return 'Tính lại cho $count người?';
  }

  @override
  String get collabCostAskBody =>
      'Phương án đang tạo hoặc đang chờ chọn sẽ bị bỏ.';

  @override
  String get collabCostAskConfirm => 'Tính lại';

  @override
  String collabLeaveTitle(String title) {
    return 'Rời chuyến $title?';
  }

  @override
  String get collabLeaveBody =>
      'Bạn sẽ không xem và sửa được lịch trình nữa. Muốn vào lại thì cần được mời.';

  @override
  String get collabLeaveConfirm => 'Rời chuyến';

  @override
  String get collabLeft => 'Đã rời chuyến đi.';

  @override
  String get collabWaitBody =>
      'Được đồng ý thì chuyến đi hiện ở Chuyến đi của tôi';

  @override
  String collabInvitationAccepted(String title) {
    return 'Bạn đã vào chuyến $title';
  }

  @override
  String collabInvitationDeclined(String name) {
    return 'Đã từ chối lời mời của $name';
  }

  @override
  String get joinTripTitle => 'Mở bằng mã hoặc link';

  @override
  String get joinTripBody =>
      'Nhập mã tham gia, hoặc dán link chuyến đi bạn được gửi.';

  @override
  String get joinTripField => 'Mã hoặc link';

  @override
  String get joinTripHint => 'Mã 6 ký tự hoặc link';

  @override
  String get joinTripPaste => 'Dán';

  @override
  String get joinTripPasteNothing =>
      'Không thấy mã hoặc link chuyến đi trong phần vừa dán.';

  @override
  String get joinTripContinue => 'Tiếp tục';

  @override
  String get joinTripOpenLink => 'Mở chuyến';

  @override
  String get joinTripAlreadyIn => 'Bạn đã ở trong chuyến này.';

  @override
  String joinTripWaiting(String name) {
    return 'Bạn đã gửi yêu cầu, đang chờ $name.';
  }

  @override
  String joinTripSent(String name) {
    return 'Đã gửi yêu cầu tới $name';
  }

  @override
  String get tripManageChat => 'Trò chuyện';

  @override
  String get ticketStartDate => 'Ngày đi';

  @override
  String get ticketPhase => 'Tình trạng';

  @override
  String checkinTileDate(String date) {
    return 'Check-in · $date';
  }

  @override
  String get profileViewGrid => 'Xem lưới';

  @override
  String get profileViewList => 'Xem khung';

  @override
  String homePinnedDaysLeft(int days) {
    final intl.NumberFormat daysNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String daysString = daysNumberFormat.format(days);

    return 'Còn $daysString ngày';
  }

  @override
  String get homePinnedTomorrow => 'Ngày mai đi';

  @override
  String homePinnedOngoing(int day, int total) {
    return 'Đang đi · Ngày $day/$total';
  }

  @override
  String get expensePickTrip => 'Chi cho chuyến nào?';

  @override
  String get expenseNoTrips => 'Bạn chưa có chuyến đi nào.';

  @override
  String get expenseNoEditableTrips =>
      'Bạn chưa có chuyến nào ghi được chi tiêu.';

  @override
  String get expenseTripOngoing => 'Đang đi';

  @override
  String get expenseSee => 'Xem';

  @override
  String get expenseBudgetSet => 'Đặt ngân sách';

  @override
  String get expenseBudgetEdit => 'Sửa ngân sách';

  @override
  String get expenseBudgetTitle => 'Ngân sách cả chuyến';

  @override
  String get expenseBudgetSave => 'Lưu ngân sách';

  @override
  String get expenseBudgetSaved => 'Đã lưu ngân sách';

  @override
  String get expenseEditTitle => 'Sửa chi tiêu';

  @override
  String get expenseDelete => 'Xoá khoản chi';

  @override
  String get expenseDeleteTitle => 'Xoá khoản chi này?';

  @override
  String expenseDeleteMessage(String title, String amount) {
    return '$title, $amount. Xoá rồi không lấy lại được.';
  }

  @override
  String get expenseDeleted => 'Đã xoá khoản chi';

  @override
  String get expenseGone => 'Không tìm thấy khoản chi này.';

  @override
  String get expensePickPlace => 'Chọn một nơi trong lịch trình';

  @override
  String get expenseNoPlace => 'Không gắn nơi nào';

  @override
  String expensePlaceWhen(String day, String time) {
    return '$day, $time';
  }

  @override
  String get expenseSpent => 'Đã chi';

  @override
  String expenseOfBudget(String amount) {
    return '/ $amount';
  }

  @override
  String expenseRemaining(String amount) {
    return 'Còn $amount';
  }

  @override
  String expenseNearBudget(String amount) {
    return 'Sắp hết ngân sách, còn $amount';
  }

  @override
  String expenseOverBudget(String amount) {
    return 'Vượt ngân sách $amount';
  }

  @override
  String expenseUsedPercent(int percent) {
    return 'Đã dùng $percent% ngân sách';
  }

  @override
  String get expenseMenu => 'Tuỳ chọn chi tiêu';

  @override
  String get expenseViewByCategory => 'Xem theo nhóm';

  @override
  String get expenseViewByDay => 'Xem theo ngày';

  @override
  String get expenseBeforeTrip => 'Trước chuyến đi';

  @override
  String get expenseBeforeTripHint => 'Đặt cọc, mua vé trước';

  @override
  String expenseToday(String day) {
    return '$day, hôm nay';
  }

  @override
  String tourListTitle(String city) {
    return 'Tour quanh $city';
  }

  @override
  String tourStripTitle(String city) {
    return 'Hoạt động quanh $city';
  }

  @override
  String get tourSeeAll => 'Xem tất cả Tour';

  @override
  String get tourSearchHint => 'Nhập tên tour';

  @override
  String tourEmpty(String city) {
    return 'Chưa có tour quanh $city.';
  }

  @override
  String tourSearchEmpty(String city) {
    return 'Không tìm thấy tour phù hợp quanh $city.';
  }

  @override
  String get tourPerGuest => 'mỗi khách';

  @override
  String get tourEstimatePerGuest => 'Ước tính mỗi khách';

  @override
  String get tourDurationUnknown => 'Thời lượng: chưa xác định';

  @override
  String get tourProviderUnknown => 'Nhà cung cấp: chưa xác định';

  @override
  String get tourSample => 'Dữ liệu mẫu';

  @override
  String get tourIncludesTitle => 'Giá gồm những gì?';

  @override
  String get tourIncluded => 'Đã gồm';

  @override
  String get tourExcluded => 'Chưa gồm';

  @override
  String get tourOpeningProvider => 'Đang mở trang nhà cung cấp';
}
