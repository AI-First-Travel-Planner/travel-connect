// Bản giả của TASK-086 (§11 Q9): chỉ test dùng, không nằm trong lib/.

import 'dart:async';

import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/map/domain/trip_map.dart';
import 'package:travel_connect/features/map/domain/trip_map_repository.dart';

import 'trip_map_sample.dart';

enum TripMapScenario { normal, error, offline, empty }

class FakeTripMapRepository implements TripMapRepository {
  FakeTripMapRepository({this.scenario = TripMapScenario.normal, this.data, this.failure, this.delay});

  TripMapScenario scenario;

  /// Thay mẫu mặc định khi kịch bản là [TripMapScenario.normal].
  TripMap? data;

  /// Lỗi trả về khi kịch bản là [TripMapScenario.error]; vắng thì `ServerFailure`.
  Failure? failure;

  /// Chờ trước khi trả, để test ca "đang tải quá 300 ms".
  Duration? delay;

  final loadedTripIds = <String>[];
  var _drift = false;

  int get loads => loadedTripIds.length;

  /// Mọi lần `load` sau đó trả `mapVersionMatches = false` (AC-23).
  void setItineraryVersionDrift() => _drift = true;

  @override
  Future<Result<TripMap>> load(String tripId) async {
    loadedTripIds.add(tripId);
    final wait = delay;
    if (wait != null) await Future<void>.delayed(wait);
    switch (scenario) {
      case TripMapScenario.error:
        return Err(failure ?? const ServerFailure());
      case TripMapScenario.offline:
        return const Err(OfflineFailure());
      case TripMapScenario.empty:
        final base = data ?? sampleTripMap(versionDrift: _drift);
        return Ok(
          TripMap(
            days: [
              for (final d in base.days)
                TripMapDay(date: d.date, dayNumber: d.dayNumber, stops: const [], segments: const []),
            ],
            mapVersionMatches: !_drift,
          ),
        );
      case TripMapScenario.normal:
        final base = data ?? sampleTripMap(versionDrift: _drift);
        return Ok(_drift ? TripMap(days: base.days, mapVersionMatches: false) : base);
    }
  }
}
