// Bìa và thẻ kết của phim (TASK-224). Cùng một widget cho phim trên màn và khung video, nên chỉ nhận ảnh đã giải mã
// và chữ đã tính xong. Màu cố định theo bảng sáng, không theo giao diện của app hay giờ trong phim.
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_overlay.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_mascot.dart';
import '../domain/film_summary.dart';
import '../domain/recap_film.dart';
import 'film_vehicle.dart';

/// Ảnh bìa phủ kín khung nên giải mã lớn hơn ảnh nơi.
class FilmCoverPhoto extends RecapPhoto {
  const FilmCoverPhoto({
    required super.url,
    required super.width,
    required super.height,
    required super.author,
    super.license,
  });

  static const int decodeSide = 1280;
}

/// Chữ của bìa và thẻ kết.
class FilmStory {
  const FilmStory({required this.dateLine, required this.totals, this.title, this.name});

  final String? title;
  final String dateLine;
  final FilmTotals totals;

  /// `null` thì ẩn hàng tên và ảnh đại diện.
  final String? name;
}

/// Tăng êm từ 0 tới 1 khi [x] đi từ [from] tới [to].
double _ramp(double x, double from, double to) {
  final t = ((x - from) / (to - from)).clamp(0.0, 1.0);
  return t * t * (3 - 2 * t);
}

const double _avatarSize = 28;

/// Ảnh đại diện tròn viền trắng; chưa có ảnh thì chữ cái đầu của tên.
class FilmAvatar extends StatelessWidget {
  const FilmAvatar({super.key, required this.name, this.image});

  final String name;
  final ui.Image? image;

  @override
  Widget build(BuildContext context) {
    final letters = name.replaceFirst('@', '').trim().characters;
    return ExcludeSemantics(
      child: Container(
        width: _avatarSize,
        height: _avatarSize,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(color: AppColorPalette.light.primary, shape: BoxShape.circle),
        foregroundDecoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppOverlay.photoWhite, width: 2),
        ),
        child: image != null
            ? RawImage(image: image, fit: BoxFit.cover)
            : Center(
                child: Text(
                  letters.isEmpty ? '' : letters.first.toUpperCase(),
                  textScaler: TextScaler.noScaling,
                  style: AppTypography.captionSm.copyWith(color: AppOverlay.photoWhite, fontWeight: FontWeight.w700),
                ),
              ),
      ),
    );
  }
}

/// La Cà trên xe máy ở bìa, mốc [_riderAnchor] nằm ngang trục bánh xe như La Cà trên bản đồ.
const Size _riderBox = Size(92, 104);
const Offset _riderAnchor = Offset(46, 92);

/// La Cà đi từ ngoài mép trái tới đây.
const double _riderStart = -60;
const double _riderStop = 86;

/// Khung thấp hơn mức này thì bìa không có La Cà, để chữ còn đọc được.
const double _minRiderHeight = 300;

const double _coverZoom = 0.05;

class FilmCover extends StatelessWidget {
  const FilmCover({
    super.key,
    required this.story,
    required this.elapsed,
    this.photo,
    this.credit,
    this.avatar,
    this.info,
    this.still = false,
    this.settled = false,
  });

  final FilmStory story;

  /// Giây kể từ đầu phim.
  final double elapsed;

  /// Ảnh điểm đến đã giải mã; `null` thì nền màu thương hiệu, không ghi công.
  final ui.Image? photo;

  /// Dòng ghi công của [photo].
  final String? credit;
  final ui.Image? avatar;

  /// Nút mở nguồn ảnh, chỉ có trên màn.
  final Widget? info;

  /// Máy bật giảm chuyển động.
  final bool still;

