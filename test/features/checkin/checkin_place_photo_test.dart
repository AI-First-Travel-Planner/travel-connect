// TASK-192 · TC-T192-25 → 28: ảnh của nơi ở bước 2 và bước 3 (RD-50, community-api v0.5 §3.16).

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/shell/app_tab_bar.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/design_system/tokens/app_icons.dart';
import 'package:travel_connect/core/links/external_link_opener.dart';
import 'package:travel_connect/core/location/location_consent.dart';
import 'package:travel_connect/core/location/location_service.dart';
import 'package:travel_connect/core/media/image_sanitizer.dart';
import 'package:travel_connect/core/media/image_source_client.dart';
import 'package:travel_connect/core/media/photo_library.dart';
import 'package:travel_connect/core/shared/community/data/mock_community_repository.dart';
import 'package:travel_connect/core/shared/media/state/media_upload_controller.dart';
import 'package:travel_connect/core/shared/photos/photo_info_sheet.dart';
import 'package:travel_connect/features/checkin/domain/checkin_repository.dart';
import 'package:travel_connect/features/checkin/presentation/checkin_form_screen.dart';
import 'package:travel_connect/features/checkin/presentation/checkin_place_screen.dart';
import 'package:travel_connect/features/checkin/state/checkin_places_controller.dart';

import '../../core/shared/destinations/destination_photo_loader_test.dart' show destinationPhoto, testWithPhotos;
import '../../support/destination_photos.dart';
import '../../support/fake_checkin_repository.dart';
import '../../support/fake_community_navigator.dart';
import '../../support/fake_image_source.dart';
import '../../support/fake_location_service.dart';
import '../../support/fake_photo_library.dart';
import '../../support/fake_place_repository.dart' show FakeLinkOpener;

const _long = 'Bảo tàng Điêu khắc Chăm Đà Nẵng cơ sở hai mở cửa buổi tối cuối tuần';

final _pixel = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==',
);

/// Mép phải của cột khoảng cách ở dòng có ảnh: màn 360 trừ nút "Thông tin ảnh" 48 và lề 8, dù ảnh đã về hay chưa.
const _besideInfo = 360.0 - 48 - 8;

final _places = find.byType(CheckinPlaceScreen);
final _form = find.byType(CheckinFormScreen);
Finder get _photo => drawnPhoto('Lan', width: 320, height: 320);
Finder _in(Finder screen, Finder what) => find.descendant(of: screen, matching: what);

/// Mở luồng check-in, chọn một ảnh rồi sang bước 2: quán có ảnh, biển không có ảnh.
Future<FakeLinkOpener> _openPlaces(WidgetTester tester, {double textScale = 1, String name = 'Mì Quảng Bà Mua'}) async {
  tester.view.physicalSize = const Size(360, 640) * 3;
  tester.view.devicePixelRatio = 3;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  final opener = FakeLinkOpener();
  final photo = destinationPhoto('Lan', width: 320, height: 320, sourceUrl: Uri.parse('https://src.example/lan'));
  final repo = FakeCheckinRepository()
    ..suggestions = (_) => CheckinSuggestions(
      today: const [],
      nearby: [
        checkinPlace('quan', name: name, type: CheckinPlaceType.dining, distanceMeters: 12300, photo: photo),
        checkinPlace('bien', name: 'Biển Mỹ Khê', distanceMeters: 1300),
      ],
    );
  final container = ProviderContainer(
    overrides: [
      ...communityOverrides(MockCommunityRepository(latency: Duration.zero), FakeCommunityNavigator()),
      imageSourceClientProvider.overrideWithValue(FakeImageSource()..many = ['/cache/0.jpg']),
      photoLibraryProvider.overrideWithValue(FakePhotoLibrary()),
      imageSanitizerProvider.overrideWithValue(FakeImageSanitizer(SanitizedImage(_pixel))),
      mediaRepositoryProvider.overrideWithValue(FakeMediaRepository()),
      checkinRepositoryProvider.overrideWithValue(repo),
      checkinClockProvider.overrideWithValue(() => DateTime.utc(2026, 12, 31, 3)),
      locationServiceProvider.overrideWith((ref) => FakeLocationService(ref, point: const GeoPoint(16.0544, 108.2022))),
      externalLinkOpenerProvider.overrideWithValue(opener),
    ],
    retry: (_, _) => null,
  );
  addTearDown(container.dispose);
  container.read(locationConsentProvider.notifier).set(true);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: AppTheme.light(),
        home: Builder(
          builder: (context) => TextButton(onPressed: () => openCheckinFlow(context), child: const Text('mở')),
        ),
      ),
    ),
  );
  for (final label in ['mở', 'Chọn ảnh có sẵn', 'Tiếp (1)']) {
    await tester.tap(find.text(label));
    await tester.pumpAndSettle();
  }
  expect(_places, findsOneWidget);
  await settlePhotos(tester);
  return opener;
}

