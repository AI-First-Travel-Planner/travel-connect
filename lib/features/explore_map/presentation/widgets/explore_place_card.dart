import 'package:flutter/material.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_icons.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/shared/saved/state/saved_controller.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../domain/explore_place.dart';

const double _frameHeight = 88;

/// Biểu tượng theo loại nơi, dùng cho ghim và khung thẻ. Loại thiếu hoặc lạ thì biểu tượng chung.
IconData explorePlaceIcon(ExplorePlace place) => switch (place.kind) {
  ExplorePlaceKind.dining => switch (place.diningCategory) {
    'cafe' => AppIcons.coffee,
    'street_food' => AppIcons.bowlSteam,
    'seafood' => AppIcons.fishSimple,
    'dessert_drinks' => AppIcons.iceCream,
    'bar' => AppIcons.beerStein,
    _ => AppIcons.forkKnife,
  },
  ExplorePlaceKind.attraction => switch (place.category) {
    'beach' => AppIcons.umbrella,
    'temple_church' => AppIcons.church,
    'park_nature' => AppIcons.tree,
    'market_shopping' => AppIcons.shoppingBag,
    'entertainment' => AppIcons.maskHappy,
    _ => AppIcons.bank,
  },
};

/// Thẻ một nơi ở tấm dưới: ảnh bìa hoặc khung theo loại, tên, đánh giá, địa chỉ, dấu trang lưu. Tác giả, giấy phép của
/// ảnh hiện ở RD-06.
class ExplorePlaceCard extends StatelessWidget {
  const ExplorePlaceCard({
    super.key,
    required this.place,
    required this.onTap,
    required this.saved,
    required this.onToggleSave,
    this.showAddress = true,
  });

  final ExplorePlace place;
  final VoidCallback onTap;

  /// `null` là chưa biết trạng thái lưu (đang tải, lỗi): dấu trang khoá.
  final SavedPlaces? saved;
  final ValueChanged<ExplorePlace> onToggleSave;
  final bool showAddress;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isSaved = saved?.of(place.id) != null;
    final locked = saved?.isBusy(place.id) ?? true;
    // Dấu trang nằm ngoài vùng gộp nhãn của thẻ để trình đọc màn hình chạm được riêng (NFR-11).
    return Stack(
      children: [
        _card(context),
        Positioned(
          top: AppSpace.s1,
          right: AppSpace.s1,
          child: AppIconButton(
            icon: isSaved ? AppIcons.bookmarkSimpleFill : AppIcons.bookmarkSimple,
            label: isSaved ? l10n.savedRemoveSemantics(place.name) : l10n.placeSaveSemantics(place.name),
            selected: isSaved,
            filled: true,
            onPressed: locked ? null : () => onToggleSave(place),
          ),
        ),
      ],
    );
  }

  Widget _card(BuildContext context) => ExploreCard(
    image: _photo(context),
    title: place.name,
    onTap: onTap,
    details: [
      ExploreRating(rating: place.rating, count: place.ratingCount),
      if (showAddress)
        Text(
          place.address ?? context.l10n.exploreMapAddressUnknown,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
        ),
    ],
  );

  Widget _photo(BuildContext context) {
    final frame = ExploreCardFrame(icon: explorePlaceIcon(place));
    final url = place.photoUrl;
    if (url == null) return frame;
    return Image.network(
      url.toString(),
      fit: BoxFit.cover,
      excludeFromSemantics: true,
      frameBuilder: (_, child, loaded, _) => loaded == null ? frame : child,
      // Bắt buộc có: thiếu thì lỗi tải ảnh, có chứa URL ký, rơi vào nhật ký gỡ lỗi (TASK-138 §6.4).
      errorBuilder: (_, _, _) => frame,
    );
  }
}

/// Khung thay ảnh của thẻ: biểu tượng theo loại.
class ExploreCardFrame extends StatelessWidget {
  const ExploreCardFrame({super.key, required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: AppColors.surfaceVariant,
    child: Center(child: Icon(icon, size: 32, color: AppColors.textMuted)),
  );
}

/// Thẻ ảnh trong lưới của tấm dưới: ảnh, tên, rồi các dòng của từng lớp.
class ExploreCard extends StatelessWidget {
  const ExploreCard({super.key, required this.image, required this.title, required this.details, required this.onTap});

  /// Chiều cao ảnh; bề ngang theo cột của lưới.
  static const double imageHeight = _frameHeight;

  final Widget image;
  final String title;
  final List<Widget> details;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.md),
                child: SizedBox(height: imageHeight, width: double.infinity, child: image),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpace.s1, vertical: AppSpace.s2),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.label.copyWith(color: AppColors.textPrimary),
                    ),
                    const SizedBox(height: AppSpace.s1),
                    ...details,
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

}

/// Dòng sao của một thẻ. [rating] `null` thì ghi chưa xác định, không hiện 0 sao.
class ExploreRating extends StatelessWidget {
  const ExploreRating({super.key, required this.rating, required this.count});

  final double? rating;
  final int? count;

  @override
  Widget build(BuildContext context) {
    final style = AppTypography.bodySm.copyWith(color: AppColors.textSecondary);
    final rating = this.rating;
    if (rating == null) return Text(context.l10n.mapRatingUnknown, style: style);
    return Row(
      children: [
        ExcludeSemantics(child: Icon(AppIcons.starFill, size: 14, color: AppColors.warning)),
        const SizedBox(width: AppSpace.s1),
        Flexible(child: Text(_ratingText(rating, count), style: style)),
      ],
    );
  }

  /// '4.7 (4.699)' như RD-06; không có số lượt thì chỉ điểm.
  static String _ratingText(double rating, int? count) {
    final score = rating.toStringAsFixed(1);
    if (count == null) return score;
    final grouped = count.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => '.');
    return '$score ($grouped)';
  }
}
