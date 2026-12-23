import 'package:flutter/widgets.dart';
import 'package:travel_connect/features/auth/domain/auth_models.dart';

/// Tài khoản của phiên đang mở (`GET /account/me`), đưa xuống mọi route để RD-11, RD-39 đọc
/// mà không import `features/auth` (rule 03 luật 3). Nguồn là backend, không phải `LaunchStore`.
class AccountScope extends InheritedWidget {
  const AccountScope({
    super.key,
    required this.account,
    required this.busy,
    required this.resend,
    required super.child,
  });

  /// `null` khi chưa đọc được (đang tải lần đầu, lỗi mạng) hoặc đã đăng xuất.
  final AuthAccount? account;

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
      account != oldWidget.account || busy != oldWidget.busy || resend != oldWidget.resend;
}
