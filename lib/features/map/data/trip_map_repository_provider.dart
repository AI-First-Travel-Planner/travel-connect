import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/trip_map_repository.dart';

/// Repository bản đồ chuyến đi; `data_overrides.dart` gắn bản nối backend.
/// Mặc định ném lỗi để quên override là biết ngay.
final tripMapRepositoryProvider = Provider<TripMapRepository>(
  (ref) => throw UnimplementedError('tripMapRepositoryProvider chưa được override'),
);
