import 'dart:convert';

import 'package:flutter/services.dart';

/// Đọc `assets/fixtures/<path>.json` cho bản dev, chờ độ trễ giả để màn thấy trạng thái đang tải.
/// Lỗi đọc asset (đường dẫn sai) là lỗi lập trình, cố ý không đổi thành Failure.
class FixtureLoader {
  const FixtureLoader(this._bundle, this._delay);

  final AssetBundle _bundle;
  final Duration _delay;

  Future<Object?> load(String path) async {
    await Future<void>.delayed(_delay);
    final raw = await _bundle.loadString('assets/fixtures/$path.json');
    return jsonDecode(raw);
  }
}
