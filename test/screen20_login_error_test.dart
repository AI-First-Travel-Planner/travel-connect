import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/theme/app_theme.dart';
import 'package:travel_connect/features/auth/presentation/login_screen.dart';

Widget _host(Widget home) => MaterialApp(theme: buildAppTheme(), home: home);

void main() {
  testWidgets(
      'đăng nhập lỗi trong debug hiện màn 20, sửa email thì xoá lỗi và vào Trang chủ',
      (tester) async {
    var loggedIn = false;
    await tester.pumpWidget(
      _host(LoginScreen(onLoginSuccess: () => loggedIn = true)),
    );

    await tester.enterText(find.byType(TextField).at(0), 'loi@example.com');
    await tester.enterText(find.byType(TextField).at(1), 'Test12345');
    await tester.tap(find.text('Đăng nhập'));
    await tester.pump();

    expect(
      find.text('Email hoặc mật khẩu không đúng. Vui lòng thử lại.'),
      findsOneWidget,
    );
    expect(find.text('Mật khẩu không đúng'), findsNothing);
    expect(loggedIn, isFalse);

    await tester.enterText(find.byType(TextField).at(0), 'test@example.com');
    await tester.pump();
    expect(
      find.text('Email hoặc mật khẩu không đúng. Vui lòng thử lại.'),
      findsNothing,
    );

    await tester.tap(find.text('Đăng nhập'));
    await tester.pump();
    expect(loggedIn, isTrue);
  });

  testWidgets('đăng nhập kiểm tra ô trống và email sai định dạng trước',
      (tester) async {
    var loggedIn = false;
    await tester.pumpWidget(
      _host(LoginScreen(onLoginSuccess: () => loggedIn = true)),
    );

    await tester.tap(find.text('Đăng nhập'));
    await tester.pump();

    expect(find.text('Vui lòng nhập email.'), findsOneWidget);
    expect(find.text('Vui lòng nhập mật khẩu.'), findsOneWidget);
    expect(loggedIn, isFalse);

    await tester.enterText(find.byType(TextField).at(0), 'abc');
    await tester.enterText(find.byType(TextField).at(1), 'Test12345');
    await tester.tap(find.text('Đăng nhập'));
    await tester.pump();

    expect(find.text('Vui lòng nhập đúng định dạng email.'), findsOneWidget);
    expect(loggedIn, isFalse);
  });
}
