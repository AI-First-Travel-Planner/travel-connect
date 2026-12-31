// TASK-190 · TC-T190-11, 14 → 17, 22: màn ảnh của Check-in (RD-50 bước 1).
// TASK-194 · TC-T194-12 → 16: bộ lọc và khung ảnh.

import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/design_system/tokens/app_icons.dart';
import 'package:travel_connect/core/location/location_service.dart';
import 'package:travel_connect/core/media/image_sanitizer.dart';
import 'package:travel_connect/core/media/image_source_client.dart';
import 'package:travel_connect/core/media/photo_library.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/media/domain/media_object.dart';
import 'package:travel_connect/core/shared/media/state/media_upload_controller.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart';
import 'package:travel_connect/features/checkin/data/photo_renderer.dart';
import 'package:travel_connect/features/checkin/domain/checkin_photo.dart';
import 'package:travel_connect/features/checkin/domain/photo_look.dart';
import 'package:travel_connect/features/checkin/presentation/checkin_photos_screen.dart';
import 'package:travel_connect/features/checkin/presentation/widgets/photo_look_bar.dart';
import 'package:travel_connect/features/checkin/state/checkin_photos_controller.dart';

import '../../support/fake_image_source.dart';
import '../../support/fake_location_service.dart';
import '../../support/fake_photo_library.dart';

const _take = 'Chụp ảnh';
const _choose = 'Chọn ảnh có sẵn';
const _remove = 'Xoá ảnh này';
const _retry = 'Thử lại';
const _discard = 'Bỏ những gì bạn đã nhập?';
const _max = 'Mỗi bài tối đa 6 ảnh.';
const _denied = 'Chưa có quyền dùng máy ảnh.';

final _pixel = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==',
);

const _remote = [
  CheckinPhoto.onServer(mediaId: 'cu1', url: null),
  CheckinPhoto.onServer(mediaId: 'cu2', url: null),
];

class _Rig {
  final source = FakeImageSource();
  final library = FakePhotoLibrary();
  late FakeLocationService location;
  final sanitizer = FakeImageSanitizer(SanitizedImage(_pixel));
  final repo = FakeMediaRepository();
  final renderer = FakePhotoRenderer();
  late CheckinPhotoSession session;
  var nexts = 0;
  VoidCallback? onNext;

  Future<void> open(
    WidgetTester tester, {
    List<CheckinPhoto> existing = const [],
    PhotoCaption caption = (place: null, day: null),
    bool otherInput = false,
    String? discardTitle,
    Size size = const Size(360, 780),
    double textScale = 1,
  }) async {
    tester.view.physicalSize = size * 3;
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    session = CheckinPhotoSession(existing: existing, caption: caption);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          imageSourceClientProvider.overrideWithValue(source),
          photoLibraryProvider.overrideWithValue(library),
          locationServiceProvider.overrideWith((ref) => location = FakeLocationService(ref)),
          imageSanitizerProvider.overrideWithValue(sanitizer),
          mediaRepositoryProvider.overrideWithValue(repo),
          photoRendererProvider.overrideWithValue(renderer),
        ],
        retry: (_, _) => null,
        child: MaterialApp(
          theme: AppTheme.light(),
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => CheckinPhotosScreen(
                      session: session,
                      onNext: () {
                        nexts++;
                        onNext?.call();
                      },
                      hasOtherInput: () => otherInput,
                      discardTitle: discardTitle,
                    ),
                  ),
                ),
                child: const Text('mở'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('mở'));
    await tester.pumpAndSettle();
  }

  /// Chọn [count] ảnh bằng trình chọn của Android (thư viện giả đang bị từ chối quyền).
  Future<void> choose(WidgetTester tester, int count) async {
    source.many = [for (var i = 0; i < count; i++) '/cache/$i.jpg'];
    await tester.tap(find.text(_choose));
    await tester.pumpAndSettle();
  }
}

