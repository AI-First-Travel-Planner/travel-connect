// TASK-016 · TC-09, TC-10, TC-11, TC-14: tấm Sửa hồ sơ (RD-36f) lưu qua máy chủ, kiểm tên khi gõ, giữ bản đang sửa.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart';
import 'package:travel_connect/features/profile/data/fake_profile_repository.dart';
import 'package:travel_connect/features/profile/domain/my_profile.dart';
import 'package:travel_connect/features/profile/presentation/me_screen.dart';
import 'package:travel_connect/features/profile/state/my_profile_controller.dart';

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

Future<void> _openSheet(WidgetTester tester, FakeProfileRepository repo) async {
  tester.view.physicalSize = const Size(1200, 3600);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final state = AppState();
  addTearDown(state.dispose);
  await tester.pumpWidget(ProviderScope(
    overrides: [profileRepositoryProvider.overrideWithValue(repo)],
    retry: (_, _) => null,
    child: AppScope(
      state: state,
      child: MaterialApp(theme: AppTheme.light(), home: const MeScreen()),
    ),
  ));
  await tester.pumpAndSettle();
  await tester.tap(find.text(L10n.meEdit));
  await tester.pumpAndSettle();
}

Finder _inSheet(Finder matching) => find.descendant(of: find.byType(BottomSheet), matching: matching);
Finder _field(int i) => _inSheet(find.byType(TextField)).at(i);
AppButton _save(WidgetTester tester) => tester.widget<AppButton>(_inSheet(find.widgetWithText(AppButton, L10n.save)));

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

    await tester.tap(find.text(L10n.meEdit));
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
    await tester.tap(find.text(L10n.meEdit));
    await tester.pumpAndSettle();
    expect(_inSheet(find.text('Bình mới')), findsOneWidget);
  });
}
