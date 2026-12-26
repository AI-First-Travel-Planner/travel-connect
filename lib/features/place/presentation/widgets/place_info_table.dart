import 'package:flutter/material.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_icons.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/format/date_time_format.dart';
import '../../../../core/format/money_format.dart';
import '../../../../core/l10n/gen/app_localizations.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../domain/place_detail.dart';

// Cách hiện số của RD-06 (TASK-114 §4, §6, §11 A8). Đơn vị đo viết thẳng như `lib/core/utils/format.dart`.

/// MASTER §8: "45 phút", "1 giờ", "1 giờ 35".
String formatVisitDuration(int minutes) {
  if (minutes < 60) return '$minutes phút';
  final rest = minutes % 60;
  return rest == 0 ? '${minutes ~/ 60} giờ' : '${minutes ~/ 60} giờ $rest';
}

/// "4.7 (4.699)" như export; không có số lượt thì chỉ điểm.
String formatRating(double rating, int? count) {
  final score = rating.toStringAsFixed(1);
  return count == null ? score : '$score (${_groupThousands(count)})';
}

/// "180 m" dưới 1.000 m; từ 1.000 m là km một chữ số thập phân, dấu phẩy, làm tròn nửa lên (§6.4).
/// Không dùng `km()` của `core/utils/format.dart` vì hàm đó dùng dấu chấm (TASK-052).
String formatDistance(int meters) {
  if (meters < 1000) return '$meters m';
  final tenths = (meters + 50) ~/ 100;
  return '${tenths ~/ 10},${tenths % 10} km';
}

/// Ngày cập nhật theo giờ Việt Nam, dạng `25/12/2026` (§6.5).
String formatUpdatedDate(DateTime utc) {
  final local = utc.toUtc().add(const Duration(hours: 7));
  String two(int n) => n.toString().padLeft(2, '0');
  return formatCalendarDate('${local.year.toString().padLeft(4, '0')}-${two(local.month)}-${two(local.day)}');
}

/// Nhãn loại ở đầu trang và trên thẻ (§6.3).
String placeKindLabel(AppLocalizations l10n, PlaceInfo place) => l10n.placeDetailKind(switch (place.kind) {
  PlaceKind.lodging => 'lodging',
  PlaceKind.dining => 'dining',
  PlaceKind.attraction => switch (place.category) {
    PlaceCategory.beach => 'beach',
    PlaceCategory.templeChurch => 'spiritual',
    PlaceCategory.parkNature => 'nature',
    PlaceCategory.marketShopping => 'shopping',
    PlaceCategory.entertainment => 'entertainment',
    PlaceCategory.museum || PlaceCategory.bridge || PlaceCategory.landmark || null => 'other',
  },
});

/// Biểu tượng theo loại cho khung ảnh (chưa có ảnh trong contract, BLOCKERS B-06).
IconData placeKindIcon(PlaceInfo place) => switch (place.kind) {
  PlaceKind.lodging => AppIcons.bed,
  PlaceKind.dining => AppIcons.forkKnife,
  PlaceKind.attraction => switch (place.category) {
    PlaceCategory.beach => AppIcons.umbrella,
    PlaceCategory.templeChurch => AppIcons.church,
    PlaceCategory.parkNature => AppIcons.tree,
    PlaceCategory.marketShopping => AppIcons.shoppingBag,
    PlaceCategory.entertainment => AppIcons.maskHappy,
    PlaceCategory.museum || PlaceCategory.bridge || PlaceCategory.landmark || null => AppIcons.bank,
  },
};

String _groupThousands(int n) {
  final digits = n.abs().toString();
  final buf = StringBuffer(n < 0 ? '-' : '');
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buf.write('.');
    buf.write(digits[i]);
  }
  return buf.toString();
}

/// Bảng thông tin theo loại nơi (FR-T114-3) và dòng "Chi phí là ước tính" ngay dưới.
class PlaceInfoTable extends StatelessWidget {
  const PlaceInfoTable({super.key, required this.place, required this.utcNow});

  final PlaceInfo place;
  final DateTime utcNow;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final rows = <Widget>[
      if (place.kind != PlaceKind.lodging) _hoursRow(l10n),
      if (place.kind == PlaceKind.attraction) _durationRow(l10n),
      if (place.kind == PlaceKind.dining)
        _InfoRow(
          icon: AppIcons.forkKnife,
          label: l10n.placeDetailDishes,
          value: switch (place.dishes) {
            final dishes? when dishes.isNotEmpty => dishes.join(', '),
            _ => l10n.notDetermined,
          },
        ),
      _InfoRow(icon: AppIcons.coins, label: _priceLabel(l10n), value: _price(l10n)),
    ];
    final updated = place.price.updatedAt ?? place.updatedAt;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ...rows,
        const SizedBox(height: AppSpace.s2),
        Text(
          updated == null ? l10n.placeDetailCostNoteNoDate : l10n.placeDetailCostNote(formatUpdatedDate(updated)),
          style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Widget _hoursRow(AppLocalizations l10n) => switch (place.openingHours.today(utcNow)) {
    TodayHoursUnknown() => _InfoRow(
      icon: AppIcons.clock,
      label: l10n.placeDetailOpeningHours,
      value: l10n.scheduleMissingHours,
      warn: true,
    ),
    TodayHoursClosed() => _InfoRow(
      icon: AppIcons.clock,
      label: l10n.placeDetailOpeningHours,
      value: l10n.placeDetailClosedToday,
      warn: true,
    ),
    TodayHoursOpen(:final periods) => _InfoRow(
      icon: AppIcons.clock,
      label: l10n.placeDetailOpeningHours,
      value: [for (final p in periods) '${p.open} – ${p.close}'].join(', '),
    ),
  };

  Widget _durationRow(AppLocalizations l10n) {
    final duration = place.visitDuration;
    final minutes = duration.minutes;
    if (minutes == null || !duration.isKnown) {
      return _InfoRow(
        icon: AppIcons.path,
        label: l10n.placeDetailVisitDuration,
        value: l10n.placeDetailNoDuration,
        warn: true,
      );
    }
    return _InfoRow(
      icon: AppIcons.path,
      label: l10n.placeDetailVisitDuration,
      value: formatVisitDuration(minutes),
      note: duration.isTypeEstimate ? l10n.placeDetailTypeEstimate : null,
    );
  }

  String _priceLabel(AppLocalizations l10n) => switch (place.kind) {
    PlaceKind.attraction => l10n.placeDetailTicket,
    PlaceKind.dining => l10n.placeDetailCostPerPerson,
    PlaceKind.lodging => l10n.placeDetailRoomPerNight,
  };

  /// Thiếu giá là "chưa xác định"; 0 chỉ thành "Miễn phí" khi nguồn xác nhận (§6.2).
  String _price(AppLocalizations l10n) {
    final amount = place.price.amountVnd;
    if (amount == null || !place.price.isKnown) return l10n.notDetermined;
    if (amount == 0) return l10n.placeDetailFree;
    return formatVnd(amount);
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.label, required this.value, this.note, this.warn = false});

  final IconData icon;
  final String label;
  final String value;
  final String? note;
  final bool warn;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpace.s2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExcludeSemantics(child: Icon(icon, size: 20, color: AppColors.textSecondary)),
          const SizedBox(width: AppSpace.s3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
                Text(
                  value,
                  style: AppTypography.bodyMd.copyWith(
                    color: warn ? AppColors.onWarningContainer : AppColors.textPrimary,
                  ),
                ),
                if (note != null) Text(note!, style: AppTypography.caption.copyWith(color: AppColors.textMuted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
