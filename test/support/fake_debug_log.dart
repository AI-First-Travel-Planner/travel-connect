// Seed log giả cho test/golden màn debug log — giờ TẤT ĐỊNH (clock tiêm) nên
// golden không trôi theo đồng hồ máy. Không PHI: mọi giá trị là dữ liệu bịa.
import 'package:travel_connect/core/debug_log/logger/debug_logger.dart';
import 'package:travel_connect/core/debug_log/model/debug_log_entry.dart';

const String fakeApiBase = 'https://api.test';

/// Mốc giờ của entry thứ [i] (cách nhau 1 giây, bắt đầu 10:22:31.120).
DateTime fakeLogTime(int i) =>
    DateTime(2026, 9, 15, 10, 22, 31, 120).add(Duration(seconds: i));

/// Logger đã seed: 1 console info · 1 network 200 công khai · 1 network 422
/// authenticated · 1 lỗi có stack · 1 console warning.
DebugLogger seededDebugLogger({int capacity = DebugLogger.defaultCapacity}) {
  var tick = 0;
  final logger = DebugLogger(
    capacity: capacity,
    clock: () => fakeLogTime(tick++),
  )..i('Đã tải 12 nơi', tag: 'trip');

  final public = logger.startNetwork(
    const NetworkDetail(
      method: 'GET',
      url: '$fakeApiBase/place/places?lang=vi',
      requestHeaders: {
        'Accept-Language': 'vi',
        'Authorization': '***',
        'X-Correlation-Id': '7f3c2a90-1b4e-4c1a-9f0e-2d5b8c6a1e11',
      },
    ),
  );
  logger.completeNetwork(
    public,
    (r) => r.complete(
      statusCode: 200,
      durationMs: 142,
      responseHeaders: {'content-type': 'application/json'},
      responseBody:
          '{\n  "data": [\n    {\n      "id": "pl-01",\n'
          '      "name": "Chùa Cầu"\n    }\n  ]\n}',
    ),
  );

  final private = logger.startNetwork(
    const NetworkDetail(
      method: 'POST',
      url: '$fakeApiBase/trip/trips',
      requestHeaders: {
        'Authorization': '***',
        'Idempotency-Key': '0191f0a2-7c1d-7b3e-9a41-5e2f0c7d8b90',
      },
      requestBody: '{\n  "placeId": "pl-889"\n}',
    ),
  );
  logger
    ..completeNetwork(
      private,
      (r) => r.complete(
        statusCode: 422,
        durationMs: 311,
        responseBody: '{\n  "error": {\n    "code": "TRIP_VERSION_CONFLICT"\n  }\n}',
        errorType: 'badResponse',
        errorMessage: 'status code of 422',
      ),
    )
    ..recordError(
      StateError('No element'),
      StackTrace.fromString(
        '#0      ListBase.first (dart:collection/list.dart:167:5)\n'
        '#1      TripController.pick '
        '(package:travel_connect/features/trips/trip_controller.dart:88)',
      ),
      source: 'zone',
    )
    ..w('Ngày 2 chưa có nơi', tag: 'logger');
  return logger;
}

/// Id entry network 422 (endpoint authenticated).
int fakePrivateNetworkEntryId(DebugLogger logger) =>
    logger.entries.firstWhere((e) => e.network?.statusCode == 422).id;
