// TASK-235 · TC-T235-10: link dán trong app đi cùng luồng.
// TASK-195 · TC-T195-3 đến 5: giữ link chia sẻ tới khi vào màn chính, mỗi link mở đúng một lần.

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/shared/community/state/trip_link_controller.dart';

void main() {
  late StreamController<String> links;
  late TripLinkController controller;
  late List<String> opened;

  setUp(() {
    links = StreamController<String>(sync: true);
    opened = [];
    controller = TripLinkController(links.stream)..bind(opened.add);
  });
  tearDown(() => controller.dispose());

  test('TC-T195-3: hai link tới khi chưa ở màn chính thì chỉ mở link sau, đúng một lần', () {
    links
      ..add('tok-1')
      ..add('tok-2');
    expect(opened, isEmpty);

    controller.enterHome();
    expect(opened, ['tok-2']);

    controller
      ..leaveHome()
      ..enterHome();
    expect(opened, ['tok-2']);
  });

  test('TC-T195-4: ở màn chính thì mở ngay; tới sau khi phiên bắt đầu đóng thì chờ lần vào sau', () {
    controller.enterHome();
    links.add('tok-1');
    expect(opened, ['tok-1']);

    controller.leaveHome();
    links.add('tok-2');
    expect(opened, ['tok-1']);

    controller.enterHome();
    expect(opened, ['tok-1', 'tok-2']);
  });

  test('TC-T235-10: `open` ở màn chính thì mở ngay; phiên đang đóng thì giữ, vào lại mở đúng một lần', () {
    controller
      ..enterHome()
      ..open('tok-1');
    expect(opened, ['tok-1']);

    controller
      ..leaveHome()
      ..open('tok-2');
    expect(opened, ['tok-1']);

    controller
      ..enterHome()
      ..leaveHome()
      ..enterHome();
    expect(opened, ['tok-1', 'tok-2']);
  });

  group('TC-T195-5: link trả lại vì hết phiên', () {
    setUp(() {
      controller.enterHome();
      links.add('tok-1');
      controller.leaveHome();
      opened.clear();
    });

    test('đã có link mới hơn thì mở link mới', () {
      links.add('tok-2');
      controller
        ..giveBack('tok-1')
        ..enterHome();
      expect(opened, ['tok-2']);
    });

    test('chưa có link nào thì mở lại chính nó', () {
      controller
        ..giveBack('tok-1')
        ..enterHome();
      expect(opened, ['tok-1']);
    });
  });
}
