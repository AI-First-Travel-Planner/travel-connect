import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/models.dart';
import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../../../core/shared/destinations/state/destination_catalog_provider.dart';
import '../domain/destination_order.dart';
import '../domain/destination_order_repository.dart';

/// Provider nền: mặc định ném lỗi để quên override là biết ngay. Gắn ở `data_overrides.dart`.
final destinationOrderRepositoryProvider = Provider<DestinationOrderRepository>(
  (ref) => throw UnimplementedError('destinationOrderRepositoryProvider chưa được override'),
);

/// Kết quả theo khoá (§6 luật 1, 2): RD-31 và màn Thứ tự cùng khoá thì dùng chung; khoá cũ về muộn chỉ đổi
/// đúng khoá cũ. Không tự thử lại (§6 luật 12).
final destinationOrderProvider = FutureProvider.autoDispose.family<DestinationOrder, DestinationOrderKey>(
  // Dùng `then`, không `async`: nguồn trả sẵn kết quả thì có ngay ở khung hình đầu.
  (ref, key) => ref
      .watch(destinationOrderRepositoryProvider)
      .fetch(key.destinationIds, key.intercityTransport)
      .then(
        (result) => switch (result) {
          Ok(:final value) => value,
          Err(:final failure) => throw failure,
        },
      ),
  retry: (_, _) => null,
  dependencies: [destinationOrderRepositoryProvider],
);

/// Thứ màn đang hiện cần tính: các nơi theo thứ tự và mã phương tiện.
class DestinationOrderRequest {
  /// Chép [places]: danh sách của nháp bị sửa tại chỗ, khoá của provider thì không được đổi.
  DestinationOrderRequest(List<Destination> places, this.intercityTransport) : places = List.unmodifiable(places);

  final List<Destination> places;
  final String intercityTransport;

  /// Chỉ tải danh mục khi có nơi thiếu `id` và số nơi còn gọi được (§6 luật 10).
  bool get needsCatalog => places.length >= 2 && places.length <= 5 && places.any((d) => d.id == null);

  @override
  bool operator ==(Object other) =>
      other is DestinationOrderRequest &&
      intercityTransport == other.intercityTransport &&
      places.length == other.places.length &&
      Iterable<int>.generate(places.length).every(
        (i) => places[i].id == other.places[i].id && places[i].name == other.places[i].name,
      );

  @override
  int get hashCode => Object.hash(Object.hashAll([for (final d in places) Object.hash(d.id, d.name)]), intercityTransport);
}

/// Trạng thái cho màn. Đang tải mà còn [failure] là đang "Thử lại": banner giữ chỗ, không hiện số.
/// Mọi trường trống và không tải là chưa đủ dữ liệu.
class DestinationOrderView {
  const DestinationOrderView({
    this.loading = false,
    this.failure,
    this.inputMinutes,
    this.suggestedMinutes,
    this.suggestedPositions,
    this.inputLegMinutes,
    this.suggestedLegMinutes,
  });

  DestinationOrderView._pending(AsyncValue<Object?> value)
    : this(
        loading: value.isLoading,
        failure: switch (value.error) {
          null => null,
          final Failure failure => failure,
          _ => const ServerFailure(),
        },
      );

  final bool loading;
  final Failure? failure;
  final int? inputMinutes;
  final int? suggestedMinutes;

  /// Thứ tự đề xuất, là vị trí trong [DestinationOrderRequest.places]: màn xếp lại đúng đối tượng đang có.
  final List<int>? suggestedPositions;

  /// Số phút từng chặng của hai thứ tự; `null` là không có số nào để ghi.
  final List<int?>? inputLegMinutes;
  final List<int?>? suggestedLegMinutes;
}

/// Đổi nơi thành khoá (tra danh mục khi thiếu `id`) rồi đọc kết quả của đúng khoá đó.
final destinationOrderViewProvider = Provider.autoDispose.family<DestinationOrderView, DestinationOrderRequest>(
  (ref, request) {
    var catalog = const <Destination>[];
    if (request.needsCatalog) {
      final load = ref.watch(destinationCatalogProvider);
      if (load.isLoading || load.hasError) return DestinationOrderView._pending(load);
      catalog = load.requireValue;
    }
    final key = destinationOrderKey(request.places, request.intercityTransport, catalog);
    if (key == null) return const DestinationOrderView();
    final result = ref.watch(destinationOrderProvider(key));
    if (result.isLoading || result.hasError) return DestinationOrderView._pending(result);
    return switch (result.requireValue) {
      InsufficientDestinationOrder(:final inputLegMinutes) => DestinationOrderView(inputLegMinutes: inputLegMinutes),
      final SuggestedDestinationOrder order => DestinationOrderView(
        inputMinutes: order.inputMinutes,
        suggestedMinutes: order.suggestedMinutes,
        suggestedPositions: [for (final id in order.suggestedOrder) key.destinationIds.indexOf(id)],
        inputLegMinutes: order.inputLegMinutes,
        suggestedLegMinutes: order.suggestedLegMinutes,
      ),
    };
  },
  dependencies: [destinationOrderProvider, destinationCatalogProvider],
);

/// Dòng thứ tự ở RD-31 đang lắng nghe danh mục `autoDispose` nên lỗi cũ không tự mất: chỗ sắp đọc danh mục (gửi
/// chuyến, mở "Chọn điểm đến") gọi hàm này trước để lỗi cũ được tải lại. Chưa ai đọc hoặc đang tải thì không làm gì.
void dropFailedCatalog(ProviderContainer container) {
  if (!container.read(destinationCatalogProvider.exists)) return;
  final catalog = container.read(destinationCatalogProvider);
  if (catalog.hasError && !catalog.isLoading) container.invalidate(destinationCatalogProvider);
}

/// "Thử lại": đúng một lần gọi, đang chờ thì chạm thêm không làm gì. Danh mục lỗi thì tải lại danh mục trước.
void retryDestinationOrder(WidgetRef ref, DestinationOrderRequest request) {
  final view = ref.read(destinationOrderViewProvider(request));
  if (view.loading || view.failure == null) return;
  var catalog = const <Destination>[];
  if (request.needsCatalog) {
    final load = ref.read(destinationCatalogProvider);
    if (load.hasError || !load.hasValue) {
      ref.invalidate(destinationCatalogProvider);
      return;
    }
    catalog = load.requireValue;
  }
  final key = destinationOrderKey(request.places, request.intercityTransport, catalog);
  if (key != null) ref.invalidate(destinationOrderProvider(key));
}
