// TASK-016 · TC-09, TC-10, TC-11, TC-14: tấm Sửa hồ sơ (RD-36f) lưu qua máy chủ, kiểm tên khi gõ, giữ bản đang sửa.
// TASK-167 · TC-T167-3 → 12, 14: công tắc "Hồ sơ công khai".
// TASK-169 · TC-T169-14: đổi ảnh trong tấm có hiệu lực ngay.

import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/media/image_sanitizer.dart';
import 'package:travel_connect/core/media/image_source_client.dart';
import 'package:travel_connect/core/media/photo_library.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/media/domain/media_object.dart';
import 'package:travel_connect/core/shared/media/domain/media_repository.dart';
import 'package:travel_connect/core/shared/media/state/media_upload_controller.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart';
import 'package:travel_connect/features/profile/data/fake_profile_repository.dart';
import 'package:travel_connect/features/profile/domain/my_profile.dart';
import 'package:travel_connect/features/profile/presentation/me_screen.dart';
import 'package:travel_connect/features/profile/presentation/widgets/me_avatar.dart';
import 'package:travel_connect/features/profile/state/my_profile_controller.dart';

import '../../../support/fake_image_source.dart';
import '../../../support/fake_photo_library.dart';
import '../../../support/profile_scope.dart' show legacyTripOverride;

final _vi = lookupAppLocalizations(const Locale('vi'));

const _binh = MyProfile(
  accountId: '01900000-0000-7000-8000-0000000a0002',
  displayName: 'Bình',
  username: 'binh_ng',
  bio: 'Mê biển',
  followerCount: 3,
  followingCount: 5,
);

const _debounce = Duration(milliseconds: 400);

// Chữ theo TASK-167 §4.
const _publicTitle = 'Hồ sơ công khai';
const _publicOff = 'Người khác mở trang của bạn chỉ thấy ảnh, tên và tên người dùng.';
const _publicOn = 'Người khác xem được giới thiệu, người theo dõi, lượt thích và chuyến bạn để công khai.';

MyProfile _withVisibility(ProfileVisibility visibility) => MyProfile(
      accountId: _binh.accountId,
      displayName: _binh.displayName,
      username: _binh.username,
      bio: _binh.bio,
      visibility: visibility,
    );

Future<void> _openSheet(
  WidgetTester tester,
  FakeProfileRepository repo, {
  Size size = const Size(1200, 3600),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final state = AppState();
  addTearDown(state.dispose);
  await tester.pumpWidget(ProviderScope(
    overrides: [
      profileRepositoryProvider.overrideWithValue(repo),
      imageSourceClientProvider.overrideWithValue(FakeImageSource()),
      photoLibraryProvider.overrideWithValue(FakePhotoLibrary()),
      imageSanitizerProvider.overrideWithValue(FakeImageSanitizer(SanitizedImage(Uint8List(3)))),
      mediaRepositoryProvider.overrideWith((_) => _mediaRepo()),
      legacyTripOverride,
    ],
    retry: (_, _) => null,
    child: AppScope(
      state: state,
      child: MaterialApp(theme: AppTheme.light(), home: const MeScreen()),
    ),
  ));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('me-edit')));
  await tester.pumpAndSettle();
}

Finder _inSheet(Finder matching) => find.descendant(of: find.byType(BottomSheet), matching: matching);
Finder _field(int i) => _inSheet(find.byType(TextField)).at(i);
AppButton _save(WidgetTester tester) => tester.widget<AppButton>(_inSheet(find.widgetWithText(AppButton, L10n.save)));
bool _isPublic(WidgetTester tester) => tester.widget<Switch>(_inSheet(find.byType(Switch))).value;

Future<void> _tapSave(WidgetTester tester) async {
  await tester.tap(_inSheet(find.widgetWithText(AppButton, L10n.save)));
  await tester.pumpAndSettle();
}

Future<void> _toggle(WidgetTester tester) async {
  await tester.tap(_inSheet(find.text(_publicTitle)));
  await tester.pumpAndSettle();
}

Future<void> _closeSheet(WidgetTester tester) async {
  Navigator.of(tester.element(find.byType(BottomSheet))).pop();
  await tester.pumpAndSettle();
}

Future<void> _reopenSheet(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('me-edit')));
  await tester.pumpAndSettle();
}

class _MockMedia extends Mock implements MediaRepository {}

final _ticket = MediaUploadTicket(
  url: 'https://upload.test',
  method: 'POST',
  fileField: 'file',
  fields: const {},
  expiresAt: DateTime.utc(2100),
);

