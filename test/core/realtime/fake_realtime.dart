import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:travel_connect/core/realtime/realtime_session_controller.dart';
import 'package:travel_connect/core/realtime/realtime_socket.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';

/// Máy chủ tức thì giả: cấp vé, nhận kết nối, phát khung theo lệnh của test.
class FakeRealtime {
  final connections = <FakeConnection>[];
  int tickets = 0;

  /// Lỗi của lần xin vé.
  Failure? failure;

  /// Từ chối bắt tay.
  bool refuse = false;

  FakeConnection get last => connections.last;

  List<Override> get overrides => [
        realtimeTicketSourceProvider.overrideWithValue(() async {
          tickets++;
          return switch (failure) {
            final failure? => Err(failure),
            null => Ok(Uri.parse('wss://api.test/socket?ticket=$tickets')),
          };
        }),
        realtimeConnectorProvider.overrideWithValue((_) async {
          if (refuse) return null;
          connections.add(FakeConnection());
          return last;
        }),
      ];
}

class FakeConnection implements RealtimeConnection {
  final _frames = StreamController<String>(sync: true);
  final sent = <String>[];
  bool closed = false;

  @override
  int? closeCode;

  @override
  Stream<String> get frames => _frames.stream;

  @override
  void send(String frame) => sent.add(frame);

  @override
  void close() => closed = true;

  void emit(String type, [Map<String, dynamic> data = const {}]) =>
      _frames.add(jsonEncode({'type': type, 'id': 'f', 'data': data}));

  void hello() => emit('hello', {'serverTime': '2027-01-01T00:00:00Z', 'heartbeatSeconds': 25});

  /// Máy chủ đóng với [code]; `null` là rớt mạng.
  void drop(int? code) {
    closeCode = code;
    unawaited(_frames.close());
  }
}
