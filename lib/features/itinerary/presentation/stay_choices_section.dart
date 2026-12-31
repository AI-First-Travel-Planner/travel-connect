import 'dart:math';

import 'package:flutter/material.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_icons.dart';
import '../../../core/design_system/tokens/app_overlay.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/models/models.dart';
import '../../../core/shared/stay_choices/domain/stay_choices.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_widgets.dart';
import 'swap_place_sheets.dart';
import 'timeline_row.dart';

/// Dòng "Đêm" nối tiếp dòng thời gian của RD-63, rồi mục "Ăn uống trong ngày" cho quán không gắn bữa trưa, tối
/// (TASK-096, journal 2026-12-29-rd-63-gop-quan-cho-o). Quán chỉ xem; chỗ ở đổi được khi có [onLodgingChanged].
class StayChoicesSection extends StatelessWidget {
  const StayChoicesSection({
    super.key,
    required this.dining,
    required this.lodging,
    required this.addressOf,
    this.nightLeg,
    this.onLodgingChanged,
  });

  /// Rỗng thì ẩn mục quán ăn.
  final List<StayChoice> dining;

  /// `null` thì không có dòng "Đêm"; rỗng thì ghi "chưa xác định".
  final List<StayChoice>? lodging;

  /// Địa chỉ trên thẻ, xem [cardAddress].
  final String Function(String? address) addressOf;

  /// Chặng từ nơi cuối ngày về chỗ ở; `null` khi ngày chưa có dòng nào.
  final TimelineLeg? nightLeg;

  /// Người dùng chọn [to] thay chỗ đang dùng lúc mở tấm ([from]); `null` (phương án chưa chọn) thì tấm chỉ xem.
  final void Function(StayChoice from, StayChoice to)? onLodgingChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (lodging case final choices?)
        _NightRow(choices, addressOf: addressOf, leg: nightLeg, onChanged: onLodgingChanged),
      if (dining.isNotEmpty) _DiningCard(dining),
    ],
  );
}

/// Khung giờ của bữa trưa, tối như `MealSlots` của Backend, và giờ ăn thường lệ; phút trong ngày. Khung cà phê do app
/// chọn, Backend không có (journal 2026-12-29-rd-63-dai-goi-y AC-10).
const mealWindows = {
  DiningMeal.lunch: (from: 11 * 60, to: 14 * 60, usual: 12 * 60),
  DiningMeal.cafe: (from: 14 * 60 + 30, to: 17 * 60, usual: 15 * 60),
  DiningMeal.dinner: (from: 17 * 60, to: 21 * 60, usual: 18 * 60 + 30),
};

const _mealMinutes = 60;

/// Chỗ của một bữa trong ngày: đứng trước nơi thứ [index], ăn lúc [time]; `null` là chưa tính được giờ.
typedef MealSpot = ({int index, int? time});

/// Khoảng trống dài nhất giữa các nơi trong khung bữa, bằng nhau thì lấy khoảng sớm hơn. Giờ ăn là giờ thường lệ, dời
/// vào trong khoảng đó nếu lệch. Chưa biết giờ tới của ngày đầu và giờ về của ngày cuối nên hai đầu đó không có giờ.
/// Có [checkIn] thì bữa chỉ được xếp sau khi nhận phòng xong.
MealSpot mealSpot(
  List<Stop> stops,
  ({int from, int to, int usual}) window, {
  required bool firstDay,
  required bool lastDay,
  MealSpot? checkIn,
}) {
  var from = window.from;
  var best = 0;
  MealSpot? spot;
  for (var i = 0; i <= stops.length; i++) {
    if (checkIn case (:final index, time: final time?) when index == i) from = max(from, time + _mealMinutes);
    final to = i < stops.length ? min(stops[i].time, window.to) : window.to;
    if (to - from > best) {
      best = to - from;
      final unknownEdge = (i == 0 && firstDay) || (i == stops.length && lastDay);
      final fits = best >= _mealMinutes && !unknownEdge;
      spot = (index: i, time: fits ? window.usual.clamp(from, to - _mealMinutes) : null);
    }
    if (i < stops.length) from = max(from, stops[i].time + stops[i].length);
  }
  if (spot != null) return spot;
  final next = stops.indexWhere((s) => s.time >= window.from);
  return (index: next < 0 ? stops.length : next, time: null);
}

/// Khung giờ nhận phòng: từ 14:00 (CR-016 §5.2), xong trước 17:00 (journal 2026-12-31-rd-63-nhan-phong).
const _checkInWindow = (from: 14 * 60, to: 17 * 60, usual: 14 * 60);

/// Chỗ của thẻ nhận phòng, dài 60 phút như một bữa. Khung không còn chỗ thì đứng sau các nơi bắt đầu trước 17:00 và
/// không có giờ. Contract chưa trả giờ nhận phòng của Backend nên app tự xếp.
MealSpot checkInSpot(List<Stop> stops) {
  final spot = mealSpot(stops, _checkInWindow, firstDay: false, lastDay: false);
  if (spot.time != null) return spot;
  final next = stops.indexWhere((s) => s.time >= _checkInWindow.to);
  return (index: next < 0 ? stops.length : next, time: null);
}

/// Thẻ nhận phòng ở ngày đầu của mỗi điểm đến, chỉ để xem: địa chỉ, giá và đổi chỗ ở nằm ở dòng "Đêm".
class CheckInRow extends StatelessWidget {
  const CheckInRow({super.key, required this.lodging, required this.time, required this.leg});

