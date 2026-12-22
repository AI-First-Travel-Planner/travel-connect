import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/models.dart';
import '../../../result/result.dart';
import '../domain/destination_catalog_repository.dart';

/// Provider nền: mặc định ném lỗi để quên override là biết ngay. Gắn ở `data_overrides.dart`.
final destinationCatalogRepositoryProvider = Provider<DestinationCatalogRepository>(
  (ref) => throw UnimplementedError('destinationCatalogRepositoryProvider chưa được override'),
);

/// Danh mục điểm đến cho màn Chọn điểm đến (RD-31c). `autoDispose`: mở lại màn là gọi lại, không giữ qua phiên.
/// "Thử lại" là `ref.invalidate(destinationCatalogProvider)`. Lỗi ném ra `Failure` để `AsyncStateView` phân loại.
final destinationCatalogProvider = FutureProvider.autoDispose<List<Destination>>((ref) async {
  final result = await ref.watch(destinationCatalogRepositoryProvider).fetchAll();
  return switch (result) {
    Ok(:final value) => value,
    Err(:final failure) => throw failure,
  };
});
