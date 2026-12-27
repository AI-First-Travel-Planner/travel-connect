import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/debug_log/shake/shake_detector_wrapper.dart';
import 'package:travel_connect/core/debug_log/ui/debug_log_screen.dart';

const _channel = EventChannel('vn.travelconnect.app/debug_tools/shake');

/// Một đỉnh 3g tại `epochMs` — hai đỉnh gần nhau là một cú lắc.
List<double> _peak(int epochMs) => [0, 0, 3 * 9.80665, epochMs.toDouble()];

void main() {
  late MockStreamHandlerEventSink? sink;
  late int listens;
  late int cancels;

  setUp(() {
    sink = null;
    listens = 0;
    cancels = 0;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockStreamHandler(
          _channel,
          MockStreamHandler.inline(
            onListen: (_, events) {
              listens++;
              sink = events;
            },
            onCancel: (_) => cancels++,
          ),
        );
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockStreamHandler(_channel, null);
  });

  /// Sự kiện từ mock stream handler đi qua hàng đợi kênh THẬT — trong fake
  /// async của `testWidgets` phải bắn qua `runAsync` mới tới được Dart.
  Future<void> emit(WidgetTester tester, List<Object> events) =>
      tester.runAsync(() async {
        events.forEach(sink?.success ?? (_) {});
        await Future<void>.delayed(const Duration(milliseconds: 10));
      });

  Future<GlobalKey<NavigatorState>> pumpApp(WidgetTester tester) async {
    final key = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: key,
        builder: (context, child) => ShakeDetectorWrapper(
          navigatorKey: key,
          child: child ?? const SizedBox.shrink(),
        ),
        home: const Scaffold(),
      ),
    );
    await tester.pump();
    return key;
  }

  testWidgets('lắc ⇒ mở màn debug log MỘT lần; lắc tiếp khi đang mở '
      'không chồng màn', (tester) async {
    await pumpApp(tester);
    expect(listens, 1);

    await emit(tester, [_peak(1000), _peak(1100)]);
    await tester.pumpAndSettle();
    expect(find.byType(DebugLogScreen), findsOneWidget);

    // Hết cooldown, lắc nữa — màn đang mở ⇒ không đẩy màn thứ hai.
    await emit(tester, [_peak(3000), _peak(3100)]);
    await tester.pumpAndSettle();
    expect(find.byType(DebugLogScreen), findsOneWidget);
  });

  testWidgets('Navigator bị dựng lại (logout — AppRestarter) giữa lúc màn '
      'đang mở ⇒ lắc sau đó VẪN mở được', (tester) async {
    await pumpApp(tester);
    await emit(tester, [_peak(1000), _peak(1100)]);
    await tester.pumpAndSettle();
    expect(find.byType(DebugLogScreen), findsOneWidget);

    // Thay cả cây app (epoch mới) mà không pop route debug.
    await tester.pumpWidget(const SizedBox.shrink());
    await pumpApp(tester);
    await emit(tester, [_peak(5000), _peak(5100)]);
    await tester.pumpAndSettle();
    expect(find.byType(DebugLogScreen), findsOneWidget);
  });

  testWidgets('giữ lâu góc trên-phải ⇒ mở màn (máy '
      'ảo không lắc được)', (tester) async {
    await pumpApp(tester);
    final topRight = tester.getTopRight(find.byType(Scaffold));
    await tester.longPressAt(topRight + const Offset(-20, 20));
    await tester.pumpAndSettle();
    expect(find.byType(DebugLogScreen), findsOneWidget);
  });

  testWidgets('máy không có cảm biến (native báo lỗi stream) ⇒ không ném', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.runAsync(() async {
      sink?.error(code: 'UNAVAILABLE', message: 'No accelerometer');
      await Future<void>.delayed(const Duration(milliseconds: 10));
    });
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(DebugLogScreen), findsNothing);
  });

  testWidgets('app vào nền ⇒ huỷ nghe cảm biến; quay lại ⇒ nghe lại', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(listens, 1);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    expect(cancels, 1);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(listens, 2);
  });
}
