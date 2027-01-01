// TASK-192 · TC-T192-5, 7, 8, 12 → 19, 21: luồng check-in ba bước, viết và đăng (RD-50).
// TASK-194 · AC-T194-3: khung in đúng nơi và ngày của bài.

import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/shell/app_tab_bar.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/design_system/tokens/app_icons.dart';
import 'package:travel_connect/core/location/location_consent.dart';
import 'package:travel_connect/core/location/location_service.dart';
import 'package:travel_connect/core/media/image_sanitizer.dart';
import 'package:travel_connect/core/media/image_source_client.dart';
import 'package:travel_connect/core/media/photo_library.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/data/mock_community_repository.dart';
import 'package:travel_connect/core/shared/community/domain/community_models.dart';
import 'package:travel_connect/core/shared/community/state/community_providers.dart';
import 'package:travel_connect/core/shared/media/domain/media_object.dart';
import 'package:travel_connect/core/shared/media/state/media_upload_controller.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart';
import 'package:travel_connect/features/checkin/data/photo_renderer.dart';
import 'package:travel_connect/features/checkin/domain/checkin_repository.dart';
import 'package:travel_connect/features/checkin/presentation/checkin_form_screen.dart';
import 'package:travel_connect/features/checkin/presentation/checkin_photos_screen.dart';
import 'package:travel_connect/features/checkin/presentation/checkin_place_screen.dart';
import 'package:travel_connect/features/checkin/presentation/widgets/checkin_photo_strip.dart';
import 'package:travel_connect/features/checkin/presentation/widgets/photo_look_bar.dart';
import 'package:travel_connect/features/checkin/state/checkin_places_controller.dart';
import 'package:travel_connect/features/post/presentation/post_screen.dart';
import 'package:travel_connect/features/share/state/trip_share_controller.dart';

import '../../support/fake_checkin_repository.dart';
import '../../support/fake_community_navigator.dart';
import '../../support/fake_image_source.dart';
import '../../support/fake_location_service.dart';
import '../../support/fake_photo_library.dart';

const _post = 'Đăng check-in';
const _discard = 'Bỏ những gì bạn đã nhập?';
const _editPhotos = 'Sửa ảnh';
const _badPhoto = 'Có ảnh chưa dùng được';
const _addCost = 'Ghi chi phí';

final _pixel = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==',
);

/// Bài vừa đăng đọc lại được ở RD-09.
class _Community extends MockCommunityRepository {
  _Community() : super(latency: Duration.zero);

  @override
  Future<Result<FeedPost>> fetchPost(String postId) async => Ok(
    CheckinPost(
      id: postId,
      author: const AuthorRef(accountId: 'toi', displayName: 'Tôi'),
      place: const PostPlace(placeId: 'quan', name: 'Mì Quảng Bà Mua'),
      publishedAt: DateTime.utc(2026, 12, 31, 3),
      isMine: true,
    ),
  );
}

class _Rig {
  final source = FakeImageSource();
  final media = FakeMediaRepository();
  final renderer = FakePhotoRenderer();
  final navigator = FakeCommunityNavigator();
  final repo = FakeCheckinRepository()
    ..suggestions = (near) => CheckinSuggestions(
      today: const [],
      nearby: [
        checkinPlace('quan', name: 'Mì Quảng Bà Mua', type: CheckinPlaceType.dining, distanceMeters: 180),
        checkinPlace('bien', name: 'Biển Mỹ Khê', address: null, distanceMeters: 1300),
      ],
    );
  late ProviderContainer container;

