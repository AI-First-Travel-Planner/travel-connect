// Widget test Trang cá nhân (RD-36): đầu màn, hồ sơ, sửa hồ sơ, chọn ảnh đại
// diện, người theo dõi, bản đồ thành phố đã tới, ba tab, trạng thái rỗng, Đã lưu
// và lối vào từ tab Tài khoản của thanh điều hướng dưới.

import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'support/profile_scope.dart' show legacyTripOverride;
import 'package:travel_connect/app/app.dart' show AppTripSource;
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/app/shell/app_bottom_nav.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/location/location_service.dart';
import 'package:travel_connect/core/media/image_sanitizer.dart';
import 'package:travel_connect/core/media/image_source_client.dart';
import 'package:travel_connect/core/media/photo_library.dart';
import 'package:travel_connect/core/models/me_profile.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/data/mock_community_repository.dart';
import 'package:travel_connect/core/shared/community/domain/community_models.dart';
import 'package:travel_connect/core/shared/community/presentation/post_card.dart';
import 'package:travel_connect/core/shared/community/state/community_providers.dart';
import 'package:travel_connect/core/shared/media/domain/media_object.dart';
import 'package:travel_connect/core/shared/media/domain/media_repository.dart';
import 'package:travel_connect/core/shared/media/state/media_upload_controller.dart';
import 'package:travel_connect/core/shared/saved/state/saved_controller.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart';
import 'package:travel_connect/features/profile/data/fake_profile_repository.dart';
import 'package:travel_connect/features/profile/presentation/me_screen.dart';
import 'package:travel_connect/features/profile/presentation/saved_screen.dart';
import 'package:travel_connect/features/profile/state/my_profile_controller.dart';
import 'package:travel_connect/features/profile/presentation/widgets/me_avatar.dart';
import 'package:travel_connect/core/shared/visited_map/presentation/visited_map.dart';
import 'package:travel_connect/features/trip_create/presentation/home_screen.dart';
import 'support/profile_count.dart';

import 'support/fake_community_navigator.dart';
import 'support/fake_image_source.dart';
import 'support/fake_location_service.dart';
import 'support/fake_photo_library.dart';
import 'support/fake_saved_repository.dart';

void _test(String description, Future<void> Function(WidgetTester, AppState) body) {
  testWidgets(description, (tester) async {
    tester.view.physicalSize = const Size(1200, 3600);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final state = AppState();
    addTearDown(state.dispose);
    await tester.pumpWidget(_scope(AppScope(
      state: state,
      child: MaterialApp(theme: AppTheme.light(), home: const MeScreen()),
    )));
    await tester.pumpAndSettle();
    await body(tester, state);
  });
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder, warnIfMissed: false);
  await tester.pumpAndSettle();
}

/// Máy chủ có một bài check-in của mình và không cho lưu bài đó (TASK-189).
class _OwnCheckin extends MockCommunityRepository {
  _OwnCheckin() : super(latency: Duration.zero);

  @override
  Future<Result<CommunityPage<CheckinPost>>> fetchCheckins(String accountId) async => Ok(CommunityPage(
        items: [
          CheckinPost(
            id: 'c1',
            author: AuthorRef(accountId: accountId, displayName: 'Hoài An'),
            isMine: true,
            place: const PostPlace(placeId: 'p1', name: 'Cà phê Muối', destinationName: 'Huế'),
            publishedAt: DateTime(2026, 12, 1),
            caption: 'Ngon',
            likeCount: 4,
          ),
        ],
        total: 1,
      ));

  @override
  Future<Result<({bool isLiked, int likeCount})>> setLiked(String postId, bool liked) async =>
      Ok((isLiked: liked, likeCount: liked ? 5 : 4));

  @override
  Future<Result<bool>> setCheckinSaved(String postId, bool saved) async =>
      const Err(ApiFailure(code: 'COMMUNITY_SAVE_OWN_POST', messageVi: 'Đây là bài của bạn.'));
}

/// Hồ sơ đọc qua repository (TASK-016); bản giả trả hồ sơ mẫu Hoài An, @hoaian, 2 người theo dõi, 2 đang theo dõi.
/// Đã lưu đọc qua repository (TASK-148); bỏ trống [saved] thì danh sách rỗng.
/// Bỏ trống [community] thì mình chưa có bài check-in nào.
Widget _scope(Widget child, {FakeSavedRepository? saved, MockCommunityRepository? community}) => ProviderScope(
      overrides: [
        profileRepositoryProvider.overrideWithValue(FakeProfileRepository()),
        savedRepositoryProvider.overrideWithValue(saved ?? FakeSavedRepository()),
        ...communityOverrides(community ?? MockCommunityRepository(latency: Duration.zero), FakeCommunityNavigator()),
        legacyTripOverride,
      ],
      retry: (_, _) => null,
      child: child,
    );

List<String> _navCalls(WidgetTester tester) => (ProviderScope.containerOf(tester.element(find.byType(MeScreen)))
        .read(communityNavigatorProvider) as FakeCommunityNavigator)
    .calls;

Finder _inSheet(Finder matching) => find.descendant(of: find.byType(BottomSheet), matching: matching);

/// Chờ snackbar tự tắt để không che phần tử bên dưới.
Future<void> _waitSnack(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 5));
  await tester.pumpAndSettle();
}

const _library = 'Chọn từ thư viện';
const _camera = 'Chụp ảnh';
const _useDefault = 'Dùng hình mặc định';
const _uploading = 'Đang tải ảnh lên';

class _MockMedia extends Mock implements MediaRepository {}

/// Kho ảnh giả: ảnh tải lên có mã B. [rejection] thì ảnh bị từ chối; [sendGate] giữ bước tải.
MediaRepository _mediaRepo({Completer<void>? sendGate, RejectionReason? rejection}) {
  MediaObject media(MediaStatus status) => MediaObject(
    mediaId: 'B',
    kind: MediaKind.avatar,
    status: status,
    moderation: null,
    rejectionReason: rejection,
    failureReason: null,
    width: null,
    height: null,
    url: null,
    thumbUrl: null,
  );
  final repo = _MockMedia();
  when(
    () => repo.requestUpload(
      kind: any(named: 'kind'),
      contentType: any(named: 'contentType'),
      sizeBytes: any(named: 'sizeBytes'),
      idempotencyKey: any(named: 'idempotencyKey'),
    ),
  ).thenAnswer((_) async => Ok((media: media(MediaStatus.awaitingUpload), ticket: _ticket)));
  when(() => repo.sendBytes(any(), any())).thenAnswer((_) async {
    await sendGate?.future;
    return null;
  });
  when(() => repo.complete(any(), idempotencyKey: any(named: 'idempotencyKey')))
      .thenAnswer((_) async => Ok(media(rejection == null ? MediaStatus.ready : MediaStatus.rejected)));
  return repo;
}

