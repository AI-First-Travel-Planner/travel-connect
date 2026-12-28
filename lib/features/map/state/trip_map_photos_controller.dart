import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result/result.dart';
import '../domain/trip_map_photos.dart';

/// Giữ kết quả đủ lâu để vuốt qua lại không tải lại, mà URL ký không nằm lâu trong bộ nhớ (ADR-E11 mục 5).
const Duration _photosKeepAlive = Duration(minutes: 5);

/// `data_overrides.dart` gắn bản nối backend. Mặc định ném lỗi để quên override là biết ngay.
final tripMapPhotosRepositoryProvider = Provider<TripMapPhotosRepository>(
  (ref) => throw UnimplementedError('tripMapPhotosRepositoryProvider chưa được override'),
);

/// Ảnh của một nơi theo `placeId`. Ảnh là dữ liệu phụ: lỗi thì trả rỗng để dải ảnh ẩn, không báo lỗi lên màn.
final tripMapPhotosProvider = FutureProvider.autoDispose.family<List<MapPhoto>, String>((ref, placeId) async {
  final link = ref.keepAlive();
  final timer = Timer(_photosKeepAlive, link.close);
  ref.onDispose(timer.cancel);
  return switch (await ref.watch(tripMapPhotosRepositoryProvider).load(placeId)) {
    Ok(:final value) => value,
    Err() => const <MapPhoto>[],
  };
});
