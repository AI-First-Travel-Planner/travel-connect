import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../design_system/tokens/app_colors.dart';
import '../design_system/tokens/app_dimens.dart';
import '../design_system/tokens/app_typography.dart';
import '../l10n/l10n_context.dart';
import '../widgets/app_button.dart';
import 'map_probe.dart';
import 'map_types.dart';
import 'vietmap_app_map.dart';

export 'map_types.dart';

/// Điều khiển camera, trả về khi bản đồ sẵn sàng (`AppMap.onReady`).
abstract interface class AppMapController {
  /// Đưa mọi điểm vào vùng không bị che; một điểm thì canh giữa; danh sách rỗng thì không làm gì.
  Future<void> fitAll(List<MapLatLng> points, MapInsets insets);

  /// Điểm có nằm trong vùng không bị che không.
  Future<bool> isVisible(MapLatLng point, MapInsets insets);

  /// Lướt tới điểm; hệ thống bật giảm chuyển động thì nhảy thẳng.
  Future<void> ensureVisible(MapLatLng point, MapInsets insets);
}

/// Tham số một lần dựng bản đồ của nhà cung cấp. `AppMap` quyết định lúc nào dựng; bản dựng thật nằm ở
/// `vietmap_app_map.dart`, test thay bằng bản ghi lời gọi (`test/support/recording_app_map.dart`).
class AppMapPlatformArgs {
  const AppMapPlatformArgs({
    required this.mapKey,
    required this.pins,
    required this.routes,
    required this.insets,
    required this.onPinTap,
    required this.onStyleLoaded,
  });

  final String mapKey;
  final List<MapPin> pins;
  final List<MapRoute> routes;
  final MapInsets insets;
  final ValueChanged<String> onPinTap;

  /// Gọi khi kiểu bản đồ nạp xong và ghim, tuyến đã vẽ. Có thể gọi nhiều lần; `AppMap` chỉ nhận lần đầu.
  final void Function(AppMapController controller) onStyleLoaded;
}

typedef AppMapPlatformBuilder = Widget Function(
  BuildContext context,
  AppMapPlatformArgs args,
);

/// Khoá `public tile` của Vietmap, truyền bằng `--dart-define` (ADR-E05 S20). Không dùng khoá `default` của Backend.
final mapKeyProvider = Provider<String>(
  (ref) => const String.fromEnvironment('VIETMAP_TILE_KEY'),
);

final mapKeyProbeProvider = Provider<MapKeyProber>(
  (ref) => MapKeyProbe().check,
);

final appMapBuilderProvider = Provider<AppMapPlatformBuilder>(
  (ref) => buildVietmapMap,
);

/// Kết quả `ok` của kiểm khoá giữ trong cả phiên (ADR-E05 S23: tối đa hai yêu cầu mỗi phiên cho việc kiểm).
class MapKeySession {
  bool verified = false;
}

final mapKeySessionProvider = Provider<MapKeySession>((ref) => MapKeySession());

const _loadTimeout = Duration(seconds: 15);
const _probeTimeout = Duration(seconds: 10);

enum _Phase {
  probing,
  keyEmpty,
  keyRejected,
  unavailable,
  mounting,
  timedOut,
  ready,
}

/// Vùng bản đồ. Quy tắc nhà cung cấp, quyền, log, khoá nằm ở TASK-031; màn dùng widget này, không import SDK.
class AppMap extends ConsumerStatefulWidget {
  const AppMap({
    super.key,
    required this.pins,
    required this.routes,
    required this.insets,
    required this.onPinTap,
    required this.onReady,
    this.reloadCount = 0,
  });

  final List<MapPin> pins;
  final List<MapRoute> routes;
  final MapInsets insets;
  final ValueChanged<String> onPinTap;
  final ValueChanged<AppMapController> onReady;

  /// Màn tăng số này để yêu cầu nạp lại. Chỉ có tác dụng khi đang lỗi có thể thử lại.
  final int reloadCount;

  @override
  ConsumerState<AppMap> createState() => _AppMapState();
}

class _AppMapState extends ConsumerState<AppMap> {
  _Phase _phase = _Phase.probing;
  int _mountId = 0;
  int _generation = 0;
  bool _readyCalled = false;
  Timer? _loadTimer;

  @override
  void initState() {
    super.initState();
    final key = ref.read(mapKeyProvider);
    if (key.isEmpty) {
      _phase = _Phase.keyEmpty;
    } else if (ref.read(mapKeySessionProvider).verified) {
      _beginMount();
    } else {
      _runProbe(key);
    }
  }

