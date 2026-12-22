import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/itinerary_repository.dart';

/// Repository lịch trình; `data_overrides.dart` gắn bản giả hoặc bản nối backend.
/// Mặc định ném lỗi để quên override là biết ngay.
final itineraryRepositoryProvider = Provider<ItineraryRepository>(
  (ref) => throw UnimplementedError('itineraryRepositoryProvider chưa được override'),
);

/// Lịch của chuyến chưa lên máy chủ (chuyến trong `AppState`). `null` khi chỉ có chuyến mẫu.
/// `app.dart` override trong `ProviderScope` con cùng [itineraryRepositoryProvider] để bản giả đọc đúng nguồn.
final localItinerarySourceProvider = Provider<LocalItinerarySource?>(
  (ref) => throw UnimplementedError('localItinerarySourceProvider chưa được override'),
);
