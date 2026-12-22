import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/trip_expense.dart';

/// Repository chi tiêu; `data_overrides.dart` gắn bản giả hoặc bản nối backend.
/// Mặc định ném lỗi để quên override là biết ngay.
final tripExpenseRepositoryProvider = Provider<TripExpenseRepository>(
  (ref) => throw UnimplementedError('tripExpenseRepositoryProvider chưa được override'),
);
