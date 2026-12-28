import 'package:flutter/material.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/strings.dart';
import '../data/vietnam_outline.dart';
import 'widgets/visited_map.dart';

/// Bản đồ lớn (`SCREEN.map36`): kéo để xem, phóng to thu nhỏ, chạm ghim mở tấm
/// thành phố.
class BigMapScreen extends StatefulWidget {
  const BigMapScreen({super.key, required this.cities, this.onCity, this.title, this.focus});

  final List<VisitedCity> cities;
  final void Function(List<VisitedCity> cities)? onCity;
  final String? title;
  final List<VisitedCity>? focus;

  @override
  State<BigMapScreen> createState() => _BigMapScreenState();
}

class _BigMapScreenState extends State<BigMapScreen> {
  static const _minZoom = 2.1;
  static const _maxZoom = 10.0;
  double _zoom = _minZoom;
  double _x = 0;
  double _y = 0;

  @override
  void initState() {
    super.initState();
    final focus = widget.focus;
    final shown = focus ?? widget.cities;
    if (focus != null) _zoom = 4;
    if (shown.isEmpty) return;
    final x = shown.map((c) => mapX(c.lng)).reduce((a, b) => a + b) / shown.length;
    final y = shown.map((c) => mapY(c.lat)).reduce((a, b) => a + b) / shown.length;
    _x = mapWidth / 2 - x * _zoom;
    _y = mapHeight / 2 - y * _zoom;
  }

  void _zoomBy(double factor) {
    setState(() {
      final next = (_zoom * factor).clamp(_minZoom, _maxZoom);
      final ratio = next / _zoom;
      _x = mapWidth / 2 - (mapWidth / 2 - _x) * ratio;
      _y = mapHeight / 2 - (mapHeight / 2 - _y) * ratio;
      _zoom = next;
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
              child: GestureDetector(
                onPanUpdate: (d) => setState(() {
                  _x += d.delta.dx;
                  _y += d.delta.dy;
                }),
                child: VisitedMap(
                  cities: widget.cities,
                  zoom: _zoom,
                  offsetX: _x,
                  offsetY: _y,
                  showTags: true,
                  onCity: widget.onCity,
                ),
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
                        borderRadius: BorderRadius.circular(24),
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
                borderRadius: BorderRadius.circular(26),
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
