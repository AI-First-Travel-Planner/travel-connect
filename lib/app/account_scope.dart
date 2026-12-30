import 'package:flutter/widgets.dart';
import 'package:travel_connect/features/auth/domain/auth_models.dart';
import 'package:travel_connect/features/auth/domain/phone_number.dart';

/// Tài khoản của phiên đang mở (`GET /account/me`), đưa xuống mọi route để RD-11, RD-39 đọc
/// mà không import `features/auth` (rule 03 luật 3). Nguồn là backend, không phải `LaunchStore`.
class AccountScope extends InheritedWidget {
  const AccountScope({
    super.key,
    required this.account,
    this.phoneNumber,
    required this.busy,
    required this.resend,
    required super.child,
  });

  /// `null` khi chưa đọc được (đang tải lần đầu, lỗi mạng) hoặc đã đăng xuất.
  final AuthAccount? account;

  /// Số `+84…` của tài khoản số, có ngay khi vừa đăng nhập dù chưa đọc được [account]. Chỉ nằm trong bộ nhớ.
  final String? phoneNumber;

  /// Đang đọc lại hoặc đang gửi lại thư.
  final bool busy;

  /// Gửi lại thư xác minh; [source] là context của màn bấm, để lấy chuỗi và bỏ kết quả khi màn đã đóng.
  final void Function(BuildContext source) resend;

  /// Thẻ tài khoản RD-39: `verified` hoặc `not_required` đều là đã xác minh.
  bool? get verified => switch (account?.emailVerification) {
    null => null,
    EmailVerificationStatus.verified || EmailVerificationStatus.notRequired => true,
    _ => false,
  };

  /// Số dạng che `090•••4567`. Màn ngoài luồng đăng nhập chỉ hiện dạng này.
  String? get maskedPhone => switch (phoneNumber) { null => null, final phone => maskPhone(phone) };

  bool? get google => account?.signInMethods.contains(SignInMethod.google);

  /// Chỉ nhắc khi backend báo `unverified`, có email và không phải tài khoản chỉ Google (FR-T018-3).
  bool get showVerifyBanner {
    final current = account;
    return current != null &&
        current.needsEmailVerification &&
        (current.email?.isNotEmpty ?? false) &&
        !current.isGoogleOnly;
  }

  static AccountScope? maybeOf(BuildContext context) => context.dependOnInheritedWidgetOfExactType<AccountScope>();

  @override
  bool updateShouldNotify(AccountScope oldWidget) =>
      account != oldWidget.account || phoneNumber != oldWidget.phoneNumber || busy != oldWidget.busy || resend != oldWidget.resend;
}
