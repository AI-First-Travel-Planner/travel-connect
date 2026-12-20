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