void main() {
  testWithPhotos('TC-T192-25: dòng nơi hiện ảnh thay icon; nơi không có ảnh thì icon trong khung cùng cỡ', (tester) async {
    await _openPlaces(tester);
    expect(_photo, findsOneWidget);
    expect(_in(_places, find.byIcon(AppIcons.forkKnife)), findsNothing);
    final icon = _in(_places, find.byIcon(AppIcons.mapTrifold));
    expect(tester.getSize(find.ancestor(of: icon, matching: find.byType(ClipRRect)).first), const Size.square(56));
    expect(tester.getSize(find.ancestor(of: _photo, matching: find.byType(ClipRRect)).first), const Size.square(56));
    expect(tester.getTopLeft(find.text('Biển Mỹ Khê')).dx, tester.getTopLeft(find.text('Mì Quảng Bà Mua')).dx);
    expect(tester.getTopRight(find.text('12,3 km')).dx, _besideInfo);
  });

  testWithPhotos('TC-T192-25: "Thông tin ảnh" ghi công ảnh, không chọn nơi', (tester) async {
    final handle = tester.ensureSemantics();
    final opener = await _openPlaces(tester);
    expect(find.byType(PhotoInfoButton), findsOneWidget);
    expect(find.bySemanticsLabel('Thông tin ảnh Mì Quảng Bà Mua'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('^Mì Quảng Bà Mua, 1 Bạch Đằng')), findsOneWidget);
    await tester.tap(find.byType(PhotoInfoButton));
    await tester.pumpAndSettle();
    expect(_form, findsNothing);
    expect(find.textContaining('Lan'), findsOneWidget);
    await tester.tap(find.text('Xem ảnh gốc'));
    await tester.pumpAndSettle();
    expect(opener.opened, [Uri.parse('https://src.example/lan')]);
    expect(_form, findsNothing);
    handle.dispose();
  });

  testWithPhotos('TC-T192-26: ảnh tải lỗi thì về icon, không ghi công, vẫn chọn được nơi', (tester) async {
    await _openPlaces(tester);
    expect(_photo, findsNothing);
    expect(_in(_places, find.byIcon(AppIcons.forkKnife)), findsOneWidget);
    expect(find.byType(PhotoInfoButton), findsNothing);
    expect(tester.getTopRight(find.text('12,3 km')).dx, _besideInfo);
    await tester.tap(find.text('Mì Quảng Bà Mua'));
    await tester.pumpAndSettle();
    expect(_in(_form, find.byIcon(AppIcons.forkKnife)), findsOneWidget);
    expect(tester.takeException(), isNull);
  }, status: 404);

  testWithPhotos('TC-T192-27: thẻ nơi ở bước 3 có ảnh, chạm vẫn là đổi nơi', (tester) async {
    await _openPlaces(tester);
    await tester.tap(find.text('Mì Quảng Bà Mua'));
    await settlePhotos(tester);
    expect(_in(_form, _photo), findsOneWidget);
    expect(_in(_form, find.byIcon(AppIcons.forkKnife)), findsNothing);
    expect(_in(_form, find.byType(PhotoInfoButton)), findsNothing);
    await tester.tap(_in(_form, _photo));
    await tester.pumpAndSettle();
    expect(_form, findsNothing);
    expect(_places, findsOneWidget);
  });

  testWithPhotos('TC-T192-28: 360 × 640, chữ 130%, tên dài: không tràn, nút ảnh đủ 48', (tester) async {
    await _openPlaces(tester, textScale: 1.3, name: _long);
    expect(tester.takeException(), isNull);
    expect(_photo, findsOneWidget);
    expect(find.text('12,3 km'), findsOneWidget);
    expect(tester.getSize(find.byType(PhotoInfoButton)).shortestSide, greaterThanOrEqualTo(48));
    await tester.tap(find.text(_long));
    await settlePhotos(tester);
    expect(_in(_form, _photo), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
