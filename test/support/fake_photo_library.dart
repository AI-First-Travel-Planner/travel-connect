import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:travel_connect/core/media/photo_library.dart';

/// PNG 1 × 1 cho ảnh nhỏ.
final _pixel = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==',
);

List<LibraryPhoto> samplePhotos(int count) => [for (var i = 0; i < count; i++) LibraryPhoto('p$i')];

/// Thư viện ảnh giả của test (TASK-178). Mặc định đã bị từ chối quyền nên "Chọn từ thư viện" mở trình chọn ảnh.
class FakePhotoLibrary implements PhotoLibrary {
  FakePhotoLibrary({this.level = PhotoAccess.denied, int count = 0}) : photos = samplePhotos(count);

  PhotoAccess level;

  /// Mức quyền sau khi hộp của Android đóng.
  PhotoAccess afterRequest = PhotoAccess.denied;

  /// Việc người dùng làm trong hộp "Chọn thêm" của Android.
  void Function()? onSelectMore;

  List<LibraryPhoto> photos;

  /// Ảnh có trong danh sách nhưng tệp đã mất: plugin bỏ khỏi trang, vẫn tính vào tổng.
  final missing = <String>{};
  final brokenThumbnails = <String>{};
  final withoutPath = <String>{};

  /// Số lần đọc danh sách sắp tới bị lỗi.
  var failReads = 0;
  final readGates = <Completer<void>?>[];
  Completer<void>? accessGate;
  Completer<void>? requestGate;
  Completer<void>? pathGate;
  Completer<void>? selectGate;
  Completer<void>? thumbnailGate;

  var accessReads = 0;
  var requests = 0;
  var selections = 0;
  var denials = 0;
  var clears = 0;
  final reads = <int>[];
  final pathReads = <String>[];

  @override
  Future<PhotoAccess> access() async {
    accessReads++;
    await accessGate?.future;
    return level;
  }

  @override
  Future<PhotoAccess> request() async {
    requests++;
    await requestGate?.future;
    return level = afterRequest;
  }

  @override
  Future<void> selectMore() async {
    selections++;
    await selectGate?.future;
    onSelectMore?.call();
  }

  @override
  Future<void> markDenied() async => denials++;

  @override
  Future<PhotoPage?> read(int page) async {
    reads.add(page);
    final all = photos;
    final fails = failReads > 0;
    if (fails) failReads--;
    final gate = readGates.isEmpty ? null : readGates.removeAt(0);
    await gate?.future;
    if (fails) return null;
    return PhotoPage(
      total: all.length,
      photos: [
        for (final photo in all.skip(page * photoPageSize).take(photoPageSize))
          if (!missing.contains(photo.id)) photo,
      ],
    );
  }

  @override
  Future<Uint8List?> thumbnail(LibraryPhoto photo) async {
    await thumbnailGate?.future;
    return brokenThumbnails.contains(photo.id) ? null : _pixel;
  }

  @override
  Future<String?> originPath(LibraryPhoto photo) async {
    pathReads.add(photo.id);
    await pathGate?.future;
    return withoutPath.contains(photo.id) ? null : '/dcim/${photo.id}.jpg';
  }

  @override
  Future<void> clearCache() async => clears++;
}
