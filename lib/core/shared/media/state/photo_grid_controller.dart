import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../media/photo_library.dart';

/// Trang đầu của lưới ảnh.
enum PhotoGridPhase { loading, ready, failed }

class PhotoGridState {
  const PhotoGridState({
    this.phase = PhotoGridPhase.loading,
    this.isLimited = false,
    this.total = 0,
    this.photos = const [],
    this.nextPage = 0,
    this.moreFailed = false,
    this.photoUnusable = false,
  });

  final PhotoGridPhase phase;

  /// Người dùng chỉ cho xem một số ảnh; [total] là số ảnh đó.
  final bool isLimited;
  final int total;

  /// Mới nhất trước.
  final List<LibraryPhoto> photos;
  final int nextPage;

  /// Trang [nextPage] đọc lỗi, chờ người dùng bấm Thử lại.
  final bool moreFailed;

  /// Ảnh vừa chạm không lấy được tệp.
  final bool photoUnusable;

  bool get hasMore => nextPage * photoPageSize < total;
  bool get isEmpty => phase == PhotoGridPhase.ready && !isLimited && photos.isEmpty && !hasMore;

  PhotoGridState copyWith({bool? moreFailed, bool? photoUnusable}) => PhotoGridState(
    phase: phase,
    isLimited: isLimited,
    total: total,
    photos: photos,
    nextPage: nextPage,
    moreFailed: moreFailed ?? this.moreFailed,
    photoUnusable: photoUnusable ?? this.photoUnusable,
  );
}

final photoGridControllerProvider = NotifierProvider.autoDispose<PhotoGridController, PhotoGridState>(
  PhotoGridController.new,
);

/// Đọc ảnh trong máy cho tấm "Chọn ảnh" (TASK-178). [load], [loadMore], [selectMore] trả `false` khi quyền xem ảnh
/// không còn: đã ghi nhớ, màn đóng lưới và mở trình chọn ảnh của Android.
class PhotoGridController extends Notifier<PhotoGridState> {
  /// Tăng mỗi lần đọc lại từ đầu: trang của lượt cũ về muộn thì bỏ.
  int _turn = 0;
  bool _loadingMore = false;
  bool _selecting = false;
  bool _picking = false;

  PhotoLibrary get _library => ref.read(photoLibraryProvider);

  @override
  PhotoGridState build() => const PhotoGridState();

  /// Đọc lại từ trang đầu.
  Future<bool> load() async {
    final turn = ++_turn;
    _loadingMore = false;
    state = const PhotoGridState();
    return _read(turn);
  }

  /// Đọc trang tiếp theo; đang đọc hoặc đã hết thì thôi.
  Future<bool> loadMore() async {
    if (!ref.mounted || _loadingMore || state.phase != PhotoGridPhase.ready || !state.hasMore) return true;
    final turn = _turn;
    _loadingMore = true;
    state = state.copyWith(moreFailed: false);
    final canRead = await _read(turn);
    if (turn == _turn) _loadingMore = false;
    return canRead;
  }

  /// Mở hộp "Chọn thêm" của Android rồi đọc lại quyền và danh sách.
  Future<bool> selectMore() async {
    if (_selecting) return true;
    _selecting = true;
    await _library.selectMore();
    _selecting = false;
    return !ref.mounted || await load();
  }

  /// Tệp gốc của [photo]. `null` khi không lấy được (có câu báo) hoặc đang lấy ảnh khác.
  Future<String?> originPath(LibraryPhoto photo) async {
    if (_picking) return null;
    _picking = true;
    state = state.copyWith(photoUnusable: false);
    final path = await _library.originPath(photo);
    _picking = false;
    if (path == null && ref.mounted) state = state.copyWith(photoUnusable: true);
    return path;
  }

  /// Hết quyền mà màn chưa đóng được: để lối thử lại.
  void fail() {
    _turn++;
    state = const PhotoGridState(phase: PhotoGridPhase.failed);
  }

  Future<bool> _read(int turn) async {
    final library = _library;
    final access = await library.access();
    if (_isDropped(turn)) return true;
    if (!access.canRead) {
      await library.markDenied();
      return _isDropped(turn);
    }
    final index = state.nextPage;
    final page = await library.read(index);
    if (_isDropped(turn)) return true;
    if (page == null) {
      state = index == 0 ? const PhotoGridState(phase: PhotoGridPhase.failed) : state.copyWith(moreFailed: true);
      return true;
    }
    // Ảnh mới chen vào giữa hai lần đọc làm trang sau lặp ảnh cuối trang trước.
    final known = {for (final photo in state.photos) photo.id};
    state = PhotoGridState(
      phase: PhotoGridPhase.ready,
      isLimited: access == PhotoAccess.limited,
      total: page.total,
      photos: [...state.photos, ...page.photos.where((photo) => known.add(photo.id))],
      nextPage: index + 1,
      photoUnusable: state.photoUnusable,
    );
    return true;
  }

  bool _isDropped(int turn) => !ref.mounted || turn != _turn;
}
