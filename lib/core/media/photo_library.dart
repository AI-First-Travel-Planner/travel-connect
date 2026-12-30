import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:photo_manager/photo_manager.dart';

import '../storage/flag_store.dart';

/// Mức quyền xem ảnh trong máy.
enum PhotoAccess {
  notAsked,
  denied,

  /// Android 14 trở lên: chỉ các ảnh người dùng chọn.
  limited,
  all;

  bool get canRead => this == limited || this == all;
}

/// Số ảnh đọc mỗi lần.
const photoPageSize = 60;

const _thumbnailSize = ThumbnailSize.square(256);
const _deniedFlag = 'photos.permissionDenied';

/// Một ảnh trong máy. [id] chỉ ở bộ nhớ: không log, không gửi đi.
class LibraryPhoto {
  const LibraryPhoto(this.id);

  final String id;
}

/// Một trang ảnh. [photos] có thể ít hơn [photoPageSize] dù còn trang sau, vì ảnh đã mất tệp bị bỏ; hết hay chưa thì
/// tính từ [total].
class PhotoPage {
  const PhotoPage({required this.total, required this.photos});

  final int total;
  final List<LibraryPhoto> photos;
}

/// Ảnh trong máy cho lưới ảnh (TASK-178, ADR-AP-03). Không ném lỗi.
abstract interface class PhotoLibrary {
  /// Đọc mức quyền, không mở hộp nào. Lỗi thì coi như bị từ chối.
  Future<PhotoAccess> access();

  /// Mở hộp xin quyền của Android; giải thích cho người dùng trước khi gọi. Bị từ chối thì ghi nhớ.
  Future<PhotoAccess> request();

  /// Mở hộp chọn thêm ảnh của Android khi đang ở [PhotoAccess.limited].
  Future<void> selectMore();

  /// Ghi nhớ là đã bị từ chối, để lần sau không hỏi lại.
  Future<void> markDenied();

  /// Đọc trang [page], mới nhất trước. Trang 0 mở lại danh sách. `null` khi lỗi. Thiếu quyền thì Android trả danh sách
  /// rỗng chứ không báo lỗi, nên gọi [access] trước.
  Future<PhotoPage?> read(int page);

  /// JPEG nhỏ, `null` khi không đọc được.
  Future<Uint8List?> thumbnail(LibraryPhoto photo);

  /// Tệp gốc, còn nguyên EXIF: chỉ đưa cho bước làm sạch, không log. `null` khi ảnh không còn. Có thể là bản chép trong
  /// cache nên phải [PhotoCache.hold] trước khi gọi.
  Future<String?> originPath(LibraryPhoto photo);

  /// Xoá ảnh nhỏ và bản chép ảnh gốc trong cache của app. Dùng qua [PhotoCache].
  Future<void> clearCache();
}

final photoLibraryProvider = Provider<PhotoLibrary>(
  (ref) => throw UnimplementedError('Gắn PhotoLibrary ở data_overrides.dart'),
);

/// Sống suốt phiên app: tính cả việc đọc còn dở của màn đã đóng.
final photoCacheProvider = Provider<PhotoCache>((ref) => PhotoCache(ref.watch(photoLibraryProvider)));

/// Dọn cache của [PhotoLibrary] khi không còn ai đọc: lệnh dọn xoá mọi tệp, kể cả tệp đang chép dở của lượt khác.
class PhotoCache {
  PhotoCache(this._library);

  final PhotoLibrary _library;
  int _holds = 0;
  bool _clearWanted = false;

  /// Giữ cache từ trước lúc đọc. Mỗi lần giữ phải [release] đúng một lần.
  void hold() => _holds++;

  void release() {
    assert(_holds > 0, 'release() phải đi sau hold()');
    _holds--;
    _clearWhenFree();
  }

  /// Dọn ngay, hoặc khi người cuối cùng [release].
  void clear() {
    _clearWanted = true;
    _clearWhenFree();
  }

  void _clearWhenFree() {
    if (_holds > 0 || !_clearWanted) return;
    _clearWanted = false;
    unawaited(_library.clearCache());
  }
}

