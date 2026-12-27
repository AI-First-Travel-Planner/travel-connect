import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/debug_log/capture/console_capture.dart';
import 'package:travel_connect/core/debug_log/capture/error_capture.dart';
import 'package:travel_connect/core/debug_log/debug_log_kit.dart';
import 'package:travel_connect/core/debug_log/export/log_exporter.dart';
import 'package:travel_connect/core/debug_log/logger/debug_logger.dart';
import 'package:travel_connect/core/debug_log/model/debug_log_entry.dart';
import 'package:travel_connect/core/debug_log/ui/debug_log_overlay.dart';
import 'package:travel_connect/core/debug_log/ui/debug_log_screen.dart';
import 'package:travel_connect/core/export/file_export_service.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';

class _Adapter implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async =>
      ResponseBody.fromString('{"success":false,"error":{"code":"AUTH_TOKEN_EXPIRED","messageVi":"Hết hạn"}}', 401);

  @override
  void close({bool force = false}) {}
}

class _Share extends FileExportService {
  _Share({this.fail = false});

  final bool fail;
  String? name;
  String? text;

  @override
  Future<Result<void>> share(String fileName, Uint8List bytes, String mimeType) async {
    name = fileName;
    text = String.fromCharCodes(bytes);
    return fail ? const Err(UnsupportedFailure()) : const Ok(null);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('ApiClient gắn interceptor: 401 thành một mục, token đã che, kết quả trả về không đổi', () async {
    final kit = DebugLogKit(flavorName: 'test');
    kit.onSessionReset();
    final client = ApiClient(
      baseUrl: 'https://api.test',
      tokens: const StaticAccessTokenSource('id-token'),
      adapter: _Adapter(),
      interceptors: kit.dioInterceptors,
    );
    final result = await client.get<Object?>('/account/me', parse: (d) => d);

    expect((result as Err).failure, isA<UnauthenticatedFailure>());
    final n = DebugLogger.instance.entries.single.network!;
    expect(n.statusCode, 401);
    expect(n.requestHeaders['Authorization'], '***');
    expect(n.requestHeaders['X-Correlation-Id'], isNotEmpty);
    expect(n.responseBody, contains('AUTH_TOKEN_EXPIRED'));

    kit.onSessionReset();
    expect(DebugLogger.instance.length, 0);
  });

  testWidgets('bộ công cụ thật: mở log từ màn A, bấm Màn này chỉ thấy mục của A, mở chi tiết rồi quay lại vẫn vậy', (tester) async {
    final kit = DebugLogKit(flavorName: 'test')..onSessionReset();
    final key = GlobalKey<NavigatorState>();
    await tester.pumpWidget(MaterialApp(
      navigatorKey: key,
      navigatorObservers: kit.navigatorObservers,
      home: const Scaffold(),
    ));
    DebugLogger.instance.log('của gốc');
    key.currentState!.push(MaterialPageRoute<void>(builder: (_) => const Scaffold()));
    await tester.pumpAndSettle();
    DebugLogger.instance.log('của A');

    DebugLogOverlay.openOn(key.currentState);
    await tester.pumpAndSettle();
    expect(find.byType(DebugLogScreen), findsOneWidget);
    await tester.tap(find.text('Màn này'));
    await tester.pumpAndSettle();
    expect(find.text('của A'), findsOneWidget);
    expect(find.text('của gốc'), findsNothing);

    await tester.tap(find.text('của A'));
    await tester.pumpAndSettle();
    key.currentState!.pop();
    await tester.pumpAndSettle();
    expect(find.text('của A'), findsOneWidget);
    kit.onSessionReset();
  });

  test('ApiClient mặc định không gắn thêm interceptor nào', () {
    final plain = ApiClient(baseUrl: 'https://api.test', tokens: const StaticAccessTokenSource(null));
    final logged = ApiClient(
      baseUrl: 'https://api.test',
      tokens: const StaticAccessTokenSource(null),
      interceptors: DebugLogKit(flavorName: 'test').dioInterceptors,
    );
    expect(logged.dio.interceptors.length, plain.dio.interceptors.length + 1);
  });

  test('debugPrint và lỗi Flutter vào log, handler cũ vẫn chạy, không nhân đôi', () {
    final oldPrint = debugPrint;
    final oldError = FlutterError.onError;
    final oldPlatform = PlatformDispatcher.instance.onError;
    addTearDown(() {
      debugPrint = oldPrint;
      FlutterError.onError = oldError;
      PlatformDispatcher.instance.onError = oldPlatform;
    });
    final printed = <String?>[];
    debugPrint = (message, {wrapWidth}) => printed.add(message);
    FlutterError.onError = (details) => debugPrint('gốc: ${details.exception}');
    PlatformDispatcher.instance.onError = null;

    final logger = DebugLogger();
    ConsoleCapture.install(logger);
    ErrorCapture.install(logger);
    debugPrint('xin chào');
    FlutterError.onError!(FlutterErrorDetails(exception: StateError('hỏng')));
    final handled = PlatformDispatcher.instance.onError!(ArgumentError('sai'), StackTrace.empty);

    expect(handled, isFalse);
    expect(printed, ['xin chào', 'gốc: Bad state: hỏng']);
    expect(logger.entries.map((e) => e.category), [
      DebugLogCategory.error,
      DebugLogCategory.error,
      DebugLogCategory.console,
    ]);
  });

  test('chia sẻ: tệp applogs_*.txt, đủ thông tin máy, trả đúng kết quả', () async {
    const channel = MethodChannel('vn.travelconnect.app/debug_tools/device');
    final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (_) async => {'model': 'Pixel 5', 'osVersion': 'Android 14', 'appVersion': '1.0.0+7'});
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    final share = _Share();
    final logger = DebugLogger()..log('hello');

    expect(await LogExporter(flavorName: 'staging', files: share).share(logger.entries, now: DateTime(2026, 12, 26, 9, 5, 1)), isTrue);
    expect(share.name, 'applogs_20261226_090501.txt');
    for (final part in ['Pixel 5', 'Android 14', '1.0.0+7', 'staging', 'hello']) {
      expect(share.text, contains(part));
    }
    expect(await LogExporter(flavorName: 'staging', files: _Share(fail: true)).share(logger.entries), isFalse);
  });

  test('không có cầu nối Android thì vẫn chia sẻ được', () async {
    final share = _Share();
    expect(await LogExporter(flavorName: 'dev', files: share).share(const []), isTrue);
    expect(share.text, contains('| Device | - |'));
  });
}
