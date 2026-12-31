import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../design_system/tokens/app_colors.dart';
import '../design_system/tokens/app_map_colors.dart';
import 'map_viewport.dart';

/// Mức phóng đường phố: khung 328dp rộng khoảng 270 m ở Việt Nam.
const double _streetZoom = 16.5;

/// Bán kính vòng sai số trên màn, dp. Nhỏ hơn thì không thấy quanh chấm, lớn hơn thì tràn khung bản đồ nhỏ.
const double _minRing = 24;
const double _maxRing = 58;

/// Quyền gần đúng mà máy không báo sai số: Android làm lệch cỡ này.
const double _approximateMeters = 2000;

/// Mức phóng để thấy trọn vòng sai số, và bán kính vòng đó (dp). [ring] là `null` khi máy không báo sai số.
({double zoom, double? ring}) accuracyView({
  required double lat,
  required double? accuracyMeters,
  required bool isApproximate,
}) {
  final meters = accuracyMeters ?? (isApproximate ? _approximateMeters : null);
  if (meters == null) return (zoom: _streetZoom, ring: null);
  final fit = math.log(MapViewport.metersPerDp(lat, 0) * _maxRing / meters) / math.ln2;
  final zoom = math.min(_streetZoom, fit);
  return (
    zoom: zoom,
    ring: accuracyMeters == null ? null : math.max(_minRing, meters / MapViewport.metersPerDp(lat, zoom)),
  );
}

/// Chấm ở chỗ máy đang đứng và vòng sai số quanh nó. App tự vẽ, không bật lớp vị trí của SDK bản đồ (ADR-E05 S26).
/// Không nhận chạm, không đọc riêng.
class LocationDot extends StatelessWidget {
  const LocationDot({super.key, this.ring});

  /// Bán kính vòng sai số, dp; `null` thì không vẽ vòng.
  final double? ring;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: ExcludeSemantics(
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (ring case final ring?) _circle(ring, AppColors.primary.withValues(alpha: 0.18)),
          _circle(10, AppMapColors.of(Theme.of(context).brightness).mapRing),
          _circle(7, AppColors.primary),
        ],
      ),
    ),
  );

  static Widget _circle(double radius, Color color) => Container(
    width: radius * 2,
    height: radius * 2,
    decoration: BoxDecoration(shape: BoxShape.circle, color: color),
  );
}
