import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/itinerary_optimization.dart';
import '../domain/itinerary_repository.dart';
import '../domain/itinerary_save.dart';
import '../domain/place_suggestions.dart';
import '../domain/trip_memory.dart';

/// Repository lịch trình; `data_overrides.dart` gắn bản giả hoặc bản nối backend.
/// Mặc định ném lỗi để quên override là biết ngay.
final itineraryRepositoryProvider = Provider<ItineraryRepository>(
  (ref) => throw UnimplementedError('itineraryRepositoryProvider chưa được override'),
);

/// Ghi lịch và tìm nơi (TASK-032), gắn ở `data_overrides.dart`.
final itinerarySaveRepositoryProvider = Provider<ItinerarySaveRepository>(
  (ref) => throw UnimplementedError('itinerarySaveRepositoryProvider chưa được override'),
);

final placeSearchRepositoryProvider = Provider<PlaceSearchRepository>(
  (ref) => throw UnimplementedError('placeSearchRepositoryProvider chưa được override'),
);

/// Nơi cho các dải gợi ý của RD-63, gắn ở `data_overrides.dart`.
final placeSuggestionRepositoryProvider = Provider<PlaceSuggestionRepository>(
  (ref) => throw UnimplementedError('placeSuggestionRepositoryProvider chưa được override'),
);

/// Thêm nơi tự nhập bằng `POST` (TASK-033), gắn ở `data_overrides.dart`.
final customActivityRepositoryProvider = Provider<CustomActivityRepository>(
  (ref) => throw UnimplementedError('customActivityRepositoryProvider chưa được override'),
);

/// Xem trước tối ưu (TASK-123), gắn ở `data_overrides.dart` cho cả bản dev lẫn staging.
final itineraryOptimizeRepositoryProvider = Provider<ItineraryOptimizeRepository>(
  (ref) => throw UnimplementedError('itineraryOptimizeRepositoryProvider chưa được override'),
);

/// Ảnh ở tab Kỷ niệm (TASK-238), gắn ở `data_overrides.dart`.
final tripMemoryRepositoryProvider = Provider<TripMemoryRepository>(
  (ref) => throw UnimplementedError('tripMemoryRepositoryProvider chưa được override'),
);

/// Lịch của chuyến chưa lên máy chủ (chuyến trong `AppState`). `null` khi chỉ có chuyến mẫu.
/// `app.dart` override trong `ProviderScope` con cùng [itineraryRepositoryProvider] để bản giả đọc đúng nguồn.
final localItinerarySourceProvider = Provider<LocalItinerarySource?>(
  (ref) => throw UnimplementedError('localItinerarySourceProvider chưa được override'),
);
