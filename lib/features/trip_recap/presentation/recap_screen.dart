import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/account_display_name.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_icons.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/map/app_map.dart';
import '../../../core/models/models.dart';
import '../../../core/result/failure.dart';
import '../../../core/shared/destinations/state/destination_photos_provider.dart';
import '../../../core/shared/photos/photo_info_sheet.dart';
import '../../../core/shared/trip_list/domain/trip_manage.dart';
import '../../../core/widgets/app_mascot.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/async_state_view.dart';
import '../domain/film_summary.dart';
import '../domain/film_timeline.dart';
import '../domain/recap_film.dart';
import '../domain/video_export.dart';
import '../state/film_photos.dart';
import '../state/recap_controller.dart';
import '../state/video_export_controller.dart';
import 'film_cover.dart';
import 'film_frame.dart';
import 'film_options_sheet.dart';
import 'frame_renderer.dart';
import 'video_export_sheet.dart';

/// Chỗ chừa cho thẻ nơi khi bản đồ chưa lên, để câu báo và nút "Thử lại" không bị thẻ che.
const double _cardRoom = 232;

/// Logo Vietmap nằm ngay dưới hàng thẻ ngày và đồng hồ: chỗ duy nhất không bị thẻ nơi, La Cà hay chữ "Ngày {n}" che ở
/// mọi cỡ màn (ADR-E05 S24). SDK chỉ neo logo ở góc dưới nên phải tính lề từ dưới lên: hàng thẻ, rồi logo cao 21dp
/// và lề 12dp sẵn có.
const double _topRowHeight = 60;
const double _logoHeight = 21 + 12;

/// Logo 89×21dp cách mép trái 12dp, cộng khoảng thở 4dp mỗi phía.
Rect _logoArea(double textScale) => Rect.fromLTWH(12, _topRowHeight * textScale, 89, 21).inflate(4);

/// Tên nguồn chặng phải ghi công (ADR-E05 S8); contract không có field riêng.
const _osmName = 'openstreetmap';

const double _emptyMascot = 132;

/// Độ đục của bản đồ tối lúc chưa dùng: gần như không thấy nhưng SDK vẫn vẽ, để lên hình ngay khi trời bắt đầu tối.
const double _parked = 1 / 255;

/// RD-15 · Nhìn lại chuyến đi: phim ngắn trên bản đồ, La Cà đi qua các nơi của lịch đã lưu (TASK-043); chọn tốc độ,
/// ngày và xuất video (TASK-044).
class RecapScreen extends StatelessWidget {
  const RecapScreen({super.key, required this.trip});

  final TripSummary trip;

  @override
  Widget build(BuildContext context) => _RecapView(provider: recapControllerProvider(trip.id), trip: trip);
}

/// RD-15 mở từ chuyến được chia sẻ (RD-10, TASK-221): cùng phim, không có tuyến, không có "Xuất video", kể cả với bài của
/// mình.
class SharedRecapScreen extends StatelessWidget {
  const SharedRecapScreen({super.key, required this.sharedTripId});

  final String sharedTripId;

  @override
  Widget build(BuildContext context) => _RecapView(provider: sharedRecapControllerProvider(sharedTripId));
}

class _RecapView extends ConsumerStatefulWidget {
  const _RecapView({required this.provider, this.trip});

  final AsyncNotifierProvider<RecapController, RecapFilm> provider;

  /// `null` là chuyến được chia sẻ.
  final TripSummary? trip;

  @override
  ConsumerState<_RecapView> createState() => _RecapViewState();
}

class _RecapViewState extends ConsumerState<_RecapView> {
  /// Nút ở thanh trên mở tuỳ chọn của phim đang chạy trong thân màn.
  final _player = GlobalKey<_PlayerState>();

