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
  String get exploreNearbyCity => 'Đà Nẵng';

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
  String get personClose => 'Đóng';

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
  String get personReportImpersonation => 'Giả làm người khác';

  @override
  String get personReportOffensive => 'Nội dung xúc phạm hoặc phản cảm';

  @override
  String get personReportSpam => 'Quảng cáo, làm phiền';

  @override
  String get personReportWrongPlace => 'Thông tin sai về địa điểm';

  @override
  String get sharedTripTitle => 'Chuyến được chia sẻ';
}
