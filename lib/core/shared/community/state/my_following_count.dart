import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Số người mình đang theo dõi, để nơi dùng phân biệt "chưa theo dõi ai" với "chưa ai chia sẻ" (TASK-164). `null` là chưa
/// biết: máy chủ không trả, hoặc tải lỗi. Nối với hồ sơ của `profile` ở `core/di/data_overrides.dart`.
final myFollowingCountProvider = FutureProvider.autoDispose<int?>((ref) async => null);
