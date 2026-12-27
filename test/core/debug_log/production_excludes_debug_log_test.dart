import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _pkg = 'package:travel_connect/';
const _module = 'lib/core/debug_log/';

/// Mọi tệp trong `lib/` mà [entry] với tới qua import, export, part.
Set<String> _reachable(String entry) {
  final seen = <String>{};
  final queue = [entry];
  final directive = RegExp(r'''^\s*(?:import|export|part)\s+['"]([^'"]+)['"]''', multiLine: true);
  while (queue.isNotEmpty) {
    final path = queue.removeLast();
    if (!seen.add(path)) continue;
    final file = File(path);
    if (!file.existsSync()) continue;
    for (final m in directive.allMatches(file.readAsStringSync())) {
      final uri = m.group(1)!;
      if (uri.startsWith(_pkg)) {
        queue.add('lib/${uri.substring(_pkg.length)}');
      } else if (!uri.contains(':')) {
        queue.add(Uri.parse(path).resolve(uri).path);
      }
    }
  }
  return seen;
}

void main() {
  test('bản prod (main.dart) không với tới màn log', () {
    final files = _reachable('lib/main.dart');
    expect(files, contains('lib/app/app.dart'));
    expect(files.where((p) => p.startsWith(_module)), isEmpty);
  });

  test('bản dev và staging có màn log', () {
    for (final entry in ['lib/main_dev.dart', 'lib/main_staging.dart']) {
      expect(_reachable(entry), contains('${_module}debug_log_kit.dart'), reason: entry);
    }
  });

  test('Android: prod nhận cầu nối rỗng, dev và staging nhận bản đọc cảm biến', () {
    final gradle = File('android/app/build.gradle.kts').readAsStringSync();
    String sourceSet(String name) =>
        RegExp('getByName\\("$name"\\) \\{(.*?)\\}', dotAll: true).firstMatch(gradle)?.group(1) ?? '';
    expect(sourceSet('dev'), contains('"src/debugTools/kotlin"'));
    expect(sourceSet('staging'), contains('"src/debugTools/kotlin"'));
    expect(sourceSet('prod'), contains('"src/noDebugTools/kotlin"'));
    expect(sourceSet('prod'), isNot(contains('"src/debugTools/kotlin"')));

    final stub = File('android/app/src/noDebugTools/kotlin/vn/travelconnect/app/DebugToolsBridge.kt').readAsStringSync();
    expect(stub, isNot(contains('SensorManager')));
    expect(stub, isNot(contains('Channel(')));
  });

  test('CD staging build từ main_staging.dart', () {
    expect(File('.github/workflows/cd-staging.yml').readAsStringSync(), contains('-t lib/main_staging.dart'));
  });
}