final _ticket = MediaUploadTicket(
  url: 'https://upload.test',
  method: 'POST',
  fileField: 'file',
  fields: const {},
  expiresAt: DateTime.utc(2100),
);

FakeProfileRepository _withAvatar() => FakeProfileRepository(
  profile: FakeProfileRepository.demo.withAvatar(FakeProfileRepository.avatarFor('A')),
);

/// Trang cá nhân với thư viện ảnh, bước làm sạch và kho ảnh giả. [pushed]: mở đè lên một màn khác để thử rời màn.
Future<void> _openAvatarPage(
  WidgetTester tester,
  FakeProfileRepository repo, {
  MediaRepository? media,
  FakeImageSource? source,
  FakePhotoLibrary? photos,
  FakeImageSanitizer? sanitizer,
  Size size = const Size(1200, 3600),
  double textScale = 1,
  bool pushed = false,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 3;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  final state = AppState();
  addTearDown(state.dispose);
  await tester.pumpWidget(ProviderScope(
    key: UniqueKey(),
    overrides: [
      profileRepositoryProvider.overrideWithValue(repo),
      savedRepositoryProvider.overrideWithValue(FakeSavedRepository()),
      peopleRepositoryProvider.overrideWithValue(MockCommunityRepository(latency: Duration.zero)),
      legacyTripOverride,
      imageSourceClientProvider.overrideWithValue(source ?? FakeImageSource()),
      photoLibraryProvider.overrideWithValue(photos ?? FakePhotoLibrary()),
      locationServiceProvider.overrideWith(FakeLocationService.new),
      imageSanitizerProvider.overrideWithValue(
        sanitizer ?? FakeImageSanitizer(SanitizedImage(Uint8List.fromList([1, 2, 3]))),
      ),
      mediaRepositoryProvider.overrideWithValue(media ?? _mediaRepo()),
    ],
    retry: (_, _) => null,
    child: AppScope(
      state: state,
      child: MaterialApp(
        theme: AppTheme.light(),
        home: pushed ? const Scaffold(body: Text('màn trước')) : const MeScreen(),
      ),
    ),
  ));
  if (pushed) {
    Navigator.of(tester.element(find.text('màn trước')))
        .push(MaterialPageRoute<void>(builder: (_) => const MeScreen()));
  }
  await tester.pumpAndSettle();
}

Future<void> _openPhotoSheet(WidgetTester tester) async {
  await tester.tap(find.byType(MeAvatar).first);
  await tester.pumpAndSettle();
}

/// Vòng chờ quay mãi nên không `pumpAndSettle` được: đủ khung hình cho tấm đóng và việc nền chạy.
Future<void> _settleBusy(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

const _cameraTitle = 'Cho phép dùng máy ảnh';
const _cameraDenied = 'Chưa có quyền dùng máy ảnh.';
const _openSettings = 'Mở Cài đặt';

/// Máy chưa cho quyền máy ảnh; hộp của Android trả [outcome].
FakeImageSource _noCamera([ImagePickOutcome outcome = const ImagePickDenied()]) =>
    FakeImageSource(outcome)..cameraGranted = false;

/// Bấm "Chụp ảnh" ở tấm đang mở, rồi "Tiếp tục" ở tấm giải thích.
Future<void> _askCamera(WidgetTester tester) async {
  await tester.tap(find.text(_camera));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Tiếp tục'));
  await tester.pumpAndSettle();
}

const _photosTitle = 'Cho phép xem ảnh';
const _gridTitle = 'Chọn ảnh';
const _withoutPermission = 'Chọn ảnh mà không cấp quyền';

Future<void> _tapText(WidgetTester tester, String text) async {
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

/// Sang ứng dụng khác (Cài đặt) rồi quay lại.
Future<void> _leaveAndResume(WidgetTester tester) async {
  for (final step in [
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
    AppLifecycleState.hidden,
    AppLifecycleState.inactive,
    AppLifecycleState.resumed,
  ]) {
    tester.binding.handleAppLifecycleStateChanged(step);
  }
  await tester.pumpAndSettle();
}

Finder _netImage(String url) => find.byWidgetPredicate(
  (w) => w is Image && w.image is NetworkImage && (w.image as NetworkImage).url == url,
);

void main() {
  setUpAll(() {
    registerFallbackValue(MediaKind.avatar);
    registerFallbackValue(_ticket);
    registerFallbackValue(Uint8List(0));
  });

  _test('đầu màn: tên, tên người dùng, số người theo dõi, lối Đã lưu và Cài đặt', (tester, _) async {
    expect(find.text('Hoài An'), findsOneWidget);
    expect(find.text('@hoaian'), findsOneWidget);
    expect(find.text(L10n.meAddBio), findsOneWidget);
    expect(findProfileCount('2 ${L10n.meFollowersUnit}'), findsOneWidget);
    expect(findProfileCount('2 ${L10n.meFollowingUnit}'), findsOneWidget);
    expect(find.byKey(const Key('me-edit')), findsOneWidget);
    expect(find.byIcon(Icons.bookmark_border), findsOneWidget);
    expect(find.byIcon(Icons.settings_outlined), findsOneWidget);
  });

  _test('ba tab và trạng thái rỗng, tab chuyến đi có nút lên lịch', (tester, _) async {
    expect(find.text(L10n.meTabAll), findsOneWidget);
    expect(find.text(L10n.meEmptyAllTitle), findsOneWidget);
    expect(find.text('Kể nơi bạn muốn đến, AI sẽ lên lịch.'), findsOneWidget);
    expect(find.widgetWithText(AppButton, 'Lên lịch với AI'), findsOneWidget);

    await _tap(tester, find.text(L10n.meTabCheckin).first);
    expect(find.text(L10n.meEmptyCheckinTitle), findsOneWidget);
    expect(find.text('Sắp có'), findsNothing);
    // Sang cho đổi 31/12/2026: Sửa hồ sơ là bút cạnh @tên, không còn là nút riêng một hàng.
    expect(find.byType(AppButton), findsOneWidget, reason: 'nút Check-in');

    await _tap(tester, find.text(L10n.meTabTrips).first);
    expect(find.text(L10n.meEmptyTripsTitle), findsOneWidget);
    expect(find.text(L10n.homePlan), findsOneWidget);
  });

  _test('sửa hồ sơ trên máy nhỏ: không tràn bố cục khi mở tấm', (tester, _) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    await tester.pumpAndSettle();
    await _tap(tester, find.byKey(const Key('me-edit')));
    expect(tester.takeException(), isNull);
    expect(_inSheet(find.text(L10n.meEditTitle)), findsOneWidget);
    await tester.drag(_inSheet(find.byType(SingleChildScrollView)).first, const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(_inSheet(find.widgetWithText(AppButton, L10n.save)), findsOneWidget);
  });

  _test('sửa hồ sơ: lưu tắt khi tên trống, báo tên người dùng sai, lưu thì cập nhật', (tester, state) async {
    await _tap(tester, find.byKey(const Key('me-edit')));
    expect(_inSheet(find.text(L10n.meEditTitle)), findsOneWidget);

    AppButton save() => tester.widget<AppButton>(_inSheet(find.widgetWithText(AppButton, L10n.save)));
    expect(save().onPressed, isNotNull);

    await tester.enterText(_inSheet(find.byType(TextField)).first, '  ');
    await tester.pumpAndSettle();
    expect(save().onPressed, isNull);

    await tester.enterText(_inSheet(find.byType(TextField)).first, 'An');
    final username = _inSheet(find.byType(TextField)).at(1);
    await tester.enterText(username, 'a');
    await tester.pumpAndSettle();
    expect(find.text(L10n.meUsernameShort), findsOneWidget);
    expect(save().onPressed, isNull);

    await tester.enterText(username, 'minh anh');
    await tester.pumpAndSettle();
    expect(find.text(L10n.meUsernameChars), findsOneWidget);

    await tester.enterText(username, 'minhanh');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(find.text(L10n.meUsernameTaken), findsOneWidget);

    await tester.enterText(username, 'hoaibao');
    await tester.pumpAndSettle();
    expect(find.text(L10n.meUsernameTip), findsOneWidget);

    await tester.enterText(_inSheet(find.byType(TextField)).at(2), 'Thích biển và cà phê');
    await tester.pumpAndSettle();

    await _tap(tester, _inSheet(find.widgetWithText(AppButton, L10n.save)));
    expect(find.text(L10n.meProfileSaved), findsOneWidget);
    expect(find.text('An'), findsOneWidget);
    expect(find.text('@hoaibao'), findsOneWidget);
    expect(find.text('Thích biển và cà phê'), findsOneWidget);
    await _waitSnack(tester);
  });

  group('TASK-169 · ảnh đại diện', () {
    testWidgets('TC-T169-11: chưa có ảnh thì tấm có hai dòng; có ảnh thì ba dòng, trang hiện ảnh', (tester) async {
      await _openAvatarPage(tester, FakeProfileRepository());
      expect(find.descendant(of: find.byType(MeAvatar), matching: find.byIcon(Icons.person)), findsOneWidget);
      await _openPhotoSheet(tester);
      expect(_inSheet(find.text(L10n.mePhotoTitle)), findsOneWidget);
      expect(_inSheet(find.text(_library)), findsOneWidget);
      expect(_inSheet(find.text(_camera)), findsOneWidget);
      expect(_inSheet(find.text(_useDefault)), findsNothing);
      expect(_inSheet(find.text('Mọi người đều thấy ảnh này, kể cả khi hồ sơ riêng tư.')), findsOneWidget);

      await _openAvatarPage(tester, _withAvatar());
      expect(_netImage('https://i.test/A'), findsOneWidget);
      // Test không có mạng nên ảnh tải lỗi: hiện hình mặc định.
      expect(find.descendant(of: find.byType(MeAvatar), matching: find.byIcon(Icons.person)), findsOneWidget);
      await _openPhotoSheet(tester);
      expect(_inSheet(find.text(_useDefault)), findsOneWidget);
    });

    testWidgets('TC-T169-12: đang tải có vòng chờ và nút dừng; xong báo đã đổi; hoàn tác về ảnh cũ', (tester) async {
      final repo = _withAvatar();
      final gate = Completer<void>();
      await _openAvatarPage(tester, repo, media: _mediaRepo(sendGate: gate));
      await _openPhotoSheet(tester);
      await tester.tap(find.text(_library));
      await _settleBusy(tester);

      expect(find.text(_uploading), findsOneWidget);
      expect(find.descendant(of: find.byType(MeAvatar), matching: find.byType(CircularProgressIndicator)), findsOneWidget);
      expect(find.byWidgetPredicate((w) => w is Image && w.image is MemoryImage), findsOneWidget);
      expect(find.bySemanticsLabel('Dừng tải ảnh'), findsOneWidget);

      gate.complete();
      await tester.pumpAndSettle();
      expect(repo.avatarCalls, ['B']);
      expect(find.text(_uploading), findsNothing);
      expect(find.text(L10n.mePhotoChanged), findsOneWidget);
      expect(_netImage('https://i.test/B'), findsOneWidget);

      await tester.tap(find.text(L10n.meUndo));
      await tester.pumpAndSettle();
      expect(repo.avatarCalls, ['B', 'A']);
      expect(_netImage('https://i.test/A'), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('dừng khi đang tải: về ảnh cũ, không báo gì', (tester) async {
      final repo = _withAvatar();
      final gate = Completer<void>();
      await _openAvatarPage(tester, repo, media: _mediaRepo(sendGate: gate));
      await _openPhotoSheet(tester);
      await tester.tap(find.text(_camera));
      await _settleBusy(tester);
      await tester.tap(find.byType(MeAvatar));
      gate.complete();
      await tester.pumpAndSettle();

      expect(repo.avatarCalls, isEmpty);
      expect(_netImage('https://i.test/A'), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);
      expect(find.byType(BottomSheet), findsNothing);
    });

    testWidgets('AC-T169-5: dùng hình mặc định thì bỏ ảnh, báo và hoàn tác được', (tester) async {
      final repo = _withAvatar();
      await _openAvatarPage(tester, repo);
      await _openPhotoSheet(tester);
      await tester.tap(find.text(_useDefault));
      await tester.pumpAndSettle();

      expect(repo.avatarCalls, [null]);
      expect(_netImage('https://i.test/A'), findsNothing);
      expect(find.text('Đã về hình mặc định'), findsOneWidget);
      await tester.tap(find.text(L10n.meUndo));
      await tester.pumpAndSettle();
      expect(repo.avatarCalls, [null, 'A']);
    });

    testWidgets('TC-T169-13: ảnh bị từ chối thì mời chọn ảnh khác; mất mạng thì thử lại', (tester) async {
      await _openAvatarPage(tester, _withAvatar(), media: _mediaRepo(rejection: RejectionReason.moderationFailed));
      await _openPhotoSheet(tester);
      await tester.tap(find.text(_library));
      await tester.pumpAndSettle();
      expect(find.text('Ảnh này không phù hợp quy tắc cộng đồng.'), findsOneWidget);
      expect(find.text('Thử lại'), findsNothing);
      await tester.tap(find.text('Chọn ảnh khác'));
      await tester.pumpAndSettle();
      expect(_inSheet(find.text(_library)), findsOneWidget);
      expect(find.text('Ảnh này không phù hợp quy tắc cộng đồng.'), findsNothing);

      final repo = _withAvatar()..avatarFailure = const OfflineFailure();
      await _openAvatarPage(tester, repo);
      await _openPhotoSheet(tester);
      await tester.tap(find.text(_library));
      await tester.pumpAndSettle();
      expect(find.text('Không có kết nối mạng. Kiểm tra kết nối rồi thử lại.'), findsOneWidget);
      expect(_netImage('https://i.test/A'), findsOneWidget);
      repo.avatarFailure = null;
      await tester.tap(find.text('Thử lại'));
      await tester.pumpAndSettle();
      expect(repo.avatarCalls, ['B', 'B']);
      expect(find.text(L10n.mePhotoChanged), findsOneWidget);
    });

    testWidgets('TC-T169-15: đóng tấm Sửa hồ sơ khi đang tải thì trang hiện tiếp, xong có snackbar', (tester) async {
      final gate = Completer<void>();
      final repo = FakeProfileRepository();
      await _openAvatarPage(tester, repo, media: _mediaRepo(sendGate: gate));
      await tester.tap(find.byKey(const Key('me-edit')));
      await tester.pumpAndSettle();
      await tester.tap(_inSheet(find.byType(MeAvatar)));
      await tester.pumpAndSettle();
      await tester.tap(find.text(_library));
      await _settleBusy(tester);
      expect(_inSheet(find.text(_uploading)), findsOneWidget);

      Navigator.of(tester.element(find.byType(BottomSheet))).pop();
      await _settleBusy(tester);
      expect(find.byType(BottomSheet), findsNothing);
      expect(find.text(_uploading), findsOneWidget);

      gate.complete();
      await tester.pumpAndSettle();
      expect(repo.avatarCalls, ['B']);
      expect(find.widgetWithText(SnackBar, L10n.mePhotoChanged), findsOneWidget);
    });

    testWidgets('TC-T169-16: 360 × 780, chữ 130%, câu lỗi dài nhất không tràn, nút đủ 48dp', (tester) async {
      await _openAvatarPage(
        tester,
        _withAvatar()..avatarFailure = const OfflineFailure(),
        size: const Size(1080, 2340),
        textScale: 1.3,
      );
      await _openPhotoSheet(tester);
      expect(tester.takeException(), isNull);
      for (final row in [_library, _camera, _useDefault]) {
        expect(tester.getSize(find.ancestor(of: find.text(row), matching: find.byType(InkWell)).first).height,
            greaterThanOrEqualTo(48));
      }
      await tester.tap(find.text(_library));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      final retry = find.ancestor(of: find.text('Thử lại'), matching: find.byType(TextButton));
      expect(tester.getSize(retry).height, greaterThanOrEqualTo(48));
      expect(tester.getRect(retry).right, lessThanOrEqualTo(360));
    });

    testWidgets('TC-T169-17: thẻ tài khoản ở Cài đặt hiện ảnh nhỏ', (tester) async {
      await _openAvatarPage(tester, _withAvatar());
      await tester.tap(find.byIcon(Icons.settings_outlined));
      await tester.pumpAndSettle();
      expect(_netImage('https://i.test/A?t'), findsOneWidget);
    });

    testWidgets('TC-T169-22: thông báo tự ẩn sau 5 giây, và ẩn ngay khi bắt đầu việc ảnh khác', (tester) async {
      final repo = _withAvatar();
      await _openAvatarPage(tester, repo);
      Future<void> change() async {
        await _openPhotoSheet(tester);
        await tester.tap(find.text(_library));
        await tester.pumpAndSettle();
      }

      await change();
      expect(find.byType(SnackBar), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      expect(find.byType(SnackBar), findsNothing);

      await change();
      expect(find.byType(SnackBar), findsOneWidget);
      repo.avatarGate = Completer<void>();
      await _openPhotoSheet(tester);
      await tester.tap(find.text(_useDefault));
      await _settleBusy(tester);
      expect(find.byType(SnackBar), findsNothing);
      repo.avatarGate!.complete();
      await tester.pumpAndSettle();
      expect(find.text('Đã về hình mặc định'), findsOneWidget);
    });

    testWidgets('§6 mục 5: thông báo khác đang chờ thì vẫn hiện ngay, hết hạn thì ẩn đúng nó', (tester) async {
      final gate = Completer<void>();
      final repo = _withAvatar();
      await _openAvatarPage(tester, repo, media: _mediaRepo(sendGate: gate));
      await _openPhotoSheet(tester);
      await tester.tap(find.text(_library));
      await _settleBusy(tester);
      for (var i = 0; i < 3; i++) {
        await tester.tap(find.byIcon(Icons.account_balance_wallet_outlined));
        await tester.pump();
      }
      gate.complete();
      await tester.pumpAndSettle();
      expect(find.text(L10n.mePhotoChanged), findsOneWidget);
      expect(find.text(L10n.meNotBuilt), findsNothing);

      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('§6 mục 5: bật trình đọc màn hình, rời trang lúc còn thông báo thì không lỗi', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
        accessibleNavigation: true,
      );
      addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
      await _openAvatarPage(tester, _withAvatar(), pushed: true);
      await _openPhotoSheet(tester);
      await tester.tap(find.text(_library));
      await tester.pumpAndSettle();
      expect(find.byType(SnackBar), findsOneWidget);
      Navigator.of(tester.element(find.byType(MeScreen))).pop();
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('§4: "Đang tải ảnh lên" và câu lỗi được đọc tự động', (tester) async {
      final handle = tester.ensureSemantics();
      final gate = Completer<void>();
      await _openAvatarPage(
        tester,
        _withAvatar(),
        media: _mediaRepo(sendGate: gate, rejection: RejectionReason.moderationFailed),
      );
      await _openPhotoSheet(tester);
      await tester.tap(find.text(_library));
      await _settleBusy(tester);
      expect(tester.getSemantics(find.text(_uploading)), isSemantics(isLiveRegion: true));
      gate.complete();
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(find.text('Ảnh này không phù hợp quy tắc cộng đồng.')),
        isSemantics(isLiveRegion: true),
      );
      handle.dispose();
    });

    testWidgets('§6 mục 5: rời Trang cá nhân thì ẩn thông báo', (tester) async {
      await _openAvatarPage(tester, _withAvatar(), pushed: true);
      await _openPhotoSheet(tester);
      await tester.tap(find.text(_library));
      await tester.pumpAndSettle();
      expect(find.byType(SnackBar), findsOneWidget);

      Navigator.of(tester.element(find.byType(MeScreen))).pop();
      await tester.pumpAndSettle();
      expect(find.byType(MeScreen), findsNothing);
      expect(find.byType(SnackBar), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });

  group('TASK-177 · quyền máy ảnh', () {
    testWidgets('TC-T177-5: chưa có quyền thì giải thích trước, chưa mở máy ảnh', (tester) async {
      final source = _noCamera();
      await _openAvatarPage(tester, _withAvatar(), source: source);
      await _openPhotoSheet(tester);
      expect(source.permissionReads, 0);
      await tester.tap(find.text(_camera));
      await tester.pumpAndSettle();

      expect(_inSheet(find.text(_cameraTitle)), findsOneWidget);
      expect(
        find.text(
          'Travel Connect cần quyền máy ảnh để bạn chụp ảnh. App chỉ mở máy ảnh khi bạn bấm “Chụp ảnh”.',
        ),
        findsOneWidget,
      );
      expect(find.text(_library), findsNothing);
      expect(source.origins, isEmpty);
    });

    testWidgets('TC-T177-6: "Tiếp tục" mở máy ảnh một lần, ảnh chụp thành ảnh đại diện', (tester) async {
      final source = _noCamera(const ImagePicked('/cache/anh.jpg'));
      final repo = _withAvatar();
      await _openAvatarPage(tester, repo, source: source);
      await _openPhotoSheet(tester);
      await _askCamera(tester);

      expect(source.origins, [ImageOrigin.camera]);
      expect(repo.avatarCalls, ['B']);
      expect(find.byType(BottomSheet), findsNothing);
    });

    testWidgets('TC-T177-6: "Để sau" về tấm Ảnh đại diện; nút đóng về màn', (tester) async {
      final source = _noCamera();
      await _openAvatarPage(tester, _withAvatar(), source: source);
      await _openPhotoSheet(tester);
      await tester.tap(find.text(_camera));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Để sau'));
      await tester.pumpAndSettle();
      expect(find.text(_cameraTitle), findsNothing);
      for (final row in [_library, _camera, _useDefault]) {
        expect(_inSheet(find.text(row)), findsOneWidget);
      }

      await tester.tap(find.text(_camera));
      await tester.pumpAndSettle();
      await tester.tap(_inSheet(find.byType(IconButton)));
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsNothing);
      expect(source.origins, isEmpty);
    });

    testWidgets('TC-T177-7: đã có quyền thì vào thẳng máy ảnh', (tester) async {
      final source = FakeImageSource(const ImagePickCancelled());
      await _openAvatarPage(tester, _withAvatar(), source: source);
      await _openPhotoSheet(tester);
      await tester.tap(find.text(_camera));
      await tester.pumpAndSettle();
      expect(source.permissionReads, 1);
      expect(source.origins, [ImageOrigin.camera]);
      expect(find.text(_cameraTitle), findsNothing);
    });

    testWidgets('TC-T177-8: từ chối thì có câu và nút Mở Cài đặt; cho quyền rồi quay lại thì câu mất', (tester) async {
      final handle = tester.ensureSemantics();
      final source = _noCamera();
      final repo = _withAvatar();
      await _openAvatarPage(tester, repo, source: source);
      await _openPhotoSheet(tester);
      await _askCamera(tester);

      expect(tester.getSemantics(find.text(_cameraDenied)), isSemantics(isLiveRegion: true));
      expect(_netImage('https://i.test/A'), findsOneWidget);
      expect(repo.avatarCalls, isEmpty);

      final location = ProviderScope.containerOf(tester.element(find.byType(MeScreen)))
          .read(locationServiceProvider) as FakeLocationService;
      await tester.tap(find.text(_openSettings));
      await tester.pumpAndSettle();
      expect(location.settingsOpened, 1);

      await _leaveAndResume(tester);
      expect(find.text(_cameraDenied), findsOneWidget);

      source.cameraGranted = true;
      await _leaveAndResume(tester);
      expect(find.text(_cameraDenied), findsNothing);
      expect(source.origins, [ImageOrigin.camera]);
      handle.dispose();
    });

    testWidgets('AC-T177-4: bị từ chối vẫn chọn được từ thư viện; bấm Chụp ảnh lại thì giải thích lại', (tester) async {
      final source = _noCamera();
      final repo = _withAvatar();
      await _openAvatarPage(tester, repo, source: source);
      await _openPhotoSheet(tester);
      await _askCamera(tester);

      await _openPhotoSheet(tester);
      expect(find.text(_cameraDenied), findsNothing);
      await tester.tap(find.text(_camera));
      await tester.pumpAndSettle();
      expect(find.text(_cameraTitle), findsOneWidget);
      await tester.tap(find.text('Để sau'));
      await tester.pumpAndSettle();

      source.outcome = const ImagePicked('/cache/anh.jpg');
      await tester.tap(find.text(_library));
      await tester.pumpAndSettle();
      expect(source.origins, [ImageOrigin.camera, ImageOrigin.gallery]);
      expect(repo.avatarCalls, ['B']);
    });

    testWidgets('§6 mục 5: chạm đúp chỉ mở một tấm; đóng tấm khi chưa đọc xong quyền thì dừng', (tester) async {
      final source = _noCamera()..permissionGate = Completer<void>();
      await _openAvatarPage(tester, _withAvatar(), source: source);
      await _openPhotoSheet(tester);
      await tester.tap(find.text(_camera));
      await tester.pump();
      await tester.tap(find.text(_camera));
      await tester.pump();
      expect(source.permissionReads, 1);
      source.permissionGate!.complete();
      await tester.pumpAndSettle();
      expect(find.text(_cameraTitle), findsOneWidget);
      await tester.tap(_inSheet(find.byType(IconButton)));
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsNothing);

      source.permissionGate = Completer<void>();
      await _openPhotoSheet(tester);
      await tester.tap(find.text(_camera));
      await tester.pump();
      await tester.tap(_inSheet(find.byType(IconButton)));
      await tester.pump(const Duration(milliseconds: 50));
      source.permissionGate!.complete();
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsNothing);
      expect(find.byType(MeScreen), findsOneWidget);
      expect(source.origins, isEmpty);
    });

    testWidgets('màn khác đè lên lúc đang đọc quyền: quay lại tấm vẫn bấm Chụp ảnh được', (tester) async {
      final source = _noCamera()..permissionGate = Completer<void>();
      await _openAvatarPage(tester, _withAvatar(), source: source);
      await _openPhotoSheet(tester);
      await tester.tap(find.text(_camera));
      await tester.pump();
      final navigator = Navigator.of(tester.element(find.byType(MeScreen)));
      navigator.push(MaterialPageRoute<void>(builder: (_) => const Scaffold(body: Text('màn đè'))));
      await tester.pumpAndSettle();
      source.permissionGate!.complete();
      await tester.pumpAndSettle();
      expect(find.text('màn đè'), findsOneWidget);

      navigator.pop();
      await tester.pumpAndSettle();
      await tester.tap(find.text(_camera));
      await tester.pumpAndSettle();
      expect(_inSheet(find.text(_cameraTitle)), findsOneWidget);
    });

    testWidgets('AC-T177-7: cho quyền lúc dòng dưới ảnh đã bị cuộn khỏi màn, cuộn về thì câu mất', (tester) async {
      final source = _noCamera();
      await _openAvatarPage(tester, _withAvatar(), source: source, size: const Size(1080, 1200));
      await _openPhotoSheet(tester);
      await _askCamera(tester);
      expect(find.text(_cameraDenied), findsOneWidget);

      final position = tester.state<ScrollableState>(find.byType(Scrollable).first).position;
      position.jumpTo(position.maxScrollExtent);
      await tester.pumpAndSettle();
      expect(find.byType(AvatarStatusLine, skipOffstage: false), findsNothing);
      source.cameraGranted = true;
      await _leaveAndResume(tester);

      position.jumpTo(0);
      await tester.pumpAndSettle();
      expect(find.byType(AvatarStatusLine), findsOneWidget);
      expect(find.text(_cameraDenied), findsNothing);
      expect(source.origins, [ImageOrigin.camera]);
    });

    testWidgets('TC-T177-9: 360 × 780, chữ 130%, tấm giải thích và câu từ chối không tràn, nút đủ 48dp', (tester) async {
      await _openAvatarPage(
        tester,
        _withAvatar(),
        source: _noCamera(),
        size: const Size(1080, 2340),
        textScale: 1.3,
      );
      await _openPhotoSheet(tester);
      await tester.tap(find.text(_camera));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      for (final label in ['Tiếp tục', 'Để sau']) {
        final button = find.ancestor(of: find.text(label), matching: find.byType(AppButton));
        expect(tester.getSize(button).height, greaterThanOrEqualTo(48), reason: label);
        expect(tester.getRect(button).bottom, lessThanOrEqualTo(780), reason: label);
      }

      await tester.tap(find.text('Tiếp tục'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final settings = find.ancestor(of: find.text(_openSettings), matching: find.byType(TextButton));
      expect(tester.getSize(settings).height, greaterThanOrEqualTo(48));
      expect(tester.getRect(settings).right, lessThanOrEqualTo(360));
    });

    testWidgets('TC-T177-12: từ chối trong tấm Sửa hồ sơ thì câu hiện trong tấm, chữ đang sửa còn nguyên', (tester) async {
      final source = _noCamera();
      await _openAvatarPage(tester, _withAvatar(), source: source);
      await tester.tap(find.byKey(const Key('me-edit')));
      await tester.pumpAndSettle();
      await tester.enterText(_inSheet(find.byType(TextField)).first, 'Tên đang sửa');
      await tester.tap(_inSheet(find.byType(MeAvatar)));
      await tester.pumpAndSettle();
      await _askCamera(tester);

      expect(_inSheet(find.text(_cameraDenied)), findsOneWidget);
      expect(_inSheet(find.text(_openSettings)), findsOneWidget);
      expect(_inSheet(find.text('Tên đang sửa')), findsOneWidget);

      source.cameraGranted = true;
      await _leaveAndResume(tester);
      expect(find.text(_cameraDenied), findsNothing);
      expect(_inSheet(find.text('Tên đang sửa')), findsOneWidget);
    });
  });

  group('TASK-178 · quyền xem ảnh, lưới ảnh', () {
    testWidgets('TC-T178-9: chưa hỏi, Tiếp tục, cho phép, chạm ảnh: ảnh đó được làm sạch rồi thành ảnh đại diện', (tester) async {
      final photos = FakePhotoLibrary(level: PhotoAccess.notAsked, count: 5)..afterRequest = PhotoAccess.all;
      final source = FakeImageSource();
      final sanitizer = FakeImageSanitizer(SanitizedImage(Uint8List.fromList([1, 2, 3])));
      final sendGate = Completer<void>();
      final repo = _withAvatar();
      await _openAvatarPage(
        tester,
        repo,
        source: source,
        photos: photos,
        sanitizer: sanitizer,
        media: _mediaRepo(sendGate: sendGate),
      );
      await _openPhotoSheet(tester);
      expect(photos.accessReads, 0);
      await _tapText(tester, _library);
      expect(_inSheet(find.text(_photosTitle)), findsOneWidget);
      expect(find.text(_camera), findsNothing, reason: 'tấm Ảnh đại diện đã đóng');
      expect(photos.requests, 0);

      await _tapText(tester, 'Tiếp tục');
      expect(photos.requests, 1);
      expect(_inSheet(find.text(_gridTitle)), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('p1')));
      await _settleBusy(tester);
      expect(find.text(_uploading), findsOneWidget);
      expect(sanitizer.paths, ['/dcim/p1.jpg']);
      expect(photos.clears, 1);
      sendGate.complete();
      await tester.pumpAndSettle();
      expect(repo.avatarCalls, ['B']);
      expect(source.origins, isEmpty);
    });

    testWidgets('AC-T178-2: đã có quyền thì vào thẳng lưới', (tester) async {
      for (final level in [PhotoAccess.all, PhotoAccess.limited]) {
        final photos = FakePhotoLibrary(level: level, count: 2);
        await _openAvatarPage(tester, _withAvatar(), photos: photos);
        await _openPhotoSheet(tester);
        await _tapText(tester, _library);
        expect(_inSheet(find.text(_gridTitle)), findsOneWidget);
        expect(find.text(_photosTitle), findsNothing);
        expect(photos.requests, 0);
      }
    });

    testWidgets('TC-T178-10: Tiếp tục rồi từ chối thì mở trình chọn ảnh; bấm lại mở thẳng, không xin quyền', (tester) async {
      final photos = FakePhotoLibrary(level: PhotoAccess.notAsked);
      final source = FakeImageSource(const ImagePickCancelled());
      await _openAvatarPage(tester, _withAvatar(), source: source, photos: photos);
      await _openPhotoSheet(tester);
      await _tapText(tester, _library);
      await _tapText(tester, 'Tiếp tục');
      expect(source.origins, [ImageOrigin.gallery]);
      expect(find.byType(BottomSheet), findsNothing);

      await _openPhotoSheet(tester);
      await _tapText(tester, _library);
      expect(source.origins, [ImageOrigin.gallery, ImageOrigin.gallery]);
      expect(photos.requests, 1);
    });

    testWidgets('TC-T178-10: chọn ảnh mà không cấp quyền: mở trình chọn ảnh, lần sau vẫn có tấm giải thích', (tester) async {
      final photos = FakePhotoLibrary(level: PhotoAccess.notAsked);
      final source = FakeImageSource(const ImagePickCancelled());
      await _openAvatarPage(tester, _withAvatar(), source: source, photos: photos);
      await _openPhotoSheet(tester);
      await _tapText(tester, _library);
      await _tapText(tester, _withoutPermission);
      expect(source.origins, [ImageOrigin.gallery]);
      expect((photos.requests, photos.denials), (0, 0));

      await _openPhotoSheet(tester);
      await _tapText(tester, _library);
      expect(find.text(_photosTitle), findsOneWidget);
      await tester.tap(_inSheet(find.byType(IconButton)));
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsNothing);
      expect(source.origins, hasLength(1));
    });

    testWidgets('AC-T178-7: không đọc được ảnh thì mở được trình chọn ảnh', (tester) async {
      final photos = FakePhotoLibrary(level: PhotoAccess.all, count: 2)..failReads = 1;
      final source = FakeImageSource();
      final repo = _withAvatar();
      await _openAvatarPage(tester, repo, source: source, photos: photos);
      await _openPhotoSheet(tester);
      await _tapText(tester, _library);
      await _tapText(tester, 'Mở trình chọn ảnh');
      expect(source.origins, [ImageOrigin.gallery]);
      expect(repo.avatarCalls, ['B']);
    });

    testWidgets('TC-T178-11: ô Chụp ảnh khi chưa có quyền máy ảnh thì giải thích; có quyền thì mở máy ảnh', (tester) async {
      final source = _noCamera(const ImagePickCancelled());
      await _openAvatarPage(tester, _withAvatar(), source: source, photos: FakePhotoLibrary(level: PhotoAccess.all, count: 2));
      await _openPhotoSheet(tester);
      await _tapText(tester, _library);
      await _tapText(tester, _camera);
      expect(_inSheet(find.text(_cameraTitle)), findsOneWidget);
      expect(source.origins, isEmpty);
      await tester.tap(_inSheet(find.byType(IconButton)));
      await tester.pumpAndSettle();

      source.cameraGranted = true;
      await _openPhotoSheet(tester);
      await _tapText(tester, _library);
      await _tapText(tester, _camera);
      expect(source.origins, [ImageOrigin.camera]);
      expect(find.byType(BottomSheet), findsNothing);
    });

    testWidgets('TC-T178-11: bấm đúp khi đang đọc quyền chỉ mở một tấm', (tester) async {
      final photos = FakePhotoLibrary(level: PhotoAccess.notAsked)..accessGate = Completer<void>();
      final source = FakeImageSource();
      await _openAvatarPage(tester, _withAvatar(), source: source, photos: photos);
      await _openPhotoSheet(tester);
      await tester.tap(find.text(_library));
      await tester.pump();
      await tester.tap(find.text(_library));
      await tester.tap(find.text(_camera));
      await tester.pump();
      expect((photos.accessReads, source.permissionReads), (1, 0));
      photos.accessGate!.complete();
      await tester.pumpAndSettle();
      expect(find.text(_photosTitle), findsOneWidget);
      await tester.tap(_inSheet(find.byType(IconButton)));
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsNothing);
    });

    testWidgets('TC-T178-11: đóng màn khi đang đọc quyền hoặc đang xin quyền thì dừng, không lỗi', (tester) async {
      for (final asking in [false, true]) {
        final gate = Completer<void>();
        final photos = FakePhotoLibrary(level: PhotoAccess.notAsked, count: 2)..afterRequest = PhotoAccess.all;
        asking ? photos.requestGate = gate : photos.accessGate = gate;
        final source = FakeImageSource();
        await _openAvatarPage(tester, _withAvatar(), source: source, photos: photos, pushed: true);
        final navigator = Navigator.of(tester.element(find.byType(MeScreen)));
        await _openPhotoSheet(tester);
        await tester.tap(find.text(_library));
        await tester.pumpAndSettle();
        if (asking) await _tapText(tester, 'Tiếp tục');
        navigator.popUntil((route) => route.isFirst);
        await tester.pumpAndSettle();
        gate.complete();
        await tester.pumpAndSettle();
        expect(find.text('màn trước'), findsOneWidget);
        expect(find.byType(BottomSheet), findsNothing);
        expect(source.origins, isEmpty);
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('chọn ảnh trong tấm Sửa hồ sơ: chữ đang sửa còn nguyên', (tester) async {
      final repo = _withAvatar();
      await _openAvatarPage(tester, repo, photos: FakePhotoLibrary(level: PhotoAccess.all, count: 2));
      await _tap(tester, find.byKey(const Key('me-edit')));
      await tester.enterText(_inSheet(find.byType(TextField)).first, 'Tên đang sửa');
      await tester.tap(_inSheet(find.byType(MeAvatar)));
      await tester.pumpAndSettle();
      await _tapText(tester, _library);
      await tester.tap(find.byKey(const ValueKey('p0')));
      await tester.pumpAndSettle();
      expect(repo.avatarCalls, ['B']);
      expect(_inSheet(find.text('Tên đang sửa')), findsOneWidget);
    });
  });

  _test('có chuyến: tab chuyến đi liệt kê chuyến, mở xem nhanh', (tester, state) async {
    state.addTrip(TripDraft(
      destinations: const [Destination(name: 'Hội An', province: 'Đà Nẵng')],
      start: DateTime(2026, 12, 20),
      end: DateTime(2026, 12, 22),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Đã tới 1 thành phố'), findsOneWidget);
    expect(find.byType(VisitedMap), findsOneWidget);

    await _tap(tester, find.text('${L10n.meTabTrips} 1'));
    expect(find.text('Hội An'), findsOneWidget);
    await _tap(tester, find.text('Hội An'));
    expect(_navCalls(tester), ['trip-summary:${AppTripSource.of(state).snapshot().single.id}']);
  });

  _test('chạm ghim thành phố mở tấm thành phố', (tester, state) async {
    state.addTrip(TripDraft(
      destinations: const [Destination(name: 'Huế', province: 'Huế')],
      start: DateTime(2026, 12, 20),
      end: DateTime(2026, 12, 22),
    ));
    await tester.pumpAndSettle();
    await _tap(tester, find.byType(VisitedMap));
    await _tap(tester, find.bySemanticsLabel('Huế'));
    expect(_inSheet(find.text('Huế')), findsOneWidget);
    expect(_inSheet(find.text(L10n.meTripsInCity(1))), findsOneWidget);
    expect(_inSheet(find.text(L10n.meTripCity('Huế'))), findsOneWidget);
    await _tap(tester, find.byIcon(Icons.close));
  });

  _test('tấm thành phố: chạm chuyến trong thành phố mở chi tiết lịch trình', (tester, state) async {
    state.addTrip(TripDraft(
      destinations: const [Destination(name: 'Huế', province: 'Huế')],
      start: DateTime(2026, 12, 20),
      end: DateTime(2026, 12, 22),
    ));
    await tester.pumpAndSettle();
    await _tap(tester, find.byType(VisitedMap));
    await _tap(tester, find.bySemanticsLabel('Huế'));
    await _tap(tester, _inSheet(find.text(L10n.meTripCity('Huế'))));
    expect(_navCalls(tester), ['trip-summary:${AppTripSource.of(state).snapshot().single.id}']);
  });

  // Sang cho đổi 31/12/2026 (TASK-189 §11 A1): trước đó bài lấy từ `AppState`, lưu được bài của mình.
  testWidgets('có check-in: thẻ bài hiện ở tab Check-in và Tất cả, thích được, không lưu được bài của mình',
      (tester) async {
    tester.view.physicalSize = const Size(1200, 3600);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final state = AppState();
    addTearDown(state.dispose);
    await tester.pumpWidget(_scope(
      AppScope(state: state, child: MaterialApp(theme: AppTheme.light(), home: const MeScreen())),
      community: _OwnCheckin(),
    ));
    await tester.pumpAndSettle();
    expect(find.text('${L10n.meTabCheckin} 1'), findsOneWidget);
    expect(find.text('Cà phê Muối'), findsOneWidget);

    await _tap(tester, find.text('${L10n.meTabCheckin} 1'));
    expect(find.text('Cà phê Muối'), findsOneWidget);

    Finder onCard(String label) => find.descendant(of: find.byType(PostCard), matching: find.bySemanticsLabel(label));
    bool toggled(String label) => tester.getSemantics(onCard(label)).flagsCollection.isToggled == Tristate.isTrue;
    await _tap(tester, onCard('Thích'));
    expect(toggled('Thích'), isTrue);
    await _tap(tester, onCard('Lưu'));
    expect(find.text('Đây là bài của bạn.'), findsOneWidget);
    expect(toggled('Lưu'), isFalse);
  });

  testWidgets('TASK-148 · nút Đã lưu ở đầu màn mở màn Đã lưu đọc máy chủ', (tester) async {
    tester.view.physicalSize = const Size(1200, 3600);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final state = AppState();
    addTearDown(state.dispose);
    final repo = FakeSavedRepository(places: [savedPlace('p1', note: 'Ngắm bình minh')]);
    await tester.pumpWidget(_scope(
      AppScope(
        state: state,
        child: MaterialApp(
          theme: AppTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const MeScreen(),
        ),
      ),
      saved: repo,
    ));
    await tester.pumpAndSettle();

    await _tap(tester, find.byIcon(Icons.bookmark_border));
    expect(find.byType(SavedScreen), findsOneWidget);
    expect(find.text('${L10n.savedPlaces} 1'), findsOneWidget);
    expect(find.text('Bãi biển Mỹ Khê'), findsOneWidget);
    expect(find.text('Ngắm bình minh'), findsOneWidget);
    expect(repo.calls, contains('places:0'));
  });

  _test('bản đồ lớn: phóng to, thu nhỏ, quay lại', (tester, state) async {
    state.addTrip(TripDraft(
      destinations: const [Destination(name: 'Huế', province: 'Huế')],
      start: DateTime(2026, 12, 20),
      end: DateTime(2026, 12, 22),
    ));
    await tester.pumpAndSettle();
    await _tap(tester, find.byIcon(Icons.open_in_full));
    expect(find.text('Đã tới 1 thành phố'), findsOneWidget);

    await _tap(tester, find.byIcon(Icons.add));
    await _tap(tester, find.byIcon(Icons.remove));
    await _tap(tester, find.byIcon(Icons.arrow_back));
    expect(find.byType(MeScreen), findsOneWidget);
  });

  _test('Đã lưu: bốn tab, trạng thái rỗng, nút Mở Khám phá gọi mở Khám phá', (tester, _) async {
    await _tap(tester, find.byIcon(Icons.bookmark_border));
    expect(find.text(L10n.savedTitle), findsOneWidget);
    expect(find.text(L10n.savedEmptyPlace), findsOneWidget);

    await _tap(tester, find.text(L10n.savedPosts));
    expect(find.text(L10n.savedEmptyPost), findsOneWidget);
    await _tap(tester, find.text(L10n.savedPlans));
    expect(find.text(L10n.savedEmptyPlan), findsOneWidget);
    await _tap(tester, find.text(L10n.savedEvents));
    expect(find.text(L10n.savedEmptyEvent), findsOneWidget);
    await _tap(tester, find.text(L10n.savedOpenExplore));
    final navigator = ProviderScope.containerOf(tester.element(find.byType(SavedScreen))).read(communityNavigatorProvider);
    expect((navigator as FakeCommunityNavigator).calls, ['explore']);
  });

  _test('Ví báo màn chưa xây, Cài đặt mở màn Cài đặt', (tester, _) async {
    await _tap(tester, find.byIcon(Icons.account_balance_wallet_outlined));
    expect(find.text(L10n.meNotBuilt), findsOneWidget);
    await _waitSnack(tester);
    await _tap(tester, find.byIcon(Icons.settings_outlined));
    expect(find.text(L10n.settingsTitle), findsOneWidget);
  });

  _test('tab Tài khoản ở thanh dưới mở Trang cá nhân', (tester, _) async {
    tester.view.physicalSize = const Size(1200, 2400);
    await tester.pumpWidget(_scope(AppScope(
      state: AppState(),
      child: MaterialApp(theme: AppTheme.light(), home: const HomeScreen()),
    )));
    await tester.pumpAndSettle();
    await _tap(tester, find.text(L10n.navMe));
    expect(find.byType(MeScreen), findsOneWidget);
    expect(find.text('Hoài An'), findsOneWidget);
  });

  testWidgets('cỡ máy nhỏ và chữ 130%: không tràn bố cục', (tester) async {
    tester.view.devicePixelRatio = 3;
    for (final size in [const Size(360, 800), const Size(393, 852), const Size(400, 650), const Size(430, 932)]) {
      tester.view.physicalSize = size * 3;
      final state = AppState();
      await tester.pumpWidget(_scope(
        AppScope(
          state: state,
          child: MaterialApp(
            theme: AppTheme.light(),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(textScaler: const TextScaler.linear(1.3)),
              child: child!,
            ),
            home: const MeScreen(),
          ),
        ),
        community: _OwnCheckin(),
      ));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'Trang cá nhân ở $size');
      state.dispose();
    }
  });

  test('tên người dùng: chỉ nhận chữ không dấu, số, gạch dưới; đủ 3 ký tự', () {
    expect(MeProfile.validUsername('hoaian'), isTrue);
    expect(MeProfile.validUsername('an_2'), isTrue);
    expect(MeProfile.validUsername('an'), isFalse);
    expect(MeProfile.validUsername('hoài an'), isFalse);
  });

  test('nick: bỏ link, giữ tên tài khoản', () {
    expect(MeProfile.nick('https://instagram.com/hoaian?x=1'), 'hoaian');
    expect(MeProfile.nick('  @hoaian/  '), 'hoaian');
    expect(MeProfile.nick('facebook.com/hoaian#top'), 'hoaian');
  });
  _test('BUG-023: bàn phím mở thì thanh điều hướng vẫn ở đáy màn, không trồi lên', (tester, _) async {
    final screenBottom = tester.view.physicalSize.height / tester.view.devicePixelRatio;
    expect(tester.getRect(find.byType(AppBottomNav)).bottom, screenBottom);

    // Bàn phím cao 300dp.
    tester.view.viewInsets = const FakeViewPadding(bottom: 900);
    await tester.pumpAndSettle();

    expect(tester.getRect(find.byType(AppBottomNav)).bottom, screenBottom);
  });
}
