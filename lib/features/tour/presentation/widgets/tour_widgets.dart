import 'package:flutter/material.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_icons.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/format/money_format.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/models/models.dart';
import '../../../../core/result/failure.dart';
import '../../../../core/utils/format.dart' show long;
import '../../../../core/widgets/app_widgets.dart';
import '../../../../core/widgets/state_view.dart';

/// Giá trị giá của tour: thiếu thì "Giá: chưa xác định", 0 là "Miễn phí".
String tourPriceText(BuildContext context, int? priceVnd) => switch (priceVnd) {
  null => context.l10n.stayPriceUnknown,
  0 => context.l10n.placeDetailFree,
  final amount => formatVnd(amount),
};

String tourDurationText(BuildContext context, int? minutes) =>
    minutes == null ? context.l10n.tourDurationUnknown : long(minutes);

/// Điểm đến không có trong danh mục, từ khoá không hợp lệ: hiện câu của máy chủ (`tour-api.md` §2.1). Lỗi khác theo
/// `StateView`.
Widget tourFailure(BuildContext context, Object error, {required VoidCallback onRetry}) => switch (error) {
  ApiFailure(code: 'TRIP_DESTINATION_NOT_FOUND' || 'TOUR_QUERY_INVALID', :final displayMessage?) => StateView.empty(
    message: displayMessage,
    actionLabel: context.l10n.stateRetry,
    onAction: onRetry,
  ),
  _ => StateView.failure(error, onRetry: onRetry),
};

/// Ảnh tour; chưa có, đang tải hoặc tải lỗi thì là khung biểu tượng. Chỉ để nhìn, nơi dùng tự đặt nhãn đọc.
class TourPhoto extends StatelessWidget {
  const TourPhoto({super.key, required this.photo, required this.width, this.iconSize = 32});

  final DestinationPhoto? photo;

  /// Bề ngang trên màn, để giải mã ảnh vừa đủ.
  final double width;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final frame = ColoredBox(
      color: AppColors.primaryContainer,
      child: Center(
        child: Icon(AppIcons.ticket, size: iconSize, color: AppColors.primary),
      ),
    );
    return ExcludeSemantics(
      child: switch (photo) {
        null => frame,
        final photo => Image.network(
          photo.url.toString(),
          fit: BoxFit.cover,
          cacheWidth: (width * MediaQuery.devicePixelRatioOf(context)).round(),
          frameBuilder: (_, child, loaded, _) => loaded == null ? frame : child,
          // Bắt buộc có: thiếu thì lỗi tải ảnh, có chứa URL ký, rơi vào nhật ký gỡ lỗi.
          errorBuilder: (_, _, _) => frame,
        ),
      },
    );
  }
}

/// Tên nhà cung cấp, kèm nhãn "Dữ liệu mẫu" khi tour là dữ liệu mẫu (`tour-api.md` §3.1 `isSample`).
class TourProviderLine extends StatelessWidget {
  const TourProviderLine({super.key, required this.providerName, required this.isSample});

  final String? providerName;
  final bool isSample;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: AppSpace.s2,
    runSpacing: AppSpace.s1,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      Text(
        providerName ?? context.l10n.tourProviderUnknown,
        style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
      ),
      if (isSample) const TourSampleChip(),
    ],
  );
}

class TourSampleChip extends StatelessWidget {
  const TourSampleChip({super.key});

  @override
  Widget build(BuildContext context) => AppStatusChip(label: context.l10n.tourSample);
}
