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

  /// RD-11 · Rời chuyến sẽ làm ở màn Đi cùng nhau (RD-13)
  ///
  /// In vi, this message translates to:
  /// **'Rời chuyến sẽ làm ở màn Đi cùng nhau (RD-13)'**
  String get tripsLeavePlaceholder;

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

  /// RD-11 · Nhập mã tham gia
  ///
  /// In vi, this message translates to:
  /// **'Nhập mã tham gia'**
  String get tripsJoinByCode;

  /// RD-11 · Sẽ làm ở màn Đi cùng nhau (RD-13)
  ///
  /// In vi, this message translates to:
  /// **'Sẽ làm ở màn Đi cùng nhau (RD-13)'**
  String get tripsJoinByCodeSubtitle;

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

  /// RD-11 · Quản lý chuyến đi
  ///
  /// In vi, this message translates to:
  /// **'Quản lý chuyến đi'**
  String get tripsManage;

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

  /// RD-63 · Mục menu chuyến, mở màn chờ RD-64 (TASK-052 §11 Q1).
  ///
  /// In vi, this message translates to:
  /// **'Chi phí ước tính'**
  String get itineraryMenuEstimate;

  /// RD-63 · Mục menu chuyến, mở màn chờ RD-14 (TASK-052 §11 Q1).
  ///
  /// In vi, this message translates to:
  /// **'Chia sẻ chuyến đi'**
  String get itineraryMenuShare;

  /// RD-63 · Mục menu chuyến, mở màn chờ RD-13 (TASK-052 §11 Q1).
  ///
  /// In vi, this message translates to:
  /// **'Thành viên'**
  String get itineraryMenuMembers;

  /// RD-63 · Mục menu chuyến, mở RD-31; ẩn khi không có chuyến cục bộ (TASK-052 §11 Q1).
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
