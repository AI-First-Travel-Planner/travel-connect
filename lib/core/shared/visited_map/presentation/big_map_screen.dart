import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../design_system/tokens/app_colors.dart';
import '../../../design_system/tokens/app_dimens.dart';
import '../../../design_system/tokens/app_typography.dart';
import '../../../l10n/strings.dart';
import '../data/vietnam_outline.dart';
import '../domain/visited_city.dart';
import 'visited_map.dart';

/// Bản đồ lớn (`SCREEN.map36`): kéo để xem, phóng to thu nhỏ, chạm ghim mở tấm
/// thành phố.
class BigMapScreen extends StatefulWidget {
  const BigMapScreen({super.key, required this.cities, this.title, this.onCity});

  final List<VisitedCity> cities;

  /// `null` thì ghi "Đã tới {n} thành phố" (bản đồ của mình).
  final String? title;
  final void Function(List<VisitedCity> cities)? onCity;

  @override
  State<BigMapScreen> createState() => _BigMapScreenState();
}

class _BigMapScreenState extends State<BigMapScreen> {
  static const _minZoom = 2.1;
  static const _maxZoom = 10.0;
  double _zoom = _minZoom;
  Size _view = Size.zero;

  /// Góc trên trái của khung bản đồ trên màn; `null` tới lần dựng đầu.
  Offset? _origin;

  /// Điểm trên màn ứng với một đơn vị khung, như [VisitedMap] tính.
  double _pixels(double zoom) => zoom * math.min(_view.width / mapWidth, _view.height / mapHeight);

  /// Kéo tới mép thì dừng; chiều nào bản đồ nhỏ hơn khung thì canh giữa (`fit36` của prototype).
  Offset _fit(Offset origin) {
    final z = _pixels(_zoom);
    double axis(double at, double view, double length) =>
        length <= view ? (view - length) / 2 : at.clamp(view - length, 0);
    return Offset(axis(origin.dx, _view.width, mapWidth * z), axis(origin.dy, _view.height, mapHeight * z));
  }

  /// Vị trí trung bình của các thành phố ở giữa màn (`to36`).
  Offset _centred() {
    var sum = Offset.zero;
    for (final city in widget.cities) {
      sum += Offset(mapX(city.lng), mapY(city.lat));
    }
    final mean = widget.cities.isEmpty ? const Offset(mapWidth / 2, mapHeight / 2) : sum / widget.cities.length.toDouble();
    return _view.center(Offset.zero) - mean * _pixels(_zoom);
  }

  /// Phóng quanh tâm màn (`zoom36`).
  void _zoomBy(double factor) {
    setState(() {
      final next = (_zoom * factor).clamp(_minZoom, _maxZoom);
      final centre = _view.center(Offset.zero);
      final origin = centre - (centre - _origin!) * (next / _zoom);
      _zoom = next;
      _origin = _fit(origin);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final size = constraints.biggest;
                  // Đổi cỡ khung (xoay máy) thì điểm đang ở giữa màn vẫn ở giữa.
                  if (_origin != null && size != _view) {
                    final at = (_view.center(Offset.zero) - _origin!) / _pixels(_zoom);
                    _view = size;
                    _origin = size.center(Offset.zero) - at * _pixels(_zoom);
                  }
                  _view = size;
                  // Lần đầu thì canh theo thành phố.
                  final origin = _origin = _fit(_origin ?? _centred());
                  return GestureDetector(
                    onPanUpdate: (d) => setState(() => _origin = _fit(_origin! + d.delta)),
                    child: VisitedMap(
                      cities: widget.cities,
                      zoom: _zoom,
                      origin: origin,
                      showTags: true,
                      onCity: widget.onCity,
                    ),
                  );
                },
              ),
            ),
            Positioned(
              left: 10,
              right: 16,
              top: 24,
              child: Row(
                children: [
                  Material(
                    color: AppColors.surface,
                    shape: const CircleBorder(),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => Navigator.of(context).pop(),
                      child: SizedBox(
                        width: 48,
                        height: 48,
                        child: Icon(Icons.arrow_back, color: AppColors.textPrimary),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      height: 48,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                      ),
                      child: Text(
                        widget.title ?? L10n.meBeenTo(widget.cities.length),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.bodyLg.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              right: 16,
              bottom: 32,
              child: Material(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _ZoomButton(
                      label: L10n.meZoomIn,
                      icon: Icons.add,
                      onTap: _zoom >= _maxZoom ? null : () => _zoomBy(1.7),
                    ),
                    Container(height: 1, width: 52, color: AppColors.border.withValues(alpha: 0.4)),
                    _ZoomButton(
                      label: L10n.meZoomOut,
                      icon: Icons.remove,
                      onTap: _zoom <= _minZoom ? null : () => _zoomBy(1 / 1.7),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ZoomButton extends StatelessWidget {
  const _ZoomButton({required this.label, required this.icon, required this.onTap});

  final String label;
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: label,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          width: 52,
          height: 52,
          child: Icon(icon, color: onTap == null ? AppColors.textMuted : AppColors.primary),
        ),
      ),
    );
  }
}
