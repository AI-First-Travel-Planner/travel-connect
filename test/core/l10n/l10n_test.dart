import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app.dart';
import 'package:travel_connect/app/launch_store.dart';
import 'package:travel_connect/app/shell/app_bottom_nav.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/l10n/l10n_context.dart';
import 'package:travel_connect/core/l10n/strings.dart';

import '../../support/auth_mocks.dart';
import '../../support/profile_scope.dart';

void main() {
  group('TC-06 ARB và context.l10n', () {
    final vi = lookupAppLocalizations(const Locale('vi'));

    test('khoá ARB trùng từng ký tự với hằng L10n cùng nghĩa', () {
      expect(vi.navHome, L10n.navHome);
      expect(vi.navExplore, L10n.navExplore);
      expect(vi.navNew, L10n.navNew);
      expect(vi.navSocial, L10n.navSocial);
      expect(vi.navMe, L10n.navMe);
      expect(vi.notBuilt, L10n.notBuilt);
      expect(vi.stateLoading, L10n.loading);
      expect(vi.stateEmptyDefault, L10n.empty);
      expect(vi.stateRetry, L10n.retry);
    });

    test('chỉ một locale vi', () {
      expect(AppLocalizations.supportedLocales, [const Locale('vi')]);
    });

    test('mã tham chiếu thế correlationId vào câu', () {
      expect(vi.stateErrorReference('abc'), 'Mã tham chiếu: abc');
    });

    testWidgets('không có delegate thì context.l10n trả bản tiếng Việt, không ném lỗi', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: Builder(builder: (context) => Text(context.l10n.navHome)),
      ));
      expect(find.text('Trang chủ'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('có delegate thì context.l10n đọc từ AppLocalizations của cây', (tester) async {
      await tester.pumpWidget(MaterialApp(
        locale: const Locale('vi'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Builder(builder: (context) => Text(context.l10n.stateRetry)),
      ));
      expect(find.text('Thử lại'), findsOneWidget);
    });

    testWidgets('AppBottomNav trong MaterialApp có delegate: 4 nhãn chữ, nút giữa đọc "Tạo mới"', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(MaterialApp(
        locale: const Locale('vi'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          bottomNavigationBar: AppBottomNav(index: 0, onSelect: (_) {}, onCreate: () {}),
        ),
      ));
      for (final label in ['Trang chủ', 'Khám phá', 'Cộng đồng', 'Tài khoản']) {
        expect(find.text(label), findsOneWidget, reason: label);
      }
      // Nút giữa theo prototype không có chữ, chỉ có nhãn cho trình đọc màn hình (Sang chốt 22/12).
      expect(find.bySemanticsLabel('Tạo mới'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('TravelConnectApp chạy locale vi duy nhất, thanh điều hướng lấy chữ từ ARB', (tester) async {
      await tester.pumpWidget(withFakeProfile(TravelConnectApp(authRepository: MockAuthRepository(), launch: LaunchStore(onboarded: true, signedIn: true))));

      final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(app.locale, const Locale('vi'));
      expect(app.supportedLocales, [const Locale('vi')]);
      expect(find.text('Trang chủ'), findsWidgets);

      final context = tester.element(find.byType(Scaffold).first);
      expect(AppLocalizations.of(context), isNotNull);
      expect(MaterialLocalizations.of(context).backButtonTooltip, 'Quay lại');
    });
  });
}