Finder _button(String label) => find.ancestor(of: find.text(label), matching: find.byType(AppButton));
final _close = find.descendant(of: _screen, matching: find.widgetWithIcon(IconButton, AppIcons.x));
final _add = find.bySemanticsLabel('Thêm ảnh');
final _screen = find.byType(CheckinPhotosScreen);

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Bộ lọc hoặc nhóm tên [label], là nút có tên.
Finder _look(String label) => find.descendant(of: find.byType(PhotoLookBar), matching: find.bySemanticsLabel(label));
Finder _frame(String label) => find.descendant(of: find.byType(PhotoFrameSheet), matching: find.bySemanticsLabel(label));

void _expectSelected(WidgetTester tester, Finder finder, {bool selected = true}) =>
    expect(tester.getSemantics(finder), isSemantics(isButton: true, isSelected: selected));

/// Ảnh lớn đang xem.
PhotoLookView _view(WidgetTester tester) => tester.widget(
  find.descendant(of: _screen, matching: find.byType(PhotoLookView)),
);

Future<void> _tapLook(WidgetTester tester, String label) async {
  await tester.ensureVisible(_look(label));
  await tester.pumpAndSettle();
  await _tap(tester, _look(label));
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
  testWidgets('TC-T190-11: chưa có ảnh', (tester) async {
    await _Rig().open(tester);
    expect(find.text('Check-in'), findsOneWidget);
    expect(find.text('Thêm ít nhất một ảnh nơi bạn đang ở'), findsOneWidget);
    expect(_button(_take), findsOneWidget);
    expect(_button(_choose), findsOneWidget);
    expect(find.textContaining('Tiếp'), findsNothing);
  });

  testWidgets('chụp ảnh, chọn thêm bằng ô "+", bấm Tiếp thì tải và gọi bước sau ngay', (tester) async {
    final rig = _Rig();
    await rig.open(tester);
    await _tap(tester, find.text(_take));
    expect(rig.source.origins, [ImageOrigin.camera]);
    expect(find.text('Ảnh 1/1'), findsOneWidget);
    expect(rig.repo.signs, isEmpty);

    await _tap(tester, _add);
    await rig.choose(tester, 2);
    expect(rig.source.limits, [5]);
    expect(find.text('Ảnh 2/3'), findsOneWidget, reason: 'xem ảnh đầu tiên vừa thêm');

    rig.repo.sendGates[_pixel.length] = Completer();
    await tester.tap(find.text('Tiếp (3)'));
    await tester.pump();
    expect(rig.nexts, 1);
    expect(rig.repo.signs, hasLength(2));
    rig.repo.sendGates[_pixel.length]!.complete();
    await tester.pumpAndSettle();
    expect(rig.repo.signs.map((s) => s.kind), everyElement(MediaKind.checkin));
    expect(rig.repo.signs, hasLength(3));
  });

  testWidgets('sang bước sau thì màn ảnh bị che, các ảnh đang chờ vẫn tải tới xong', (tester) async {
    final rig = _Rig();
    await rig.open(tester);
    await rig.choose(tester, 5);
    final gate = rig.repo.sendGates[_pixel.length] = Completer();
    rig.onNext = () => Navigator.push(
      tester.element(_screen),
      MaterialPageRoute<void>(builder: (_) => const Scaffold(body: Text('bước 2'))),
    );
    await _tap(tester, find.text('Tiếp (5)'));
    expect(find.text('bước 2'), findsOneWidget);
    expect(rig.repo.sent, hasLength(2));
    gate.complete();
    await tester.pumpAndSettle();
    expect(rig.repo.sent, hasLength(5));

    Navigator.pop(tester.element(find.text('bước 2')));
    await tester.pumpAndSettle();
    expect(find.byType(CircularProgressIndicator), findsNothing);
    await _tap(tester, find.text('Tiếp (5)'));
    expect(rig.repo.sent, hasLength(5), reason: 'đã tải xong thì không tải lại');
  });

  testWidgets('đang chuẩn bị ảnh thì chưa bấm Tiếp được', (tester) async {
    final rig = _Rig()..sanitizer.gate = Completer();
    await rig.open(tester);
    await tester.tap(find.text(_take));
    await tester.pump();
    await tester.pump();
    expect(tester.widget<AppButton>(_button('Tiếp (1)')).onPressed, isNull);
    rig.sanitizer.gate!.complete();
    await tester.pumpAndSettle();
    expect(tester.widget<AppButton>(_button('Tiếp (1)')).onPressed, isNotNull);
  });

  testWidgets('AC-T190-1: trình chọn trả thừa thì lấy 6 ảnh, báo, và không thêm được nữa', (tester) async {
    final rig = _Rig();
    await rig.open(tester);
    await rig.choose(tester, 8);
    expect(find.text(_max), findsOneWidget);
    expect(find.text('Đủ 6 ảnh cho một bài'), findsOneWidget);
    expect(find.text('Tiếp (6)'), findsOneWidget);
    expect(_add, findsNothing);
  });

  testWidgets('chọn nhiều ở lưới ảnh trong máy: đúng thứ tự, dọn cache sau khi làm sạch', (tester) async {
    final rig = _Rig()
      ..library.level = PhotoAccess.all
      ..library.photos = samplePhotos(5);
    await rig.open(tester);
    await _tap(tester, find.text(_choose));
    expect(find.text('Còn chọn được 6 ảnh'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('p2')));
    await tester.tap(find.byKey(const ValueKey('p0')));
    await tester.pump();
    rig.sanitizer.gate = Completer();
    await tester.tap(find.text('Thêm 2 ảnh'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(rig.library.clears, 0);
    rig.sanitizer.gate!.complete();
    await tester.pumpAndSettle();
    expect(rig.sanitizer.paths, ['/dcim/p2.jpg', '/dcim/p0.jpg']);
    expect(rig.library.clears, 1);
    expect(rig.source.limits, isEmpty);
    expect(find.text('Tiếp (2)'), findsOneWidget);
  });

  testWidgets('bấm ảnh nhỏ thì xem ảnh đó; xoá rồi hoàn tác về đúng chỗ', (tester) async {
    final handle = tester.ensureSemantics();
    final rig = _Rig();
    await rig.open(tester);
    await rig.choose(tester, 3);
    expect(find.bySemanticsLabel('Ảnh 1, đang xem'), findsOneWidget);
    await _tap(tester, find.bySemanticsLabel('Ảnh 2'));
    expect(find.text('Ảnh 2/3'), findsOneWidget);

    await tester.tap(find.text(_remove));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Đã xoá ảnh'), findsOneWidget);
    expect(find.text('Ảnh 2/2'), findsOneWidget);
    await _tap(tester, find.text('Hoàn tác'));
    expect(find.text('Ảnh 2/3'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('AC-T190-8: ảnh quá 10 MB, sai định dạng thì báo và không nhận', (tester) async {
    final rig = _Rig();
    rig.sanitizer.outcomes
      ..['/cache/0.jpg'] = const ImageNotSanitized(ImageSanitizeError.tooLarge)
      ..['/cache/1.jpg'] = const ImageNotSanitized(ImageSanitizeError.unsupported);
    await rig.open(tester);
    await rig.choose(tester, 2);
    expect(find.textContaining('Ảnh quá 10 MB. Hãy chọn ảnh nhỏ hơn.'), findsOneWidget);
    expect(find.textContaining('Định dạng ảnh này chưa được hỗ trợ.'), findsOneWidget);
    expect(_button(_take), findsOneWidget);
  });

  testWidgets('không mở được máy ảnh, trình chọn thì báo; đóng trình chọn thì không báo', (tester) async {
    final rig = _Rig()..source.outcome = const ImagePickFailed();
    const failed = 'Không mở được thư viện hoặc máy ảnh.';
    await rig.open(tester);
    await rig.choose(tester, 0);
    expect(find.text(failed), findsNothing);
    await _tap(tester, find.text(_take));
    expect(find.text(failed), findsOneWidget);
    ScaffoldMessenger.of(tester.element(_screen)).removeCurrentSnackBar();
    await tester.pumpAndSettle();
    rig.source.many = null;
    await _tap(tester, find.text(_choose));
    expect(find.text(failed), findsOneWidget);
  });

  group('TC-T190-14 · quyền', () {
    testWidgets('từ chối máy ảnh: câu báo, Mở Cài đặt, vẫn chọn được ảnh; cho quyền rồi quay lại thì câu mất', (
      tester,
    ) async {
      final rig = _Rig()
        ..source.cameraGranted = false
        ..source.outcome = const ImagePickDenied();
      await rig.open(tester);
      await _tap(tester, find.text(_take));
      expect(find.text('Cho phép dùng máy ảnh'), findsOneWidget);
      expect(rig.source.origins, isEmpty, reason: 'giải thích trước hộp xin quyền');
      await _tap(tester, find.text('Tiếp tục'));
      expect(find.text(_denied), findsOneWidget);
      await _tap(tester, find.text('Mở Cài đặt'));
      expect(rig.location.settingsOpened, 1);

      await _resume(tester);
      expect(find.text(_denied), findsOneWidget, reason: 'vẫn chưa cho quyền');
      await rig.choose(tester, 1);
      expect(find.text('Ảnh 1/1'), findsOneWidget);
      expect(find.text(_denied), findsOneWidget);

      rig.source.cameraGranted = true;
      await _resume(tester);
      expect(find.text(_denied), findsNothing);
      expect(rig.source.origins, [ImageOrigin.camera], reason: 'máy ảnh không tự mở');
    });

    testWidgets('từ chối xem ảnh: mở trình chọn của Android với số ảnh còn thiếu', (tester) async {
      final rig = _Rig()..library.level = PhotoAccess.notAsked;
      rig.source.many = ['/cache/a.jpg', '/cache/b.jpg'];
      await rig.open(tester);
      await _tap(tester, find.text(_choose));
      expect(find.text('Cho phép xem ảnh'), findsOneWidget);
      expect(rig.source.limits, isEmpty);
      await _tap(tester, find.text('Tiếp tục'));
      expect(rig.library.requests, 1);
      expect(rig.source.limits, [6]);
      expect(find.text('Tiếp (2)'), findsOneWidget);
    });

    testWidgets('Để sau, hoặc đóng tấm giải thích: không xin quyền, không mở gì', (tester) async {
      final rig = _Rig()..source.cameraGranted = false;
      await rig.open(tester);
      await _tap(tester, find.text(_take));
      await _tap(tester, find.text('Để sau'));
      expect(rig.source.origins, isEmpty);
      expect(find.text(_denied), findsNothing);
    });
  });

  group('TC-T190-15, 22 · đóng màn', () {
    testWidgets('có ảnh: Ở lại thì còn, Bỏ thì đóng', (tester) async {
      final rig = _Rig();
      await rig.open(tester);
      await rig.choose(tester, 1);
      await _tap(tester, _close);
      expect(find.text(_discard), findsOneWidget);
      expect(find.text('Những gì bạn vừa nhập sẽ không lấy lại được.'), findsOneWidget);
      await _tap(tester, find.text('Ở lại'));
      expect(find.text('Ảnh 1/1'), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text(_discard), findsOneWidget, reason: 'nút Quay lại của máy cũng hỏi');
      await _tap(tester, find.text('Bỏ'));
      expect(_screen, findsNothing);
    });

    testWidgets('chưa có ảnh thì đóng luôn', (tester) async {
      await _Rig().open(tester);
      await _tap(tester, _close);
      expect(find.text(_discard), findsNothing);
      expect(_screen, findsNothing);
    });

    testWidgets('đã nhập ở bước khác thì vẫn hỏi, đúng câu được truyền', (tester) async {
      await _Rig().open(tester, otherInput: true, discardTitle: 'Bỏ các thay đổi?');
      await _tap(tester, _close);
      expect(find.text('Bỏ các thay đổi?'), findsOneWidget);
      expect(find.text(_discard), findsNothing);
    });

    testWidgets('mở với ảnh đã có trên máy chủ: chưa đổi thì đóng luôn, bỏ một ảnh thì hỏi', (tester) async {
      await _Rig().open(tester, existing: _remote);
      expect(find.text('Ảnh 1/2'), findsOneWidget);
      await _tap(tester, _close);
      expect(_screen, findsNothing);

      await _Rig().open(tester, existing: _remote);
      await tester.tap(find.text(_remove));
      await tester.pump();
      await _tap(tester, _close);
      expect(find.text(_discard), findsOneWidget);
    });
  });

  group('TC-T190-16 · trạng thái tải', () {
    testWidgets('đang chuẩn bị, đang tải lên', (tester) async {
      final handle = tester.ensureSemantics();
      final rig = _Rig()..sanitizer.gate = Completer();
      rig.repo.sendGates[_pixel.length] = Completer();
      await rig.open(tester);
      await tester.tap(find.text(_take));
      await tester.pump();
      await tester.pump();
      expect(find.bySemanticsLabel('Ảnh 1, đang chuẩn bị, đang xem'), findsOneWidget);
      rig.sanitizer.gate!.complete();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tiếp (1)'));
      await tester.pump();
      await tester.pump();
      expect(find.bySemanticsLabel('Ảnh 1, đang tải lên, đang xem'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsWidgets);
      rig.repo.sendGates[_pixel.length]!.complete();
      await tester.pumpAndSettle();
      expect(find.byType(CircularProgressIndicator), findsNothing);
      handle.dispose();
    });

    testWidgets('máy chủ đang kiểm tra', (tester) async {
      final handle = tester.ensureSemantics();
      final rig = _Rig();
      rig.repo.completeReplies[_pixel.length] = Ok(FakeMediaRepository.media('m1', MediaStatus.processing));
      await rig.open(tester);
      await _tap(tester, find.text(_take));
      await tester.tap(find.text('Tiếp (1)'));
      await tester.pump();
      await tester.pump();
      expect(find.bySemanticsLabel('Ảnh 1, đang kiểm tra, đang xem'), findsOneWidget);
      handle.dispose();
    });

    for (final (name, arrange, text, canRetry) in <(String, void Function(_Rig), String, bool)>[
      ('lỗi máy chủ', (r) => r.repo.signReplies.add(const Err(ServerFailure())), 'Ảnh chưa tải lên được.', true),
      (
        'mất mạng',
        (r) => r.repo.signReplies.add(const Err(OfflineFailure())),
        'Không có mạng. Ảnh chưa tải lên.',
        true,
      ),
      (
        'câu của máy chủ',
        (r) => r.repo.signReplies.add(const Err(ApiFailure(code: 'COMMON_RATE_LIMITED', messageVi: 'Thử lại sau nhé.'))),
        'Thử lại sau nhé.',
        true,
      ),
      (
        'kho chưa có ảnh',
        (r) => r.repo.completeReplies[_pixel.length] = const Err(
          ApiFailure(code: 'MEDIA_UPLOAD_MISSING', messageVi: 'Câu của máy chủ.'),
        ),
        'Chưa nhận được ảnh. Hãy tải lại.',
        true,
      ),
      (
        'kiểm tra quá lâu',
        (r) => r.repo.completeReplies[_pixel.length] = Ok(
          FakeMediaRepository.media('m1', MediaStatus.failed, failure: FailureReason.moderationTimeout),
        ),
        'Ảnh chưa kiểm tra xong. Hãy thử lại.',
        true,
      ),
      (
        'bị từ chối',
        (r) => r.repo.completeReplies[_pixel.length] = Ok(
          FakeMediaRepository.media('m1', MediaStatus.rejected, rejection: RejectionReason.moderationFailed),
        ),
        'Ảnh này không phù hợp quy tắc cộng đồng.',
        false,
      ),
    ]) {
      testWidgets(name, (tester) async {
        final rig = _Rig();
        arrange(rig);
        await rig.open(tester);
        await _tap(tester, find.text(_take));
        await _tap(tester, find.text('Tiếp (1)'));
        expect(find.text(text), findsOneWidget);
        expect(find.text(_remove), findsOneWidget);
        expect(find.text(_retry), canRetry ? findsOneWidget : findsNothing);
        if (!canRetry) return;
        await _tap(tester, find.text(_retry));
        expect(find.text(text), findsNothing);
      });
    }
  });

  group('TASK-194 · bộ lọc, khung ảnh', () {
    testWidgets('TC-T194-12: Đêm ở ảnh 1, ảnh 2 vẫn Gốc, quay lại thì Đêm đang chọn', (tester) async {
      final handle = tester.ensureSemantics();
      final rig = _Rig();
      await rig.open(tester);
      await rig.choose(tester, 2);
      _expectSelected(tester, _look('Du lịch'));
      _expectSelected(tester, _look('Gốc'));
      for (final label in ['Biển', 'Đà Lạt', 'Phố cổ', 'Món ngon']) {
        expect(_look(label), findsOneWidget);
      }
      await _tapLook(tester, 'Phim');
      expect(_look('Biển'), findsNothing);
      _expectSelected(tester, _look('Gốc'));
      await _tapLook(tester, 'Đêm');
      _expectSelected(tester, _look('Đêm'));
      _expectSelected(tester, _look('Gốc'), selected: false);
      expect(_view(tester).look.filter, PhotoFilter.night);

      await _tap(tester, find.bySemanticsLabel('Ảnh 2'));
      _expectSelected(tester, _look('Gốc'));
      expect(_view(tester).look, originalLook);
      await _tapLook(tester, 'Tông màu');
      await _tap(tester, find.bySemanticsLabel('Ảnh 1'));
      _expectSelected(tester, _look('Phim'));
      _expectSelected(tester, _look('Đêm'));
      expect(_view(tester).look.filter, PhotoFilter.night);
      expect(rig.renderer.calls, isEmpty);
      handle.dispose();
    });

    testWidgets('nút Gốc và bốn bộ lọc Du lịch có biểu tượng, nút khác chỉ có chữ', (tester) async {
      final handle = tester.ensureSemantics();
      final rig = _Rig();
      await rig.open(tester);
      await rig.choose(tester, 1);
      Finder iconIn(String label) => find.descendant(of: _look(label), matching: find.byType(Icon));
      for (final (label, icon) in [
        ('Gốc', AppIcons.prohibit),
        ('Biển', AppIcons.waves),
        ('Đà Lạt', AppIcons.mountains),
        ('Phố cổ', AppIcons.bank),
        ('Món ngon', AppIcons.forkKnife),
      ]) {
        expect(tester.widget<Icon>(iconIn(label)).icon, icon, reason: label);
      }
      for (final (group, labels) in [
        ('Tông màu', ['Ấm', 'Lạnh', 'Tươi', 'Trong']),
        ('Phim', ['Phim cũ', 'Phai màu', 'Đêm']),
        ('Đen trắng', ['Tương phản', 'Nâu xưa']),
      ]) {
        await _tapLook(tester, group);
        expect(iconIn('Gốc'), findsOneWidget);
        for (final label in labels) {
          expect(_look(label), findsOneWidget);
          expect(iconIn(label), findsNothing, reason: label);
        }
      }
      handle.dispose();
    });

    testWidgets('TC-T194-13: tấm Khung ảnh ghi "Tên nơi" khi chưa chọn nơi; chọn thì đổi ảnh đang xem', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final rig = _Rig();
      await rig.open(tester, caption: (place: null, day: DateTime.utc(2026, 12, 30)));
      await rig.choose(tester, 2);
      await _tapLook(tester, 'Du lịch');
      await _tapLook(tester, 'Biển');
      await _tapLook(tester, 'Khung ảnh');
      final samples = tester.widgetList<PhotoLookView>(
        find.descendant(of: find.byType(PhotoFrameSheet), matching: find.byType(PhotoLookView)),
      );
      expect([for (final sample in samples) sample.look.frame], PhotoFrame.values);
      for (final sample in samples) {
        expect(sample.look.filter, PhotoFilter.sea, reason: 'xem trước bằng chính ảnh đó');
        expect(sample.caption, (place: 'Tên nơi', day: DateTime.utc(2026, 12, 30)));
      }
      _expectSelected(tester, _frame('Không khung'));
      for (final label in ['Ảnh lấy liền', 'Thẻ địa điểm', 'Cuộn phim']) {
        _expectSelected(tester, _frame(label), selected: false);
      }
      await _tap(tester, _frame('Ảnh lấy liền'));
      expect(find.byType(PhotoFrameSheet), findsNothing);
      expect(_view(tester).look, (filter: PhotoFilter.sea, frame: PhotoFrame.instant));
      await _tap(tester, find.bySemanticsLabel('Ảnh 2'));
      expect(_view(tester).look, originalLook);
      handle.dispose();
    });

    testWidgets('TC-T194-13: đã chọn nơi thì xem trước ghi tên nơi và ngày đi', (tester) async {
      final rig = _Rig();
      final PhotoCaption caption = (place: 'Mì Quảng Bà Mua', day: DateTime.utc(2026, 12, 30));
      await rig.open(tester, caption: caption);
      await rig.choose(tester, 1);
      expect(_view(tester).caption, caption);
      await _tap(tester, find.text('Khung ảnh'));
      final samples = tester.widgetList<PhotoLookView>(
        find.descendant(of: find.byType(PhotoFrameSheet), matching: find.byType(PhotoLookView)),
      );
      expect([for (final sample in samples) sample.caption], List.filled(4, caption));
    });

    testWidgets('đổi ảnh đang xem thì nhóm và bộ lọc đang chọn cuộn vào trong màn', (tester) async {
      void expectOnScreen(Finder finder) {
        final rect = tester.getRect(finder);
        expect(rect.left, greaterThanOrEqualTo(0));
        expect(rect.right, lessThanOrEqualTo(360));
      }

      final handle = tester.ensureSemantics();
      final rig = _Rig();
      await rig.open(tester, existing: [_remote.first]);
      for (var i = 0; i < 2; i++) {
        await _tap(tester, _add);
        await _tap(tester, find.text(_take));
      }
      await _tapLook(tester, 'Món ngon');
      await _tap(tester, find.bySemanticsLabel('Ảnh 2'));
      expectOnScreen(_look('Gốc'));

      await _tapLook(tester, 'Đen trắng');
      await _tapLook(tester, 'Nâu xưa');
      await _tap(tester, find.bySemanticsLabel('Ảnh 1'));
      await _tap(tester, find.bySemanticsLabel('Ảnh 2'));
      expectOnScreen(_look('Đen trắng').first);
      expectOnScreen(_look('Nâu xưa'));
      handle.dispose();
    });

    testWidgets('TC-T194-14: ảnh đã có trên máy chủ không có bộ lọc, khung; ảnh mới có', (tester) async {
      final handle = tester.ensureSemantics();
      final rig = _Rig();
      await rig.open(tester, existing: [_remote.first]);
      expect(find.byType(PhotoLookBar), findsNothing);
      await _tap(tester, _add);
      await _tap(tester, find.text(_take));
      expect(find.byType(PhotoLookBar), findsOneWidget);
      await _tap(tester, find.bySemanticsLabel('Ảnh 1'));
      expect(find.byType(PhotoLookBar), findsNothing);
      handle.dispose();
    });

    testWidgets('TC-T194-15: chưa có ảnh thì không có bộ lọc; đang dựng thì ghi đang chuẩn bị', (tester) async {
      final handle = tester.ensureSemantics();
      final rig = _Rig();
      final gate = rig.renderer.gates[1] = Completer();
      await rig.open(tester);
      expect(find.byType(PhotoLookBar), findsNothing);
      await _tap(tester, find.text(_take));
      await _tapLook(tester, 'Biển');
      await tester.tap(find.text('Tiếp (1)'));
      await tester.pump();
      await tester.pump();
      expect(find.bySemanticsLabel('Ảnh 1, đang chuẩn bị, đang xem'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      gate.complete();
      await tester.pumpAndSettle();
      expect(find.byType(CircularProgressIndicator), findsNothing);
      handle.dispose();
    });

    testWidgets('TC-T194-15: dựng lỗi thì Thử lại, Dùng ảnh gốc', (tester) async {
      const text = 'Không áp được bộ lọc hoặc khung cho ảnh này.';
      const broken = ImageNotSanitized(ImageSanitizeError.unsupported);
      final handle = tester.ensureSemantics();
      final rig = _Rig()..renderer.outcomes.addAll([broken, broken]);
      await rig.open(tester);
      await _tap(tester, find.text(_take));
      await _tapLook(tester, 'Biển');
      await _tap(tester, find.text('Tiếp (1)'));
      expect(find.text(text), findsOneWidget);
      await _tap(tester, find.text(_retry));
      expect(rig.renderer.calls, hasLength(2));
      expect(find.text(text), findsOneWidget);
      await tester.ensureVisible(find.text('Dùng ảnh gốc'));
      await _tap(tester, find.text('Dùng ảnh gốc'));
      expect(find.text(text), findsNothing);
      expect(_view(tester).look, originalLook);
      expect(rig.repo.sent, [_pixel.length]);
      handle.dispose();
    });

    testWidgets('TC-T194-15: mất mạng vẫn chọn được bộ lọc, câu lỗi tải biến mất', (tester) async {
      final handle = tester.ensureSemantics();
      final rig = _Rig()..repo.signReplies.add(const Err(OfflineFailure()));
      await rig.open(tester);
      await _tap(tester, find.text(_take));
      await _tap(tester, find.text('Tiếp (1)'));
      expect(find.text('Không có mạng. Ảnh chưa tải lên.'), findsOneWidget);
      await _tapLook(tester, 'Biển');
      expect(find.text('Không có mạng. Ảnh chưa tải lên.'), findsNothing);
      _expectSelected(tester, _look('Biển'));
      handle.dispose();
    });

    testWidgets('TC-T194-16: 360 × 640, chữ 130%: bộ lọc, khung, câu lỗi', (tester) async {
      final handle = tester.ensureSemantics();
      final rig = _Rig()..renderer.outcomes.add(const ImageNotSanitized(ImageSanitizeError.unsupported));
      await rig.open(tester, size: const Size(360, 640), textScale: 1.3);
      await rig.choose(tester, 2);
      expect(tester.takeException(), isNull);
      for (final label in ['Khung ảnh', 'Du lịch', 'Đen trắng', 'Gốc', 'Món ngon']) {
        final size = tester.getSize(_look(label));
        expect(size.height, greaterThanOrEqualTo(48), reason: label);
        expect(size.width, greaterThanOrEqualTo(48), reason: label);
      }
      await _tapLook(tester, 'Món ngon');
      await _tapLook(tester, 'Khung ảnh');
      expect(tester.takeException(), isNull);
      await _tap(tester, _frame('Không khung'));
      await _tap(tester, find.text('Tiếp (2)'));
      expect(find.text('Dùng ảnh gốc'), findsOneWidget);
      expect(tester.takeException(), isNull);
      for (final label in [_retry, 'Dùng ảnh gốc']) {
        final button = find.ancestor(of: find.text(label), matching: find.byType(TextButton));
        expect(tester.getSize(button).height, greaterThanOrEqualTo(48));
      }
      handle.dispose();
    });
  });

  group('TC-T190-17 · chữ 130%', () {
    void expectFits(WidgetTester tester, Iterable<Finder> targets) {
      expect(tester.takeException(), isNull);
      for (final target in targets) {
        final size = tester.getSize(target);
        expect(size.height, greaterThanOrEqualTo(48), reason: '$target');
        expect(size.width, greaterThanOrEqualTo(48), reason: '$target');
      }
    }

    testWidgets('360 × 640: rỗng, sáu ảnh, ảnh lỗi', (tester) async {
      final handle = tester.ensureSemantics();
      final rig = _Rig();
      await rig.open(tester, size: const Size(360, 640), textScale: 1.3);
      expectFits(tester, [_close, _button(_take), _button(_choose)]);
      expect(tester.getTopLeft(_button(_choose)).dy, greaterThan(tester.getTopLeft(_button(_take)).dy));

      await rig.choose(tester, 6);
      expectFits(tester, [
        for (var i = 1; i <= 6; i++) find.bySemanticsLabel(RegExp('^Ảnh $i(,|\$)')),
        _button('Tiếp (6)'),
        find.ancestor(of: find.text(_remove), matching: find.byType(TextButton)),
      ]);
      rig.repo.signReplies.add(const Err(OfflineFailure()));
      await _tap(tester, find.text('Tiếp (6)'));
      expect(find.byIcon(AppIcons.warning), findsWidgets);
      expectFits(tester, [find.ancestor(of: find.text(_retry), matching: find.byType(TextButton))]);
      handle.dispose();
    });

    testWidgets('xoay ngang không vỡ, ảnh đã chọn còn nguyên', (tester) async {
      final rig = _Rig();
      await rig.open(tester);
      await rig.choose(tester, 2);
      tester.view.physicalSize = const Size(780, 360) * 3;
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Tiếp (2)'), findsOneWidget);
    });
  });
}
