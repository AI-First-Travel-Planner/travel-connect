// TASK-235 · TC-T235-1, 2: tìm link chuyến trong chữ dán vào.
// TASK-195 · TC-T195-1, 2: đọc đường dẫn `travelconnect://s/{linkToken}` và kênh nhận từ `MainActivity`.

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/links/incoming_link_source.dart';

const _channel = MethodChannel('vn.travelconnect.app/links');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  test('TC-T195-1: chỉ nhận đúng scheme, host và một đoạn token hợp lệ', () {
    expect(tripLinkTokenOf('travelconnect://s/AbC_12-xyz'), 'AbC_12-xyz');
    expect(tripLinkTokenOf('travelconnect://s/${'a' * 128}'), 'a' * 128);
    for (final bad in [
      'https://s/AbC_12-xyz',
      'travelconnect://j/AbC_12-xyz',
      'travelconnect://s/',
      'travelconnect://s',
      'travelconnect://s/AbC/xyz',
      'travelconnect://s/AbC.xyz',
      'travelconnect://s/${'a' * 129}',
      '',
    ]) {
      expect(tripLinkTokenOf(bad), isNull, reason: bad);
    }
  });

  test('TC-T235-1: tìm link chuyến trong chữ, giữ hoa thường; nhiều link thì lấy link cuối', () {
    for (final (text, link, token) in [
      ('https://a.test/s/AbC_12-xyz', 'https://a.test/s/AbC_12-xyz', 'AbC_12-xyz'),
      (
        'Xem chuyến này nhé: https://a.test/s/AbC_12-xyz?fbclid=1 hay lắm',
        'https://a.test/s/AbC_12-xyz',
        'AbC_12-xyz',
      ),
      ('Link nè https://a.test/s/tok-1.', 'https://a.test/s/tok-1', 'tok-1'),
      ('http://10.0.2.2:3000/s/tok-1', 'http://10.0.2.2:3000/s/tok-1', 'tok-1'),
      ('travelconnect://s/tok-1', 'travelconnect://s/tok-1', 'tok-1'),
      ('https://a.test/s/tok-1/', 'https://a.test/s/tok-1', 'tok-1'),
      ('https://a.test/s/tok-1#x', 'https://a.test/s/tok-1', 'tok-1'),
      ('https://a.test/s/${'a' * 128}', 'https://a.test/s/${'a' * 128}', 'a' * 128),
      ('https://a.test/s/tok-1https://a.test/s/tok-2', 'https://a.test/s/tok-2', 'tok-2'),
      ('https://a.test/s/tok-1https://a.test/abc', 'https://a.test/s/tok-1', 'tok-1'),
    ]) {
      expect(tripLinkIn(text), (link: link, token: token), reason: text);
    }
  });

  test('TC-T235-2: không phải link chuyến', () {
    for (final text in [
      'https://a.test/j/K7M29Q',
      'https://a.test/s/',
      'https://a.test/s/${'a' * 129}',
      'https://a.test/s/tok/khac',
      'https://a.test/s/tok%2Fkhac',
      'https://a.test/x?u=/s/tok-1',
      '/s/tok-1',
      'travel.test/s/tok-1',
      'travelconnect://j/tok-1',
      '',
    ]) {
      expect(tripLinkIn(text), isNull, reason: text);
    }
  });

  group('TC-T195-2: kênh native', () {
    /// Đường dẫn native đang giữ; `take` trả rồi bỏ.
    String? held;

    setUp(() {
      held = null;
      messenger.setMockMethodCallHandler(_channel, (call) async {
        expect(call.method, 'take');
        final link = held;
        held = null;
        return link;
      });
    });
    tearDown(() => messenger.setMockMethodCallHandler(_channel, null));

    /// `MainActivity.onNewIntent`: giữ đường dẫn rồi báo.
    Future<void> arrive(String link) async {
      held = link;
      await messenger.handlePlatformMessage(
        _channel.name,
        _channel.codec.encodeMethodCall(const MethodCall('arrived')),
        (_) {},
      );
      await pumpEventQueue();
    }

    test('có đường dẫn lúc khởi động, nhận thêm khi đang chạy: mỗi cái một lần', () async {
      held = 'travelconnect://s/tok-1';
      final got = <String>[];
      final listening = const ChannelIncomingLinkSource().tripTokens.listen(got.add);
      addTearDown(listening.cancel);
      await pumpEventQueue();
      expect(got, ['tok-1']);

      await arrive('travelconnect://s/tok-2');
      expect(got, ['tok-1', 'tok-2']);

      await arrive('travelconnect://s/tok-2');
      expect(got, ['tok-1', 'tok-2', 'tok-2']);
    });

    test('đường dẫn sai dạng thì bỏ qua, cái sau vẫn nhận', () async {
      held = 'travelconnect://j/tok-1';
      final got = <String>[];
      final listening = const ChannelIncomingLinkSource().tripTokens.listen(got.add);
      addTearDown(listening.cancel);
      await pumpEventQueue();
      expect(got, isEmpty);

      await arrive('travelconnect://s/tok-2');
      expect(got, ['tok-2']);
    });

    test('không có plugin thì không có đường dẫn, không lỗi', () async {
      messenger.setMockMethodCallHandler(_channel, null);
      final got = <String>[];
      final errors = <Object>[];
      final listening = const ChannelIncomingLinkSource().tripTokens.listen(got.add, onError: errors.add);
      addTearDown(listening.cancel);
      await pumpEventQueue();
      expect(got, isEmpty);
      expect(errors, isEmpty);
    });
  });
}
