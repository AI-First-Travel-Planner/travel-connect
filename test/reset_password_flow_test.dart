import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/theme/app_theme.dart';
import 'package:travel_connect/features/auth/presentation/login_screen.dart';
import 'package:travel_connect/features/auth/presentation/reset_password_screen.dart';

Widget _host(Widget home) => MaterialApp(theme: buildAppTheme(), home: home);

void main() {
  testWidgets('Quên mật khẩu: 01 -> 18, kiểm tra email, 19, quay lại 01',
      (tester) async {
    await tester.pumpWidget(_host(const LoginScreen()));

    await tester.scrollUntilVisible(
      find.text('Quên mật khẩu?'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Quên mật khẩu?'));
    await tester.pumpAndSettle();

    expect(find.text('Quên mật khẩu'), findsOneWidget);
    expect(
      find.text(
        'Nhập email đã đăng ký. Chúng tôi sẽ gửi liên kết để đặt lại '
        'mật khẩu.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('Gửi liên kết đặt lại'));
    await tester.pump();
    expect(find.text('Vui lòng nhập email.'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '   ');
    await tester.tap(find.text('Gửi liên kết đặt lại'));
    await tester.pump();
    expect(find.text('Vui lòng nhập email.'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'lan@');
    await tester.tap(find.text('Gửi liên kết đặt lại'));
    await tester.pump();
    expect(find.text('Vui lòng nhập đúng định dạng email.'), findsOneWidget);
    expect(find.text('lan@'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'an@example.com');
    await tester.pump();
    expect(find.text('Vui lòng nhập đúng định dạng email.'), findsNothing);
    await tester.tap(find.text('Gửi liên kết đặt lại'));
    await tester.pumpAndSettle();

    expect(find.text('Đã gửi email đặt lại mật khẩu'), findsOneWidget);

    await tester.tap(find.text('Gửi lại email'));
    await tester.pump();
    expect(find.text('Đã gửi email đặt lại mật khẩu'), findsOneWidget);
    expect(
      find.text('Đã gửi lại email đặt lại tới an@example.com (mock).'),
      findsOneWidget,
    );

    await tester.tap(find.text('Quay lại đăng nhập'));
    await tester.pumpAndSettle();
    expect(find.text('Đăng nhập'), findsWidgets);
    expect(find.text('Đã gửi email đặt lại mật khẩu'), findsNothing);
  });

  testWidgets('màn 39 kiểm tra mật khẩu, khớp thì sang màn 40 và về màn 01',
      (tester) async {
    await tester.pumpWidget(_host(const ResetPasswordScreen()));

    await tester.tap(find.text('Đặt lại mật khẩu'));
    await tester.pump();
    expect(find.text('Vui lòng nhập mật khẩu.'), findsOneWidget);
    expect(find.text('Vui lòng nhập lại mật khẩu.'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(0), 'abcdefgh');
    await tester.enterText(find.byType(TextField).at(1), 'abcdefgh');
    await tester.tap(find.text('Đặt lại mật khẩu'));
    await tester.pump();
    expect(find.text('Mật khẩu phải có ít nhất 1 chữ hoa.'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(0), 'Abcdefgh');
    await tester.tap(find.text('Đặt lại mật khẩu'));
    await tester.pump();
    expect(
      find.text('Mật khẩu phải có ít nhất 1 ký tự đặc biệt.'),
      findsOneWidget,
    );

    await tester.enterText(find.byType(TextField).at(0), 'Abcdef1!');
    await tester.enterText(find.byType(TextField).at(1), 'Abcdef2!');
    await tester.tap(find.text('Đặt lại mật khẩu'));
    await tester.pump();
    expect(find.text('Mật khẩu xác nhận chưa khớp.'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(1), 'Abcdef1!');
    await tester.tap(find.text('Đặt lại mật khẩu'));
    await tester.pumpAndSettle();
    expect(find.text('Đã đặt lại mật khẩu'), findsOneWidget);

    await tester.tap(find.text('Đăng nhập'));
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('Đã đặt lại mật khẩu'), findsNothing);
  });
}
