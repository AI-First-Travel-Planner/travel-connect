// TASK-044 · TC-17: seam dựng video trên kênh giả. Lỗi nào của kênh cũng thành `Err`, không ném qua lớp.

import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/video/video_exporter.dart';

const _channel = MethodChannel('vn.travelconnect.app/video');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const exporter = VideoExporter();
  final calls = <MethodCall>[];

  void answer(Future<Object?>? Function(MethodCall call) handler) =>
      messenger.setMockMethodCallHandler(_channel, (call) {
        calls.add(call);
        return handler(call);
      });

  setUp(calls.clear);
  tearDown(() => messenger.setMockMethodCallHandler(_channel, null));

  test('gọi đúng hàm, đúng tham số của kênh', () async {
    answer(
      (call) async => switch (call.method) {
        'canSave' || 'requestSavePermission' => true,
        'finish' => '/tam/Nhin-lai-Da-Lat.mp4',
        _ => null,
      },
    );
    expect(await exporter.canSave(), isTrue);
    expect(await exporter.requestSavePermission(), isTrue);
    expect(await exporter.start(width: 720, height: 1280, fps: 24), isA<Ok<void>>());
    expect(await exporter.addFrame(Uint8List(4)), isA<Ok<void>>());
    expect((await exporter.finish('Nhin-lai-Da-Lat.mp4') as Ok<String>).value, '/tam/Nhin-lai-Da-Lat.mp4');
    await exporter.cancel();

    expect([for (final c in calls) c.method], [
      'canSave',
      'requestSavePermission',
      'start',
      'addFrame',
      'finish',
      'cancel',
    ]);
    expect(calls[2].arguments, {'width': 720, 'height': 1280, 'fps': 24});
    expect(calls[4].arguments, 'Nhin-lai-Da-Lat.mp4');
  });

  test('TC-17 · kênh báo lỗi', () async {
    answer((_) async => throw PlatformException(code: 'video_failed'));
    expect(await exporter.canSave(), isFalse);
    expect(await exporter.requestSavePermission(), isFalse);
    expect(await exporter.start(width: 720, height: 720, fps: 24), isA<Err<void>>());
    expect(await exporter.addFrame(Uint8List(4)), isA<Err<void>>());
    expect(await exporter.finish('a.mp4'), isA<Err<String>>());
    await exporter.cancel();
  });

  test('TC-17 · không có kênh', () async {
    expect(await exporter.canSave(), isFalse);
    expect(await exporter.start(width: 720, height: 720, fps: 24), isA<Err<void>>());
    expect(await exporter.finish('a.mp4'), isA<Err<String>>());
    await exporter.cancel();
  });
}
