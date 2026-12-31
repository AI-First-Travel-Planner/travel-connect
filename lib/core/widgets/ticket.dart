import 'package:flutter/material.dart';

import '../design_system/tokens/app_colors.dart';
import '../design_system/tokens/app_dimens.dart';
import '../design_system/tokens/app_icons.dart';
import '../design_system/tokens/app_typography.dart';

/// Một thông tin ngắn trên vé: nhãn nhỏ ở trên, giá trị đậm ở dưới.
typedef TicketFact = ({String label, String value});

/// Dòng dưới tên: icon và chữ, vd nơi đến hoặc trạng thái lên lịch.
typedef TicketLine = ({IconData icon, String text, Color? color});

const double _stubWidth = 120;
const double _stubImage = 96;

/// Chữ trên vé phóng theo cỡ chữ hệ thống. Cỡ nhỏ có thể phóng nhiều hơn cỡ lớn nên lấy theo cỡ nhỏ nhất.
double _textFactor(BuildContext context) {
  final size = AppTypography.captionSm.fontSize!;
  return MediaQuery.textScalerOf(context).scale(size) / size;
}

/// Vé nằm ngang (xem khung): thông tin bên trái, đường xé, ảnh bên phải. Vé nào cũng cao bằng nhau, thiếu ảnh hay thiếu
/// dòng phụ vẫn giữ hình.
class TicketCard extends StatelessWidget {
  const TicketCard({
    super.key,
    required this.title,
    required this.image,
    this.line,
    this.facts = const [],
    this.action,
    this.onTap,
  });

  final String title;

  /// Phủ kín ô ảnh. `null` thì hiện icon nơi đến.
  final Widget? image;
  final TicketLine? line;
  final List<TicketFact> facts;

  /// Nút 48dp ở góc trên phần chữ, vd ba chấm.
  final Widget? action;
  final VoidCallback? onTap;

  static double heightOf(BuildContext context) => 36 + 92 * _textFactor(context);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: heightOf(context),
      child: _TicketSurface(
        shape: const TicketShape.vertical(fromRight: _stubWidth),
        onTap: onTap,
        overlay: action == null ? null : Positioned(top: 0, right: _stubWidth, child: MergeSemantics(child: action!)),
        child: Row(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(AppSpace.s4, 14, AppSpace.s3, AppSpace.s3),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.only(right: action == null ? 0 : AppSpace.s6 + AppSpace.s2),
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary),
                      ),
                    ),
                    if (line case final line?) _Line(line: line),
                    const Spacer(),
                    // Chữ to thì thu cả hàng cho vừa, không cắt số.
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Row(
                        spacing: AppSpace.s4,
                        children: [for (final fact in facts) _Fact(fact: fact)],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(
              width: _stubWidth,
              child: Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  child: SizedBox.square(dimension: _stubImage, child: _TicketImage(image: image)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Vé đứng (xem lưới, dải trượt ngang): ảnh ở trên, đường xé, tên và một dòng tóm tắt. [footer] nằm sát đáy nên nơi gọi
/// phải cho chiều cao: [heightOf] hoặc `IntrinsicHeight`.
class TicketTile extends StatelessWidget {
  const TicketTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.image,
    this.corner,
    this.footer,
    this.footerHasButton = false,
    this.onTap,
  });

  final String title;
  final String subtitle;
  final Widget? image;

  /// Icon hoặc nút đè lên góc phải của ảnh.
  final Widget? corner;
  final Widget? footer;

  /// Chân vé có nút riêng thì không gộp cả vé thành một nút cho trình đọc màn hình.
  final bool footerHasButton;
  final VoidCallback? onTap;

  static const double imageHeight = 136;

  /// Chiều cao cho mọi vé trong một lưới hoặc dải; [footer] là chiều cao chân vé khi chữ cỡ 100%.
  static double heightOf(BuildContext context, {double footer = 0}) =>
      imageHeight + AppSpace.s5 + (68 + footer) * _textFactor(context);

  @override
  Widget build(BuildContext context) {
    return _TicketSurface(
      shape: const TicketShape.horizontal(fromTop: imageHeight),
      onTap: onTap,
      overlay: corner == null ? null : Positioned(top: 0, right: 0, child: MergeSemantics(child: corner!)),
      hasButtons: footerHasButton,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: imageHeight, child: _TicketImage(image: image)),
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpace.s3, AppSpace.s3, AppSpace.s3, AppSpace.s2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.label.copyWith(fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                ),
                const SizedBox(height: AppSpace.s1),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          if (footer case final footer?) ...[
            const Spacer(),
            Padding(padding: const EdgeInsets.fromLTRB(AppSpace.s3, 0, AppSpace.s3, AppSpace.s3), child: footer),
          ],
        ],
      ),
    );
  }
}

