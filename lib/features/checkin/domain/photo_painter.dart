import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_icons.dart';
import '../../../core/design_system/tokens/app_overlay.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import 'photo_look.dart';

/// Cạnh dài tối đa của ảnh gửi lên (`media-api.md` §1.3).
const _maxEdge = 2048.0;

/// Cỡ khung tính theo cạnh ngắn của ảnh: ảnh rộng 320 thì một đơn vị bằng 1 px. Nhờ vậy bản xem trước (ảnh nhỏ) và bản
/// tải (ảnh lớn) giống nhau.
double _unitOf(Size image) => image.shortestSide / 320;

/// Bề cao dải lỗ của "Cuộn phim", mỗi bên trên và dưới.
const _filmBand = 26.0;

/// Viền giấy của "Ảnh lấy liền": ba cạnh, và phần dưới để in chữ.
const _paperEdge = 10.0;
const _paperFoot = 54.0;

/// Cỡ bản vẽ khi giữ nguyên điểm ảnh của ảnh gốc. Cuộn phim nối thêm dải lỗ, khung khác vẽ đè lên ảnh.
Size _fullSize(Size image, PhotoFrame frame) => switch (frame) {
  PhotoFrame.film => Size(image.width, image.height + 2 * _filmBand * _unitOf(image)),
  PhotoFrame.none || PhotoFrame.instant || PhotoFrame.placeCard => image,
};

/// Cỡ ảnh sau khi có khung, cạnh dài không quá 2.048 px.
Size photoLookSize(Size image, PhotoFrame frame) {
  final full = _fullSize(image, frame);
  return full * min(1, _maxEdge / full.longestSide);
}

/// Vẽ [image] có bộ lọc và khung cho vừa [size], là cỡ theo tỉ lệ của [photoLookSize]. Bản xem trước và bản tải cùng gọi
/// hàm này (TASK-194 §6.2).
void paintPhotoLook(
  Canvas canvas,
  Size size, {
  required ui.Image image,
  required PhotoLook look,
  required PhotoCaption caption,
}) {
  final photo = Size(image.width.toDouble(), image.height.toDouble());
  final full = _fullSize(photo, look.frame);
  final unit = _unitOf(photo);
  final paint = Paint()..filterQuality = FilterQuality.medium;
  if (look.filter != PhotoFilter.original) paint.colorFilter = ColorFilter.matrix(photoColorMatrix(look.filter));
  void drawPhoto(Rect to) => canvas.drawImageRect(image, Offset.zero & photo, to, paint);

  canvas
    ..save()
    ..scale(size.width / full.width, size.height / full.height)
    ..clipRect(Offset.zero & full);
  switch (look.frame) {
    case PhotoFrame.none:
      drawPhoto(Offset.zero & photo);
    case PhotoFrame.film:
      canvas.drawRect(Offset.zero & full, Paint()..color = AppOverlay.photoInk);
      drawPhoto(Offset(0, _filmBand * unit) & photo);
      _paintFilmHoles(canvas, full, unit);
    case PhotoFrame.placeCard:
      drawPhoto(Offset.zero & photo);
      _paintPlaceCard(canvas, photo, caption);
    case PhotoFrame.instant:
      _paintBlurredBack(canvas, photo, unit, drawPhoto);
      final (:paper, :window) = _instantRects(photo);
      final sheet = RRect.fromRectAndRadius(paper, Radius.circular(AppRadius.sm * unit));
      canvas
        ..drawRRect(
          sheet.shift(Offset(0, 10 * unit)),
          Paint()
            ..color = AppOverlay.photoInk.withValues(alpha: 0.35)
            ..maskFilter = MaskFilter.blur(BlurStyle.normal, 13 * unit),
        )
        ..drawRRect(sheet, Paint()..color = AppOverlay.paper);
      drawPhoto(window);
      _paintCaption(canvas, layoutPhotoCaption(photo, PhotoFrame.instant, caption));
  }
  canvas.restore();
}

/// Nền của "Ảnh lấy liền": chính ảnh đó phóng ra ngoài mép, làm mờ và tối đi.
void _paintBlurredBack(Canvas canvas, Size photo, double unit, void Function(Rect to) drawPhoto) {
  final bounds = Offset.zero & photo;
  canvas
    ..drawRect(bounds, Paint()..color = AppOverlay.photoInk)
    ..saveLayer(
      bounds,
      Paint()
        ..imageFilter = ui.ImageFilter.blur(sigmaX: 14 * unit, sigmaY: 14 * unit, tileMode: TileMode.clamp)
        ..colorFilter = ColorFilter.matrix(_scaled(0.72)),
    );
  drawPhoto(bounds.inflate(24 * unit));
  canvas.restore();
}