  @override
  Widget build(BuildContext context) {
    final trip = widget.trip;
    final l = context.l10n;
    final provider = widget.provider;
    ref.listen(provider, (_, next) {
      if (next.isLoading) return;
      if (_goneMessage(context, next.error) case final message?) _close(context, message);
    });
    final value = ref.watch(provider);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(l.recapTitle),
        actions: [
          if (value.value case final film? when !film.isEmpty)
            AppIconButton(
              icon: AppIcons.slidersHorizontal,
              label: l.recapOptions,
              onPressed: () => _player.currentState?.openOptions(),
            ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: _goneMessage(context, value.error) != null
            ? const SizedBox.shrink()
            : AsyncStateView<RecapFilm>(
                value: value,
                isEmpty: (_) => false,
                onRetry: ref.read(provider.notifier).reload,
                data: (film) => film.isEmpty ? _Empty(shared: trip == null) : _Player(key: _player, film: film, trip: trip),
              ),
      ),
    );
  }

  /// Câu báo khi chuyến không còn; `null` là lỗi khác hoặc không lỗi.
  static String? _goneMessage(BuildContext context, Object? error) => switch (error) {
    ApiFailure(code: 'TRIP_NOT_FOUND') => context.l10n.tripNotFound,
    ApiFailure(code: 'COMMUNITY_SHARED_TRIP_NOT_FOUND', :final messageVi) => messageVi ?? context.l10n.sharedTripGone,
    _ => null,
  };

  static void _close(BuildContext context, String message) {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    // Sau khung hình: listener có thể chạy giữa lúc dựng cây.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      navigator.maybePop();
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    });
  }
}

/// RD-15i: không nơi nào có vị trí, hoặc chưa có lịch trình.
class _Empty extends StatelessWidget {
  const _Empty({required this.shared});

  /// Lịch của người khác: chỉ báo, không mời thêm địa điểm.
  final bool shared;

