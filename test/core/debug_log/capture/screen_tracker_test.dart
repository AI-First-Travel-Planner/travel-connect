import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/debug_log/capture/screen_tracker.dart';
import 'package:travel_connect/core/debug_log/logger/debug_logger.dart';
import 'package:travel_connect/core/debug_log/model/debug_log_entry.dart';

void main() {
  late DebugLogger logger;
  late GlobalKey<NavigatorState> key;

  setUp(() {
    logger = DebugLogger();
    key = GlobalKey<NavigatorState>();
  });

  Future<void> pumpApp(WidgetTester tester) => tester.pumpWidget(MaterialApp(
        navigatorKey: key,
        navigatorObservers: [ScreenTracker(logger)],
        home: const Scaffold(body: Text('gốc')),
      ));

  Future<Route<void>> push(WidgetTester tester, String name, {String? routeName, VoidCallback? onInit}) async {
    final route = MaterialPageRoute<void>(
      settings: RouteSettings(name: routeName),
      builder: (_) => _Probe(name: name, onInit: onInit),
    );
    key.currentState!.push(route);
    await tester.pumpAndSettle();
    return route;
  }

  int? screenOf(String title) => logger.entries.firstWhere((e) => e.title == title).screen;

  testWidgets('mỗi màn một mã; quay lại thì về đúng mã cũ, mở mới thì mã mới', (tester) async {
    await pumpApp(tester);
    final home = logger.currentScreen;
    expect(home, isNotNull);

    await push(tester, 'A');
    final a = logger.currentScreen;
    expect(a, isNot(home));

    key.currentState!.pop();
    await tester.pumpAndSettle();
    expect(logger.currentScreen, home);

    await push(tester, 'A');
    expect(logger.currentScreen, isNot(anyOf(home, a)));
  });

  testWidgets('mục ghi ngay trong initState của màn mới thuộc màn mới', (tester) async {
    await pumpApp(tester);
    final home = logger.currentScreen;
    await push(tester, 'A', onInit: () => logger.log('gọi lúc mở'));
    expect(screenOf('gọi lúc mở'), logger.currentScreen);
    expect(screenOf('gọi lúc mở'), isNot(home));
  });

  testWidgets('phản hồi về sau khi sang màn khác vẫn thuộc màn đã gọi', (tester) async {
    await pumpApp(tester);
    final home = logger.currentScreen;
    final id = logger.startNetwork(const NetworkDetail(method: 'GET', url: '/a', requestHeaders: {}));
    await push(tester, 'A');
    logger.completeNetwork(id, (r) => r.complete(statusCode: 200));
    final entry = logger.entries.firstWhere((e) => e.id == id);
    expect(entry.network!.statusCode, 200);
    expect(entry.screen, home);
  });

  testWidgets('tấm trượt, hộp thoại và chính màn log tính vào màn bên dưới', (tester) async {
    await pumpApp(tester);
    await push(tester, 'A');
    final a = logger.currentScreen;

    showDialog<void>(context: key.currentContext!, builder: (_) => const Dialog(child: Text('hỏi')));
    await tester.pumpAndSettle();
    expect(logger.currentScreen, a);
    key.currentState!.pop();
    await tester.pumpAndSettle();
    expect(logger.currentScreen, a);

    await push(tester, 'log', routeName: 'debug_log');
    await push(tester, 'chi tiết', routeName: 'debug_log/detail');
    expect(logger.currentScreen, a);
  });

  testWidgets('route gốc đổi nội dung (đăng nhập sang Trang chủ) thì thành màn mới, màn đang mở phía trên không đổi',
      (tester) async {
    final tracker = ScreenTracker(logger);
    tracker.rootChanged(); // Chưa có màn nào: không ném.
    await tester.pumpWidget(MaterialApp(navigatorKey: key, navigatorObservers: [tracker], home: const Scaffold()));
    final signIn = logger.currentScreen;
    tracker.rootChanged();
    final home = logger.currentScreen;
    expect(home, isNot(signIn));

    await push(tester, 'A');
    final a = logger.currentScreen;
    tracker.rootChanged();
    expect(logger.currentScreen, a);
    key.currentState!.pop();
    await tester.pumpAndSettle();
    expect(logger.currentScreen, isNot(anyOf(signIn, home, a)));
  });

  testWidgets('thay màn và gỡ màn ở dưới vẫn đúng màn trên cùng', (tester) async {
    await pumpApp(tester);
    final home = logger.currentScreen;
    final a = await push(tester, 'A');
    await push(tester, 'B');
    final b = logger.currentScreen;

    key.currentState!.removeRoute(a);
    await tester.pumpAndSettle();
    expect(logger.currentScreen, b);

    key.currentState!.pushReplacement(MaterialPageRoute<void>(builder: (_) => const _Probe(name: 'C')));
    await tester.pumpAndSettle();
    expect(logger.currentScreen, isNot(anyOf(home, b)));

    key.currentState!.popUntil((r) => r.isFirst);
    await tester.pumpAndSettle();
    expect(logger.currentScreen, home);
  });
}

class _Probe extends StatefulWidget {
  const _Probe({required this.name, this.onInit});

  final String name;
  final VoidCallback? onInit;

  @override
  State<_Probe> createState() => _ProbeState();
}

class _ProbeState extends State<_Probe> {
  @override
  void initState() {
    super.initState();
    widget.onInit?.call();
  }

  @override
  Widget build(BuildContext context) => Scaffold(body: Text(widget.name));
}
