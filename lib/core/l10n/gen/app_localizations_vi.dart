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
}
