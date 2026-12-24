import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_illustration.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/place_image.dart';

/// Tư thế La Cà ở màn chờ; tên trùng tệp `assets/mascot/la_ca_<tên>.png`.
enum PlanningPose { hi, bando, vali, think, happy, oops, sleep }

/// Ảnh nơi đến phủ phần trên màn chờ, có lớp tối ở mép trên và mép dưới. Không có [photo] thì nền xanh đêm.
class PlanningPhoto extends StatelessWidget {
  const PlanningPhoto({super.key, required this.photo, this.faded = false});

  /// Khoá ảnh trong `assets/photos`, `null` khi nơi đến chưa có ảnh.
  final String? photo;

  /// Nhạt màu khi lượt lỗi hoặc bị huỷ.
  final bool faded;

  static const _night = AppIllustration.shadow;

  /// Độ bão hoà 0,35 như prototype (`saturate(.35)`).
  static const _pale = <double>[
    0.4882, 0.4649, 0.0469, 0, 0, //
    0.1382, 0.8149, 0.0469, 0, 0, //
    0.1382, 0.4649, 0.3969, 0, 0, //
    0, 0, 0, 1, 0,
  ];

  /// Vùng có dòng phụ, tính từ mép dưới ảnh (gồm phần khuất sau góc bo tờ trắng). Tối đều ở đây để chữ trắng luôn đủ
  /// tương phản, kể cả khi ảnh co thấp.
  static const _textBand = 104.0;

  static LinearGradient _shade(double height) {
    final full = math.max(0.0, math.min(0.8, 1 - _textBand / height));
    final start = math.max(0.0, math.min(0.45, full - 0.25));
    return LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        _night.withValues(alpha: 0.5),
        _night.withValues(alpha: 0),
        _night.withValues(alpha: 0),
        _night.withValues(alpha: 0.8),
        _night.withValues(alpha: 0.8),
      ],
      stops: [0, math.min(0.26, start), start, full, 1],
    );
  }

  @override
  Widget build(BuildContext context) {
    final photo = this.photo;
    Widget picture = photo == null ? const ColoredBox(color: _night) : PlacePhoto(name: photo);
    if (faded) picture = ColorFiltered(colorFilter: const ColorFilter.matrix(_pale), child: picture);
    return ExcludeSemantics(
      child: Stack(
        fit: StackFit.expand,
        children: [
          picture,
          LayoutBuilder(builder: (_, box) => DecoratedBox(decoration: BoxDecoration(gradient: _shade(box.maxHeight)))),
        ],
      ),
    );
  }
}

/// Lớp trên ảnh: nút thu nhỏ, tên chuyến, số ngày và người, La Cà đứng trên mép tờ trắng.
class PlanningHero extends StatelessWidget {
  const PlanningHero({
    super.key,
    required this.title,
    required this.manyPlaces,
    required this.subtitle,
    required this.pose,
    required this.onMinimize,
  });

  final String title;
  final bool manyPlaces;

  /// "3 ngày, 2 người"; trống thì không hiện.
  final String subtitle;
  final PlanningPose pose;

  /// `null` thì không có nút thu nhỏ.
  final VoidCallback? onMinimize;

  static const _petWidth = 148.0;

  /// Khoảng trống dưới chân trong tệp ảnh La Cà, để chân chạm đúng mép tờ trắng.
  static const _petSink = 8.0;

