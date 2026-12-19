import 'package:flutter/widgets.dart';

/// Lưu trạng thái khởi động giữa các lần mở app: đã xem onboarding, đã đăng nhập.
class LaunchStore {
  LaunchStore({this.onboarded = false, this.signedIn = false, this.expired = false});

  bool onboarded;
  bool signedIn;

  /// Phiên trước đã hết hạn: mở màn đăng nhập kèm lời nhắc đăng nhập lại.
  bool expired;

  static LaunchStore of(BuildContext context) => LaunchScope.of(context);

  Map<String, Object?> toJson() => {'onboarded': onboarded, 'signedIn': signedIn, 'expired': expired};

  static LaunchStore fromJson(Map<String, Object?> json) => LaunchStore(
        onboarded: json['onboarded'] == true,
        signedIn: json['signedIn'] == true,
        expired: json['expired'] == true,
      );
}

/// Cấp [LaunchStore] xuống cây widget.
class LaunchScope extends InheritedWidget {
  const LaunchScope({super.key, required this.store, required super.child});

  final LaunchStore store;

  static LaunchStore of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<LaunchScope>();
    assert(scope != null, 'LaunchScope chưa có ở trên cây widget');
    return scope!.store;
  }

  @override
  bool updateShouldNotify(LaunchScope oldWidget) => oldWidget.store != store;
}
