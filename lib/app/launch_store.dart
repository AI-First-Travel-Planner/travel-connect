import 'package:flutter/widgets.dart';

import '../core/result/result.dart';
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
    this.sendBugReports = false,
    this.shareOnGoogle = true,
    this.locationOn = false,
    this.locationBackground = false,
    this.aiMemory = true,
    List<String>? aiNotes,
    this.notificationsOn = false,
    OfflineState? offline,
  })  : pushKinds = Set.of(pushKinds ?? defaultPushKinds),
        aiNotes = List.of(aiNotes ?? const []),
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

  /// Quyền riêng tư (RD-47).
  bool sendBugReports;
  bool shareOnGoogle;
  bool locationOn;
  bool locationBackground;
  bool aiMemory;
  final List<String> aiNotes;

  bool notificationsOn;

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
        sendBugReports: sendBugReports,
        shareOnGoogle: shareOnGoogle,
        locationOn: locationOn,
        locationBackground: locationBackground,
        aiMemory: aiMemory,
        aiNotes: aiNotes,
        notificationsOn: notificationsOn,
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
    sendBugReports = other.sendBugReports;
    shareOnGoogle = other.shareOnGoogle;
    locationOn = other.locationOn;
    locationBackground = other.locationBackground;
    aiMemory = other.aiMemory;
    aiNotes
      ..clear()
      ..addAll(other.aiNotes);
    notificationsOn = other.notificationsOn;
    offline.copyFrom(other.offline);
  }

  /// Hết phiên: bỏ những gì thuộc tài khoản, giữ lựa chọn của máy (TASK-015 §5b).
  void clearAccountData() {
    signedIn = false;
    email = null;
    verified = false;
    google = false;
    referralCode = null;
    shareOnGoogle = true;
    aiMemory = true;
    aiNotes.clear();
    offline.copyFrom(OfflineState());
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
        'sendBugReports': sendBugReports,
        'shareOnGoogle': shareOnGoogle,
        'locationOn': locationOn,
        'locationBackground': locationBackground,
        'aiMemory': aiMemory,
        'notificationsOn': notificationsOn,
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
        sendBugReports: json['sendBugReports'] == true,
        shareOnGoogle: json['shareOnGoogle'] != false,
        locationOn: json['locationOn'] == true,
        locationBackground: json['locationBackground'] == true,
        aiMemory: json['aiMemory'] != false,
        notificationsOn: json['notificationsOn'] == true,
      );
}

typedef SessionEndGuard = Future<Result<DateTime?>> Function(Future<Result<DateTime?>> Function() run);

/// Cấp [LaunchStore] xuống cây widget; [onChanged] lưu lại sau mỗi lần sửa.
class LaunchScope extends InheritedWidget {
  const LaunchScope({
    super.key,
    required this.store,
    this.onChanged,
    this.onSignOut,
    this.signOut,
    this.guardSessionEnd,
    required super.child,
  });

  final LaunchStore store;

  /// Lưu lại sau mỗi lần sửa cài đặt.
  final VoidCallback? onChanged;

  /// Dọn trên máy và về màn chào, khi phiên đã đóng rồi (sau khi xoá tài khoản).
  final VoidCallback? onSignOut;

  /// Đăng xuất: đóng phiên ở máy chủ và trên máy rồi về màn chào. `false` là chưa đóng được, vẫn còn đăng nhập.
  final Future<bool> Function()? signOut;

  /// Chạy một việc sẽ kết thúc phiên (xoá tài khoản): trong lúc đó app không đọc tài khoản hay báo hết phiên.
  final SessionEndGuard? guardSessionEnd;

  static LaunchScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<LaunchScope>();

  static LaunchStore of(BuildContext context) {
    final scope = maybeOf(context);
    assert(scope != null, 'LaunchScope chưa có ở trên cây widget');
    return scope!.store;
  }

  @override
  bool updateShouldNotify(LaunchScope oldWidget) =>
      oldWidget.store != store ||
      oldWidget.onChanged != onChanged ||
      oldWidget.onSignOut != onSignOut ||
      oldWidget.signOut != signOut ||
      oldWidget.guardSessionEnd != guardSessionEnd;
}
