import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:travel_connect/core/location/location_consent.dart';
import 'package:travel_connect/core/location/location_service.dart';

/// Vị trí trong bộ nhớ của test, đọc và ghi cờ [locationConsentProvider] như seam thật (TASK-160).
class FakeLocationService implements LocationService {
  FakeLocationService(
    this._ref, {
    this.access = LocationAccess.granted,
    this.requestAccess = LocationAccess.granted,
    this.point,
    this.opensAppSettings = true,
  });

  final Ref _ref;

  /// Quyền của hệ điều hành; cờ tắt thì [check] vẫn trả `denied`.
  LocationAccess access;
  LocationAccess requestAccess;
  GeoPoint? point;
  bool opensAppSettings;

  /// Mức đang được cấp là chính xác. [preciseAfterRequest]: mức sau khi hộp quyền đóng, `null` thì không đổi.
  bool precise = true;
  bool? preciseAfterRequest;
  Completer<void>? currentGate;

  /// Có giá trị thì lời gọi tương ứng đợi tới khi completer xong.
  Completer<void>? checkGate;
  Completer<void>? requestGate;

  var checks = 0;
  var requests = 0;
  var settingsOpened = 0;
  final reads = <LocationPrecision>[];

  @override
  Future<LocationAccess> check() async {
    checks++;
    await checkGate?.future;
    return _ref.read(locationConsentProvider) ? access : LocationAccess.denied;
  }

  @override
  Future<LocationAccess> request() async {
    requests++;
    await requestGate?.future;
    precise = preciseAfterRequest ?? precise;
    if (requestAccess == LocationAccess.granted) _ref.read(locationConsentProvider.notifier).set(true);
    return requestAccess;
  }

  @override
  Future<bool> isPrecise() async => precise;

  @override
  Future<GeoPoint?> current({required LocationPrecision precision}) async {
    reads.add(precision);
    await currentGate?.future;
    return _ref.read(locationConsentProvider) ? point : null;
  }

  @override
  Future<bool> openAppSettings() async {
    settingsOpened++;
    return opensAppSettings;
  }
}
