import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result/result.dart';
import '../../../core/shared/trip_list/domain/trip_manage.dart';
import '../domain/explore_layers.dart';
import '../domain/explore_map_repository.dart';
import '../domain/explore_place.dart';

/// Mặc định ném lỗi: quên gắn ở `data_overrides.dart` là biết ngay.
final exploreMapRepositoryProvider = Provider<ExploreMapRepository>(
  (ref) => throw UnimplementedError('exploreMapRepositoryProvider chưa được override'),
);

/// Sự kiện mẫu. `null` là bản chạy không có lớp Sự kiện, Tour & vé (prod); dev, staging gắn ở `sample_overrides.dart`.
final exploreSampleLayersProvider = Provider<ExploreSampleLayers?>((ref) => null);

/// Giờ Việt Nam lúc này, để xếp và lọc sự kiện.
final exploreClockProvider = Provider<DateTime Function()>((ref) => vietnamTime);

typedef ExplorePlacesKey = ({String destinationId, ExplorePlaceKind kind});

/// Nơi của một thành phố theo loại, xếp theo mức phổ biến. Khoá có thành phố nên kết quả của thành phố cũ về muộn
/// không lẫn sang thành phố mới. Màn nghe cả hai loại suốt lúc mở, nên đổi lớp không gọi lại.
final explorePlacesProvider = FutureProvider.autoDispose.family<List<ExplorePlace>, ExplorePlacesKey>((ref, key) async {
  final result = await ref.watch(exploreMapRepositoryProvider).fetchPlaces(key.destinationId, key.kind);
  return switch (result) {
    Ok(:final value) => sortByPopularity(value.items),
    Err(:final failure) => throw failure,
  };
});

/// Nội dung một lớp: thẻ ở tấm dưới và nơi được ghim.
@immutable
class ExploreLayerContent {
  const ExploreLayerContent({required this.cards, required this.pins, required this.isEmpty});

  final List<ExplorePlace> cards;
  final List<ExplorePlace> pins;

  /// Không có nơi nào cả; nơi thiếu toạ độ vẫn tính là có.
  final bool isEmpty;
}

const _featuredCount = 6;
const _recommendedAttractions = 4;
const _recommendedDining = 2;

/// Ghép dữ liệu hai loại thành nội dung của [layer] (TASK-133 §4, §7). `null` là lớp không lấy từ nơi.
AsyncValue<ExploreLayerContent>? exploreLayerContent(
  ExploreLayer layer,
  AsyncValue<List<ExplorePlace>> attractions,
  AsyncValue<List<ExplorePlace>> dining,
) => switch (layer) {
  ExploreLayer.attractions => _single(attractions),
  ExploreLayer.dining => _single(dining),
  ExploreLayer.recommended => _recommended(attractions, dining),
  ExploreLayer.friends || ExploreLayer.events || ExploreLayer.tours || ExploreLayer.itineraries => null,
};

AsyncValue<ExploreLayerContent> _single(AsyncValue<List<ExplorePlace>> places) {
  if (places.isLoading) return const AsyncLoading();
  return places.whenData((items) => ExploreLayerContent(cards: items, pins: _located(items).toList(), isEmpty: items.isEmpty));
}

AsyncValue<ExploreLayerContent> _recommended(
  AsyncValue<List<ExplorePlace>> attractions,
  AsyncValue<List<ExplorePlace>> dining,
) {
  if (attractions.isLoading || dining.isLoading) return const AsyncLoading();
  final sights = attractions.value ?? const <ExplorePlace>[];
  final eats = dining.value ?? const <ExplorePlace>[];
  // Một loại lỗi mà loại kia có nơi thì vẫn dùng được. Không còn nơi nào thì phải báo lỗi, không ghi "chưa có dữ liệu".
  final failed = attractions.hasError ? attractions : (dining.hasError ? dining : null);
  if (failed != null && sights.isEmpty && eats.isEmpty) {
    return AsyncError(failed.error!, failed.stackTrace ?? StackTrace.empty);
  }
  return AsyncData(
    ExploreLayerContent(
      cards: sights.take(_featuredCount).toList(),
      pins: [..._located(sights).take(_recommendedAttractions), ..._located(eats).take(_recommendedDining)],
      isEmpty: sights.isEmpty && eats.isEmpty,
    ),
  );
}

Iterable<ExplorePlace> _located(List<ExplorePlace> places) => places.where((p) => p.position != null);
