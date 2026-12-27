// TASK-031 · TC-48: kiểm khoá bản đồ bằng HttpServer cục bộ.

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/map/map_probe.dart';

const _secret = 'KHOA-BI-MAT-12345';

void main() {
  late HttpServer server;
  late int styleStatus;
  late String? styleBody;
  late int tileStatus;
  late bool tileSilent;
  late bool tileCut;
  late List<Uri> tileRequests;
  late List<Uri> styleRequests;
  late bool styleSlow;
  late String? tileOrigin;

  String styleWithTiles() => jsonEncode({
    'version': 8,
    'sources': {
      'first': {
        'type': 'vector',
        'url': 'http://127.0.0.1:${server.port}/tilejson',
      },
      'second': {
        'type': 'vector',
        'tiles': [
          '${tileOrigin ?? 'http://127.0.0.1:${server.port}'}/tiles/{z}/{x}/{y}.pbf?apikey=$_secret',
        ],
      },
    },
    'layers': [],
  });

  setUp(() async {
    styleStatus = 200;
    styleBody = null;
    tileStatus = 200;
    tileSilent = false;
    tileCut = false;
    tileRequests = [];
    styleRequests = [];
    styleSlow = false;
    tileOrigin = null;
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((request) async {
      if (request.uri.path.startsWith('/tiles/')) {
        tileRequests.add(request.uri);
        if (tileSilent) return;
        if (tileCut) {
          final socket = await request.response.detachSocket();
          socket.destroy();
          return;
        }
        request.response.statusCode = tileStatus;
        await request.response.close();
        return;
      }
      styleRequests.add(request.uri);
      if (styleSlow) {
        // Dựng thân trước khi chờ: máy chủ có thể đã đóng khi xử lý nốt yêu cầu bị bỏ.
        final body = styleBody ?? styleWithTiles();
        // Tiêu đề đến sau 300 ms, thân đến sau 300 ms nữa: từng pha dưới 400 ms nhưng cả yêu cầu quá 400 ms.
        await Future<void>.delayed(const Duration(milliseconds: 300));
        request.response.statusCode = 200;
        request.response.write('{"version": 8,');
        await request.response.flush();
        await Future<void>.delayed(const Duration(milliseconds: 300));
        request.response.write(body.substring(1));
        await request.response.close();
        return;
      }
      request.response.statusCode = styleStatus;
      request.response.write(styleBody ?? styleWithTiles());
      await request.response.close();
    });
  });

  tearDown(() async => server.close(force: true));

  // Hạn chót mặc định đủ rộng để máy đang chạy cả bộ test song song vẫn đạt; chỉ ca kiểm quá giờ mới dùng hạn chót ngắn.
  const patient = Duration(seconds: 5);
  const impatient = Duration(milliseconds: 400);

  MapKeyProbe probe({
    Set<String> insecureHosts = const {'127.0.0.1'},
    Duration timeout = patient,
  }) => MapKeyProbe(
    styleUrlTemplate: 'http://127.0.0.1:${server.port}/style.json?apikey={key}',
    timeout: timeout,
    insecureHosts: insecureHosts,
  );

  Future<(MapKeyStatus, List<String>)> run({Duration timeout = patient}) async {
    final printed = <String>[];
    final status = await runZoned(
      () => probe(timeout: timeout).check(_secret),
      zoneSpecification: ZoneSpecification(
        print: (self, parent, zone, line) => printed.add(line),
      ),
    );
    return (status, printed);
  }

  test('TC-48 ô trả 200 thì ok, và hỏi đúng ô cố định 5/25/14', () async {
    final (status, printed) = await run();

    expect(status, MapKeyStatus.ok);
    expect(tileRequests, hasLength(1));
    expect(tileRequests.single.path, '/tiles/5/25/14.pbf');
    expect(printed.join(), isNot(contains(_secret)));
  });

  for (final code in [401, 403]) {
    test('TC-48 ô trả $code thì keyRejected', () async {
      tileStatus = code;

      final (status, printed) = await run();

      expect(status, MapKeyStatus.keyRejected);
      expect(printed.join(), isNot(contains(_secret)));
    });
  }

  for (final code in [404, 429, 500]) {
    test('TC-48 ô trả $code thì unavailable', () async {
      tileStatus = code;

      expect((await run()).$1, MapKeyStatus.unavailable);
    });
  }

  test('TC-48 kiểu bản đồ không có tiles thì unavailable', () async {
    styleBody = jsonEncode({
      'version': 8,
      'sources': {
        'only': {
          'type': 'vector',
          'url': 'http://127.0.0.1:${server.port}/tilejson',
        },
      },
    });

    final (status, _) = await run();

    expect(status, MapKeyStatus.unavailable);
    expect(tileRequests, isEmpty);
  });

  for (final code in [401, 404, 500]) {
    test('TC-48 kiểu bản đồ trả $code thì unavailable, không hỏi ô', () async {
      styleStatus = code;

      final (status, _) = await run();

      expect(status, MapKeyStatus.unavailable);
      expect(tileRequests, isEmpty);
    });
  }

  test('TC-48 hạn chót tính cho cả yêu cầu, không tính từng pha', () async {
    styleSlow = true;

    final (status, _) = await run(timeout: impatient);

    expect(status, MapKeyStatus.unavailable);
    expect(tileRequests, isEmpty);
  });

  test('TC-48 mẫu URL ô http bị từ chối khi tên máy không có trong danh sách cho phép, không hỏi ô', () async {
    final status = await probe(insecureHosts: const {}).check(_secret);

    expect(status, MapKeyStatus.unavailable);
    expect(styleRequests, hasLength(1));
    expect(tileRequests, isEmpty);
  });

  test(
    'TC-48 khoá có ký tự đặc biệt được mã hoá trong query của kiểu bản đồ',
    () async {
      await probe().check('a b&c=d');

      expect(styleRequests.single.query, 'apikey=a+b%26c%3Dd');
    },
  );

  test('TC-48 kiểu bản đồ không phải JSON thì unavailable', () async {
    styleBody = '<html>không phải JSON</html>';

    expect((await run()).$1, MapKeyStatus.unavailable);
  });

  test('TC-48 kết nối bị ngắt thì unavailable', () async {
    tileCut = true;

    expect((await run()).$1, MapKeyStatus.unavailable);
  });

  test('TC-48 ô không trả lời quá giờ thì unavailable', () async {
    tileSilent = true;

    expect((await run(timeout: impatient)).$1, MapKeyStatus.unavailable);
  });

  test(
    'TC-48 không gọi tới máy chủ nào thì unavailable, không ném lỗi',
    () async {
      final dead = MapKeyProbe(
        styleUrlTemplate: 'http://127.0.0.1:1/style.json?apikey={key}',
        timeout: const Duration(milliseconds: 400),
      );

      expect(await dead.check(_secret), MapKeyStatus.unavailable);
    },
  );

  // TASK-143 · TC-01: địa chỉ kiểu bản đồ theo công tắc tối.
  test('vietmapStyleUrl: kiểu sáng tm, kiểu tối dm, cùng khoá', () {
    final light = vietmapStyleUrl('k');
    final dark = vietmapStyleUrl('k', dark: true);
    expect(light, contains('/styles/tm/style.json'));
    expect(dark, contains('/styles/dm/style.json'));
    expect(light, contains('apikey=k'));
    expect(dark, contains('apikey=k'));
    expect(vietmapStyleUrl('k', dark: false), light);
  });
}
