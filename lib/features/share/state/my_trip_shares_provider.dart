import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result/result.dart';
import '../domain/my_trip_shares.dart';
import '../domain/trip_share.dart';

/// Nguồn mức xem của mọi chuyến; `lib/core/di/data_overrides.dart` gắn bản nối backend, test gắn bản giả.
final myTripSharesRepositoryProvider = Provider<MyTripSharesRepository>(
  (ref) => throw UnimplementedError('myTripSharesRepositoryProvider chưa được override'),
);

/// Mức xem theo mã chuyến. `autoDispose`: rời Trang cá nhân là bỏ, mở lại đọc mới.
final myTripSharesProvider = FutureProvider.autoDispose<Map<String, ShareLevel?>>(
  (ref) async => switch (await ref.watch(myTripSharesRepositoryProvider).fetchLevels()) {
    Ok(:final value) => value,
    Err(:final failure) => throw failure,
  },
  retry: (_, _) => null,
);
