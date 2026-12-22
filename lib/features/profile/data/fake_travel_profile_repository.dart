import 'dart:async';

import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../domain/travel_preferences.dart';
import '../domain/travel_profile_repository.dart';

/// Repository giả cho test: hồ sơ trong bộ nhớ, mặc định trống. Không gắn vào app
/// (`lib/core/di/data_overrides.dart` chỉ dùng bản nối backend).
class FakeTravelProfileRepository implements TravelProfileRepository {
  FakeTravelProfileRepository({this.profile = TravelPreferences.empty});

  /// Hồ sơ máy chủ đang giữ.
  TravelPreferences profile;

  Failure? fetchFailure;
  Failure? saveFailure;

  /// Giữ lời gọi chờ tới khi test `complete()` để xem trạng thái đang tải, đang lưu.
  Completer<void>? fetchGate;
  Completer<void>? saveGate;

  int fetchCount = 0;
  final saved = <TravelPreferences>[];

  @override
  Future<Result<TravelPreferences>> fetch() async {
    fetchCount++;
    await fetchGate?.future;
    final failure = fetchFailure;
    return failure == null ? Ok(profile) : Err(failure);
  }

  @override
  Future<Result<TravelPreferences>> save(TravelPreferences preferences) async {
    saved.add(preferences);
    await saveGate?.future;
    final failure = saveFailure;
    if (failure != null) return Err(failure);
    profile = preferences;
    return Ok(profile);
  }
}