  /// Đang dừng ở đầu phim: hiện đủ, không diễn lại phần vào.
  final bool settled;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final white = AppOverlay.photoWhite;
    final ink = AppColorPalette.dark.background;
    final static = still || settled;
    final shown = static ? 1.0 : _ramp(elapsed, 0.1, 0.6);
    final rise = static ? 0.0 : 14 * (1 - _ramp(elapsed, 0.1, 0.7));
    final zoom = still ? 1.02 : 1.02 + _coverZoom * (elapsed / 3).clamp(0.0, 1.0);
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        final rider = size.height >= _minRiderHeight;
        // Mốc bánh xe cách đáy chừng 6,5% khung.
        final riderFoot = math.max(AppSpace.s5, size.height * 0.065);
        final textBottom = rider ? riderFoot + _riderAnchor.dy + AppSpace.s2 : AppSpace.s5;
        final come = static ? 1.0 : 1 - math.pow(1 - ((elapsed - 0.35) / 1.1).clamp(0.0, 1.0), 3).toDouble();
        final riderX = _riderStart + (_riderStop - _riderStart) * come;
        final bob = static ? 0.0 : math.sin(elapsed * 11) * 1.6;
        return ClipRect(
          child: Stack(
            fit: StackFit.expand,
            children: [
              ColoredBox(color: AppColorPalette.light.primary),
              if (photo != null)
                ExcludeSemantics(
                  child: Transform.scale(
                    scale: zoom,
                    child: RawImage(image: photo, fit: BoxFit.cover),
                  ),
                ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [ink.withValues(alpha: 0), ink.withValues(alpha: 0.72), ink.withValues(alpha: 0.9)],
                    stops: const [0.3, 0.68, 1],
                  ),
                ),
              ),
              Positioned(
                left: AppSpace.s5,
                right: AppSpace.s5,
                top: AppSpace.s2,
                bottom: textBottom,
                child: Align(
                  alignment: Alignment.bottomLeft,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.bottomLeft,
                    child: SizedBox(
                      width: math.max(0, size.width - 2 * AppSpace.s5),
                      child: Transform.translate(
                        offset: Offset(0, rise),
                        child: Opacity(
                          opacity: shown,
                          alwaysIncludeSemantics: true,
                          child: Semantics(
                            container: true,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l.recapTitle,
                                  style: AppTypography.captionSm.copyWith(color: white.withValues(alpha: 0.92)),
                                ),
                                if (story.title case final title?)
                                  Padding(
                                    padding: const EdgeInsets.only(top: AppSpace.s1, bottom: AppSpace.s2),
                                    child: Text(
                                      title,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTypography.headlineSm.copyWith(color: white),
                                    ),
                                  ),
                                Text(story.dateLine, style: AppTypography.bodySm.copyWith(color: white)),
                                if (story.name case final name?)
                                  Padding(
                                    padding: const EdgeInsets.only(top: AppSpace.s3),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        FilmAvatar(name: name, image: avatar),
                                        const SizedBox(width: AppSpace.s2),
                                        Flexible(
                                          child: Text(
                                            name,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: AppTypography.caption.copyWith(
                                              color: white,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              if (rider)
                Positioned(
                  left: riderX - _riderAnchor.dx,
                  top: size.height - riderFoot - _riderAnchor.dy + bob,
                  child: ExcludeSemantics(
                    child: SizedBox.fromSize(
                      size: _riderBox,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          const Positioned(left: 14, top: 0, child: AppMascot(size: 66, mood: MascotMood.happy)),
                          const Positioned(left: 4, top: 49, child: FilmVehicle(width: 86)),
                          if (story.name case final name?)
                            Positioned(
                              left: 0,
                              top: 8,
                              child: FilmAvatar(name: name, image: avatar),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              if (photo != null && credit != null)
                Positioned(
                  left: AppSpace.s3,
                  right: AppSpace.s3,
                  bottom: AppSpace.s2,
                  child: Align(
                    alignment: Alignment.centerRight,
                    // Thu chữ cho vừa bề ngang: ghi công không được cắt bớt.
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(credit!, style: AppTypography.micro.copyWith(color: white.withValues(alpha: 0.8))),
                    ),
                  ),
                ),
              if (photo != null && info != null) Positioned(top: AppSpace.s1, right: AppSpace.s1, child: info!),
            ],
          ),
        );
      },
    );
  }
}

/// Thẻ rộng không quá mức này.
const double _endCardWidth = 360;

/// Chiều cao tối thiểu ở cỡ chữ 100% để có thẻ đầy đủ, và thẻ gọn còn hàng ảnh đại diện.
const double _fullCardHeight = 270;
const double _namedCardHeight = 136;

/// Thẻ kết. Nơi gọi đặt trong vùng nửa dưới khung: thẻ không cao quá vùng đó nên không che ghim.
class FilmEndCard extends StatelessWidget {
  const FilmEndCard({super.key, required this.story, required this.elapsed, this.avatar, this.still = false});

  final FilmStory story;

  /// Giây kể từ đầu thẻ kết.
  final double elapsed;
  final ui.Image? avatar;

  /// Máy bật giảm chuyển động: không trượt.
  final bool still;

  @override
  Widget build(BuildContext context) {
    final show = _ramp(elapsed, 0.5, 1.1);
    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
        final full = constraints.maxHeight >= _fullCardHeight * scale;
        final named = full || constraints.maxHeight >= _namedCardHeight * scale;
        return Align(
          alignment: Alignment.bottomCenter,
          child: Transform.translate(
            offset: Offset(0, still ? 0 : (1 - show) * 60),
            child: Opacity(
              opacity: show,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.bottomCenter,
                child: SizedBox(
                  width: math.min(constraints.maxWidth, _endCardWidth),
                  child: _card(context, full: full, named: named),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _card(BuildContext context, {required bool full, required bool named}) {
    final l = context.l10n;
    final light = AppColorPalette.light;
    final name = named ? story.name : null;
    final secondary = AppTypography.captionSm.copyWith(color: light.textSecondary);
    final heading = Text(
      l.recapFarewell,
      style: (full ? AppTypography.titleSm : AppTypography.titleMd).copyWith(color: light.textPrimary),
    );
    final by = Text(
      l.recapMadeWith,
      textAlign: TextAlign.center,
      style: AppTypography.captionSm.copyWith(color: light.primary, fontWeight: FontWeight.w700),
    );
    final who = name == null
        ? null
        : Container(
            padding: const EdgeInsets.fromLTRB(AppSpace.s1, AppSpace.s1, AppSpace.s3, AppSpace.s1),
            decoration: BoxDecoration(
              color: light.surfaceVariant,
              borderRadius: BorderRadius.circular(AppMetrics.pill),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                FilmAvatar(name: name, image: avatar),
                const SizedBox(width: AppSpace.s2),
                Flexible(
                  child: Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.captionSm.copyWith(color: light.textPrimary, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          );
    Widget stat(String? value, String label) => Expanded(
      child: MergeSemantics(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value ?? l.notDetermined,
                style: (value == null
                        ? AppTypography.bodySm.copyWith(fontWeight: FontWeight.w700)
                        : full
                        ? AppTypography.titleXl
                        : AppTypography.money)
                    .copyWith(color: light.textPrimary),
              ),
            ),
            Text(label, textAlign: TextAlign.center, style: secondary),
          ],
        ),
      ),
    );
    final card = Container(
      padding: full
          ? const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s5, AppSpace.s4, AppSpace.s4)
          : const EdgeInsets.fromLTRB(AppSpace.s3, AppSpace.s2, AppSpace.s3, AppSpace.s2),
      decoration: BoxDecoration(
        color: light.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: [
          BoxShadow(color: AppOverlay.photoInk.withValues(alpha: 0.5), offset: const Offset(0, 10), blurRadius: 30),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Chừa chỗ cho La Cà ở góc trên phải.
          Padding(
            padding: EdgeInsets.only(right: full ? 70 : 0),
            child: heading,
          ),
          if (story.title case final title?)
            Text(title, maxLines: full ? 2 : 1, overflow: TextOverflow.ellipsis, style: secondary),
          SizedBox(height: full ? AppSpace.s4 : 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              stat('${story.totals.days}', l.recapStatDays),
              stat('${story.totals.places}', l.recapStatPlaces),
              stat(story.totals.kilometers, l.recapStatKm),
            ],
          ),
          SizedBox(height: full ? AppSpace.s3 : 6),
          if (full) ...[
            if (who != null) Align(alignment: Alignment.centerLeft, child: who),
            const SizedBox(height: AppSpace.s3),
            by,
          ] else if (who != null)
            // Thẻ thấp: tên và dòng cuối chung một hàng.
            Row(
              children: [
                Flexible(child: who),
                const SizedBox(width: AppSpace.s2),
                Expanded(child: by),
              ],
            )
          else
            by,
        ],
      ),
    );
    return Semantics(
      container: true,
      child: full
          ? Stack(
              clipBehavior: Clip.none,
              children: [
                card,
                const Positioned(
                  right: 14,
                  top: -62,
                  child: ExcludeSemantics(child: AppMascot(size: 82)),
                ),
              ],
            )
          : card,
    );
  }
}
