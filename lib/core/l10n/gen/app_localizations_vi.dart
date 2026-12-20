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
}
