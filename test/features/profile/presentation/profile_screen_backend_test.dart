// TASK-014 · TC-06 → TC-10: RD-73 đọc và lưu hồ sơ du lịch qua repository (account-api v1.2 §2.7, §2.8).

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/models/travel_profile.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart';
import 'package:travel_connect/core/widgets/state_view.dart';
import 'package:travel_connect/features/profile/data/fake_travel_profile_repository.dart';
import 'package:travel_connect/features/profile/domain/travel_preferences.dart';
import 'package:travel_connect/features/profile/presentation/profile_screen.dart';
import 'package:travel_connect/features/profile/state/travel_profile_controller.dart';

final _vi = lookupAppLocalizations(const Locale('vi'));

const _server = TravelPreferences(
  age: 29,
  interests: {TravelInterest.food},
  style: TravelStyle.balanced,
  budgetVnd: 8000000,
  transport: TransportMode.motorbike,
);

Future<AppState> _pump(WidgetTester tester, FakeTravelProfileRepository repo) async {
  tester.view.physicalSize = const Size(1200, 4200);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final state = AppState();
  addTearDown(state.dispose);
  await tester.pumpWidget(ProviderScope(
    overrides: [travelProfileRepositoryProvider.overrideWithValue(repo)],
    retry: (_, _) => null,
    child: AppScope(
      state: state,
      child: MaterialApp(theme: AppTheme.light(), home: const ProfileScreen()),
    ),
  ));
  return state;
}

Finder _saveButton() => find.widgetWithText(AppButton, L10n.profileSave);

/// Ô sở thích [label] đang ở trạng thái chọn.
Finder _likeSelected(String label) => find.byWidgetPredicate(
      (w) => w is Semantics && w.properties.label == label && w.properties.selected == true,
    );

