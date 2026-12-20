import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/design_system/tokens/app_dimens.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/widgets/app_button.dart';
import 'package:travel_connect/core/widgets/app_mascot.dart';
import 'package:travel_connect/core/widgets/skeleton.dart';
import 'package:travel_connect/core/widgets/state_view.dart';

const _msgErr = 'Đã có lỗi xảy ra. Vui lòng thử lại.';
const _msgNet = 'Không có kết nối mạng. Kiểm tra kết nối rồi thử lại.';

Widget _host(Widget child, {bool disableAnimations = false, double textScale = 1}) {
  return MaterialApp(
    locale: const Locale('vi'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          disableAnimations: disableAnimations,
          textScaler: TextScaler.linear(textScale),
        ),
        child: Scaffold(body: child),
      ),
    ),
  );
}

Finder _mascot(MascotMood mood) => find.byWidgetPredicate(
      (w) => w is AppMascot && w.mood == mood && w.size == 132,
      description: 'AppMascot $mood 132dp',
    );

void main() {
  group('TC-01 đang tải', () {
    testWidgets('300 ms đầu trống, khung xương từ 300 ms, dòng chờ từ 10 giây', (tester) async {
      await tester.pumpWidget(_host(const StateView.loading()));
      expect(find.byType(Skeleton), findsNothing);

      await tester.pump(const Duration(milliseconds: 299));
      expect(find.byType(Skeleton), findsNothing);

      await tester.pump(const Duration(milliseconds: 1));
      expect(find.byType(Skeleton), findsWidgets);
      expect(find.text('Đang tải, vui lòng chờ…'), findsNothing);

      await tester.pump(const Duration(milliseconds: 9699));
      expect(find.text('Đang tải, vui lòng chờ…'), findsNothing);

      await tester.pump(const Duration(milliseconds: 1));
      expect(find.text('Đang tải, vui lòng chờ…'), findsOneWidget);
    });

    testWidgets('gỡ widget trước mốc thì không còn hẹn giờ chạy', (tester) async {
      await tester.pumpWidget(_host(const StateView.loading()));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpWidget(_host(const SizedBox.shrink()));
      await tester.pump(const Duration(seconds: 11));
      expect(tester.takeException(), isNull);
    });

    testWidgets('khung xương do màn truyền thay cho khung mặc định', (tester) async {
      await tester.pumpWidget(_host(const StateView.loading(skeleton: SizedBox(key: Key('mine'), height: 20))));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byKey(const Key('mine')), findsOneWidget);
      expect(find.byType(Skeleton), findsNothing);
    });

    testWidgets('hệ thống tắt hiệu ứng thì khung xương đứng yên', (tester) async {
      await tester.pumpWidget(_host(const StateView.loading(), disableAnimations: true));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(Skeleton), findsWidgets);
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('bật hiệu ứng thì khung xương lấp lánh', (tester) async {
      await tester.pumpWidget(_host(const StateView.loading()));
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.hasRunningAnimations, isTrue);
    });
  });

  group('TC-02 rỗng', () {
    testWidgets('có câu và một hành động: hi 132dp, đúng câu, một nút, bấm gọi một lần', (tester) async {
      var calls = 0;
      await tester.pumpWidget(_host(StateView.empty(
        message: 'Bạn chưa có chuyến đi nào',
        actionLabel: 'Lên lịch với AI',
        onAction: () => calls++,
      )));
      expect(_mascot(MascotMood.hi), findsOneWidget);
      expect(find.text('Bạn chưa có chuyến đi nào'), findsOneWidget);
      expect(find.byType(AppButton), findsOneWidget);

      await tester.tap(find.widgetWithText(AppButton, 'Lên lịch với AI'));
      expect(calls, 1);
    });

    testWidgets('không truyền gì: câu mặc định, không có nút', (tester) async {
      await tester.pumpWidget(_host(const StateView.empty()));
      expect(find.text('Chưa có gì ở đây'), findsOneWidget);
      expect(find.byType(AppButton), findsNothing);
    });

    testWidgets('cờ hết việc thì La Cà happy', (tester) async {
      await tester.pumpWidget(_host(const StateView.empty(allDone: true)));
      expect(_mascot(MascotMood.happy), findsOneWidget);
      expect(_mascot(MascotMood.hi), findsNothing);
    });

    testWidgets('chỉ có nhãn mà thiếu hành động thì không hiện nút', (tester) async {
      await tester.pumpWidget(_host(const StateView.empty(actionLabel: 'Lên lịch với AI')));
      expect(find.byType(AppButton), findsNothing);
    });
  });

  group('TC-03 mất mạng', () {
    testWidgets('OfflineFailure: sleep, MSG-NET, Thử lại gọi một lần', (tester) async {
      var retries = 0;
      await tester.pumpWidget(_host(StateView.failure(const OfflineFailure(), onRetry: () => retries++)));
      expect(_mascot(MascotMood.sleep), findsOneWidget);
      expect(find.text(_msgNet), findsOneWidget);
      expect(find.textContaining('Mã tham chiếu'), findsNothing);

      await tester.tap(find.widgetWithText(AppButton, 'Thử lại'));
      expect(retries, 1);
    });
  });

  group('TC-04 lỗi', () {
    Future<void> show(WidgetTester tester, Object failure) =>
        tester.pumpWidget(_host(StateView.failure(failure, onRetry: () {})));

    testWidgets('ServerFailure có correlationId: oops, MSG-ERR, mã tham chiếu', (tester) async {
      await show(tester, const ServerFailure(correlationId: 'abc', messageVi: 'Câu của máy chủ'));
      expect(_mascot(MascotMood.oops), findsOneWidget);
      expect(find.text(_msgErr), findsOneWidget);
      expect(find.text('Mã tham chiếu: abc'), findsOneWidget);
      expect(find.text('Câu của máy chủ'), findsNothing);
      expect(find.widgetWithText(AppButton, 'Thử lại'), findsOneWidget);
    });

    testWidgets('ApiFailure không correlationId: không có mã tham chiếu', (tester) async {
      await show(tester, const ApiFailure(code: 'X'));
      expect(find.text(_msgErr), findsOneWidget);
      expect(find.textContaining('Mã tham chiếu'), findsNothing);
    });

    testWidgets('ApiFailure có correlationId thì hiện mã', (tester) async {
      await show(tester, const ApiFailure(code: 'X', correlationId: 'k1'));
      expect(find.text('Mã tham chiếu: k1'), findsOneWidget);
    });

    testWidgets('correlationId rỗng thì không hiện mã tham chiếu', (tester) async {
      await show(tester, const ServerFailure(correlationId: ''));
      expect(find.text(_msgErr), findsOneWidget);
      expect(find.textContaining('Mã tham chiếu'), findsNothing);
    });

    for (final (name, failure) in <(String, Object)>[
      ('NetworkFailure', const NetworkFailure()),
      ('UnauthenticatedFailure', const UnauthenticatedFailure(code: 'AUTH_TOKEN_EXPIRED')),
      ('Exception', Exception('x')),
    ]) {
      testWidgets('$name hiện câu lỗi và nút Thử lại', (tester) async {
        await show(tester, failure);
        expect(_mascot(MascotMood.oops), findsOneWidget);
        expect(find.text(_msgErr), findsOneWidget);
        expect(find.widgetWithText(AppButton, 'Thử lại'), findsOneWidget);
      });
    }

    testWidgets('UnauthenticatedFailure có correlationId thì hiện mã', (tester) async {
      await show(tester, const UnauthenticatedFailure(code: 'AUTH_TOKEN_EXPIRED', correlationId: 'u9'));
      expect(find.text('Mã tham chiếu: u9'), findsOneWidget);
    });
  });

  group('TC-07 cỡ chữ 130% trên khung 360×640', () {
    Future<void> setUpView(WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
    }

    testWidgets('đang tải sau 10 giây không tràn', (tester) async {
      await setUpView(tester);
      await tester.pumpWidget(_host(const StateView.loading(), textScale: 1.3));
      await tester.pump(const Duration(seconds: 10));
      expect(tester.takeException(), isNull);
      expect(find.text('Đang tải, vui lòng chờ…'), findsOneWidget);
    });

    testWidgets('rỗng có nút: không tràn, nút cao từ 48', (tester) async {
      await setUpView(tester);
      await tester.pumpWidget(_host(
        StateView.empty(message: 'Bạn chưa có chuyến đi nào', actionLabel: 'Lên lịch với AI', onAction: () {}),
        textScale: 1.3,
      ));
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.widgetWithText(AppButton, 'Lên lịch với AI')).height, greaterThanOrEqualTo(AppSize.touchMin));
    });

    testWidgets('lỗi có mã tham chiếu: không tràn, nút cao từ 48, MSG-ERR có trong cây ngữ nghĩa', (tester) async {
      await setUpView(tester);
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(_host(
        StateView.failure(const ServerFailure(correlationId: 'abc-123'), onRetry: () {}),
        textScale: 1.3,
      ));
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.widgetWithText(AppButton, 'Thử lại')).height, greaterThanOrEqualTo(AppSize.touchMin));
      expect(find.bySemanticsLabel(_msgErr), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('mất mạng: không tràn, nút cao từ 48, MSG-NET có trong cây ngữ nghĩa', (tester) async {
      await setUpView(tester);
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(_host(StateView.failure(const OfflineFailure(), onRetry: () {}), textScale: 1.3));
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.widgetWithText(AppButton, 'Thử lại')).height, greaterThanOrEqualTo(AppSize.touchMin));
      expect(find.bySemanticsLabel(_msgNet), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('khung xương có nhãn Đang tải cho trình đọc màn hình', (tester) async {
      await setUpView(tester);
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(_host(const StateView.loading(), textScale: 1.3));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.bySemanticsLabel('Đang tải'), findsOneWidget);
      semantics.dispose();
    });
  });
}
