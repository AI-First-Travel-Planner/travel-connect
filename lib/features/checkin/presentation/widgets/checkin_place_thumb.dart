import 'package:flutter/material.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_icons.dart';
import '../../../../core/shared/destinations/presentation/destination_photo_loader.dart';
import '../../domain/checkin_repository.dart';

/// Ảnh vuông của nơi check-in (RD-50); chưa tải được hoặc không có ảnh thì icon loại nơi.
class CheckinPlaceThumb extends StatelessWidget {
  const CheckinPlaceThumb({super.key, required this.type, required this.loaded});

  static const frame = Size.square(56);

  final CheckinPlaceType type;
  final LoadedDestinationPhoto? loaded;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: SizedBox.fromSize(
        size: frame,
        child:
            loaded?.image ??
            ColoredBox(
              color: AppColors.primaryContainer,
              child: Icon(switch (type) {
                CheckinPlaceType.attraction => AppIcons.mapTrifold,
                CheckinPlaceType.dining => AppIcons.forkKnife,
                CheckinPlaceType.lodging => AppIcons.bed,
                CheckinPlaceType.other => AppIcons.mapPin,
              }, color: AppColors.primary),
            ),
      ),
    ),
  );
}