  @override
  void didUpdateWidget(AppMap old) {
    super.didUpdateWidget(old);
    if (widget.reloadCount != old.reloadCount) _retry();
  }

  @override
  void dispose() {
    _loadTimer?.cancel();
    super.dispose();
  }

  bool get _canRetry =>
      _phase == _Phase.unavailable || _phase == _Phase.timedOut;

  void _retry() {
    if (!_canRetry) return;
    _loadTimer?.cancel();
    setState(() => _phase = _Phase.probing);
    _runProbe(ref.read(mapKeyProvider));
  }

  Future<void> _runProbe(String key) async {
    final generation = ++_generation;
    MapKeyStatus status;
    try {
      status = await ref.read(mapKeyProbeProvider)(key).timeout(_probeTimeout);
    } catch (_) {
      status = MapKeyStatus.unavailable;
    }
    if (!mounted || generation != _generation) return;
    switch (status) {
      case MapKeyStatus.ok:
        ref.read(mapKeySessionProvider).verified = true;
        setState(_beginMount);
      case MapKeyStatus.keyRejected:
        setState(() => _phase = _Phase.keyRejected);
      case MapKeyStatus.unavailable:
        setState(() => _phase = _Phase.unavailable);
    }
  }

  void _beginMount() {
    _phase = _Phase.mounting;
    _mountId++;
    _readyCalled = false;
    _loadTimer?.cancel();
    _loadTimer = Timer(_loadTimeout, () {
      if (mounted && _phase == _Phase.mounting) {
        setState(() => _phase = _Phase.timedOut);
      }
    });
  }

  void _onStyleLoaded(AppMapController controller) {
    if (!mounted) return;
    _loadTimer?.cancel();
    if (_phase == _Phase.mounting || _phase == _Phase.timedOut) {
      setState(() => _phase = _Phase.ready);
    }
    if (_readyCalled) {
      return;
    }
    _readyCalled = true;
    widget.onReady(controller);
  }

  @override
  Widget build(BuildContext context) {
    final hasSdk =
        _phase == _Phase.mounting ||
        _phase == _Phase.timedOut ||
        _phase == _Phase.ready;
    return Semantics(
      label: context.l10n.mapSemanticsLabel,
      container: true,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (hasSdk)
            KeyedSubtree(
              key: ValueKey(_mountId),
              child: ref.watch(appMapBuilderProvider)(
                context,
                AppMapPlatformArgs(
                  mapKey: ref.read(mapKeyProvider),
                  pins: widget.pins,
                  routes: widget.routes,
                  insets: widget.insets,
                  onPinTap: widget.onPinTap,
                  onStyleLoaded: _onStyleLoaded,
                ),
              ),
            ),
          if (_phase != _Phase.ready) _overlay(context),
        ],
      ),
    );
  }

  Widget _overlay(BuildContext context) {
    final loading = _phase == _Phase.probing || _phase == _Phase.mounting;
    if (loading) {
      return Semantics(
        label: context.l10n.stateLoading,
        child: ColoredBox(
          color: AppColors.surfaceVariant,
          child: const SizedBox.expand(),
        ),
      );
    }
    return ColoredBox(
      color: AppColors.surfaceVariant,
      child: Padding(
        padding: EdgeInsets.only(
          top: widget.insets.top,
          bottom: widget.insets.bottom,
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                context.l10n.mapLoadFailed,
                textAlign: TextAlign.center,
                style: AppTypography.body.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              if (_canRetry) ...[
                const SizedBox(height: AppSpace.s3),
                AppButton(
                  label: context.l10n.stateRetry,
                  variant: AppButtonVariant.tonal,
                  onPressed: _retry,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Ghim tròn đánh số. Là widget Flutter nên trình đọc màn hình đọc được từng ghim và test không cần SDK.
class MapPinMarker extends StatelessWidget {
  const MapPinMarker({super.key, required this.pin, required this.onPinTap});

  final MapPin pin;
  final ValueChanged<String> onPinTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.mapDay;
    final color = colors[pin.colorIndex % colors.length];
    final diameter = pin.selected ? 40.0 : 30.0;
    return Semantics(
      button: true,
      label: context.l10n.mapPinSemantics(pin.label, pin.title),
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onPinTap(pin.id),
        child: SizedBox(
          width: 48,
          height: 48,
          child: Center(
            child: Container(
              width: diameter,
              height: diameter,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.surface, width: 2),
              ),
              child: Text(
                pin.label,
                style: AppTypography.label.copyWith(
                  color: AppColors.onPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