AppButton _save(WidgetTester tester) => tester.widget<AppButton>(_saveButton().first);

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder, warnIfMissed: false);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('TC-06 · đang tải: StateView, chưa có nút Lưu; xong thì hiện đúng hồ sơ máy chủ', (tester) async {
    final repo = FakeTravelProfileRepository(profile: _server)..fetchGate = Completer<void>();
    await _pump(tester, repo);
    await tester.pump();

    expect(find.byType(StateView), findsOneWidget);
    expect(_saveButton(), findsNothing);
    expect(find.text(L10n.profileTitle), findsOneWidget);

    repo.fetchGate!.complete();
    await tester.pumpAndSettle();

    expect(find.byType(StateView), findsNothing);
    expect(find.text('Xe máy'), findsOneWidget);
    expect(find.text('8.000.000 đ'), findsOneWidget);
    expect(find.text(L10n.profileAgeValue(29)), findsOneWidget);
    expect(_save(tester).onPressed, isNull);
  });

  testWidgets('TC-06b · đọc xong thì chép sang AppState.profile để RD-31 dùng', (tester) async {
    final state = await _pump(tester, FakeTravelProfileRepository(profile: _server));
    await tester.pumpAndSettle();

    expect(state.profile.likes, {0});
    expect(state.profile.style, 1);
    expect(state.profile.near, {1});
    expect(state.profile.money, 8000000);
  });

  testWidgets('TC-07 · đọc lỗi máy chủ: câu lỗi chung với Thử lại; Thử lại đọc lại', (tester) async {
    final repo = FakeTravelProfileRepository(profile: _server)..fetchFailure = const ServerFailure();
    await _pump(tester, repo);
    await tester.pumpAndSettle();

    expect(find.text(_vi.stateErrorMessage), findsOneWidget);
    expect(_saveButton(), findsNothing);

    repo
      ..fetchFailure = null
      ..fetchGate = Completer<void>();
    await tester.tap(find.text(_vi.stateRetry));
    await tester.pump();
    // Đang đọc lại: hiện đang tải, không để nguyên câu lỗi cũ.
    expect(find.text(_vi.stateErrorMessage), findsNothing);
    expect(find.byType(StateView), findsOneWidget);

    repo.fetchGate!.complete();
    await tester.pumpAndSettle();
    expect(repo.fetchCount, 2);
    expect(find.text('Xe máy'), findsOneWidget);
  });

  testWidgets('TC-07b · mất mạng khi đọc: câu mất mạng với Thử lại', (tester) async {
    final repo = FakeTravelProfileRepository(profile: _server)..fetchFailure = const OfflineFailure();
    await _pump(tester, repo);
    await tester.pumpAndSettle();

    expect(find.text(_vi.stateOfflineMessage), findsOneWidget);
    expect(find.text(_vi.stateRetry), findsOneWidget);
  });

  testWidgets('TC-08 · đổi phong cách rồi Lưu: vòng chờ, báo đã lưu, nút mờ, AppState đổi', (tester) async {
    final repo = FakeTravelProfileRepository(profile: _server);
    final state = await _pump(tester, repo);
    await tester.pumpAndSettle();

    await _tap(tester, find.text(TravelOptions.styles[2]));
    expect(_save(tester).onPressed, isNotNull);

    repo.saveGate = Completer<void>();
    await tester.ensureVisible(_saveButton());
    await tester.tap(_saveButton());
    await tester.pump();
    expect(_save(tester).busy, isTrue);

    repo.saveGate!.complete();
    await tester.pumpAndSettle();

    expect(repo.saved.single.style, TravelStyle.comfort);
    expect(repo.saved.single.transport, TransportMode.motorbike);
    expect(find.text(L10n.profileSaved), findsOneWidget);
    expect(_save(tester).onPressed, isNull);
    expect(state.profile.style, 2);
  });

  testWidgets('TC-08b · đang lưu: bấm Lưu lần nữa không gửi lần hai, chạm mục khác không đổi gì', (tester) async {
    final repo = FakeTravelProfileRepository(profile: _server);
    await _pump(tester, repo);
    await tester.pumpAndSettle();

    await _tap(tester, find.text(TravelOptions.styles[2]));
    repo.saveGate = Completer<void>();
    await tester.ensureVisible(_saveButton());
    await tester.tap(_saveButton());
    await tester.pump();
    await tester.tap(_saveButton(), warnIfMissed: false);
    await tester.pump();
    // Chạm một ô sở thích trong lúc đang lưu: không được nhận, để khỏi mất thay đổi khi lưu xong.
    await tester.tap(find.text(TravelOptions.likes[1]), warnIfMissed: false);
    await tester.pump();
    expect(_likeSelected(TravelOptions.likes[1]), findsNothing);

    repo.saveGate!.complete();
    await tester.pumpAndSettle();
    expect(repo.saved, hasLength(1));
    expect(repo.saved.single.interests, {TravelInterest.food});
    expect(_save(tester).onPressed, isNull);
  });

  testWidgets('TC-09 · lưu nhận 422 usualBudgetVnd: câu máy chủ dưới dòng Ngân sách, giữ lựa chọn', (tester) async {
    final repo = FakeTravelProfileRepository(profile: _server)
      ..saveFailure = const ApiFailure(
        code: 'ACCOUNT_PROFILE_INVALID',
        fieldErrors: [
          FieldError(field: 'usualBudgetVnd', code: 'ACCOUNT_PROFILE_BUDGET_NOT_POSITIVE', messageVi: 'Ngân sách phải lớn hơn 0.'),
        ],
      );
    await _pump(tester, repo);
    await tester.pumpAndSettle();

    await _tap(tester, find.text(TravelOptions.styles[0]));
    await _tap(tester, _saveButton());

    expect(find.text('Ngân sách phải lớn hơn 0.'), findsOneWidget);
    expect(_save(tester).onPressed, isNotNull);
    expect(repo.saved.single.style, TravelStyle.budget);
  });

  testWidgets('TC-09b · 422 chỉ có field ngoài màn: báo lỗi chung, không im lặng', (tester) async {
    final repo = FakeTravelProfileRepository(profile: _server)
      ..saveFailure = const ApiFailure(
        code: 'ACCOUNT_PROFILE_INVALID',
        fieldErrors: [FieldError(field: 'updatedAt', code: 'X', messageVi: 'Không hợp lệ.')],
      );
    await _pump(tester, repo);
    await tester.pumpAndSettle();

    await _tap(tester, find.text(TravelOptions.styles[0]));
    await _tap(tester, _saveButton());

    expect(find.text(_vi.stateErrorMessage), findsOneWidget);
  });

  testWidgets('TC-10 · lưu lỗi máy chủ rồi mất mạng: báo lỗi, nút còn sáng, lựa chọn giữ', (tester) async {
    final repo = FakeTravelProfileRepository(profile: _server)..saveFailure = const ServerFailure();
    await _pump(tester, repo);
    await tester.pumpAndSettle();

    await _tap(tester, find.text(TravelOptions.styles[0]));
    await _tap(tester, _saveButton());
    expect(find.text(_vi.stateErrorMessage), findsOneWidget);
    expect(_save(tester).onPressed, isNotNull);

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    repo.saveFailure = const OfflineFailure();
    await _tap(tester, _saveButton());
    expect(find.text(_vi.stateOfflineMessage), findsOneWidget);
    expect(_save(tester).onPressed, isNotNull);
    expect(repo.saved.last.style, TravelStyle.budget);
  });
}