/// Tờ giấy của "Ảnh lấy liền" ở giữa, và ô ảnh trong tờ giấy: giữ tỉ lệ ảnh, không cắt.
({Rect paper, Rect window}) _instantRects(Size photo) {
  final unit = _unitOf(photo);
  final room = Size(photo.width * 0.84 - 2 * _paperEdge * unit, photo.height * 0.84 - (_paperEdge + _paperFoot) * unit);
  final inner = applyBoxFit(BoxFit.contain, photo, room).destination;
  final paper = Rect.fromCenter(
    center: photo.center(Offset.zero),
    width: inner.width + 2 * _paperEdge * unit,
    height: inner.height + (_paperEdge + _paperFoot) * unit,
  );
  return (paper: paper, window: (paper.topLeft + Offset(_paperEdge, _paperEdge) * unit) & inner);
}

void _paintFilmHoles(Canvas canvas, Size full, double unit) {
  final paint = Paint()..color = AppOverlay.photoWhite;
  for (var x = 8 * unit; x < full.width; x += 26 * unit) {
    for (final y in [7 * unit, full.height - 19 * unit]) {
      canvas.drawRect(Rect.fromLTWH(x, y, 12 * unit, 12 * unit), paint);
    }
  }
}

/// Lề trong của "Thẻ địa điểm", và chỗ cho biểu tượng trước tên nơi.
const _cardMargin = 14.0;
const _cardPadding = EdgeInsets.symmetric(horizontal: 14, vertical: 10);
const _pinWidth = 26.0;

void _paintPlaceCard(Canvas canvas, Size photo, PhotoCaption caption) {
  final unit = _unitOf(photo);
  final layout = layoutPhotoCaption(photo, PhotoFrame.placeCard, caption);
  canvas.drawRRect(
    RRect.fromRectAndRadius(layout.box, Radius.circular(AppRadius.md * unit)),
    Paint()..color = AppOverlay.paper.withValues(alpha: 0.94),
  );
  const icon = AppIcons.mapPinFill;
  final pin = _textOf(
    String.fromCharCode(icon.codePoint),
    AppTypography.titleSm
        .apply(fontSizeFactor: unit)
        .copyWith(
          fontFamily: icon.fontFamily,
          package: icon.fontPackage,
          fontWeight: FontWeight.w400,
          height: 1,
          color: AppColorPalette.light.primary,
        ),
  )..layout();
  pin
    ..paint(canvas, layout.placeAt + Offset(-_pinWidth, 1) * unit)
    ..dispose();
  _paintCaption(canvas, layout);
}

/// Chữ đã xếp chỗ trong [box], tính theo điểm ảnh của ảnh. Nơi gọi `dispose` hai [TextPainter].
typedef PhotoCaptionLayout = ({Rect box, TextPainter place, Offset placeAt, TextPainter day, Offset dayAt});

/// Xếp tên nơi (tối đa hai dòng) và ngày vào chỗ in chữ của [frame] trên ảnh cỡ [photo].
PhotoCaptionLayout layoutPhotoCaption(Size photo, PhotoFrame frame, PhotoCaption caption) {
  final unit = _unitOf(photo);
  final isCard = frame == PhotoFrame.placeCard;
  final place = _textOf(
    caption.place ?? '',
    (isCard ? AppTypography.body : AppTypography.bodyMd)
        .apply(fontSizeFactor: unit)
        .copyWith(
          height: isCard ? 22 / 16 : 20 / 15,
          fontWeight: FontWeight.w700,
          color: AppColorPalette.light.textPrimary,
        ),
    maxLines: 2,
  );
  final day = _textOf(
    _dayText(caption.day),
    AppTypography.caption
        .apply(fontSizeFactor: unit)
        .copyWith(fontWeight: FontWeight.w500, color: AppColorPalette.light.textSecondary),
  )..layout();

  if (isCard) {
    final left = (_cardMargin + _cardPadding.left + _pinWidth) * unit;
    place.layout(maxWidth: photo.width - left - (_cardMargin + _cardPadding.right) * unit);
    final height = place.height + day.height + _cardPadding.vertical * unit;
    final box = Rect.fromLTRB(
      _cardMargin * unit,
      photo.height - _cardMargin * unit - height,
      photo.width - _cardMargin * unit,
      photo.height - _cardMargin * unit,
    );
    final placeAt = Offset(left, box.top + _cardPadding.top * unit);
    return (box: box, place: place, placeAt: placeAt, day: day, dayAt: placeAt + Offset(0, place.height));
  }

  final (:paper, :window) = _instantRects(photo);
  final box = Rect.fromLTRB(window.left, window.bottom, window.right, paper.bottom);
  final inner = box.deflate(6 * unit);
  place.layout(maxWidth: max(0, inner.width - day.width - 6 * unit));
  double top(TextPainter text) => box.center.dy - text.height / 2;
  return (
    box: box,
    place: place,
    placeAt: Offset(inner.left, top(place)),
    day: day,
    dayAt: Offset(inner.right - day.width, top(day)),
  );
}