/// Hai ô một hàng, cao bằng nhau. Trả về từng hàng để danh sách dài chỉ dựng hàng đang thấy.
List<Widget> ticketGridRows(BuildContext context, List<Widget> tiles) {
  final height = TicketTile.heightOf(context);
  return [
    for (var i = 0; i < tiles.length; i += 2)
      Padding(
        padding: const EdgeInsets.fromLTRB(AppSpace.s4, 0, AppSpace.s4, AppSpace.s3),
        child: SizedBox(
          height: height,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: tiles[i]),
              const SizedBox(width: AppSpace.s3),
              Expanded(child: i + 1 < tiles.length ? tiles[i + 1] : const SizedBox.shrink()),
            ],
          ),
        ),
      ),
  ];
}

class _TicketSurface extends StatelessWidget {
  const _TicketSurface({
    required this.shape,
    required this.child,
    this.onTap,
    this.overlay,
    this.hasButtons = false,
  });

  final TicketShape shape;
  final Widget child;
  final VoidCallback? onTap;

  /// Nút nằm trên vùng chạm của vé.
  final Positioned? overlay;

  /// Trong [child] có nút riêng: không gộp thành một nút cho trình đọc màn hình.
  final bool hasButtons;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      elevation: AppElevation.card,
      shadowColor: AppColors.textPrimary.withValues(alpha: 0.4),
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: CustomPaint(
        foregroundPainter: _TearLinePainter(shape, AppColors.border.withValues(alpha: 0.4)),
        child: Stack(
          fit: StackFit.passthrough,
          children: [
            if (hasButtons)
              InkWell(onTap: onTap, child: child)
            else
              MergeSemantics(
                child: Semantics(button: onTap != null, child: InkWell(onTap: onTap, child: child)),
              ),
            ?overlay,
          ],
        ),
      ),
    );
  }
}

class _TicketImage extends StatelessWidget {
  const _TicketImage({required this.image});

  final Widget? image;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: SizedBox.expand(child: image ?? const TicketNoImage()),
      );
}

/// Chỗ ảnh khi nơi đó chưa có ảnh.
class TicketNoImage extends StatelessWidget {
  const TicketNoImage({super.key});

  @override
  Widget build(BuildContext context) => ColoredBox(
        color: AppColors.surfaceVariant,
        child: Center(child: Icon(AppIcons.mapPin, size: 32, color: AppColors.primary)),
      );
}

class _Line extends StatelessWidget {
  const _Line({required this.line});

  final TicketLine line;

  @override
  Widget build(BuildContext context) {
    final style = AppTypography.caption.copyWith(color: line.color ?? AppColors.textSecondary);
    return Row(
      children: [
        Icon(line.icon, size: 14, color: line.color ?? AppColors.primary),
        const SizedBox(width: AppSpace.s1),
        Expanded(child: Text(line.text, maxLines: 1, overflow: TextOverflow.ellipsis, style: style)),
      ],
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.fact});

  final TicketFact fact;

  @override
  Widget build(BuildContext context) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(fact.label, style: AppTypography.captionSm.copyWith(color: AppColors.textSecondary)),
          Text(fact.value, style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary)),
        ],
      );
}

/// Thẻ bo góc, khoét hai nửa tròn ở hai đầu đường xé. Đường xé dọc cách mép phải [fromRight], hoặc ngang cách mép trên
/// [fromTop].
class TicketShape extends ShapeBorder {
  const TicketShape.vertical({required double this.fromRight}) : fromTop = null;
  const TicketShape.horizontal({required double this.fromTop}) : fromRight = null;

  final double? fromRight;
  final double? fromTop;

  static const double notchRadius = 9;

  /// Hai đầu đường xé.
  (Offset, Offset) tearLine(Rect rect) => switch (fromRight) {
        final inset? => (Offset(rect.right - inset, rect.top), Offset(rect.right - inset, rect.bottom)),
        null => (Offset(rect.left, rect.top + fromTop!), Offset(rect.right, rect.top + fromTop!)),
      };

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    final (a, b) = tearLine(rect);
    return Path.combine(
      PathOperation.difference,
      Path()..addRRect(RRect.fromRectAndRadius(rect, const Radius.circular(AppRadius.lg))),
      Path()
        ..addOval(Rect.fromCircle(center: a, radius: notchRadius))
        ..addOval(Rect.fromCircle(center: b, radius: notchRadius)),
    );
  }

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) => getOuterPath(rect);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {}

  @override
  ShapeBorder scale(double t) => this;

  @override
  bool operator ==(Object other) => other is TicketShape && other.fromRight == fromRight && other.fromTop == fromTop;

  @override
  int get hashCode => Object.hash(fromRight, fromTop);
}

class _TearLinePainter extends CustomPainter {
  const _TearLinePainter(this.shape, this.color);

  final TicketShape shape;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final (a, b) = shape.tearLine(Offset.zero & size);
    final length = (b - a).distance;
    final step = (b - a) / length;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2;
    for (var d = AppSpace.s4; d < length - AppSpace.s4; d += 10) {
      canvas.drawLine(a + step * d, a + step * (d + 6), paint);
    }
  }

  @override
  bool shouldRepaint(_TearLinePainter old) => old.color != color || old.shape != shape;
}
