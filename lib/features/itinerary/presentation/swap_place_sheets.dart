import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_icons.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/shared/community/state/community_providers.dart';
import '../../../core/shared/stay_choices/domain/stay_choices.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_widgets.dart';
import '../domain/itinerary.dart';
import '../domain/place_suggestions.dart';
import '../state/day_suggestions_controller.dart';

// Hai tấm thay nơi của RD-63 (journal 2026-12-29-rd-63-dai-goi-y AC-11, AC-12; xoá quán: journal
// 2026-12-31-rd-63-xoa-quan; quán có giờ: 2026-12-31-rd-63-doi-quan). Chỉ trả lựa chọn; RD-63 lưu.

/// Một dòng trong ngày thay được. Đúng một trong [activityId] (hoạt động có giờ), [meal] (quán của bữa).
typedef SwapTarget = ({String? activityId, DiningMeal? meal, String placeId, String name, String when});

/// Kết quả tấm của một nơi gợi ý: [replace] `null` là thêm vào lịch.
typedef SuggestionPick = ({SwapTarget? replace});

/// Kết quả tấm đổi quán: [to] `null` là xoá quán của bữa.
typedef MealPick = ({({String id, String name})? to});

String mealLabel(AppLocalizations l10n, DiningMeal meal) => switch (meal) {
  DiningMeal.lunch => l10n.stayLunch,
  DiningMeal.dinner => l10n.stayDinner,
  DiningMeal.cafe => l10n.stayCafe,
};

/// Tấm của một nơi ở dải gợi ý: thêm vào lịch, thay một nơi trong ngày, hoặc xem chi tiết.
Future<SuggestionPick?> showSuggestionSheet(
  BuildContext context, {
  required SuggestedPlace suggestion,
  required String? address,
  required int dayNumber,
  required List<SwapTarget> targets,
}) {
  final place = suggestion.place;
  return showAppSheet<SuggestionPick>(
    context: context,
    child: Builder(
      builder: (context) {
        final l10n = context.l10n;
        return _SheetFrame(
          title: place.name,
          children: [
            ?_facts(l10n, rating: place.rating, count: place.ratingCount, meters: suggestion.distanceMeters),
            if (address != null) Text(address, style: _muted),
            const SizedBox(height: AppSpace.s3),
            AppButton(
              label: l10n.suggestAdd,
              icon: AppIcons.plus,
              block: true,
              onPressed: () => Navigator.of(context).pop((replace: null)),
            ),
            AppButton(
              label: l10n.suggestDetail,
              variant: AppButtonVariant.text,
              block: true,
              onPressed: () {
                Navigator.of(context).pop();
                _openPlace(context, place.id, place.name);
              },
            ),
            if (targets.isNotEmpty) _heading(l10n.suggestReplaceTitle(dayNumber)),
            for (final target in targets)
              _Row(
                icon: _iconOf(target.meal, dining: target.meal != null || place.type == ActivityKind.dining),
                name: target.name,
                detail: target.when,
                action: l10n.suggestReplace,
                actionLabel: l10n.suggestReplaceThis(target.name),
                onAction: () => Navigator.of(context).pop((replace: target)),
              ),
          ],
        );
      },
    ),
  );
}

/// Tấm đổi quán của [meal]: quán đang chọn kèm nút xoá, quán gợi ý khác của bữa, rồi quán gần quán đang chọn. [taken]
/// là các nơi đã có trong lịch, không đưa ra nữa. Quán có giờ thì truyền [eatery] thay cho [meal]: không có gợi ý của
/// bữa, xoá ở RD-57.
Future<MealPick?> showChangeMealSheet(
  BuildContext context, {
  required ItineraryDay day,
  DiningMeal? meal,
  ActivityPlace? eatery,
  required Set<String> taken,
  required String Function(String? address) addressOf,
}) => showAppSheet<MealPick>(
  context: context,
  child: _ChangeMeal(day: day, meal: meal, eatery: eatery, taken: taken, addressOf: addressOf),
);

