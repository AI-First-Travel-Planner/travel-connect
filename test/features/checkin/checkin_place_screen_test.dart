// TASK-191 · TC-T191-5 → 8, 10 → 17, 20: chọn nơi check-in (RD-50 bước 2).

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/design_system/tokens/app_icons.dart';
import 'package:travel_connect/core/location/location_consent.dart';
import 'package:travel_connect/core/location/location_service.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/state/community_providers.dart';
import 'package:travel_connect/core/widgets/skeleton.dart';
import 'package:travel_connect/features/checkin/domain/checkin_photo.dart';
import 'package:travel_connect/features/checkin/domain/checkin_repository.dart';
import 'package:travel_connect/features/checkin/presentation/checkin_place_screen.dart';
import 'package:travel_connect/features/checkin/presentation/widgets/checkin_photo_strip.dart';
import 'package:travel_connect/features/checkin/state/checkin_photos_controller.dart';
import 'package:travel_connect/features/checkin/state/checkin_places_controller.dart';

import '../../support/fake_checkin_repository.dart';
import '../../support/fake_location_service.dart';

const _here = GeoPoint(16.0544, 108.2022);
const _use = 'Dùng vị trí hiện tại';
const _usePrecise = 'Dùng vị trí chính xác';
const _settings = 'Mở Cài đặt';
const _approximate = 'Đang dùng vị trí gần đúng nên bài có thể không được xác thực.';
const _unreadable = 'Chưa đọc được vị trí của bạn.';
const _notAllowed = 'Chưa bật được vị trí. Các phần khác vẫn dùng được.';
const _serviceOff = 'Định vị của máy đang tắt. Bật trong Cài đặt của máy rồi thử lại.';
const _today = 'Lịch trình hôm nay';
const _nearby = 'Gần bạn';
const _noSuggestions = 'Chưa có gợi ý. Hãy tìm theo tên nơi.';
const _nothingNearby = 'Không có nơi nào trong 2 km quanh bạn. Hãy tìm theo tên nơi.';
const _offline = 'Không có kết nối mạng. Kiểm tra kết nối rồi thử lại.';
const _serverError = 'Đã có lỗi xảy ra. Vui lòng thử lại.';
const _retry = 'Thử lại';

/// Mỗi phiên một bản, như `data_overrides.dart`.
class _SessionRepository implements CheckinRepository {
  _SessionRepository(this._repo);

  final FakeCheckinRepository _repo;

  @override
  Future<Result<CheckinSuggestions>> suggestPlaces({GeoPoint? near}) => _repo.suggestPlaces(near: near);

  @override
  Future<Result<List<CheckinPlace>>> searchPlaces(String query, {GeoPoint? near}) =>
      _repo.searchPlaces(query, near: near);

  @override
  Future<Result<String>> createPost(CheckinDraft draft, {required String idempotencyKey}) =>
      _repo.createPost(draft, idempotencyKey: idempotencyKey);

  @override
  Future<Result<void>> updatePost(String postId, CheckinEdit edit) => _repo.updatePost(postId, edit);

  @override
  Future<Result<void>> deletePost(String postId) => _repo.deletePost(postId);

  @override
  Future<Result<void>> attachTrip(String postId, String tripId) => _repo.attachTrip(postId, tripId);

  @override
  Future<Result<void>> detachTrip(String postId) => _repo.detachTrip(postId);
}

class _Rig {
  DateTime now = DateTime(2026, 12, 31, 9);
  late final ProviderContainer container;
  final repo = FakeCheckinRepository()
    ..suggestions = (near) => CheckinSuggestions(
      today: [checkinPlace('t1', name: 'Bảo tàng Chăm')],
      nearby: [if (near != null) checkinPlace('n1', name: 'Mì Quảng Bà Mua', distanceMeters: 180)],
    );
  late final FakeLocationService location;
  final picked = <({CheckinPlace place, GeoPoint? location})>[];

  Future<void> open(
    WidgetTester tester, {
    bool allowed = false,
    void Function(FakeLocationService)? arrange,
    Size size = const Size(360, 780),
    double textScale = 1,
    bool settle = true,
  }) async {
    tester.view.physicalSize = size * 3;
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    container = ProviderContainer(
      overrides: [
        checkinRepositoryProvider.overrideWith((ref) {
          ref.watch(communitySessionProvider);
          return _SessionRepository(repo);
        }),
        checkinClockProvider.overrideWithValue(() => now),
        locationServiceProvider.overrideWith((ref) => FakeLocationService(ref, point: _here)),
      ],
      retry: (_, _) => null,
    );
    addTearDown(container.dispose);
    location = container.read(locationServiceProvider) as FakeLocationService;
    arrange?.call(location);
    if (allowed) container.read(locationConsentProvider.notifier).set(true);
    final session = CheckinPhotoSession(existing: const [CheckinPhoto.onServer(mediaId: 'm1', url: null)]);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.light(),
          home: Builder(
            builder: (context) => CheckinPlaceScreen(
              session: session,
              onPick: (place, location) {
                picked.add((place: place, location: location));
                Navigator.push(
                  context,
                  MaterialPageRoute<void>(builder: (_) => const Scaffold(body: Text('bước 3'))),
                );
              },
            ),
          ),
        ),
      ),
    );
    if (settle) await tester.pumpAndSettle();
  }
}