/// File duy nhất import `photo_manager`.
class DevicePhotoLibrary implements PhotoLibrary {
  DevicePhotoLibrary({this._openFlags = FlagStore.open, this._originFile = _nativeOriginFile});

  static const _permission = PermissionRequestOption(
    androidPermission: AndroidPermission(type: RequestType.image, mediaLocation: false),
  );

  final Future<FlagStore?> Function() _openFlags;
  final Future<File?> Function(String id) _originFile;

  /// Danh sách mở ở trang 0. [_opened] tăng mỗi lần mở: lượt cũ về muộn không ghi đè.
  ({AssetPathEntity? path, int total}) _album = (path: null, total: 0);
  int _opened = 0;

  @override
  Future<PhotoAccess> access() async {
    try {
      final access = _accessOf(await PhotoManager.getPermissionState(requestOption: _permission));
      if (access.canRead) return access;
      // Android trả "từ chối" cả khi chưa từng hỏi.
      final flags = await _openFlags();
      return flags?.getString(_deniedFlag) == null ? PhotoAccess.notAsked : PhotoAccess.denied;
    } catch (_) {
      return PhotoAccess.denied;
    }
  }

  @override
  Future<PhotoAccess> request() async {
    try {
      final access = _accessOf(await PhotoManager.requestPermissionExtend(requestOption: _permission));
      if (!access.canRead) await markDenied();
      return access;
    } catch (_) {
      return PhotoAccess.denied;
    }
  }

  @override
  Future<void> selectMore() async {
    try {
      await PhotoManager.presentLimited(type: RequestType.image);
    } catch (_) {
      // Nơi gọi đọc lại quyền và danh sách, nên hộp không mở được thì danh sách giữ như cũ.
    }
  }

  @override
  Future<void> markDenied() async {
    try {
      await (await _openFlags())?.setString(_deniedFlag, '1');
    } catch (_) {
      // Không ghi được thì lần sau giải thích lại.
    }
  }

  @override
  Future<PhotoPage?> read(int page) async {
    try {
      if (page == 0) {
        final albums = await PhotoManager.getAssetPathList(
          onlyAll: true,
          type: RequestType.image,
          // Bỏ trống thì không có thứ tự; `FilterOptionGroup` thì mất ảnh chưa ghi kích thước.
          filterOption: PMFilter.defaultValue(),
        );
        final album = albums.firstOrNull;
        final turn = ++_opened;
        final total = await album?.assetCountAsync ?? 0;
        if (turn == _opened) _album = (path: album, total: total);
      }
      final (path: album, :total) = _album;
      final assets = await album?.getAssetListPaged(page: page, size: photoPageSize) ?? const [];
      return PhotoPage(total: total, photos: [for (final asset in assets) LibraryPhoto(asset.id)]);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<Uint8List?> thumbnail(LibraryPhoto photo) async {
    try {
      return await _assetOf(photo.id).thumbnailDataWithSize(_thumbnailSize);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<String?> originPath(LibraryPhoto photo) async {
    try {
      final file = await _originFile(photo.id);
      return file != null && await file.exists() ? file.path : null;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> clearCache() async {
    try {
      await PhotoManager.clearFileCache();
    } catch (_) {
      // Lần đóng lưới hoặc tải ảnh sau dọn tiếp.
    }
  }

  static PhotoAccess _accessOf(PermissionState state) => switch (state) {
    PermissionState.authorized => PhotoAccess.all,
    PermissionState.limited => PhotoAccess.limited,
    PermissionState.notDetermined || PermissionState.restricted || PermissionState.denied => PhotoAccess.denied,
  };

  /// Plugin chỉ cần mã và loại để đọc ảnh nhỏ, ảnh gốc.
  static AssetEntity _assetOf(String id) =>
      AssetEntity(id: id, typeInt: AssetType.image.index, width: 0, height: 0);

  static Future<File?> _nativeOriginFile(String id) => _assetOf(id).originFile;
}
