import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/theme/app_theme.dart';
import 'package:travel_connect/features/auth/presentation/login_screen.dart';
import 'package:travel_connect/features/auth/presentation/register_screen.dart';
import 'package:travel_connect/features/auth/presentation/verified_email_screen.dart';
import 'package:travel_connect/features/home/presentation/home_screen.dart';
import 'package:travel_connect/features/trip_create/presentation/trip_create_screen.dart';

Widget _host(Widget home) => MaterialApp(theme: buildAppTheme(), home: home);

Future<void> _confirmDestinationOrder(WidgetTester tester) async {
  if (find.text('Thứ tự điểm đến').evaluate().isEmpty) return;
  await tester.tap(find.text('Xác nhận thứ tự'));
  await tester.pumpAndSettle();
}

Future<void> _pickDestinations(WidgetTester tester, List<String> names) async {
  await tester.tap(find.text('Thêm điểm đến khác'));
  await tester.pumpAndSettle();
  for (final name in names) {
    await tester.tap(find.text(name).last);
    await tester.pump();
  }
  await tester.tap(find.textContaining('Xác nhận'));
  await tester.pumpAndSettle();
  await _confirmDestinationOrder(tester);
}

DateTime _dayFromToday(int offset) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day + offset);
}

Future<void> _pickDates(
  WidgetTester tester, {
  int departInDays = 1,
  int nights = 2,
}) async {
  final depart = _dayFromToday(departInDays);
  final target = _dayFromToday(departInDays + nights);
  await tester.tap(find.byIcon(Icons.calendar_month_outlined).first);
  await tester.pumpAndSettle();
  await tester.tap(find.text('${depart.day}').last);
  await tester.pump();
  if (target.month != depart.month) {
    await tester.tap(find.byIcon(Icons.chevron_right));
    await tester.pumpAndSettle();
  }
  await tester.tap(find.text('${target.day}').last);
  await tester.pump();
  await tester.tap(find.text('Xác nhận'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('màn 01 bấm Đăng ký mở màn 10 trống, quay lại về màn 01', (
    tester,
  ) async {
    await tester.pumpWidget(_host(const LoginScreen()));

    await tester.scrollUntilVisible(
      find.text('Đăng ký'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Đăng ký'));
    await tester.pumpAndSettle();

    expect(find.text('Tạo tài khoản'), findsOneWidget);
    for (final hint in [
      'Nhập họ và tên',
      'Nhập địa chỉ email',
      'Tối thiểu 8 ký tự',
      'Nhập lại mật khẩu',
    ]) {
      expect(find.text(hint), findsOneWidget);
    }

    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    expect(find.text('Đăng nhập'), findsWidgets);
  });

  testWidgets('màn 10 báo lỗi dưới từng ô khi dữ liệu sai', (tester) async {
    await tester.pumpWidget(_host(const RegisterScreen()));

    await tester.tap(find.text('Đăng ký').last);
    await tester.pumpAndSettle();

    expect(find.text('Vui lòng nhập họ và tên'), findsOneWidget);
    expect(find.text('Vui lòng nhập email'), findsOneWidget);
    expect(find.text('Vui lòng nhập mật khẩu'), findsOneWidget);
    expect(find.text('Vui lòng nhập lại mật khẩu'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(1), 'abc');
    await tester.enterText(find.byType(TextField).at(2), '12345678');
    await tester.enterText(find.byType(TextField).at(3), '87654321');
    await tester.tap(find.text('Đăng ký').last);
    await tester.pumpAndSettle();

    expect(find.text('Email không hợp lệ'), findsOneWidget);
    expect(find.text('Mật khẩu nhập lại không khớp'), findsOneWidget);
  });

  testWidgets('màn 10 hợp lệ chuyển màn 17 với email đã trim, lỗi thì ở lại', (
    tester,
  ) async {
    await tester.pumpWidget(_host(const RegisterScreen()));

    await tester.enterText(find.byType(TextField).at(0), 'Nguyễn Văn A');
    await tester.enterText(find.byType(TextField).at(1), '  an@example.com  ');
    await tester.enterText(find.byType(TextField).at(2), '12345678');
    await tester.enterText(find.byType(TextField).at(3), '12345678');
    await tester.tap(find.text('Đăng ký').last);
    await tester.pumpAndSettle();

    expect(find.text('Xác minh email của bạn'), findsOneWidget);
    expect(find.text('an@example.com'), findsOneWidget);

    // "Dùng email khác" quay lại màn 10 để sửa.
    await tester.tap(find.text('Dùng email khác'));
    await tester.pumpAndSettle();
    expect(find.text('Tạo tài khoản'), findsOneWidget);

    // Email sai định dạng: báo lỗi tại màn 10, không sang màn 17.
    await tester.enterText(find.byType(TextField).at(1), 'abc');
    await tester.tap(find.text('Đăng ký').last);
    await tester.pumpAndSettle();
    expect(find.text('Email không hợp lệ'), findsOneWidget);
    expect(find.text('Xác minh email của bạn'), findsNothing);
  });

  testWidgets('màn 41 -> màn 21: chọn và Lưu, mở lại vẫn thấy lựa chọn', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(const VerifiedEmailScreen(email: 'an@example.com')),
    );

    await tester.tap(find.text('Thiết lập hồ sơ du lịch (tuỳ chọn)'));
    await tester.pumpAndSettle();
    expect(find.text('Hồ sơ du lịch'), findsOneWidget);

    await tester.tap(find.text('Thiên nhiên'));
    await tester.pump();
    await tester.enterText(find.byType(TextField), '5000000');
    await tester.pump();

    await tester.tap(find.text('Lưu hồ sơ'));
    await tester.pumpAndSettle();

    // Lưu xong quay lại màn 41.
    expect(find.text('Email đã được xác minh'), findsOneWidget);

    // Mở lại màn 21: dữ liệu vẫn còn trong phiên.
    await tester.tap(find.text('Thiết lập hồ sơ du lịch (tuỳ chọn)'));
    await tester.pumpAndSettle();
    expect(find.text('5.000.000'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(Wrap).first,
        matching: find.byIcon(Icons.check),
      ),
      findsOneWidget,
    );
  });

  testWidgets('màn 41 -> màn 02 với tab Trang chủ được chọn', (tester) async {
    await tester.pumpWidget(
      _host(const VerifiedEmailScreen(email: 'an@example.com')),
    );

    expect(find.text('Email đã được xác minh'), findsOneWidget);
    expect(
      find.text(
        'Tài khoản của bạn đã sẵn sàng. Hồ sơ du lịch là tuỳ chọn, '
        'bạn có thể thiết lập sau.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('Bắt đầu lập kế hoạch'));
    await tester.pumpAndSettle();

    expect(find.text('Chuyến đi của bạn'), findsOneWidget);
    for (final label in ['Trang chủ', 'Chuyến đi', 'Bản đồ', 'Tài khoản']) {
      expect(find.text(label), findsOneWidget);
    }
    // Không còn quay lại được màn 41/17.
    expect(find.text('Email đã được xác minh'), findsNothing);
  });

  testWidgets('bấm Đăng nhập khi trống báo lỗi, nhập email rồi vào Trang chủ', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        Builder(
          builder: (context) => LoginScreen(
            onLoginSuccess: () => Navigator.of(
              context,
            ).push(MaterialPageRoute<void>(builder: (_) => const HomeScreen())),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Đăng nhập'));
    await tester.pumpAndSettle();
    expect(find.text('Vui lòng nhập email.'), findsOneWidget);
    expect(find.text('Vui lòng nhập mật khẩu.'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(0), 'test@example.com');
    await tester.tap(find.byIcon(Icons.visibility_outlined));
    await tester.pump();
    await tester.enterText(find.byType(TextField).at(1), 'Test12345');
    final loginButton = find.widgetWithText(FilledButton, 'Đăng nhập');
    await tester.ensureVisible(loginButton);
    await tester.pumpAndSettle();
    await tester.tap(loginButton);
    await tester.pumpAndSettle();

    expect(find.text('Chuyến đi của bạn'), findsOneWidget);
    for (final label in ['Trang chủ', 'Chuyến đi', 'Bản đồ', 'Tài khoản']) {
      expect(find.text(label), findsOneWidget);
    }
  });

  testWidgets(
    'từ Trang chủ bấm Tạo chuyến đi mới sang màn 03, quay lại về 4 tab',
    (tester) async {
      await tester.pumpWidget(_host(const HomeScreen()));

      await tester.tap(find.text('Tạo chuyến đi mới'));
      await tester.pumpAndSettle();

      expect(find.byType(TripCreateScreen), findsOneWidget);
      expect(find.text('Tạo chuyến đi'), findsOneWidget);
      expect(find.text('Bước 1/2 · Thông tin bắt buộc'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();

      expect(find.text('Chuyến đi của bạn'), findsOneWidget);
      for (final label in ['Trang chủ', 'Chuyến đi', 'Bản đồ', 'Tài khoản']) {
        expect(find.text(label), findsOneWidget);
      }
    },
  );

  testWidgets('màn 03 bắt đầu trống với chữ gợi ý nhạt', (tester) async {
    await tester.pumpWidget(_host(const TripCreateScreen()));

    for (final hint in [
      'Chọn điểm đến',
      'Chọn ngày đi',
      'Chọn ngày về',
      'Ví dụ: 8.000.000',
    ]) {
      expect(find.text(hint), findsOneWidget);
    }
    // Chưa có giá trị mặc định nào được ghi nhận.
    expect(find.text('Đà Nẵng'), findsNothing);
    expect(find.text('20/12/2026'), findsNothing);
  });

  testWidgets('Tiếp tục khi trống báo lỗi ngay dưới từng ô bắt buộc', (
    tester,
  ) async {
    await tester.pumpWidget(_host(const TripCreateScreen()));

    await tester.tap(find.text('Tiếp tục'));
    await tester.pumpAndSettle();

    expect(find.text('Vui lòng chọn điểm đến'), findsOneWidget);
    expect(find.text('Vui lòng chọn ngày đi'), findsOneWidget);
    expect(find.text('Vui lòng chọn ngày về'), findsOneWidget);
    expect(find.text('Vui lòng nhập ngân sách'), findsOneWidget);
    // Lỗi không vượt sang bước 2.
    expect(find.text('Tạo chuyến đi (2/2)'), findsNothing);
  });

  testWidgets('màn 23 chọn nhiều điểm đến, chip ở màn 03 xoá được từng cái', (
    tester,
  ) async {
    await tester.pumpWidget(_host(const TripCreateScreen()));

    await tester.tap(find.text('Thêm điểm đến khác'));
    await tester.pumpAndSettle();

    expect(find.text('Chọn điểm đến'), findsWidgets);
    expect(find.text('Điểm đến phổ biến'), findsOneWidget);
    expect(find.text('Miền Trung'), findsOneWidget);
    // Chưa chọn gì thì nút xác nhận bị vô hiệu.
    final confirm = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Xác nhận'),
    );
    expect(confirm.onPressed, isNull);

    await tester.tap(find.text('Đà Nẵng').last);
    await tester.pump();
    await tester.tap(find.text('Hội An').last);
    await tester.pump();
    expect(find.text('Đã chọn (2)'), findsOneWidget);
    expect(find.text('Xác nhận (2 điểm đến)'), findsOneWidget);

    await tester.tap(find.text('Xác nhận (2 điểm đến)'));
    await tester.pumpAndSettle();

    // Sang màn 26 sắp xếp thứ tự, xác nhận để quay về màn 03.
    expect(find.text('Thứ tự điểm đến'), findsOneWidget);
    await tester.tap(find.text('Xác nhận thứ tự'));
    await tester.pumpAndSettle();

    expect(find.text('Đà Nẵng'), findsOneWidget);
    expect(find.text('Hội An'), findsOneWidget);

    // Mở lại màn 23 vẫn thấy 2 điểm đã chọn.
    await tester.tap(find.text('Thêm điểm đến khác'));
    await tester.pumpAndSettle();
    expect(find.text('Đã chọn (2)'), findsOneWidget);

    // Back chưa xác nhận: dữ liệu màn 03 giữ nguyên.
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    expect(find.text('Đà Nẵng'), findsOneWidget);

    // x trên chip ở màn 03 xoá riêng từng điểm.
    await tester.tap(find.byIcon(Icons.close).first);
    await tester.pump();
    expect(find.text('Đà Nẵng'), findsNothing);
    expect(find.text('Hội An'), findsOneWidget);
  });

  testWidgets(
    'màn 23 tìm kiếm bỏ dấu, không phân biệt hoa thường, có trạng thái trống',
    (tester) async {
      await tester.pumpWidget(_host(const TripCreateScreen()));

      await tester.tap(find.text('Thêm điểm đến khác'));
      await tester.pumpAndSettle();

      final search = find.byType(TextField).first;
      await tester.enterText(search, 'da nang');
      await tester.pump();
      expect(find.text('Đà Nẵng'), findsOneWidget);
      expect(find.text('Hà Nội'), findsNothing);

      await tester.enterText(search, 'PHU QUOC');
      await tester.pump();
      expect(find.text('Phú Quốc'), findsOneWidget);

      // Đổi từ khoá vẫn giữ điểm đã chọn.
      await tester.tap(find.text('Phú Quốc').last);
      await tester.pump();
      await tester.enterText(search, 'khong-co-dau');
      await tester.pump();
      expect(find.text('Không tìm thấy điểm đến phù hợp'), findsOneWidget);
      expect(find.text('Đã chọn (1)'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.close).first);
      await tester.pump();
      expect(find.text('Điểm đến phổ biến'), findsOneWidget);
    },
  );

  testWidgets('màn 24 chọn khoảng ngày, đóng thì giữ dữ liệu cũ', (
    tester,
  ) async {
    await tester.pumpWidget(_host(const TripCreateScreen()));

    await tester.tap(find.byIcon(Icons.calendar_month_outlined).first);
    await tester.pumpAndSettle();

    expect(find.text('Chọn ngày'), findsWidgets);
    final sheet = find.byType(BottomSheet);
    expect(
      find.descendant(of: sheet, matching: find.text('Ngày đi')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: sheet, matching: find.text('Ngày về')),
      findsOneWidget,
    );
    final now = DateTime.now();
    expect(find.text('Tháng ${now.month} năm ${now.year}'), findsOneWidget);
    for (final label in ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN']) {
      expect(find.text(label), findsOneWidget);
    }
    expect(find.text('Chọn ngày đi rồi chọn ngày về'), findsOneWidget);

    final confirm = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Xác nhận'),
    );
    expect(confirm.onPressed, isNull);

    await tester.tap(find.text('${_dayFromToday(1).day}').last);
    await tester.pump();
    await tester.tap(find.text('${_dayFromToday(4).day}').last);
    await tester.pump();
    expect(find.text('4 ngày 3 đêm'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    expect(find.text('Chọn ngày đi'), findsOneWidget);

    await _pickDates(tester);
    final depart = _dayFromToday(1);
    final target = _dayFromToday(3);
    String full(DateTime d) =>
        '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
    expect(find.text(full(depart)), findsOneWidget);
    expect(find.text(full(target)), findsOneWidget);

    await tester.tap(find.byIcon(Icons.calendar_month_outlined).last);
    await tester.pumpAndSettle();
    expect(find.text('3 ngày 2 đêm'), findsOneWidget);
    await tester.tap(find.text('Đặt lại'));
    await tester.pump();
    expect(find.text('Chọn ngày đi rồi chọn ngày về'), findsOneWidget);
  });

  testWidgets('chọn giờ bằng bottom sheet kim giờ phút ở màn 04', (
    tester,
  ) async {
    await tester.pumpWidget(_host(const TripCreateScreen()));

    await _pickDestinations(tester, ['Đà Nẵng']);
    await _pickDates(tester);
    await tester.enterText(find.byType(TextField).last, '8000000');
    await tester.pump();
    await tester.tap(find.text('Tiếp tục'));
    await tester.pumpAndSettle();

    expect(find.text('--:--'), findsNWidgets(2));
    await tester.tap(find.text('--:--').first);
    await tester.pumpAndSettle();

    expect(find.text('Chọn giờ'), findsOneWidget);
    expect(find.text('Huỷ'), findsOneWidget);
    expect(find.text('Xác nhận'), findsOneWidget);
    expect(find.text('08'), findsWidgets);

    await tester.tap(find.text('Huỷ'));
    await tester.pumpAndSettle();
    expect(find.text('--:--'), findsNWidgets(2));

    await tester.tap(find.text('--:--').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xác nhận'));
    await tester.pumpAndSettle();
    expect(find.text('08:00'), findsOneWidget);
  });

  testWidgets(
    'nhập đủ dữ liệu, sang bước 2 (Bước 2/2) rồi quay lại vẫn giữ dữ liệu',
    (tester) async {
      await tester.pumpWidget(_host(const TripCreateScreen()));

      await _pickDestinations(tester, ['Đà Nẵng', 'Hội An']);
      await _pickDates(tester);

      await tester.enterText(find.byType(TextField).last, '8000000');
      await tester.pump();

      await tester.tap(find.text('Tiếp tục'));
      await tester.pumpAndSettle();
      expect(find.text('Tuỳ chọn thêm'), findsOneWidget);
      expect(find.text('Bước 2/2 · Tuỳ chọn'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();

      expect(find.text('Đà Nẵng'), findsOneWidget);
      expect(find.text('Hội An'), findsOneWidget);
      expect(find.text('8.000.000'), findsOneWidget);
      expect(find.text('Vui lòng chọn điểm đến'), findsNothing);
    },
  );

  testWidgets('màn 04 có đủ mục theo Figma và trạng thái chọn ban đầu', (
    tester,
  ) async {
    await tester.pumpWidget(_host(const TripCreateScreen()));

    await _pickDestinations(tester, ['Đà Nẵng']);
    await _pickDates(tester);
    await tester.enterText(find.byType(TextField).last, '5000000');
    await tester.pump();

    await tester.tap(find.text('Tiếp tục'));
    await tester.pumpAndSettle();

    for (final label in [
      'Số người đi',
      'Giờ khởi hành',
      'Giờ kết thúc',
      'Sở thích',
      'Loại chuyến đi',
      'Phương tiện mong muốn',
      'Quay lại',
      'Tạo lịch trình',
      'Có thể bỏ qua',
    ]) {
      expect(find.text(label), findsWidgets);
    }
    // Mặc định: 2 người, chip đã chọn có icon check.
    expect(find.text('2'), findsOneWidget);
    expect(find.byIcon(Icons.check), findsNWidgets(4));
  });

  testWidgets(
    'Tạo lịch trình mở màn chờ với tóm tắt dữ liệu, Huỷ quay về giữ dữ liệu',
    (tester) async {
      await tester.pumpWidget(_host(const TripCreateScreen()));

      await _pickDestinations(tester, ['Đà Nẵng']);
      await _pickDates(tester);
      await tester.enterText(find.byType(TextField).last, '8.000.000');
      await tester.pump();

      await tester.tap(find.text('Tiếp tục'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Tạo lịch trình'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      // Màn chờ: đúng nhãn Figma + tóm tắt từ dữ liệu đã nhập.
      expect(find.text('Đang tạo lịch trình'), findsOneWidget);
      expect(
        find.text(
          'Chúng tôi đang chuẩn bị tối đa 3 phương án để bạn so sánh. '
          'Việc này có thể mất một lúc.',
        ),
        findsOneWidget,
      );
      expect(find.text('Đà Nẵng'), findsOneWidget);
      expect(find.text('Ngân sách tham khảo: 8.000.000 ₫'), findsOneWidget);
      expect(find.textContaining('ngày'), findsOneWidget);

      // Tự chuyển sang màn 06 sau khi mô phỏng xong, mang đúng dữ liệu đã nhập.
      await tester.pump(const Duration(milliseconds: 1300));
      await tester.pumpAndSettle();
      expect(find.text('Chọn lịch trình'), findsOneWidget);
      expect(find.text('Phương án 1'), findsOneWidget);
      expect(find.text('Phương án 2'), findsOneWidget);
      expect(find.text('Phương án 3'), findsOneWidget);
      expect(find.text('Đà Nẵng'), findsOneWidget);
      expect(find.text('Ngân sách 8.000.000 ₫'), findsOneWidget);
      expect(find.text('Lưu phương án đã chọn'), findsOneWidget);

      // Chọn phương án khác bằng trạng thái cục bộ.
      await tester.tap(find.text('Phương án 3'));
      await tester.pump();
      expect(find.text('Vượt ngân sách 2.500.000 ₫'), findsOneWidget);

      // Xem chi tiết mở màn 07 với đúng phương án đang chọn.
      await tester.tap(find.text('Xem chi tiết'));
      await tester.pumpAndSettle();
      expect(find.text('Phương án 3'), findsOneWidget);
      expect(find.textContaining('Ngày 1 · '), findsOneWidget);
      expect(find.text('Lưu lịch trình'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();

      // Quay lại màn 04 rồi 03: dữ liệu đã nhập vẫn còn.
      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();
      expect(find.text('Tuỳ chọn thêm'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();
      expect(find.text('Tạo chuyến đi'), findsOneWidget);
      expect(find.text('Đà Nẵng'), findsOneWidget);
      expect(find.text('8.000.000'), findsOneWidget);
    },
  );

  testWidgets('ô ngân sách tự chèn dấu chấm khi gõ và xoá hết hiện lại hint', (
    tester,
  ) async {
    await tester.pumpWidget(_host(const TripCreateScreen()));

    final budget = find.byType(TextField).last;
    await tester.enterText(budget, '8000000');
    await tester.pump();
    expect(find.text('8.000.000'), findsOneWidget);

    await tester.enterText(budget, '');
    await tester.pump();
    expect(find.text('8.000.000'), findsNothing);
    expect(find.text('Ví dụ: 8.000.000'), findsOneWidget);
  });

  testWidgets('Huỷ ở màn chờ trước khi chuyển màn thì không mở màn kết quả', (
    tester,
  ) async {
    await tester.pumpWidget(_host(const TripCreateScreen()));

    await _pickDestinations(tester, ['Huế']);
    await _pickDates(tester);
    await tester.enterText(find.byType(TextField).last, '3000000');
    await tester.pump();

    await tester.tap(find.text('Tiếp tục'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tạo lịch trình'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Đang tạo lịch trình'), findsOneWidget);
    await tester.tap(find.text('Huỷ'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    // Timer đã bị huỷ: không có màn 06 nào bật lên.
    expect(find.text('Chọn lịch trình'), findsNothing);
    expect(find.text('Tạo chuyến đi'), findsOneWidget);
  });

  testWidgets('Back của thiết bị từ màn chờ về màn 04 rồi màn 03 giữ dữ liệu', (
    tester,
  ) async {
    await tester.pumpWidget(_host(const TripCreateScreen()));

    await _pickDestinations(tester, ['Đà Lạt']);
    await _pickDates(tester);
    await tester.enterText(find.byType(TextField).last, '4.900.000');
    await tester.pump();

    await tester.tap(find.text('Tiếp tục'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tạo lịch trình'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    // Back thiết bị: 05 -> 04.
    await tester.binding.handlePopRoute();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Tuỳ chọn thêm'), findsOneWidget);

    // Back thiết bị: 04 -> 03.
    await tester.binding.handlePopRoute();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Tạo chuyến đi'), findsOneWidget);
    expect(find.text('Đà Lạt'), findsOneWidget);
    expect(find.text('4.900.000'), findsOneWidget);
  });

  testWidgets('sửa bước 1 rồi Tiếp tục lần nữa, bước 2 vẫn giữ lựa chọn', (
    tester,
  ) async {
    await tester.pumpWidget(_host(const TripCreateScreen()));

    Future<void> fillStep1({required String destination}) async {
      await _pickDestinations(tester, [destination]);
      await _pickDates(tester);
      await tester.enterText(find.byType(TextField).last, '6000000');
      await tester.pump();
    }

    await fillStep1(destination: 'Đà Nẵng');
    await tester.tap(find.text('Tiếp tục'));
    await tester.pumpAndSettle();

    // Tăng số người ở bước 2 rồi quay lại bước 1.
    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();
    expect(find.text('3'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();

    // Sửa điểm đến rồi Tiếp tục lần nữa.
    await tester.tap(find.text('Thêm điểm đến khác'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Đà Lạt').last);
    await tester.pump();
    await tester.tap(find.textContaining('Xác nhận'));
    await tester.pumpAndSettle();
    await _confirmDestinationOrder(tester);
    await tester.tap(find.text('Tiếp tục'));
    await tester.pumpAndSettle();

    // Bước 2 mở lại vẫn giữ lựa chọn đã nhập (3 người).
    expect(find.text('3'), findsOneWidget);
  });
}
