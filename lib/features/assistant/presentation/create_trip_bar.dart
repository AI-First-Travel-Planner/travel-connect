import 'package:flutter/material.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_icons.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/shared/assistant_proposal/domain/partial_trip.dart';
import '../../../core/theme/app_spacing.dart' show AppShadows;
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/place_image.dart';

/// Thanh Tạo chuyến trên ô nhập của cuộc hỏi chung (RD-28, TASK-211): nơi đến, số người đã có và lối sang RD-31.
class CreateTripBar extends StatelessWidget {
  const CreateTripBar({super.key, required this.trip, required this.onCreate});

  final PartialTrip trip;

  /// `null` khi đang gửi hoặc La Cà đang trả lời: nút mờ, vì thông tin sắp đổi.
  final VoidCallback? onCreate;

  @override
  Widget build(BuildContext context) => _BarContent(
    trip: trip,
    onCreate: onCreate,
    margin: const EdgeInsets.fromLTRB(AppSize.layoutGutter, AppSpace.s1, AppSize.layoutGutter, 0),
  );
}

class _BarContent extends StatelessWidget {
  const _BarContent({required this.trip, required this.onCreate, required this.margin});

  final PartialTrip trip;
  final VoidCallback? onCreate;
  final EdgeInsets margin;


  /// Từ cỡ chữ này nút xuống hàng riêng để tên nơi đến không bị ép.
  static const double _stackedFrom = 1.2;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final places = trip.destinations.map((d) => d.name).join(', ');
    final note = switch (trip) {
      PartialTrip(destinations: []) => l10n.assistantPickDestinationLater,
      PartialTrip(:final travelerCount?) => l10n.assistantTravelers(travelerCount),
      _ => null,
    };
    final stacked = MediaQuery.textScalerOf(context).scale(10) / 10 >= _stackedFrom;
    final button = Semantics(
      button: true,
      enabled: onCreate != null,
      label: places.isEmpty ? l10n.assistantCreateTrip : l10n.assistantCreateTripTo(places),
      onTap: onCreate,
      excludeSemantics: true,
      child: AppButton(label: l10n.assistantCreateTrip, block: stacked, onPressed: onCreate),
    );
    final summary = Row(
      children: [
        ExcludeSemantics(child: _Thumb(place: trip.destinations.firstOrNull?.name)),
        const SizedBox(width: AppSpace.s3),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                places.isEmpty ? l10n.assistantNoDestination : places,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.label.copyWith(color: AppColors.textPrimary),
              ),
              if (note != null) Text(note, style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
            ],
          ),
        ),
        if (!stacked) ...[const SizedBox(width: AppSpace.s3), button],
      ],
    );
    return Container(
      margin: margin,
      padding: const EdgeInsets.all(AppSpace.s2),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: AppShadows.card,
      ),
      child: stacked
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [summary, const SizedBox(height: AppSpace.s2), button],
            )
          : summary,
    );
  }
}

/// Khoảng trống cao đúng bằng thanh của [trip], đặt cuối vùng tin để cuộn được tin cuối ra khỏi thanh. Dựng lại chính
/// thanh đó ở dạng ẩn: chiều cao đúng ngay trong lần dàn trang này, kể cả khi đổi cỡ chữ.
class CreateTripBarSpace extends StatelessWidget {
  const CreateTripBarSpace({super.key, required this.trip});

  final PartialTrip trip;

  @override
  Widget build(BuildContext context) => Visibility(
    visible: false,
    maintainState: true,
    maintainAnimation: true,
    maintainSize: true,
    child: _BarContent(trip: trip, onCreate: null, margin: const EdgeInsets.only(top: AppSpace.s1)),
  );
}

/// Ảnh của đúng nơi đến; chưa có ảnh thì ghim, không mượn ảnh nơi khác.
class _Thumb extends StatelessWidget {
  const _Thumb({required this.place});

  final String? place;

  static const double _size = 48;

  @override
  Widget build(BuildContext context) {
    final photo = place == null ? null : PlaceImage.photoKeyOf(place!);
    if (photo != null) {
      return PlaceImage(
        name: photo,
        width: _size,
        height: _size,
        borderRadius: AppRadius.md,
      );
    }
    return Container(
      width: _size,
      height: _size,
      decoration: BoxDecoration(color: AppColors.primaryContainer, borderRadius: BorderRadius.circular(AppRadius.md)),
      child: Icon(AppIcons.mapPin, color: AppColors.primary),
    );
  }
}