/// Gõ rồi chờ quá lúc dừng gõ.
Future<void> _type(WidgetTester tester, String text) async {
  await tester.enterText(find.byType(TextField), text);
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pump();
}

Future<void> _tap(WidgetTester tester, String text) async {
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

/// Bấm chip rồi "Tiếp tục" ở tấm giải thích.
Future<void> _allow(WidgetTester tester) async {
  await _tap(tester, _use);
  await _tap(tester, 'Tiếp tục');
}

Future<void> _resume(WidgetTester tester) async {
  for (final state in [
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
    AppLifecycleState.hidden,
    AppLifecycleState.inactive,
    AppLifecycleState.resumed,
  ]) {
    tester.binding.handleAppLifecycleStateChanged(state);
  }
  await tester.pumpAndSettle();
}

void main() {
  group('gợi ý', () {
    testWidgets('AC-T191-1: đã cho vị trí thì đọc luôn mức chính xác, có Gần bạn, không hỏi gì', (tester) async {
      final rig = _Rig();
      await rig.open(tester, allowed: true);
      expect(find.text('Bạn đang ở đâu?'), findsOneWidget);
      expect(find.byType(CheckinPhotoStrip), findsOneWidget);
      expect(find.text(_today), findsOneWidget);
      expect(find.text(_nearby), findsOneWidget);
      expect(find.text('180 m'), findsOneWidget);
      expect(find.text(_use), findsNothing);
      expect(find.text(_approximate), findsNothing);
      expect(rig.location.reads, [LocationPrecision.high]);
      expect(rig.location.requests, 0);
      expect(rig.repo.suggested, [_here]);
    });

    testWidgets('TC-T191-7: nơi đã có ở hôm nay thì không lặp ở Gần bạn', (tester) async {
      final rig = _Rig();
      rig.repo.suggestions = (_) => CheckinSuggestions(
        today: [checkinPlace('a')],
        nearby: [checkinPlace('a'), checkinPlace('b')],
      );
      await rig.open(tester, allowed: true);
      expect(find.text('Nơi a'), findsOneWidget);
      expect(find.text('Nơi b'), findsOneWidget);
      expect(tester.getTopLeft(find.text('Nơi a')).dy, lessThan(tester.getTopLeft(find.text(_nearby)).dy));
    });

    testWidgets('TC-T191-8: không đọc được vị trí thì vẫn có gợi ý, có câu báo, bấm lại được', (tester) async {
      final rig = _Rig();
      await rig.open(tester, allowed: true, arrange: (l) => l.point = null);
      expect(rig.repo.suggested, [null]);
      expect(find.text(_unreadable), findsOneWidget);
      expect(find.text('Bảo tàng Chăm'), findsOneWidget);

      rig.location.point = _here;
      await _tap(tester, _use);
      expect(rig.location.requests, 0, reason: 'đã có quyền thì chỉ đọc lại');
      expect(find.text(_unreadable), findsNothing);
      expect(find.text(_use), findsNothing);
      expect(find.text(_nearby), findsOneWidget);
    });

    testWidgets('thiếu địa chỉ thì ghi thành phố, thiếu khoảng cách thì ẩn; icon theo loại', (tester) async {
      final rig = _Rig();
      rig.repo.suggestions = (_) => CheckinSuggestions(
        today: [
          checkinPlace('a', address: null, type: CheckinPlaceType.dining),
          checkinPlace('b', type: CheckinPlaceType.other),
        ],
        nearby: const [],
      );
      await rig.open(tester);
      expect(find.text('Đà Nẵng'), findsOneWidget);
      expect(find.textContaining(' m'), findsNothing);
      expect(find.byIcon(AppIcons.forkKnife), findsOneWidget);
      expect(find.byIcon(AppIcons.mapPin), findsOneWidget);
    });

    testWidgets('trình đọc màn hình đọc liền tên, địa chỉ, khoảng cách', (tester) async {
      final handle = tester.ensureSemantics();
      await _Rig().open(tester, allowed: true);
      expect(find.bySemanticsLabel('Mì Quảng Bà Mua, 1 Bạch Đằng, cách 180 m'), findsOneWidget);
      handle.dispose();
    });
  });

  group('vị trí', () {
    testWidgets('TC-T191-10: chưa cho vị trí thì không xin quyền, có chip, ẩn Gần bạn', (tester) async {
      final rig = _Rig();
      await rig.open(tester);
      expect(rig.location.requests, 0);
      expect(rig.location.reads, isEmpty);
      expect(find.text(_use), findsOneWidget);
      expect(find.text(_today), findsOneWidget);
      expect(find.text(_nearby), findsNothing);
    });

    testWidgets('TC-T191-11: Tiếp tục, được cấp chính xác thì tải lại', (tester) async {
      final rig = _Rig();
      await rig.open(tester);
      await _tap(tester, _use);
      expect(find.text('Cho phép dùng vị trí'), findsOneWidget);
      expect(
        find.text(
          'Travel Connect dùng vị trí để gợi ý nơi gần bạn và xác nhận bạn đang ở đó. '
          'Vị trí gửi lên máy chủ lúc bạn chọn nơi và đăng bài, không được lưu lại. '
          'Bản đồ do Vietmap cung cấp nên Vietmap biết khu vực bạn đang đứng.',
        ),
        findsOneWidget,
      );
      expect(rig.location.requests, 0);
      await _tap(tester, 'Tiếp tục');
      expect(rig.location.requests, 1);
      expect(rig.repo.suggested, [null, _here]);
      expect(find.text('180 m'), findsOneWidget);
      expect(find.text(_use), findsNothing);
    });

    testWidgets('Để sau: không xin quyền', (tester) async {
      final rig = _Rig();
      await rig.open(tester);
      await _tap(tester, _use);
      await _tap(tester, 'Để sau');
      expect(rig.location.requests, 0);
      expect(find.text(_use), findsOneWidget);
    });

    testWidgets('hộp quyền làm app tạm dừng rồi chạy lại: chỉ tải lại một lần', (tester) async {
      final rig = _Rig();
      await rig.open(tester, arrange: (l) => l.requestGate = Completer());
      await _allow(tester);
      rig.location.requestGate!.complete();
      await _resume(tester);
      expect(rig.repo.suggested, [null, _here]);
    });

    testWidgets('TC-T191-12: gần đúng thì báo, nâng lên chính xác thì hết báo và tải lại', (tester) async {
      final rig = _Rig();
      await rig.open(tester, arrange: (l) => l.preciseAfterRequest = false);
      await _allow(tester);
      expect(find.text(_approximate), findsOneWidget);
      expect(find.text(_nearby), findsOneWidget);
      expect(rig.repo.suggested, [null, _here]);

      rig.location.preciseAfterRequest = true;
      await _tap(tester, _usePrecise);
      expect(rig.location.requests, 2);
      expect(find.text(_approximate), findsNothing);
      expect(rig.repo.suggested, [null, _here, _here]);
    });

    testWidgets('TC-T191-20: nâng không được thì mở Cài đặt; đổi mức rồi quay lại thì tải lại', (tester) async {
      final rig = _Rig();
      await rig.open(tester, allowed: true, arrange: (l) => l.precise = false);
      expect(find.text(_approximate), findsOneWidget);
      await _tap(tester, _usePrecise);
      expect(find.text(_approximate), findsOneWidget);
      expect(find.text(_usePrecise), findsNothing);
      expect(rig.repo.suggested, hasLength(1), reason: 'mức chưa đổi thì không tải lại');

      await _tap(tester, _settings);
      expect(rig.location.settingsOpened, 1);
      await _resume(tester);
      expect(find.text(_approximate), findsOneWidget);
      expect(rig.repo.suggested, hasLength(1));

      rig.location.precise = true;
      await _resume(tester);
      expect(find.text(_approximate), findsNothing);
      expect(rig.repo.suggested, hasLength(2));
    });

    testWidgets('bấm hai lần trước khi hộp quyền hiện: xin một lần, chưa đổi thành Mở Cài đặt', (tester) async {
      final rig = _Rig();
      await rig.open(tester, allowed: true, arrange: (l) => l.precise = false);
      rig.location.requestGate = Completer();
      await _tap(tester, _usePrecise);
      await _tap(tester, _usePrecise);
      expect(rig.location.requests, 1);
      expect(find.text(_settings), findsNothing);
    });

    testWidgets('không đọc được, rồi máy tắt định vị: bấm chip thì báo ngay', (tester) async {
      final rig = _Rig();
      await rig.open(tester, allowed: true, arrange: (l) => l.point = null);
      rig.location.access = LocationAccess.serviceDisabled;
      await _tap(tester, _use);
      expect(find.text(_serviceOff), findsOneWidget);
    });

    testWidgets('ngừng dùng vị trí ở nơi khác trong app: bỏ Gần bạn, hiện lại chip', (tester) async {
      final rig = _Rig();
      await rig.open(tester, allowed: true);
      rig.container.read(locationConsentProvider.notifier).set(false);
      await tester.pumpAndSettle();
      expect(find.text(_nearby), findsNothing);
      expect(find.text(_use), findsOneWidget);
    });

    for (final (name, access, text, hasSettings) in [
      ('từ chối', LocationAccess.denied, _notAllowed, false),
      ('từ chối hẳn', LocationAccess.deniedForever, _notAllowed, true),
      ('máy tắt định vị', LocationAccess.serviceDisabled, _serviceOff, false),
    ]) {
      testWidgets('TC-T191-13: $name', (tester) async {
        final rig = _Rig();
        rig.repo.found['cham'] = [checkinPlace('c', name: 'Tháp Chàm')];
        await rig.open(tester, arrange: (l) => l.requestAccess = access);
        await _allow(tester);
        expect(find.text(text), findsOneWidget);
        expect(find.text(_settings), hasSettings ? findsOneWidget : findsNothing);
        expect(find.text(_use), findsOneWidget);
        if (hasSettings) {
          await _tap(tester, _settings);
          expect(rig.location.settingsOpened, 1);
        }
        await _type(tester, 'cham');
        await tester.pumpAndSettle();
        expect(find.text('Tháp Chàm'), findsOneWidget);
      });
    }
  });

  group('tìm', () {
    testWidgets('TC-T191-5: gõ liền thì tìm một lần; một ký tự thì vẫn là gợi ý', (tester) async {
      final rig = _Rig();
      await rig.open(tester);
      for (final text in ['m', 'mì', 'mì q']) {
        await tester.enterText(find.byType(TextField), text);
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(rig.repo.searched, isEmpty);
      await tester.pump(const Duration(milliseconds: 300));
      expect([for (final s in rig.repo.searched) s.query], ['mì q']);
      await tester.pumpAndSettle();

      await _type(tester, 'm');
      await tester.pumpAndSettle();
      expect(rig.repo.searched, hasLength(1));
      expect(find.text(_today), findsOneWidget);
    });

    testWidgets('TC-T191-6: kết quả của chữ cũ về muộn thì bỏ', (tester) async {
      final rig = _Rig();
      rig.repo
        ..found['mì'] = [checkinPlace('m', name: 'Mì Quảng')]
        ..found['bún'] = [checkinPlace('b', name: 'Bún chả cá')]
        ..searchGates['mì'] = Completer();
      await rig.open(tester);
      await _type(tester, 'mì');
      await _type(tester, 'bún');
      await tester.pumpAndSettle();
      rig.repo.searchGates['mì']!.complete();
      await tester.pumpAndSettle();
      expect(find.text('Bún chả cá'), findsOneWidget);
      expect(find.text('Mì Quảng'), findsNothing);
    });

    testWidgets('nút xoá chữ đưa về gợi ý, không tải lại gợi ý', (tester) async {
      final rig = _Rig();
      rig.repo.found['mì'] = [checkinPlace('m', name: 'Mì Quảng')];
      await rig.open(tester);
      await _type(tester, ' mì ');
      await tester.pumpAndSettle();
      expect(rig.repo.searched.single.query, 'mì');
      expect(find.text('Mì Quảng'), findsOneWidget);
      await tester.tap(find.byTooltip('Xoá chữ đang tìm'));
      await tester.pumpAndSettle();
      expect(find.text(_today), findsOneWidget);
      expect(rig.repo.suggested, hasLength(1));
    });

    testWidgets('vị trí về sau khi đã tìm: tìm lại để kết quả có khoảng cách', (tester) async {
      final rig = _Rig();
      await rig.open(tester, allowed: true, arrange: (l) => l.currentGate = Completer(), settle: false);
      await _type(tester, 'mì');
      expect(rig.repo.searched.single.near, isNull);
      rig.location.currentGate!.complete();
      await tester.pumpAndSettle();
      expect([for (final s in rig.repo.searched) s.near], [null, _here]);
    });

    testWidgets('vị trí về lúc đang chờ dừng gõ: chỉ tìm một lần, đã có vị trí', (tester) async {
      final rig = _Rig();
      await rig.open(tester, allowed: true, arrange: (l) => l.currentGate = Completer(), settle: false);
      await tester.enterText(find.byType(TextField), 'mì');
      await tester.pump(const Duration(milliseconds: 100));
      rig.location.currentGate!.complete();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
      expect([for (final s in rig.repo.searched) s.near], [_here]);
    });

    testWidgets('tìm lại vì có vị trí mà lỗi thì giữ kết quả đang hiện', (tester) async {
      final rig = _Rig();
      rig.repo.found['mì'] = [checkinPlace('m', name: 'Mì Quảng')];
      await rig.open(tester, allowed: true, arrange: (l) => l.currentGate = Completer(), settle: false);
      await _type(tester, 'mì');
      rig.repo.searchReplies.add(const Err(ServerFailure()));
      rig.location.currentGate!.complete();
      await tester.pumpAndSettle();
      expect(rig.repo.searched, hasLength(2));
      expect(find.text('Mì Quảng'), findsOneWidget);
    });

    testWidgets('TC-T191-15: không có kết quả', (tester) async {
      await _Rig().open(tester);
      await _type(tester, 'zzz');
      await tester.pumpAndSettle();
      expect(find.text('Không tìm thấy nơi nào tên “zzz”.'), findsOneWidget);
      expect(find.text('Chỉ check-in được nơi đã có trong ứng dụng.'), findsOneWidget);
      expect(find.textContaining('Dùng “'), findsNothing);
    });

    testWidgets('có kết quả thì trình đọc màn hình đọc số kết quả', (tester) async {
      final handle = tester.ensureSemantics();
      final rig = _Rig();
      rig.repo.found['mì'] = [checkinPlace('a'), checkinPlace('b')];
      await rig.open(tester);
      await _type(tester, 'mì');
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(find.bySemanticsLabel('2 kết quả')),
        isSemantics(label: '2 kết quả', isLiveRegion: true),
      );
      handle.dispose();
    });
  });

  group('TC-T191-14 · bốn trạng thái', () {
    testWidgets('đang tải gợi ý, đang tìm: khung chờ, ô tìm vẫn gõ được', (tester) async {
      final rig = _Rig()..repo.suggestGate = Completer();
      rig.repo.searchGates['mì'] = Completer();
      await rig.open(tester, settle: false);
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(Skeleton), findsOneWidget);
      await _type(tester, 'mì');
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(Skeleton), findsOneWidget);
      expect(rig.repo.searched, hasLength(1));
    });

    testWidgets('không có gợi ý: câu mời tìm, vẫn có chip vị trí', (tester) async {
      final rig = _Rig()..repo.suggestions = (_) => const CheckinSuggestions(today: [], nearby: []);
      await rig.open(tester);
      expect(find.text(_noSuggestions), findsOneWidget);
      expect(find.text(_use), findsOneWidget);
    });

    for (final isPrecise in [true, false]) {
      testWidgets('BUG-059: có vị trí (chính xác: $isPrecise) mà quanh đó không có nơi nào thì nói rõ', (tester) async {
        final rig = _Rig()..repo.suggestions = (_) => const CheckinSuggestions(today: [], nearby: []);
        await rig.open(tester, allowed: true, arrange: (l) => l.precise = isPrecise);
        expect(rig.repo.suggested, [_here]);
        expect(find.text(_nothingNearby), findsOneWidget);
        expect(find.text(_noSuggestions), findsNothing);
        expect(find.text(_unreadable), findsNothing);
      });
    }

    testWidgets('BUG-059: có lịch hôm nay ở xa, không có nơi gần thì mục Gần bạn nói rõ', (tester) async {
      final rig = _Rig();
      rig.repo.suggestions = (_) => CheckinSuggestions(
        today: [checkinPlace('xa', distanceMeters: 65900), checkinPlace('thiếu toạ độ')],
        nearby: const [],
      );
      await rig.open(tester, allowed: true);
      expect(find.text('65,9 km'), findsOneWidget);
      expect(find.text(_nearby), findsOneWidget);
      expect(find.text(_nothingNearby), findsOneWidget);
      expect(tester.getTopLeft(find.text(_nothingNearby)).dy, greaterThan(tester.getTopLeft(find.text(_nearby)).dy));
    });

    testWidgets('BUG-059: nơi gần duy nhất đã có ở lịch hôm nay thì không báo thiếu', (tester) async {
      final rig = _Rig();
      rig.repo.suggestions = (_) => CheckinSuggestions(
        today: [checkinPlace('a', distanceMeters: 180)],
        nearby: [checkinPlace('a', distanceMeters: 180)],
      );
      await rig.open(tester, allowed: true);
      expect(find.text('180 m'), findsOneWidget);
      expect(find.text(_nearby), findsNothing);
      expect(find.text(_nothingNearby), findsNothing);
    });

    testWidgets('BUG-059: không đọc được vị trí mà có lịch hôm nay thì không nói về nơi gần', (tester) async {
      final rig = _Rig();
      await rig.open(tester, allowed: true, arrange: (l) => l.point = null);
      expect(find.text(_unreadable), findsOneWidget);
      expect(find.text(_nearby), findsNothing);
      expect(find.text(_nothingNearby), findsNothing);
    });

    testWidgets('BUG-059: toạ độ đổi mà chưa hỏi lại được thì không nói về nơi gần', (tester) async {
      final rig = _Rig();
      rig.repo.suggestions = (_) => CheckinSuggestions(
        today: [checkinPlace('xa', distanceMeters: 65900)],
        nearby: const [],
      );
      await rig.open(tester, allowed: true);
      expect(find.text(_nothingNearby), findsOneWidget);
      rig.now = rig.now.add(const Duration(minutes: 3));
      rig.location.point = const GeoPoint(16.08, 108.23);
      rig.repo.suggestGate = Completer();
      await _resume(tester);
      expect(find.text('Nơi xa'), findsOneWidget);
      expect(find.text(_nothingNearby), findsNothing);
      rig.repo.suggestGate!.complete();
      await tester.pumpAndSettle();
      expect(find.text(_nothingNearby), findsOneWidget);
    });

    testWidgets('BUG-059: không đọc được vị trí và không có gợi ý thì giữ câu mời tìm', (tester) async {
      final rig = _Rig()..repo.suggestions = (_) => const CheckinSuggestions(today: [], nearby: []);
      await rig.open(tester, allowed: true, arrange: (l) => l.point = null);
      expect(find.text(_unreadable), findsOneWidget);
      expect(find.text(_noSuggestions), findsOneWidget);
      expect(find.text(_nothingNearby), findsNothing);
    });

    for (final (name, failure, text) in <(String, Failure, String)>[
      ('lỗi máy chủ', const ServerFailure(), _serverError),
      ('mất mạng', const OfflineFailure(), _offline),
    ]) {
      testWidgets('$name khi gợi ý, khi tìm: Thử lại', (tester) async {
        final rig = _Rig();
        rig.repo.suggestReplies.add(Err(failure));
        rig.repo.searchReplies.add(Err(failure));
        rig.repo.found['mì'] = [checkinPlace('m', name: 'Mì Quảng')];
        await rig.open(tester);
        expect(find.text(text), findsOneWidget);
        await _type(tester, 'mì');
        await tester.pumpAndSettle();
        expect(find.text(text), findsOneWidget);
        await _tap(tester, _retry);
        expect(find.text('Mì Quảng'), findsOneWidget);
        await tester.tap(find.byTooltip('Xoá chữ đang tìm'));
        await tester.pumpAndSettle();
        await _tap(tester, _retry);
        expect(find.text(_today), findsOneWidget);
      });
    }
  });

  testWidgets('TC-T191-16: chọn nơi rồi quay lại thì chữ và kết quả còn nguyên', (tester) async {
    final rig = _Rig();
    rig.repo.found['mì'] = [checkinPlace('m', name: 'Mì Quảng', distanceMeters: 420)];
    await rig.open(tester, allowed: true);
    await _type(tester, 'mì');
    await tester.pumpAndSettle();
    await _tap(tester, 'Mì Quảng');
    expect(find.text('bước 3'), findsOneWidget);
    expect((rig.picked.single.place.id, rig.picked.single.place.distanceMeters), ('m', 420));
    expect(rig.picked.single.location, _here);

    Navigator.pop(tester.element(find.text('bước 3')));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextField, 'mì'), findsOneWidget);
    expect(find.text('Mì Quảng'), findsOneWidget);
    expect(rig.repo.searched, hasLength(1));
    expect(rig.repo.suggested, hasLength(1));
  });

  group('chọn nơi lúc còn đang đọc vị trí', () {
    Future<_Rig> pickWhileReading(WidgetTester tester) async {
      final rig = _Rig();
      rig.repo.found['mì'] = [checkinPlace('m', name: 'Mì Quảng')];
      await rig.open(tester, allowed: true, arrange: (l) => l.currentGate = Completer(), settle: false);
      await _type(tester, 'mì');
      await tester.tap(find.text('Mì Quảng'));
      await tester.pump();
      expect(rig.picked, isEmpty);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      rig.repo.found['mì'] = [checkinPlace('m', name: 'Mì Quảng', distanceMeters: 420)];
      return rig;
    }

    testWidgets('đợi đọc xong rồi mới sang bước 3, có khoảng cách và toạ độ', (tester) async {
      final rig = await pickWhileReading(tester);
      rig.location.currentGate!.complete();
      await tester.pumpAndSettle();
      expect((rig.picked.single.place.distanceMeters, rig.picked.single.location), (420, _here));
      Navigator.pop(tester.element(find.text('bước 3')));
      await tester.pumpAndSettle();
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('không đọc được thì vẫn sang bước 3', (tester) async {
      final rig = await pickWhileReading(tester);
      rig.location
        ..point = null
        ..currentGate!.complete();
      await tester.pumpAndSettle();
      expect((rig.picked.single.place.id, rig.picked.single.location), ('m', null));
    });

    testWidgets('sửa chữ thì thôi, không tự sang bước 3', (tester) async {
      final rig = await pickWhileReading(tester);
      await _type(tester, 'bún');
      rig.location.currentGate!.complete();
      await tester.pumpAndSettle();
      expect(rig.picked, isEmpty);
    });
  });

  testWidgets('gợi ý còn đang tải mà đã tìm ra nơi: bấm là sang bước 3 ngay', (tester) async {
    final rig = _Rig()..repo.suggestGate = Completer();
    rig.repo.found['mì'] = [checkinPlace('m', name: 'Mì Quảng')];
    await rig.open(tester, settle: false);
    await _type(tester, 'mì');
    await _tap(tester, 'Mì Quảng');
    expect(rig.picked, hasLength(1));
  });

  testWidgets('lượt tìm lại của chữ cũ còn treo: nơi của chữ mới bấm là sang bước 3 ngay', (tester) async {
    final rig = _Rig();
    rig.repo.found['mì'] = [checkinPlace('m', name: 'Mì Quảng')];
    rig.repo.found['bún'] = [checkinPlace('b', name: 'Bún chả cá', distanceMeters: 90)];
    await rig.open(tester, allowed: true, arrange: (l) => l.currentGate = Completer(), settle: false);
    await _type(tester, 'mì');
    rig.repo.searchGates['mì'] = Completer();
    rig.location.currentGate!.complete();
    await tester.pump();
    await _type(tester, 'bún');
    await _tap(tester, 'Bún chả cá');
    expect((rig.picked.single.place.distanceMeters, rig.picked.single.location), (90, _here));
  });

  group('app hiện lại', () {
    testWidgets('lượt đọc dở từ trước khi khoá máy về muộn: bỏ, đợi lượt đọc mới', (tester) async {
      final rig = _Rig();
      final old = Completer<void>();
      rig.repo.found['mì'] = [checkinPlace('m', name: 'Mì Quảng')];
      await rig.open(tester, allowed: true, arrange: (l) => l.currentGate = old, settle: false);
      await _type(tester, 'mì');
      await tester.tap(find.text('Mì Quảng'));
      await tester.pump();
      rig.now = rig.now.add(const Duration(minutes: 3));
      rig.location
        ..currentGate = null
        ..checkGate = Completer();
      for (final state in [AppLifecycleState.inactive, AppLifecycleState.resumed]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      final point = rig.location.point;
      rig.location.point = null;
      old.complete();
      await tester.pump();
      await tester.pump();
      expect(rig.picked, isEmpty);
      rig.location
        ..point = point
        ..checkGate!.complete();
      await tester.pumpAndSettle();
      expect(rig.picked.single.location, _here);
    });

    testWidgets('bấm ngay lúc app hiện lại, nơi rời Gần bạn: vẫn sang bước 3, không mang khoảng cách cũ', (tester) async {
      final rig = _Rig();
      await rig.open(tester, allowed: true);
      rig.now = rig.now.add(const Duration(minutes: 3));
      const there = GeoPoint(16.08, 108.23);
      rig.location
        ..point = there
        ..checkGate = Completer();
      rig.repo.suggestions = (_) => CheckinSuggestions(today: [checkinPlace('t1')], nearby: const []);
      await _resume(tester);
      await tester.tap(find.text('Mì Quảng Bà Mua'));
      await tester.pump();
      expect(rig.picked, isEmpty);
      rig.location.checkGate!.complete();
      await tester.pumpAndSettle();
      final picked = rig.picked.single;
      expect((picked.place.id, picked.place.distanceMeters, picked.location), ('n1', null, there));
    });

    testWidgets('toạ độ đọc đã quá 2 phút thì đọc lại êm; chưa tới thì thôi', (tester) async {
      final rig = _Rig();
      await rig.open(tester, allowed: true);
      rig.now = rig.now.add(const Duration(seconds: 119));
      await _resume(tester);
      expect(rig.location.reads, hasLength(1));

      const there = GeoPoint(16.08, 108.23);
      rig.now = rig.now.add(const Duration(seconds: 1));
      rig.location
        ..point = there
        ..currentGate = Completer();
      await _resume(tester);
      expect(rig.location.reads, hasLength(2));
      expect(find.text('Mì Quảng Bà Mua'), findsOneWidget, reason: 'danh sách đang có vẫn hiện');
      rig.location.currentGate!.complete();
      await tester.pumpAndSettle();
      expect(rig.repo.suggested, [_here, there]);
      await _tap(tester, 'Mì Quảng Bà Mua');
      expect(rig.picked.single.location, there);
    });

    testWidgets('đọc lại êm mà tải gợi ý lỗi thì giữ danh sách cũ', (tester) async {
      final rig = _Rig();
      await rig.open(tester, allowed: true);
      rig.now = rig.now.add(const Duration(minutes: 3));
      rig.repo.suggestReplies.add(const Err(OfflineFailure()));
      await _resume(tester);
      expect(rig.repo.suggested, hasLength(2));
      expect(find.text('Mì Quảng Bà Mua'), findsOneWidget);
      expect(find.text(_offline), findsNothing);
    });

    testWidgets('hộp quyền bị huỷ, plugin không trả lời: xin lại được', (tester) async {
      final rig = _Rig();
      await rig.open(tester, arrange: (l) => l.requestGate = Completer());
      await _allow(tester);
      await _resume(tester);
      rig.location.requestGate = null;
      await _allow(tester);
      expect(rig.location.requests, 2);
      expect(find.text(_nearby), findsOneWidget);
    });
  });

  group('khoảng cách đo từ toạ độ cũ', () {
    const there = GeoPoint(16.08, 108.23);

    /// Mở màn, đi chỗ khác, 3 phút sau quay lại app.
    Future<void> move(WidgetTester tester, _Rig rig) async {
      rig.now = rig.now.add(const Duration(minutes: 3));
      rig.location.point = there;
      await _resume(tester);
    }

    testWidgets('tải lại gợi ý lỗi: giữ nơi, bỏ khoảng cách', (tester) async {
      final rig = _Rig();
      await rig.open(tester, allowed: true);
      rig.repo.suggestReplies.add(const Err(OfflineFailure()));
      await move(tester, rig);
      expect(find.text('180 m'), findsNothing);
      await _tap(tester, 'Mì Quảng Bà Mua');
      final picked = rig.picked.single;
      expect((picked.place.distanceMeters, picked.location), (null, there));
      expect(picked.place.isDistanceKnown, isFalse);
    });

    testWidgets('tìm lại lỗi: giữ kết quả, bỏ khoảng cách', (tester) async {
      final rig = _Rig();
      rig.repo.found['mì'] = [checkinPlace('m', name: 'Mì Quảng', distanceMeters: 420)];
      await rig.open(tester, allowed: true);
      await _type(tester, 'mì');
      expect(find.text('420 m'), findsOneWidget);
      rig.repo.searchReplies.add(const Err(ServerFailure()));
      await move(tester, rig);
      expect(find.text('420 m'), findsNothing);
      await _tap(tester, 'Mì Quảng');
      final picked = rig.picked.single;
      expect((picked.place.distanceMeters, picked.location), (null, there));
      expect(picked.place.isDistanceKnown, isFalse);
    });

    testWidgets('xoá chữ lúc gợi ý còn tải lại: nơi vừa bấm đợi khoảng cách mới', (tester) async {
      final rig = _Rig();
      rig.repo.found['mì'] = [checkinPlace('m', name: 'Mì Quảng', distanceMeters: 420)];
      await rig.open(tester, allowed: true);
      await _type(tester, 'mì');
      rig.repo.suggestions = (_) => CheckinSuggestions(
        today: const [],
        nearby: [checkinPlace('n1', name: 'Mì Quảng Bà Mua', distanceMeters: 1500)],
      );
      rig.repo.suggestGate = Completer();
      rig.repo.searchGates['mì'] = Completer();
      await move(tester, rig);
      await tester.tap(find.byTooltip('Xoá chữ đang tìm'));
      await tester.pump();
      await tester.tap(find.text('Mì Quảng Bà Mua'));
      await tester.pump();
      rig.repo.searchGates['mì']!.complete();
      await tester.pump();
      expect(rig.picked, isEmpty);
      rig.repo.suggestGate!.complete();
      await tester.pumpAndSettle();
      final picked = rig.picked.single;
      expect((picked.place.distanceMeters, picked.location), (1500, there));
      expect(picked.place.isDistanceKnown, isTrue);
    });

    testWidgets('có toạ độ mà danh sách tải quá 5 giây: sang bước 3, chưa biết khoảng cách', (tester) async {
      final rig = _Rig();
      await rig.open(tester, allowed: true);
      rig.repo.suggestGate = Completer();
      await move(tester, rig);
      await tester.tap(find.text('Mì Quảng Bà Mua'));
      await tester.pump(const Duration(seconds: 4));
      expect(rig.picked, isEmpty);
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      final picked = rig.picked.single;
      expect((picked.place.distanceMeters, picked.location), (null, there));
      expect(picked.place.isDistanceKnown, isFalse);
      rig.repo.suggestGate!.complete();
      await tester.pumpAndSettle();
      expect(rig.picked, hasLength(1));
    });

    testWidgets('nơi thiếu toạ độ: đã đo mà không có khoảng cách', (tester) async {
      final rig = _Rig();
      await rig.open(tester, allowed: true);
      await _tap(tester, 'Bảo tàng Chăm');
      final picked = rig.picked.single;
      expect((picked.place.distanceMeters, picked.location), (null, _here));
      expect(picked.place.isDistanceKnown, isTrue);
    });
  });

  group('hết phiên', () {
    testWidgets('đang chờ dừng gõ: ô chữ trống, không gửi chữ đã gõ', (tester) async {
      final rig = _Rig();
      await rig.open(tester);
      await tester.enterText(find.byType(TextField), 'mì');
      rig.container.invalidate(communitySessionProvider);
      await tester.pumpAndSettle(const Duration(seconds: 1));
      expect(tester.widget<TextField>(find.byType(TextField)).controller!.text, isEmpty);
      expect(rig.repo.searched, isEmpty);
      expect(find.text(_today), findsOneWidget);
    });

    testWidgets('đang tìm: kết quả của người trước về sau bị bỏ', (tester) async {
      final rig = _Rig();
      rig.repo.found['mì'] = [checkinPlace('m', name: 'Mì Quảng')];
      rig.repo.searchGates['mì'] = Completer();
      await rig.open(tester);
      await _type(tester, 'mì');
      rig.container.invalidate(communitySessionProvider);
      await tester.pumpAndSettle();
      rig.repo.searchGates['mì']!.complete();
      await tester.pumpAndSettle();
      expect(find.text('Mì Quảng'), findsNothing);
      expect(find.text(_today), findsOneWidget);
    });

    testWidgets('đang đọc vị trí: toạ độ đọc cho người trước bị bỏ', (tester) async {
      final rig = _Rig();
      final old = Completer<void>();
      await rig.open(tester, allowed: true, arrange: (l) => l.currentGate = old, settle: false);
      rig.location.currentGate = Completer();
      rig.container.invalidate(communitySessionProvider);
      await tester.pump();
      await tester.pump();
      old.complete();
      await tester.pump();
      await tester.pump();
      expect(rig.repo.suggested, isEmpty);
      rig.location.currentGate!.complete();
      await tester.pumpAndSettle();
      expect(rig.repo.suggested, [_here]);
    });
  });

  testWidgets('tấm giải thích ở 360 × 640, chữ 130%: không tràn', (tester) async {
    await _Rig().open(tester, size: const Size(360, 640), textScale: 1.3);
    await _tap(tester, _use);
    expect(tester.takeException(), isNull);
    expect(find.text('Tiếp tục'), findsOneWidget);
  });

  testWidgets('TC-T191-17: 360 × 640, chữ 130%, tên dài', (tester) async {
    final handle = tester.ensureSemantics();
    const long = 'Bảo tàng Điêu khắc Chăm và khu trưng bày hiện vật khảo cổ học miền Trung Việt Nam cơ sở hai';
    final rig = _Rig();
    rig.repo.suggestions = (_) => CheckinSuggestions(
      today: [checkinPlace('a', name: long, address: long, distanceMeters: 1250)],
      nearby: const [],
    );
    rig.repo.found['bảo'] = [checkinPlace('b', name: long, address: long, distanceMeters: 12340)];
    await rig.open(
      tester,
      allowed: true,
      arrange: (l) => l.precise = false,
      size: const Size(360, 640),
      textScale: 1.3,
    );
    expect(tester.takeException(), isNull);
    expect(tester.widget<Text>(find.text(long).first).maxLines, 2);
    expect(tester.getSize(find.bySemanticsLabel(RegExp('^Bảo tàng'))).height, greaterThanOrEqualTo(48));
    expect(
      tester.getSize(find.ancestor(of: find.text(_usePrecise), matching: find.byType(TextButton))).height,
      greaterThanOrEqualTo(48),
    );
    await _type(tester, 'bảo');
    await tester.pumpAndSettle();
    expect(find.text('12,3 km'), findsOneWidget);
    expect(tester.takeException(), isNull);
    handle.dispose();
  });

  testWidgets('đóng màn khi đang đọc vị trí, đang chờ tìm: không lỗi', (tester) async {
    final rig = _Rig();
    await rig.open(tester, allowed: true, arrange: (l) => l.currentGate = Completer(), settle: false);
    await tester.enterText(find.byType(TextField), 'mì');
    final navigator = Navigator.of(tester.element(find.byType(CheckinPlaceScreen)));
    unawaited(
      navigator.pushReplacement(
        PageRouteBuilder<void>(transitionDuration: Duration.zero, pageBuilder: (_, _, _) => const Scaffold()),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1));
    expect(find.byType(CheckinPlaceScreen), findsNothing);
    rig.location.currentGate!.complete();
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
    expect(rig.repo.suggested, isEmpty);
    expect(rig.repo.searched, isEmpty);
  });
}