  void _openItinerary(BuildContext context) {
    final messenger = ScaffoldMessenger.of(context);
    final message = context.l10n.recapOpenItineraryHint;
    Navigator.of(context).pop();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpace.s5),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ExcludeSemantics(child: AppMascot(size: _emptyMascot, mood: MascotMood.think)),
            const SizedBox(height: AppSpace.s4),
            Text(
              l.recapEmptyTitle,
              textAlign: TextAlign.center,
              style: AppTypography.titleSm.copyWith(color: AppColors.textPrimary),
            ),
            const SizedBox(height: AppSpace.s2),
            Text(
              shared ? l.mapNoLocatable : l.recapEmptyBody,
              textAlign: TextAlign.center,
              style: AppTypography.body.copyWith(color: AppColors.textSecondary),
            ),
            if (!shared) ...[
              const SizedBox(height: AppSpace.s5),
              AppButton(
                label: l.recapOpenItinerary,
                variant: AppButtonVariant.tonal,
                onPressed: () => _openItinerary(context),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Player extends ConsumerStatefulWidget {
  const _Player({super.key, required this.film, required this.trip});

  final RecapFilm film;

  /// `null` là chuyến được chia sẻ.
  final TripSummary? trip;

  @override
  ConsumerState<_Player> createState() => _PlayerState();
}

class _PlayerState extends ConsumerState<_Player> with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final Ticker _ticker = createTicker(_onTick);
  late FilmTimeline _timeline = buildFilmTimeline(widget.film);

  /// Các nơi trong phạm vi đang xem.
  late List<RecapStop> _stops = [for (final s in _timeline.stops) s.stop];

  /// Ảnh nơi đã giải mã; rời màn là bỏ.
  late final FilmImages _images = FilmImages(ref.read(filmImageProvider), onError: _photoFailed);

  /// Tuỳ chọn phim (RD-15e). Rời màn là về mặc định.
  FilmSpeed _speed = FilmSpeed.normal;
  int? _dayNumber;

  /// Bản đồ riêng của lượt xuất video; chỉ có khi đang dựng.
  ({Size size, Completer<AppMapController> ready, Completer<AppMapController> darkReady})? _capture;

  /// Tên và ảnh đại diện của người xem, ảnh bìa đang dùng. Tên, ảnh đại diện chỉ có ở phim chuyến của mình.
  String? _name;
  RecapPhoto? _avatar;
  FilmCoverPhoto? _cover;

  /// Đã gắn bản đồ tối.
  bool _darkMounted = false;

  /// Thời điểm trong phim, giây. Chỉ các phần nghe giá trị này dựng lại theo từng khung hình.
  final ValueNotifier<double> _time = ValueNotifier(0);

  /// Thời điểm phim lúc bấm phát; `Ticker` đếm lại từ 0 sau mỗi lần chạy.
  double _startedAt = 0;

  /// Bản đồ của phim: kiểu sáng, và kiểu tối chồng lên khi phim có khung cần tới.
  AppMapController? _map;
  AppMapController? _darkMap;

  /// Cỡ khung phim: camera tính theo cỡ này để La Cà đứng đúng chỗ.
  Size _filmSize = Size.zero;

  /// Đã hết lượt tự phát: phim tự chạy một lần, hoặc người dùng đã tự bấm, kéo trước đó.
  bool _autoPlayDone = false;
  bool _movingCamera = false;
  MapCamera? _wantedCamera;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _time
      ..addListener(_syncCamera)
      ..addListener(_preload);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // Lượt đọc ảnh điểm đến trước đó lỗi thì đọc lại một lần cho bìa.
      dropFailedDestinationPhotos(ProviderScope.containerOf(context, listen: false));
      _preload();
    });
  }

  /// Tải ảnh của nơi đang tới và nơi kế. Gọi ở mỗi khung hình được: ảnh đã xin thì thôi.
  void _preload() {
    if (!mounted) return;
    final current = _timeline.frameAt(_time.value).stop.stop;
    ref.read(filmPhotosProvider.notifier).loadAhead(_stops, current);
    final photos = ref.read(filmPhotosProvider);
    for (final stop in _stops.skip(math.max(0, _stops.indexOf(current))).take(2)) {
      for (final photo in [photos.thumbnail(stop), photos.polaroid(stop)]) {
        if (photo != null) unawaited(_images.load(photo));
      }
    }
  }

  void _photoFailed(RecapPhoto photo) {
    if (mounted) unawaited(ref.read(filmPhotosProvider.notifier).markBroken(photo));
  }

  @override
  void didUpdateWidget(_Player old) {
    super.didUpdateWidget(old);
    if (old.film == widget.film) return;
    _dayNumber = null;
    _rebuildFilm();
  }

  void _rebuildFilm() {
    _ticker.stop();
    _timeline = buildFilmTimeline(widget.film, dayNumber: _dayNumber);
    _stops = [for (final s in _timeline.stops) s.stop];
    if (_timeline.darkMapAt > 0) {
      _darkMounted = false;
      _darkMap = null;
    }
    _time.value = 0;
    _syncCamera();
    // Thời điểm vẫn là 0 thì không ai được báo.
    WidgetsBinding.instance.addPostFrameCallback((_) => _preload());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker.dispose();
    _time.dispose();
    _images.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.hidden || state == AppLifecycleState.paused) _pause();
  }

  void _onTick(Duration elapsed) {
    final at = _startedAt + elapsed.inMicroseconds / Duration.microsecondsPerSecond * _speed.factor;
    if (at < _timeline.total) {
      _time.value = at;
      return;
    }
    _time.value = _timeline.total;
    _pause();
  }

  void _play() {
    _autoPlayDone = true;
    if (_ticker.isActive) return;
    if (_time.value >= _timeline.total) _time.value = 0;
    _startedAt = _time.value;
    setState(() {
      _ticker.start();
    });
  }

  void _pause() {
    if (_ticker.isActive) setState(_ticker.stop);
  }

  void _seek(double at) {
    _autoPlayDone = true;
    _pause();
    _time.value = at;
  }

  /// Mở tấm nào cũng dừng phim trước, và coi như người dùng đã tự điều khiển.
  void _hold() {
    _autoPlayDone = true;
    _pause();
  }

  Future<void> openOptions() async {
    _hold();
    final scope = await showFilmOptionsSheet(
      context,
      speed: _speed,
      onSpeed: (speed) => setState(() => _speed = speed),
      dayNumber: _dayNumber,
      days: [for (final d in widget.film.days) d.dayNumber],
    );
    if (scope == null || !mounted) return;
    setState(() {
      _dayNumber = scope.dayNumber;
      _rebuildFilm();
    });
  }

  Future<void> _export() async {
    _hold();
    final l = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final length = _mmss(_timeline.total / _speed.factor);
    final shape = await showVideoExportSheet(context, subtitle: '$length · ${filmScopeLabel(l, _dayNumber)}');
    if (shape == null || !mounted) return;

    final ready = Completer<AppMapController>();
    // Thẻ kết dùng bản đồ tối nên lượt nào cũng cần.
    final darkReady = Completer<AppMapController>();
    setState(() => _capture = (size: shape.mapSize, ready: ready, darkReady: darkReady));
    final spec = VideoSpec(shape: shape, speed: _speed, filmSeconds: _timeline.total);
    final stops = _stops;
    final photos = ref.read(filmPhotosProvider.notifier);
    final avatar = _avatar;
    final run = ref
        .read(videoExportControllerProvider.notifier)
        .make(
          spec: spec,
          fileName: videoFileName(_cityName(_timeline.stops.first)),
          frames: ref.read(videoFrameSourceProvider)((
            view: View.of(context),
            theme: Theme.of(context),
            timeline: _timeline,
            spec: spec,
            cityOf: _cityOf,
            map: ready.future,
            darkMap: darkReady.future,
            story: _story(l),
            photos: (cancelled) async {
              FilmCoverPhoto? cover;
              final ready = await photos.prepareForVideo(
                stops,
                loadImage: _images.load,
                cancelled: cancelled,
                extras: [
                  Future.value(avatar),
                  // Danh mục ảnh có thể còn đang tải: chờ trong cùng hạn với ảnh nơi.
                  ref.read(destinationPhotosProvider.future).then((all) {
                    final source = _coverSource(all);
                    return cover = source == null ? null : _coverPhoto(source.photo);
                  }),
                ],
              );
              return ready == null || !mounted ? null : _images.snapshot(ready, cover: cover, avatar: avatar);
            },
          )),
        );
    unawaited(showVideoProgressSheet(context, length: length));
    final outcome = await run;
    if (!mounted) return;
    setState(() => _capture = null);
    final message = switch (outcome) {
      VideoExportOutcome.made => null,
      VideoExportOutcome.cancelled => l.recapCancelled,
      VideoExportOutcome.failed => l.stateErrorMessage,
    };
    if (message == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _onMapReady(AppMapController controller) {
    setState(() => _map = controller);
    _syncCamera();
    if (!_autoPlayDone && !MediaQuery.disableAnimationsOf(context)) _play();
  }

  void _onDarkMapReady(AppMapController controller) {
    if (!mounted) return;
    setState(() => _darkMap = controller);
    _syncCamera();
  }

  void _resize(Size size) {
    if (size == _filmSize) return;
    _filmSize = size;
    // Đang trong lúc dựng khung hình: đặt camera sau.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _syncCamera();
    });
  }

  /// Đặt camera theo khung hiện tại cho cả hai bản đồ. Lệnh trước chưa xong thì chỉ giữ vị trí mới nhất, không xếp hàng.
  Future<void> _syncCamera() async {
    if (_filmSize.isEmpty) return;
    _wantedCamera = filmCamera(_timeline.frameAt(_time.value), _filmSize);
    if (_movingCamera) return;
    _movingCamera = true;
    try {
      while (_wantedCamera != null && _map != null && mounted) {
        final camera = _wantedCamera!;
        _wantedCamera = null;
        await Future.wait([_map!.moveTo(camera), ?_darkMap?.moveTo(camera)]);
      }
    } on PlatformException {
      // Bản đồ vừa bị gỡ hoặc đang nạp lại kiểu: khung sau đặt lại camera.
    } finally {
      _movingCamera = false;
    }
  }

  /// Tên thành phố của ngày, không có thì tên chuyến.
  String? _cityName(FilmStop stop) =>
      stop.day.cityName ??
      widget.trip?.destinations?.where((d) => d.destinationId == stop.day.destinationId).firstOrNull?.name ??
      widget.trip?.title;

  String _cityOf(FilmFrame frame) => _cityName(frame.stop) ?? context.l10n.notDetermined;

  /// Ảnh bìa: ảnh đầu của điểm đến đầu tiên. Chuyến được chia sẻ không có danh sách điểm đến nên lấy của ngày đầu.
  ({DestinationPhoto photo, String placeName})? _coverSource(List<Destination> all) {
    final places = [...?widget.trip?.destinations]..sort((a, b) => a.order.compareTo(b.order));
    final day = widget.film.days.firstOrNull;
    final id = places.firstOrNull?.destinationId ?? day?.destinationId;
    final name = places.firstOrNull?.name ?? day?.cityName;
    if (id == null && name == null) return null;
    final place = destinationWithPhotos(all, id: id, name: name ?? '');
    final photo = place?.photos.firstOrNull;
    return photo == null ? null : (photo: photo, placeName: place!.name);
  }

  static FilmCoverPhoto _coverPhoto(DestinationPhoto photo) => FilmCoverPhoto(
    url: photo.url,
    width: photo.width,
    height: photo.height,
    author: photo.author,
    license: photo.license,
  );

  static RecapPhoto? _avatarPhoto(String? url) {
    final uri = url == null ? null : Uri.tryParse(url);
    // 96px đủ cho vòng tròn 28dp ở mọi mật độ.
    return uri == null ? null : RecapPhoto(url: uri, width: 96, height: 96, author: '');
  }

  /// Chữ của bìa và thẻ kết. Bìa luôn theo cả chuyến, ba số theo phạm vi đang xem.
  FilmStory _story(AppLocalizations l) {
    final trip = widget.trip;
    final cities = {for (final d in widget.film.days) ?d.cityName};
    return FilmStory(
      title: trip != null
          ? filmTripTitle(trip)
          : cities.isEmpty
          ? null
          : cities.join(', '),
      dateLine: filmDateLine(
        trip?.startDate,
        trip?.endDate,
        trip?.calendarDays ?? widget.film.days.length,
        l.recapDays,
      ),
      totals: filmTotals(widget.film, dayNumber: _dayNumber, calendarDays: trip?.calendarDays),
      name: _name,
    );
  }

  @override
  Widget build(BuildContext context) {
    final textScale = (MediaQuery.textScalerOf(context).scale(16) / 16).clamp(1.0, 2.0);
    final ready = _map != null;
    // Giữ lượt xuất và tệp tạm để chia sẻ tới lúc rời màn.
    ref.listen(videoExportControllerProvider, (_, _) {});
    // Nghe suốt thời gian mở màn để ảnh không bị bỏ; ảnh lớn về thì tải điểm ảnh.
    ref.listen(filmPhotosProvider, (_, _) => _preload());
    final photos = ref.watch(filmPhotosProvider);
    // Phim của chuyến người khác không mang tên, ảnh của người đang xem (TASK-224 §11 A2).
    _name = widget.trip == null
        ? null
        : filmViewerName(
            username: ref.watch(accountUsernameProvider),
            displayName: ref.watch(accountDisplayNameProvider),
          );
    _avatar = _name == null ? null : _avatarPhoto(ref.watch(accountAvatarProvider)?.url);
    final source = _coverSource(ref.watch(destinationPhotosProvider).value ?? const []);
    _cover = source == null ? null : _coverPhoto(source.photo);
    // Mỗi URL chỉ tải một lần nên gọi ở mỗi lần dựng được.
    for (final photo in [?_cover, ?_avatar]) {
      unawaited(_images.load(photo));
    }
    final story = _story(context.l10n);
    final darkLayer = _darkLayer(textScale);
    final fromOsm = widget.film.days
        .expand((d) => d.moves)
        .any((m) => m.sourceName?.toLowerCase().contains(_osmName) ?? false);
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSize.layoutGutter, AppSpace.s2, AppSize.layoutGutter, AppSpace.s2),
      child: Column(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.lg),
              child: LayoutBuilder(
                builder: (context, frameBox) {
                  _resize(frameBox.biggest);
                  return Stack(
                    fit: StackFit.expand,
                    children: [
                      if (_capture case final capture?) ...[
                        _captureMap(capture.size, capture.ready, dark: false),
                        _captureMap(capture.size, capture.darkReady, dark: true),
                      ],
                      ExcludeSemantics(
                        key: const ValueKey('recap-map'),
                        // Lúc lỗi thì giữ, để đọc và bấm được "Thử lại" của bản đồ.
                        excluding: ready,
                        child: _filmMap(textScale, dark: false, onReady: _onMapReady),
                      ),
                      // Gắn sau khi bản đồ sáng lên để không dò khoá lần hai (ADR-E05 S23).
                      if (ready)
                        ValueListenableBuilder(
                          valueListenable: _time,
                          builder: (_, at, _) {
                            // Chỉ gắn khi phim sắp cần, rồi giữ: kéo lùi không phải dựng lại bản đồ.
                            _darkMounted = _darkMounted || at >= _timeline.darkMapAt;
                            return _darkMounted ? darkLayer : const SizedBox.shrink();
                          },
                        ),
                      ListenableBuilder(
                        listenable: Listenable.merge([_time, _images]),
                        builder: (context, _) {
                          final frame = _timeline.frameAt(_time.value);
                          final logo = ready ? _logoArea(textScale) : null;
                          final still = MediaQuery.disableAnimationsOf(context);
                          final pictures = FilmPictures(
                            photos: photos,
                            images: _images.images,
                            cover: _cover,
                            avatar: _avatar,
                          );
                          // Ảnh thuộc lớp phim: bản đồ chưa lên thì không che câu báo, nút "Thử lại".
                          final spot = ready ? filmSpot(_timeline, frame, pictures) : null;
                          return Stack(
                            fit: StackFit.expand,
                            children: [
                              if (ready)
                                FilmLayer(
                                  timeline: _timeline,
                                  frame: frame,
                                  keepClear: logo,
                                  still: still,
                                  dim: _darkMap == null ? frame.darkness : 0,
                                  spot: spot,
                                  avatar: switch (_name) {
                                    final name? => FilmAvatar(name: name, image: pictures.avatarImage),
                                    null => null,
                                  },
                                ),
                              FilmLabels(
                                // Bản đồ chưa lên thì chưa có bìa, thẻ kết.
                                story: ready ? story : null,
                                frame: frame,
                                city: _cityOf(frame),
                                keepClear: logo,
                                pictures: pictures,
                                spot: spot,
                                enter: still ? 1 : filmCardEnter(_timeline, frame),
                                still: still,
                              ),
                              if (ready && frame.coverOpacity > 0)
                                Opacity(
                                  key: const ValueKey('recap-cover'),
                                  opacity: frame.coverOpacity,
                                  child: FilmCover(
                                    story: story,
                                    elapsed: frame.elapsed,
                                    photo: pictures.coverImage,
                                    credit: switch (_cover) {
                                      final cover? => context.l10n.recapPhotoCredit(cover.credit),
                                      null => null,
                                    },
                                    avatar: pictures.avatarImage,
                                    still: still,
                                    settled: !_ticker.isActive && _time.value == 0,
                                    info: source == null
                                        ? null
                                        : PhotoInfoButton(
                                            photo: source.photo,
                                            placeName: source.placeName,
                                            onOpen: _hold,
                                          ),
                                  ),
                                ),
                            ],
                          );
                        },
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
          if (fromOsm)
            Padding(
              padding: const EdgeInsets.only(top: AppSpace.s1),
              child: Text(
                context.l10n.mapOsmCredit,
                style: AppTypography.captionSm.copyWith(color: AppColors.textSecondary),
              ),
            ),
          const SizedBox(height: AppSpace.s2),
          ValueListenableBuilder(valueListenable: _time, builder: (_, at, _) => _controls(at)),
          if (widget.trip != null) ...[
            const SizedBox(height: AppSpace.s1),
            // Video phải có bản đồ (AC-10).
            AppButton(
              label: context.l10n.recapExport,
              icon: AppIcons.filmSlate,
              block: true,
              onPressed: ready && _capture == null ? _export : null,
            ),
          ],
        ],
      ),
    );
  }

  /// Bản đồ nền của phim. Kiểu sáng, tối theo giờ trong phim, không theo giao diện của app.
  Widget _filmMap(double textScale, {required bool dark, required ValueChanged<AppMapController> onReady}) =>
      LayoutBuilder(
        builder: (context, constraints) => AppMap(
          pins: const [],
          routes: const [],
          insets: MapInsets(
            bottom: _map != null
                ? math.max(0, constraints.maxHeight - _topRowHeight * textScale - _logoHeight)
                : math.min(_cardRoom * textScale, constraints.maxHeight / 2),
          ),
          onPinTap: (_) {},
          onReady: onReady,
          dark: dark,
          quiet: true,
          interactive: false,
        ),
      );

  /// Bản đồ tối nằm trên bản đồ sáng, đậm dần theo độ tối của khung. Chưa sẵn sàng thì để gần như trong suốt.
  Widget _darkLayer(double textScale) => IgnorePointer(
    key: const ValueKey('recap-dark-layer'),
    child: ExcludeSemantics(
      child: ValueListenableBuilder(
        valueListenable: _time,
        builder: (_, at, map) => Opacity(
          opacity: _darkMap == null ? _parked : math.max(_parked, _timeline.frameAt(at).darkness),
          child: map,
        ),
        child: KeyedSubtree(
          key: const ValueKey('recap-dark-map'),
          child: _filmMap(textScale, dark: true, onReady: _onDarkMapReady),
        ),
      ),
    ),
  );

  /// Nằm dưới bản đồ của phim, người dùng không thấy và không chạm được. Lớn hơn khung phim nên phải tràn ra ngoài.
  Widget _captureMap(Size size, Completer<AppMapController> ready, {required bool dark}) => IgnorePointer(
    key: ValueKey(dark ? 'recap-capture-dark-map' : 'recap-capture-map'),
    child: ExcludeSemantics(
      child: OverflowBox(
        minWidth: size.width,
        maxWidth: size.width,
        minHeight: size.height,
        maxHeight: size.height,
        child: AppMap(
          pins: const [],
          routes: const [],
          insets: MapInsets.zero,
          onPinTap: (_) {},
          onReady: (controller) {
            if (!ready.isCompleted) ready.complete(controller);
          },
          dark: dark,
          quiet: true,
          interactive: false,
        ),
      ),
    ),
  );

  Widget _controls(double at) {
    final l = context.l10n;
    final total = _timeline.total;
    final playing = _ticker.isActive;
    final ended = !playing && at >= total;
    return Row(
      children: [
        AppIconButton(
          icon: playing
              ? AppIcons.pause
              : ended
              ? AppIcons.arrowCounterClockwise
              : AppIcons.play,
          label: playing
              ? l.recapPause
              : ended
              ? l.recapReplay
              : l.recapPlay,
          onPressed: playing ? _pause : _play,
        ),
        Expanded(
          child: MergeSemantics(
            child: Semantics(
              label: l.recapSeekLabel,
              child: Slider(value: at, max: total, onChanged: _seek, semanticFormatterCallback: _mmss),
            ),
          ),
        ),
        Text(
          '${_mmss(at)} / ${_mmss(total)}',
          style: AppTypography.caption.copyWith(
            color: AppColors.textSecondary,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

/// 65 giây thành "1:05".
String _mmss(double seconds) {
  final whole = seconds.floor();
  return '${whole ~/ 60}:${(whole % 60).toString().padLeft(2, '0')}';
}