  final StayChoice lodging;
  final int? time;
  final TimelineLeg? leg;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return MergeSemantics(
      child: TimelineRow(
        leg: leg,
        label: switch (time) {
          final minutes? => clock(minutes),
          null => l10n.stayCheckIn,
        },
        note: time == null ? null : l10n.stayMealPlanned,
        child: TimelineCard(
          icon: AppIcons.suitcase,
          name: l10n.stayCheckInAt(lodging.name),
          address: l10n.stayCheckInHint,
          addressMaxLines: null,
          onTap: null,
        ),
      ),
    );
  }
}

/// Quán trưa, cà phê hoặc quán tối, cùng kiểu thẻ với các nơi trong ngày. Máy chủ không gán giờ ăn: [time] do app tính.
class MealRow extends StatelessWidget {
  const MealRow({
    super.key,
    required this.meal,
    required this.choices,
    required this.addressOf,
    required this.time,
    required this.leg,
    this.onChange,
  });

  final DiningMeal meal;

  /// Các quán của đúng một bữa, không rỗng.
  final List<StayChoice> choices;
  final String Function(String? address) addressOf;
  final int? time;
  final TimelineLeg? leg;

  /// Mở tấm đổi quán; `null` (phương án chưa chọn) thì tấm chỉ xem.
  final VoidCallback? onChange;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final choice = choices.shown.first;
    final mealName = mealLabel(l10n, meal);
    return MergeSemantics(
      child: Semantics(
        // Đã có giờ thì cột trái không còn tên bữa: trình đọc màn hình vẫn cần nghe.
        label: time == null ? null : mealName,
        child: TimelineRow(
          leg: leg,
          label: switch (time) {
            final minutes? => clock(minutes),
            null => mealName,
          },
          note: time == null ? null : l10n.stayMealPlanned,
          child: Semantics(
            button: true,
            child: TimelineCard(
              icon: meal == DiningMeal.cafe ? AppIcons.coffee : AppIcons.forkKnife,
              name: choice.name,
              address: addressOf(choice.address),
              price: _price(l10n, choice),
              more: choices.length > 1
                  ? l10n.staySeeDining(choices.length)
                  : onChange == null
                  ? null
                  : l10n.mealChange,
              onTap:
                  onChange ??
                  () => _showChoices(context, title: l10n.stayDiningSheet, icon: AppIcons.forkKnife, choices: choices),
            ),
          ),
        ),
      ),
    );
  }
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
  const _NightRow(this.choices, {required this.addressOf, required this.leg, required this.onChanged});

  final List<StayChoice> choices;
  final String Function(String? address) addressOf;
  final TimelineLeg? leg;
  final void Function(StayChoice from, StayChoice to)? onChanged;

  Future<void> _open(BuildContext context, StayChoice current) async {
    final picked = await _showChoices(
      context,
      title: context.l10n.stayLodgingSheet,
      icon: AppIcons.bed,
      choices: choices,
      withDistance: true,
      replacing: onChanged == null ? null : current,
    );
    if (picked != null) onChanged?.call(current, picked);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final choice = choices.shown.firstOrNull;
    return MergeSemantics(
      child: choice == null
          ? TimelineRow(
              label: l10n.stayNight,
              child: _Card(
                child: Text(
                  l10n.stayLodgingUnknown,
                  style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                ),
              ),
            )
          : TimelineRow(
              leg: leg,
              label: l10n.stayNight,
              child: Semantics(
                button: true,
                child: TimelineCard(
                  icon: AppIcons.bed,
                  name: choice.name,
                  address: addressOf(choice.address),
                  price: _price(l10n, choice),
                  onTap: () => _open(context, choice),
                ),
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
  const _ChoiceRow({
    required this.icon,
    required this.choice,
    this.detailed = false,
    this.withDistance = false,
    this.selectable = false,
  });

  final IconData icon;
  final StayChoice choice;
  final bool detailed;
  final bool withDistance;

  /// Có nút "Chọn": đóng tấm, trả [choice].
  final bool selectable;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final secondary = AppTypography.bodySm.copyWith(color: AppColors.textSecondary);
    final distance = choice.distanceMeters;
    final row = Padding(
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
    );
    // Trong tấm mỗi dòng là một mục; ngoài màn thì thẻ chứa nó đã gộp, gộp thêm sẽ đọc sai thứ tự.
    final item = detailed ? MergeSemantics(child: row) : row;
    if (!selectable) return item;
    void choose() => Navigator.of(context).pop(choice);
    final label = l10n.placeChooseThis(choice.name);
    return Row(
      children: [
        Expanded(child: item),
        const SizedBox(width: AppSpace.s2),
        Semantics(
          button: true,
          label: label,
          onTap: choose,
          excludeSemantics: true,
          child: Tooltip(
            message: label,
            child: AppButton(label: l10n.placeChoose, variant: AppButtonVariant.tonal, onPressed: choose),
          ),
        ),
      ],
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

/// Tấm RD-63p, RD-63q: mọi lựa chọn máy chủ trả. Có [replacing] thì mọi lựa chọn khác nó có nút "Chọn" và tấm trả
/// lựa chọn đó; không có thì tấm chỉ xem.
Future<StayChoice?> _showChoices(
  BuildContext context, {
  required String title,
  required IconData icon,
  required List<StayChoice> choices,
  bool withDistance = false,
  StayChoice? replacing,
}) => showAppSheet<StayChoice>(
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
              if (replacing != null && choices.any((c) => c.id != replacing.id))
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpace.s2),
                  child: Text(
                    context.l10n.stayLodgingAllNights,
                    style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                  ),
                ),
              for (final choice in choices)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpace.s2),
                  child: _ChoiceRow(
                    icon: icon,
                    choice: choice,
                    detailed: true,
                    withDistance: withDistance,
                    selectable: replacing != null && choice.id != replacing.id,
                  ),
                ),
            ],
          ),
        ),
      ),
    ],
  ),
);
