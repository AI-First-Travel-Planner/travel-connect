// TASK-160 · TC-T160-1, 2, 3, 10: seam vị trí với hàm plugin giả, không cần máy.

import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:travel_connect/core/location/geolocator_location_service.dart';
import 'package:travel_connect/core/location/location_consent.dart';
import 'package:travel_connect/core/location/location_service.dart';

/// Phần plugin: giá trị cài sẵn, hoặc ném [error] ở mọi lời gọi.
class _Plugin {
  _Plugin({this.permission = LocationPermission.whileInUse, this.serviceOn = true, this.error});

  LocationPermission permission;
  bool serviceOn;
  Object? error;

  /// Chạy lúc đang đọc vị trí.
  void Function()? onRead;
  LocationAccuracyStatus accuracy = LocationAccuracyStatus.precise;

  var permissionRequests = 0;
  final reads = <LocationSettings?>[];

  T _answer<T>(T value) => error == null ? value : throw error!;

  Future<LocationPermission> check() async => _answer(permission);

  Future<LocationPermission> request() async {
    permissionRequests++;
    return _answer(permission);
  }

  Future<bool> service() async => _answer(serviceOn);

  Future<Position> position({LocationSettings? locationSettings}) async {
    reads.add(locationSettings);
    onRead?.call();
    return _answer(Position(
      latitude: 16.05,
      longitude: 108.2,
      timestamp: DateTime.utc(2026, 12, 29),
      accuracy: 1000,
      altitude: 0,
      altitudeAccuracy: 0,
      heading: 0,
      headingAccuracy: 0,
      speed: 0,
      speedAccuracy: 0,
    ));
  }

  Future<bool> openSettings() async => _answer(true);

  Future<LocationAccuracyStatus> readAccuracy() async => _answer(accuracy);
}

(LocationService, ProviderContainer) _seam(_Plugin plugin, {bool consent = true}) {
  final container = ProviderContainer(overrides: [
    locationServiceProvider.overrideWith((ref) => GeolocatorLocationService(
          ref,
          checkPermission: plugin.check,
          requestPermission: plugin.request,
          isServiceEnabled: plugin.service,
          getCurrentPosition: plugin.position,
          openSettings: plugin.openSettings,
          getAccuracy: plugin.readAccuracy,
        )),
  ]);
  addTearDown(container.dispose);
  if (consent) container.read(locationConsentProvider.notifier).set(true);
  return (container.read(locationServiceProvider), container);
}

