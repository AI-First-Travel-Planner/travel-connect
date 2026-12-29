import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Cờ "đã cho dùng vị trí" (ADR-AP-04 mục 7). Tắt thì mọi màn coi như chưa có quyền, dù hệ điều hành còn quyền.
/// Lưu giữa các lần mở app qua `LocationConsentSync`.
final locationConsentProvider = NotifierProvider<LocationConsent, bool>(LocationConsent.new);

class LocationConsent extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool value) => state = value;
}
