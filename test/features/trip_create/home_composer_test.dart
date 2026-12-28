// BUG-010: ô nhập "Ví dụ: Đà Lạt, thích cà phê" ở Trang chủ phải chạm được ở mọi điểm của thẻ.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/app/shell/app_bottom_nav.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/features/profile/data/fake_profile_repository.dart';
import 'package:travel_connect/features/profile/state/my_profile_controller.dart';
import 'package:travel_connect/features/trip_create/presentation/home_screen.dart';
import '../../support/profile_scope.dart' show legacyTripOverride;

Future<void> _pumpHome(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final state = AppState();
  addTearDown(state.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [profileRepositoryProvider.overrideWithValue(FakeProfileRepository()), legacyTripOverride],
      retry: (_, _) => null,
      child: AppScope(
        state: state,
        child: MaterialApp(theme: AppTheme.light(), home: const HomeScreen()),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

bool _composerFocused(WidgetTester tester) =>
    tester.widget<EditableText>(find.byType(EditableText)).focusNode.hasFocus;

void main() {
  group('BUG-010 ô nhập ở Trang chủ', () {
    testWidgets('chạm nửa trên của ô thì ô có focus', (tester) async {
      await _pumpHome(tester);
      expect(_composerFocused(tester), isFalse);

      final field = find.byType(TextField);
      await tester.tapAt(tester.getTopLeft(field) + const Offset(40, 8));
      await tester.pump();

      expect(_composerFocused(tester), isTrue);
    });

    testWidgets('chạm giữa ô thì ô có focus và gõ được chữ', (tester) async {
      await _pumpHome(tester);

      await tester.tap(find.byType(TextField));
      await tester.pump();
      expect(_composerFocused(tester), isTrue);

      await tester.enterText(find.byType(TextField), 'Đà Lạt, thích cà phê');
      await tester.pump();
      expect(find.text('Đà Lạt, thích cà phê'), findsOneWidget);
    });

    testWidgets('chạm nửa dưới của ô thì ô có focus', (tester) async {
      await _pumpHome(tester);

      final field = find.byType(TextField);
      await tester.tapAt(tester.getBottomLeft(field) + const Offset(40, -8));
      await tester.pump();

      expect(_composerFocused(tester), isTrue);
    });

    testWidgets('thẻ chồng lên nền đầu trang, không chừa khoảng trống thừa dưới thẻ', (tester) async {
      await _pumpHome(tester);

      final header = tester.getRect(find.text(L10n.homeQuestion));
      final card = tester.getRect(find.byType(TextField));
      // Ô nhập nằm dưới câu hỏi đầu trang, không đè lên chữ.
      expect(card.top, greaterThan(header.bottom));

      // Khoảng giữa nút "Lên lịch với AI" và tiêu đề mục kế tiếp chỉ là khoảng cách mục (bản cũ dư 72dp nên đo được 115dp).
      final plan = tester.getRect(find.text(L10n.homePlan));
      final ideas = tester.getRect(find.text(L10n.homeIdeas));
      expect(ideas.top - plan.bottom, lessThan(72));
    });
  });
  group('BUG-023 thanh điều hướng khi mở bàn phím', () {
    testWidgets('bàn phím mở thì thanh vẫn ở đáy màn, không trồi lên theo bàn phím', (tester) async {
      await _pumpHome(tester);
      final screenBottom = tester.view.physicalSize.height / tester.view.devicePixelRatio;
      expect(tester.getRect(find.byType(AppBottomNav)).bottom, screenBottom);

      // Bàn phím cao 300dp.
      tester.view.viewInsets = const FakeViewPadding(bottom: 900);
      await tester.pumpAndSettle();

      expect(tester.getRect(find.byType(AppBottomNav)).bottom, screenBottom);
    });

    testWidgets('không có bàn phím thì nội dung chạy tới đáy màn, thanh nổi bên trên', (tester) async {
      await _pumpHome(tester);
      final screenBottom = tester.view.physicalSize.height / tester.view.devicePixelRatio;
      expect(tester.getRect(find.byType(ListView).first).bottom, screenBottom);
    });

    testWidgets('bàn phím mở thì thân màn co lại, ô nhập vẫn nằm trên bàn phím', (tester) async {
      await _pumpHome(tester);
      tester.view.viewInsets = const FakeViewPadding(bottom: 900);
      await tester.pumpAndSettle();

      final keyboardTop = (tester.view.physicalSize.height - 900) / tester.view.devicePixelRatio;
      // Vùng cuộn kết thúc ở mép bàn phím: tắt co thân màn thì vùng cuộn chui xuống dưới bàn phím.
      expect(tester.getRect(find.byType(ListView).first).bottom, lessThanOrEqualTo(keyboardTop));
      expect(tester.getRect(find.byType(TextField)).bottom, lessThan(keyboardTop));
    });
  });
}
