import 'package:flutter/material.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_icons.dart';
import '../../../core/design_system/tokens/app_overlay.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/models/models.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/format.dart';

/// Chặng từ dòng ngay trên. [estimated] là app ước tính từ toạ độ, hiện kèm dấu "~".
typedef TimelineLeg = ({int? meters, StopTravel? mode, bool estimated});

/// Một dòng của dòng thời gian RD-63: cột trái là chặng rồi giờ, bên phải là thẻ. Nơi tham quan, quán ăn và chỗ ở
/// dùng chung (journal 2026-12-29-rd-63-gop-quan-cho-o AC-8).
class TimelineRow extends StatelessWidget {
  const TimelineRow({super.key, required this.label, required this.child, this.note, this.leg, this.onLeg});

  /// Giờ, hoặc tên bữa, "Đêm" khi chưa có giờ.
  final String label;
  final String? note;

  /// `null` là dòng đầu ngày, không có chặng.
  final TimelineLeg? leg;

  /// Chạm phần chặng mở RD-58 (TASK-030); `null` thì phần chặng chỉ để xem.
  final VoidCallback? onLeg;
  final Widget child;

  static const _railWidth = 64.0;

  static IconData travelIcon(StopTravel mode) => switch (mode) {
        StopTravel.walking => AppIcons.travelWalking,
        StopTravel.motorbike => AppIcons.travelMotorbike,
        StopTravel.taxi => AppIcons.travelTaxi,
        StopTravel.car => AppIcons.travelCar,
        StopTravel.coach => AppIcons.travelCoach,
        StopTravel.train => AppIcons.travelTrain,
        StopTravel.ferry => AppIcons.travelFerry,
        StopTravel.plane => AppIcons.travelPlane,
      };

  static String travelLabel(StopTravel mode) => switch (mode) {
        StopTravel.walking => L10n.transportWalking,
        StopTravel.motorbike => L10n.transportMotorbike,
        StopTravel.taxi => L10n.transportTaxi,
        StopTravel.car => L10n.transportCar,
        StopTravel.coach => L10n.transportCoach,
        StopTravel.train => L10n.transportTrain,
        StopTravel.ferry => L10n.transportFerry,
        StopTravel.plane => L10n.transportPlane,
      };

  Widget _leg(BuildContext context, TimelineLeg leg, TextStyle muted) {
    final (:meters, :mode, :estimated) = leg;
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Thiếu quãng đường ghi "chưa xác định", không hiện 0 (AC-LT-24.4).
        Text(
          meters == null ? context.l10n.notDetermined : '${estimated ? '~' : ''}${km(meters)}',
          textAlign: TextAlign.center,
          style: muted,
        ),
        if (mode != null)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Icon(travelIcon(mode), size: 18, color: AppColors.primary, semanticLabel: travelLabel(mode)),
          ),
      ],
    );
    if (onLeg == null) return content;
    return Semantics(
      container: true,
      button: true,
      label: context.l10n.legOpen,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onLeg,
          borderRadius: BorderRadius.circular(AppRadius.sm),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: _railWidth, minHeight: AppSize.touchMin),
            child: Center(widthFactor: 1, heightFactor: 1, child: content),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final muted = AppTypography.captionSm.copyWith(color: AppColors.textSecondary);
    final row = Padding(
      padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s2, AppSpace.s4, AppSpace.s2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: _railWidth,
            // Che đường nối sau chữ cho dễ đọc.
            color: AppColors.background,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (leg case final leg?) _leg(context, leg, muted),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: AppTypography.body.copyWith(fontWeight: FontWeight.w700),
                ),
                if (note case final text?) Text(text, textAlign: TextAlign.center, style: muted),
              ],
            ),
          ),
          const SizedBox(width: AppSpace.s2),
          Expanded(child: child),
        ],
      ),
    );
    return Stack(
      children: [
        Positioned(
          left: AppSpace.s4 + _railWidth / 2,
          top: 0,
          bottom: 0,
          width: 1,
          child: ColoredBox(color: AppColors.border.withValues(alpha: 0.35)),
        ),
        row,
      ],
    );
  }
}

/// Địa chỉ gọn cho thẻ: bỏ tên nước và [coverCity] ở cuối vì ảnh bìa đã ghi. Thiếu thì ghi [dayCity], thành phố của
/// ngày đó: chuyến nhiều điểm đến thì khác [coverCity].
String cardAddress(String? address, {required String coverCity, required String dayCity}) {
  final parts = [
    for (final part in (address ?? '').split(','))
      if (part.trim() case final text when text.isNotEmpty) text,
  ];
  while (parts.isNotEmpty && {'việt nam', 'vietnam', coverCity.toLowerCase()}.contains(parts.last.toLowerCase())) {
    parts.removeLast();
  }
  return parts.isEmpty ? dayCity : parts.join(', ');
}

/// Thẻ của một nơi: ô biểu tượng theo loại; bên phải là tên, địa chỉ, giá thẳng một hàng.
class TimelineCard extends StatelessWidget {
  const TimelineCard({
    super.key,
    required this.icon,
    required this.name,
    required this.address,
    required this.onTap,
    this.addressMaxLines = 2,
    this.pinned = false,
    this.price,
    this.more,
    this.warnings = const [],
    this.trailing,
  });

  final IconData icon;
  final String name;

  /// Đã qua [cardAddress].
  final String address;

  /// `null` thì hiện đủ, không cắt.
  final int? addressMaxLines;

  /// `null` thì thẻ chỉ để xem.
  final VoidCallback? onTap;
  final bool pinned;

  /// `null` thì không có nhãn giá.
  final String? price;

  /// Lời mời xem thêm lựa chọn, ở cuối thẻ; chạm đâu trong thẻ cũng gọi [onTap].
  final String? more;
  final List<String> warnings;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.md),
      boxShadow: AppShadows.card,
    ),
    child: Material(
      color: AppOverlay.transparent,
      borderRadius: BorderRadius.circular(AppRadius.md),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.s3),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.primaryContainer,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Icon(icon, size: 22, color: AppColors.primary),
              ),
              const SizedBox(width: AppSpace.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(child: Text(name, style: AppTypography.titleMd)),
                        if (pinned) ...[
                          const SizedBox(width: AppSpace.s1),
                          Icon(Icons.push_pin, size: 16, color: AppColors.primary),
                        ],
                      ],
                    ),
                    Text(
                      address,
                      maxLines: addressMaxLines,
                      overflow: addressMaxLines == null ? null : TextOverflow.ellipsis,
                      style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                    ),
                    if (price case final text?)
                      Container(
                        margin: const EdgeInsets.only(top: AppSpace.s2),
                        padding: const EdgeInsets.symmetric(horizontal: AppSpace.s2, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceVariant,
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                        ),
                        child: Text(
                          text,
                          style: AppTypography.bodySm.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    if (more case final text?)
                      Padding(
                        padding: const EdgeInsets.only(top: AppSpace.s2),
                        child: Text(
                          text,
                          style: AppTypography.bodySm.copyWith(color: AppColors.primary, fontWeight: FontWeight.w600),
                        ),
                      ),
                    for (final w in warnings)
                      Padding(
                        padding: const EdgeInsets.only(top: AppSpace.s1),
                        child: Row(
                          children: [
                            Icon(Icons.warning_amber_rounded, size: 14, color: AppColors.warning),
                            const SizedBox(width: AppSpace.s1),
                            Expanded(
                              child: Text(
                                w,
                                style: AppTypography.captionSm.copyWith(
                                  color: AppColors.warning,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              ?trailing,
            ],
          ),
        ),
      ),
    ),
  );
}