void _paintCaption(Canvas canvas, PhotoCaptionLayout layout) {
  layout.place
    ..paint(canvas, layout.placeAt)
    ..dispose();
  layout.day
    ..paint(canvas, layout.dayAt)
    ..dispose();
}

/// Chữ là một phần của ảnh nên không theo cỡ chữ của máy.
TextPainter _textOf(String text, TextStyle style, {int maxLines = 1}) => TextPainter(
  text: TextSpan(text: text, style: style),
  textDirection: TextDirection.ltr,
  maxLines: maxLines,
  ellipsis: '…',
);

String _dayText(DateTime? day) =>
    day == null ? '' : '${'${day.day}'.padLeft(2, '0')}/${'${day.month}'.padLeft(2, '0')}/${day.year}';

/// Các phép màu của [filter] gộp thành một ma trận cho [ColorFilter.matrix].
List<double> photoColorMatrix(PhotoFilter filter) =>
    filter.steps.fold(_scaled(1), (before, step) => _then(before, _stepMatrix(step.$1, step.$2)));

/// Áp [before] rồi [after].
List<double> _then(List<double> before, List<double> after) => [
  for (var row = 0; row < 4; row++)
    for (var column = 0; column < 5; column++)
      [for (var i = 0; i < 4; i++) after[row * 5 + i] * before[i * 5 + column]].fold(
        column == 4 ? after[row * 5 + 4] : 0.0,
        (sum, value) => sum + value,
      ),
];

List<double> _scaled(double value, [double offset = 0]) => [
  ...[value, 0, 0, 0, offset],
  ...[0, value, 0, 0, offset],
  ...[0, 0, value, 0, offset],
  ...[0, 0, 0, 1, 0],
];

/// Hệ số theo W3C Filter Effects.
List<double> _stepMatrix(ColorStep step, double value) {
  // Trộn ảnh gốc với màu [r, g, b] tính theo độ sáng, [value] = 1 là đổi hẳn.
  List<double> blend(List<double> full) => [
    for (var i = 0; i < 20; i++) value * full[i] + (1 - value) * (i % 6 == 0 ? 1 : 0),
  ];
  const r = 0.213, g = 0.715, b = 0.072;
  switch (step) {
    case ColorStep.brightness:
      return _scaled(value);
    case ColorStep.contrast:
      return _scaled(value, 127.5 * (1 - value));
    case ColorStep.saturate:
      return [
        ...[r + (1 - r) * value, g * (1 - value), b * (1 - value), 0, 0],
        ...[r * (1 - value), g + (1 - g) * value, b * (1 - value), 0, 0],
        ...[r * (1 - value), g * (1 - value), b + (1 - b) * value, 0, 0],
        ...[0, 0, 0, 1, 0],
      ];
    case ColorStep.hueRotate:
      final c = cos(value * pi / 180), s = sin(value * pi / 180);
      return [
        ...[r + c * (1 - r) - s * r, g - c * g - s * g, b - c * b + s * (1 - b), 0, 0],
        ...[r - c * r + s * 0.143, g + c * (1 - g) + s * 0.140, b - c * b - s * 0.283, 0, 0],
        ...[r - c * r - s * (1 - r), g - c * g + s * g, b + c * (1 - b) + s * b, 0, 0],
        ...[0, 0, 0, 1, 0],
      ];
    case ColorStep.grayscale:
      const row = [0.2126, 0.7152, 0.0722, 0.0, 0.0];
      return blend(const [...row, ...row, ...row, 0, 0, 0, 1, 0]);
    case ColorStep.sepia:
      return blend(const [
        ...[0.393, 0.769, 0.189, 0, 0],
        ...[0.349, 0.686, 0.168, 0, 0],
        ...[0.272, 0.534, 0.131, 0, 0],
        ...[0, 0, 0, 1, 0],
      ]);
  }
}
