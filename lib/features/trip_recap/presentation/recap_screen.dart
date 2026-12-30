import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_icons.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/map/app_map.dart';
import '../../../core/result/failure.dart';
import '../../../core/shared/trip_list/domain/trip_manage.dart';
import '../../../core/widgets/app_mascot.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/async_state_view.dart';
import '../domain/film_timeline.dart';
import '../domain/recap_film.dart';
import '../state/recap_controller.dart';
import 'film_frame.dart';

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

/// RD-15 · Nhìn lại chuyến đi: phim ngắn trên bản đồ, La Cà đi qua các nơi của lịch đã lưu (TASK-043).
class RecapScreen extends ConsumerWidget {
  const RecapScreen({super.key, required this.trip});

  final TripSummary trip;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = recapControllerProvider(trip.id);
    ref.listen(provider, (_, next) {
      if (!next.isLoading && _isGone(next.error)) _closeGone(context);
    });
    final value = ref.watch(provider);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(context.l10n.recapTitle)),
      body: SafeArea(
        top: false,
        child: _isGone(value.error)
            ? const SizedBox.shrink()
            : AsyncStateView<RecapFilm>(
                value: value,
                isEmpty: (_) => false,
                onRetry: ref.read(provider.notifier).reload,
                data: (film) => film.isEmpty ? const _Empty() : _Player(film: film, trip: trip),
              ),
      ),
    );
  }

  static bool _isGone(Object? error) => error is ApiFailure && error.code == 'TRIP_NOT_FOUND';

  static void _closeGone(BuildContext context) {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final message = context.l10n.tripNotFound;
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
  const _Empty();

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
              l.recapEmptyBody,
              textAlign: TextAlign.center,
              style: AppTypography.body.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: AppSpace.s5),
            AppButton(
              label: l.recapOpenItinerary,
              variant: AppButtonVariant.tonal,
              onPressed: () => _openItinerary(context),
            ),
          ],
        ),
      ),
    );
  }
}

class _Player extends StatefulWidget {
  const _Player({required this.film, required this.trip});

  final RecapFilm film;
  final TripSummary trip;

  @override
  State<_Player> createState() => _PlayerState();
}

class _PlayerState extends State<_Player> with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final Ticker _ticker = createTicker(_onTick);
  late FilmTimeline _timeline = buildFilmTimeline(widget.film);

  /// Thời điểm trong phim, giây. Chỉ các phần nghe giá trị này dựng lại theo từng khung hình.
  final ValueNotifier<double> _time = ValueNotifier(0);

  /// Thời điểm phim lúc bấm phát; `Ticker` đếm lại từ 0 sau mỗi lần chạy.
  double _startedAt = 0;

  AppMapController? _map;

  /// Đã hết lượt tự phát: phim tự chạy một lần, hoặc người dùng đã tự bấm, kéo trước đó.
  bool _autoPlayDone = false;
  Brightness? _brightness;
  bool _movingCamera = false;
  (MapLatLng, double)? _wantedCamera;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _time.addListener(_syncCamera);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final brightness = Theme.of(context).brightness;
    if (_brightness != null && brightness != _brightness) {
      // `AppMap` dựng lại bản đồ với kiểu nền mới: lớp phim chờ tới khi bản đồ đó sẵn sàng.
      _map = null;
      _ticker.stop();
    }
    _brightness = brightness;
  }

  @override
  void didUpdateWidget(_Player old) {
    super.didUpdateWidget(old);
    if (old.film == widget.film) return;
    _ticker.stop();
    _timeline = buildFilmTimeline(widget.film);
    _time.value = 0;
    _syncCamera();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker.dispose();
    _time.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.hidden || state == AppLifecycleState.paused) _pause();
  }

  void _onTick(Duration elapsed) {
    final at = _startedAt + elapsed.inMicroseconds / Duration.microsecondsPerSecond;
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

  void _onMapReady(AppMapController controller) {
    setState(() => _map = controller);
    _syncCamera();
    if (!_autoPlayDone && !MediaQuery.disableAnimationsOf(context)) _play();
  }

  /// Đặt camera theo khung hiện tại. Lệnh trước chưa xong thì chỉ giữ vị trí mới nhất, không xếp hàng.
  Future<void> _syncCamera() async {
    final frame = _timeline.frameAt(_time.value);
    _wantedCamera = (frame.position, frame.zoom);
    if (_movingCamera) return;
    _movingCamera = true;
    try {
      while (_wantedCamera != null && _map != null && mounted) {
        final (center, zoom) = _wantedCamera!;
        _wantedCamera = null;
        await _map!.moveTo(center, zoom);
      }
    } on PlatformException {
      // Bản đồ vừa bị gỡ hoặc đang nạp lại kiểu: khung sau đặt lại camera.
    } finally {
      _movingCamera = false;
    }
  }

  String _cityOf(FilmFrame frame) {
    final id = frame.stop.day.destinationId;
    return widget.trip.destinations?.where((d) => d.destinationId == id).firstOrNull?.name ??
        widget.trip.title ??
        context.l10n.notDetermined;
  }

  @override
  Widget build(BuildContext context) {
    final textScale = (MediaQuery.textScalerOf(context).scale(16) / 16).clamp(1.0, 2.0);
    final ready = _map != null;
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
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ExcludeSemantics(
                    // Lúc lỗi thì giữ, để đọc và bấm được "Thử lại" của bản đồ.
                    excluding: ready,
                    child: LayoutBuilder(
                      builder: (context, constraints) => AppMap(
                        pins: const [],
                        routes: const [],
                        insets: MapInsets(
                          bottom: ready
                              ? math.max(0, constraints.maxHeight - _topRowHeight * textScale - _logoHeight)
                              : math.min(_cardRoom * textScale, constraints.maxHeight / 2),
                        ),
                        onPinTap: (_) {},
                        onReady: _onMapReady,
                        dark: Theme.of(context).brightness == Brightness.dark,
                        interactive: false,
                      ),
                    ),
                  ),
                  ValueListenableBuilder(
                    valueListenable: _time,
                    builder: (_, at, _) {
                      final frame = _timeline.frameAt(at);
                      return Stack(
                        fit: StackFit.expand,
                        children: [
                          if (ready) FilmLayer(timeline: _timeline, frame: frame, keepClear: _logoArea(textScale)),
                          FilmLabels(frame: frame, city: _cityOf(frame)),
                        ],
                      );
                    },
                  ),
                ],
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
        ],
      ),
    );
  }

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
