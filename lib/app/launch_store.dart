import 'package:flutter/widgets.dart';

import 'offline_state.dart';

/// Lưu trạng thái khởi động giữa các lần mở app: đã xem onboarding, đã đăng nhập,
/// tài khoản của phiên và các lựa chọn ở Cài đặt (RD-39).
class LaunchStore {
  LaunchStore({
    this.onboarded = false,
    this.signedIn = false,
    this.expired = false,
    this.email,
    this.verified = false,
    this.google = false,
    this.language = 'vi',
    this.currency = 'VND',
    this.autoTranslate = false,
    this.darkMode = false,
    Set<String>? pushKinds,
    this.referralCode,
    OfflineState? offline,
  })  : pushKinds = Set.of(pushKinds ?? defaultPushKinds),
        offline = offline ?? OfflineState();

  static const defaultPushKinds = {'r', 'l', 'i', 'g', 'm'};

  bool onboarded;
  bool signedIn;

  /// Phiên trước đã hết hạn: mở màn đăng nhập kèm lời nhắc đăng nhập lại.
  bool expired;

  /// Tài khoản đã đăng nhập: email, đã xác minh, đăng nhập bằng Google.
  String? email;
  bool verified;
  bool google;

  /// Lựa chọn ở Cài đặt (RD-39).
  String language;
  String currency;
  bool autoTranslate;
  bool darkMode;
  final Set<String> pushKinds;
  String? referralCode;

  /// Trạng thái mô phỏng của nhóm "Dùng khi mất mạng".
  final OfflineState offline;

  static LaunchStore of(BuildContext context) => LaunchScope.of(context);

  LaunchStore copy() => LaunchStore(
        onboarded: onboarded,
        signedIn: signedIn,
        expired: expired,
        email: email,
        verified: verified,
        google: google,
        language: language,
        currency: currency,
        autoTranslate: autoTranslate,
        darkMode: darkMode,
        pushKinds: pushKinds,
        referralCode: referralCode,
        offline: offline.copy(),
      );

  void copyFrom(LaunchStore other) {
    onboarded = other.onboarded;
    signedIn = other.signedIn;
    expired = other.expired;
    email = other.email;
    verified = other.verified;
    google = other.google;
    language = other.language;
    currency = other.currency;
    autoTranslate = other.autoTranslate;
    darkMode = other.darkMode;
    pushKinds
      ..clear()
      ..addAll(other.pushKinds);
    referralCode = other.referralCode;
    offline.copyFrom(other.offline);
  }

  Map<String, Object?> toJson() => {
        'onboarded': onboarded,
        'signedIn': signedIn,
        'expired': expired,
        'email': email,
        'verified': verified,
        'google': google,
        'language': language,
        'currency': currency,
        'autoTranslate': autoTranslate,
        'darkMode': darkMode,
        'pushKinds': pushKinds.toList(),
        'referralCode': referralCode,
      };

  static LaunchStore fromJson(Map<String, Object?> json) => LaunchStore(
        onboarded: json['onboarded'] == true,
        signedIn: json['signedIn'] == true,
        expired: json['expired'] == true,
        email: json['email'] as String?,
        verified: json['verified'] == true,
        google: json['google'] == true,
        language: json['language'] as String? ?? 'vi',
        currency: json['currency'] as String? ?? 'VND',
        autoTranslate: json['autoTranslate'] == true,
        darkMode: json['darkMode'] == true,
        pushKinds: (json['pushKinds'] as List?)?.whereType<String>().toSet(),
        referralCode: json['referralCode'] as String?,
      );
}

/// Cấp [LaunchStore] xuống cây widget; [onChanged] lưu lại sau mỗi lần sửa.
class LaunchScope extends InheritedWidget {
  const LaunchScope({
    super.key,
    required this.store,
    this.onChanged,
    this.onSignOut,
    required super.child,
  });

  final LaunchStore store;

  /// Lưu lại sau mỗi lần sửa cài đặt.
  final VoidCallback? onChanged;

  /// Đăng xuất: xoá phiên và về màn chào.
  final VoidCallback? onSignOut;

  static LaunchScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<LaunchScope>();

  static LaunchStore of(BuildContext context) {
    final scope = maybeOf(context);
    assert(scope != null, 'LaunchScope chưa có ở trên cây widget');
    return scope!.store;
  }

  @override
  bool updateShouldNotify(LaunchScope oldWidget) =>
      oldWidget.store != store || oldWidget.onChanged != onChanged || oldWidget.onSignOut != onSignOut;
}