class _ChangeMeal extends ConsumerWidget {
  const _ChangeMeal({
    required this.day,
    required this.meal,
    required this.eatery,
    required this.taken,
    required this.addressOf,
  });

  final ItineraryDay day;
  final DiningMeal? meal;
  final ActivityPlace? eatery;
  final Set<String> taken;
  final String Function(String? address) addressOf;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final eatery = this.eatery;
    final choices = [
      if (eatery == null)
        for (final c in day.diningOptions)
          if (c.meal == meal) c,
    ];
    final current = eatery == null
        ? choices.shown.first
        : StayChoice(id: eatery.id, name: eatery.name, address: eatery.address);
    // Nơi tự nhập, tự ghim không có trong danh mục: máy chủ không tìm quanh được, không có trang chi tiết.
    final anchorId = switch (eatery?.origin) {
      PlaceOrigin.userManual || PlaceOrigin.userPinned => null,
      _ => current.id,
    };
    final scheduled = {for (final a in day.activities) a.place.id};
    // Cà phê có hai quán đang chọn: quán thứ hai vẫn đưa ra để đổi chỗ, trừ khi đã là hoạt động trong ngày.
    final others = [
      for (final c in choices)
        if (c.id != current.id &&
            (c.isSelected || c.isUsedForCost ? !scheduled.contains(c.id) : !taken.contains(c.id)))
          c,
    ];
    final around = ref.watch(
      placeSuggestionsProvider((destinationId: day.destinationId, anchorId: anchorId, type: ActivityKind.dining)),
    );
    final listed = {...taken, for (final c in choices) c.id};
    final nearby = [
      for (final s in around.value?.places ?? const <SuggestedPlace>[])
        if (!listed.contains(s.place.id) && s.place.destinationId == day.destinationId) s,
    ];

    Widget row(String id, String name, Widget? facts, String? address, {required IconData icon}) => _Row(
      icon: icon,
      name: name,
      facts: facts,
      detail: address ?? '',
      action: l10n.placeChoose,
      actionLabel: l10n.placeChooseThis(name),
      onAction: () => Navigator.of(context).pop((to: (id: id, name: name))),
      onTap: () => _openPlace(context, id, name),
    );

    return _SheetFrame(
      title: switch (meal) {
        DiningMeal.lunch => l10n.mealChangeLunch,
        DiningMeal.dinner => l10n.mealChangeDinner,
        DiningMeal.cafe => l10n.mealChangeCafe,
        null => l10n.mealChange,
      },
      children: [
        _Row(
          icon: _iconOf(meal, dining: true),
          name: current.name,
          detail: addressOf(current.address),
          badge: l10n.mealCurrent,
          action: eatery == null ? L10n.delete : null,
          actionLabel: l10n.mealRemoveThis(current.name),
          onAction: () => Navigator.of(context).pop((to: null)),
          onTap: anchorId == null ? null : () => _openPlace(context, current.id, current.name),
        ),
        if (others.isNotEmpty) _heading(l10n.mealOthers),
        for (final c in others)
          row(
            c.id,
            c.name,
            _facts(l10n, rating: c.rating, count: c.ratingCount, priceVnd: c.priceVnd),
            c.address == null ? null : addressOf(c.address),
            icon: _iconOf(meal, dining: true),
          ),
        if (nearby.isNotEmpty) _heading(around.value!.nearAnchor ? l10n.mealNearby : l10n.suggestDiningAll),
        for (final SuggestedPlace(:place, :distanceMeters) in nearby)
          row(
            place.id,
            place.name,
            _facts(
              l10n,
              rating: place.rating,
              count: place.ratingCount,
              meters: distanceMeters,
              priceVnd: place.price.amountVnd,
            ),
            place.address == null ? null : addressOf(place.address),
            icon: AppIcons.forkKnife,
          ),
        if (around.isLoading)
          const Padding(
            padding: EdgeInsets.all(AppSpace.s4),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (others.isEmpty && nearby.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpace.s3),
            child: Text(l10n.mealNoOther, style: _muted),
          ),
      ],
    );
  }
}

