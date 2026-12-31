import 'dart:async';
import 'dart:collection';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result/result.dart';
import '../domain/recap_film.dart';
import 'recap_controller.dart';

/// Cả lượt tải ảnh trước khi xuất video không quá chừng này (TASK-223 §6 luật 5).
const filmPhotoWait = Duration(seconds: 15);

const _parallelPlaces = 4;

/// Tải ảnh vào bộ nhớ, `false` khi không tải được. Presentation đưa vào vì tầng này không dựng ảnh.
typedef FilmImageLoader = Future<bool> Function(RecapPhoto photo);

/// Ảnh dùng để dựng phim.
class FilmPhotos {
  const FilmPhotos({this.large = const {}, this.broken = const {}, this.videoReady});

  /// Ảnh lớn theo mã nơi, từ chi tiết nơi.
  final Map<String, RecapPhoto> large;

  /// Ảnh tải lỗi: coi như nơi không có ảnh đó.
  final Set<Uri> broken;

  /// `null` là phim trên màn. Khác `null` là video: chỉ gồm ảnh đã tải xong, và không có ảnh ngoài.
  final Set<Uri>? videoReady;

  /// Ảnh nhỏ trên thẻ nơi.
  RecapPhoto? thumbnail(RecapStop stop) => _usable(stop.coverPhoto);

  /// Ảnh của polaroid: ảnh lớn, chưa có thì ảnh nhỏ. `null` thì không có polaroid và nền không tối.
  RecapPhoto? polaroid(RecapStop stop) => _usable(large[stop.placeId]) ?? thumbnail(stop);

  RecapPhoto? _usable(RecapPhoto? photo) {
    if (photo == null || broken.contains(photo.url)) return null;
    final ready = videoReady;
    if (ready != null && (photo.isExternal || !ready.contains(photo.url))) return null;
    return photo;
  }
}

/// Ảnh của một lần mở RD-15. Màn nghe provider này suốt thời gian mở; rời màn là bỏ hết.
final filmPhotosProvider = NotifierProvider.autoDispose<FilmPhotosController, FilmPhotos>(FilmPhotosController.new);

class FilmPhotosController extends Notifier<FilmPhotos> {
  /// Mỗi mã nơi một lời gọi chi tiết, kể cả khi lỗi.
  final _requests = <String, Future<void>>{};
  late Completer<void> _gone;

  @override
  FilmPhotos build() {
    final gone = _gone = Completer<void>();
    ref.onDispose(gone.complete);
    return const FilmPhotos();
  }

  /// Tải ảnh lớn của nơi đang tới ([current]) và nơi kế trong [stops]. Gọi ở mỗi khung hình được: nơi đã gọi thì thôi.
  void loadAhead(List<RecapStop> stops, RecapStop current) {
    final at = stops.indexWhere((s) => s.activityId == current.activityId);
    if (at < 0) return;
    for (final stop in stops.skip(at).take(2)) {
      unawaited(_loadLarge(stop));
    }
  }

  /// Ảnh tải lỗi trên màn. Gọi được ngay trong lúc dựng widget vì trạng thái đổi sau đó.
  Future<void> markBroken(RecapPhoto photo) async {
    await Future<void>.value();
    if (!ref.mounted || state.broken.contains(photo.url)) return;
    state = FilmPhotos(large: state.large, broken: {...state.broken, photo.url});
  }

  /// Tải sẵn ảnh của mọi nơi trong [stops] trước khi dựng video, [_parallelPlaces] nơi cùng lúc, cả lượt không quá
  /// [filmPhotoWait]. Trả ảnh có được lúc dừng; `null` khi [cancelled] xong hoặc rời màn.
  Future<FilmPhotos?> prepareForVideo(
    Iterable<RecapStop> stops, {
    required FilmImageLoader loadImage,
    Future<void>? cancelled,
    List<Future<RecapPhoto?>> extras = const [],
  }) async {
    final places = <String, List<RecapStop>>{};
    for (final stop in stops) {
      places.putIfAbsent(stop.placeId ?? stop.activityId, () => []).add(stop);
    }
    final queue = Queue.of(places.values);
    final ready = <Uri>{};
    final done = Completer<bool>(); // `true`: bỏ lượt.
    void finish({bool abandoned = false}) {
      if (!done.isCompleted) done.complete(abandoned);
    }

    bool stopped() => done.isCompleted || !ref.mounted;

    Future<void> load(RecapPhoto? photo) async {
      // Ảnh ngoài không vào video nên không tải.
      if (stopped() || photo == null || photo.isExternal) return;
      try {
        if (await loadImage(photo) && !done.isCompleted) ready.add(photo.url);
      } catch (_) {
        // Coi như không tải được. Lỗi có thể chứa URL ảnh nên không ghi lại.
      }
    }

    Future<void> loadLarge(RecapStop stop) async {
      await _loadLarge(stop);
      if (!stopped()) await load(state.large[stop.placeId]);
    }

    /// Ảnh bìa, ảnh đại diện: chung lượt, chung hạn với ảnh nơi.
    Future<void> loadExtra(Future<RecapPhoto?> extra) async {
      try {
        await load(await extra);
      } catch (_) {
        // Không có danh mục ảnh thì bìa dùng nền màu.
      }
    }

    Future<void> worker() async {
      while (!stopped() && queue.isNotEmpty) {
        final visits = queue.removeFirst();
        // Cùng một nơi mà mỗi lần ghé có thể mang URL ký khác nhau: tải đủ từng URL.
        final thumbnails = {for (final s in visits) s.coverPhoto?.url: s.coverPhoto};
        await Future.wait([...thumbnails.values.map(load), loadLarge(visits.first)]);
      }
    }

    final timer = Timer(filmPhotoWait, finish);
    unawaited(cancelled?.then((_) => finish(abandoned: true)));
    unawaited(_gone.future.then((_) => finish(abandoned: true)));
    unawaited(
      Future.wait([
        ...extras.map(loadExtra),
        for (var i = 0; i < _parallelPlaces; i++) worker(),
      ]).then((_) => finish()),
    );
    final abandoned = await done.future;
    timer.cancel();
    if (abandoned || !ref.mounted) return null;
    return FilmPhotos(large: state.large, broken: state.broken, videoReady: ready);
  }

  /// Nơi không phải `catalog` thì không có chi tiết để gọi.
  Future<void> _loadLarge(RecapStop stop) {
    final id = stop.placeId;
    if (id == null || stop.origin != RecapPlaceOrigin.catalog) return Future.value();
    return _requests[id] ??= _fetch(id);
  }

  Future<void> _fetch(String placeId) async {
    final result = await ref.read(recapRepositoryProvider).placePhoto(placeId);
    // Lỗi thì giữ ảnh nhỏ, không báo.
    if (result case Ok(:final value?) when ref.mounted) {
      state = FilmPhotos(large: {...state.large, placeId: value}, broken: state.broken);
    }
  }
}
