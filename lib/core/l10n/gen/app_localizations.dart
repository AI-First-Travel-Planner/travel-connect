import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_vi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('vi')];

  /// Nhãn thanh điều hướng dưới: mục Trang chủ.
  ///
  /// In vi, this message translates to:
  /// **'Trang chủ'**
  String get navHome;

  /// Nhãn thanh điều hướng dưới: mục Khám phá.
  ///
  /// In vi, this message translates to:
  /// **'Khám phá'**
  String get navExplore;

  /// Nhãn thanh điều hướng dưới: nút giữa, tạo chuyến đi mới.
  ///
  /// In vi, this message translates to:
  /// **'Tạo mới'**
  String get navNew;

  /// Menu nút giữa thanh dưới: đăng check-in (RD-50).
  ///
  /// In vi, this message translates to:
  /// **'Check-in'**
  String get quickCheckIn;

  /// Menu nút giữa thanh dưới: ghi khoản chi (RD-22).
  ///
  /// In vi, this message translates to:
  /// **'Thêm chi tiêu'**
  String get quickAddExpense;

  /// Menu nút giữa thanh dưới: xin vào chuyến bằng mã (RD-13).
  ///
  /// In vi, this message translates to:
  /// **'Tham gia chuyến đi'**
  String get quickJoinTrip;

  /// Menu nút giữa thanh dưới: mở Thông tin chuyến (RD-31).
  ///
  /// In vi, this message translates to:
  /// **'Tạo lịch trình'**
  String get quickCreateTrip;

  /// Menu nút giữa thanh dưới: nhãn trình đọc màn hình của dấu X và nền tối.
  ///
  /// In vi, this message translates to:
  /// **'Đóng'**
  String get quickClose;

  /// Nhãn thanh điều hướng dưới: mục Cộng đồng.
  ///
  /// In vi, this message translates to:
  /// **'Cộng đồng'**
  String get navSocial;

  /// Nhãn thanh điều hướng dưới: mục Tài khoản.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản'**
  String get navMe;

  /// Dòng ghi trên màn giữ chỗ cho màn chưa làm.
  ///
  /// In vi, this message translates to:
  /// **'Màn này chưa được xây dựng'**
  String get notBuilt;

  /// Nhãn trình đọc màn hình cho khung xương đang tải (ST-LOADING).
  ///
  /// In vi, this message translates to:
  /// **'Đang tải'**
  String get stateLoading;

  /// Dòng chữ hiện thêm khi tải quá 10 giây (ST-LOADING).
  ///
  /// In vi, this message translates to:
  /// **'Đang tải, vui lòng chờ…'**
  String get stateLoadingLong;

  /// Câu mặc định của trạng thái rỗng khi màn không truyền câu riêng (ST-EMPTY).
  ///
  /// In vi, this message translates to:
  /// **'Chưa có gì ở đây'**
  String get stateEmptyDefault;

  /// Câu lỗi chung của trạng thái lỗi (ST-ERROR, MSG-ERR).
  ///
  /// In vi, this message translates to:
  /// **'Đã có lỗi xảy ra. Vui lòng thử lại.'**
  String get stateErrorMessage;

  /// Dòng nhỏ dưới câu lỗi, để người dùng đọc mã cho bộ phận hỗ trợ.
  ///
  /// In vi, this message translates to:
  /// **'Mã tham chiếu: {correlationId}'**
  String stateErrorReference(String correlationId);

  /// Câu của trạng thái mất mạng (ST-OFFLINE, MSG-NET).
  ///
  /// In vi, this message translates to:
  /// **'Không có kết nối mạng. Kiểm tra kết nối rồi thử lại.'**
  String get stateOfflineMessage;

  /// Nhãn nút Thử lại ở trạng thái lỗi và mất mạng.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get stateRetry;

  /// Lỗi khi Android không mở được điều khoản hoặc chính sách từ màn Auth.
  ///
  /// In vi, this message translates to:
  /// **'Không mở được tài liệu. Bạn có thể mở đường dẫn bằng trình duyệt.'**
  String get authLegalOpenFailed;

  /// Nút sao chép URL của tài liệu pháp lý.
  ///
  /// In vi, this message translates to:
  /// **'Sao chép đường dẫn'**
  String get authCopyLegalLink;

  /// RD-11 · Chuyến đi của tôi
  ///
  /// In vi, this message translates to:
  /// **'Chuyến đi của tôi'**
  String get tripsTitle;

  /// RD-11 · Đang đi
  ///
  /// In vi, this message translates to:
  /// **'Đang đi'**
  String get tripsGoing;

  /// RD-11 · Sắp đi
  ///
  /// In vi, this message translates to:
  /// **'Sắp đi'**
  String get tripsNext;

  /// RD-11 · Đã đi
  ///
  /// In vi, this message translates to:
  /// **'Đã đi'**
  String get tripsPast;

  /// RD-11 · chưa xác định
  ///
  /// In vi, this message translates to:
  /// **'chưa xác định'**
  String get tripsGroupUnknown;

  /// RD-11 · Bạn chưa có chuyến đi nào
  ///
  /// In vi, this message translates to:
  /// **'Bạn chưa có chuyến đi nào'**
  String get tripsEmpty;

  /// RD-11 · Kể nơi bạn muốn đến, AI sẽ lên lịch.
  ///
  /// In vi, this message translates to:
  /// **'Kể nơi bạn muốn đến, AI sẽ lên lịch.'**
  String get tripsEmptyHint;

  /// RD-11 · Lên lịch với AI
  ///
  /// In vi, this message translates to:
  /// **'Lên lịch với AI'**
  String get tripsPlanWithAi;

  /// RD-11 · Tự điền thông tin
  ///
  /// In vi, this message translates to:
  /// **'Tự điền thông tin'**
  String get tripsFillManually;

  /// RD-11 · Lên lịch chuyến mới
  ///
  /// In vi, this message translates to:
  /// **'Lên lịch chuyến mới'**
  String get tripsNewFab;

  /// RD-11 · Tuỳ chọn
  ///
  /// In vi, this message translates to:
  /// **'Tuỳ chọn'**
  String get tripsOptions;

  /// RD-11 · Xoá chuyến đi
  ///
  /// In vi, this message translates to:
  /// **'Xoá chuyến đi'**
  String get tripsDeleteAction;

  /// RD-11 · Rời chuyến đi
  ///
  /// In vi, this message translates to:
  /// **'Rời chuyến đi'**
  String get tripsLeaveAction;

  /// RD-11 · Kể cho AI
  ///
  /// In vi, this message translates to:
  /// **'Kể cho AI'**
  String get tripsTellAi;

  /// RD-11 · Kể một câu, AI gợi ý lịch
  ///
  /// In vi, this message translates to:
  /// **'Kể một câu, AI gợi ý lịch'**
  String get tripsTellAiSubtitle;

  /// RD-11 · Mở màn nhập mã, dán link (RD-13k): menu nút cộng và màn rỗng (TASK-235)
  ///
  /// In vi, this message translates to:
  /// **'Nhập mã hoặc dán link'**
  String get tripsJoinByCode;

  /// RD-11 · Chuyến của {name}
  ///
  /// In vi, this message translates to:
  /// **'Chuyến của {name}'**
  String tripsPendingTitle(String name);

  /// RD-11 · Chờ {name} đồng ý
  ///
  /// In vi, this message translates to:
  /// **'Chờ {name} đồng ý'**
  String tripsPendingSubtitle(String name);

  /// RD-11 · Ngày {day}/{total}
  ///
  /// In vi, this message translates to:
  /// **'Ngày {day}/{total}'**
  String tripsDayOf(int day, int total);

  /// RD-11 · {time} {place}
  ///
  /// In vi, this message translates to:
  /// **'{time} {place}'**
  String tripsNextActivity(String time, String place);

  /// RD-11 · Hôm nay không còn hoạt động
  ///
  /// In vi, this message translates to:
  /// **'Hôm nay không còn hoạt động'**
  String get tripsNoActivitiesToday;

  /// RD-11 · Chưa có lịch trình
  ///
  /// In vi, this message translates to:
  /// **'Chưa có lịch trình'**
  String get tripsStatusNone;

  /// RD-11 · AI đang lên lịch trình
  ///
  /// In vi, this message translates to:
  /// **'AI đang lên lịch trình'**
  String get tripsStatusPlanning;

  /// RD-11 · Có 3 phương án, chọn một
  ///
  /// In vi, this message translates to:
  /// **'Có 3 phương án, chọn một'**
  String get tripsStatusOptionsReady;

  /// RD-11 · Chưa lên được lịch trình
  ///
  /// In vi, this message translates to:
  /// **'Chưa lên được lịch trình'**
  String get tripsStatusFailed;

  /// RD-11 · Lịch trình chưa khớp
  ///
  /// In vi, this message translates to:
  /// **'Lịch trình chưa khớp'**
  String get tripsStatusMismatch;

  /// RD-11 · Ngày
  ///
  /// In vi, this message translates to:
  /// **'Ngày'**
  String get tripsDayLabel;

  /// RD-11 · chưa xác định
  ///
  /// In vi, this message translates to:
  /// **'chưa xác định'**
  String get notDetermined;

  /// RD-11 · Xoá chuyến {name}?
  ///
  /// In vi, this message translates to:
  /// **'Xoá chuyến {name}?'**
  String tripsDeleteDialogTitle(String name);

  /// RD-11 · Chuyến đi, lịch trình và các phương án chờ chọn của chuyến đi này sẽ bị xoá và không khôi phục được.
  ///
  /// In vi, this message translates to:
  /// **'Chuyến đi, lịch trình và các phương án chờ chọn của chuyến đi này sẽ bị xoá và không khôi phục được.'**
  String get tripsDeleteDialogMessage;

  /// RD-11 · Sẽ xoá: {activities} hoạt động, {expenses} khoản chi, {memories} kỷ niệm, {notes} ghi chú, {polls} bình chọn.
  ///
  /// In vi, this message translates to:
  /// **'Sẽ xoá: {activities} hoạt động, {expenses} khoản chi, {memories} kỷ niệm, {notes} ghi chú, {polls} bình chọn.'**
  String tripsDeleteCounts(
    int activities,
    int expenses,
    int memories,
    int notes,
    int polls,
  );

  /// RD-11 · Cả nhóm {count} người khác cũng sẽ mất chuyến đi này.
  ///
  /// In vi, this message translates to:
  /// **'Cả nhóm {count} người khác cũng sẽ mất chuyến đi này.'**
  String tripsDeleteGroupWarning(int count);

  /// RD-11 · Lượt AI đang lên lịch trình sẽ bị dừng và lượt đó được trả lại.
  ///
  /// In vi, this message translates to:
  /// **'Lượt AI đang lên lịch trình sẽ bị dừng và lượt đó được trả lại.'**
  String get tripsDeletePlanningWarning;

  /// RD-11 · Huỷ
  ///
  /// In vi, this message translates to:
  /// **'Huỷ'**
  String get tripsCancel;

  /// RD-11 · Xoá
  ///
  /// In vi, this message translates to:
  /// **'Xoá'**
  String get tripsDeleteConfirm;

  /// RD-11 · Đã xoá chuyến đi.
  ///
  /// In vi, this message translates to:
  /// **'Đã xoá chuyến đi.'**
  String get tripsDeletedToast;

  /// RD-11 · Không tìm thấy chuyến đi.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy chuyến đi.'**
  String get tripNotFound;

  /// RD-11 · Chỉ chủ chuyến mới sửa được thông tin chuyến đi.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ chủ chuyến mới sửa được thông tin chuyến đi.'**
  String get tripNotOwner;

  /// RD-11 · Quản lý chuyến đi, mở RD-11d
  ///
  /// In vi, this message translates to:
  /// **'Quản lý chuyến đi'**
  String get tripsManage;

  /// RD-11, RD-11d · dòng mở tấm Chia sẻ chuyến đi (RD-14, TASK-049)
  ///
  /// In vi, this message translates to:
  /// **'Chia sẻ chuyến đi'**
  String get tripsShare;

  /// RD-11d · Dòng mở RD-31 (TASK-163).
  ///
  /// In vi, this message translates to:
  /// **'Điểm đến và ngày đi'**
  String get tripManageInfo;

  /// RD-11d · Tiêu đề khối Xuất lịch trình, chỉ khi đã có lịch (TASK-163).
  ///
  /// In vi, this message translates to:
  /// **'Kể lại chuyến đi'**
  String get tripManageRetell;

  /// RD-72d · snackbar gửi lại thư xác minh thành công (page spec RD-39).
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi lại email xác minh tới {email}.'**
  String authVerificationResentTo(String email);

  /// RD-72d · 409 ACCOUNT_EMAIL_ALREADY_VERIFIED (page spec).
  ///
  /// In vi, this message translates to:
  /// **'Email đã được xác minh.'**
  String get authEmailAlreadyVerified;

  /// RD-72d · 503 ACCOUNT_EMAIL_SEND_FAILED (page spec RD-72).
  ///
  /// In vi, this message translates to:
  /// **'Chưa gửi được email, vui lòng thử lại.'**
  String get authEmailSendFailed;

  /// 429 COMMON_RATE_LIMITED, messageVi của account-api.md.
  ///
  /// In vi, this message translates to:
  /// **'Bạn thao tác quá nhanh, vui lòng thử lại sau.'**
  String get commonRateLimited;

  /// 503 COMMON_SERVICE_UNAVAILABLE, messageVi của account-api.md.
  ///
  /// In vi, this message translates to:
  /// **'Dịch vụ tạm thời gián đoạn, vui lòng thử lại.'**
  String get commonServiceUnavailable;

  /// 409 COMMON_IDEMPOTENCY_IN_PROGRESS, messageVi của account-api.md.
  ///
  /// In vi, this message translates to:
  /// **'Yêu cầu trước đang được xử lý, vui lòng chờ.'**
  String get commonIdempotencyInProgress;

  /// RD-63, RD-57 · Bấm sửa lịch trình đọc từ máy chủ khi backend chưa có route sửa (TASK-051 §11 Q1).
  ///
  /// In vi, this message translates to:
  /// **'Chưa sửa được lịch trình trên máy chủ. Tính năng sẽ có ở bản sau.'**
  String get itineraryEditUnsupported;

  /// RD-63 · Nhãn nút La Cà trên ảnh bìa, mở RD-28 (TASK-052 FR-T052-1).
  ///
  /// In vi, this message translates to:
  /// **'Nhờ La Cà sửa lịch trình'**
  String get itineraryAskLaCa;

  /// RD-63 · Nhãn nút ba chấm của chuyến (TASK-052 FR-T052-1).
  ///
  /// In vi, this message translates to:
  /// **'Tuỳ chọn chuyến đi'**
  String get itineraryTripOptions;

  /// RD-63 · Mục menu chuyến và tiêu đề RD-64.
  ///
  /// In vi, this message translates to:
  /// **'Chi phí ước tính'**
  String get itineraryMenuEstimate;

  /// RD-63 · Mục menu chuyến, mở tấm Chia sẻ RD-14.
  ///
  /// In vi, this message translates to:
  /// **'Chia sẻ chuyến đi'**
  String get itineraryMenuShare;

  /// RD-63 · Mục menu chuyến, mở màn chờ RD-13 (TASK-052 §11 Q1).
  ///
  /// In vi, this message translates to:
  /// **'Thành viên'**
  String get itineraryMenuMembers;

  /// RD-63 · Mục menu chuyến trên máy chủ, mở RD-11d (TASK-163).
  ///
  /// In vi, this message translates to:
  /// **'Quản lý chuyến đi'**
  String get itineraryMenuManage;

  /// RD-63 · Nhãn nút bản đồ tròn trên ảnh bìa.
  ///
  /// In vi, this message translates to:
  /// **'Xem đường đi trên bản đồ'**
  String get itineraryMapRoute;

  /// RD-63 · Ô mô tả chuyến dưới ảnh bìa (lịch đã lưu).
  ///
  /// In vi, this message translates to:
  /// **'Thêm mô tả'**
  String get itineraryAddDescription;

  /// RD-22 · Tab Chi tiêu chưa có khoản chi nào.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có chi tiêu nào'**
  String get tripSpendEmpty;

  /// RD-22 · Dòng phụ khi chưa có khoản chi nào.
  ///
  /// In vi, this message translates to:
  /// **'Thêm khoản chi đầu tiên nhé.'**
  String get tripSpendEmptyHint;

  /// RD-63 · Tab Kỷ niệm khi chuyến chưa có ảnh nào.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có kỷ niệm nào'**
  String get tripMemoryEmpty;

  /// RD-63 · Dòng phụ của tab Kỷ niệm chưa có dữ liệu.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh từ bài check-in gắn với chuyến đi này sẽ nằm ở đây.'**
  String get tripMemoryEmptyHint;

  /// RD-63 · Nút tải trang ảnh kế ở tab Kỷ niệm.
  ///
  /// In vi, this message translates to:
  /// **'Xem thêm ảnh'**
  String get tripMemoryMore;

  /// RD-63 · Nút ở tấm Kỷ niệm, mở bài check-in có ảnh này.
  ///
  /// In vi, this message translates to:
  /// **'Xem bài check-in'**
  String get tripMemoryOpenPost;

  /// RD-63 · Nhãn đọc màn hình của một ảnh ở tab Kỷ niệm.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh, {place}, {date}'**
  String tripMemoryPhoto(String place, String date);

  /// RD-63 · Tab Ghi chú khi máy chủ chưa có API ghi chú (B-35).
  ///
  /// In vi, this message translates to:
  /// **'Chưa có ghi chú nào'**
  String get tripNotesEmpty;

  /// RD-63 · Dòng phụ của tab Ghi chú chưa có dữ liệu.
  ///
  /// In vi, this message translates to:
  /// **'Điều cần nhớ và việc cần làm sẽ nằm ở đây.'**
  String get tripNotesEmptyHint;

  /// RD-63 · Chạm Thêm mô tả khi contract chưa có mô tả chuyến (TASK-052 §11 Q2).
  ///
  /// In vi, this message translates to:
  /// **'Chưa thêm được mô tả. Tính năng sẽ có ở bản sau.'**
  String get itineraryDescriptionUnsupported;

  /// RD-63 · Nhãn nút ba chấm ngay sau chip ngày đang chọn (TASK-052 FR-T052-3).
  ///
  /// In vi, this message translates to:
  /// **'Tuỳ chọn {day}'**
  String itineraryDayOptions(String day);

  /// RD-63 · Nhãn nút cộng nổi góc dưới phải (TASK-052 FR-T052-6).
  ///
  /// In vi, this message translates to:
  /// **'Thêm vào ngày {n}'**
  String itineraryAddToDay(int n);

  /// RD-63l · Mục menu nút cộng.
  ///
  /// In vi, this message translates to:
  /// **'Địa điểm tham quan'**
  String get addMenuAttraction;

  /// RD-63l · Mục menu nút cộng.
  ///
  /// In vi, this message translates to:
  /// **'Tìm tour'**
  String get addMenuTour;

  /// RD-63l · Mục menu nút cộng.
  ///
  /// In vi, this message translates to:
  /// **'Khách sạn, nơi lưu trú'**
  String get addMenuLodging;

  /// RD-63l · Mục menu nút cộng.
  ///
  /// In vi, this message translates to:
  /// **'Nhà hàng'**
  String get addMenuDining;

  /// RD-63l · Mục ghi khoản chi trong menu nút cộng.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiêu'**
  String get addMenuExpense;

  /// RD-18 · Loại nơi ở đầu tấm.
  ///
  /// In vi, this message translates to:
  /// **'Địa điểm'**
  String get placeCategoryAttraction;

  /// RD-18 · Loại nơi ở đầu tấm.
  ///
  /// In vi, this message translates to:
  /// **'Quán ăn'**
  String get placeCategoryDining;

  /// RD-18 · Loại nơi ở đầu tấm.
  ///
  /// In vi, this message translates to:
  /// **'Chỗ ở'**
  String get placeCategoryLodging;

  /// RD-18 · Loại nơi ở đầu tấm.
  ///
  /// In vi, this message translates to:
  /// **'Tour'**
  String get placeCategoryTour;

  /// RD-18 · Đầu tấm.
  ///
  /// In vi, this message translates to:
  /// **'{category} tại {destination}'**
  String placeSheetTitle(String category, String destination);

  /// RD-18, RD-63m · Nhãn nút đóng.
  ///
  /// In vi, this message translates to:
  /// **'Đóng'**
  String get placeSheetClose;

  /// RD-18 · Ô tìm.
  ///
  /// In vi, this message translates to:
  /// **'Nhập tên địa điểm'**
  String get placeSearchHint;

  /// RD-18 · Nhãn nút xoá ô tìm.
  ///
  /// In vi, this message translates to:
  /// **'Xoá chữ đang tìm'**
  String get placeSearchClear;

  /// RD-18 · Chip loại.
  ///
  /// In vi, this message translates to:
  /// **'Tham quan'**
  String get placeChipAttraction;

  /// RD-18 · Chip loại.
  ///
  /// In vi, this message translates to:
  /// **'Ăn uống'**
  String get placeChipDining;

  /// RD-18 · Chip loại.
  ///
  /// In vi, this message translates to:
  /// **'Chỗ ở'**
  String get placeChipLodging;

  /// RD-18 · Chip loại.
  ///
  /// In vi, this message translates to:
  /// **'Tour'**
  String get placeChipTour;

  /// RD-18 · Tiêu đề danh sách.
  ///
  /// In vi, this message translates to:
  /// **'Nơi gợi ý'**
  String get placeSuggestedAttraction;

  /// RD-18 · Tiêu đề danh sách.
  ///
  /// In vi, this message translates to:
  /// **'Quán ăn gợi ý'**
  String get placeSuggestedDining;

  /// RD-18 · Tiêu đề danh sách.
  ///
  /// In vi, this message translates to:
  /// **'Chỗ ở gợi ý'**
  String get placeSuggestedLodging;

  /// RD-18 · Tiêu đề danh sách.
  ///
  /// In vi, this message translates to:
  /// **'Tour gợi ý'**
  String get placeSuggestedTour;

  /// RD-63, RD-18 · Tiêu đề mục nơi chưa xếp giờ. MASTER §7 ghi "Gợi ý chưa xếp giờ", theo mockup (TASK-088 A1).
  ///
  /// In vi, this message translates to:
  /// **'Chưa xếp giờ'**
  String get unscheduledTitle;

  /// RD-63, RD-18 · Dòng phụ dưới tên của nơi chưa xếp giờ.
  ///
  /// In vi, this message translates to:
  /// **'Chọn ngày và giờ để đưa vào lịch'**
  String get unscheduledHint;

  /// RD-63 · Nút ở mỗi dòng nơi chưa xếp giờ.
  ///
  /// In vi, this message translates to:
  /// **'Đưa vào lịch'**
  String get unscheduledAction;

  /// RD-63 · Nhãn đọc của nút "Đưa vào lịch".
  ///
  /// In vi, this message translates to:
  /// **'Đưa {name} vào lịch'**
  String unscheduledActionFor(String name);

  /// RD-63 · Hộp hỏi sau khi vuốt một nơi chưa xếp giờ để xoá (TASK-241).
  ///
  /// In vi, this message translates to:
  /// **'Xoá {name} khỏi Chưa xếp giờ?'**
  String unscheduledRemoveTitle(String name);

  /// RD-18 · Tiêu đề chữ đã tìm.
  ///
  /// In vi, this message translates to:
  /// **'Tìm gần đây'**
  String get placeRecent;

  /// RD-18 · Nút xoá chữ đã tìm.
  ///
  /// In vi, this message translates to:
  /// **'Xoá hết'**
  String get placeRecentClear;

  /// RD-18 · Mới gõ một ký tự (TASK-032 §11 Q7).
  ///
  /// In vi, this message translates to:
  /// **'Nhập ít nhất 2 ký tự để tìm.'**
  String get placeSearchTooShort;

  /// RD-18 · Loại chưa có dữ liệu.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có dữ liệu của {destination}.'**
  String placeNoData(String destination);

  /// RD-18 · Tìm không ra.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy địa điểm phù hợp trong dữ liệu của {destination}.'**
  String placeNotFound(String destination);

  /// RD-18 · Thay tên điểm đến khi không đọc được danh mục.
  ///
  /// In vi, this message translates to:
  /// **'điểm đến này'**
  String get placeThisDestination;

  /// RD-18 · Giờ mở cửa của ngày đang xem.
  ///
  /// In vi, this message translates to:
  /// **'Mở cửa {hours}'**
  String placeOpens(String hours);

  /// RD-18 · Thiếu giờ mở cửa.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có giờ mở cửa'**
  String get placeNoOpeningHours;

  /// RD-18 · Nơi đóng cửa cả ngày đang xem (TASK-032 §11 Q7).
  ///
  /// In vi, this message translates to:
  /// **'Đóng cửa ngày {n}'**
  String placeClosedOnDay(int n);

  /// RD-18 · Giá chỗ ở.
  ///
  /// In vi, this message translates to:
  /// **'{price} một đêm'**
  String placePerNight(String price);

  /// RD-18 · Thiếu thời lượng tham quan.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có thời lượng'**
  String get placeNoDuration;

  /// RD-18 · Nơi đã có trong lịch.
  ///
  /// In vi, this message translates to:
  /// **'Đã có trong ngày {n}'**
  String placeAlreadyInDay(int n);

  /// RD-18 · Nút chân tấm.
  ///
  /// In vi, this message translates to:
  /// **'Ghim vị trí'**
  String get placePin;

  /// RD-18 · Nút chân tấm.
  ///
  /// In vi, this message translates to:
  /// **'Nhập thủ công'**
  String get placeManual;

  /// RD-18c · Máy chủ không có mục chỗ ở cho điểm đến (TASK-166 §11 Q2).
  ///
  /// In vi, this message translates to:
  /// **'Điểm đến này chưa đổi được chỗ ở.'**
  String get placeLodgingNotChangeable;

  /// RD-18 · TASK-032 §11 Q4.
  ///
  /// In vi, this message translates to:
  /// **'Chưa ghim vị trí được. Tính năng sẽ có ở bản sau.'**
  String get placePinUnsupported;

  /// RD-18g · Nút chữ đầu tấm Nhập thủ công (TASK-033).
  ///
  /// In vi, this message translates to:
  /// **'Quay lại tìm kiếm'**
  String get manualBack;

  /// RD-18g · Tiêu đề mục tên.
  ///
  /// In vi, this message translates to:
  /// **'Tên hoạt động'**
  String get manualNameLabel;

  /// RD-18g · Gợi ý trong ô tên.
  ///
  /// In vi, this message translates to:
  /// **'Nhập tên hoạt động'**
  String get manualNameHint;

  /// RD-18g · Chip điền nhanh.
  ///
  /// In vi, this message translates to:
  /// **'Đi dạo'**
  String get manualChipWalk;

  /// RD-18g · Chip điền nhanh.
  ///
  /// In vi, this message translates to:
  /// **'Mua sắm'**
  String get manualChipShop;

  /// RD-18g · Chip điền nhanh.
  ///
  /// In vi, this message translates to:
  /// **'Gặp bạn bè'**
  String get manualChipFriends;

  /// RD-18g · Nút chính, mở tấm Thêm vào chuyến đi của RD-63m.
  ///
  /// In vi, this message translates to:
  /// **'Chọn ngày và giờ'**
  String get manualChooseTime;

  /// RD-63m · Tiêu đề và nút xác nhận.
  ///
  /// In vi, this message translates to:
  /// **'Thêm vào chuyến đi'**
  String get scheduleTitle;

  /// RD-63m · Thẻ chuyến.
  ///
  /// In vi, this message translates to:
  /// **'Chuyến đi'**
  String get scheduleTrip;

  /// RD-63m · Tiêu đề mục.
  ///
  /// In vi, this message translates to:
  /// **'Chọn ngày'**
  String get scheduleChooseDay;

  /// RD-63m · Tiêu đề mục.
  ///
  /// In vi, this message translates to:
  /// **'Giờ bắt đầu'**
  String get scheduleStartTime;

  /// RD-63m · Nhãn nút lùi giờ.
  ///
  /// In vi, this message translates to:
  /// **'Lùi 15 phút'**
  String get scheduleEarlier;

  /// RD-63m · Nhãn nút tiến giờ.
  ///
  /// In vi, this message translates to:
  /// **'Tiến 15 phút'**
  String get scheduleLater;

  /// RD-63m · Tiêu đề mục.
  ///
  /// In vi, this message translates to:
  /// **'Ở lại bao lâu?'**
  String get scheduleStayLength;

  /// RD-18f · Nơi thiếu thời lượng.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có thời lượng tham quan, bạn chọn giúp nhé.'**
  String get scheduleMissingDuration;

  /// RD-63m · Nơi thiếu giờ mở cửa.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có giờ mở cửa — hãy kiểm tra trước khi đi'**
  String get scheduleMissingHours;

  /// RD-63 · Thêm xong.
  ///
  /// In vi, this message translates to:
  /// **'Đã thêm vào {day}'**
  String itineraryAdded(String day);

  /// RD-63 · Lần lưu trước đã vào lịch (TASK-032 §11 Q7).
  ///
  /// In vi, this message translates to:
  /// **'{name} đã được thêm vào {day} lúc {time}.'**
  String itineraryAddedEarlier(String name, String day, String time);

  /// RD-18 · Đọc lại lỗi sau khi đóng tấm (TASK-032 §11 Q7).
  ///
  /// In vi, this message translates to:
  /// **'Chưa rõ {name} đã được thêm hay chưa.'**
  String itineraryAddUnclear(String name);

  /// RD-64 · Dòng đầu khối tổng.
  ///
  /// In vi, this message translates to:
  /// **'{people} người, {days} ngày'**
  String costPeopleDays(int people, int days);

  /// RD-64 · Nhãn khi có khoản thiếu giá.
  ///
  /// In vi, this message translates to:
  /// **'Ước tính chưa đủ'**
  String get costIncomplete;

  /// RD-64 · Cạnh tổng và cạnh dòng ngân sách.
  ///
  /// In vi, this message translates to:
  /// **'Chưa gồm chi phí di chuyển liên tỉnh'**
  String get costNoIntercity;

  /// RD-64 · Tổng không vượt ngân sách.
  ///
  /// In vi, this message translates to:
  /// **'Trong ngân sách'**
  String get costWithinBudget;

  /// RD-64 · Không vượt nhưng chưa gồm liên tỉnh.
  ///
  /// In vi, this message translates to:
  /// **'Phần đã tính nằm trong ngân sách'**
  String get costKnownPartWithinBudget;

  /// RD-64 · Ngân sách còn lại.
  ///
  /// In vi, this message translates to:
  /// **'Còn {amount}'**
  String costRemaining(String amount);

  /// RD-64 · Tổng vượt ngân sách.
  ///
  /// In vi, this message translates to:
  /// **'Vượt ngân sách {amount}'**
  String costOverBudget(String amount);

  /// RD-64 · Mức ngân sách khi vượt.
  ///
  /// In vi, this message translates to:
  /// **'Ngân sách {amount}'**
  String costBudget(String amount);

  /// RD-64 · Nhãn nút bút, mở RD-31.
  ///
  /// In vi, this message translates to:
  /// **'Sửa ngân sách'**
  String get costEditBudget;

  /// RD-64 · Chuyến chưa có số người.
  ///
  /// In vi, this message translates to:
  /// **'Tạm tính 1 người'**
  String get costAssumedOneTraveler;

  /// RD-64 · Dòng phụ, chạm mở RD-31.
  ///
  /// In vi, this message translates to:
  /// **'Nhập số người để tính đúng hơn'**
  String get costEnterTravelers;

  /// RD-64 · Tên nhóm.
  ///
  /// In vi, this message translates to:
  /// **'Di chuyển'**
  String get costGroupTransport;

  /// RD-64 · Tên nhóm.
  ///
  /// In vi, this message translates to:
  /// **'Lưu trú'**
  String get costGroupLodging;

  /// RD-64 · Tên nhóm.
  ///
  /// In vi, this message translates to:
  /// **'Ăn uống'**
  String get costGroupDining;

  /// RD-64 · Tên nhóm.
  ///
  /// In vi, this message translates to:
  /// **'Vé tham quan'**
  String get costGroupTickets;

  /// RD-64 · Tên nhóm.
  ///
  /// In vi, this message translates to:
  /// **'Gửi xe'**
  String get costGroupParking;

  /// RD-64 · Tên nhóm.
  ///
  /// In vi, this message translates to:
  /// **'Dự phòng'**
  String get costGroupContingency;

  /// RD-64 · Nhóm chưa biết khoản nào, thay cho số tiền.
  ///
  /// In vi, this message translates to:
  /// **'chưa gồm'**
  String get costNotIncluded;

  /// RD-64 · Nhóm mới biết một phần.
  ///
  /// In vi, this message translates to:
  /// **'Có khoản chưa gồm'**
  String get costPartial;

  /// RD-64 · Cách tính của Lưu trú, Ăn uống.
  ///
  /// In vi, this message translates to:
  /// **'Tính theo lựa chọn dùng để tính chi phí'**
  String get costBasedOnTopChoice;

  /// RD-64 · Cách tính của Di chuyển.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tính đường từ nhà tới điểm đến và về.'**
  String get costTransportNote;

  /// RD-64 · Cách tính của Dự phòng.
  ///
  /// In vi, this message translates to:
  /// **'10% các khoản đã biết, làm tròn lên 1.000 đ.'**
  String get costContingencyNote;

  /// RD-64 · Nguồn không có ngày cập nhật.
  ///
  /// In vi, this message translates to:
  /// **'Nguồn: {name}'**
  String costSource(String name);

  /// RD-64 · Nguồn có ngày cập nhật.
  ///
  /// In vi, this message translates to:
  /// **'Nguồn: {name}, cập nhật {date}'**
  String costSourceUpdated(String name, String date);

  /// RD-64 · Đọc lại bị lỗi, còn số cũ.
  ///
  /// In vi, this message translates to:
  /// **'Chi phí có thể đã cũ.'**
  String get costStale;

  /// RD-64 · Lịch chưa có chi phí.
  ///
  /// In vi, this message translates to:
  /// **'Chi phí ước tính: chưa xác định'**
  String get costUndetermined;

  /// RD-64 · Chân màn.
  ///
  /// In vi, this message translates to:
  /// **'Chi phí ước tính, không phải giá đặt dịch vụ.'**
  String get costFootnote;

  /// Cộng đồng · TASK-089.
  ///
  /// In vi, this message translates to:
  /// **'Thích'**
  String get communityLike;

  /// Cộng đồng · TASK-089.
  ///
  /// In vi, this message translates to:
  /// **'Lưu'**
  String get communitySave;

  /// Cộng đồng · TASK-089.
  ///
  /// In vi, this message translates to:
  /// **'Gửi cho bạn bè'**
  String get communitySend;

  /// Cộng đồng · TASK-089.
  ///
  /// In vi, this message translates to:
  /// **'Tuỳ chọn'**
  String get communityOptions;

  /// Cộng đồng · TASK-089.
  ///
  /// In vi, this message translates to:
  /// **'Theo dõi'**
  String get communityFollow;

  /// Cộng đồng · TASK-089.
  ///
  /// In vi, this message translates to:
  /// **'Đang theo dõi'**
  String get communityFollowing;

  /// Cộng đồng · TASK-089.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn tác'**
  String get communityUndo;

  /// Cộng đồng · TASK-089.
  ///
  /// In vi, this message translates to:
  /// **'Ẩn bài này'**
  String get communityHidePost;

  /// Cộng đồng · TASK-089.
  ///
  /// In vi, this message translates to:
  /// **'Đã ẩn bài này'**
  String get communityPostHidden;

  /// Cộng đồng · TASK-089.
  ///
  /// In vi, this message translates to:
  /// **'Báo cáo'**
  String get communityReport;

  /// Cộng đồng · TASK-089.
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi báo cáo'**
  String get communityReportSent;

  /// Cộng đồng · TASK-089.
  ///
  /// In vi, this message translates to:
  /// **'Giả làm người khác'**
  String get communityReportImpersonation;

  /// Cộng đồng · TASK-089.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung xúc phạm hoặc phản cảm'**
  String get communityReportOffensive;

  /// Cộng đồng · TASK-089.
  ///
  /// In vi, this message translates to:
  /// **'Quảng cáo, làm phiền'**
  String get communityReportSpam;

  /// Cộng đồng · TASK-089.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin sai về địa điểm'**
  String get communityReportWrongPlace;

  /// Cộng đồng · TASK-089.
  ///
  /// In vi, this message translates to:
  /// **'Đóng'**
  String get communityClose;

  /// Cộng đồng · TASK-089.
  ///
  /// In vi, this message translates to:
  /// **'Báo cáo bài này?'**
  String get communityReportPostTitle;

  /// Cộng đồng · TASK-089.
  ///
  /// In vi, this message translates to:
  /// **'Chưa làm được. Bạn thử lại nhé.'**
  String get communityActionFailed;

  /// Cộng đồng · TASK-089.
  ///
  /// In vi, this message translates to:
  /// **'Tính năng này sẽ có ở bản sau.'**
  String get communityUnsupported;

  /// Cộng đồng · TASK-089.
  ///
  /// In vi, this message translates to:
  /// **'Ẩn bài của {name}'**
  String communityHideAuthor(String name);

  /// Cộng đồng · TASK-089.
  ///
  /// In vi, this message translates to:
  /// **'Đã ẩn mọi bài của {name}'**
  String communityAuthorHidden(String name);

  /// Cộng đồng · TASK-089.
  ///
  /// In vi, this message translates to:
  /// **'Bài của {name} sẽ được gửi đi kiểm duyệt. Người đăng không biết ai báo cáo.'**
  String communityReportPostBody(String name);

  /// Tiêu đề màn · TASK-089.
  ///
  /// In vi, this message translates to:
  /// **'Khám phá'**
  String get exploreTitle;

  /// Khám phá · TASK-161.
  ///
  /// In vi, this message translates to:
  /// **'Gần bạn'**
  String get exploreTabNearby;

  /// Khám phá · TASK-161.
  ///
  /// In vi, this message translates to:
  /// **'Đang xem bài ở {city} theo chuyến đang đi.'**
  String exploreTripCity(String city);

  /// Khám phá · TASK-161.
  ///
  /// In vi, this message translates to:
  /// **'Bật vị trí'**
  String get exploreLocationEnable;

  /// Khám phá · TASK-161.
  ///
  /// In vi, this message translates to:
  /// **'Bật vị trí để xem bài quanh bạn. Khi có chuyến đang đi, tab này hiện bài ở thành phố của chuyến.'**
  String get exploreLocationEmpty;

  /// Khám phá · TASK-161.
  ///
  /// In vi, this message translates to:
  /// **'Dùng vị trí để xem bài quanh bạn'**
  String get exploreLocationTitle;

  /// Khám phá · TASK-161.
  ///
  /// In vi, this message translates to:
  /// **'App đọc vị trí gần đúng một lần khi bạn mở tab này, không lưu lại. Bạn tắt được ở Quyền riêng tư.'**
  String get exploreLocationBody;

  /// Khám phá · TASK-161.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục'**
  String get exploreLocationContinue;

  /// Khám phá · TASK-161.
  ///
  /// In vi, this message translates to:
  /// **'Để sau'**
  String get exploreLocationLater;

  /// Khám phá · TASK-090.
  ///
  /// In vi, this message translates to:
  /// **'Dành cho bạn'**
  String get exploreTabForYou;

  /// Khám phá · TASK-090.
  ///
  /// In vi, this message translates to:
  /// **'Bạn bè'**
  String get exploreTabFollowing;

  /// Khám phá · TASK-090.
  ///
  /// In vi, this message translates to:
  /// **'Bản đồ'**
  String get exploreMap;

  /// Khám phá · TASK-090.
  ///
  /// In vi, this message translates to:
  /// **'Tìm'**
  String get exploreSearch;

  /// Khám phá · TASK-090.
  ///
  /// In vi, this message translates to:
  /// **'Hết bài để xem'**
  String get exploreEmptyTitle;

  /// Khám phá · TASK-090.
  ///
  /// In vi, this message translates to:
  /// **'Không còn bài nào quanh {city}.'**
  String exploreEmptyNearby(String city);

  /// Khám phá · TASK-090.
  ///
  /// In vi, this message translates to:
  /// **'Check-in và chuyến đi công khai của mọi người sẽ hiện ở đây.'**
  String get exploreEmptyForYou;

  /// Khám phá · TASK-090.
  ///
  /// In vi, this message translates to:
  /// **'Bạn bè chưa có bài nào'**
  String get exploreEmptyFollowingTitle;

  /// Khám phá · TASK-090.
  ///
  /// In vi, this message translates to:
  /// **'Những người bạn theo dõi chưa chia sẻ check-in hay lịch trình công khai. Theo dõi thêm người để tab này có nội dung.'**
  String get exploreEmptyFollowingBody;

  /// Khám phá · TASK-090.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã xem hết bài'**
  String get exploreEnd;

  /// Khám phá · TASK-090.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tải được thêm bài.'**
  String get exploreMoreFailed;

  /// Thẻ bài · TASK-090.
  ///
  /// In vi, this message translates to:
  /// **'{time}, {date}'**
  String postCardWhenAt(String time, String date);

  /// Thẻ bài · TASK-090.
  ///
  /// In vi, this message translates to:
  /// **'Chia sẻ chuyến đi · {date}'**
  String postCardSharedTrip(String date);

  /// Thẻ bài · TASK-090.
  ///
  /// In vi, this message translates to:
  /// **'Tuỳ chọn bài của {name}'**
  String postCardOptions(String name);

  /// Thẻ bài · TASK-090.
  ///
  /// In vi, this message translates to:
  /// **'Mở ảnh {index} của {name}'**
  String postCardOpenPhoto(int index, String name);

  /// Thẻ bài · TASK-090.
  ///
  /// In vi, this message translates to:
  /// **'{distance} km'**
  String postCardDistance(String distance);

  /// Thẻ bài · TASK-090.
  ///
  /// In vi, this message translates to:
  /// **'{count} ngày'**
  String postCardDays(int count);

  /// Thẻ bài · TASK-090.
  ///
  /// In vi, this message translates to:
  /// **'{count} điểm dừng'**
  String postCardStops(int count);

  /// Thẻ bài · TASK-090.
  ///
  /// In vi, this message translates to:
  /// **'{count} người'**
  String postCardPeople(int count);

  /// Thẻ bài · TASK-090.
  ///
  /// In vi, this message translates to:
  /// **'Vị trí của bài'**
  String get postCardLocation;

  /// Thẻ bài · TASK-090.
  ///
  /// In vi, this message translates to:
  /// **'Đã xác thực vị trí'**
  String get postCardVerified;

  /// Thẻ bài · TASK-090.
  ///
  /// In vi, this message translates to:
  /// **'Chưa xác thực vị trí'**
  String get postCardUnverified;

  /// Thẻ bài · TASK-090.
  ///
  /// In vi, this message translates to:
  /// **'Bình luận'**
  String get postCardComments;

  /// Thẻ bài · TASK-090.
  ///
  /// In vi, this message translates to:
  /// **'Dịch sang tiếng Việt'**
  String get postCardTranslate;

  /// Thẻ bài · TASK-090.
  ///
  /// In vi, this message translates to:
  /// **'Đã dịch từ {language}'**
  String postCardTranslatedFrom(String language);

  /// Thẻ bài · TASK-090.
  ///
  /// In vi, this message translates to:
  /// **'Xem bản gốc'**
  String get postCardShowOriginal;

  /// Tiêu đề màn · TASK-089.
  ///
  /// In vi, this message translates to:
  /// **'Bình luận'**
  String get postTitle;

  /// RD-09 · TASK-091.
  ///
  /// In vi, this message translates to:
  /// **'Đóng'**
  String get postClose;

  /// RD-09 · TASK-091.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại'**
  String get postBack;

  /// RD-09 · TASK-091.
  ///
  /// In vi, this message translates to:
  /// **'Thích bài'**
  String get postLikeLabel;

  /// RD-09 · TASK-091.
  ///
  /// In vi, this message translates to:
  /// **'Báo cáo bài'**
  String get postReportLabel;

  /// RD-09 · TASK-091.
  ///
  /// In vi, this message translates to:
  /// **'Bình luận, {count}'**
  String postCommentsButton(int count);

  /// RD-09 · TASK-091.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh chụp tại {place}'**
  String postPhotoLabel(String place);

  /// RD-09 · TASK-091.
  ///
  /// In vi, this message translates to:
  /// **'Địa chỉ: chưa xác định'**
  String get postAddressUnknown;

  /// RD-09 · TASK-091.
  ///
  /// In vi, this message translates to:
  /// **'{km} km'**
  String postDistance(String km);

  /// RD-09 · TASK-091.
  ///
  /// In vi, this message translates to:
  /// **'({count})'**
  String postRatingCount(String count);

  /// RD-09 · TASK-091.
  ///
  /// In vi, this message translates to:
  /// **'Điểm {name} chấm'**
  String postMarksLabel(String name);

  /// RD-09 · TASK-091.
  ///
  /// In vi, this message translates to:
  /// **'Đồ ăn'**
  String get postMarkFood;

  /// RD-09 · TASK-091.
  ///
  /// In vi, this message translates to:
  /// **'Giá cả'**
  String get postMarkPrice;

  /// RD-09 · TASK-091.
  ///
  /// In vi, this message translates to:
  /// **'Không gian'**
  String get postMarkSpace;

  /// RD-09 · TASK-091.
  ///
  /// In vi, this message translates to:
  /// **'Dịch vụ'**
  String get postMarkService;

  /// RD-09, ngày đi khi khác ngày đăng · TASK-188.
  ///
  /// In vi, this message translates to:
  /// **'Đi ngày {date}'**
  String postVisitedOn(String date);

  /// RD-09, chi phí của bài check-in · TASK-188.
  ///
  /// In vi, this message translates to:
  /// **'Đã chi {amount}'**
  String postSpent(String amount);

  /// Ai xem được bài check-in · TASK-188.
  ///
  /// In vi, this message translates to:
  /// **'Công khai'**
  String get postAudiencePublic;

  /// Ai xem được bài check-in · TASK-188.
  ///
  /// In vi, this message translates to:
  /// **'Bạn bè'**
  String get postAudienceFollowers;

  /// Ai xem được bài check-in · TASK-188.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ mình tôi'**
  String get postAudiencePrivate;

  /// RD-09 · TASK-091.
  ///
  /// In vi, this message translates to:
  /// **'Bài này không còn nữa'**
  String get postGone;

  /// RD-09 · TASK-091.
  ///
  /// In vi, this message translates to:
  /// **'Thêm vào chuyến đi'**
  String get postAddToTrip;

  /// RD-09 · TASK-091.
  ///
  /// In vi, this message translates to:
  /// **'Thêm vào chuyến nào?'**
  String get postPickTripTitle;

  /// RD-09 · TASK-091.
  ///
  /// In vi, this message translates to:
  /// **'Đã có nơi này'**
  String get postTripHasPlace;

  /// RD-09 · TASK-091.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chưa có chuyến nào sắp đi.'**
  String get postNoTrips;

  /// RD-09 · TASK-091.
  ///
  /// In vi, this message translates to:
  /// **'Lên lịch với AI'**
  String get postPlanWithAi;

  /// RD-09 · TASK-091.
  ///
  /// In vi, this message translates to:
  /// **'Đã thêm vào chuyến {trip}, phần Chưa xếp giờ'**
  String postPlaceAdded(String trip);

  /// RD-09 · TASK-091.
  ///
  /// In vi, this message translates to:
  /// **'Gửi cho ai?'**
  String get postSendTitle;

  /// RD-09 · TASK-091.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có ai để gửi.'**
  String get postSendEmpty;

  /// RD-09 · TASK-091.
  ///
  /// In vi, this message translates to:
  /// **'Gửi'**
  String get postSend;

  /// RD-09 · TASK-091.
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi cho {name}'**
  String postSentOne(String name);

  /// RD-09f · TASK-240.
  ///
  /// In vi, this message translates to:
  /// **'Gửi cho {count} người'**
  String postSendCount(int count);

  /// RD-09f · TASK-240.
  ///
  /// In vi, this message translates to:
  /// **'Lưu và gửi'**
  String get postSendSave;

  /// RD-09f · TASK-240.
  ///
  /// In vi, this message translates to:
  /// **'Lưu và gửi cho {count} người'**
  String postSendSaveCount(int count);

  /// RD-09f · TASK-240.
  ///
  /// In vi, this message translates to:
  /// **'Cần lưu nơi này trước khi gửi. Nơi này sẽ nằm trong Đã lưu của bạn.'**
  String get postSendSaveNote;

  /// RD-09f · TASK-240.
  ///
  /// In vi, this message translates to:
  /// **'Thêm lời nhắn'**
  String get postSendMessage;

  /// RD-09f · TASK-240.
  ///
  /// In vi, this message translates to:
  /// **'Mỗi lần gửi được tối đa {count} người.'**
  String postSendLimit(int count);

  /// RD-09f · TASK-240.
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi cho {count} người'**
  String postSentCount(int count);

  /// RD-09f · TASK-240.
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi'**
  String get postSentRow;

  /// RD-09f · TASK-240.
  ///
  /// In vi, this message translates to:
  /// **'Chưa gửi được'**
  String get postNotSentRow;

  /// RD-09f · TASK-240.
  ///
  /// In vi, this message translates to:
  /// **'Chưa gửi được cho {names}.'**
  String postNotSent(String names);

  /// RD-09f · TASK-240.
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi cho {count} người. Chưa gửi được cho {names}.'**
  String postSentSome(int count, String names);

  /// RD-09 · TASK-091.
  ///
  /// In vi, this message translates to:
  /// **'{count} bình luận'**
  String commentCountTitle(int count);

  /// RD-09 · TASK-091.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có bình luận nào'**
  String get commentEmptyTitle;

  /// RD-09 · TASK-091.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có bình luận nào.'**
  String get commentEmptyLine;

  /// RD-09 · TASK-091.
  ///
  /// In vi, this message translates to:
  /// **'Trả lời'**
  String get commentReply;

  /// RD-09 · TASK-091.
  ///
  /// In vi, this message translates to:
  /// **'Xoá'**
  String get commentDelete;

  /// RD-09 · TASK-091.
  ///
  /// In vi, this message translates to:
  /// **'Đã xoá bình luận'**
  String get commentDeleted;

  /// RD-09 · TASK-091.
  ///
  /// In vi, this message translates to:
  /// **'Thích bình luận của {name}'**
  String commentLikeLabel(String name);

  /// RD-09 · TASK-091.
  ///
  /// In vi, this message translates to:
  /// **'Viết bình luận'**
  String get commentHint;

  /// RD-09 · TASK-091.
  ///
  /// In vi, this message translates to:
  /// **'Gửi'**
  String get commentSend;

  /// RD-09 · TASK-091.
  ///
  /// In vi, this message translates to:
  /// **'Trả lời {name}'**
  String commentReplyingTo(String name);

  /// RD-09 · TASK-091.
  ///
  /// In vi, this message translates to:
  /// **'Trả lời bình luận của bạn'**
  String get commentReplyingToMine;

  /// RD-09 · TASK-091.
  ///
  /// In vi, this message translates to:
  /// **'Thôi trả lời'**
  String get commentStopReply;

  /// RD-09 · TASK-091.
  ///
  /// In vi, this message translates to:
  /// **'Vừa xong'**
  String get commentJustNow;

  /// RD-09 · TASK-091.
  ///
  /// In vi, this message translates to:
  /// **'{day} thg {month}'**
  String commentDate(int day, int month);

  /// RD-09 · TASK-091.
  ///
  /// In vi, this message translates to:
  /// **'{time}, {date}'**
  String commentDateTime(String time, String date);

  /// RD-09 · TASK-091.
  ///
  /// In vi, this message translates to:
  /// **'Báo cáo bình luận này?'**
  String get commentReportTitle;

  /// RD-09 · TASK-091.
  ///
  /// In vi, this message translates to:
  /// **'Bình luận sẽ được gửi đi kiểm duyệt và ẩn khỏi máy bạn. Người viết không biết ai báo cáo.'**
  String get commentReportBody;

  /// Tiêu đề màn · TASK-089.
  ///
  /// In vi, this message translates to:
  /// **'Trang cá nhân'**
  String get personTitle;

  /// RD-08 · TASK-092.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại'**
  String get personBack;

  /// RD-08 · TASK-092.
  ///
  /// In vi, this message translates to:
  /// **'Đang theo dõi bạn'**
  String get personFollowsYou;

  /// RD-08 · TASK-092.
  ///
  /// In vi, this message translates to:
  /// **'người theo dõi'**
  String get personFollowerUnit;

  /// RD-08 · TASK-092.
  ///
  /// In vi, this message translates to:
  /// **'lượt thích'**
  String get personLikeUnit;

  /// RD-08 · TASK-092.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản riêng tư'**
  String get personPrivate;

  /// RD-08 · TASK-092.
  ///
  /// In vi, this message translates to:
  /// **'Nhắn tin'**
  String get personMessage;

  /// RD-08 · TASK-092.
  ///
  /// In vi, this message translates to:
  /// **'Đi cùng bạn'**
  String get personTogetherNow;

  /// RD-08 · TASK-092.
  ///
  /// In vi, this message translates to:
  /// **'Từng đi cùng bạn'**
  String get personTogetherPast;

  /// RD-08 · TASK-092.
  ///
  /// In vi, this message translates to:
  /// **'Chuyến {city}'**
  String personTogetherOne(String city);

  /// RD-08 · TASK-092.
  ///
  /// In vi, this message translates to:
  /// **'{count} chuyến, gần nhất là {city}'**
  String personTogetherMany(int count, String city);

  /// RD-08 · TASK-092.
  ///
  /// In vi, this message translates to:
  /// **'Đã tới {count} thành phố'**
  String personVisited(int count);

  /// RD-08 · TASK-168: thanh trên bản đồ lớn.
  ///
  /// In vi, this message translates to:
  /// **'{name} · {count} thành phố'**
  String personMapTitle(String name, int count);

  /// RD-08 · TASK-092.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả'**
  String get personTabAll;

  /// RD-08 · TASK-092.
  ///
  /// In vi, this message translates to:
  /// **'{count, plural, =0{Check-in} other{Check-in {count}}}'**
  String personTabCheckins(int count);

  /// RD-08 · TASK-092.
  ///
  /// In vi, this message translates to:
  /// **'{count, plural, =0{Chuyến đi} other{Chuyến đi {count}}}'**
  String personTabTrips(int count);

  /// RD-08 · TASK-092.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có bài công khai'**
  String get personEmptyTitle;

  /// RD-08 · TASK-092.
  ///
  /// In vi, this message translates to:
  /// **'Theo dõi để thấy bài mới của {name}.'**
  String personEmptyFollow(String name);

  /// RD-08 · TASK-092.
  ///
  /// In vi, this message translates to:
  /// **'Khi {name} đăng bài, bạn sẽ thấy ở tab Bạn bè.'**
  String personEmptyFollowing(String name);

  /// RD-08 · TASK-092.
  ///
  /// In vi, this message translates to:
  /// **'{name} chưa chia sẻ check-in nào.'**
  String personNoCheckins(String name);

  /// RD-08 · TASK-092.
  ///
  /// In vi, this message translates to:
  /// **'{name} chưa chia sẻ chuyến đi nào.'**
  String personNoTrips(String name);

  /// RD-08 · TASK-092. RD-03o · TASK-187.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy người này'**
  String get personNotFound;

  /// RD-03 · Nhãn icon bạn bè; RD-03o · câu chính khi chưa tìm (TASK-187).
  ///
  /// In vi, this message translates to:
  /// **'Tìm bạn bè'**
  String get findPersonTitle;

  /// RD-03o · Câu phụ khi chưa tìm (TASK-187).
  ///
  /// In vi, this message translates to:
  /// **'Gõ tên hoặc tên người dùng của bạn mình, như hoai_an. Tài khoản riêng tư thì phải gõ đủ tên người dùng.'**
  String get findPersonGuide;

  /// RD-03o · Chữ mờ và nhãn đọc của ô tìm (TASK-187).
  ///
  /// In vi, this message translates to:
  /// **'Tên hoặc tên người dùng'**
  String get findPersonField;

  /// RD-03o · Câu báo dưới ô khi bấm Tìm mà chưa đủ chữ (TASK-187).
  ///
  /// In vi, this message translates to:
  /// **'Cần ít nhất 2 ký tự'**
  String get findPersonTooShort;

  /// RD-03o · Câu phụ khi không thấy (TASK-187).
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra lại tên người dùng rồi tìm lại.'**
  String get findPersonNotFoundBody;

  /// RD-08 · TASK-092.
  ///
  /// In vi, this message translates to:
  /// **'Chia sẻ chuyến đi · {date}'**
  String personSharedKind(String date);

  /// RD-08 · TASK-092.
  ///
  /// In vi, this message translates to:
  /// **'Ngày'**
  String get personTripDays;

  /// RD-08 · TASK-092.
  ///
  /// In vi, this message translates to:
  /// **'Điểm dừng'**
  String get personTripStops;

  /// RD-08 · TASK-092.
  ///
  /// In vi, this message translates to:
  /// **'Người'**
  String get personTripPeople;

  /// RD-08 · TASK-092.
  ///
  /// In vi, this message translates to:
  /// **'Mời vào chuyến đi'**
  String get personMenuInvite;

  /// RD-08 · TASK-092.
  ///
  /// In vi, this message translates to:
  /// **'Hiện lại bài của {name}'**
  String personMenuShow(String name);

  /// RD-08 · TASK-092.
  ///
  /// In vi, this message translates to:
  /// **'Chặn {name}'**
  String personMenuBlock(String name);

  /// RD-08 · TASK-092.
  ///
  /// In vi, this message translates to:
  /// **'Đã ẩn bài của {name} khỏi bảng tin'**
  String personHidden(String name);

  /// RD-08 · TASK-092.
  ///
  /// In vi, this message translates to:
  /// **'Bài của {name} sẽ hiện lại ở bảng tin'**
  String personShown(String name);

  /// RD-08 · TASK-092.
  ///
  /// In vi, this message translates to:
  /// **'Mời {name} đi cùng'**
  String personInviteTitle(String name);

  /// RD-08 · TASK-092.
  ///
  /// In vi, this message translates to:
  /// **'Đồng ý rồi mới xem và sửa được lịch trình'**
  String get personInviteSubtitle;

  /// RD-08 · TASK-092.
  ///
  /// In vi, this message translates to:
  /// **'Đã tham gia'**
  String get personInviteJoined;

  /// RD-08 · TASK-092.
  ///
  /// In vi, this message translates to:
  /// **'Đã mời, đang chờ trả lời'**
  String get personInvitePending;

  /// RD-08 · TASK-092.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chưa có chuyến nào sắp đi.'**
  String get personInviteEmpty;

  /// RD-08 · TASK-092.
  ///
  /// In vi, this message translates to:
  /// **'Lên lịch với AI'**
  String get personInvitePlan;

  /// RD-08 · TASK-092.
  ///
  /// In vi, this message translates to:
  /// **'Đã mời {name} vào chuyến {city}'**
  String personInvited(String name, String city);

  /// RD-08 · TASK-092.
  ///
  /// In vi, this message translates to:
  /// **'Chặn {name}?'**
  String personBlockTitle(String name);

  /// RD-08 · TASK-092.
  ///
  /// In vi, this message translates to:
  /// **'Hai bạn sẽ không thấy trang, bài và không nhắn tin cho nhau. {name} không được báo.'**
  String personBlockBody(String name);

  /// RD-08 · TASK-092.
  ///
  /// In vi, this message translates to:
  /// **'Chuyến đang đi chung vẫn giữ nguyên.'**
  String get personBlockKeepTrips;

  /// RD-08 · TASK-092.
  ///
  /// In vi, this message translates to:
  /// **'Chặn'**
  String get personBlockConfirm;

  /// RD-08 · TASK-092.
  ///
  /// In vi, this message translates to:
  /// **'Đã chặn {name}'**
  String personBlocked(String name);

  /// RD-08 · TASK-092.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã chặn {name}'**
  String personBlockedTitle(String name);

  /// RD-08 · TASK-092.
  ///
  /// In vi, this message translates to:
  /// **'Hai bạn không thấy bài của nhau.'**
  String get personBlockedBody;

  /// RD-08 · TASK-092.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ chặn'**
  String get personUnblock;

  /// RD-08 · TASK-092.
  ///
  /// In vi, this message translates to:
  /// **'Đã bỏ chặn {name}'**
  String personUnblocked(String name);

  /// RD-08 · TASK-092.
  ///
  /// In vi, this message translates to:
  /// **'Báo cáo {name}'**
  String personReportTitle(String name);

  /// RD-08 · TASK-092.
  ///
  /// In vi, this message translates to:
  /// **'Người này không biết ai báo cáo'**
  String get personReportSubtitle;

  /// Tiêu đề màn · TASK-089.
  ///
  /// In vi, this message translates to:
  /// **'Chuyến được chia sẻ'**
  String get sharedTripTitle;

  /// RD-10 · TASK-093.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại'**
  String get sharedTripBack;

  /// RD-10 · TASK-093.
  ///
  /// In vi, this message translates to:
  /// **'Chia sẻ'**
  String get sharedTripShare;

  /// RD-10 · TASK-093.
  ///
  /// In vi, this message translates to:
  /// **'Ẩn chuyến này'**
  String get sharedTripHide;

  /// RD-10 · TASK-093.
  ///
  /// In vi, this message translates to:
  /// **'Đã ẩn chuyến này'**
  String get sharedTripHidden;

  /// RD-10 · TASK-093.
  ///
  /// In vi, this message translates to:
  /// **'Ngày'**
  String get sharedTripDays;

  /// RD-10 · TASK-093.
  ///
  /// In vi, this message translates to:
  /// **'Điểm dừng'**
  String get sharedTripStops;

  /// RD-10 · TASK-093.
  ///
  /// In vi, this message translates to:
  /// **'Người'**
  String get sharedTripPeople;

  /// RD-10 · TASK-093.
  ///
  /// In vi, this message translates to:
  /// **'{from} – {to}'**
  String sharedTripDateRange(String from, String to);

  /// RD-10 · TASK-093.
  ///
  /// In vi, this message translates to:
  /// **'Ước tính {amount}'**
  String sharedTripEstimate(String amount);

  /// RD-10 · TASK-093.
  ///
  /// In vi, this message translates to:
  /// **'Bạn'**
  String get sharedTripYou;

  /// RD-10 · TASK-093.
  ///
  /// In vi, this message translates to:
  /// **'Bình luận, {count}'**
  String sharedTripCommentsCount(int count);

  /// RD-10 · TASK-093.
  ///
  /// In vi, this message translates to:
  /// **'{count} lượt dùng'**
  String sharedTripUses(int count);

  /// RD-10 · TASK-093.
  ///
  /// In vi, this message translates to:
  /// **'{count} lượt xem'**
  String sharedTripViews(int count);

  /// RD-10 · TASK-093.
  ///
  /// In vi, this message translates to:
  /// **'Dịch sang tiếng Việt'**
  String get sharedTripTranslate;

  /// RD-10 · TASK-093.
  ///
  /// In vi, this message translates to:
  /// **'Xem bản gốc'**
  String get sharedTripOriginal;

  /// RD-10 · TASK-093.
  ///
  /// In vi, this message translates to:
  /// **'Video'**
  String get sharedTripVideo;

  /// RD-10 · TASK-093.
  ///
  /// In vi, this message translates to:
  /// **'Bản đồ'**
  String get sharedTripMap;

  /// RD-10 · TASK-093.
  ///
  /// In vi, this message translates to:
  /// **'Dùng lịch này'**
  String get sharedTripUse;

  /// RD-10 · TASK-093.
  ///
  /// In vi, this message translates to:
  /// **'Mở lịch trình'**
  String get sharedTripOpenItinerary;

  /// RD-10 · TASK-093.
  ///
  /// In vi, this message translates to:
  /// **'{count} điểm dừng theo loại'**
  String sharedTripStopKinds(int count);

  /// RD-10 · TASK-093.
  ///
  /// In vi, this message translates to:
  /// **'{type, select, dining{Ăn uống} lodging{Chỗ ở} beach{Bãi biển} attraction{Điểm đến} shopping{Mua sắm} spiritual{Tâm linh} nature{Thiên nhiên} entertainment{Giải trí} other{Khác}}'**
  String sharedTripStopType(String type);

  /// RD-10 · TASK-093.
  ///
  /// In vi, this message translates to:
  /// **'Câu chuyện'**
  String get sharedTripStory;

  /// RD-10 · TASK-093.
  ///
  /// In vi, this message translates to:
  /// **'Lịch trình gọn'**
  String get sharedTripBrief;

  /// RD-10 · TASK-093.
  ///
  /// In vi, this message translates to:
  /// **'Ngày {day}'**
  String sharedTripDayTitle(int day);

  /// RD-10 · TASK-093.
  ///
  /// In vi, this message translates to:
  /// **'NGÀY'**
  String get sharedTripStamp;

  /// RD-10 · TASK-093.
  ///
  /// In vi, this message translates to:
  /// **'{day, select, 1{Thứ hai} 2{Thứ ba} 3{Thứ tư} 4{Thứ năm} 5{Thứ sáu} 6{Thứ bảy} other{Chủ nhật}}'**
  String sharedTripWeekday(String day);

  /// RD-10 · TASK-093.
  ///
  /// In vi, this message translates to:
  /// **'{weekday}, {date}'**
  String sharedTripDayDate(String weekday, String date);

  /// RD-10 · TASK-093.
  ///
  /// In vi, this message translates to:
  /// **'{count} điểm dừng, {from} – {to}'**
  String sharedTripDaySummary(int count, String from, String to);

  /// RD-10 · TASK-093.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có hoạt động'**
  String get sharedTripDayEmpty;

  /// RD-10 · TASK-093.
  ///
  /// In vi, this message translates to:
  /// **'Nghỉ đêm: {name}'**
  String sharedTripLodging(String name);

  /// RD-10 · TASK-093.
  ///
  /// In vi, this message translates to:
  /// **'Bình luận'**
  String get sharedTripComments;

  /// RD-10 · TASK-093.
  ///
  /// In vi, this message translates to:
  /// **'Chuyến này không còn lịch trình.'**
  String get sharedTripNoItinerary;

  /// RD-10 · TASK-093.
  ///
  /// In vi, this message translates to:
  /// **'Ước tính chưa đủ'**
  String get sharedTripCostIncomplete;

  /// RD-10 · TASK-093.
  ///
  /// In vi, this message translates to:
  /// **'Chọn ngày đi.'**
  String get sharedTripDateRequired;

  /// RD-10 · TASK-093.
  ///
  /// In vi, this message translates to:
  /// **'Nhập ngân sách cả chuyến.'**
  String get sharedTripBudgetRequired;

  /// RD-10 · TASK-093.
  ///
  /// In vi, this message translates to:
  /// **'Chuyến này không còn được chia sẻ'**
  String get sharedTripGone;

  /// RD-10 mở từ link, câu phụ khi link không còn dùng được · TASK-195.
  ///
  /// In vi, this message translates to:
  /// **'Chuyến này đã đổi link hoặc không còn chia sẻ. Bạn xin người gửi link mới nhé.'**
  String get sharedTripLinkGoneDetail;

  /// RD-10 · TASK-093.
  ///
  /// In vi, this message translates to:
  /// **'Đóng'**
  String get sharedTripClose;

  /// RD-10 · TASK-093.
  ///
  /// In vi, this message translates to:
  /// **'Chép nguyên lịch'**
  String get sharedTripCopy;

  /// RD-10 · TASK-093.
  ///
  /// In vi, this message translates to:
  /// **'Thành chuyến của bạn, sửa thoải mái'**
  String get sharedTripCopyHint;

  /// RD-10 · TASK-093.
  ///
  /// In vi, this message translates to:
  /// **'Mở chuyến đã chép'**
  String get sharedTripOpenCopy;

  /// RD-10 · TASK-093.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã chép lịch này'**
  String get sharedTripOpenCopyHint;

  /// RD-10 · TASK-093.
  ///
  /// In vi, this message translates to:
  /// **'Theo số ngày, số người và ngân sách'**
  String get sharedTripAdjustHint;

  /// RD-10 · TASK-093.
  ///
  /// In vi, this message translates to:
  /// **'Ngày đi'**
  String get sharedTripStartDate;

  /// RD-10 · TASK-093.
  ///
  /// In vi, this message translates to:
  /// **'Chọn ngày'**
  String get sharedTripPickDate;

  /// RD-10 · TASK-093.
  ///
  /// In vi, this message translates to:
  /// **'Ngân sách cả chuyến'**
  String get sharedTripBudget;

  /// RD-10 · TASK-093.
  ///
  /// In vi, this message translates to:
  /// **'Số người'**
  String get sharedTripTravelers;

  /// RD-10 · TASK-093.
  ///
  /// In vi, this message translates to:
  /// **'Không bắt buộc'**
  String get sharedTripOptional;

  /// RD-10 · TASK-093.
  ///
  /// In vi, this message translates to:
  /// **'Chép lịch này'**
  String get sharedTripCopySubmit;

  /// RD-10 · TASK-093.
  ///
  /// In vi, this message translates to:
  /// **'Đã chép vào Chuyến đi của tôi'**
  String get sharedTripCopied;

  /// RD-10 · TASK-093.
  ///
  /// In vi, this message translates to:
  /// **'Nhờ AI chỉnh'**
  String get adjustTripTitle;

  /// RD-10 · TASK-093.
  ///
  /// In vi, this message translates to:
  /// **'Lịch của {name}'**
  String adjustTripFrom(String name);

  /// RD-10 · TASK-093.
  ///
  /// In vi, this message translates to:
  /// **'Mấy ngày?'**
  String get adjustTripDaysQuestion;

  /// RD-10 · TASK-093.
  ///
  /// In vi, this message translates to:
  /// **'{count} ngày'**
  String adjustTripDayCount(int count);

  /// RD-10 · TASK-093.
  ///
  /// In vi, this message translates to:
  /// **'Bớt một ngày'**
  String get adjustTripLessDays;

  /// RD-10 · TASK-093.
  ///
  /// In vi, this message translates to:
  /// **'Thêm một ngày'**
  String get adjustTripMoreDays;

  /// RD-10 · TASK-093.
  ///
  /// In vi, this message translates to:
  /// **'Đi với ai?'**
  String get adjustTripCompanionsQuestion;

  /// RD-10 · TASK-093.
  ///
  /// In vi, this message translates to:
  /// **'Một mình'**
  String get adjustTripSolo;

  /// RD-10 · TASK-093.
  ///
  /// In vi, this message translates to:
  /// **'2 người'**
  String get adjustTripCouple;

  /// RD-10 · TASK-093.
  ///
  /// In vi, this message translates to:
  /// **'Nhóm bạn'**
  String get adjustTripFriends;

  /// RD-10 · TASK-093.
  ///
  /// In vi, this message translates to:
  /// **'Cả nhà'**
  String get adjustTripFamily;

  /// RD-10 · TASK-093.
  ///
  /// In vi, this message translates to:
  /// **'Bạn muốn đổi gì?'**
  String get adjustTripWishQuestion;

  /// RD-10 · TASK-093.
  ///
  /// In vi, this message translates to:
  /// **'Thong thả hơn'**
  String get adjustTripWishRelaxed;

  /// RD-10 · TASK-093.
  ///
  /// In vi, this message translates to:
  /// **'Tiết kiệm hơn'**
  String get adjustTripWishCheaper;

  /// RD-10 · TASK-093.
  ///
  /// In vi, this message translates to:
  /// **'Thêm món ngon'**
  String get adjustTripWishFood;

  /// RD-10 · TASK-093.
  ///
  /// In vi, this message translates to:
  /// **'Ít di chuyển'**
  String get adjustTripWishLessTravel;

  /// RD-10 · TASK-093.
  ///
  /// In vi, this message translates to:
  /// **'Hoặc kể thêm cho AI'**
  String get adjustTripNote;

  /// RD-10 · TASK-093.
  ///
  /// In vi, this message translates to:
  /// **'Lên lịch với AI'**
  String get adjustTripSubmit;

  /// RD-63 mục menu chuyến và tiêu đề tấm RD-16 · TASK-041.
  ///
  /// In vi, this message translates to:
  /// **'Xuất lịch trình'**
  String get itineraryMenuExport;

  /// RD-16, RD-16b · TASK-041.
  ///
  /// In vi, this message translates to:
  /// **'Bảng lịch trình'**
  String get exportTableTitle;

  /// RD-16 · TASK-041.
  ///
  /// In vi, this message translates to:
  /// **'PDF như bảng tính: từng ngày, giờ, điểm dừng, chi phí. Để xem lại hoặc gửi cho bạn đồng hành.'**
  String get exportTableHint;

  /// RD-16b · TASK-041.
  ///
  /// In vi, this message translates to:
  /// **'Gồm chi phí ước tính'**
  String get exportIncludeCost;

  /// RD-16b · TASK-041.
  ///
  /// In vi, this message translates to:
  /// **'Tắt nếu chỉ cần ngày giờ và điểm dừng'**
  String get exportIncludeCostHint;

  /// RD-16b nhãn trình đọc màn hình · TASK-041.
  ///
  /// In vi, this message translates to:
  /// **'Xem trước bảng lịch trình'**
  String get exportPreviewLabel;

  /// RD-16b đầu trang · TASK-041.
  ///
  /// In vi, this message translates to:
  /// **'Lịch trình {name}'**
  String exportDocumentTitle(String name);

  /// RD-16b đầu trang · TASK-041.
  ///
  /// In vi, this message translates to:
  /// **'{count} người'**
  String exportPeople(int count);

  /// RD-16b · TASK-041.
  ///
  /// In vi, this message translates to:
  /// **'Giờ'**
  String get exportColumnTime;

  /// RD-16b · TASK-041.
  ///
  /// In vi, this message translates to:
  /// **'Điểm dừng'**
  String get exportColumnStop;

  /// RD-16b · TASK-041.
  ///
  /// In vi, this message translates to:
  /// **'Chi phí ước tính'**
  String get exportColumnCost;

  /// RD-16b · TASK-041.
  ///
  /// In vi, this message translates to:
  /// **'Ngày {index} · {date}'**
  String exportDay(int index, String date);

  /// RD-16b nguồn xác nhận 0 đ · TASK-041.
  ///
  /// In vi, this message translates to:
  /// **'Miễn phí'**
  String get exportFree;

  /// RD-16b · TASK-041.
  ///
  /// In vi, this message translates to:
  /// **'Tổng ước tính {amount}'**
  String exportTotal(String amount);

  /// RD-16b · TASK-041.
  ///
  /// In vi, this message translates to:
  /// **'Một số điểm dừng chưa có giá chi tiết.'**
  String get exportSomePricesMissing;

  /// RD-16b · TASK-041.
  ///
  /// In vi, this message translates to:
  /// **'Đã cộng {amount} dự phòng.'**
  String exportContingency(String amount);

  /// RD-16b · TASK-041.
  ///
  /// In vi, this message translates to:
  /// **'Gửi'**
  String get exportSend;

  /// RD-16b · TASK-041.
  ///
  /// In vi, this message translates to:
  /// **'Tải PDF'**
  String get exportDownloadPdf;

  /// RD-16b · TASK-041.
  ///
  /// In vi, this message translates to:
  /// **'Đang tạo PDF…'**
  String get exportCreatingPdf;

  /// RD-16b · TASK-041.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu \"{fileName}\".'**
  String exportSaved(String fileName);

  /// RD-16c · TASK-041.
  ///
  /// In vi, this message translates to:
  /// **'Gửi bảng lịch trình'**
  String get exportSendTitle;

  /// RD-16c · TASK-041.
  ///
  /// In vi, this message translates to:
  /// **'Ứng dụng khác'**
  String get exportOtherApp;

  /// RD-16c · TASK-041.
  ///
  /// In vi, this message translates to:
  /// **'Mở bảng chia sẻ của điện thoại'**
  String get exportOtherAppHint;

  /// RD-16c · TASK-041.
  ///
  /// In vi, this message translates to:
  /// **'Đã mở bảng chia sẻ của điện thoại.'**
  String get exportShareOpened;

  /// RD-63 · TASK-096.
  ///
  /// In vi, this message translates to:
  /// **'Ăn uống trong ngày'**
  String get stayDiningTitle;

  /// RD-63 · TASK-096.
  ///
  /// In vi, this message translates to:
  /// **'Xem {count} quán gợi ý'**
  String staySeeDining(int count);

  /// RD-63p · TASK-096.
  ///
  /// In vi, this message translates to:
  /// **'Quán ăn gợi ý'**
  String get stayDiningSheet;

  /// RD-63q · TASK-096.
  ///
  /// In vi, this message translates to:
  /// **'Chỗ ở gợi ý'**
  String get stayLodgingSheet;

  /// RD-63q · Dưới tiêu đề khi chọn được chỗ ở (TASK-166 §11 Q2).
  ///
  /// In vi, this message translates to:
  /// **'Áp dụng cho mọi đêm ở điểm đến này.'**
  String get stayLodgingAllNights;

  /// RD-63, RD-18 · Câu báo sau khi đổi chỗ ở, kèm Hoàn tác (TASK-166).
  ///
  /// In vi, this message translates to:
  /// **'Đã đổi chỗ ở sang {place}'**
  String stayLodgingSwapped(String place);

  /// RD-63 · TASK-096.
  ///
  /// In vi, this message translates to:
  /// **'Dùng để tính chi phí'**
  String get stayUsedForCost;

  /// RD-63 · Cột trái của quán trưa khi chưa tính được giờ ăn.
  ///
  /// In vi, this message translates to:
  /// **'Trưa'**
  String get stayLunch;

  /// RD-63 · Cột trái của quán tối khi chưa tính được giờ ăn.
  ///
  /// In vi, this message translates to:
  /// **'Tối'**
  String get stayDinner;

  /// RD-63 · Dưới giờ ăn do app tính từ khoảng trống trong ngày; máy chủ không gán giờ ăn.
  ///
  /// In vi, this message translates to:
  /// **'dự kiến'**
  String get stayMealPlanned;

  /// RD-63 · Cột trái của thẻ nhận phòng khi chưa tính được giờ.
  ///
  /// In vi, this message translates to:
  /// **'Nhận phòng'**
  String get stayCheckIn;

  /// RD-63 · Tên thẻ nhận phòng ở ngày đầu mỗi điểm đến.
  ///
  /// In vi, this message translates to:
  /// **'Nhận phòng · {place}'**
  String stayCheckInAt(String place);

  /// RD-63 · Giờ nhận phòng là mức mặc định, chưa có giờ riêng của khách sạn (CR-016 §5.2).
  ///
  /// In vi, this message translates to:
  /// **'Giờ nhận phòng thường từ 14:00, hỏi lại khách sạn'**
  String get stayCheckInHint;

  /// RD-63 · TASK-096.
  ///
  /// In vi, this message translates to:
  /// **'Đêm'**
  String get stayNight;

  /// RD-63 · TASK-096.
  ///
  /// In vi, this message translates to:
  /// **'Chỗ ở: chưa xác định'**
  String get stayLodgingUnknown;

  /// RD-63 · TASK-096.
  ///
  /// In vi, this message translates to:
  /// **'{price}/người'**
  String stayPricePerPerson(String price);

  /// RD-63 · TASK-096.
  ///
  /// In vi, this message translates to:
  /// **'{price}/phòng/đêm'**
  String stayPricePerRoomNight(String price);

  /// RD-63 · Giá 0 đồng có xác nhận · TASK-096.
  ///
  /// In vi, this message translates to:
  /// **'Miễn phí'**
  String get stayPriceFree;

  /// RD-63 · TASK-096.
  ///
  /// In vi, this message translates to:
  /// **'Giá: chưa xác định'**
  String get stayPriceUnknown;

  /// RD-63p, RD-63q · Nhãn đọc màn hình của ngôi sao · TASK-096.
  ///
  /// In vi, this message translates to:
  /// **'Đánh giá'**
  String get stayRatingLabel;

  /// RD-63p, RD-63q · TASK-096.
  ///
  /// In vi, this message translates to:
  /// **'Đánh giá: chưa xác định'**
  String get stayRatingUnknown;

  /// RD-63q · TASK-096.
  ///
  /// In vi, this message translates to:
  /// **'Khoảng cách: {distance}'**
  String stayDistance(String distance);

  /// RD-63q · TASK-096.
  ///
  /// In vi, this message translates to:
  /// **'Khoảng cách: chưa xác định'**
  String get stayDistanceUnknown;

  /// RD-56 · Vùng bản đồ khi thiếu khoá, khoá bị từ chối, mất mạng hoặc quá giờ chờ · TASK-031.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được bản đồ.'**
  String get mapLoadFailed;

  /// RD-56 · Nhãn đọc màn hình của vùng bản đồ · TASK-031.
  ///
  /// In vi, this message translates to:
  /// **'Bản đồ, kéo để di chuyển'**
  String get mapSemanticsLabel;

  /// RD-56 · Nhãn đọc màn hình của một ghim · TASK-031.
  ///
  /// In vi, this message translates to:
  /// **'Điểm {label}, {title}'**
  String mapPinSemantics(String label, String title);

  /// RD-56 · Nút quay lại ở thanh trên nổi. · TASK-086.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại'**
  String get mapBack;

  /// RD-56 · Nút đưa bản đồ về khung vừa mọi ghim đang hiện. · TASK-086.
  ///
  /// In vi, this message translates to:
  /// **'Thấy hết các nơi'**
  String get mapFitAll;

  /// RD-56 · Tab đầu của hàng ngày: ghim mọi ngày. · TASK-086.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả'**
  String get mapTabAll;

  /// RD-56 · Dòng đầu của thẻ một nơi: vị trí trong dãy nơi đang xem. · TASK-086.
  ///
  /// In vi, this message translates to:
  /// **'{k}/{n} · Lịch trình'**
  String mapSheetPosition(int k, int n);

  /// RD-56 · Nút chuyển về nơi trước ở thẻ. · TASK-086.
  ///
  /// In vi, this message translates to:
  /// **'Nơi trước'**
  String get mapPrevPlace;

  /// RD-56 · Nút chuyển sang nơi sau ở thẻ. · TASK-086.
  ///
  /// In vi, this message translates to:
  /// **'Nơi sau'**
  String get mapNextPlace;

  /// RD-56 · Dòng ngày của thẻ; giờ nối thêm khi có. · TASK-086.
  ///
  /// In vi, this message translates to:
  /// **'Ngày {n} · {date}'**
  String mapStopDay(int n, String date);

  /// RD-56 · Điểm đánh giá kèm số lượt. · TASK-086.
  ///
  /// In vi, this message translates to:
  /// **'{rating} ({count})'**
  String mapRatingWithCount(String rating, int count);

  /// RD-56 · Điểm đánh giá khi chưa có số lượt. · TASK-086.
  ///
  /// In vi, this message translates to:
  /// **'{rating}'**
  String mapRatingOnly(String rating);

  /// RD-56 · Thiếu điểm đánh giá, không hiện 0 (BR-01). · TASK-086.
  ///
  /// In vi, this message translates to:
  /// **'Đánh giá: chưa xác định'**
  String get mapRatingUnknown;

  /// RD-56 · Loại nơi: attraction. · TASK-086.
  ///
  /// In vi, this message translates to:
  /// **'Điểm đến'**
  String get mapTypeAttraction;

  /// RD-56 · Loại nơi: dining. · TASK-086.
  ///
  /// In vi, this message translates to:
  /// **'Ăn uống'**
  String get mapTypeDining;

  /// RD-56 · Loại nơi: lodging. · TASK-086.
  ///
  /// In vi, this message translates to:
  /// **'Chỗ ở'**
  String get mapTypeLodging;

  /// RD-56 · Loại nơi lạ hoặc vắng. · TASK-086.
  ///
  /// In vi, this message translates to:
  /// **'chưa xác định'**
  String get mapTypeUnknown;

  /// RD-56 · Dòng địa chỉ của nơi không có toạ độ. · TASK-086.
  ///
  /// In vi, this message translates to:
  /// **'Không định vị được trên bản đồ'**
  String get mapUnlocatable;

  /// RD-56 · Nhãn trình đọc màn hình của một ảnh ở dải ảnh. · TASK-145.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh {index} trong {total} của {name}'**
  String mapPhotoSemantics(int index, int total, String name);

  /// RD-56 · Nhãn trình đọc màn hình của khung chờ ảnh. · TASK-145.
  ///
  /// In vi, this message translates to:
  /// **'Đang tải ảnh'**
  String get mapPhotosLoading;

  /// RD-56 · Nút mở RD-57 của hoạt động. · TASK-086.
  ///
  /// In vi, this message translates to:
  /// **'Xem chi tiết'**
  String get mapOpenDetail;

  /// RD-56 · Nút chính của thẻ; khoá khi nơi không có toạ độ. · TASK-086.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ đường'**
  String get mapDirections;

  /// RD-56 · Snackbar khi chạm Chỉ đường (Sang chốt 24/12). · TASK-086.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ đường sẽ có ở bản sau.'**
  String get mapDirectionsLater;

  /// RD-56 · Trạng thái rỗng của một ngày (AC-LT-35.4). · TASK-086.
  ///
  /// In vi, this message translates to:
  /// **'Ngày này chưa có hoạt động.'**
  String get mapDayEmpty;

  /// RD-56 · Không nơi nào trong ngày có toạ độ. · TASK-086.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có địa điểm nào định vị được trên bản đồ.'**
  String get mapNoLocatable;

  /// RD-56 · Nút đưa về RD-63 khi không nơi nào định vị được. · TASK-086.
  ///
  /// In vi, this message translates to:
  /// **'Xem dạng danh sách'**
  String get mapViewList;

  /// RD-56 · Câu dự phòng khi ITINERARY_NOT_FOUND không kèm messageVi, rồi đóng màn (TASK-086 §7). · TASK-086.
  ///
  /// In vi, this message translates to:
  /// **'Chuyến đi chưa có lịch trình.'**
  String get mapItineraryNotFound;

  /// RD-63 · Câu báo cũ ở phương án đang xem, giữ nguyên chữ vì staging chưa có bản đồ cho phương án (FR-T086-5). · TASK-086.
  ///
  /// In vi, this message translates to:
  /// **'Màn Bản đồ chuyến đi (RD-56) sẽ làm ở bước bản đồ.'**
  String get mapPlanOptionNoMap;

  /// RD-56 · Snackbar khi chuyến chỉ có trong máy (Q8). · TASK-086.
  ///
  /// In vi, this message translates to:
  /// **'Chuyến này chưa có bản đồ.'**
  String get mapNoMapForTrip;

  /// RD-56 · Nhãn đọc màn hình của thẻ một nơi. · TASK-086.
  ///
  /// In vi, this message translates to:
  /// **'Nơi {i}, ngày {n}: {name}'**
  String mapStopSemantics(int i, int n, String name);

  /// RD-56 · Nhãn đọc màn hình của tay nắm khi tấm đang thu. · TASK-087.
  ///
  /// In vi, this message translates to:
  /// **'Xem danh sách chặng'**
  String get mapSheetExpand;

  /// RD-56 · Nhãn đọc màn hình của tay nắm khi danh sách đang mở. · TASK-087.
  ///
  /// In vi, this message translates to:
  /// **'Thu gọn'**
  String get mapSheetCollapse;

  /// RD-56 · Đoạn không có tuyến trong danh sách chặng (AC-LT-35.2). · TASK-087.
  ///
  /// In vi, this message translates to:
  /// **'Không có dữ liệu tuyến đường'**
  String get mapLegNoRoute;

  /// RD-56 · Chặng thiếu thời gian, không hiện 0 (BR-01). · TASK-087.
  ///
  /// In vi, this message translates to:
  /// **'thời gian chưa xác định'**
  String get mapLegDurationUnknown;

  /// RD-56 · Chặng máy chủ báo đúng 0 phút, khác với thiếu thời gian. · TASK-087.
  ///
  /// In vi, this message translates to:
  /// **'0 phút'**
  String get mapLegZeroMinutes;

  /// RD-56 · Tiêu đề mục cuối danh sách chặng (AC-LT-35.3). · TASK-087.
  ///
  /// In vi, this message translates to:
  /// **'Không định vị được ({count})'**
  String mapUnlocatableCount(int count);

  /// RD-56 · Vị trí của nơi không định vị được. · TASK-087.
  ///
  /// In vi, this message translates to:
  /// **'Nơi thứ {i} của ngày {n}'**
  String mapUnlocatablePlace(int i, int n);

  /// RD-56 · Cuối danh sách chặng, khi có chặng ước tính. · TASK-087.
  ///
  /// In vi, this message translates to:
  /// **'Thời gian và quãng đường là ước tính.'**
  String get mapLegsEstimate;

  /// RD-56 · Tên nguồn chặng, nguyên chữ máy chủ trả (ADR-E05 S14). · TASK-087.
  ///
  /// In vi, this message translates to:
  /// **'Nguồn: {names}'**
  String mapLegsSource(String names);

  /// RD-56 · Ghi công khi có chặng lấy từ OpenStreetMap (ADR-E05 S8). · TASK-087.
  ///
  /// In vi, this message translates to:
  /// **'© OpenStreetMap contributors'**
  String get mapOsmCredit;

  /// RD-06 · Dòng giờ mở cửa (TASK-114).
  ///
  /// In vi, this message translates to:
  /// **'Giờ mở cửa'**
  String get placeDetailOpeningHours;

  /// RD-06 · Hôm nay đóng cửa cả ngày hoặc nằm trong ngày đóng cửa (TASK-114 §11 A2).
  ///
  /// In vi, this message translates to:
  /// **'Hôm nay đóng cửa'**
  String get placeDetailClosedToday;

  /// RD-06 · Dòng thời lượng, chỉ nơi tham quan.
  ///
  /// In vi, this message translates to:
  /// **'Thời lượng tham quan'**
  String get placeDetailVisitDuration;

  /// RD-06g · Thiếu thời lượng.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có thời lượng — nằm trong Gợi ý chưa xếp giờ'**
  String get placeDetailNoDuration;

  /// RD-06 · Nhãn cạnh thời lượng đặt sẵn theo loại (CR-012).
  ///
  /// In vi, this message translates to:
  /// **'ước tính theo loại địa điểm'**
  String get placeDetailTypeEstimate;

  /// RD-06e · Dòng món, chỉ quán ăn.
  ///
  /// In vi, this message translates to:
  /// **'Món'**
  String get placeDetailDishes;

  /// RD-06 · Nhãn chi phí của nơi tham quan.
  ///
  /// In vi, this message translates to:
  /// **'Vé tham quan'**
  String get placeDetailTicket;

  /// RD-06e · Nhãn chi phí của quán ăn.
  ///
  /// In vi, this message translates to:
  /// **'Chi phí mỗi người'**
  String get placeDetailCostPerPerson;

  /// RD-06f · Nhãn chi phí của chỗ ở.
  ///
  /// In vi, this message translates to:
  /// **'Phòng mỗi đêm'**
  String get placeDetailRoomPerNight;

  /// RD-06 · Giá 0 đã được nguồn xác nhận.
  ///
  /// In vi, this message translates to:
  /// **'Miễn phí'**
  String get placeDetailFree;

  /// RD-06g · Thiếu địa chỉ.
  ///
  /// In vi, this message translates to:
  /// **'Địa chỉ: chưa xác định'**
  String get placeDetailAddressUnknown;

  /// RD-06 · Đầu trang khi biết chắc chưa ai chấm (TASK-184 D1). Màn khác thiếu điểm vẫn ghi chưa xác định.
  ///
  /// In vi, this message translates to:
  /// **'Đánh giá: Không có'**
  String get placeDetailRatingUnknown;

  /// RD-06 · Dòng nhỏ dưới bảng khi không có ngày cập nhật.
  ///
  /// In vi, this message translates to:
  /// **'Chi phí là ước tính.'**
  String get placeDetailCostNoteNoDate;

  /// RD-06b · Mục mở gập Bản đồ.
  ///
  /// In vi, this message translates to:
  /// **'Bản đồ'**
  String get placeDetailMap;

  /// RD-06b · Nơi không có toạ độ.
  ///
  /// In vi, this message translates to:
  /// **'Không định vị được trên bản đồ.'**
  String get placeDetailNoCoordinates;

  /// RD-06d · Dải nơi tham quan trong 15 km.
  ///
  /// In vi, this message translates to:
  /// **'Tham quan gần đây'**
  String get placeDetailNearbyAttractions;

  /// RD-06d · Dải quán ăn trong 15 km.
  ///
  /// In vi, this message translates to:
  /// **'Ăn uống gần đây'**
  String get placeDetailNearbyDining;

  /// RD-06 · Dòng nhỏ dưới bảng thông tin.
  ///
  /// In vi, this message translates to:
  /// **'Chi phí là ước tính. Cập nhật {date}.'**
  String placeDetailCostNote(String date);

  /// RD-06d · Câu trình đọc màn hình của một thẻ nơi gần.
  ///
  /// In vi, this message translates to:
  /// **'{name}, cách {distance}'**
  String placeDetailNearbySemantics(String name, String distance);

  /// RD-06 · Nhãn dòng số điện thoại (TASK-119).
  ///
  /// In vi, this message translates to:
  /// **'Điện thoại'**
  String get placeDetailPhone;

  /// RD-06 · Tooltip và nhãn đọc của nút chép số điện thoại (TASK-119).
  ///
  /// In vi, this message translates to:
  /// **'Chép số điện thoại'**
  String get placeDetailPhoneCopy;

  /// RD-06 · Snackbar sau khi chép số điện thoại (TASK-119).
  ///
  /// In vi, this message translates to:
  /// **'Đã chép số điện thoại'**
  String get placeDetailPhoneCopied;

  /// RD-06 · Dòng ghi công dưới ảnh (TASK-138).
  ///
  /// In vi, this message translates to:
  /// **'Ảnh: {author} · {license}'**
  String placeDetailPhotoCredit(String author, String license);

  /// RD-06 · Dòng ghi công của ảnh không có giấy phép, đội tự chụp (TASK-138).
  ///
  /// In vi, this message translates to:
  /// **'Ảnh: {author}'**
  String placeDetailPhotoCreditOwn(String author);

  /// RD-06 · Câu đọc của ảnh khi chỉ có một ảnh (TASK-138).
  ///
  /// In vi, this message translates to:
  /// **'Ảnh {name}'**
  String placeDetailPhotoSemantics(String name);

  /// RD-06 · Câu đọc của ảnh khi có từ hai ảnh (TASK-138).
  ///
  /// In vi, this message translates to:
  /// **'Ảnh {index} trên {count}, {name}'**
  String placeDetailPhotoSemanticsOf(int index, int count, String name);

  /// RD-06 · Số đếm trên ảnh (TASK-138).
  ///
  /// In vi, this message translates to:
  /// **'{index}/{count}'**
  String placeDetailPhotoCounter(int index, int count);

  /// RD-06 · Tiêu đề tấm ghi công ảnh (TASK-138).
  ///
  /// In vi, this message translates to:
  /// **'Thông tin ảnh'**
  String get placeDetailPhotoInfo;

  /// RD-06 · Dòng tác giả trong tấm Thông tin ảnh (TASK-138).
  ///
  /// In vi, this message translates to:
  /// **'Tác giả'**
  String get placeDetailPhotoAuthor;

  /// RD-06 · Dòng giấy phép trong tấm Thông tin ảnh (TASK-138).
  ///
  /// In vi, this message translates to:
  /// **'Giấy phép'**
  String get placeDetailPhotoLicense;

  /// RD-06 · Dòng mở trang ảnh gốc trong tấm Thông tin ảnh (TASK-138).
  ///
  /// In vi, this message translates to:
  /// **'Xem ảnh gốc'**
  String get placeDetailPhotoSource;

  /// Nhãn nút ⓘ trên ảnh điểm đến (TASK-180).
  ///
  /// In vi, this message translates to:
  /// **'Thông tin ảnh {name}'**
  String destinationPhotoInfo(String name);

  /// RD-06 · Mở trang nguồn của bài giới thiệu (TASK-138).
  ///
  /// In vi, this message translates to:
  /// **'Xem nguồn bài viết'**
  String get placeDetailIntroductionSource;

  /// RD-06 · Mở trang nhà cung cấp (TASK-138).
  ///
  /// In vi, this message translates to:
  /// **'Xem trên trang nhà cung cấp'**
  String get placeDetailProvider;

  /// RD-06 · Dòng phụ của liên kết nhà cung cấp (TASK-138).
  ///
  /// In vi, this message translates to:
  /// **'Ứng dụng không đặt chỗ hay thanh toán.'**
  String get placeDetailProviderNote;

  /// RD-06b · Nút trong mục Bản đồ (TASK-138).
  ///
  /// In vi, this message translates to:
  /// **'Chỉ đường'**
  String get placeDetailDirections;

  /// RD-06 · Tooltip và nhãn đọc của nút trên thanh trên (TASK-138).
  ///
  /// In vi, this message translates to:
  /// **'Chỉ đường bằng Google Maps'**
  String get placeDetailDirectionsGoogle;

  /// RD-06 · Snackbar khi không mở được liên kết ngoài (TASK-138).
  ///
  /// In vi, this message translates to:
  /// **'Không mở được trang này.'**
  String get placeDetailLinkFailed;

  /// RD-06 · Nhãn loại nơi ở đầu trang (TASK-114 §6.3).
  ///
  /// In vi, this message translates to:
  /// **'{kind, select, lodging{Chỗ ở} dining{Ăn uống} restaurant{Quán ăn} cafe{Cà phê} street_food{Quán vỉa hè} seafood{Hải sản} dessert_drinks{Kem, chè, đồ uống} bar{Quán bar} beach{Bãi biển} spiritual{Tâm linh} nature{Thiên nhiên} shopping{Mua sắm} entertainment{Giải trí} other{Điểm đến}}'**
  String placeDetailKind(String kind);

  /// RD-04 · Chữ mờ trong ô tìm.
  ///
  /// In vi, this message translates to:
  /// **'Tìm người, nơi, tour, sự kiện'**
  String get searchHint;

  /// RD-04 · Nút quay lại.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại'**
  String get searchBack;

  /// RD-04 · Nút x trong ô tìm.
  ///
  /// In vi, this message translates to:
  /// **'Xoá chữ đang tìm'**
  String get searchClear;

  /// RD-04 · Tiêu đề khối lời tìm cũ.
  ///
  /// In vi, this message translates to:
  /// **'Tìm gần đây'**
  String get searchRecent;

  /// RD-04 · Xoá mọi lời tìm cũ.
  ///
  /// In vi, this message translates to:
  /// **'Xoá hết'**
  String get searchRecentClear;

  /// RD-04 · Tiêu đề khối gợi ý.
  ///
  /// In vi, this message translates to:
  /// **'Đi đâu, ăn gì?'**
  String get searchSuggest;

  /// RD-04 · Khối chào khi chưa có lời tìm cũ.
  ///
  /// In vi, this message translates to:
  /// **'Tìm mọi thứ cho chuyến đi'**
  String get searchWelcomeTitle;

  /// RD-04 · Khối chào khi chưa có lời tìm cũ.
  ///
  /// In vi, this message translates to:
  /// **'Người để theo dõi, địa điểm, chỗ ở, tour, sự kiện, bài check-in và lịch trình được chia sẻ công khai. Gõ không dấu cũng được.'**
  String get searchWelcomeBody;

  /// RD-04 · Thẻ đầu tiên.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả'**
  String get searchAll;

  /// RD-04 · Tên loại kết quả.
  ///
  /// In vi, this message translates to:
  /// **'{type, select, person{Người dùng} post{Bài viết} tripPost{Lịch trình} place{Địa điểm} lodging{Lưu trú} tour{Tour} event{Sự kiện} other{Khác}}'**
  String searchType(String type);

  /// RD-04 · Nhãn thẻ và tiêu đề nhóm.
  ///
  /// In vi, this message translates to:
  /// **'{type} · {count}'**
  String searchTypeCount(String type, String count);

  /// RD-04 · Cuối danh sách một loại.
  ///
  /// In vi, this message translates to:
  /// **'Đã hiện hết kết quả'**
  String get searchEnd;

  /// RD-04 · Trang tiếp tải lỗi.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tải được thêm kết quả.'**
  String get searchMoreFailed;

  /// RD-04 · RD-04h.
  ///
  /// In vi, this message translates to:
  /// **'Không thấy kết quả cho “{q}”'**
  String searchEmptyTitle(String q);

  /// RD-04 · RD-04h.
  ///
  /// In vi, this message translates to:
  /// **'Thử tên thành phố, tên quán hoặc tên người.'**
  String get searchEmptyBody;

  /// RD-04 · RD-04h · Mở RD-42.
  ///
  /// In vi, this message translates to:
  /// **'Đóng góp địa điểm'**
  String get searchContribute;

  /// RD-04 · Câu trình đọc màn hình của nút Theo dõi.
  ///
  /// In vi, this message translates to:
  /// **'Theo dõi {name}'**
  String searchFollowPerson(String name);

  /// RD-04 · Câu trình đọc màn hình của nút Đang theo dõi.
  ///
  /// In vi, this message translates to:
  /// **'Đang theo dõi {name}'**
  String searchFollowingPerson(String name);

  /// RD-03 · Tiêu đề màn.
  ///
  /// In vi, this message translates to:
  /// **'Trò chuyện'**
  String get chatTitle;

  /// RD-03 · Nhãn ô tìm trên hàng thẻ.
  ///
  /// In vi, this message translates to:
  /// **'Tìm trong trò chuyện'**
  String get chatSearchOpen;

  /// RD-03 · Nhãn nút viết tin.
  ///
  /// In vi, this message translates to:
  /// **'Nhắn tin mới'**
  String get chatNew;

  /// RD-03 · Thẻ đầu tiên.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả'**
  String get chatTabAll;

  /// RD-03 · Thẻ thứ hai.
  ///
  /// In vi, this message translates to:
  /// **'Chưa đọc'**
  String get chatTabUnread;

  /// RD-03 · Thẻ nhóm chuyến.
  ///
  /// In vi, this message translates to:
  /// **'Nhóm'**
  String get chatTabGroup;

  /// RD-03 · Dòng phụ của La Cà ở đầu thẻ Tất cả.
  ///
  /// In vi, this message translates to:
  /// **'Trợ lý AI của riêng bạn'**
  String get chatLaCaSubtitle;

  /// RD-03 · Tên dòng La Cà của một chuyến, ngày đi nối ở sau · TASK-209.
  ///
  /// In vi, this message translates to:
  /// **'La Cà · {places}'**
  String chatTripAssistant(String places);

  /// RD-03 · Ngày đi, nối ngay sau tên dòng La Cà của một chuyến · TASK-209.
  ///
  /// In vi, this message translates to:
  /// **', {date}'**
  String chatTripAssistantDate(String date);

  /// RD-03 · Tên chuyến có hai điểm đến · TASK-209.
  ///
  /// In vi, this message translates to:
  /// **'{first}, {second}'**
  String chatTripPlaces(String first, String second);

  /// RD-03 · Tên chuyến có từ ba điểm đến · TASK-209.
  ///
  /// In vi, this message translates to:
  /// **'{first}, {second} và {count} nơi'**
  String chatTripPlacesMore(String first, String second, int count);

  /// RD-03 · Nút hiện tiếp các dòng La Cà theo chuyến · TASK-209.
  ///
  /// In vi, this message translates to:
  /// **'Xem thêm chuyến'**
  String get chatTripsMore;

  /// RD-03 · Tải các dòng La Cà theo chuyến bị lỗi · TASK-209.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tải được các chuyến.'**
  String get chatTripsFailed;

  /// RD-03 · Người gửi tin cuối là mình.
  ///
  /// In vi, this message translates to:
  /// **'Bạn'**
  String get chatMe;

  /// RD-03 · Tin cuối kèm tên người gửi.
  ///
  /// In vi, this message translates to:
  /// **'{name}: {text}'**
  String chatSaid(String name, String text);

  /// RD-03 · Ngày của tin trong kết quả tìm.
  ///
  /// In vi, this message translates to:
  /// **'Hôm nay'**
  String get chatToday;

  /// RD-03 · Ngày của tin.
  ///
  /// In vi, this message translates to:
  /// **'Hôm qua'**
  String get chatYesterday;

  /// RD-03 · Câu trình đọc màn hình của số chưa đọc.
  ///
  /// In vi, this message translates to:
  /// **'{count} tin chưa đọc'**
  String chatUnreadLabel(String count);

  /// RD-03 · Câu trình đọc màn hình của icon trăng.
  ///
  /// In vi, this message translates to:
  /// **'Đã tắt thông báo'**
  String get chatMuted;

  /// RD-03 · Nút mở tấm Thông tin của cuộc trò chuyện · TASK-239.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin'**
  String get chatInfo;

  /// RD-03 · Công tắc ở tấm Thông tin · TASK-239.
  ///
  /// In vi, this message translates to:
  /// **'Tắt thông báo'**
  String get chatMute;

  /// RD-03 · Câu phụ của công tắc Tắt thông báo · TASK-239.
  ///
  /// In vi, this message translates to:
  /// **'Tin mới vẫn vào, không rung máy'**
  String get chatMuteHint;

  /// RD-03 · Trang tiếp tải lỗi.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tải được thêm cuộc trò chuyện.'**
  String get chatMoreFailed;

  /// RD-03 · Thẻ Tất cả rỗng (RD-03n).
  ///
  /// In vi, this message translates to:
  /// **'Chưa có cuộc trò chuyện nào'**
  String get chatEmptyAll;

  /// RD-03 · Thẻ Tất cả rỗng (RD-03n).
  ///
  /// In vi, this message translates to:
  /// **'Mỗi chuyến đi chung có một nhóm chat. Mời người đi cùng để bắt đầu.'**
  String get chatEmptyAllBody;

  /// RD-03 · Thẻ Chưa đọc rỗng.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã đọc hết'**
  String get chatEmptyUnread;

  /// RD-03 · Thẻ Nhóm rỗng.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có nhóm nào'**
  String get chatEmptyGroup;

  /// RD-03 · Thẻ Nhóm rỗng.
  ///
  /// In vi, this message translates to:
  /// **'Mời người đi cùng, chuyến đó sẽ có nhóm chat.'**
  String get chatEmptyGroupBody;

  /// RD-03 · Chữ mờ trong ô tìm (RD-03m).
  ///
  /// In vi, this message translates to:
  /// **'Tìm tên hoặc tin nhắn'**
  String get chatSearchHint;

  /// RD-03 · Nhãn nút đóng ô tìm (RD-03m).
  ///
  /// In vi, this message translates to:
  /// **'Thôi tìm'**
  String get chatSearchClose;

  /// RD-03 · Nhóm kết quả khớp tên (RD-03m).
  ///
  /// In vi, this message translates to:
  /// **'Cuộc trò chuyện'**
  String get chatSearchConversations;

  /// RD-03 · Nhóm kết quả khớp nội dung tin (RD-03m).
  ///
  /// In vi, this message translates to:
  /// **'Tin nhắn'**
  String get chatSearchMessages;

  /// RD-03 · Tìm không ra (RD-03m).
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy'**
  String get chatSearchEmpty;

  /// RD-03 · Tìm không ra (RD-03m).
  ///
  /// In vi, this message translates to:
  /// **'Thử một tên hoặc từ khác nhé.'**
  String get chatSearchEmptyBody;

  /// RD-03 · Tiêu đề tấm nhắn tin mới (RD-03l).
  ///
  /// In vi, this message translates to:
  /// **'Nhắn cho ai?'**
  String get chatNewTitle;

  /// RD-03 · Tấm nhắn tin mới không có ai (TASK-135 §11 A7).
  ///
  /// In vi, this message translates to:
  /// **'Chưa có ai để nhắn'**
  String get chatNewEmpty;

  /// RD-03 · Nút quay lại của cuộc trò chuyện · TASK-136.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại'**
  String get chatThreadBack;

  /// RD-03 · Cuộc chưa có tin · TASK-136.
  ///
  /// In vi, this message translates to:
  /// **'Gửi lời chào để bắt đầu.'**
  String get chatGreeting;

  /// RD-03 · Dải ngày của tin khác năm hiện tại · TASK-136.
  ///
  /// In vi, this message translates to:
  /// **'{date}, {year}'**
  String chatDayWithYear(String date, String year);

  /// RD-03 · Đầu danh sách tin khi tải tin cũ lỗi · TASK-136.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tải được tin cũ.'**
  String get chatOlderFailed;

  /// RD-03 · Dòng nhỏ dưới tin đang gửi · TASK-136.
  ///
  /// In vi, this message translates to:
  /// **'Đang gửi'**
  String get chatSending;

  /// RD-03 · Dòng nhỏ dưới tin chưa gửi được · TASK-136.
  ///
  /// In vi, this message translates to:
  /// **'Chưa gửi được'**
  String get chatSendFailed;

  /// RD-03 · Tin chưa gửi được kèm câu của máy chủ · TASK-136.
  ///
  /// In vi, this message translates to:
  /// **'Chưa gửi được. {reason}'**
  String chatSendFailedReason(String reason);

  /// RD-03 · Nút dưới tin chưa gửi được · TASK-136.
  ///
  /// In vi, this message translates to:
  /// **'Gửi lại'**
  String get chatResend;

  /// RD-03 · Tin đã thu hồi · TASK-136.
  ///
  /// In vi, this message translates to:
  /// **'Tin nhắn đã thu hồi'**
  String get chatRecalled;

  /// RD-03 · Tin ảnh khi chưa có thẻ ảnh (TASK-198) · TASK-136.
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi một ảnh'**
  String get chatSentImage;

  /// RD-03 · Tin gửi nơi khi chưa có thẻ nơi (TASK-198) · TASK-136.
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi {name}'**
  String chatSentPlace(String name);

  /// RD-03 · Tin gửi nơi mà nơi không còn · TASK-136.
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi một địa điểm'**
  String get chatSentUnknownPlace;

  /// RD-03 · Tin gửi bài khi chưa có thẻ bài (TASK-198) · TASK-136.
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi một bài viết'**
  String get chatSentPost;

  /// RD-03 · Loại tin bản này chưa biết · TASK-136.
  ///
  /// In vi, this message translates to:
  /// **'Tin nhắn không hiển thị được ở phiên bản này'**
  String get chatUnknownKind;

  /// RD-03 · Thay ô nhập khi người kia đã xoá tài khoản · TASK-136.
  ///
  /// In vi, this message translates to:
  /// **'Người này không còn dùng ứng dụng.'**
  String get chatRecipientGone;

  /// RD-03 · Chữ mờ trong ô nhập · TASK-136.
  ///
  /// In vi, this message translates to:
  /// **'Nhắn tin'**
  String get chatInputHint;

  /// RD-03 · Nhãn nút gửi · TASK-136.
  ///
  /// In vi, this message translates to:
  /// **'Gửi'**
  String get chatSend;

  /// RD-03 · Câu trình đọc màn hình của một tin · TASK-136.
  ///
  /// In vi, this message translates to:
  /// **'{name}: {text}, {time}'**
  String chatMessageLabel(String name, String text, String time);

  /// RD-03h · Mục trong menu của tin · TASK-197.
  ///
  /// In vi, this message translates to:
  /// **'Thả tim'**
  String get chatHeart;

  /// RD-03h · Mục trong menu của tin mình đã thả tim · TASK-197.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ tim'**
  String get chatUnheart;

  /// RD-03h · Mục trong menu của tin · TASK-197.
  ///
  /// In vi, this message translates to:
  /// **'Sao chép'**
  String get chatCopy;

  /// RD-03 · Snackbar sau khi sao chép tin · TASK-197.
  ///
  /// In vi, this message translates to:
  /// **'Đã sao chép'**
  String get chatCopied;

  /// RD-03h · Mục trong menu của tin mình gửi, và nút xác nhận trong hộp thoại · TASK-197.
  ///
  /// In vi, this message translates to:
  /// **'Thu hồi'**
  String get chatRecall;

  /// RD-03 · Tiêu đề hộp thoại hỏi lại trước khi thu hồi · TASK-197.
  ///
  /// In vi, this message translates to:
  /// **'Thu hồi tin nhắn này?'**
  String get chatRecallTitle;

  /// RD-03 · Nội dung hộp thoại hỏi lại trước khi thu hồi · TASK-197.
  ///
  /// In vi, this message translates to:
  /// **'Mọi người trong cuộc trò chuyện sẽ không còn thấy tin này. Thu hồi rồi không lấy lại được.'**
  String get chatRecallBody;

  /// RD-03 · Snackbar sau khi thu hồi · TASK-197.
  ///
  /// In vi, this message translates to:
  /// **'Đã thu hồi tin nhắn'**
  String get chatRecallDone;

  /// RD-03 · Gợi ý của trình đọc màn hình cho tin mở được menu · TASK-197.
  ///
  /// In vi, this message translates to:
  /// **'mở thao tác với tin nhắn'**
  String get chatMessageHint;

  /// RD-03 · Phần dòng trích trong câu trình đọc màn hình của một tin · TASK-197.
  ///
  /// In vi, this message translates to:
  /// **'trả lời {quote}'**
  String chatReplySpoken(String quote);

  /// RD-03 · Câu trình đọc màn hình của tin có tim · TASK-197.
  ///
  /// In vi, this message translates to:
  /// **'{message}, {count} lượt thả tim'**
  String chatHeartsSpoken(String message, int count);

  /// RD-28 · Tên trợ lý trên thanh trên (TASK-121 §4).
  ///
  /// In vi, this message translates to:
  /// **'La Cà'**
  String get assistantName;

  /// RD-28 · Tiêu đề cuộc mới hỏi chung (FR-T121-4).
  ///
  /// In vi, this message translates to:
  /// **'Mình là La Cà, bạn cần gì nào?'**
  String get assistantGreeting;

  /// RD-28d · Tiêu đề cuộc mới theo chuyến (FR-T121-4).
  ///
  /// In vi, this message translates to:
  /// **'Chuyến {destination}, bạn muốn đổi gì?'**
  String assistantTripGreeting(String destination);

  /// RD-28 · Gợi ý cuộc hỏi chung.
  ///
  /// In vi, this message translates to:
  /// **'Gợi ý nơi đi cuối tuần'**
  String get assistantSuggestWeekend;

  /// RD-28 · Gợi ý cuộc hỏi chung.
  ///
  /// In vi, this message translates to:
  /// **'Tháng này đi biển ở đâu?'**
  String get assistantSuggestBeach;

  /// RD-28d · Gợi ý cuộc theo chuyến.
  ///
  /// In vi, this message translates to:
  /// **'Ngày 2 bắt đầu muộn hơn'**
  String get assistantSuggestLaterStart;

  /// RD-28d · Gợi ý cuộc theo chuyến.
  ///
  /// In vi, this message translates to:
  /// **'Đổi quán ăn ngày 1'**
  String get assistantSuggestChangeDining;

  /// RD-28d · Gợi ý cuộc theo chuyến.
  ///
  /// In vi, this message translates to:
  /// **'Ngày 2 đi nhẹ hơn'**
  String get assistantSuggestLighterDay;

  /// RD-28 · Chờ trả lời ở cuộc hỏi chung; cũng là nhãn đọc màn hình của ba chấm.
  ///
  /// In vi, this message translates to:
  /// **'La Cà đang nghĩ'**
  String get assistantThinking;

  /// RD-28 · Chờ trả lời ở cuộc theo chuyến.
  ///
  /// In vi, this message translates to:
  /// **'La Cà đang xem lịch trình'**
  String get assistantThinkingTrip;

  /// RD-28 · Gợi ý trong ô nhập, cuộc hỏi chung.
  ///
  /// In vi, this message translates to:
  /// **'Hỏi La Cà'**
  String get assistantInputHint;

  /// RD-28d · Gợi ý trong ô nhập, cuộc theo chuyến.
  ///
  /// In vi, this message translates to:
  /// **'Nhờ La Cà sửa lịch'**
  String get assistantInputHintTrip;

  /// RD-28 · Dòng nhỏ dưới ô nhập (assistant-api §3.6, TASK-121 §11 A6).
  ///
  /// In vi, this message translates to:
  /// **'Đừng gõ thông tin riêng tư'**
  String get assistantPrivacyNote;

  /// RD-28 · Nhãn nút gửi.
  ///
  /// In vi, this message translates to:
  /// **'Gửi'**
  String get assistantSend;

  /// RD-28 · Bong bóng khi trả lời failed, hết giờ hoặc rỗng (TASK-121 §11 A5).
  ///
  /// In vi, this message translates to:
  /// **'La Cà chưa trả lời được câu này. Bạn thử lại nhé.'**
  String get assistantReplyFailed;

  /// RD-28k · Dòng phụ khi hết lượt, dưới câu của máy chủ.
  ///
  /// In vi, this message translates to:
  /// **'Bạn vẫn tự sửa lịch trình được.'**
  String get assistantQuotaHint;

  /// RD-28b · Câu trình đọc màn hình của thẻ nơi đi.
  ///
  /// In vi, this message translates to:
  /// **'{name}. {reason}'**
  String assistantPlaceSemantics(String name, String reason);

  /// RD-28 · Nút dưới câu trả lời đã đủ thông tin, mở lại RD-31 điền sẵn (TASK-210).
  ///
  /// In vi, this message translates to:
  /// **'Xem lại thông tin chuyến'**
  String get assistantReviewTrip;

  /// RD-28 · Nút trên thanh Tạo chuyến (TASK-211).
  ///
  /// In vi, this message translates to:
  /// **'Tạo chuyến'**
  String get assistantCreateTrip;

  /// RD-28 · Câu trình đọc màn hình của nút Tạo chuyến.
  ///
  /// In vi, this message translates to:
  /// **'Tạo chuyến {places}'**
  String assistantCreateTripTo(String places);

  /// RD-28 · Thanh Tạo chuyến khi chưa nhắc nơi nào.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có nơi đến'**
  String get assistantNoDestination;

  /// RD-28 · Dòng phụ dưới Chưa có nơi đến.
  ///
  /// In vi, this message translates to:
  /// **'Chọn ở bước sau'**
  String get assistantPickDestinationLater;

  /// RD-28 · Số người trên thanh Tạo chuyến.
  ///
  /// In vi, this message translates to:
  /// **'{count} người'**
  String assistantTravelers(int count);

  /// RD-31 · Bong bóng La Cà khi mở từ chat (TASK-210, CR-024).
  ///
  /// In vi, this message translates to:
  /// **'Mình điền sẵn rồi nè. Bạn xem lại rồi bấm tạo nhé!'**
  String get tripPrefilledByLaCa;

  /// RD-28e · Tiêu đề thẻ đề xuất (TASK-122).
  ///
  /// In vi, this message translates to:
  /// **'Đề xuất thay đổi'**
  String get assistantProposalTitle;

  /// RD-28 · Tiêu đề thẻ đề xuất cũ đã hết hạn hoặc lịch đã đổi (TASK-208).
  ///
  /// In vi, this message translates to:
  /// **'Đề xuất trước đó'**
  String get assistantProposalPast;

  /// RD-28f · Tiêu đề thẻ sau Đồng ý, cũng là snackbar.
  ///
  /// In vi, this message translates to:
  /// **'Đã đổi lịch trình'**
  String get assistantProposalApplied;

  /// RD-28 · Tiêu đề thẻ sau Giữ nguyên, quá giờ hoặc lịch đã khác.
  ///
  /// In vi, this message translates to:
  /// **'Lịch trình giữ nguyên'**
  String get assistantProposalKept;

  /// RD-28e · Nút không áp đề xuất.
  ///
  /// In vi, this message translates to:
  /// **'Giữ nguyên'**
  String get assistantProposalKeep;

  /// RD-28e · Nút áp đề xuất.
  ///
  /// In vi, this message translates to:
  /// **'Đồng ý'**
  String get assistantProposalAccept;

  /// RD-28f · Nút về RD-63 ở ngày có thay đổi.
  ///
  /// In vi, this message translates to:
  /// **'Xem lịch trình'**
  String get assistantProposalView;

  /// RD-28 · Đề xuất quá giờ (isExpired hoặc 409 ITINERARY_PROPOSAL_EXPIRED).
  ///
  /// In vi, this message translates to:
  /// **'Đề xuất này đã quá giờ. Bạn nhờ La Cà lại nhé'**
  String get assistantProposalExpired;

  /// RD-28 · 409 ITINERARY_VERSION_CONFLICT, câu của assistant-api §3.4.
  ///
  /// In vi, this message translates to:
  /// **'Lịch trình đã khác lúc đề xuất. Bạn nhờ La Cà lại nhé'**
  String get assistantProposalConflict;

  /// RD-28 · Lịch đang lưu dở, chưa áp đề xuất (TASK-122 §11 A4).
  ///
  /// In vi, this message translates to:
  /// **'Lịch trình đang được lưu. Bạn thử lại sau một chút nhé.'**
  String get assistantProposalBusy;

  /// RD-28f · Nút trên snackbar Đã đổi lịch trình, sống 5 giây (TASK-124).
  ///
  /// In vi, this message translates to:
  /// **'Hoàn tác'**
  String get assistantProposalUndo;

  /// RD-28 · Snackbar sau khi Hoàn tác đề xuất xong (TASK-124 §11 A4).
  ///
  /// In vi, this message translates to:
  /// **'Đã hoàn tác'**
  String get assistantProposalUndone;

  /// RD-28 · 409 ITINERARY_VERSION_CONFLICT khi Hoàn tác, messageVi itinerary-api §4 (TASK-124).
  ///
  /// In vi, this message translates to:
  /// **'Lịch trình vừa được sửa ở thiết bị khác. Vui lòng tải lại.'**
  String get assistantProposalUndoConflict;

  /// RD-28e · Chênh lệch âm; amount đã định dạng tiền.
  ///
  /// In vi, this message translates to:
  /// **'Bớt {amount}, ước tính'**
  String assistantProposalLess(String amount);

  /// RD-28e · Chênh lệch dương; amount đã định dạng tiền.
  ///
  /// In vi, this message translates to:
  /// **'Thêm {amount}, ước tính'**
  String assistantProposalMore(String amount);

  /// RD-28e · differenceVnd null (TASK-122 §11 A3).
  ///
  /// In vi, this message translates to:
  /// **'Chênh lệch: chưa xác định'**
  String get assistantProposalCostUnknown;

  /// RD-28e · Cảnh báo nơi mới chưa có giờ mở cửa.
  ///
  /// In vi, this message translates to:
  /// **'{name}: chưa có giờ mở cửa — hãy kiểm tra trước khi đi'**
  String assistantProposalHoursUnknown(String name);

  /// RD-28e · Dòng thêm hoạt động.
  ///
  /// In vi, this message translates to:
  /// **'Thêm {name}'**
  String assistantChangeAdd(String name);

  /// RD-28e · Dòng bỏ hoạt động.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ {name}'**
  String assistantChangeRemove(String name);

  /// RD-28e · Dòng đổi quán bữa trưa.
  ///
  /// In vi, this message translates to:
  /// **'Quán ăn trưa'**
  String get assistantChangeLunch;

  /// RD-28e · Dòng đổi quán bữa tối.
  ///
  /// In vi, this message translates to:
  /// **'Quán ăn tối'**
  String get assistantChangeDinner;

  /// RD-28e · Dòng đổi quán cà phê.
  ///
  /// In vi, this message translates to:
  /// **'Cà phê'**
  String get assistantChangeCafe;

  /// RD-28e · Dòng đổi chỗ ở.
  ///
  /// In vi, this message translates to:
  /// **'Chỗ ở'**
  String get assistantChangeLodging;

  /// RD-28e · Phía cũ chưa có quán hoặc chỗ ở.
  ///
  /// In vi, this message translates to:
  /// **'chưa chọn'**
  String get assistantChangeNotChosen;

  /// RD-28e · Đề xuất bỏ quán của bữa.
  ///
  /// In vi, this message translates to:
  /// **'bỏ quán'**
  String get assistantChangeDropDining;

  /// RD-28e · Phần trình đọc màn hình của dòng thay đổi, đặt sau tên nơi nếu có.
  ///
  /// In vi, this message translates to:
  /// **'trước: {before}, sau: {after}'**
  String assistantChangeSemantics(String before, String after);

  /// RD-06 · Nhãn trình đọc màn hình của nút tròn "+" (TASK-148).
  ///
  /// In vi, this message translates to:
  /// **'Lưu hoặc thêm vào chuyến đi'**
  String get placeSaveFab;

  /// RD-06h · Tiêu đề tấm lưu nơi (TASK-148).
  ///
  /// In vi, this message translates to:
  /// **'Lưu hoặc thêm'**
  String get placeSaveSheetTitle;

  /// RD-06h · Nhãn trình đọc màn hình của ô ghi chú (TASK-148).
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú cho nơi này'**
  String get placeSaveNoteLabel;

  /// RD-06h · Chữ gợi ý trong ô ghi chú (TASK-148).
  ///
  /// In vi, this message translates to:
  /// **'Vì sao bạn lưu nơi này? Món nên thử, ai giới thiệu…'**
  String get placeSaveNoteHint;

  /// RD-06h · Dòng hành động khi chưa lưu hoặc đã sửa ghi chú (TASK-148).
  ///
  /// In vi, this message translates to:
  /// **'Lưu lại'**
  String get placeSaveAction;

  /// RD-06h · Dòng phụ của "Lưu lại" (TASK-148).
  ///
  /// In vi, this message translates to:
  /// **'Giữ lại để xem sau'**
  String get placeSaveActionHint;

  /// RD-06h · Dòng hành động khi nơi đã lưu (TASK-148).
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu'**
  String get placeSavedAction;

  /// RD-06h · Dòng phụ của "Đã lưu" (TASK-148).
  ///
  /// In vi, this message translates to:
  /// **'Chạm để bỏ lưu'**
  String get placeSavedActionHint;

  /// RD-06 · Snackbar sau khi lưu nơi (TASK-148).
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu nơi này'**
  String get placeSavedSnack;

  /// RD-06h · Thay dòng hành động khi tải danh sách đã lưu lỗi (TASK-148).
  ///
  /// In vi, this message translates to:
  /// **'Chưa tải được trạng thái lưu.'**
  String get placeSaveStatusFailed;

  /// RD-06d · Nhãn trình đọc màn hình của dấu trang rỗng (TASK-148).
  ///
  /// In vi, this message translates to:
  /// **'Lưu {name}'**
  String placeSaveSemantics(String name);

  /// RD-36m, 36n, RD-06 · Snackbar sau khi bỏ lưu (TASK-148).
  ///
  /// In vi, this message translates to:
  /// **'Đã bỏ lưu'**
  String get savedRemoved;

  /// RD-36m, 36n, RD-06d · Nhãn trình đọc màn hình của dấu trang đặc (TASK-148).
  ///
  /// In vi, this message translates to:
  /// **'Bỏ lưu {name}'**
  String savedRemoveSemantics(String name);

  /// RD-02 · Lớp (TASK-133).
  ///
  /// In vi, this message translates to:
  /// **'Đề xuất'**
  String get exploreMapLayerRecommended;

  /// RD-02 · Lớp và chip (TASK-133).
  ///
  /// In vi, this message translates to:
  /// **'Tham quan'**
  String get exploreMapLayerAttractions;

  /// RD-02 · Lớp (TASK-133).
  ///
  /// In vi, this message translates to:
  /// **'Ăn uống'**
  String get exploreMapLayerDining;

  /// RD-02 · Ô mở màn Tìm (TASK-133).
  ///
  /// In vi, this message translates to:
  /// **'Tìm địa điểm'**
  String get exploreMapSearch;

  /// RD-02 · Tay nắm tấm dưới (TASK-133).
  ///
  /// In vi, this message translates to:
  /// **'Mở rộng'**
  String get exploreMapExpand;

  /// RD-02 · Tay nắm tấm dưới (TASK-133).
  ///
  /// In vi, this message translates to:
  /// **'Thu gọn'**
  String get exploreMapCollapse;

  /// RD-02 · Lớp Đề xuất (TASK-133).
  ///
  /// In vi, this message translates to:
  /// **'Sáng nay đi đâu?'**
  String get exploreMapMorning;

  /// RD-02 · Lớp Đề xuất (TASK-133).
  ///
  /// In vi, this message translates to:
  /// **'Cà phê'**
  String get exploreMapChipCoffee;

  /// RD-02 · Lớp Đề xuất (TASK-133).
  ///
  /// In vi, this message translates to:
  /// **'Ăn sáng'**
  String get exploreMapChipBreakfast;

  /// RD-02 · Lớp Đề xuất (TASK-133).
  ///
  /// In vi, this message translates to:
  /// **'Nổi bật quanh {city}'**
  String exploreMapFeatured(String city);

  /// RD-02 · Tiêu đề lớp Tham quan, Ăn uống (TASK-133).
  ///
  /// In vi, this message translates to:
  /// **'{layer} quanh {city}'**
  String exploreMapAround(String layer, String city);

  /// RD-02 · RD-02l (TASK-133).
  ///
  /// In vi, this message translates to:
  /// **'Chưa có dữ liệu nơi tham quan ở {city}'**
  String exploreMapEmptyAttractions(String city);

  /// RD-02 · RD-02l (TASK-133).
  ///
  /// In vi, this message translates to:
  /// **'Chưa có dữ liệu quán ăn ở {city}'**
  String exploreMapEmptyDining(String city);

  /// RD-02 · RD-02l (TASK-133).
  ///
  /// In vi, this message translates to:
  /// **'Bạn vẫn có thể kể cho AI để được gợi ý nơi đi ở đây.'**
  String get exploreMapEmptyBody;

  /// RD-02 · Thẻ nơi (TASK-133).
  ///
  /// In vi, this message translates to:
  /// **'Địa chỉ chưa xác định'**
  String get exploreMapAddressUnknown;

  /// RD-02 · Tấm 02j, gợi ý của nút tên thành phố (TASK-134).
  ///
  /// In vi, this message translates to:
  /// **'Đổi thành phố'**
  String get exploreMapChangeCity;

  /// RD-02 · Ô tìm ở tấm 02j (TASK-134).
  ///
  /// In vi, this message translates to:
  /// **'Tìm tỉnh, thành phố'**
  String get exploreMapCitySearch;

  /// RD-02 · Tấm 02j (TASK-134).
  ///
  /// In vi, this message translates to:
  /// **'Tìm gần đây'**
  String get exploreMapCityRecent;

  /// RD-02 · Tấm 02j (TASK-134).
  ///
  /// In vi, this message translates to:
  /// **'Xoá hết'**
  String get exploreMapCityRecentClear;

  /// RD-02 · Tấm 02j (TASK-134).
  ///
  /// In vi, this message translates to:
  /// **'Điểm đến gợi ý'**
  String get exploreMapCitySuggested;

  /// RD-02 · Dòng phụ của một thành phố ở tấm 02j (TASK-134).
  ///
  /// In vi, this message translates to:
  /// **'Việt Nam'**
  String get exploreMapCityCountry;

  /// RD-02 · Trình đọc màn hình, dòng thành phố đang xem ở tấm 02j (TASK-134).
  ///
  /// In vi, this message translates to:
  /// **'đang chọn'**
  String get exploreMapCityCurrent;

  /// RD-02 · Tấm 02j, tìm không thấy (TASK-134).
  ///
  /// In vi, this message translates to:
  /// **'Chưa có “{query}”. Ứng dụng đang có {count} điểm đến trong nước.'**
  String exploreMapCityNotFound(String query, int count);

  /// RD-02 · Thẻ đầu lớp Đề xuất (TASK-134).
  ///
  /// In vi, this message translates to:
  /// **'Đang đi'**
  String get exploreMapOngoing;

  /// RD-02 · Thẻ đầu lớp Đề xuất (TASK-134).
  ///
  /// In vi, this message translates to:
  /// **'Lên lịch ở {city} cùng AI'**
  String exploreMapPlanTitle(String city);

  /// RD-02 · Thẻ đầu lớp Đề xuất (TASK-134).
  ///
  /// In vi, this message translates to:
  /// **'Kể ngày đi và sở thích, AI gợi ý tới 3 phương án.'**
  String get exploreMapPlanBody;

  /// RD-02 · Nút ở lớp chưa có dữ liệu (02l) (TASK-134).
  ///
  /// In vi, this message translates to:
  /// **'Lên lịch với AI'**
  String get exploreMapPlanAction;

  /// RD-02 · Snackbar (TASK-134).
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu {name}.'**
  String exploreMapPlaceSaved(String name);

  /// RD-02 · Snackbar (TASK-134).
  ///
  /// In vi, this message translates to:
  /// **'Đã bỏ lưu.'**
  String get exploreMapPlaceUnsaved;

  /// RD-02 · Lớp, và tiêu đề khi lớp chưa có gì (TASK-164).
  ///
  /// In vi, this message translates to:
  /// **'Bạn bè'**
  String get exploreMapLayerFriends;

  /// RD-02 · Lớp và chip (TASK-164).
  ///
  /// In vi, this message translates to:
  /// **'Sự kiện'**
  String get exploreMapLayerEvents;

  /// RD-02 · Lớp (TASK-164).
  ///
  /// In vi, this message translates to:
  /// **'Tour & vé'**
  String get exploreMapLayerTours;

  /// RD-02 · Lớp (TASK-164).
  ///
  /// In vi, this message translates to:
  /// **'Lịch trình'**
  String get exploreMapLayerItineraries;

  /// RD-02 · Tiêu đề lớp Sự kiện, Tour & vé, Lịch trình (TASK-164).
  ///
  /// In vi, this message translates to:
  /// **'{layer} tại {city}'**
  String exploreMapAt(String layer, String city);

  /// RD-02 · Tiêu đề lớp Bạn bè (TASK-164).
  ///
  /// In vi, this message translates to:
  /// **'Bạn bè ở {city}'**
  String exploreMapFriends(String city);

  /// RD-02 · Dòng nhỏ cạnh tiêu đề lớp Bạn bè (TASK-164).
  ///
  /// In vi, this message translates to:
  /// **'{count} lịch trình'**
  String exploreMapFriendsCount(int count);

  /// RD-02 · RD-02b, chưa theo dõi ai (TASK-164).
  ///
  /// In vi, this message translates to:
  /// **'Theo dõi bạn bè để xem họ đã đi đâu'**
  String get exploreMapFriendsNoneTitle;

  /// RD-02 · RD-02b, chưa theo dõi ai (TASK-164).
  ///
  /// In vi, this message translates to:
  /// **'Check-in và lịch trình công khai của người bạn theo dõi sẽ hiện trên bản đồ.'**
  String get exploreMapFriendsNoneBody;

  /// RD-02 · Lớp Bạn bè rỗng (TASK-164).
  ///
  /// In vi, this message translates to:
  /// **'Bạn bè chưa chia sẻ chuyến nào ở {city}'**
  String exploreMapFriendsEmptyTitle(String city);

  /// RD-02 · Lớp Bạn bè rỗng (TASK-164).
  ///
  /// In vi, this message translates to:
  /// **'Theo dõi thêm người để thấy nhiều nơi hơn.'**
  String get exploreMapFriendsEmptyBody;

  /// RD-02 · Nút ở lớp Bạn bè rỗng, mở màn Tìm (TASK-164).
  ///
  /// In vi, this message translates to:
  /// **'Tìm bạn bè'**
  String get exploreMapFriendsFind;

  /// RD-02 · RD-02l (TASK-164).
  ///
  /// In vi, this message translates to:
  /// **'Chưa có dữ liệu sự kiện ở {city}'**
  String exploreMapEmptyEvents(String city);

  /// RD-02 · RD-02l (TASK-164).
  ///
  /// In vi, this message translates to:
  /// **'Chưa có dữ liệu tour ở {city}'**
  String exploreMapEmptyTours(String city);

  /// RD-02 · RD-02l (TASK-164).
  ///
  /// In vi, this message translates to:
  /// **'Chưa có dữ liệu lịch trình ở {city}'**
  String exploreMapEmptyItineraries(String city);

  /// RD-02 · Dòng nhỏ cạnh tiêu đề lớp Sự kiện (TASK-164).
  ///
  /// In vi, this message translates to:
  /// **'{count} sự kiện'**
  String exploreMapEventCount(int count);

  /// RD-02 · Chip lọc sự kiện (TASK-164).
  ///
  /// In vi, this message translates to:
  /// **'Tất cả'**
  String get exploreMapEventAll;

  /// RD-02 · Chip lọc, và ngày của một sự kiện (TASK-164).
  ///
  /// In vi, this message translates to:
  /// **'Hôm nay'**
  String get exploreMapToday;

  /// RD-02 · Ngày của một sự kiện (TASK-164).
  ///
  /// In vi, this message translates to:
  /// **'Ngày mai'**
  String get exploreMapTomorrow;

  /// RD-02 · Chip lọc sự kiện (TASK-164).
  ///
  /// In vi, this message translates to:
  /// **'Cuối tuần'**
  String get exploreMapEventWeekend;

  /// RD-02 · Chip lọc sự kiện (TASK-164).
  ///
  /// In vi, this message translates to:
  /// **'Tháng này'**
  String get exploreMapEventMonth;

  /// RD-02 · Nhóm sự kiện (TASK-164).
  ///
  /// In vi, this message translates to:
  /// **'Đang diễn ra'**
  String get exploreMapEventOngoing;

  /// RD-02 · Nhóm sự kiện (TASK-164).
  ///
  /// In vi, this message translates to:
  /// **'Sắp tới'**
  String get exploreMapEventUpcoming;

  /// RD-02 · Nhóm sự kiện (TASK-164).
  ///
  /// In vi, this message translates to:
  /// **'Chưa rõ ngày'**
  String get exploreMapEventUndated;

  /// RD-02 · Lọc sự kiện ra rỗng (TASK-164).
  ///
  /// In vi, this message translates to:
  /// **'Không có sự kiện nào trong thời gian này.'**
  String get exploreMapEventNone;

  /// RD-02 · Vé của một sự kiện (TASK-164).
  ///
  /// In vi, this message translates to:
  /// **'Miễn phí'**
  String get exploreMapEventFree;

  /// RD-02 · Vé của một sự kiện (TASK-164).
  ///
  /// In vi, this message translates to:
  /// **'Vé chưa xác định'**
  String get exploreMapEventTicketUnknown;

  /// RD-02 · Giờ của một sự kiện (TASK-164).
  ///
  /// In vi, this message translates to:
  /// **'Giờ chưa xác định'**
  String get exploreMapEventTimeUnknown;

  /// RD-63 · Nút dưới hàng ngày, mở RD-28 theo chuyến.
  ///
  /// In vi, this message translates to:
  /// **'Nhờ La Cà xếp lại'**
  String get itineraryAskRearrange;

  /// RD-63 · Tiêu đề dải nơi tham quan.
  ///
  /// In vi, this message translates to:
  /// **'Điểm đến quanh {city}'**
  String suggestAttractionTitle(String city);

  /// RD-63 · Dòng phụ khi lấy quanh một nơi trong ngày.
  ///
  /// In vi, this message translates to:
  /// **'Các điểm tham quan gần {place}'**
  String suggestAttractionNear(String place);

  /// RD-63 · Dòng phụ khi ngày chưa có nơi làm mốc.
  ///
  /// In vi, this message translates to:
  /// **'Các điểm tham quan ở điểm đến này'**
  String get suggestAttractionAll;

  /// RD-63 · Tiêu đề dải quán ăn.
  ///
  /// In vi, this message translates to:
  /// **'Quán ăn quanh {city}'**
  String suggestDiningTitle(String city);

  /// RD-63 · Dòng phụ khi lấy quanh một nơi trong ngày.
  ///
  /// In vi, this message translates to:
  /// **'Các quán ăn gần {place}'**
  String suggestDiningNear(String place);

  /// RD-63 · Dòng phụ khi ngày chưa có nơi làm mốc.
  ///
  /// In vi, this message translates to:
  /// **'Các quán ăn ở điểm đến này'**
  String get suggestDiningAll;

  /// RD-63 · Tiêu đề dải chuyến công khai.
  ///
  /// In vi, this message translates to:
  /// **'Lịch trình đi {city}'**
  String suggestTripsTitle(String city);

  /// RD-63 · Dòng phụ của dải chuyến công khai.
  ///
  /// In vi, this message translates to:
  /// **'Chuyến đi công khai của người khác'**
  String get suggestTripsHint;

  /// RD-63 · Số ngày của chuyến công khai.
  ///
  /// In vi, this message translates to:
  /// **'{days} ngày'**
  String suggestTripDays(int days);

  /// RD-63 · Số người của chuyến công khai.
  ///
  /// In vi, this message translates to:
  /// **'{people} người'**
  String suggestTripPeople(int people);

  /// RD-63 · Dòng dưới tên người đăng.
  ///
  /// In vi, this message translates to:
  /// **'đã chia sẻ chuyến đi · {date}'**
  String suggestTripShared(String date);

  /// RD-63 · Nhãn nút mũi tên của dải.
  ///
  /// In vi, this message translates to:
  /// **'Xem tất cả: {title}'**
  String suggestSeeAll(String title);

  /// RD-63 · Tên bữa cà phê trên dòng thời gian.
  ///
  /// In vi, this message translates to:
  /// **'Cà phê'**
  String get stayCafe;

  /// RD-63 · Tiêu đề tấm đổi quán.
  ///
  /// In vi, this message translates to:
  /// **'Đổi quán bữa trưa'**
  String get mealChangeLunch;

  /// RD-63 · Tiêu đề tấm đổi quán.
  ///
  /// In vi, this message translates to:
  /// **'Đổi quán bữa tối'**
  String get mealChangeDinner;

  /// RD-63 · Tiêu đề tấm đổi quán.
  ///
  /// In vi, this message translates to:
  /// **'Đổi quán cà phê'**
  String get mealChangeCafe;

  /// RD-63 · Dòng trên thẻ quán khi bữa chỉ có một quán.
  ///
  /// In vi, this message translates to:
  /// **'Đổi quán'**
  String get mealChange;

  /// RD-63 · Nhãn của quán đang chọn trong tấm đổi quán.
  ///
  /// In vi, this message translates to:
  /// **'Đang chọn'**
  String get mealCurrent;

  /// RD-63 · Tiêu đề nhóm trong tấm đổi quán.
  ///
  /// In vi, this message translates to:
  /// **'Gợi ý khác cho bữa này'**
  String get mealOthers;

  /// RD-63 · Tiêu đề nhóm trong tấm đổi quán.
  ///
  /// In vi, this message translates to:
  /// **'Quán khác gần đây'**
  String get mealNearby;

  /// RD-63 · Nhãn đọc của nút Xoá ở quán đang chọn trong tấm đổi quán.
  ///
  /// In vi, this message translates to:
  /// **'Xoá {place}'**
  String mealRemoveThis(String place);

  /// RD-63 · Hộp hỏi trước khi xoá quán của một bữa.
  ///
  /// In vi, this message translates to:
  /// **'Xoá {place} khỏi lịch?'**
  String mealRemoveTitle(String place);

  /// RD-63 · Nội dung hộp hỏi xoá quán bữa trưa.
  ///
  /// In vi, this message translates to:
  /// **'Ngày này sẽ không còn quán gợi ý cho bữa trưa. Các nơi khác giữ nguyên giờ.'**
  String get mealRemoveLunch;

  /// RD-63 · Nội dung hộp hỏi xoá quán bữa tối.
  ///
  /// In vi, this message translates to:
  /// **'Ngày này sẽ không còn quán gợi ý cho bữa tối. Các nơi khác giữ nguyên giờ.'**
  String get mealRemoveDinner;

  /// RD-63 · Nội dung hộp hỏi xoá quán cà phê.
  ///
  /// In vi, this message translates to:
  /// **'Ngày này sẽ không còn quán cà phê gợi ý. Các nơi khác giữ nguyên giờ.'**
  String get mealRemoveCafe;

  /// RD-63 · Tấm đổi quán không có quán nào khác.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có quán khác để đổi.'**
  String get mealNoOther;

  /// RD-63 · Nút chọn một quán.
  ///
  /// In vi, this message translates to:
  /// **'Chọn'**
  String get placeChoose;

  /// RD-63 · Nhãn đọc của nút Chọn.
  ///
  /// In vi, this message translates to:
  /// **'Chọn {place}'**
  String placeChooseThis(String place);

  /// RD-63 · Nút trong tấm của nơi gợi ý.
  ///
  /// In vi, this message translates to:
  /// **'Thêm vào lịch'**
  String get suggestAdd;

  /// RD-63 · Tiêu đề danh sách nơi thay được.
  ///
  /// In vi, this message translates to:
  /// **'Hoặc thay một nơi trong ngày {day}'**
  String suggestReplaceTitle(int day);

  /// RD-63 · Nút thay một nơi trong ngày.
  ///
  /// In vi, this message translates to:
  /// **'Thay'**
  String get suggestReplace;

  /// RD-63 · Nhãn đọc của nút Thay.
  ///
  /// In vi, this message translates to:
  /// **'Thay {place}'**
  String suggestReplaceThis(String place);

  /// RD-63 · Nút mở chi tiết nơi gợi ý.
  ///
  /// In vi, this message translates to:
  /// **'Xem chi tiết'**
  String get suggestDetail;

  /// RD-63 · Câu báo sau khi thay, kèm Hoàn tác.
  ///
  /// In vi, this message translates to:
  /// **'Đã đổi {from} thành {to}'**
  String suggestReplaced(String from, String to);

  /// RD-63 · Trong lúc gửi lần thay nơi, đổi quán.
  ///
  /// In vi, this message translates to:
  /// **'Đang lưu lịch trình…'**
  String get suggestSaving;

  /// RD-63 · Nơi định thay đã khác trong lúc tấm còn mở; không ghi gì.
  ///
  /// In vi, this message translates to:
  /// **'Lịch vừa thay đổi. Bạn chọn lại nhé.'**
  String get suggestStale;

  /// RD-63 · Thay tên thành phố trong tiêu đề dải khi chưa biết.
  ///
  /// In vi, this message translates to:
  /// **'nơi này'**
  String get suggestThisPlace;

  /// RD-36f · Tên công tắc mở công khai hồ sơ (TASK-167).
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ công khai'**
  String get meProfilePublicTitle;

  /// RD-36f · Câu dưới công tắc khi hồ sơ riêng tư.
  ///
  /// In vi, this message translates to:
  /// **'Người khác mở trang của bạn chỉ thấy ảnh, tên và tên người dùng.'**
  String get meProfilePublicOff;

  /// RD-36f · Câu dưới công tắc khi hồ sơ công khai.
  ///
  /// In vi, this message translates to:
  /// **'Người khác xem được giới thiệu, người theo dõi, lượt thích và chuyến bạn để công khai.'**
  String get meProfilePublicOn;

  /// RD-58 · Tiêu đề tấm · TASK-030.
  ///
  /// In vi, this message translates to:
  /// **'Di chuyển'**
  String get legTitle;

  /// RD-58 · Nhãn đọc của phần chặng ở cột trái RD-63 · TASK-030.
  ///
  /// In vi, this message translates to:
  /// **'Xem chặng di chuyển'**
  String get legOpen;

  /// RD-58 · Giờ xong nơi trước · TASK-030.
  ///
  /// In vi, this message translates to:
  /// **'Xong lúc {time}'**
  String legDoneAt(String time);

  /// RD-58 · Giờ bắt đầu nơi sau · TASK-030.
  ///
  /// In vi, this message translates to:
  /// **'Bắt đầu {time}'**
  String legStartsAt(String time);

  /// RD-58 · Cảnh báo tới sau giờ bắt đầu · TASK-030.
  ///
  /// In vi, this message translates to:
  /// **'Tới nơi lúc {time}, trễ {late}'**
  String legLate(String time, String late);

  /// RD-58 · Ô số · TASK-030.
  ///
  /// In vi, this message translates to:
  /// **'Thời gian'**
  String get legDuration;

  /// RD-58 · Thời gian biết và bằng 0 · TASK-030.
  ///
  /// In vi, this message translates to:
  /// **'0 phút'**
  String get legZeroMinutes;

  /// RD-58 · Ô số · TASK-030.
  ///
  /// In vi, this message translates to:
  /// **'Quãng đường'**
  String get legDistance;

  /// RD-58 · Ô số · TASK-030.
  ///
  /// In vi, this message translates to:
  /// **'Chi phí'**
  String get legCost;

  /// RD-58 · Chi phí biết và bằng 0 · TASK-030.
  ///
  /// In vi, this message translates to:
  /// **'Miễn phí'**
  String get legFree;

  /// RD-58 · Dòng dưới ba ô khi biết thời gian · TASK-030.
  ///
  /// In vi, this message translates to:
  /// **'Ước tính theo dữ liệu bản đồ'**
  String get legEstimated;

  /// RD-36 · Nhãn nút trên ảnh cho trình đọc màn hình · TASK-169.
  ///
  /// In vi, this message translates to:
  /// **'Đổi ảnh đại diện'**
  String get avatarChange;

  /// RD-36 · Nhãn nút trên ảnh khi đang tải · TASK-169.
  ///
  /// In vi, this message translates to:
  /// **'Dừng tải ảnh'**
  String get avatarStop;

  /// RD-36h · Dòng trong tấm Ảnh đại diện · TASK-169.
  ///
  /// In vi, this message translates to:
  /// **'Chọn từ thư viện'**
  String get avatarPickLibrary;

  /// RD-36h · Dòng trong tấm Ảnh đại diện · TASK-169.
  ///
  /// In vi, this message translates to:
  /// **'Chụp ảnh'**
  String get avatarPickCamera;

  /// RD-36h · Dòng bỏ ảnh, chỉ khi đang có ảnh · TASK-169.
  ///
  /// In vi, this message translates to:
  /// **'Dùng hình mặc định'**
  String get avatarUseDefault;

  /// RD-36h · Câu cuối tấm · TASK-169.
  ///
  /// In vi, this message translates to:
  /// **'Mọi người đều thấy ảnh này, kể cả khi hồ sơ riêng tư.'**
  String get avatarAudience;

  /// RD-36 · Dòng dưới ảnh · TASK-169.
  ///
  /// In vi, this message translates to:
  /// **'Đang tải ảnh lên'**
  String get avatarUploading;

  /// RD-36 · Báo sau khi bỏ ảnh · TASK-169.
  ///
  /// In vi, this message translates to:
  /// **'Đã về hình mặc định'**
  String get avatarRemoved;

  /// RD-36f · Dòng dưới ảnh trong tấm Sửa hồ sơ · TASK-169.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh đổi ngay, không cần bấm Lưu.'**
  String get avatarAppliesNow;

  /// RD-36 · Nút trong câu lỗi · TASK-169.
  ///
  /// In vi, this message translates to:
  /// **'Chọn ảnh khác'**
  String get avatarPickOther;

  /// RD-36 · Lỗi kiểm nội dung (AC-NN-87.3) · TASK-169.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh này không phù hợp quy tắc cộng đồng.'**
  String get avatarRejected;

  /// RD-36 · Lỗi cỡ ảnh · TASK-169.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh quá 10 MB. Hãy chọn ảnh nhỏ hơn.'**
  String get avatarTooBig;

  /// RD-36 · Lỗi định dạng · TASK-169.
  ///
  /// In vi, this message translates to:
  /// **'Định dạng ảnh này chưa được hỗ trợ.'**
  String get avatarUnsupported;

  /// RD-36 · Lỗi ảnh khác · TASK-169.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh này không dùng được ở đây. Hãy chọn lại ảnh.'**
  String get avatarUnusable;

  /// RD-36 · Lỗi mở thư viện, máy ảnh · TASK-169.
  ///
  /// In vi, this message translates to:
  /// **'Không mở được thư viện hoặc máy ảnh.'**
  String get avatarPickerFailed;

  /// RD-36h · Tên tấm giải thích trước hộp xin quyền của Android · TASK-177.
  ///
  /// In vi, this message translates to:
  /// **'Cho phép dùng máy ảnh'**
  String get cameraPermissionTitle;

  /// RD-36h · Câu giải thích quyền máy ảnh · TASK-177.
  ///
  /// In vi, this message translates to:
  /// **'Travel Connect cần quyền máy ảnh để bạn chụp ảnh. App chỉ mở máy ảnh khi bạn bấm “Chụp ảnh”.'**
  String get cameraPermissionBody;

  /// RD-36h · Nút mở hộp xin quyền của Android · TASK-177.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục'**
  String get permissionContinue;

  /// RD-36h · Nút chưa xin quyền · TASK-177.
  ///
  /// In vi, this message translates to:
  /// **'Để sau'**
  String get permissionLater;

  /// RD-36 · Nút mở trang cài đặt của app khi bị từ chối quyền · TASK-177.
  ///
  /// In vi, this message translates to:
  /// **'Mở Cài đặt'**
  String get permissionOpenSettings;

  /// RD-36 · Câu khi bị từ chối quyền máy ảnh · TASK-177.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có quyền dùng máy ảnh.'**
  String get cameraDenied;

  /// RD-36h · Tên tấm giải thích trước hộp xin quyền của Android · TASK-178.
  ///
  /// In vi, this message translates to:
  /// **'Cho phép xem ảnh'**
  String get photosPermissionTitle;

  /// RD-36h · Câu giải thích quyền xem ảnh · TASK-178.
  ///
  /// In vi, this message translates to:
  /// **'Travel Connect cần quyền xem ảnh để hiện ảnh trong máy ngay tại đây. Chỉ ảnh bạn chọn mới được tải lên.'**
  String get photosPermissionBody;

  /// RD-36h · Nút mở trình chọn ảnh của Android · TASK-178.
  ///
  /// In vi, this message translates to:
  /// **'Chọn ảnh mà không cấp quyền'**
  String get photosPermissionSkip;

  /// Lưới ảnh · Tên tấm · TASK-178.
  ///
  /// In vi, this message translates to:
  /// **'Chọn ảnh'**
  String get photoGridTitle;

  /// Lưới ảnh · Nhãn cho trình đọc màn hình khi đang tải · TASK-178.
  ///
  /// In vi, this message translates to:
  /// **'Đang tải ảnh trong máy'**
  String get photoGridLoading;

  /// Lưới ảnh · Nhãn từng ô cho trình đọc màn hình · TASK-178.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh {number}'**
  String photoGridItem(int number);

  /// Lưới ảnh · Người dùng chỉ cho xem một số ảnh · TASK-178.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đang cho app xem {count} ảnh.'**
  String photoGridLimited(int count);

  /// Lưới ảnh · Nút mở hộp chọn thêm ảnh của Android · TASK-178.
  ///
  /// In vi, this message translates to:
  /// **'Chọn thêm'**
  String get photoGridSelectMore;

  /// Lưới ảnh · Trạng thái rỗng · TASK-178.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có ảnh nào trong máy'**
  String get photoGridEmptyTitle;

  /// Lưới ảnh · Trạng thái lỗi · TASK-178.
  ///
  /// In vi, this message translates to:
  /// **'Không đọc được ảnh trong máy'**
  String get photoGridErrorTitle;

  /// Lưới ảnh · Câu dưới trạng thái lỗi · TASK-178.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại, hoặc chọn bằng trình chọn ảnh của điện thoại.'**
  String get photoGridErrorHint;

  /// Lưới ảnh · Nút ở trạng thái lỗi · TASK-178.
  ///
  /// In vi, this message translates to:
  /// **'Mở trình chọn ảnh'**
  String get photoGridOpenPicker;

  /// RD-36h · Câu dưới trạng thái rỗng của lưới ảnh · TASK-178.
  ///
  /// In vi, this message translates to:
  /// **'Chụp một tấm để dùng làm ảnh đại diện.'**
  String get avatarGridEmptyHint;

  /// RD-06 · Khối điểm trung bình lớn (TASK-184).
  ///
  /// In vi, this message translates to:
  /// **'Tổng quan đánh giá'**
  String get placeReviewOverall;

  /// RD-06 · Số lượt cạnh điểm lớn (TASK-184).
  ///
  /// In vi, this message translates to:
  /// **'{count} đánh giá'**
  String placeReviewCount(int count);

  /// RD-06 · Khối năm sao khi mình chưa chấm (TASK-184).
  ///
  /// In vi, this message translates to:
  /// **'Xếp hạng và đánh giá'**
  String get placeReviewInvite;

  /// RD-06 · Câu mời chấm sao (TASK-184).
  ///
  /// In vi, this message translates to:
  /// **'Chia sẻ trải nghiệm để giúp người đi sau.'**
  String get placeReviewInviteHint;

  /// RD-06 · Khối đánh giá của mình (TASK-184).
  ///
  /// In vi, this message translates to:
  /// **'Đánh giá của bạn'**
  String get placeReviewMine;

  /// RD-06 · Nhãn trình đọc màn hình của nút sửa (TASK-184).
  ///
  /// In vi, this message translates to:
  /// **'Sửa đánh giá'**
  String get placeReviewEdit;

  /// RD-06, 06k · Nhãn trình đọc màn hình của hàng sao và từng sao (TASK-184).
  ///
  /// In vi, this message translates to:
  /// **'{stars} sao'**
  String placeReviewStars(String stars);

  /// RD-06k · Chữ theo số sao đang chọn (TASK-184).
  ///
  /// In vi, this message translates to:
  /// **'{stars, select, 1{Tệ} 2{Chưa ổn} 3{Tạm được} 4{Thích} other{Rất thích}}'**
  String placeReviewStarWord(String stars);

  /// RD-06k · Dòng dưới tên mình (TASK-184).
  ///
  /// In vi, this message translates to:
  /// **'Mọi người dùng app đều xem được đánh giá này'**
  String get placeReviewVisibility;

  /// RD-06k · Gợi ý trong ô lời đánh giá (TASK-184).
  ///
  /// In vi, this message translates to:
  /// **'Kể thêm nếu bạn muốn'**
  String get placeReviewContentHint;

  /// RD-06k · Nút chính khi chấm lần đầu (TASK-184).
  ///
  /// In vi, this message translates to:
  /// **'Gửi đánh giá'**
  String get placeReviewSubmit;

  /// RD-06k · Nút chính khi sửa (TASK-184).
  ///
  /// In vi, this message translates to:
  /// **'Lưu'**
  String get placeReviewSave;

  /// RD-06k · Nút xoá (TASK-184).
  ///
  /// In vi, this message translates to:
  /// **'Xoá đánh giá'**
  String get placeReviewDelete;

  /// RD-06 · Snackbar sau khi chấm lần đầu (TASK-184).
  ///
  /// In vi, this message translates to:
  /// **'Cảm ơn bạn đã đánh giá'**
  String get placeReviewSent;

  /// RD-06 · Snackbar sau khi sửa (TASK-184).
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu đánh giá'**
  String get placeReviewUpdated;

  /// RD-06 · Snackbar sau khi xoá, có Hoàn tác (TASK-184).
  ///
  /// In vi, this message translates to:
  /// **'Đã xoá đánh giá'**
  String get placeReviewRemoved;

  /// RD-06 · Thời gian viết dưới 1 phút (TASK-184).
  ///
  /// In vi, this message translates to:
  /// **'Vừa xong'**
  String get placeReviewJustNow;

  /// RD-06 · Thời gian viết dưới 1 giờ (TASK-184).
  ///
  /// In vi, this message translates to:
  /// **'{count} phút trước'**
  String placeReviewMinutesAgo(int count);

  /// RD-06 · Thời gian viết dưới 24 giờ (TASK-184).
  ///
  /// In vi, this message translates to:
  /// **'{count} giờ trước'**
  String placeReviewHoursAgo(int count);

  /// RD-06 · Thời gian viết dưới 7 ngày (TASK-184).
  ///
  /// In vi, this message translates to:
  /// **'{count} ngày trước'**
  String placeReviewDaysAgo(int count);

  /// RD-06 · Thời gian viết dưới 30 ngày (TASK-184).
  ///
  /// In vi, this message translates to:
  /// **'{count} tuần trước'**
  String placeReviewWeeksAgo(int count);

  /// RD-06 · Thời gian viết dưới 365 ngày (TASK-184).
  ///
  /// In vi, this message translates to:
  /// **'{count} tháng trước'**
  String placeReviewMonthsAgo(int count);

  /// RD-06 · Thời gian viết từ 365 ngày (TASK-184).
  ///
  /// In vi, this message translates to:
  /// **'{count} năm trước'**
  String placeReviewYearsAgo(int count);

  /// Lưới ảnh chọn nhiều · Dòng dưới tên tấm · TASK-190.
  ///
  /// In vi, this message translates to:
  /// **'Còn chọn được {count} ảnh'**
  String photoGridRemaining(int count);

  /// Lưới ảnh chọn nhiều · Nút trả ảnh, chưa chọn thì bị khoá · TASK-190.
  ///
  /// In vi, this message translates to:
  /// **'{count, plural, =0{Thêm ảnh} other{Thêm {count} ảnh}}'**
  String photoGridAdd(int count);

  /// Lưới ảnh chọn nhiều · Nhãn ô đang chọn cho trình đọc màn hình · TASK-190.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh {number}, đã chọn, thứ {order}'**
  String photoGridItemChosen(int number, int order);

  /// RD-50 bước 1 · Chưa có ảnh · TASK-190.
  ///
  /// In vi, this message translates to:
  /// **'Thêm ít nhất một ảnh nơi bạn đang ở'**
  String get checkinPhotosEmpty;

  /// RD-50 bước 1 · Nút mở lưới ảnh hoặc trình chọn của Android · TASK-190.
  ///
  /// In vi, this message translates to:
  /// **'Chọn ảnh có sẵn'**
  String get checkinPickExisting;

  /// RD-50 bước 1 · Nhãn ô "+" và tên tấm chọn cách thêm · TASK-190.
  ///
  /// In vi, this message translates to:
  /// **'Thêm ảnh'**
  String get checkinAddPhoto;

  /// RD-50 bước 1 · Dưới ảnh đang xem · TASK-190.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh {index}/{total}'**
  String checkinPhotoPosition(int index, int total);

  /// RD-50 bước 1 · Khi đã đủ ảnh · TASK-190.
  ///
  /// In vi, this message translates to:
  /// **'Đủ 6 ảnh cho một bài'**
  String get checkinPhotosFull;

  /// RD-50 bước 1 · Khi chọn quá số ảnh · TASK-190.
  ///
  /// In vi, this message translates to:
  /// **'Mỗi bài tối đa 6 ảnh.'**
  String get checkinPhotosMax;

  /// RD-50 bước 1 · Nút bỏ ảnh đang xem · TASK-190.
  ///
  /// In vi, this message translates to:
  /// **'Xoá ảnh này'**
  String get checkinPhotoRemove;

  /// RD-50 bước 1 · Snackbar kèm Hoàn tác · TASK-190.
  ///
  /// In vi, this message translates to:
  /// **'Đã xoá ảnh'**
  String get checkinPhotoRemoved;

  /// RD-50 bước 1 · Nút sang bước 2 · TASK-190.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp ({count})'**
  String checkinPhotosNext(int count);

  /// RD-50 · Trạng thái trong nhãn ảnh nhỏ · TASK-190.
  ///
  /// In vi, this message translates to:
  /// **'đang chuẩn bị'**
  String get checkinPhotoPreparing;

  /// RD-50 · Trạng thái trong nhãn ảnh nhỏ · TASK-190.
  ///
  /// In vi, this message translates to:
  /// **'đang tải lên'**
  String get checkinPhotoUploading;

  /// RD-50 · Trạng thái trong nhãn ảnh nhỏ · TASK-190.
  ///
  /// In vi, this message translates to:
  /// **'đang kiểm tra'**
  String get checkinPhotoChecking;

  /// RD-50 · Trạng thái trong nhãn ảnh nhỏ · TASK-190.
  ///
  /// In vi, this message translates to:
  /// **'chưa tải được'**
  String get checkinPhotoFailed;

  /// RD-50 · Ảnh đang xem, trong nhãn ảnh nhỏ · TASK-190.
  ///
  /// In vi, this message translates to:
  /// **'đang xem'**
  String get checkinPhotoViewing;

  /// RD-50 bước 1 · Nút mở tấm chọn khung, và tên tấm · TASK-194.
  ///
  /// In vi, this message translates to:
  /// **'Khung ảnh'**
  String get checkinFrame;

  /// RD-50 bước 1 · Mẫu khung · TASK-194.
  ///
  /// In vi, this message translates to:
  /// **'Không khung'**
  String get checkinFrameNone;

  /// RD-50 bước 1 · Mẫu khung · TASK-194.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh lấy liền'**
  String get checkinFrameInstant;

  /// RD-50 bước 1 · Mẫu khung · TASK-194.
  ///
  /// In vi, this message translates to:
  /// **'Thẻ địa điểm'**
  String get checkinFramePlaceCard;

  /// RD-50 bước 1 · Mẫu khung · TASK-194.
  ///
  /// In vi, this message translates to:
  /// **'Cuộn phim'**
  String get checkinFrameFilm;

  /// RD-50 bước 1 · Chữ trên khung xem trước khi chưa chọn nơi · TASK-194.
  ///
  /// In vi, this message translates to:
  /// **'Tên nơi'**
  String get checkinFramePlace;

  /// RD-50 bước 1 · Nhóm bộ lọc · TASK-194.
  ///
  /// In vi, this message translates to:
  /// **'Du lịch'**
  String get checkinFilterTravel;

  /// RD-50 bước 1 · Nhóm bộ lọc · TASK-194.
  ///
  /// In vi, this message translates to:
  /// **'Tông màu'**
  String get checkinFilterTone;

  /// RD-50 bước 1 · Nhóm bộ lọc · TASK-194.
  ///
  /// In vi, this message translates to:
  /// **'Phim'**
  String get checkinFilterFilm;

  /// RD-50 bước 1 · Nhóm bộ lọc, và bộ lọc đầu của nhóm · TASK-194.
  ///
  /// In vi, this message translates to:
  /// **'Đen trắng'**
  String get checkinFilterMono;

  /// RD-50 bước 1 · Không dùng bộ lọc · TASK-194.
  ///
  /// In vi, this message translates to:
  /// **'Gốc'**
  String get checkinFilterOriginal;

  /// RD-50 bước 1 · Bộ lọc · TASK-194.
  ///
  /// In vi, this message translates to:
  /// **'Biển'**
  String get checkinFilterSea;

  /// RD-50 bước 1 · Bộ lọc · TASK-194.
  ///
  /// In vi, this message translates to:
  /// **'Đà Lạt'**
  String get checkinFilterDalat;

  /// RD-50 bước 1 · Bộ lọc · TASK-194.
  ///
  /// In vi, this message translates to:
  /// **'Phố cổ'**
  String get checkinFilterOldTown;

  /// RD-50 bước 1 · Bộ lọc · TASK-194.
  ///
  /// In vi, this message translates to:
  /// **'Món ngon'**
  String get checkinFilterFood;

  /// RD-50 bước 1 · Bộ lọc · TASK-194.
  ///
  /// In vi, this message translates to:
  /// **'Ấm'**
  String get checkinFilterWarm;

  /// RD-50 bước 1 · Bộ lọc · TASK-194.
  ///
  /// In vi, this message translates to:
  /// **'Lạnh'**
  String get checkinFilterCool;

  /// RD-50 bước 1 · Bộ lọc · TASK-194.
  ///
  /// In vi, this message translates to:
  /// **'Tươi'**
  String get checkinFilterVivid;

  /// RD-50 bước 1 · Bộ lọc · TASK-194.
  ///
  /// In vi, this message translates to:
  /// **'Trong'**
  String get checkinFilterClear;

  /// RD-50 bước 1 · Bộ lọc · TASK-194.
  ///
  /// In vi, this message translates to:
  /// **'Phim cũ'**
  String get checkinFilterOldFilm;

  /// RD-50 bước 1 · Bộ lọc · TASK-194.
  ///
  /// In vi, this message translates to:
  /// **'Phai màu'**
  String get checkinFilterFaded;

  /// RD-50 bước 1 · Bộ lọc · TASK-194.
  ///
  /// In vi, this message translates to:
  /// **'Đêm'**
  String get checkinFilterNight;

  /// RD-50 bước 1 · Bộ lọc · TASK-194.
  ///
  /// In vi, this message translates to:
  /// **'Tương phản'**
  String get checkinFilterHighContrast;

  /// RD-50 bước 1 · Bộ lọc · TASK-194.
  ///
  /// In vi, this message translates to:
  /// **'Nâu xưa'**
  String get checkinFilterSepia;

  /// RD-50 bước 1 · Dựng ảnh trên máy bị lỗi · TASK-194.
  ///
  /// In vi, this message translates to:
  /// **'Không áp được bộ lọc hoặc khung cho ảnh này.'**
  String get checkinLookFailed;

  /// RD-50 bước 1 · Nút bỏ bộ lọc và khung sau lỗi · TASK-194.
  ///
  /// In vi, this message translates to:
  /// **'Dùng ảnh gốc'**
  String get checkinUseOriginal;

  /// RD-50 · Lỗi MEDIA_UPLOAD_MISSING · TASK-190.
  ///
  /// In vi, this message translates to:
  /// **'Chưa nhận được ảnh. Hãy tải lại.'**
  String get checkinUploadNotReceived;

  /// RD-50 · Lỗi máy chủ hoặc kho ảnh · TASK-190.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh chưa tải lên được.'**
  String get checkinUploadFailed;

  /// RD-50 · Mất mạng khi tải ảnh · TASK-190.
  ///
  /// In vi, this message translates to:
  /// **'Không có mạng. Ảnh chưa tải lên.'**
  String get checkinUploadOffline;

  /// RD-50 · Kiểm nội dung quá lâu · TASK-190.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh chưa kiểm tra xong. Hãy thử lại.'**
  String get checkinCheckTimeout;

  /// RD-50n · Tên hộp thoại khi đóng giữa chừng · TASK-190.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ những gì bạn đã nhập?'**
  String get checkinDiscardTitle;

  /// RD-50n · Câu trong hộp thoại · TASK-190.
  ///
  /// In vi, this message translates to:
  /// **'Những gì bạn vừa nhập sẽ không lấy lại được.'**
  String get checkinDiscardBody;

  /// RD-50n · Nút ở lại · TASK-190.
  ///
  /// In vi, this message translates to:
  /// **'Ở lại'**
  String get checkinDiscardStay;

  /// RD-50n · Nút đóng và bỏ · TASK-190.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ'**
  String get checkinDiscardLeave;

  /// RD-50f · Câu dưới trạng thái rỗng của lưới ảnh · TASK-190.
  ///
  /// In vi, this message translates to:
  /// **'Chụp một tấm để thêm vào bài check-in.'**
  String get checkinGridEmptyHint;

  /// RD-50 bước 2 · Tên màn · TASK-191.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đang ở đâu?'**
  String get checkinPlaceTitle;

  /// RD-50 bước 2 · Chữ mờ ô tìm · TASK-191.
  ///
  /// In vi, this message translates to:
  /// **'Tìm quán, địa danh, địa chỉ'**
  String get checkinPlaceSearchHint;

  /// RD-50 bước 2 · Chip xin hoặc đọc lại vị trí · TASK-191.
  ///
  /// In vi, this message translates to:
  /// **'Dùng vị trí hiện tại'**
  String get checkinUseLocation;

  /// RD-50 bước 2 · Mục nơi trong lịch hôm nay · TASK-191.
  ///
  /// In vi, this message translates to:
  /// **'Lịch trình hôm nay'**
  String get checkinToday;

  /// RD-50 bước 2 · Mục nơi trong 2 km · TASK-191.
  ///
  /// In vi, this message translates to:
  /// **'Gần bạn'**
  String get checkinNearby;

  /// RD-50 bước 2 · Chỉ được cấp vị trí gần đúng · TASK-191.
  ///
  /// In vi, this message translates to:
  /// **'Đang dùng vị trí gần đúng nên bài có thể không được xác thực.'**
  String get checkinApproximate;

  /// RD-50 bước 2 · Nút xin nâng mức vị trí · TASK-191.
  ///
  /// In vi, this message translates to:
  /// **'Dùng vị trí chính xác'**
  String get checkinUsePrecise;

  /// RD-50 bước 2 · Có quyền mà không đọc được vị trí · TASK-191.
  ///
  /// In vi, this message translates to:
  /// **'Chưa đọc được vị trí của bạn.'**
  String get checkinLocationUnreadable;

  /// RD-50 bước 2 · Không có gợi ý nào · TASK-191.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có gợi ý. Hãy tìm theo tên nơi.'**
  String get checkinNoSuggestions;

  /// RD-50 bước 2 · Đã có vị trí mà không có gợi ý nào · BUG-059.
  ///
  /// In vi, this message translates to:
  /// **'Không có nơi nào trong 2 km quanh bạn. Hãy tìm theo tên nơi.'**
  String get checkinNothingNearby;

  /// RD-50 bước 2 · Dòng dưới bản đồ nhỏ · TASK-225.
  ///
  /// In vi, this message translates to:
  /// **'Vị trí của bạn'**
  String get checkinYourLocation;

  /// RD-50 bước 2 · Nối ngay sau checkinYourLocation · TASK-225.
  ///
  /// In vi, this message translates to:
  /// **', sai số khoảng {accuracy}'**
  String checkinLocationAccuracy(String accuracy);

  /// RD-50 bước 2 · Đang đọc vị trí · TASK-225.
  ///
  /// In vi, this message translates to:
  /// **'Đang tìm vị trí của bạn'**
  String get checkinLocating;

  /// RD-50 bước 2 · Nút trên bản đồ nhỏ · TASK-225.
  ///
  /// In vi, this message translates to:
  /// **'Đọc lại vị trí'**
  String get checkinRereadLocation;

  /// RD-50 bước 2 · Nhãn bản đồ nhỏ cho trình đọc màn hình · TASK-225.
  ///
  /// In vi, this message translates to:
  /// **'Bản đồ quanh vị trí của bạn'**
  String get checkinMapLabel;

  /// RD-50 bước 2 · Tìm không ra · TASK-191.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy nơi nào tên “{query}”.'**
  String checkinNoResults(String query);

  /// RD-50 bước 2 · Câu phụ khi tìm không ra · TASK-191.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ check-in được nơi đã có trong ứng dụng.'**
  String get checkinNoResultsHint;

  /// RD-50 bước 2 · Trình đọc màn hình đọc khi có kết quả · TASK-191.
  ///
  /// In vi, this message translates to:
  /// **'{count} kết quả'**
  String checkinResultCount(int count);

  /// RD-50 bước 2 · Khoảng cách cho trình đọc màn hình · TASK-191.
  ///
  /// In vi, this message translates to:
  /// **'cách {distance}'**
  String checkinDistanceAway(String distance);

  /// RD-50 bước 2 · Tiêu đề tấm giải thích trước khi xin quyền · TASK-191.
  ///
  /// In vi, this message translates to:
  /// **'Cho phép dùng vị trí'**
  String get checkinLocationTitle;

  /// RD-50 bước 2 · Nội dung tấm giải thích · TASK-191.
  ///
  /// In vi, this message translates to:
  /// **'Travel Connect dùng vị trí để gợi ý nơi gần bạn và xác nhận bạn đang ở đó. Vị trí gửi lên máy chủ lúc bạn chọn nơi và đăng bài, không được lưu lại. Bản đồ do Vietmap cung cấp nên Vietmap biết khu vực bạn đang đứng.'**
  String get checkinLocationBody;

  /// RD-50i · Dòng vị trí, cách tới 1 km và check-in hôm nay · TASK-192.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đang ở đây'**
  String get checkinHere;

  /// RD-50 bước 3 · Dòng vị trí, xa hơn 1 km · TASK-192.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đang cách địa điểm này {distance}. Bài sẽ ghi “Chưa xác thực vị trí”.'**
  String checkinFar(String distance);

  /// RD-50 bước 3 · Dòng vị trí, nơi thiếu toạ độ · TASK-192.
  ///
  /// In vi, this message translates to:
  /// **'Nơi này chưa có vị trí trên bản đồ. Bài sẽ ghi “Chưa xác thực vị trí”.'**
  String get checkinPlaceUnmapped;

  /// RD-50 bước 3 · Dòng vị trí, có toạ độ mà chưa hỏi lại được khoảng cách · TASK-192.
  ///
  /// In vi, this message translates to:
  /// **'Chưa biết bạn cách địa điểm này bao xa. Bài có thể ghi “Chưa xác thực vị trí”.'**
  String get checkinDistanceUnknown;

  /// RD-50 bước 3 · Dòng vị trí, chưa có vị trí · TASK-192.
  ///
  /// In vi, this message translates to:
  /// **'Chưa bật vị trí. Bài sẽ ghi “Chưa xác thực vị trí”.'**
  String get checkinLocationOff;

  /// RD-50 bước 3 · Dòng vị trí, ngày đã qua · TASK-192.
  ///
  /// In vi, this message translates to:
  /// **'Check-in cho ngày đã qua. Bài sẽ ghi “Chưa xác thực vị trí”.'**
  String get checkinPastDay;

  /// RD-50 bước 3 · Thẻ nơi thiếu địa chỉ · TASK-192.
  ///
  /// In vi, this message translates to:
  /// **'Địa chỉ: chưa xác định'**
  String get checkinAddressUnknown;

  /// RD-50 bước 3 · Nhãn icon bút trên thẻ nơi cho trình đọc màn hình · TASK-192.
  ///
  /// In vi, this message translates to:
  /// **'Đổi nơi'**
  String get checkinChangePlace;

  /// RD-50 bước 3 · Nút về bước 1 · TASK-192.
  ///
  /// In vi, this message translates to:
  /// **'Sửa ảnh'**
  String get checkinEditPhotos;

  /// RD-50 bước 3 · Có ảnh tải lỗi hoặc bị từ chối · TASK-192.
  ///
  /// In vi, this message translates to:
  /// **'Có ảnh chưa dùng được'**
  String get checkinPhotosUnusable;

  /// RD-50 bước 3 · Tên mục lời kể và chấm điểm · TASK-192.
  ///
  /// In vi, this message translates to:
  /// **'Đánh giá trải nghiệm'**
  String get checkinRateTitle;

  /// RD-50 bước 3 · Chữ mờ ô lời kể · TASK-192.
  ///
  /// In vi, this message translates to:
  /// **'Cảm nghĩ của bạn thế nào về địa điểm này?'**
  String get checkinStoryHint;

  /// RD-50 bước 3 · Nút định dạng · TASK-192.
  ///
  /// In vi, this message translates to:
  /// **'In đậm'**
  String get checkinBold;

  /// RD-50 bước 3 · Nút định dạng · TASK-192.
  ///
  /// In vi, this message translates to:
  /// **'In nghiêng'**
  String get checkinItalic;

  /// RD-50 bước 3 · Nút định dạng · TASK-192.
  ///
  /// In vi, this message translates to:
  /// **'Danh sách'**
  String get checkinList;

  /// RD-50 bước 3 · Hàng chấm sao cho trình đọc màn hình · TASK-192.
  ///
  /// In vi, this message translates to:
  /// **'{aspect}, {value} trên 5'**
  String checkinMark(String aspect, int value);

  /// RD-50 bước 3 · Hàng chưa chấm cho trình đọc màn hình · TASK-192.
  ///
  /// In vi, this message translates to:
  /// **'{aspect}, chưa chấm'**
  String checkinMarkNone(String aspect);

  /// RD-50 bước 3 · Chip chi phí khi chưa ghi · TASK-192.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chi phí'**
  String get checkinAddCost;

  /// RD-50 bước 3 · Nút chính · TASK-192.
  ///
  /// In vi, this message translates to:
  /// **'Đăng check-in'**
  String get checkinPost;

  /// RD-50 bước 3 · Nút chính ở mức Chỉ mình tôi · TASK-192.
  ///
  /// In vi, this message translates to:
  /// **'Lưu check-in'**
  String get checkinSave;

  /// RD-50 bước 3 · Nút chính khi chờ ảnh · TASK-192.
  ///
  /// In vi, this message translates to:
  /// **'Đang tải ảnh {current}/{total}'**
  String checkinSendingPhotos(int current, int total);

  /// RD-50 bước 3 · Nút chính khi đang gửi · TASK-192.
  ///
  /// In vi, this message translates to:
  /// **'Đang đăng bài'**
  String get checkinSending;

  /// RD-50n · Hộp hỏi khi đóng lúc đang gửi · TASK-192.
  ///
  /// In vi, this message translates to:
  /// **'Bài đang được gửi, có thể vẫn được đăng.'**
  String get checkinSendingBody;

  /// RD-50 bước 3 · Mất mạng khi đăng · TASK-192.
  ///
  /// In vi, this message translates to:
  /// **'Không có mạng. Bài vẫn còn ở đây, bấm để đăng lại.'**
  String get checkinPostOffline;

  /// RD-50 bước 3 · Máy chủ không còn ảnh, app đang tải lại · TASK-192.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh đang được tải lại. Hãy bấm đăng lại.'**
  String get checkinPhotosReloading;

  /// RD-50 bước 3 · Lần gửi trước không có trả lời · TASK-192.
  ///
  /// In vi, this message translates to:
  /// **'Bài có thể đã được đăng. Hãy xem ở trang của bạn.'**
  String get checkinMaybePosted;

  /// RD-50 bước 3 · Mở trang cá nhân · TASK-192.
  ///
  /// In vi, this message translates to:
  /// **'Xem'**
  String get checkinSeeProfile;

  /// RD-50 bước 3 · Ảnh đã gắn vào bài khác · TASK-192.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh này đã nằm trong một bài khác.'**
  String get checkinPhotoInOtherPost;

  /// RD-50 bước 3 · Nơi không còn, về bước 2 · TASK-192.
  ///
  /// In vi, this message translates to:
  /// **'Chọn nơi khác'**
  String get checkinOtherPlace;

  /// RD-50o · Snackbar ở RD-09 · TASK-192.
  ///
  /// In vi, this message translates to:
  /// **'Đã đăng check-in'**
  String get checkinPosted;

  /// RD-50o · Snackbar ở RD-09, mức Chỉ mình tôi · TASK-192.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu check-in'**
  String get checkinSaved;

  /// RD-50 bước 3 · Tên tấm chọn ngày · TASK-192.
  ///
  /// In vi, this message translates to:
  /// **'Check-in ngày nào?'**
  String get checkinDayTitle;

  /// RD-50 bước 3 · Chip, tấm chọn ngày · TASK-192.
  ///
  /// In vi, this message translates to:
  /// **'Hôm qua'**
  String get checkinYesterday;

  /// RD-50 bước 3 · Chip, tấm chọn ngày · TASK-192.
  ///
  /// In vi, this message translates to:
  /// **'Hôm nay'**
  String get checkinThisDay;

  /// RD-50l · Tên tấm · TASK-192.
  ///
  /// In vi, this message translates to:
  /// **'Ai xem được bài này?'**
  String get checkinAudienceTitle;

  /// RD-50l · Giải thích mức Công khai · TASK-192.
  ///
  /// In vi, this message translates to:
  /// **'Mọi người xem được ở Khám phá'**
  String get checkinAudiencePublic;

  /// RD-50l · Giải thích mức Bạn bè · TASK-192.
  ///
  /// In vi, this message translates to:
  /// **'Người đang theo dõi bạn xem được'**
  String get checkinAudienceFollowers;

  /// RD-50l · Giải thích mức Chỉ mình tôi · TASK-192.
  ///
  /// In vi, this message translates to:
  /// **'Không ai khác thấy bài này'**
  String get checkinAudiencePrivate;

  /// RD-50m · Tên tấm · TASK-192.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã chi bao nhiêu?'**
  String get checkinCostTitle;

  /// RD-50m · Câu dưới ô tiền · TASK-192.
  ///
  /// In vi, this message translates to:
  /// **'Ai xem được bài cũng thấy số tiền này.'**
  String get checkinCostNote;

  /// RD-50m · Nút bỏ số tiền đã ghi · TASK-192.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ chi phí'**
  String get checkinCostRemove;

  /// RD-50p · Tên màn; RD-60, RD-09, RD-36 · mục trong menu bài của mình · TASK-193.
  ///
  /// In vi, this message translates to:
  /// **'Sửa bài'**
  String get checkinEditTitle;

  /// RD-50p · Mục trong menu bài của mình, nút ở hộp xác nhận · TASK-193.
  ///
  /// In vi, this message translates to:
  /// **'Xoá bài'**
  String get checkinDelete;

  /// RD-50p · Nút lưu bài đang sửa · TASK-193.
  ///
  /// In vi, this message translates to:
  /// **'Lưu bài'**
  String get checkinEditSave;

  /// RD-50p · Nút lưu khi đang gửi · TASK-193.
  ///
  /// In vi, this message translates to:
  /// **'Đang lưu bài'**
  String get checkinEditSaving;

  /// RD-50p · Snackbar sau khi sửa bài, đổi người xem · TASK-193.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu bài'**
  String get checkinEditSaved;

  /// RD-50p · Snackbar khi lưu lúc mất mạng · TASK-193.
  ///
  /// In vi, this message translates to:
  /// **'Không có mạng. Những gì bạn sửa vẫn còn ở đây.'**
  String get checkinEditOffline;

  /// RD-50p · Hộp thoại khi đóng hoặc tải lại lúc đã đổi nội dung · TASK-193.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ các thay đổi?'**
  String get checkinEditDiscardTitle;

  /// RD-50p · Hộp thoại khi đóng lúc đang lưu · TASK-193.
  ///
  /// In vi, this message translates to:
  /// **'Thay đổi đang được gửi, có thể vẫn được lưu.'**
  String get checkinEditSendingBody;

  /// RD-50p · Nút trên snackbar khi bài đã đổi ở nơi khác · TASK-193.
  ///
  /// In vi, this message translates to:
  /// **'Tải lại'**
  String get checkinReload;

  /// RD-50p · Tên hộp xác nhận xoá · TASK-193.
  ///
  /// In vi, this message translates to:
  /// **'Xoá bài này?'**
  String get checkinDeleteTitle;

  /// RD-50p · Hộp xác nhận xoá · TASK-193.
  ///
  /// In vi, this message translates to:
  /// **'Bài cùng lượt thích và bình luận sẽ mất, không lấy lại được.'**
  String get checkinDeleteBody;

  /// RD-50p · Nút không xoá ở hộp xác nhận · TASK-193.
  ///
  /// In vi, this message translates to:
  /// **'Giữ lại'**
  String get checkinDeleteKeep;

  /// RD-50p · Snackbar sau khi xoá · TASK-193.
  ///
  /// In vi, this message translates to:
  /// **'Đã xoá bài'**
  String get checkinDeleted;

  /// RD-50 bước 3 · Chip khi chưa gắn; RD-60, RD-09, RD-36 · mục trong menu bài của mình · TASK-237.
  ///
  /// In vi, this message translates to:
  /// **'Gắn vào chuyến'**
  String get checkinTripAttach;

  /// RD-60, RD-09, RD-36 · Mục trong menu bài của mình, nút ở hộp xác nhận · TASK-237.
  ///
  /// In vi, this message translates to:
  /// **'Gỡ khỏi chuyến'**
  String get checkinTripDetach;

  /// RD-50k · Tên tấm · TASK-237.
  ///
  /// In vi, this message translates to:
  /// **'Gắn với chuyến nào?'**
  String get checkinTripTitle;

  /// RD-50k · Mục bỏ chuyến · TASK-237.
  ///
  /// In vi, this message translates to:
  /// **'Không gắn chuyến'**
  String get checkinTripNone;

  /// RD-50k, RD-50 bước 3 · Ai xem được ảnh khi gắn chuyến · TASK-237.
  ///
  /// In vi, this message translates to:
  /// **'Cả nhóm của chuyến xem được ảnh trong bài, kể cả khi bài chỉ mình bạn xem.'**
  String get checkinTripPhotosNote;

  /// RD-50k · Bài có chi phí · TASK-237.
  ///
  /// In vi, this message translates to:
  /// **'Chi phí {amount} cũng được ghi vào Chi tiêu của chuyến.'**
  String checkinTripCostNote(String amount);

  /// RD-50k · Không có chuyến · TASK-237.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có chuyến nào gắn được. Bạn gắn được chuyến đã bắt đầu mà bạn là Trưởng nhóm hoặc Người sửa.'**
  String get checkinTripEmpty;

  /// RD-50 bước 3 · Nút trên snackbar khi chuyến không gắn được · TASK-237.
  ///
  /// In vi, this message translates to:
  /// **'Chọn chuyến khác'**
  String get checkinOtherTrip;

  /// RD-60, RD-09, RD-36 · Snackbar sau khi gắn · TASK-237.
  ///
  /// In vi, this message translates to:
  /// **'Đã gắn vào chuyến {trip}'**
  String checkinTripAttached(String trip);

  /// RD-60, RD-09, RD-36 · Snackbar sau khi gỡ · TASK-237.
  ///
  /// In vi, this message translates to:
  /// **'Đã gỡ khỏi chuyến'**
  String get checkinTripDetached;

  /// RD-09 · Tên hộp xác nhận gỡ · TASK-237.
  ///
  /// In vi, this message translates to:
  /// **'Gỡ bài khỏi chuyến?'**
  String get checkinTripDetachTitle;

  /// RD-09 · Hộp xác nhận gỡ · TASK-237.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh của bài sẽ không còn ở Kỷ niệm của chuyến. Khoản chi ghi từ bài này cũng bị xoá, kể cả khi bạn đã sửa. Bài đăng vẫn còn.'**
  String get checkinTripDetachBody;

  /// RD-50m, RD-50 bước 3 · Bài mới đang gắn chuyến · TASK-237.
  ///
  /// In vi, this message translates to:
  /// **'Số tiền này cũng được ghi vào Chi tiêu của chuyến đã gắn.'**
  String get checkinCostTripNote;

  /// RD-50m · Sửa bài đang gắn chuyến · TASK-237.
  ///
  /// In vi, this message translates to:
  /// **'Khoản chi ở Chi tiêu của chuyến đổi theo, trừ khi bạn đã sửa hoặc xoá khoản đó.'**
  String get checkinCostTripEditNote;

  /// RD-50p · Hộp xác nhận xoá bài đang gắn chuyến · TASK-237.
  ///
  /// In vi, this message translates to:
  /// **'Bài cùng lượt thích và bình luận sẽ mất, không lấy lại được. Ảnh ở Kỷ niệm và khoản chi ghi từ bài này ở chuyến cũng mất.'**
  String get checkinDeleteTripBody;

  /// RD-15 · Tên màn; RD-11d · dòng mở màn · TASK-043.
  ///
  /// In vi, this message translates to:
  /// **'Nhìn lại chuyến đi'**
  String get recapTitle;

  /// RD-15 · Nhãn ngày trên thẻ và chữ lớn khi sang ngày · TASK-043.
  ///
  /// In vi, this message translates to:
  /// **'Ngày {n}'**
  String recapDay(int n);

  /// RD-15 · La Cà đang đứng ở nơi trên thẻ · TASK-043.
  ///
  /// In vi, this message translates to:
  /// **'Đã đến'**
  String get recapArrived;

  /// RD-15b · La Cà đang đi tới nơi trên thẻ · TASK-043.
  ///
  /// In vi, this message translates to:
  /// **'Đang đến'**
  String get recapHeading;

  /// RD-15b · Chặng không có phương tiện · TASK-043.
  ///
  /// In vi, this message translates to:
  /// **'Di chuyển'**
  String get recapMoving;

  /// RD-15 · Nút phát phim · TASK-043.
  ///
  /// In vi, this message translates to:
  /// **'Phát'**
  String get recapPlay;

  /// RD-15 · Nút tạm dừng phim · TASK-043.
  ///
  /// In vi, this message translates to:
  /// **'Tạm dừng'**
  String get recapPause;

  /// RD-15d · Nút chạy lại từ đầu khi hết phim · TASK-043.
  ///
  /// In vi, this message translates to:
  /// **'Xem lại'**
  String get recapReplay;

  /// RD-15 · Nhãn thanh kéo cho trình đọc màn hình · TASK-043.
  ///
  /// In vi, this message translates to:
  /// **'Thời điểm trong phim'**
  String get recapSeekLabel;

  /// RD-15i · Không nơi nào có vị trí · TASK-043.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có gì để nhìn lại'**
  String get recapEmptyTitle;

  /// RD-15i · Câu hướng dẫn · TASK-043.
  ///
  /// In vi, this message translates to:
  /// **'Thêm vài địa điểm có vị trí vào lịch trình để La Cà cùng bạn đi lại chuyến này nhé.'**
  String get recapEmptyBody;

  /// RD-15i · Nút về màn trước · TASK-043.
  ///
  /// In vi, this message translates to:
  /// **'Mở lịch trình'**
  String get recapOpenItinerary;

  /// RD-15i · Snackbar sau khi về màn trước · TASK-043.
  ///
  /// In vi, this message translates to:
  /// **'Mở tab Lịch trình để thêm địa điểm có vị trí.'**
  String get recapOpenItineraryHint;

  /// RD-15e · Nút ở thanh trên và tên tấm · TASK-044.
  ///
  /// In vi, this message translates to:
  /// **'Tuỳ chọn phim'**
  String get recapOptions;

  /// RD-15e · Nhóm tốc độ phim · TASK-044.
  ///
  /// In vi, this message translates to:
  /// **'Tốc độ'**
  String get recapSpeed;

  /// RD-15e · TASK-044, TASK-222.
  ///
  /// In vi, this message translates to:
  /// **'0.5x'**
  String get recapSpeedSlow;

  /// RD-15e · Tốc độ mặc định · TASK-044, TASK-222.
  ///
  /// In vi, this message translates to:
  /// **'1x'**
  String get recapSpeedNormal;

  /// RD-15e · TASK-044, TASK-222.
  ///
  /// In vi, this message translates to:
  /// **'1.5x'**
  String get recapSpeedFast;

  /// RD-15e · Nhóm chọn ngày · TASK-044.
  ///
  /// In vi, this message translates to:
  /// **'Xem'**
  String get recapScope;

  /// RD-15e, 15f · TASK-044.
  ///
  /// In vi, this message translates to:
  /// **'Cả chuyến'**
  String get recapWholeTrip;

  /// RD-15 · Nút chính; RD-15f · tên tấm · TASK-044.
  ///
  /// In vi, this message translates to:
  /// **'Xuất video'**
  String get recapExport;

  /// RD-15f · TASK-044.
  ///
  /// In vi, this message translates to:
  /// **'Khung hình'**
  String get recapFrame;

  /// RD-15f · TASK-044.
  ///
  /// In vi, this message translates to:
  /// **'Dọc 9:16'**
  String get recapPortrait;

  /// RD-15f · TASK-044.
  ///
  /// In vi, this message translates to:
  /// **'Vuông 1:1'**
  String get recapSquare;

  /// RD-15f · TASK-044, TASK-222, TASK-223, TASK-224.
  ///
  /// In vi, this message translates to:
  /// **'Video gồm bản đồ, ảnh, tên, địa chỉ các nơi, giờ đến, phương tiện và quãng đường, cùng tên và ảnh đại diện của bạn. Không gồm chi phí và người đi cùng.'**
  String get recapExportNote;

  /// RD-15 · Ghi công dưới ảnh polaroid; credit là tác giả, kèm giấy phép nếu có · TASK-223.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh: {credit}'**
  String recapPhotoCredit(String credit);

  /// RD-15f · TASK-044.
  ///
  /// In vi, this message translates to:
  /// **'Tạo video'**
  String get recapMake;

  /// RD-15g · TASK-044.
  ///
  /// In vi, this message translates to:
  /// **'Đang tạo video'**
  String get recapMaking;

  /// RD-15g · Nhãn thanh tiến độ cho trình đọc màn hình · TASK-044.
  ///
  /// In vi, this message translates to:
  /// **'Tiến độ tạo video'**
  String get recapProgressLabel;

  /// RD-15g · TASK-044.
  ///
  /// In vi, this message translates to:
  /// **'Giữ ứng dụng mở trong lúc tạo, khoảng {length}.'**
  String recapMakingHint(String length);

  /// RD-15g · Snackbar sau khi huỷ · TASK-044.
  ///
  /// In vi, this message translates to:
  /// **'Đã huỷ tạo video.'**
  String get recapCancelled;

  /// RD-15h · TASK-044.
  ///
  /// In vi, this message translates to:
  /// **'Đã tạo video'**
  String get recapMade;

  /// RD-15h · TASK-044.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu \"{file}\" vào Thư viện ảnh.'**
  String recapSaved(String file);

  /// RD-15h · TASK-044.
  ///
  /// In vi, this message translates to:
  /// **'Chia sẻ'**
  String get recapShare;

  /// RD-15h · Snackbar · TASK-044.
  ///
  /// In vi, this message translates to:
  /// **'Đã mở bảng chia sẻ của điện thoại.'**
  String get recapShared;

  /// RD-15h · TASK-044.
  ///
  /// In vi, this message translates to:
  /// **'Xong'**
  String get recapDone;

  /// Tấm giải thích quyền, chỉ Android 8, 9 · TASK-044.
  ///
  /// In vi, this message translates to:
  /// **'Cho phép lưu video'**
  String get recapSaveTitle;

  /// Tấm giải thích quyền, chỉ Android 8, 9 · TASK-044.
  ///
  /// In vi, this message translates to:
  /// **'Travel Connect cần quyền này để lưu video vào Thư viện ảnh.'**
  String get recapSaveBody;

  /// Câu khi bị từ chối quyền, chỉ Android 8, 9 · TASK-044.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có quyền lưu video vào Thư viện ảnh.'**
  String get recapSaveDenied;

  /// Dòng ghi công trong khung video (ADR-E05 S8) · TASK-044.
  ///
  /// In vi, this message translates to:
  /// **'© Vietmap · © OpenStreetMap contributors'**
  String get recapMapCredit;

  /// RD-15 · Số ngày ở dòng ngày của bìa · TASK-224.
  ///
  /// In vi, this message translates to:
  /// **'{n} ngày'**
  String recapDays(int n);

  /// RD-15 · Tiêu đề thẻ kết · TASK-224.
  ///
  /// In vi, this message translates to:
  /// **'Hẹn gặp lại ở chuyến đi sau!'**
  String get recapFarewell;

  /// RD-15 · Nhãn số ngày ở thẻ kết · TASK-224.
  ///
  /// In vi, this message translates to:
  /// **'Ngày'**
  String get recapStatDays;

  /// RD-15 · Nhãn số địa điểm ở thẻ kết · TASK-224.
  ///
  /// In vi, this message translates to:
  /// **'Địa điểm'**
  String get recapStatPlaces;

  /// RD-15 · Nhãn tổng quãng đường ở thẻ kết · TASK-224.
  ///
  /// In vi, this message translates to:
  /// **'Km'**
  String get recapStatKm;

  /// RD-15 · Dòng cuối thẻ kết · TASK-224.
  ///
  /// In vi, this message translates to:
  /// **'Tạo bằng Travel Connect'**
  String get recapMadeWith;

  /// RD-06 · Dòng mở tấm Lịch trình công khai, ở đầu trang (TASK-185).
  ///
  /// In vi, this message translates to:
  /// **'Có trong {count} lịch trình'**
  String placeSharedTripsCount(int count);

  /// RD-06l · Tiêu đề tấm (TASK-185).
  ///
  /// In vi, this message translates to:
  /// **'Lịch trình công khai'**
  String get placeSharedTripsTitle;

  /// RD-06l · Câu dưới tiêu đề (TASK-185).
  ///
  /// In vi, this message translates to:
  /// **'Chỉ hiện các lịch trình được chia sẻ công khai.'**
  String get placeSharedTripsHint;

  /// RD-06l · Dòng phụ của chuyến do mình đăng (TASK-185).
  ///
  /// In vi, this message translates to:
  /// **'Chuyến của bạn'**
  String get placeSharedTripsMine;

  /// RD-06 · Khối và màn đánh giá của mọi người (TASK-186).
  ///
  /// In vi, this message translates to:
  /// **'Đánh giá'**
  String get placeReviewsTitle;

  /// RD-06 · Nút mở màn Đánh giá (TASK-186).
  ///
  /// In vi, this message translates to:
  /// **'Xem thêm đánh giá ({count})'**
  String placeReviewsMore(int count);

  /// Màn Đánh giá · Đang mở mà đọc lại không còn cái nào (TASK-186).
  ///
  /// In vi, this message translates to:
  /// **'Chưa có đánh giá nào.'**
  String get placeReviewsEmpty;

  /// RD-06 · Hiện hết lời đánh giá dài (TASK-186).
  ///
  /// In vi, this message translates to:
  /// **'Xem thêm'**
  String get placeReviewExpand;

  /// RD-06 · Nhãn trình đọc màn hình của nút ba chấm (TASK-186).
  ///
  /// In vi, this message translates to:
  /// **'Tuỳ chọn cho đánh giá của {name}'**
  String placeReviewOptions(String name);

  /// RD-06 · Tiêu đề tấm ba chấm (TASK-186).
  ///
  /// In vi, this message translates to:
  /// **'Đánh giá của {name}'**
  String placeReviewOptionsTitle(String name);

  /// RD-06 · Dòng trong tấm ba chấm, mở RD-08 (TASK-186).
  ///
  /// In vi, this message translates to:
  /// **'Xem trang của {name}'**
  String placeReviewViewAuthor(String name);

  /// RD-06 · Dòng trong tấm ba chấm, mở tấm lý do (TASK-186).
  ///
  /// In vi, this message translates to:
  /// **'Báo cáo {name}'**
  String placeReviewReportAuthor(String name);

  /// RD-01 · Tiêu đề mục chuyến chia sẻ ở Trang chủ.
  ///
  /// In vi, this message translates to:
  /// **'Lịch trình mọi người đã đi'**
  String get homeSharedTrips;

  /// RD-03 · Tên người gửi đã xoá tài khoản, trong nhóm của chuyến (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'Người dùng đã xoá'**
  String get chatDeletedUser;

  /// RD-03 · Thay nội dung tin trong nhóm của người đã chặn (chat-api v0.3 §3.2, TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'Tin nhắn từ người bạn đã chặn'**
  String get chatHiddenByBlock;

  /// RD-13 · Tên màn khi chưa biết tên chuyến, và dòng ở RD-11d (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'Thành viên'**
  String get collabMembers;

  /// RD-13 · Tên của chính mình trong danh sách thành viên (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'Bạn'**
  String get collabMe;

  /// RD-13 · Vai trò owner (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'Trưởng nhóm'**
  String get collabRoleOwner;

  /// RD-13 · Vai trò editor (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'Người sửa'**
  String get collabRoleEditor;

  /// RD-13 · Vai trò viewer (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'Người xem'**
  String get collabRoleViewer;

  /// RD-13 · Dòng phụ của một thành viên (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'{role}, @{username}'**
  String collabRoleAndHandle(String role, String username);

  /// RD-13 · Dòng phụ của người chỉ có tên (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'Chưa có tài khoản'**
  String get collabNoAccount;

  /// RD-13 · Nút nổi của trưởng nhóm (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'Thêm người'**
  String get collabAdd;

  /// RD-13 · Mục trong menu Thêm người (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'Người chưa có tài khoản'**
  String get collabAddNamed;

  /// RD-13 · Mục trong menu Thêm người (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'Mời bằng tên người dùng'**
  String get collabInviteByUsername;

  /// RD-13 · Mục trong menu Thêm người và tiêu đề tấm mã (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'Mời bằng mã'**
  String get collabInviteByCode;

  /// RD-13 · Chỉ có mình trong chuyến (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'Rủ thêm người đi cùng'**
  String get collabAlone;

  /// RD-13 · Câu phụ khi chỉ có mình (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'Mọi người cùng sửa lịch, bình chọn và chia tiền.'**
  String get collabAloneBody;

  /// RD-13 · Khối người xin vào (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'{name} muốn tham gia chuyến đi'**
  String collabWantsToJoin(String name);

  /// RD-13 · Báo sau khi đồng ý (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'{name} đã vào chuyến'**
  String collabJoined(String name);

  /// RD-13 · Báo sau khi từ chối, kèm Hoàn tác (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'Đã từ chối {name}'**
  String collabRejected(String name);

  /// RD-13 · Tấm một thành viên (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'Xem trang cá nhân'**
  String get collabViewProfile;

  /// RD-13 · Mục đổi vai trò (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'Vai trò'**
  String get collabRoleTitle;

  /// RD-13 · Câu phụ của vai trò Người sửa (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'Sửa được lịch trình'**
  String get collabEditorHint;

  /// RD-13 · Câu phụ của vai trò Người xem (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'Chỉ xem lịch trình'**
  String get collabViewerHint;

  /// RD-13 · Báo sau khi đổi vai trò, chuyển quyền (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'{name} giờ là {role}'**
  String collabRoleChanged(String name, String role);

  /// RD-13 · Tấm một thành viên (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'Chuyển quyền trưởng nhóm'**
  String get collabTransfer;

  /// RD-13 · Hộp hỏi chuyển quyền (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'Chuyển quyền trưởng nhóm cho {name}?'**
  String collabTransferTitle(String name);

  /// RD-13 · Hộp hỏi chuyển quyền (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'{name} sẽ quyết định ai được vào và sửa chuyến. Bạn thành Người sửa. Bài chia sẻ của chuyến chuyển về Riêng tư.'**
  String collabTransferBody(String name);

  /// RD-13 · Nút của hộp hỏi chuyển quyền (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'Chuyển quyền'**
  String get collabTransferConfirm;

  /// RD-13 · Tấm một thành viên (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'Đưa ra khỏi chuyến'**
  String get collabRemove;

  /// RD-13 · Hộp hỏi đưa ra (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'Đưa {name} ra khỏi chuyến?'**
  String collabRemoveTitle(String name);

  /// RD-13 · Hộp hỏi đưa ra (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'{name} sẽ không xem và sửa được lịch trình nữa.'**
  String collabRemoveBody(String name);

  /// RD-13 · Nút của hộp hỏi đưa ra (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'Đưa ra'**
  String get collabRemoveConfirm;

  /// RD-13 · Tấm một người chỉ có tên (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'Bỏ khỏi chuyến'**
  String get collabRemoveNamed;

  /// RD-13 · Hộp hỏi bỏ người chỉ có tên (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'Bỏ {name}?'**
  String collabRemoveNamedTitle(String name);

  /// RD-13 · Hộp hỏi bỏ người chỉ có tên (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'Tên này sẽ không còn trong chuyến đi.'**
  String get collabRemoveNamedBody;

  /// RD-13 · Nút của hộp hỏi bỏ người chỉ có tên (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'Bỏ'**
  String get collabRemoveNamedConfirm;

  /// RD-13 · Báo sau khi đưa ra hoặc bỏ (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'Đã bỏ {name} khỏi chuyến'**
  String collabRemoved(String name);

  /// RD-13 · Tấm một người chỉ có tên (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'Mời vào chuyến đi'**
  String get collabInviteNamed;

  /// RD-13 · Tiêu đề tấm (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'Thêm người chưa có tài khoản'**
  String get collabAddNamedTitle;

  /// RD-13 · Câu phụ của tấm (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'Để chia tiền và tính số người. Người này không xem được chuyến đi.'**
  String get collabAddNamedBody;

  /// RD-13 · Nhãn ô tên, tối đa 30 ký tự (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'Tên'**
  String get collabNameLabel;

  /// RD-13 · Nút của tấm Thêm người chưa có tài khoản (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'Thêm'**
  String get collabAddConfirm;

  /// RD-13 · Báo sau khi thêm người chỉ có tên (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'Đã thêm {name}'**
  String collabAdded(String name);

  /// RD-13 · Tiêu đề tấm mời (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'Mời ai đi cùng?'**
  String get collabInviteTitle;

  /// RD-13 · Ô tìm ở tấm mời (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'Tên hoặc tên người dùng'**
  String get collabInviteField;

  /// RD-13 · Tấm mời khi chưa theo dõi ai (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'Gõ đúng tên người dùng để tìm.'**
  String get collabInviteStart;

  /// RD-13 · Nút mời một người (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'Mời'**
  String get collabInviteAction;

  /// RD-13 · Nhãn trình đọc màn hình của nút mời (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'Mời {name}'**
  String collabInviteLabel(String name);

  /// RD-13 · Người này đã ở trong chuyến (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'Đã tham gia'**
  String get collabAlreadyIn;

  /// RD-13 · Người này đang có lời mời; cũng là tiêu đề mục lời mời đã gửi (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'Đã mời'**
  String get collabInvited;

  /// RD-13 · Câu phụ khi không tìm thấy người (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra lại tên người dùng, hoặc mời bằng mã.'**
  String get collabInviteNotFoundBody;

  /// RD-13 · Câu phụ của mục Đã mời (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'Chưa nhận lời thì chưa xem được lịch trình'**
  String get collabInvitedHint;

  /// RD-13 · Trạng thái lời mời (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'Chờ trả lời'**
  String get collabStatusPending;

  /// RD-13 · Trạng thái lời mời (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'Đã từ chối'**
  String get collabStatusDeclined;

  /// RD-13 · Trạng thái lời mời (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'Lời mời đã hết hạn'**
  String get collabStatusExpired;

  /// RD-13 · Tấm một lời mời đang chờ (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'Nhắc lại'**
  String get collabRemind;

  /// RD-13 · Báo sau Nhắc lại (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'Đã gia hạn lời mời của {name}'**
  String collabReminded(String name);

  /// RD-13 · Tấm một lời mời đã từ chối hoặc hết hạn (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'Mời lại'**
  String get collabInviteAgain;

  /// RD-13 · Báo sau Mời lại (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'Đã mời {name}'**
  String collabInvitedName(String name);

  /// RD-13 · Tấm một lời mời đang chờ (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'Thu hồi lời mời'**
  String get collabRevoke;

  /// RD-13 · Báo sau khi thu hồi (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'Đã thu hồi lời mời'**
  String get collabRevoked;

  /// RD-13 · Tấm một lời mời đã từ chối hoặc hết hạn (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'Xoá khỏi danh sách'**
  String get collabForget;

  /// RD-13 · Báo sau khi xoá khỏi danh sách (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'Đã xoá'**
  String get collabForgotten;

  /// RD-13 · Câu phụ của tấm mã (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'Ai nhập mã này cũng cần bạn đồng ý mới vào được'**
  String get collabCodeBody;

  /// RD-13 · Hạn của mã (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'Dùng được trong {days} ngày'**
  String collabCodeDays(int days);

  /// RD-13 · Tấm mã (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'Sao chép'**
  String get collabCodeCopy;

  /// RD-13 · Báo trong tấm mã (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'Đã sao chép mã'**
  String get collabCodeCopied;

  /// RD-13 · Tấm mã (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'Gửi mã'**
  String get collabCodeSend;

  /// RD-13 · Chữ gửi đi khi bấm Gửi mã (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'Mời bạn vào chuyến đi của mình. Mã tham gia: {code}\n{url}'**
  String collabCodeMessage(String code, String url);

  /// RD-13 · Tấm mã (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'Đổi mã khác'**
  String get collabCodeRenew;

  /// RD-13 · Báo trong tấm mã (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'Mã cũ không dùng được nữa'**
  String get collabCodeRenewed;

  /// RD-13 · Khối số người tính chi phí (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'Chi phí đang tính cho {count} người'**
  String collabCostNow(int count);

  /// RD-13 · Nút của khối số người tính chi phí (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'Tính cho {count} người'**
  String collabCostFor(int count);

  /// RD-13 · Báo sau khi đổi số người, kèm Hoàn tác (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'Chi phí tính cho {count} người'**
  String collabCostDone(int count);

  /// RD-13 · Hộp hỏi khi còn phương án đang tạo hoặc chờ chọn (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'Tính lại cho {count} người?'**
  String collabCostAskTitle(int count);

  /// RD-13 · Hộp hỏi khi còn phương án đang tạo hoặc chờ chọn (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'Phương án đang tạo hoặc đang chờ chọn sẽ bị bỏ.'**
  String get collabCostAskBody;

  /// RD-13 · Nút của hộp hỏi tính lại (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'Tính lại'**
  String get collabCostAskConfirm;

  /// RD-13 · Hộp hỏi rời chuyến, dùng cả ở RD-11, RD-11d (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'Rời chuyến {title}?'**
  String collabLeaveTitle(String title);

  /// RD-13 · Hộp hỏi rời chuyến (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'Bạn sẽ không xem và sửa được lịch trình nữa. Muốn vào lại thì cần được mời.'**
  String get collabLeaveBody;

  /// RD-13 · Nút của hộp hỏi rời chuyến (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'Rời chuyến'**
  String get collabLeaveConfirm;

  /// RD-13 · Báo sau khi rời (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'Đã rời chuyến đi.'**
  String get collabLeft;

  /// RD-13 · Tấm một yêu cầu đang chờ, mở từ RD-05, RD-11 (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'Được đồng ý thì chuyến đi hiện ở Chuyến đi của tôi'**
  String get collabWaitBody;

  /// RD-05 · Báo sau khi nhận lời mời (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã vào chuyến {title}'**
  String collabInvitationAccepted(String title);

  /// RD-05 · Báo sau khi từ chối lời mời, kèm Hoàn tác (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'Đã từ chối lời mời của {name}'**
  String collabInvitationDeclined(String name);

  /// RD-13k · Tiêu đề màn nhập mã, dán link (TASK-235).
  ///
  /// In vi, this message translates to:
  /// **'Mở bằng mã hoặc link'**
  String get joinTripTitle;

  /// RD-13k · Câu hướng dẫn (TASK-235).
  ///
  /// In vi, this message translates to:
  /// **'Nhập mã tham gia, hoặc dán link chuyến đi bạn được gửi.'**
  String get joinTripBody;

  /// RD-13k · Tên ô nhập (TASK-235).
  ///
  /// In vi, this message translates to:
  /// **'Mã hoặc link'**
  String get joinTripField;

  /// RD-13k · Chữ mờ trong ô nhập (TASK-235).
  ///
  /// In vi, this message translates to:
  /// **'Mã 6 ký tự hoặc link'**
  String get joinTripHint;

  /// RD-13k · Nút dán mã hoặc link (TASK-235).
  ///
  /// In vi, this message translates to:
  /// **'Dán'**
  String get joinTripPaste;

  /// RD-13k · Dòng báo dưới ô khi dán không ra gì (TASK-235).
  ///
  /// In vi, this message translates to:
  /// **'Không thấy mã hoặc link chuyến đi trong phần vừa dán.'**
  String get joinTripPasteNothing;

  /// RD-13k · Nút chính lúc ô trống (TASK-235).
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục'**
  String get joinTripContinue;

  /// RD-13k · Nút chính khi ô có link chia sẻ chuyến (TASK-235).
  ///
  /// In vi, this message translates to:
  /// **'Mở chuyến'**
  String get joinTripOpenLink;

  /// RD-13k · Dòng lỗi dưới ô (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã ở trong chuyến này.'**
  String get joinTripAlreadyIn;

  /// RD-13k · Đã xin vào chuyến này từ trước (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã gửi yêu cầu, đang chờ {name}.'**
  String joinTripWaiting(String name);

  /// RD-13k · Báo sau khi gửi (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi yêu cầu tới {name}'**
  String joinTripSent(String name);

  /// RD-11d · Mở nhóm trò chuyện của chuyến (TASK-037).
  ///
  /// In vi, this message translates to:
  /// **'Trò chuyện'**
  String get tripManageChat;

  /// Vé chuyến đi ở RD-11, RD-36.
  ///
  /// In vi, this message translates to:
  /// **'Ngày đi'**
  String get ticketStartDate;

  /// Vé chuyến đi ở RD-11, RD-36: Đang đi, Sắp đi, Đã đi.
  ///
  /// In vi, this message translates to:
  /// **'Tình trạng'**
  String get ticketPhase;

  /// Ô ảnh check-in khi xem lưới ở RD-08, RD-36.
  ///
  /// In vi, this message translates to:
  /// **'Check-in · {date}'**
  String checkinTileDate(String date);

  /// RD-08, RD-36 · Nút đổi cách xem danh sách.
  ///
  /// In vi, this message translates to:
  /// **'Xem lưới'**
  String get profileViewGrid;

  /// RD-08, RD-36 · Nút đổi cách xem danh sách.
  ///
  /// In vi, this message translates to:
  /// **'Xem khung'**
  String get profileViewList;

  /// RD-01 · Nhãn thẻ ghim, còn từ hai ngày trở lên tới ngày đi.
  ///
  /// In vi, this message translates to:
  /// **'Còn {days} ngày'**
  String homePinnedDaysLeft(int days);

  /// RD-01 · Nhãn thẻ ghim, hôm trước ngày đi.
  ///
  /// In vi, this message translates to:
  /// **'Ngày mai đi'**
  String get homePinnedTomorrow;

  /// RD-01 · Nhãn thẻ ghim, từ ngày đi tới hết ngày về.
  ///
  /// In vi, this message translates to:
  /// **'Đang đi · Ngày {day}/{total}'**
  String homePinnedOngoing(int day, int total);

  /// RD-22 · Tấm chọn chuyến khi ghi chi tiêu từ menu nút giữa.
  ///
  /// In vi, this message translates to:
  /// **'Chi cho chuyến nào?'**
  String get expensePickTrip;

  /// RD-22 · Tấm chọn chuyến khi chưa có chuyến.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chưa có chuyến đi nào.'**
  String get expenseNoTrips;

  /// RD-22 · Tấm chọn chuyến khi mọi chuyến đều chỉ được xem.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chưa có chuyến nào ghi được chi tiêu.'**
  String get expenseNoEditableTrips;

  /// RD-22 · Nhãn chuyến đang đi ở tấm chọn chuyến.
  ///
  /// In vi, this message translates to:
  /// **'Đang đi'**
  String get expenseTripOngoing;

  /// RD-22 · Nút mở tab Chi tiêu sau khi ghi từ menu nút giữa.
  ///
  /// In vi, this message translates to:
  /// **'Xem'**
  String get expenseSee;

  /// RD-22b · Lối đặt ngân sách chi tiêu khi chưa có.
  ///
  /// In vi, this message translates to:
  /// **'Đặt ngân sách'**
  String get expenseBudgetSet;

  /// RD-22 · Mục trong menu ba chấm khi đã có ngân sách.
  ///
  /// In vi, this message translates to:
  /// **'Sửa ngân sách'**
  String get expenseBudgetEdit;

  /// RD-22 · Tiêu đề tấm đặt ngân sách chi tiêu.
  ///
  /// In vi, this message translates to:
  /// **'Ngân sách cả chuyến'**
  String get expenseBudgetTitle;

  /// RD-22 · Nút của tấm đặt ngân sách chi tiêu.
  ///
  /// In vi, this message translates to:
  /// **'Lưu ngân sách'**
  String get expenseBudgetSave;

  /// RD-22 · Báo sau khi lưu ngân sách chi tiêu.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu ngân sách'**
  String get expenseBudgetSaved;

  /// RD-22 · Tiêu đề màn sửa khoản chi.
  ///
  /// In vi, this message translates to:
  /// **'Sửa chi tiêu'**
  String get expenseEditTitle;

  /// RD-22 · Nhãn nút xoá ở màn Sửa chi tiêu.
  ///
  /// In vi, this message translates to:
  /// **'Xoá khoản chi'**
  String get expenseDelete;

  /// RD-22 · Hộp hỏi trước khi xoá khoản chi.
  ///
  /// In vi, this message translates to:
  /// **'Xoá khoản chi này?'**
  String get expenseDeleteTitle;

  /// RD-22 · Nội dung hộp hỏi xoá: mô tả và số tiền.
  ///
  /// In vi, this message translates to:
  /// **'{title}, {amount}. Xoá rồi không lấy lại được.'**
  String expenseDeleteMessage(String title, String amount);

  /// RD-22 · Báo sau khi xoá (AC-CD-54.5).
  ///
  /// In vi, this message translates to:
  /// **'Đã xoá khoản chi'**
  String get expenseDeleted;

  /// RD-22 · Khoản đang sửa đã bị người khác xoá.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy khoản chi này.'**
  String get expenseGone;

  /// RD-22 · Dòng Ở đâu khi chưa gắn nơi.
  ///
  /// In vi, this message translates to:
  /// **'Chọn một nơi trong lịch trình'**
  String get expensePickPlace;

  /// RD-22 · Lựa chọn đầu ở tấm Ở đâu.
  ///
  /// In vi, this message translates to:
  /// **'Không gắn nơi nào'**
  String get expenseNoPlace;

  /// RD-22 · Ngày, giờ của một nơi ở tấm Ở đâu, vd 13 thg 12, 09:30.
  ///
  /// In vi, this message translates to:
  /// **'{day}, {time}'**
  String expensePlaceWhen(String day, String time);

  /// RD-22 · Nhãn trên tổng đã chi.
  ///
  /// In vi, this message translates to:
  /// **'Đã chi'**
  String get expenseSpent;

  /// RD-22 · Ngân sách đứng sau tổng đã chi.
  ///
  /// In vi, this message translates to:
  /// **'/ {amount}'**
  String expenseOfBudget(String amount);

  /// RD-22 · Số còn lại của ngân sách.
  ///
  /// In vi, this message translates to:
  /// **'Còn {amount}'**
  String expenseRemaining(String amount);

  /// RD-22c · Đã dùng từ 80%, chuyến chưa kết thúc.
  ///
  /// In vi, this message translates to:
  /// **'Sắp hết ngân sách, còn {amount}'**
  String expenseNearBudget(String amount);

  /// RD-22d · Đã chi quá ngân sách.
  ///
  /// In vi, this message translates to:
  /// **'Vượt ngân sách {amount}'**
  String expenseOverBudget(String amount);

  /// RD-22 · Câu khi dùng đúng 100% và nhãn đọc của thanh tiến độ.
  ///
  /// In vi, this message translates to:
  /// **'Đã dùng {percent}% ngân sách'**
  String expenseUsedPercent(int percent);

  /// RD-22 · Nhãn nút ba chấm.
  ///
  /// In vi, this message translates to:
  /// **'Tuỳ chọn chi tiêu'**
  String get expenseMenu;

  /// RD-22e · Mục trong menu ba chấm.
  ///
  /// In vi, this message translates to:
  /// **'Xem theo nhóm'**
  String get expenseViewByCategory;

  /// RD-22 · Mục trong menu ba chấm.
  ///
  /// In vi, this message translates to:
  /// **'Xem theo ngày'**
  String get expenseViewByDay;

  /// RD-22 · Khoản chi trước ngày đi, và lựa chọn ở tấm Ngày chi.
  ///
  /// In vi, this message translates to:
  /// **'Trước chuyến đi'**
  String get expenseBeforeTrip;

  /// RD-22 · Dòng phụ của Trước chuyến đi ở tấm Ngày chi.
  ///
  /// In vi, this message translates to:
  /// **'Đặt cọc, mua vé trước'**
  String get expenseBeforeTripHint;

  /// RD-22 · Ngày chi là hôm nay, vd 13 thg 12, hôm nay.
  ///
  /// In vi, this message translates to:
  /// **'{day}, hôm nay'**
  String expenseToday(String day);

  /// RD-19 · Tiêu đề danh sách tour.
  ///
  /// In vi, this message translates to:
  /// **'Tour quanh {city}'**
  String tourListTitle(String city);

  /// RD-63 · Tiêu đề dải tour.
  ///
  /// In vi, this message translates to:
  /// **'Hoạt động quanh {city}'**
  String tourStripTitle(String city);

  /// RD-63 · Nhãn nút mũi tên của dải tour.
  ///
  /// In vi, this message translates to:
  /// **'Xem tất cả Tour'**
  String get tourSeeAll;

  /// RD-19 · Gợi ý trong ô tìm.
  ///
  /// In vi, this message translates to:
  /// **'Nhập tên tour'**
  String get tourSearchHint;

  /// RD-19 · Trạng thái rỗng.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có tour quanh {city}.'**
  String tourEmpty(String city);

  /// RD-19 · Tìm tên không ra tour nào.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy tour phù hợp quanh {city}.'**
  String tourSearchEmpty(String city);

  /// RD-19 · Đứng sau giá tour.
  ///
  /// In vi, this message translates to:
  /// **'mỗi khách'**
  String get tourPerGuest;

  /// RD-19b · Dòng dưới giá ở chân màn.
  ///
  /// In vi, this message translates to:
  /// **'Ước tính mỗi khách'**
  String get tourEstimatePerGuest;

  /// RD-19, RD-18 · Tour thiếu thời lượng.
  ///
  /// In vi, this message translates to:
  /// **'Thời lượng: chưa xác định'**
  String get tourDurationUnknown;

  /// RD-19 · Tour thiếu tên nhà cung cấp.
  ///
  /// In vi, this message translates to:
  /// **'Nhà cung cấp: chưa xác định'**
  String get tourProviderUnknown;

  /// RD-19, RD-63, RD-18 · Nhãn cạnh nhà cung cấp khi tour là dữ liệu mẫu.
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu mẫu'**
  String get tourSample;

  /// RD-19b · Tiêu đề khối Đã gồm, Chưa gồm.
  ///
  /// In vi, this message translates to:
  /// **'Giá gồm những gì?'**
  String get tourIncludesTitle;

  /// RD-19b · Nhãn mục.
  ///
  /// In vi, this message translates to:
  /// **'Đã gồm'**
  String get tourIncluded;

  /// RD-19b · Nhãn mục.
  ///
  /// In vi, this message translates to:
  /// **'Chưa gồm'**
  String get tourExcluded;

  /// RD-19b · Snackbar khi mở trang nhà cung cấp.
  ///
  /// In vi, this message translates to:
  /// **'Đang mở trang nhà cung cấp'**
  String get tourOpeningProvider;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['vi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'vi':
      return AppLocalizationsVi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
