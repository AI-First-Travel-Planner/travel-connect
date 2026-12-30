import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/models.dart';
import '../../../result/result.dart';
import '../domain/destination_catalog_repository.dart';

/// Nguồn ảnh điểm đến: cùng route với danh mục nhưng là provider riêng, vì màn Chọn điểm đến và bộ điều khiển thứ tự
/// dựa vào vòng đời của `destinationCatalogProvider` (TASK-180 §6.4). Gắn ở `data_overrides.dart`.
final destinationPhotosRepositoryProvider = Provider<DestinationCatalogRepository>(
  (ref) => throw UnimplementedError('destinationPhotosRepositoryProvider chưa được override'),
);

/// Danh mục kèm ảnh, giữ tới khi đóng app. Lỗi thì không giữ: không còn màn nào nghe là lần sau gọi lại; còn màn
/// nghe thì gọi [dropFailedDestinationPhotos].
final destinationPhotosProvider = FutureProvider.autoDispose<List<Destination>>((ref) async {
  // Giữ ngay từ lúc gọi: đóng màn khi đang tải vẫn dùng được kết quả.
  final link = ref.keepAlive();
  try {
    final result = await ref.watch(destinationPhotosRepositoryProvider).fetchAll();
    return switch (result) {
      Ok(:final value) => value,
      Err(:final failure) => throw failure,
    };
  } catch (_) {
    link.close();
    rethrow;
  }
}, retry: (_, _) => null);

/// Màn nằm dưới vẫn nghe nên lỗi cũ không tự mất: màn sắp hiện ảnh gọi hàm này một lần lúc mở. Chưa ai đọc, đang tải
/// hoặc đã có ảnh thì không làm gì. Không gọi từ bộ tải ảnh: cuộn danh sách lúc mất mạng sẽ gọi dồn.
void dropFailedDestinationPhotos(ProviderContainer container) {
  if (!container.read(destinationPhotosProvider.exists)) return;
  final photos = container.read(destinationPhotosProvider);
  if (photos.hasError && !photos.isLoading) container.invalidate(destinationPhotosProvider);
}

/// Nơi trong [all] ứng với [id]. Không có [id] (nháp từ Trang chủ) thì theo tên trùng khớp hoàn toàn; không tìm gần
/// đúng, không mượn ảnh nơi khác.
Destination? destinationWithPhotos(List<Destination> all, {String? id, required String name}) =>
    all.where((d) => id != null ? d.id == id : d.name == name).firstOrNull;
