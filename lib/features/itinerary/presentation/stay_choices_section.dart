import 'package:flutter/material.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_icons.dart';
import '../../../core/design_system/tokens/app_overlay.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/shared/stay_choices/domain/stay_choices.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_widgets.dart';

/// Mục "Ăn uống trong ngày" và dòng "Đêm" dưới danh sách nơi của RD-63 (TASK-096). Chỉ xem.
class StayChoicesSection extends StatelessWidget {
  const StayChoicesSection({super.key, required this.dining, required this.lodging});

  /// Rỗng thì ẩn mục quán ăn.
  final List<StayChoice> dining;

  /// `null` thì không có dòng "Đêm"; rỗng thì ghi "chưa xác định".
  final List<StayChoice>? lodging;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (dining.isNotEmpty) _DiningCard(dining),
      if (lodging case final choices?) _NightRow(choices),
    ],
  );
}

class _DiningCard extends StatelessWidget {
  const _DiningCard(this.choices);

  final List<StayChoice> choices;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s5, AppSpace.s4, AppSpace.s2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(header: true, child: Text(l10n.stayDiningTitle, style: AppTypography.titleMd)),
          const SizedBox(height: AppSpace.s2),
          // Gộp cả thẻ để nút có tên: mỗi _ChoiceRow tự gộp thành một nút riêng.
          MergeSemantics(
            child: _Card(
              onTap: () => _showChoices(context, title: l10n.stayDiningSheet, icon: AppIcons.forkKnife, choices: choices),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final choice in choices.shown)
                    _ChoiceRow(icon: AppIcons.forkKnife, choice: choice),
                  if (choices.length > 1)
                    Padding(
                      // Thẳng hàng với tên quán, sau ô biểu tượng.
                      padding: const EdgeInsets.only(left: _iconBox + AppSpace.s3),
                      child: Text(
                        l10n.staySeeDining(choices.length),
                        style: AppTypography.bodySm.copyWith(color: AppColors.primary, fontWeight: FontWeight.w600),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NightRow extends StatelessWidget {
  const _NightRow(this.choices);

  final List<StayChoice> choices;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final choice = choices.shown.firstOrNull;
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4, vertical: AppSpace.s2),
        child: Row(
          children: [
            SizedBox(
              width: 64,
              child: Text(
                l10n.stayNight,
                textAlign: TextAlign.center,
                style: AppTypography.body.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(width: AppSpace.s2),
            Expanded(
              child: choice == null
                  ? _Card(
                      child: Text(
                        l10n.stayLodgingUnknown,
                        style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                      ),
                    )
                  : _Card(
                      onTap: () => _showChoices(
                        context,
                        title: l10n.stayLodgingSheet,
                        icon: AppIcons.bed,
                        choices: choices,
                        withDistance: true,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(choice.name, style: AppTypography.body.copyWith(fontWeight: FontWeight.w700)),
                          Text(
                            _price(l10n, choice),
                            style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Thẻ trắng như thẻ hoạt động của RD-63; có [onTap] thì có mũi tên và là một nút.
class _Card extends StatelessWidget {
  const _Card({required this.child, this.onTap});

  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final body = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppSize.touchMin),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4, vertical: AppSpace.s3),
        child: Row(
          children: [
            Expanded(child: child),
            if (onTap != null) ...[
              const SizedBox(width: AppSpace.s2),
              Icon(AppIcons.caretRight, size: 20, color: AppColors.textSecondary),
            ],
          ],
        ),
      ),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: AppShadows.card,
      ),
      child: onTap == null
          ? body
          : Material(
              color: AppOverlay.transparent,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              clipBehavior: Clip.antiAlias,
              child: Semantics(button: true, child: InkWell(onTap: onTap, child: body)),
            ),
    );
  }
}

const double _iconBox = 40;

/// `PlaceRow` của MASTER §4: biểu tượng theo loại nơi, tên, giá. Trong tấm có thêm đánh giá, khoảng cách.
class _ChoiceRow extends StatelessWidget {
  const _ChoiceRow({required this.icon, required this.choice, this.detailed = false, this.withDistance = false});

  final IconData icon;
  final StayChoice choice;
  final bool detailed;
  final bool withDistance;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final secondary = AppTypography.bodySm.copyWith(color: AppColors.textSecondary);
    final distance = choice.distanceMeters;
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpace.s1),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: _iconBox,
              height: _iconBox,
              decoration: BoxDecoration(
                color: AppColors.primaryContainer,
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Icon(icon, size: 20, color: AppColors.primary),
            ),
            const SizedBox(width: AppSpace.s3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(choice.name, style: AppTypography.body.copyWith(fontWeight: FontWeight.w700)),
                  Text(_price(l10n, choice), style: secondary),
                  if (detailed) _rating(l10n, secondary),
                  if (withDistance)
                    Text(distance == null ? l10n.stayDistanceUnknown : l10n.stayDistance(km(distance)), style: secondary),
                  if (choice.isUsedForCost)
                    Container(
                      margin: const EdgeInsets.symmetric(vertical: AppSpace.s1),
                      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s2, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.primaryContainer,
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                      ),
                      child: Text(
                        l10n.stayUsedForCost,
                        style: AppTypography.captionSm.copyWith(
                          color: AppColors.onPrimaryContainer,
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
    );
  }

  /// Cùng cách viết với tấm RD-18: "4.6 (1.284)".
  Widget _rating(AppLocalizations l10n, TextStyle style) {
    final rating = choice.rating;
    if (rating == null) return Text(l10n.stayRatingUnknown, style: style);
    final points = rating.toStringAsFixed(1);
    final count = choice.ratingCount;
    return Row(
      children: [
        Icon(AppIcons.starFill, size: 14, color: AppColors.warning, semanticLabel: l10n.stayRatingLabel),
        const SizedBox(width: AppSpace.s1),
        Flexible(child: Text(count == null ? points : '$points (${money(count).split(' ').first})', style: style)),
      ],
    );
  }
}

String _price(AppLocalizations l10n, StayChoice choice) => switch (choice.priceVnd) {
  null => l10n.stayPriceUnknown,
  0 => l10n.stayPriceFree,
  final amount => switch (choice.priceUnit) {
    StayPriceUnit.perPerson => l10n.stayPricePerPerson(money(amount)),
    StayPriceUnit.perRoomNight => l10n.stayPricePerRoomNight(money(amount)),
    StayPriceUnit.unknown => money(amount),
  },
};

/// Tấm RD-63p, RD-63q: mọi lựa chọn máy chủ trả, chỉ xem.
Future<void> _showChoices(
  BuildContext context, {
  required String title,
  required IconData icon,
  required List<StayChoice> choices,
  bool withDistance = false,
}) => showAppSheet<void>(
  context: context,
  child: Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s3, AppSpace.s1, AppSpace.s1),
        child: Row(
          children: [
            Expanded(child: Semantics(header: true, child: Text(title, style: AppTypography.titleMd))),
            IconButton(
              onPressed: () => Navigator.of(context).pop(),
              tooltip: context.l10n.placeSheetClose,
              icon: const Icon(AppIcons.close),
            ),
          ],
        ),
      ),
      Flexible(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(AppSpace.s4, 0, AppSpace.s4, AppSpace.s5),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final choice in choices)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpace.s2),
                  child: _ChoiceRow(icon: icon, choice: choice, detailed: true, withDistance: withDistance),
                ),
            ],
          ),
        ),
      ),
    ],
  ),
);
