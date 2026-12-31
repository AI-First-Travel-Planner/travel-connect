import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_icons.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/location/location_service.dart';
import '../../../../core/map/app_map.dart';
import '../../../../core/map/location_dot.dart';
import '../../../../core/theme/app_spacing.dart' show AppShadows;

/// Chiều cao bản đồ nhỏ, khung chờ cũng vậy để danh sách bên dưới không nhảy.
const double checkinMapHeight = 144;

/// Khung bo góc của bản đồ nhỏ và khung chờ.
class CheckinMapFrame extends StatelessWidget {
  const CheckinMapFrame({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(AppSize.layoutGutter, AppSpace.s2, AppSize.layoutGutter, 0),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: SizedBox(
        height: checkinMapHeight,
        child: ColoredBox(color: AppColors.surfaceVariant, child: child),
      ),
    ),
  );
}

/// Bản đồ nhỏ quanh chỗ máy đang đứng (RD-50 bước 2, TASK-225). Chấm luôn ở giữa nên app vẽ đè, bản đồ chỉ dời tâm.
///
/// Mỗi lần dựng là tải ô bản đồ, tính vào hạn mức (ADR-E05 S28): chỉ dựng khi màn đang hiện trước mặt, và giữ nguyên khi
/// cuộn khỏi khung nhìn.
class CheckinHereMap extends StatefulWidget {
  const CheckinHereMap({
    super.key,
    required this.point,
    required this.isApproximate,
    required this.isSettled,
    required this.isRefreshing,
    required this.onRefresh,
  });

  final GeoPoint point;
  final bool isApproximate;

  /// `false` khi vừa đổi mức vị trí và chưa đọc xong: [point] còn là toạ độ cũ nên chưa dời.
  final bool isSettled;

  /// Người dùng đã bấm "Đọc lại vị trí" và đang đợi.
  final bool isRefreshing;
  final VoidCallback onRefresh;

  @override
  State<CheckinHereMap> createState() => _CheckinHereMapState();
}

typedef _Camera = ({double lat, double lng, double zoom});

class _CheckinHereMapState extends State<CheckinHereMap> with AutomaticKeepAliveClientMixin {
  AppMapController? _map;

  /// Camera đã yêu cầu lần gần nhất.
  _Camera? _camera;
  double? _ring;
  int _turn = 0;
  bool _isFront = false;
  bool _isStarted = false;

  /// Bản đồ đã ở đúng chỗ. Trước đó thì che, để không thấy cả nước hiện ra rồi mới phóng vào.
  bool _isPlaced = false;
  bool _hasFailed = false;
  Brightness? _brightness;

  @override
  bool get wantKeepAlive => true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _isFront = ModalRoute.of(context)?.isCurrent ?? true;
    _isStarted |= _isFront;
    final brightness = Theme.of(context).brightness;
    if (_brightness != null && _brightness != brightness) {
      // Đổi nền sáng, tối thì `AppMap` dựng lại rồi gọi `onReady` lần nữa.
      _map = null;
      _camera = null;
      _isPlaced = false;
    }
    _brightness = brightness;
    unawaited(_sync());
  }

  @override
  void didUpdateWidget(CheckinHereMap old) {
    super.didUpdateWidget(old);
    unawaited(_sync());
  }

  void _onReady(AppMapController map) {
    _map = map;
    _camera = null;
    setState(() {
      _isPlaced = false;
      _hasFailed = false;
    });
    unawaited(_sync());
  }

  /// Dời bản đồ tới toạ độ mới nhất. Đang ở bước sau thì để tới lúc quay lại.
  Future<void> _sync() async {
    final map = _map;
    if (map == null || !_isFront || !widget.isSettled) return;
    final point = widget.point;
    final view = accuracyView(
      lat: point.lat,
      accuracyMeters: point.accuracyMeters,
      isApproximate: widget.isApproximate,
    );
    final camera = (lat: point.lat, lng: point.lng, zoom: view.zoom);
    if (camera == _camera) {
      // Chỉ sai số đổi mà mức phóng giữ nguyên: vẽ lại vòng, không dời.
      if (_isPlaced) _ring = view.ring;
      return;
    }
    _camera = camera;
    final turn = ++_turn;
    // Bản đồ có thể đang nạp lại kiểu nên lần đầu lỗi thì gọi lại một lần.
    final isMoved = await _move(map, camera) || (turn == _turn && await _move(map, camera));
    if (!mounted || turn != _turn) return;
    setState(() {
      _isPlaced = isMoved;
      _hasFailed = !isMoved;
      _ring = view.ring;
    });
  }

  static Future<bool> _move(AppMapController map, _Camera camera) async {
    try {
      await map.moveTo(MapLatLng(camera.lat, camera.lng), camera.zoom);
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = context.l10n;
    return CheckinMapFrame(
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (_isStarted)
            AppMap(
              pins: const [],
              routes: const [],
              insets: MapInsets.zero,
              onPinTap: (_) {},
              onReady: _onReady,
              dark: Theme.of(context).brightness == Brightness.dark,
              interactive: false,
              semanticsLabel: l10n.checkinMapLabel,
            ),
          if (_hasFailed)
            ColoredBox(
              color: AppColors.surfaceVariant,
              child: Center(
                child: Text(l10n.mapLoadFailed, style: AppTypography.body.copyWith(color: AppColors.textSecondary)),
              ),
            )
          else if (_isPlaced)
            LocationDot(ring: _ring)
          else if (_map != null)
            ColoredBox(color: AppColors.surfaceVariant),
          Positioned(
            top: AppSpace.s1,
            right: AppSpace.s1,
            child: _RefreshButton(isBusy: widget.isRefreshing, onPressed: widget.onRefresh),
          ),
        ],
      ),
    );
  }
}

/// Nút tròn 40dp trên bản đồ, vùng chạm 48dp.
class _RefreshButton extends StatelessWidget {
  const _RefreshButton({required this.isBusy, required this.onPressed});

  final bool isBusy;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    button: true,
    enabled: !isBusy,
    label: context.l10n.checkinRereadLocation,
    value: isBusy ? context.l10n.stateLoading : null,
    onTap: isBusy ? null : onPressed,
    excludeSemantics: true,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: isBusy ? null : onPressed,
      child: SizedBox.square(
        dimension: AppSize.touchMin,
        child: Center(
          child: Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.surface, boxShadow: AppShadows.card),
            child: isBusy
                ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
                : Icon(AppIcons.crosshair, size: 22, color: AppColors.primary),
          ),
        ),
      ),
    ),
  );
}
