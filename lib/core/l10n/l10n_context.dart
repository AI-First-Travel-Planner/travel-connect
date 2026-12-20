import 'package:flutter/widgets.dart';

import 'gen/app_localizations.dart';

extension L10nContext on BuildContext {
  /// Chuỗi tiếng Việt từ ARB. Widget dựng ngoài `MaterialApp` có delegate (test cũ)
  /// không có `AppLocalizations` trong cây, nên rơi về bản `vi` thay vì ném lỗi.
  AppLocalizations get l10n => AppLocalizations.of(this) ?? lookupAppLocalizations(const Locale('vi'));
}