  /// Chiều cao tối thiểu để nút thu nhỏ, tên và dòng phụ còn chỗ khi tờ trắng cao lên.
  static double minHeight(BuildContext context) =>
      MediaQuery.paddingOf(context).top + AppSpace.s2 + AppSize.touchMin + AppSpace.s2 + 120;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top + AppSpace.s2;
    return LayoutBuilder(
      builder: (context, box) {
        final petHeight = math.min(_petWidth * 233 / 204, math.max(0.0, box.maxHeight - top));
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: 20,
              right: 136,
              // Tên chuyến không chui xuống dưới nút thu nhỏ.
              top: top + AppSize.touchMin + AppSpace.s2,
              bottom: AppSpace.s4,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Flexible(
                    child: Transform.rotate(
                      angle: -3 * math.pi / 180,
                      alignment: Alignment.bottomLeft,
                      child: _PostcardName(title, many: manyPlaces),
                    ),
                  ),
                  if (subtitle.isNotEmpty) ...[
                    const SizedBox(height: AppSpace.s2),
                    Text(
                      subtitle,
                      style: AppTypography.body.copyWith(
                        color: AppIllustration.onPhoto,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Positioned(
              right: AppSpace.s1,
              bottom: -_petSink,
              width: _petWidth,
              height: petHeight,
              child: IgnorePointer(child: ExcludeSemantics(child: _Pet(pose))),
            ),
            if (onMinimize != null)
              Positioned(
                left: AppSpace.s3,
                top: top,
                child: IconButton(
                  tooltip: L10n.planningMinimize,
                  onPressed: onMinimize,
                  icon: const Icon(Icons.keyboard_arrow_down),
                  style: IconButton.styleFrom(
                    fixedSize: const Size.square(AppSize.touchMin),
                    backgroundColor: AppIllustration.shadow.withValues(alpha: 0.72),
                    foregroundColor: AppIllustration.onPhoto,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// La Cà nảy nhẹ khi đổi tư thế; tắt hiệu ứng thì đổi ngay.
class _Pet extends StatelessWidget {
  const _Pet(this.pose);

  final PlanningPose pose;

  @override
  Widget build(BuildContext context) {
    final image = Image.asset(
      'assets/mascot/la_ca_${pose.name}.png',
      fit: BoxFit.contain,
      alignment: Alignment.bottomCenter,
    );
    if (MediaQuery.disableAnimationsOf(context)) return image;
    return RepaintBoundary(
      child: TweenAnimationBuilder<double>(
        key: ValueKey(pose),
        tween: Tween(begin: 0.86, end: 1),
        duration: AppMotion.spring,
        curve: Curves.easeOutBack,
        builder: (_, scale, child) => Transform.scale(scale: scale, alignment: Alignment.bottomCenter, child: child),
        child: image,
      ),
    );
  }
}

/// Tên chuyến chữ vàng viền xanh đêm. Cỡ nhỏ dần theo độ dài, tối đa ba dòng, hết chỗ thì co tiếp.
class _PostcardName extends StatelessWidget {
  const _PostcardName(this.text, {required this.many});

  final String text;
  final bool many;

  static const _maxLines = 3;
  static const _minSize = 14.0;

  double get _baseSize {
    if (many) return 34;
    final length = text.characters.length;
    if (length <= 6) return 64;
    return length <= 11 ? 52 : 38;
  }

  TextPainter _layout(TextStyle style, double maxWidth, TextDirection direction) => TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: direction,
    maxLines: _maxLines,
    ellipsis: '…',
  )..layout(maxWidth: maxWidth);

  @override
  Widget build(BuildContext context) {
    final direction = Directionality.of(context);
    return LayoutBuilder(
      builder: (context, box) {
        var size = _baseSize;
        while (size > _minSize) {
          final painter = _layout(AppTypography.postcard(size), box.maxWidth, direction);
          // `minIntrinsicWidth` là bề rộng từ dài nhất: không để một từ bị bẻ đôi.
          final fits =
              !painter.didExceedMaxLines && painter.minIntrinsicWidth <= box.maxWidth && painter.height <= box.maxHeight;
          painter.dispose();
          if (fits) break;
          size = math.max(_minSize, size - 2);
        }
        final style = AppTypography.postcard(size);
        return CustomPaint(
          painter: _OutlinePainter(
            layout: () => _layout(
              style.copyWith(
                foreground: Paint()
                  ..style = PaintingStyle.stroke
                  ..strokeWidth = 10
                  ..strokeJoin = StrokeJoin.round
                  ..color = AppIllustration.shadow,
              ),
              box.maxWidth,
              direction,
            ),
            text: text,
            size: size,
            maxWidth: box.maxWidth,
          ),
          child: Text(
            text,
            maxLines: _maxLines,
            overflow: TextOverflow.ellipsis,
            // Tên đã lớn và co theo chỗ trống, nên không nhân thêm cỡ chữ hệ thống.
            textScaler: TextScaler.noScaling,
            style: style.copyWith(color: AppColors.ai),
          ),
        );
      },
    );
  }
}

/// Viền chữ vẽ dưới [Text], để cây widget chỉ có một chuỗi tên.
class _OutlinePainter extends CustomPainter {
  const _OutlinePainter({required this.layout, required this.text, required this.size, required this.maxWidth});

  final TextPainter Function() layout;
  final String text;
  final double size;
  final double maxWidth;

  @override
  void paint(Canvas canvas, Size _) {
    final painter = layout();
    painter.paint(canvas, Offset.zero);
    painter.dispose();
  }

  @override
  bool shouldRepaint(_OutlinePainter old) => old.text != text || old.size != size || old.maxWidth != maxWidth;
}
