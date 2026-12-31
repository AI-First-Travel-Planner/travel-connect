// Ảnh điểm đến giả cho test màn cộng đồng (BUG-052, BUG-053). Phần giả mạng nằm ở `destination_photo_loader_test.dart`.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/destinations/domain/destination_catalog_repository.dart';
import 'package:travel_connect/core/shared/photos/photo_info_sheet.dart';

import '../core/shared/destinations/destination_photo_loader_test.dart' show destinationPhoto;

Destination photoPlace(String id, String name, List<String> authors) => Destination(
  id: id,
  name: name,
  province: '',
  photos: [for (final a in authors) destinationPhoto(a)],
  coverPhoto: authors.isEmpty ? null : destinationPhoto(authors.first, width: 320, height: 320),
);

/// Đà Nẵng ba ảnh, Hội An hai ảnh.
final photoCatalog = [
  photoPlace('d-dn', 'Đà Nẵng', ['DN0', 'DN1', 'DN2']),
  photoPlace('d-ha', 'Hội An', ['HA0', 'HA1']),
];

/// Danh mục trả [result], đếm số lời gọi.
class FakeDestinationPhotos implements DestinationCatalogRepository {
  FakeDestinationPhotos([this.result = const Err(OfflineFailure())]);

  Result<List<Destination>> result;
  int calls = 0;

  @override
  Future<Result<List<Destination>>> fetchAll() async {
    calls++;
    return result;
  }
}

/// Chờ tới khi không còn ảnh nào đang tải, không chờ một khoảng cố định: máy bận thì ảnh giải mã lâu hơn.
Future<void> settlePhotos(WidgetTester tester) async {
  await tester.pump();
  for (var i = 0; i < 40; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();
    if (imageCache.pendingImageCount == 0) return;
  }
}

/// Ảnh máy chủ của [author] đang được vẽ, không chỉ có nút ghi công. Ảnh thu nhỏ thì [width] là 320.
Finder drawnPhoto(String author, {int width = 1920, int height = 1280}) {
  final url = destinationPhoto(author, width: width, height: height).url.toString();
  return find.byWidgetPredicate(
    (w) => w is Image && w.image is ResizeImage && (w.image as ResizeImage).imageProvider == NetworkImage(url),
  );
}

/// Tác giả ghi ở nút thông tin ảnh đang hiện; `null` khi không có nút.
String? shownPhotoAuthor(WidgetTester tester) =>
    tester.widgetList<PhotoInfoButton>(find.byType(PhotoInfoButton)).firstOrNull?.photo.author;