void main() {
  group('TC-T160-1 · quyền của hệ điều hành ra LocationAccess', () {
    for (final (permission, access) in [
      (LocationPermission.whileInUse, LocationAccess.granted),
      (LocationPermission.always, LocationAccess.granted),
      (LocationPermission.denied, LocationAccess.denied),
      (LocationPermission.deniedForever, LocationAccess.deniedForever),
      (LocationPermission.unableToDetermine, LocationAccess.denied),
    ]) {
      test('${permission.name} → ${access.name}', () async {
        final (seam, _) = _seam(_Plugin(permission: permission));
        expect(await seam.check(), access);
        expect(await seam.request(), access);
      });
    }

    test('định vị của máy tắt → serviceDisabled', () async {
      final plugin = _Plugin(serviceOn: false);
      final (seam, container) = _seam(plugin);
      expect(await seam.check(), LocationAccess.serviceDisabled);

      container.read(locationConsentProvider.notifier).set(false);
      expect(await seam.request(), LocationAccess.serviceDisabled);
      expect(container.read(locationConsentProvider), isFalse);
    });

    test('plugin ném lỗi → denied, openAppSettings → false', () async {
      final (seam, container) = _seam(_Plugin(error: Exception('hỏng')), consent: false);
      expect(await seam.request(), LocationAccess.denied);
      expect(container.read(locationConsentProvider), isFalse);
      container.read(locationConsentProvider.notifier).set(true);
      expect(await seam.check(), LocationAccess.denied);
      expect(await seam.openAppSettings(), isFalse);
    });

    test('check() không mở hộp xin quyền', () async {
      final plugin = _Plugin(permission: LocationPermission.denied);
      final (seam, _) = _seam(plugin);
      await seam.check();
      expect(plugin.permissionRequests, 0);
    });
  });

  group('TC-T160-2 · cờ tắt', () {
    test('hệ điều hành còn quyền: check() = denied, current() = null, plugin không đọc vị trí', () async {
      final plugin = _Plugin();
      final (seam, _) = _seam(plugin, consent: false);
      expect(await seam.check(), LocationAccess.denied);
      expect(await seam.current(precision: LocationPrecision.low), isNull);
      expect(plugin.reads, isEmpty);
    });

    test('định vị của máy tắt hoặc mất quyền: current() = null, không gọi plugin kẻo bật hộp hệ thống', () async {
      for (final plugin in [_Plugin(serviceOn: false), _Plugin(permission: LocationPermission.denied)]) {
        final (seam, _) = _seam(plugin);
        expect(await seam.current(precision: LocationPrecision.low), isNull);
        expect(plugin.reads, isEmpty);
        expect(plugin.permissionRequests, 0);
      }
    });

    test('tắt cờ trong lúc đang đọc: bỏ toạ độ vừa đọc', () async {
      final plugin = _Plugin();
      final (seam, container) = _seam(plugin);
      plugin.onRead = () => container.read(locationConsentProvider.notifier).set(false);
      expect(await seam.current(precision: LocationPrecision.low), isNull);
    });
  });

  group('TC-T160-3 · xin quyền và đọc vị trí', () {
    test('được cấp → bật cờ; bị từ chối → giữ cờ tắt', () async {
      final (granted, on) = _seam(_Plugin(), consent: false);
      expect(await granted.request(), LocationAccess.granted);
      expect(on.read(locationConsentProvider), isTrue);

      final (denied, off) = _seam(_Plugin(permission: LocationPermission.denied), consent: false);
      expect(await denied.request(), LocationAccess.denied);
      expect(off.read(locationConsentProvider), isFalse);
    });

    test('low, high truyền đúng mức, giới hạn 10 giây', () async {
      final plugin = _Plugin();
      final (seam, _) = _seam(plugin);
      final point = await seam.current(precision: LocationPrecision.low);
      await seam.current(precision: LocationPrecision.high);
      expect((point!.lat, point.lng), (16.05, 108.2));
      expect([for (final s in plugin.reads) s!.accuracy], [LocationAccuracy.low, LocationAccuracy.high]);
      expect([for (final s in plugin.reads) s!.timeLimit], everyElement(const Duration(seconds: 10)));
    });

    test('quá giờ, lỗi → null', () async {
      for (final error in [TimeoutException('quá giờ'), const LocationServiceDisabledException()]) {
        final plugin = _Plugin()..onRead = () => throw error;
        final (seam, _) = _seam(plugin);
        expect(await seam.current(precision: LocationPrecision.low), isNull, reason: '$error');
        expect(plugin.reads, hasLength(1));
      }
    });

    test('GeoPoint.toString() không in toạ độ', () {
      final text = const GeoPoint(16.05, 108.2).toString();
      expect(text, startsWith('GeoPoint('));
      expect(text, isNot(contains('16.05')));
      expect(text, isNot(contains('108.2')));
    });
  });

  test('TC-T191-9: mức đang được cấp; plugin ném lỗi thì coi như không chính xác', () async {
    Future<bool> precise(_Plugin plugin) => _seam(plugin).$1.isPrecise();
    expect(await precise(_Plugin()..accuracy = LocationAccuracyStatus.reduced), isFalse);
    expect(await precise(_Plugin()..accuracy = LocationAccuracyStatus.unknown), isFalse);
    expect(await precise(_Plugin()), isTrue);
    expect(await precise(_Plugin(error: Exception('hỏng'))), isFalse);
  });

  test('AC-T191-3: đọc mức chính xác không qua dịch vụ của Google, kẻo plugin tự bật hộp hệ thống', () async {
    final plugin = _Plugin();
    await _seam(plugin).$1.current(precision: LocationPrecision.high);
    expect((plugin.reads.single! as AndroidSettings).forceLocationManager, isTrue);
  });

  test('TC-T160-10 chỉ geolocator_location_service.dart import package:geolocator', () {
    final importers = [
      for (final file in Directory('lib').listSync(recursive: true).whereType<File>())
        if (file.path.endsWith('.dart') && file.readAsStringSync().contains('package:geolocator'))
          file.path.replaceAll(r'\', '/'),
    ];
    expect(importers, ['lib/core/location/geolocator_location_service.dart']);
  });
}
