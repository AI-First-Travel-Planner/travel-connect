import 'package:flutter/foundation.dart';

import '../../../core/result/result.dart';
import 'explore_place.dart';

/// Một trang nơi của một điểm đến. [total] là `pagination.total`.
@immutable
class ExplorePlacePage {
  const ExplorePlacePage({required this.items, required this.total});

  final List<ExplorePlace> items;
  final int total;
}

/// Nơi của bản đồ khám phá (`place-api.md` v0.6 §2.1). Lỗi trả [Result], không ném.
abstract interface class ExploreMapRepository {
  /// Một trang tối đa 50 nơi, theo thứ tự máy chủ.
  Future<Result<ExplorePlacePage>> fetchPlaces(String destinationId, ExplorePlaceKind kind, {int offset = 0});
}