  Future<void> open(
    WidgetTester tester, {
    bool canPostPublicly = true,
    Size size = const Size(360, 780),
    double textScale = 1,
  }) async {
    tester.view.physicalSize = size * 3;
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    container = ProviderContainer(
      overrides: [
        ...communityOverrides(_Community(), navigator),
        imageSourceClientProvider.overrideWithValue(source),
        photoLibraryProvider.overrideWithValue(FakePhotoLibrary()),
        imageSanitizerProvider.overrideWithValue(FakeImageSanitizer(SanitizedImage(_pixel))),
        mediaRepositoryProvider.overrideWithValue(media),
        photoRendererProvider.overrideWithValue(renderer),
        checkinRepositoryProvider.overrideWith((ref) {
          ref.watch(communitySessionProvider);
          return _SessionRepository(repo);
        }),
        checkinClockProvider.overrideWithValue(() => DateTime.utc(2026, 12, 31, 3)),
        locationServiceProvider.overrideWith(
          (ref) => FakeLocationService(ref, point: const GeoPoint(16.0544, 108.2022)),
        ),
        shareLevelsEnabledProvider.overrideWithValue(canPostPublicly),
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
            builder: (context) => Scaffold(
              body: TextButton(onPressed: () => openCheckinFlow(context), child: const Text('màn bắt đầu')),
            ),
          ),
        ),
      ),
    );
    await _tap(tester, find.text('màn bắt đầu'));
  }

  Future<void> choosePhotos(WidgetTester tester, [int count = 1]) async {
    source.many = [for (var i = 0; i < count; i++) '/cache/$i.jpg'];
    await _tap(tester, find.text('Chọn ảnh có sẵn'));
  }

  /// Tới bước 3 với [photos] ảnh và quán ăn ở gần.
  Future<void> openForm(
    WidgetTester tester, {
    int photos = 1,
    String place = 'Mì Quảng Bà Mua',
    bool canPostPublicly = true,
    Size size = const Size(360, 780),
    double textScale = 1,
  }) async {
    await open(tester, canPostPublicly: canPostPublicly, size: size, textScale: textScale);
    await choosePhotos(tester, photos);
    await _tap(tester, find.text('Tiếp ($photos)'));
    await _tap(tester, find.text(place));
    expect(_form, findsOneWidget);
  }

  CheckinDraft get lastDraft => repo.posts.last.draft;
}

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

final _form = find.byType(CheckinFormScreen);
final _story = find.descendant(of: _form, matching: find.byType(TextField));
final _close = find.descendant(of: _form, matching: find.widgetWithIcon(IconButton, AppIcons.x));

Finder _button(String label) => find.widgetWithText(AppButton, label);
Finder _chip(String label) => find.widgetWithText(AppChip, label);