/// Kho ảnh giả nhận mọi ảnh, trả mã B.
MediaRepository _mediaRepo() {
  MediaObject media(MediaStatus status) => MediaObject(
    mediaId: 'B',
    kind: MediaKind.avatar,
    status: status,
    moderation: null,
    rejectionReason: null,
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
  when(() => repo.sendBytes(any(), any())).thenAnswer((_) async => null);
  when(() => repo.complete(any(), idempotencyKey: any(named: 'idempotencyKey')))
      .thenAnswer((_) async => Ok(media(MediaStatus.ready)));
  return repo;
}

void main() {
  testWidgets('tấm mở với giá trị trên máy chủ, không có ô Instagram, Facebook (Q1)', (tester) async {
    await _openSheet(tester, FakeProfileRepository(profile: _binh));

    expect(_inSheet(find.text(L10n.meEditTitle)), findsOneWidget);
    expect(_inSheet(find.text('Bình')), findsOneWidget);
    expect(_inSheet(find.text('binh_ng')), findsOneWidget);
    expect(_inSheet(find.text('Mê biển')), findsOneWidget);
    expect(_inSheet(find.text(L10n.meInstagram)), findsNothing);
    expect(_inSheet(find.text(L10n.meFacebook)), findsNothing);
    expect(_inSheet(find.byType(TextField)), findsNWidgets(3));
  });

  testWidgets('TC-09 · lưu: nút có vòng chờ, xong thì đóng tấm, báo "Đã lưu hồ sơ", trang hiện tên mới', (tester) async {
    final repo = FakeProfileRepository(profile: _binh)..saveGate = Completer<void>();
    await _openSheet(tester, repo);

    await tester.enterText(_field(0), 'An');
    await tester.enterText(_field(1), 'an_le');
    await tester.pump(_debounce);
    await tester.pumpAndSettle();

    await tester.tap(_inSheet(find.widgetWithText(AppButton, L10n.save)));
    await tester.pump();
    expect(_save(tester).busy, isTrue);
    expect(repo.saved.single.displayName, 'An');
    expect(repo.saved.single.username, 'an_le');
    expect(repo.saved.single.bio, 'Mê biển');

    repo.saveGate!.complete();
    await tester.pumpAndSettle();

    expect(find.byType(BottomSheet), findsNothing);
    expect(find.text(L10n.meProfileSaved), findsOneWidget);
    expect(find.text('An'), findsOneWidget);
    expect(find.text('@an_le'), findsOneWidget);
  });

  testWidgets('TC-10 · máy chủ trả 409: tấm còn mở, chữ đang sửa còn, báo tên đã có người dùng', (tester) async {
    // Kiểm khi gõ bị lỗi mạng nên không chặn; chỉ máy chủ chặn lúc lưu.
    final repo = FakeProfileRepository(profile: _binh, taken: {'an_le'})..availabilityFailure = const NetworkFailure();
    await _openSheet(tester, repo);

    await tester.enterText(_field(1), 'an_le');
    await tester.pump(_debounce);
    await tester.pumpAndSettle();
    expect(_save(tester).onPressed, isNotNull);

    await tester.tap(_inSheet(find.widgetWithText(AppButton, L10n.save)));
    await tester.pumpAndSettle();

    expect(find.byType(BottomSheet), findsOneWidget);
    expect(_inSheet(find.text('an_le')), findsOneWidget);
    expect(_inSheet(find.text(L10n.meUsernameTaken)), findsOneWidget);
    expect(_save(tester).onPressed, isNull);
    expect(find.text(L10n.meProfileSaved), findsNothing);
  });

  testWidgets('422 theo ô: hiện câu của máy chủ dưới đúng ô, giữ tấm', (tester) async {
    final repo = FakeProfileRepository(profile: _binh)
      ..saveFailure = const ApiFailure(
        code: 'COMMON_VALIDATION_FAILED',
        fieldErrors: [FieldError(field: 'bio', code: 'TOO_LONG', messageVi: 'Giới thiệu tối đa 280 ký tự.')],
      );
    await _openSheet(tester, repo);

    await tester.tap(_inSheet(find.widgetWithText(AppButton, L10n.save)));
    await tester.pumpAndSettle();

    expect(find.byType(BottomSheet), findsOneWidget);
    expect(_inSheet(find.text('Giới thiệu tối đa 280 ký tự.')), findsOneWidget);
  });

  testWidgets('422 chỉ có ô ngoài ba ô của tấm: vẫn báo lỗi trong tấm, không im lặng', (tester) async {
    final repo = FakeProfileRepository(profile: _binh)
      ..saveFailure = const ApiFailure(
        code: 'COMMON_VALIDATION_FAILED',
        fieldErrors: [FieldError(field: 'profileVisibility', code: 'INVALID', messageVi: 'Không hợp lệ.')],
      );
    await _openSheet(tester, repo);

    await tester.tap(_inSheet(find.widgetWithText(AppButton, L10n.save)));
    await tester.pumpAndSettle();

    expect(find.byType(BottomSheet), findsOneWidget);
    expect(_inSheet(find.text(_vi.stateErrorMessage)), findsOneWidget);
  });

  testWidgets('lỗi máy chủ khác và mất mạng: giữ tấm và chữ đang sửa, báo lỗi trong tấm', (tester) async {
    final repo = FakeProfileRepository(profile: _binh)..saveFailure = const ServerFailure();
    await _openSheet(tester, repo);
    await tester.enterText(_field(0), 'Bình mới');
    await tester.pumpAndSettle();

    await tester.tap(_inSheet(find.widgetWithText(AppButton, L10n.save)));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(_inSheet(find.text('Bình mới')), findsOneWidget);
    expect(_inSheet(find.text(_vi.stateErrorMessage)), findsOneWidget);

    repo.saveFailure = const OfflineFailure();
    await tester.tap(_inSheet(find.widgetWithText(AppButton, L10n.save)));
    await tester.pumpAndSettle();
    expect(_inSheet(find.text(_vi.stateOfflineMessage)), findsOneWidget);
  });

  group('TC-11 · kiểm tên người dùng khi gõ', () {
    testWidgets('sai định dạng: khoá Lưu, không gọi máy chủ', (tester) async {
      final repo = FakeProfileRepository(profile: _binh);
      await _openSheet(tester, repo);

      await tester.enterText(_field(1), 'ab');
      await tester.pump(_debounce);
      await tester.pumpAndSettle();
      expect(_inSheet(find.text(L10n.meUsernameShort)), findsOneWidget);
      expect(_save(tester).onPressed, isNull);

      await tester.enterText(_field(1), 'a-b');
      await tester.pump(_debounce);
      await tester.pumpAndSettle();
      expect(_inSheet(find.text(L10n.meUsernameChars)), findsOneWidget);
      expect(_save(tester).onPressed, isNull);

      expect(repo.checked, isEmpty);
    });

    testWidgets('tên đang dùng của mình: không gọi máy chủ', (tester) async {
      final repo = FakeProfileRepository(profile: _binh);
      await _openSheet(tester, repo);

      await tester.enterText(_field(1), 'Binh_NG');
      await tester.pump(_debounce);
      await tester.pumpAndSettle();

      expect(repo.checked, isEmpty);
      expect(_save(tester).onPressed, isNotNull);
    });

    testWidgets('tên đã có người dùng: sau 400 ms báo và khoá Lưu; trước 400 ms chưa gọi', (tester) async {
      final repo = FakeProfileRepository(profile: _binh, taken: {'taken_name'});
      await _openSheet(tester, repo);

      await tester.enterText(_field(1), 'taken_name');
      await tester.pump(const Duration(milliseconds: 200));
      expect(repo.checked, isEmpty);

      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();
      expect(repo.checked, ['taken_name']);
      expect(_inSheet(find.text(L10n.meUsernameTaken)), findsOneWidget);
      expect(_save(tester).onPressed, isNull);
    });

    testWidgets('chỉ áp kết quả của lần gõ mới nhất', (tester) async {
      final repo = FakeProfileRepository(profile: _binh, taken: {'taken_name'})..availabilityGate = Completer<void>();
      await _openSheet(tester, repo);

      await tester.enterText(_field(1), 'taken_name');
      await tester.pump(_debounce);
      expect(repo.checked, ['taken_name']);

      // Gõ tiếp khi lần kiểm trước chưa có kết quả.
      await tester.enterText(_field(1), 'free_name');
      await tester.pump();
      repo.availabilityGate!.complete();
      await tester.pumpAndSettle();

      expect(_inSheet(find.text(L10n.meUsernameTaken)), findsNothing);
      expect(_inSheet(find.text(L10n.meUsernameTip)), findsOneWidget);
      await tester.pump(_debounce);
      await tester.pumpAndSettle();
    });
  });

  testWidgets('TC-14 · đóng tấm khi chưa lưu, mở lại thấy phần đang sửa; lưu xong mở lại thấy giá trị máy chủ',
      (tester) async {
    final repo = FakeProfileRepository(profile: _binh);
    await _openSheet(tester, repo);

    await tester.enterText(_field(0), 'Bình mới');
    await tester.pumpAndSettle();
    Navigator.of(tester.element(find.byType(BottomSheet))).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('me-edit')));
    await tester.pumpAndSettle();
    expect(_inSheet(find.text('Bình mới')), findsOneWidget);

    final container = ProviderScope.containerOf(tester.element(find.byType(MeScreen)));
    expect(container.read(profileDraftProvider), isNotNull);

    await tester.tap(_inSheet(find.widgetWithText(AppButton, L10n.save)));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    expect(container.read(profileDraftProvider), isNull);
    expect(repo.saved.single.displayName, 'Bình mới');
    await tester.tap(find.byKey(const Key('me-edit')));
    await tester.pumpAndSettle();
    expect(_inSheet(find.text('Bình mới')), findsOneWidget);
  });

  group('TASK-167 · công tắc Hồ sơ công khai', () {
    testWidgets('TC-T167-3 · vị trí và câu giải thích theo giá trị máy chủ', (tester) async {
      await _openSheet(tester, FakeProfileRepository(profile: _withVisibility(ProfileVisibility.public)));

      expect(_isPublic(tester), isTrue);
      expect(_inSheet(find.text(_publicOn)), findsOneWidget);
      expect(_inSheet(find.text(_publicOff)), findsNothing);
    });

    testWidgets('TC-T167-3 · hồ sơ riêng tư: công tắc tắt', (tester) async {
      await _openSheet(tester, FakeProfileRepository(profile: _binh));

      expect(_isPublic(tester), isFalse);
      expect(_inSheet(find.text(_publicOff)), findsOneWidget);
      expect(_inSheet(find.text(_publicOn)), findsNothing);
    });

    testWidgets('TC-T167-4 · chạm vào chữ thì đổi, chưa gọi máy chủ', (tester) async {
      final repo = FakeProfileRepository(profile: _binh);
      await _openSheet(tester, repo);

      await _toggle(tester);

      expect(_isPublic(tester), isTrue);
      expect(_inSheet(find.text(_publicOn)), findsOneWidget);
      expect(repo.saved, isEmpty);
    });

    testWidgets('TC-T167-5 · bật rồi Lưu: gửi public, mở lại thấy bật', (tester) async {
      final repo = FakeProfileRepository(profile: _binh);
      await _openSheet(tester, repo);

      await _toggle(tester);
      await _tapSave(tester);

      expect(repo.saved.single.visibility, ProfileVisibility.public);
      expect(find.byType(BottomSheet), findsNothing);
      expect(find.text(L10n.meProfileSaved), findsOneWidget);

      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      await _reopenSheet(tester);
      expect(_isPublic(tester), isTrue);
    });

    testWidgets('TC-T167-6 · chỉ sửa giới thiệu vẫn gửi giá trị đang hiện', (tester) async {
      final repo = FakeProfileRepository(profile: _withVisibility(ProfileVisibility.public));
      await _openSheet(tester, repo);

      await tester.enterText(_field(2), 'Mê núi');
      await tester.pumpAndSettle();
      await _tapSave(tester);

      expect(repo.saved.single.visibility, ProfileVisibility.public);
    });

    testWidgets('TC-T167-7 · tắt rồi Lưu: gửi private', (tester) async {
      final repo = FakeProfileRepository(profile: _withVisibility(ProfileVisibility.public));
      await _openSheet(tester, repo);

      await _toggle(tester);
      await _tapSave(tester);

      expect(repo.saved.single.visibility, ProfileVisibility.private);
    });

    testWidgets('TC-T167-8 · đang lưu thì bấm công tắc không đổi', (tester) async {
      final repo = FakeProfileRepository(profile: _binh)..saveGate = Completer<void>();
      await _openSheet(tester, repo);

      await tester.tap(_inSheet(find.widgetWithText(AppButton, L10n.save)));
      await tester.pump();
      // Kiểm sau từng lần chạm: hai lần chạm liền nhau sẽ tự triệt tiêu khi mất chốt "đang lưu".
      await tester.tap(_inSheet(find.text(_publicTitle)));
      await tester.pump();
      expect(_isPublic(tester), isFalse);
      await tester.tap(_inSheet(find.byType(Switch)));
      await tester.pump();
      expect(_isPublic(tester), isFalse);

      repo.saveGate!.complete();
      await tester.pumpAndSettle();
      expect(repo.saved.single.visibility, ProfileVisibility.private);
    });

    for (final (name, failure) in <(String, Failure?)>[
      ('mất mạng', const OfflineFailure()),
      ('lỗi máy chủ', const ServerFailure()),
      ('409', null),
    ]) {
      testWidgets('TC-T167-9 · lưu lỗi ($name): tấm còn mở, công tắc giữ vị trí, có câu lỗi', (tester) async {
        // `null`: 409 do tên người dùng đã có; kiểm khi gõ bị lỗi mạng nên chỉ lúc lưu mới chặn.
        final repo = FakeProfileRepository(profile: _binh, taken: {'an_le'})
          ..saveFailure = failure
          ..availabilityFailure = const NetworkFailure();
        await _openSheet(tester, repo);
        if (failure == null) {
          await tester.enterText(_field(1), 'an_le');
          await tester.pump(_debounce);
          await tester.pumpAndSettle();
        }

        await _toggle(tester);
        await _tapSave(tester);

        expect(find.byType(BottomSheet), findsOneWidget);
        expect(_isPublic(tester), isTrue);
        final message = switch (failure) {
          OfflineFailure() => _vi.stateOfflineMessage,
          null => L10n.meUsernameTaken,
          _ => _vi.stateErrorMessage,
        };
        expect(_inSheet(find.text(message)), findsOneWidget);
      });
    }

    testWidgets('TC-T167-10 · đóng tấm chưa lưu rồi mở lại: còn bật', (tester) async {
      await _openSheet(tester, FakeProfileRepository(profile: _binh));

      await _toggle(tester);
      await _closeSheet(tester);
      await _reopenSheet(tester);

      expect(_isPublic(tester), isTrue);
    });

    testWidgets('TC-T167-10 · bản đang sửa của tài khoản khác: theo giá trị máy chủ', (tester) async {
      await _openSheet(tester, FakeProfileRepository(profile: _binh));
      await _closeSheet(tester);
      ProviderScope.containerOf(tester.element(find.byType(MeScreen))).read(profileDraftProvider.notifier).keep(
            const ProfileDraft(
              accountId: 'tai-khoan-khac',
              displayName: 'An',
              username: 'an_le',
              bio: '',
              visibility: ProfileVisibility.public,
            ),
          );

      await _reopenSheet(tester);

      expect(_isPublic(tester), isFalse);
    });

    testWidgets('TC-T167-14 · chưa chạm công tắc thì mở lại theo hồ sơ đọc gần nhất', (tester) async {
      final repo = FakeProfileRepository(profile: _withVisibility(ProfileVisibility.public));
      await _openSheet(tester, repo);
      await tester.enterText(_field(2), 'Mê núi');
      await tester.pumpAndSettle();
      await _closeSheet(tester);

      repo.profile = _withVisibility(ProfileVisibility.private);
      ProviderScope.containerOf(tester.element(find.byType(MeScreen)))
          .read(myProfileControllerProvider.notifier)
          .retry();
      await tester.pumpAndSettle();
      await _reopenSheet(tester);

      expect(_inSheet(find.text('Mê núi')), findsOneWidget);
      expect(_isPublic(tester), isFalse);
      await _tapSave(tester);
      expect(repo.saved.single.visibility, ProfileVisibility.private);
    });

    testWidgets('TC-T167-11 · 360 × 780, chữ 130%: không tràn, hàng ≥ 48dp, cuộn tới được Lưu', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final repo = FakeProfileRepository(profile: _withVisibility(ProfileVisibility.public));
      await _openSheet(tester, repo, size: const Size(1080, 2340));

      final row = _inSheet(find.byType(AppSwitchRow));
      expect(tester.getSize(row).height, greaterThanOrEqualTo(48));
      await tester.ensureVisible(_inSheet(find.widgetWithText(AppButton, L10n.save)));
      await tester.pumpAndSettle();
      await _tapSave(tester);

      expect(tester.takeException(), isNull);
      expect(repo.saved, hasLength(1));
    });

    testWidgets('TC-T167-12 · trình đọc màn hình đọc một mục có tên, câu giải thích, trạng thái, chạm được',
        (tester) async {
      final semantics = tester.ensureSemantics();
      await _openSheet(tester, FakeProfileRepository(profile: _binh));

      expect(
        tester.getSemantics(_inSheet(find.text(_publicTitle))),
        isSemantics(
          label: '$_publicTitle\n$_publicOff',
          hasToggledState: true,
          isToggled: false,
          hasTapAction: true,
        ),
      );
      semantics.dispose();
    });
  });

  testWidgets('TC-T169-14: đổi ảnh trong tấm có hiệu lực ngay, giữ chữ đang sửa, báo và hoàn tác ngay trong tấm', (
    tester,
  ) async {
    registerFallbackValue(MediaKind.avatar);
    registerFallbackValue(_ticket);
    registerFallbackValue(Uint8List(0));
    final repo = FakeProfileRepository(profile: _binh);
    await _openSheet(tester, repo);
    const hint = 'Ảnh đổi ngay, không cần bấm Lưu.';
    expect(_inSheet(find.text(hint)), findsOneWidget);

    await tester.enterText(_field(0), 'Tên đang gõ');
    await tester.pumpAndSettle();
    await tester.tap(_inSheet(find.byType(MeAvatar)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chọn từ thư viện'));
    await tester.pumpAndSettle();

    expect(repo.avatarCalls, ['B']);
    expect(repo.saved, isEmpty);
    expect(_inSheet(find.text('Tên đang gõ')), findsOneWidget);
    expect(_save(tester).onPressed, isNotNull);
    expect(_inSheet(find.text(L10n.mePhotoChanged)), findsOneWidget);
    expect(_inSheet(find.text(hint)), findsNothing);
    expect(find.byType(SnackBar), findsNothing);

    await tester.tap(_inSheet(find.text(L10n.meUndo)));
    await tester.pumpAndSettle();
    expect(repo.avatarCalls, ['B', null]);
    expect(_inSheet(find.text(hint)), findsOneWidget);
  });

  group('TASK-169 · ảnh trong tấm Sửa hồ sơ', () {
    setUpAll(() {
      registerFallbackValue(MediaKind.avatar);
      registerFallbackValue(_ticket);
      registerFallbackValue(Uint8List(0));
    });

    FakeProfileRepository withAvatar() =>
        FakeProfileRepository(profile: _binh.withAvatar(FakeProfileRepository.avatarFor('A')));
    Future<void> openPhotoSheet(WidgetTester tester) async {
      await tester.tap(_inSheet(find.byType(MeAvatar)));
      await tester.pumpAndSettle();
    }

    testWidgets('AC-T169-1: hiện ảnh trên máy chủ; kết quả trong tấm tự hết sau 5 giây', (tester) async {
      await _openSheet(tester, withAvatar());
      expect(tester.widget<MeAvatar>(_inSheet(find.byType(MeAvatar))).imageUrl, 'https://i.test/A');

      await openPhotoSheet(tester);
      await tester.tap(find.text('Dùng hình mặc định'));
      await tester.pumpAndSettle();
      expect(_inSheet(find.text('Đã về hình mặc định')), findsOneWidget);
      expect(tester.widget<MeAvatar>(_inSheet(find.byType(MeAvatar))).imageUrl, isNull);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      expect(_inSheet(find.text('Đã về hình mặc định')), findsNothing);
      expect(_inSheet(find.text('Ảnh đổi ngay, không cần bấm Lưu.')), findsOneWidget);
    });

    testWidgets('đang lưu hồ sơ thì không mở tấm chọn ảnh: lưu xong đóng đúng tấm Sửa hồ sơ', (tester) async {
      final repo = withAvatar()..saveGate = Completer<void>();
      await _openSheet(tester, repo);
      await tester.tap(_inSheet(find.widgetWithText(AppButton, L10n.save)));
      await tester.pump();
      await tester.tap(_inSheet(find.byType(MeAvatar)));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Chọn từ thư viện'), findsNothing);

      repo.saveGate!.complete();
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsNothing);
      expect(find.text(L10n.meProfileSaved), findsOneWidget);
    });

    testWidgets('360 × 780, chữ 130%, có câu lỗi: không tràn', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await _openSheet(tester, withAvatar()..avatarFailure = const OfflineFailure(), size: const Size(1080, 2340));
      await openPhotoSheet(tester);
      await tester.tap(find.text('Chọn từ thư viện'));
      await tester.pumpAndSettle();
      expect(_inSheet(find.text('Thử lại')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