TextStyle get _muted => AppTypography.bodySm.copyWith(color: AppColors.textSecondary);

IconData _iconOf(DiningMeal? meal, {required bool dining}) => switch (meal) {
  DiningMeal.cafe => AppIcons.coffee,
  _ => dining ? AppIcons.forkKnife : AppIcons.mapPin,
};

void _openPlace(BuildContext context, String id, String name) => ProviderScope.containerOf(
  context,
  listen: false,
).read(communityNavigatorProvider).openPlace(context, placeId: id, name: name);

/// Sao, đánh giá, khoảng cách, giá trên một dòng; phần nào không có thì bỏ, `null` khi không có phần nào.
Widget? _facts(AppLocalizations l10n, {double? rating, int? count, int? meters, int? priceVnd}) {
  final parts = [
    if (rating != null) '${rating.toStringAsFixed(1)}${count == null ? '' : ' (${money(count).split(' ').first})'}',
    if (meters != null) shortDistance(meters),
    if (priceVnd != null) priceVnd == 0 ? l10n.stayPriceFree : l10n.stayPricePerPerson(money(priceVnd)),
  ];
  if (parts.isEmpty) return null;
  return Text.rich(
    TextSpan(
      children: [
        if (rating != null)
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: Padding(
              padding: const EdgeInsets.only(right: AppSpace.s1),
              child: Icon(AppIcons.starFill, size: 14, color: AppColors.warning, semanticLabel: l10n.stayRatingLabel),
            ),
          ),
        TextSpan(text: parts.join(' · ')),
      ],
    ),
    style: _muted,
  );
}

/// "277 m", từ 1 km thì "1.2 km".
String shortDistance(int meters) => meters < 1000 ? '$meters m' : km(meters);

Widget _heading(String text) => Padding(
  padding: const EdgeInsets.only(top: AppSpace.s4, bottom: AppSpace.s1),
  child: Semantics(header: true, child: Text(text, style: AppTypography.titleMd)),
);

/// Tiêu đề, nút đóng, nội dung cuộn được.
class _SheetFrame extends StatelessWidget {
  const _SheetFrame({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s3, AppSpace.s1, AppSpace.s1),
        child: Row(
          children: [
            Expanded(child: Semantics(header: true, child: Text(title, style: AppTypography.titleSm))),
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
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
        ),
      ),
    ],
  );
}

/// Một nơi trong tấm: chạm dòng ([onTap]) mở chi tiết, nút bên phải để chọn hoặc xoá.
class _Row extends StatelessWidget {
  const _Row({
    required this.icon,
    required this.name,
    required this.detail,
    this.facts,
    this.action,
    this.actionLabel,
    this.onAction,
    this.badge,
    this.onTap,
  });

  final IconData icon;
  final String name;
  final String detail;

  /// Dòng của [_facts], trên [detail].
  final Widget? facts;
  final String? action;

  /// Trình đọc màn hình đọc câu này thay cho [action].
  final String? actionLabel;
  final VoidCallback? onAction;
  final String? badge;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: MergeSemantics(
          child: Semantics(
            button: onTap != null,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(AppRadius.md),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: AppSize.touchMin),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpace.s2),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: AppColors.primaryContainer,
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                        ),
                        child: Icon(icon, size: 24, color: AppColors.primary),
                      ),
                      const SizedBox(width: AppSpace.s3),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(name, style: AppTypography.titleMd),
                            ?facts,
                            if (detail.isNotEmpty) Text(detail, style: _muted),
                            if (badge case final text?)
                              Text(
                                text,
                                style: AppTypography.bodySm.copyWith(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w600,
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
      if (action case final label?) ...[
        const SizedBox(width: AppSpace.s2),
        Semantics(
          button: true,
          label: actionLabel,
          onTap: onAction,
          excludeSemantics: true,
          child: Tooltip(
            message: actionLabel ?? label,
            child: AppButton(label: label, variant: AppButtonVariant.tonal, onPressed: onAction),
          ),
        ),
      ],
    ],
  );
}
