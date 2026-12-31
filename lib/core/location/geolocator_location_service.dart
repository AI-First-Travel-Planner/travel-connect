import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import 'location_consent.dart';
import 'location_service.dart';

/// [LocationService] qua `geolocator`; file duy nhất import plugin (rule 03 luật 4).
class GeolocatorLocationService implements LocationService {
  GeolocatorLocationService(
    this._ref, {
    this._checkPermission = Geolocator.checkPermission,
    this._requestPermission = Geolocator.requestPermission,
    this._isServiceEnabled = Geolocator.isLocationServiceEnabled,
    this._getCurrentPosition = Geolocator.getCurrentPosition,
    this._openSettings = Geolocator.openAppSettings,
    this._getAccuracy = Geolocator.getLocationAccuracy,
  });

  static const _timeLimit = Duration(seconds: 10);

  final Ref _ref;
  final Future<LocationPermission> Function() _checkPermission;
  final Future<LocationPermission> Function() _requestPermission;
  final Future<bool> Function() _isServiceEnabled;
  final Future<Position> Function({LocationSettings? locationSettings}) _getCurrentPosition;
  final Future<bool> Function() _openSettings;
  final Future<LocationAccuracyStatus> Function() _getAccuracy;

  bool get _consent => _ref.read(locationConsentProvider);

  @override
  Future<LocationAccess> check() async => _consent ? _access(_checkPermission) : LocationAccess.denied;

  @override
  Future<LocationAccess> request() async {
    final access = await _access(_requestPermission);
    if (access == LocationAccess.granted) _ref.read(locationConsentProvider.notifier).set(true);
    return access;
  }

  /// Định vị của máy tắt thì báo trước, không hỏi quyền khi chưa dùng được.
  Future<LocationAccess> _access(Future<LocationPermission> Function() permission) async {
    try {
      if (!await _isServiceEnabled()) return LocationAccess.serviceDisabled;
      return switch (await permission()) {
        LocationPermission.whileInUse || LocationPermission.always => LocationAccess.granted,
        LocationPermission.deniedForever => LocationAccess.deniedForever,
        LocationPermission.denied || LocationPermission.unableToDetermine => LocationAccess.denied,
      };
    } catch (_) {
      return LocationAccess.denied;
    }
  }

  @override
  Future<bool> isPrecise() async {
    try {
      return await _getAccuracy() == LocationAccuracyStatus.precise;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<GeoPoint?> current({required LocationPrecision precision}) async {
    // Định vị của máy tắt mà vẫn đọc thì plugin tự bật hộp hệ thống, dù người dùng không bấm gì.
    if (await check() != LocationAccess.granted) return null;
    try {
      final position = await _getCurrentPosition(
        locationSettings: switch (precision) {
          LocationPrecision.low => const LocationSettings(accuracy: LocationAccuracy.low, timeLimit: _timeLimit),
          // Qua dịch vụ của Google thì mức này có thể tự bật hộp "Độ chính xác vị trí" (TASK-191, AC-T191-3).
          LocationPrecision.high => AndroidSettings(
            accuracy: LocationAccuracy.high,
            forceLocationManager: true,
            timeLimit: _timeLimit,
          ),
        },
      );
      // Người dùng có thể bấm "Ngừng dùng vị trí" trong lúc đang đọc.
      if (!_consent) return null;
      return GeoPoint(
        position.latitude,
        position.longitude,
        accuracyMeters: position.hasAccuracy && position.accuracy > 0 ? position.accuracy : null,
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Future<bool> openAppSettings() async {
    try {
      return await _openSettings();
    } catch (_) {
      return false;
    }
  }
}
