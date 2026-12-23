import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/trip_expense.dart';

/// Repository chi tiêu. `null` = backend chưa có endpoint chi tiêu: màn ẩn phần ghi chi và ghi "chưa xác định".
/// Khi backend có `expense.md`, `data_overrides.dart` gắn bản nối backend.
final tripExpenseRepositoryProvider = Provider<TripExpenseRepository?>((ref) => null);
