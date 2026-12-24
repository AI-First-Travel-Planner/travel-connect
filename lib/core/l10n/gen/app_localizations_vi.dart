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
  String get personTitle => 'Trang cá nhân';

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
  String get sharedTripGone => 'Chuyến này không còn được chia sẻ';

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
}