Future<void> _tap(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isNotEmpty) await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Bấm rồi còn quay vòng nên không `pumpAndSettle` được.
Future<void> _tapWhileSending(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

TextEditingController _editor(WidgetTester tester) => tester.widget<TextField>(_story).controller!;

void main() {
  testWidgets('mới vào bước 3: thẻ nơi, dòng vị trí, đăng được ngay', (tester) async {
    final rig = _Rig();
    await rig.openForm(tester);
    expect(find.descendant(of: _form, matching: find.text('Mì Quảng Bà Mua')), findsOneWidget);
    expect(find.descendant(of: _form, matching: find.text('1 Bạch Đằng')), findsOneWidget);
    expect(find.text('Bạn đang ở đây'), findsOneWidget);
    expect(_chip('Hôm nay'), findsOneWidget);
    expect(tester.widget<AppButton>(_button(_post)).onPressed, isNotNull);
  });

  testWidgets('nơi không bán đồ ăn, thiếu địa chỉ, ở xa: không hỏi Đồ ăn, báo trước chưa xác thực', (tester) async {
    final rig = _Rig();
    await rig.openForm(tester, place: 'Biển Mỹ Khê');
    expect(find.text('Địa chỉ: chưa xác định'), findsOneWidget);
    expect(
      find.text('Bạn đang cách địa điểm này 1,3 km. Bài sẽ ghi “Chưa xác thực vị trí”.'),
      findsOneWidget,
    );
    expect(find.text('Giá cả'), findsOneWidget);
    expect(find.text('Đồ ăn'), findsNothing);
  });

  testWidgets('quay lại đổi nơi, sửa ảnh rồi đi tới: chữ, điểm còn nguyên', (tester) async {
    final rig = _Rig();
    await rig.openForm(tester);
    await tester.enterText(_story, 'Ngon');
    await _tap(
      tester,
      find.descendant(of: find.bySemanticsLabel('Giá cả, chưa chấm'), matching: find.byIcon(AppIcons.star)).at(3),
    );
    await _tap(tester, find.text('Mì Quảng Bà Mua').last);
    expect(find.byType(CheckinPlaceScreen), findsOneWidget);
    await _tap(tester, find.text('Biển Mỹ Khê'));
    expect(_editor(tester).text, 'Ngon');

    await _tap(tester, find.text(_editPhotos));
    expect(find.byType(CheckinPhotosScreen), findsOneWidget);
    await _tap(tester, find.text('Tiếp (1)'));
    expect(_form, findsOneWidget);
    expect(find.descendant(of: _form, matching: find.text('Biển Mỹ Khê')), findsOneWidget);
    expect(_editor(tester).text, 'Ngon');
    expect(find.bySemanticsLabel('Giá cả, 4 trên 5'), findsOneWidget);

    // Nút quay lại của máy về bước chọn nơi.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(_form, findsNothing);
    expect(find.byType(CheckinPlaceScreen), findsOneWidget);
  });

  group('TASK-194 · khung in tên nơi, ngày', () {
    /// Hai ảnh, ảnh đầu có khung Thẻ địa điểm.
    Future<void> openWithFrame(WidgetTester tester, _Rig rig) async {
      await rig.open(tester);
      await rig.choosePhotos(tester, 2);
      final view = find.descendant(of: find.byType(CheckinPhotosScreen), matching: find.byType(PhotoLookView));
      expect(tester.widget<PhotoLookView>(view).caption, (place: 'Tên nơi', day: DateTime.utc(2026, 12, 31)));
      await _tap(tester, find.text('Khung ảnh'));
      await _tap(tester, find.text('Thẻ địa điểm'));
    }

    testWidgets('chọn nơi thì dựng; đổi ngày, đổi nơi thì chỉ ảnh có khung dựng lại', (tester) async {
      final rig = _Rig();
      await openWithFrame(tester, rig);
      await _tap(tester, find.text('Tiếp (2)'));
      expect(rig.media.sent, hasLength(1), reason: 'ảnh không khung tải ngay ở bước 1');
      expect(rig.renderer.calls, isEmpty);
      await _tap(tester, find.text('Mì Quảng Bà Mua'));
      expect(rig.renderer.calls.single.caption, (place: 'Mì Quảng Bà Mua', day: DateTime.utc(2026, 12, 31)));

      await _tap(tester, _chip('Hôm nay'));
      await _tap(tester, find.text('Hôm qua'));
      expect(rig.renderer.calls, hasLength(2));
      expect(rig.renderer.calls.last.caption.day, DateTime.utc(2026, 12, 30));

      await _tap(tester, find.text('Mì Quảng Bà Mua').last);
      await _tap(tester, find.text('Biển Mỹ Khê'));
      expect(rig.renderer.calls.last.caption, (place: 'Biển Mỹ Khê', day: DateTime.utc(2026, 12, 30)));
      expect(rig.media.sent, hasLength(4));

      await _tap(tester, _button(_post));
      expect(rig.lastDraft.mediaIds, ['m4', 'm1']);
    });

    testWidgets('bấm đăng khi còn đang dựng thì chờ, xong mới đăng bản cuối', (tester) async {
      final rig = _Rig();
      final gate = rig.renderer.gates[1] = Completer<void>();
      final upload = rig.media.sendGates[_pixel.length] = Completer<void>();
      await openWithFrame(tester, rig);
      for (final label in ['Tiếp (2)', 'Mì Quảng Bà Mua']) {
        await tester.tap(find.text(label));
        for (var i = 0; i < 6; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
      }
      await _tapWhileSending(tester, _button(_post));
      expect(find.text('Đang tải ảnh 1/2'), findsOneWidget);
      expect(rig.repo.posts, isEmpty);
      upload.complete();
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(rig.repo.posts, isEmpty, reason: 'ảnh kia tải xong, ảnh có khung còn đang dựng');
      gate.complete();
      await tester.pumpAndSettle();
      expect(rig.lastDraft.mediaIds, ['m2', 'm1']);
    });
  });

  testWidgets('chấm sao: bấm sao thứ tư, bấm lại thì bỏ, trình đọc màn hình tăng giảm được', (tester) async {
    final handle = tester.ensureSemantics();
    final rig = _Rig();
    await rig.openForm(tester);
    final row = find.bySemanticsLabel(RegExp('^Dịch vụ, '));
    await tester.ensureVisible(row);
    await tester.pumpAndSettle();
    final stars = find.descendant(of: row, matching: find.byIcon(AppIcons.star));
    expect(stars, findsNWidgets(5));
    await _tap(tester, stars.at(3));
    expect(find.bySemanticsLabel('Dịch vụ, 4 trên 5'), findsOneWidget);
    await _tap(tester, find.descendant(of: row, matching: find.byIcon(AppIcons.starFill)).last);
    expect(find.bySemanticsLabel('Dịch vụ, chưa chấm'), findsOneWidget);

    final node = tester.getSemantics(find.bySemanticsLabel('Dịch vụ, chưa chấm'));
    tester.semantics.increase(find.semantics.byLabel(node.label));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Dịch vụ, 1 trên 5'), findsOneWidget);
    tester.semantics.decrease(find.semantics.byLabel('Dịch vụ, 1 trên 5'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Dịch vụ, chưa chấm'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('TC-T192-12: In đậm đoạn đang chọn, Danh sách ở dòng thứ hai', (tester) async {
    final rig = _Rig();
    await rig.openForm(tester);
    await tester.enterText(_story, 'Mì ngon\nđi sớm');
    final editor = _editor(tester)..selection = const TextSelection(baseOffset: 3, extentOffset: 7);
    await tester.pump();
    await _tap(tester, find.byTooltip('In đậm'));
    final bold = <String>[];
    tester.state<EditableTextState>(find.descendant(of: _story, matching: find.byType(EditableText)))
        .buildTextSpan()
        .visitChildren((span) {
          if (span is TextSpan && span.style?.fontWeight == FontWeight.w700) bold.add(span.text!);
          return true;
        });
    expect(bold, ['ngon']);
    expect(editor.text, isNot(contains('*')));

    editor.selection = const TextSelection.collapsed(offset: 10);
    await tester.pump();
    await _tap(tester, find.byTooltip('Danh sách'));
    await _tap(tester, _button(_post));
    expect(rig.lastDraft.story, 'Mì **ngon**\n- đi sớm');
  });

  testWidgets('chưa chạm ô lời kể, bấm In đậm rồi gõ: chữ gửi đi in đậm', (tester) async {
    final rig = _Rig();
    await rig.openForm(tester);
    await _tap(tester, find.byTooltip('In đậm'));
    tester.testTextInput.enterText('ngon');
    await tester.pump();
    await _tap(tester, _button(_post));
    expect(rig.lastDraft.story, '**ngon**');
  });

  testWidgets('TC-T192-13: gõ quá 2.000 ký tự thì không nhận thêm', (tester) async {
    final rig = _Rig();
    await rig.openForm(tester);
    await tester.enterText(_story, 'a' * 2001);
    await tester.pump();
    expect(_editor(tester).text.length, 2000);
    expect(find.text('2000/2000'), findsOneWidget);
  });

  testWidgets('TC-T192-14: chi phí 0, 60000, bỏ', (tester) async {
    final rig = _Rig();
    await rig.openForm(tester);
    await _tap(tester, _chip(_addCost));
    expect(find.text('Ai xem được bài cũng thấy số tiền này.'), findsOneWidget);
    expect(find.text('Bỏ chi phí'), findsNothing);
    final field = find.byType(TextField).last;
    expect(tester.widget<AppButton>(_button('Lưu')).onPressed, isNull);
    await tester.enterText(field, '0');
    await tester.pump();
    expect(tester.widget<AppButton>(_button('Lưu')).onPressed, isNull);
    await tester.enterText(field, '60000');
    await tester.pump();
    expect(find.text('60.000'), findsOneWidget);
    await tester.enterText(field, '10000000001');
    await tester.pump();
    expect(find.text('60.000'), findsOneWidget, reason: 'quá 10 tỉ thì giữ số cũ');
    await _tap(tester, _button('Lưu'));
    await _tap(tester, _chip('60.000 đ'));
    await _tap(tester, _button('Bỏ chi phí'));
    expect(_chip(_addCost), findsOneWidget);
  });

  testWidgets('ô tiền: đọc được nhãn, sửa số ở giữa thì con trỏ ở yên chỗ', (tester) async {
    final semantics = tester.ensureSemantics();
    final rig = _Rig();
    await rig.openForm(tester);
    await _tap(tester, _chip(_addCost));
    final field = find.byType(TextField).last;
    expect(tester.getSemantics(field).label, contains('Bạn đã chi bao nhiêu?'));
    await tester.enterText(field, '1234567');
    // Xoá số 4 trong "1.234.567".
    tester.testTextInput.updateEditingValue(
      const TextEditingValue(text: '1.23.567', selection: TextSelection.collapsed(offset: 4)),
    );
    await tester.pump();
    final editor = tester.widget<TextField>(field).controller!;
    expect((editor.text, editor.selection.baseOffset), ('123.567', 3));
    semantics.dispose();
  });

  testWidgets('bàn phím bật lên sau khi mở tấm chi phí: nút Lưu vẫn ở trên bàn phím', (tester) async {
    final rig = _Rig();
    await rig.openForm(tester, size: const Size(360, 640));
    await _tap(tester, _chip(_addCost));
    tester.view.viewInsets = const FakeViewPadding(bottom: 280 * 3);
    await tester.pumpAndSettle();
    expect(tester.getRect(_button('Lưu')).bottom, lessThanOrEqualTo(640 - 280));
  });

  testWidgets('chọn ngày: hôm nay và 6 ngày trước; ngày đã qua thì đổi dòng vị trí', (tester) async {
    final rig = _Rig();
    await rig.openForm(tester);
    await _tap(tester, _chip('Hôm nay'));
    expect(find.text('Check-in ngày nào?'), findsOneWidget);
    for (final day in ['Hôm qua', '29 thg 12', '28 thg 12', '27 thg 12', '26 thg 12', '25 thg 12']) {
      expect(find.text(day), findsOneWidget, reason: day);
    }
    expect(find.text('24 thg 12'), findsNothing);
    await _tap(tester, find.text('29 thg 12'));
    expect(_chip('29 thg 12'), findsOneWidget);
    expect(find.text('Check-in cho ngày đã qua. Bài sẽ ghi “Chưa xác thực vị trí”.'), findsOneWidget);
    await _tap(tester, _button(_post));
    expect((rig.lastDraft.visitedOn, rig.lastDraft.location), (DateTime.utc(2026, 12, 29), null));
  });

  for (final isPublicOn in [true, false]) {
    testWidgets('TC-T192-15: ai xem được, cờ ${isPublicOn ? 'bật' : 'tắt'}', (tester) async {
      final rig = _Rig();
      await rig.openForm(tester, canPostPublicly: isPublicOn);
      await _tap(tester, _chip('Bạn bè'));
      expect(find.text('Ai xem được bài này?'), findsOneWidget);
      expect(find.text('Người đang theo dõi bạn xem được'), findsOneWidget);
      expect(find.text('Không ai khác thấy bài này'), findsOneWidget);
      expect(find.text('Công khai'), isPublicOn ? findsOneWidget : findsNothing);
      await _tap(tester, find.text(isPublicOn ? 'Công khai' : 'Chỉ mình tôi'));
      expect(_chip(isPublicOn ? 'Công khai' : 'Chỉ mình tôi'), findsOneWidget);
      expect(_button(isPublicOn ? _post : 'Lưu check-in'), findsOneWidget);
    });
  }

  for (final isPrivate in [false, true]) {
    testWidgets('TC-T192-16: đăng mức ${isPrivate ? 'Chỉ mình tôi' : 'Bạn bè'} rồi mở bài', (tester) async {
      final rig = _Rig();
      await rig.openForm(tester);
      if (isPrivate) {
        await _tap(tester, _chip('Bạn bè'));
        await _tap(tester, find.text('Chỉ mình tôi'));
      }
      await tester.tap(_button(isPrivate ? 'Lưu check-in' : _post));
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(rig.lastDraft.visibility, isPrivate ? PostVisibility.private : PostVisibility.followers);
      expect(tester.widget<PostScreen>(find.byType(PostScreen)).postId, 'bai-1');
      expect(find.text(isPrivate ? 'Đã lưu check-in' : 'Đã đăng check-in'), findsOneWidget);

      tester.state<NavigatorState>(find.byType(Navigator).first).pop();
      await tester.pumpAndSettle();
      expect(find.text('màn bắt đầu'), findsOneWidget);
      expect(find.byType(CheckinPhotosScreen, skipOffstage: false), findsNothing);
    });
  }

  group('TC-T192-17: lỗi thì giữ nguyên, bấm lại được', () {
    for (final (name, failure, text) in [
      ('mất mạng', const OfflineFailure(), 'Không có mạng. Bài vẫn còn ở đây, bấm để đăng lại.'),
      ('lỗi máy chủ', const ServerFailure(), 'Đã có lỗi xảy ra. Vui lòng thử lại.'),
      (
        '429',
        const ApiFailure(code: 'COMMON_RATE_LIMITED', messageVi: 'Bạn thao tác quá nhanh.'),
        'Bạn thao tác quá nhanh.',
      ),
    ]) {
      testWidgets(name, (tester) async {
        final rig = _Rig();
        await rig.openForm(tester);
        await tester.enterText(_story, 'Ngon');
        rig.repo.postReplies.add(Err(failure));
        await _tap(tester, _button(_post));
        expect(find.text(text), findsOneWidget);
        expect(_editor(tester).text, 'Ngon');
        await _tap(tester, _button(_post));
        expect(rig.repo.posts.length, 2);
        expect(find.byType(PostScreen), findsOneWidget);
      });
    }

    testWidgets('nơi không còn: "Chọn nơi khác" về bước 2', (tester) async {
      final rig = _Rig();
      await rig.openForm(tester);
      rig.repo.postReplies.add(
        const Err(ApiFailure(code: 'COMMUNITY_PLACE_NOT_FOUND', messageVi: 'Không tìm thấy địa điểm.')),
      );
      await _tap(tester, _button(_post));
      expect(find.text('Không tìm thấy địa điểm.'), findsOneWidget);
      await _tap(tester, find.text('Chọn nơi khác'));
      expect(find.byType(CheckinPlaceScreen), findsOneWidget);
    });
  });

  testWidgets('TC-T192-5: ảnh bị từ chối thì có dòng báo, "Sửa ảnh" về bước 1', (tester) async {
    final rig = _Rig();
    rig.media.completeReplies[_pixel.length] = Ok(
      FakeMediaRepository.media('m1', MediaStatus.rejected, rejection: RejectionReason.moderationFailed),
    );
    await rig.openForm(tester);
    expect(find.text(_badPhoto), findsOneWidget);
    await _tap(tester, _button(_post));
    expect(rig.repo.posts, isEmpty);
    await _tap(tester, find.widgetWithText(SnackBarAction, _editPhotos));
    expect(find.byType(CheckinPhotosScreen), findsOneWidget);
    expect(find.text('Ảnh này không phù hợp quy tắc cộng đồng.'), findsOneWidget);
  });

  testWidgets('TC-T192-7: máy chủ báo mất ảnh thì mời bấm đăng lại', (tester) async {
    final rig = _Rig();
    await rig.openForm(tester);
    rig.repo.postReplies.add(const Err(ApiFailure(code: 'MEDIA_NOT_FOUND', messageVi: 'Không tìm thấy ảnh này.')));
    await _tap(tester, _button(_post));
    expect(find.text('Ảnh đang được tải lại. Hãy bấm đăng lại.'), findsOneWidget);
  });

  testWidgets('TC-T192-8: bài có thể đã đăng thì "Xem" mở trang của mình; ảnh ở bài khác thì "Sửa ảnh"',
      (tester) async {
    final rig = _Rig();
    await rig.openForm(tester);
    rig.repo.postReplies.addAll(const [
      Err(OfflineFailure()),
      Err(ApiFailure(code: 'MEDIA_IN_USE', messageVi: 'Ảnh đang được dùng, không thể xoá ở đây.')),
    ]);
    await _tap(tester, _button(_post));
    await _tap(tester, _button(_post));
    expect(find.text('Bài có thể đã được đăng. Hãy xem ở trang của bạn.'), findsOneWidget);
    await _tap(tester, find.widgetWithText(SnackBarAction, 'Xem'));
    expect(rig.navigator.calls, ['me']);
  });

  testWidgets('TC-T192-8: ảnh nằm trong bài khác', (tester) async {
    final rig = _Rig();
    await rig.openForm(tester);
    rig.repo.postReplies.add(const Err(ApiFailure(code: 'MEDIA_IN_USE', messageVi: 'x')));
    await _tap(tester, _button(_post));
    expect(find.text('Ảnh này đã nằm trong một bài khác.'), findsOneWidget);
    expect(find.widgetWithText(SnackBarAction, _editPhotos), findsOneWidget);
  });

  group('TC-T192-18: đóng luồng', () {
    testWidgets('"Ở lại" thì còn nguyên, "Bỏ" thì đóng cả luồng', (tester) async {
      final rig = _Rig();
      await rig.openForm(tester);
      await tester.enterText(_story, 'Ngon');
      await _tap(tester, _close);
      expect(find.text(_discard), findsOneWidget);
      await _tap(tester, _button('Ở lại'));
      expect(_editor(tester).text, 'Ngon');
      await _tap(tester, _close);
      await _tap(tester, _button('Bỏ'));
      expect(find.text('màn bắt đầu'), findsOneWidget);
      expect(find.byType(CheckinPhotosScreen, skipOffstage: false), findsNothing);
    });

    testWidgets('về bước 1, xoá hết ảnh, đóng thì vẫn hỏi', (tester) async {
      final rig = _Rig();
      await rig.openForm(tester);
      await _tap(tester, find.text(_editPhotos));
      await _tap(tester, find.text('Xoá ảnh này'));
      await _tap(tester, find.widgetWithIcon(IconButton, AppIcons.x));
      expect(find.text(_discard), findsOneWidget);
    });

    testWidgets('chưa nhập gì thì đóng luôn', (tester) async {
      final rig = _Rig();
      await rig.open(tester);
      await _tap(tester, find.widgetWithIcon(IconButton, AppIcons.x));
      expect(find.text(_discard), findsNothing);
      expect(find.text('màn bắt đầu'), findsOneWidget);
    });
  });

  testWidgets('đang chờ ảnh rồi đang đăng: nút quay vòng, các ô khoá, đóng thì hỏi', (tester) async {
    final rig = _Rig();
    final upload = rig.media.sendGates[_pixel.length] = Completer<void>();
    final post = rig.repo.postGate = Completer<void>();
    await rig.open(tester);
    await rig.choosePhotos(tester, 2);
    await tester.tap(find.text('Tiếp (2)'));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.tap(find.text('Mì Quảng Bà Mua'));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await _tapWhileSending(tester, _button(_post));
    expect(_button('Đang tải ảnh 1/2'), findsOneWidget);
    expect(tester.widget<TextField>(_story).readOnly, isTrue);
    expect(tester.widget<AppChip>(_chip('Bạn bè')).onPressed, isNull);

    upload.complete();
    await tester.pump(const Duration(milliseconds: 100));
    expect(_button('Đang đăng bài'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Bài đang được gửi, có thể vẫn được đăng.'), findsOneWidget);

    // Đăng xong trong lúc còn hỏi: đóng luôn hộp hỏi và mở bài.
    post.complete();
    await tester.pump();
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text(_discard), findsNothing);
    expect(find.byType(PostScreen), findsOneWidget);
    expect(rig.repo.posts.length, 1);
  });

  testWidgets('đóng lúc đang đăng: về màn bắt đầu, không mở bài khi máy chủ trả lời sau', (tester) async {
    final rig = _Rig();
    final post = rig.repo.postGate = Completer<void>();
    await rig.openForm(tester);
    await _tapWhileSending(tester, _button(_post));
    await _tapWhileSending(tester, _close);
    await tester.tap(_button('Bỏ'));
    await tester.pumpAndSettle();
    expect(find.text('màn bắt đầu'), findsOneWidget);
    post.complete();
    await tester.pumpAndSettle();
    expect(find.byType(PostScreen), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('TC-T192-19: chạm hai lần nút đăng chỉ gửi một lần', (tester) async {
    final rig = _Rig();
    await rig.openForm(tester);
    final at = tester.getCenter(_button(_post));
    await tester.tapAt(at);
    await tester.tapAt(at);
    await tester.pumpAndSettle();
    expect(rig.repo.posts.length, 1);
    expect(find.byType(PostScreen, skipOffstage: false), findsOneWidget);
  });

  testWidgets('hết phiên thì đóng cả luồng', (tester) async {
    final rig = _Rig();
    await rig.openForm(tester);
    await tester.enterText(_story, 'Ngon');
    rig.container.invalidate(communitySessionProvider);
    await tester.pumpAndSettle();
    expect(find.text('màn bắt đầu'), findsOneWidget);
    expect(find.byType(CheckinPhotosScreen, skipOffstage: false), findsNothing);
  });

  testWidgets('TC-T192-21: 360×640, chữ 130%, bàn phím mở: không tràn, ô chữ và thanh định dạng vẫn thấy',
      (tester) async {
    final rig = _Rig();
    await rig.openForm(tester, photos: 6, size: const Size(360, 640), textScale: 1.3);
    expect(tester.takeException(), isNull);
    expect(find.byType(CheckinPhotoStrip), findsOneWidget);
    await _tap(tester, _story);
    tester.view.viewInsets = const FakeViewPadding(bottom: 280 * 3);
    await tester.pumpAndSettle();
    await tester.enterText(_story, 'một\nhai\nba\nbốn\nnăm\nsáu');
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(tester.getRect(find.byTooltip('In đậm')).bottom, lessThanOrEqualTo(640 - 280));
    expect(tester.getRect(_story).bottom, lessThanOrEqualTo(640 - 280));

    await _tap(tester, _chip(_addCost));
    expect(tester.takeException(), isNull);
    expect(tester.getRect(_button('Lưu')).bottom, lessThanOrEqualTo(640 - 280));
  });
}
