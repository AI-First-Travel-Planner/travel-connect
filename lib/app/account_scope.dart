import 'package:flutter/widgets.dart';
import 'package:travel_connect/features/auth/domain/auth_models.dart';
import 'package:travel_connect/features/auth/domain/phone_number.dart';

import '../core/result/failure.dart';

/// Kết quả lưu, gỡ hoặc gửi lại thư của email liên hệ (TASK-175).
sealed class ContactEmailOutcome {
  const ContactEmailOutcome();
}

/// Xong, người dùng vẫn đang đăng nhập. [email] là email máy chủ trả về, `null` khi đã gỡ.
final class ContactEmailDone extends ContactEmailOutcome {
  const ContactEmailDone({required this.email, required this.verificationSent});

  final String? email;

  /// `null`: lần này không cần gửi thư. `false`: email đã lưu, chưa gửi được thư.
  final bool? verificationSent;
}

final class ContactEmailFailed extends ContactEmailOutcome {
  const ContactEmailFailed(this.failure);

  final Failure failure;
}

/// Phiên đang đóng: app tự đưa về màn đăng nhập, nơi gọi không làm gì thêm.
final class ContactEmailEnded extends ContactEmailOutcome {
  const ContactEmailEnded();
}

/// Việc của email liên hệ cho RD-39. Báo người nghe khi [renewals] hoặc [verificationNotSent] đổi.
abstract interface class ContactEmailActions implements Listenable {
  /// Tài khoản số điện thoại, đã đọc được: mới có email liên hệ.
  bool get applicable;
  String? get email;
  bool get verified;

  /// Email đã lưu nhưng thư xác minh chưa gửi được.
  bool get verificationNotSent;

  /// Lần lưu, gỡ trước có thể đã huỷ phiên mà app chưa mở được phiên mới: lưu lại đúng email đang có cũng có ích.
  bool get needsSession;

  /// Tăng mỗi khi phía sau vừa lấy lại được phiên: tấm còn mở tự xét lại.
  int get renewals;

  /// Như [ContactEmailDone.verificationSent], của lần lưu hoặc gỡ gần nhất.
  bool? get lastVerificationSent;

  Future<ContactEmailOutcome> save(String email);
  Future<ContactEmailOutcome> remove();
  Future<ContactEmailOutcome> resendVerification();

  /// Tấm nhập hoặc hộp thoại Gỡ vừa đóng.
  void formClosed();

  /// Cài đặt vừa mở: email còn chờ xác minh thì đọc lại.
  void settingsOpened();
}

/// Tài khoản của phiên đang mở (`GET /account/me`), đưa xuống mọi route để RD-11, RD-39 đọc
/// mà không import `features/auth` (rule 03 luật 3). Nguồn là backend, không phải `LaunchStore`.
class AccountScope extends InheritedWidget {
  const AccountScope({
    super.key,
    required this.account,
    this.phoneNumber,
    required this.busy,
    required this.resend,
    this.contactEmail,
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

  /// Email liên hệ của tài khoản số; `null` ở nơi không dùng tới.
  final ContactEmailActions? contactEmail;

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
      account != oldWidget.account ||
      phoneNumber != oldWidget.phoneNumber ||
      busy != oldWidget.busy ||
      resend != oldWidget.resend ||
      contactEmail != oldWidget.contactEmail;
}
