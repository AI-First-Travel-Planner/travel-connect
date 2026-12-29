import 'package:flutter/material.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/strings.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../itinerary/presentation/rd56/rd56_data.dart';
import '../../../itinerary/presentation/rd56/rd56_painter.dart';

Future<Rd56Camera?> openRd42Pin(BuildContext context) =>
    Navigator.of(context).push<Rd56Camera>(
      MaterialPageRoute<Rd56Camera>(builder: (_) => const _PinMap()),
    );

class _PinMap extends StatefulWidget {
  const _PinMap();

  @override
  State<_PinMap> createState() => _PinMapState();
}

class _PinMapState extends State<_PinMap> {
  static const _base = Rd56MapBase.plain;
  Offset _center = _base.spinXY(980, 1110);
  Offset _anchor = Offset.zero;
  double _zoom = 1;
  double _start = 1;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: LayoutBuilder(builder: (context, bounds) {
        final mid = bounds.biggest.center(Offset.zero);
        final offset = mid - _center * _zoom;
        final camera = Rd56Camera(offset.dx, offset.dy, _zoom);
        return Stack(fit: StackFit.expand, children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onScaleStart: (d) {
              _start = _zoom;
              _anchor = _center + (d.localFocalPoint - mid) / _zoom;
            },
            onScaleUpdate: (d) => setState(() {
              _zoom = (_start * d.scale).clamp(0.45, 2.5).toDouble();
              _center = _anchor - (d.localFocalPoint - mid) / _zoom;
            }),
            child: CustomPaint(
              painter: Rd56Painter(base: _base, camera: camera,
                routes: const [], showSmallRoads: true, isSea: false),
              child: Rd56MapLabels(base: _base, camera: camera),
            ),
          ),
          IgnorePointer(child: Center(child: Transform.translate(
            offset: const Offset(0, -19),
            child: Icon(Icons.location_on, size: 44, color: AppColors.primary),
          ))),
          SafeArea(child: Column(children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(children: [
                Material(color: AppColors.surface, shape: const CircleBorder(),
                  child: const BackButton()),
                const SizedBox(width: 8),
                Expanded(child: Material(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.card),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Text(L10n.rd50MapPinTitle,
                      style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary)),
                  ),
                )),
              ]),
            ),
            const Spacer(),
            Material(
              color: AppColors.surface,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
                child: Column(children: [
                  Text(L10n.rd42PinHint, textAlign: TextAlign.center,
                    style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary)),
                  const SizedBox(height: 12),
                  AppButton(label: L10n.rd42PinHere, block: true,
                    onPressed: () => Navigator.of(context).pop(
                      Rd56Camera(-_center.dx * _zoom, -_center.dy * _zoom, _zoom))),
                ]),
              ),
            ),
          ])),
        ]);
      }),
    );
  }
}
