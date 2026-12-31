import 'package:flutter/gestures.dart' show kMinFlingVelocity;
import 'package:flutter/material.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_icons.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_widgets.dart';
import '../domain/trip_map.dart';
import 'trip_map_photo_strip.dart';

/// Một nơi đang xem kèm ngày của nó: ở "Tất cả", dãy nơi trải qua nhiều ngày.
class TripMapEntry {
  const TripMapEntry({required this.day, required this.stop});

  final TripMapDay day;
  final TripMapStop stop;
}

/// Hàng hai nút cuối tấm: khoảng cách trên cộng chiều cao nút. Nút cao 56dp khi nhãn một dòng (đệm 12 mỗi bên);
/// từ cỡ chữ 115% trở lên nhãn "Xem chi tiết" xuống hai dòng, từ 200% xuống ba dòng, nên nút cao hơn (rule 04: 130% không vỡ).
/// Một dòng nhãn cao 20 theo `AppTypography.label`, đệm trên và dưới 12.
double _buttonRowHeight(BuildContext context) {
  final scale = (MediaQuery.textScalerOf(context).scale(16) / 16).clamp(1.0, 2.0);
  final lines = scale >= 2 ? 3 : (scale >= 1.15 ? 2 : 1);
  final button = 24 + 20 * scale * lines;
  return AppSpace.s3 + (button < 56 ? 56 : button);
}

/// Phần chữ của thẻ ở cỡ chữ 100%: tên hai dòng (54), ngày, đánh giá, địa chỉ (60).
const double _cardTextHeight = 114;

/// Chiều cao một thẻ nơi, nở theo cỡ chữ hệ thống để chữ 130% không vỡ thẻ (rule 04).
double tripMapCardHeight(BuildContext context) {
  final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
  return _cardTextHeight * scale.clamp(1.0, 2.0) + _buttonRowHeight(context);
}

/// Chiều cao cả tấm khi hiện thẻ một nơi. [stripHeight]: chỗ của dải ảnh, 0 khi nơi đang chọn không có dải ảnh.
double tripMapPagerHeight(BuildContext context, {double stripHeight = 0}) =>
    tripMapHandleHeight +
    tripMapSheetHeaderHeight +
    tripMapCardHeight(context) +
    stripHeight +
    AppSpace.s3;

/// "Ngày {n} · {thứ, ngày}": dòng ngày của thẻ ở tấm dưới và của thẻ nổi trên ghim. Ẩn ngày đi thì chỉ "Ngày {n}".
String tripMapDayLabel(AppLocalizations l10n, TripMapDay day) {
  final date = day.date;
  if (date == null) return l10n.sharedTripDayTitle(day.dayNumber);
  return l10n.mapStopDay(day.dayNumber, '${weekdayShort(date)}, ${date.day}/${date.month}');
}

/// Dòng địa chỉ của thẻ tấm dưới: đủ chuỗi địa chỉ; thiếu hoặc rỗng thì [unknown]. Cùng quy tắc "rỗng là thiếu" với
/// [tripMapCalloutAddress], để hai thẻ không lệch nhau dù ai tạo `TripMapStop`.
String tripMapCardAddress(String? address, String unknown) {
  final text = address?.trim() ?? '';
  return text.isEmpty ? unknown : text;
}

/// Dòng địa chỉ của thẻ nổi trên ghim: hai phần đầu của địa chỉ ngăn bằng dấu phẩy (bỏ phần rỗng, cắt khoảng trắng);
/// một phần thì giữ nguyên; thiếu hoặc không còn phần nào thì [unknown] ("Địa chỉ: chưa xác định").
String tripMapCalloutAddress(String? address, String unknown) {
  final parts = (address ?? '').split(',').map((p) => p.trim()).where((p) => p.isNotEmpty).take(2);
  return parts.isEmpty ? unknown : parts.join(', ');
}

/// Hàng đầu của tấm: "{k}/{n} · Lịch trình" và hai nút chuyển nơi.
const double tripMapSheetHeaderHeight = 48;

/// Chỗ của tay nắm phía trên nội dung khi tấm thu. Vùng chạm vẫn cao 48dp, lấn xuống phần giữa của hàng đầu, nơi
/// không có gì để chạm: hàng đầu có chữ ở bên trái và hai nút ở bên phải.
const double tripMapHandleHeight = 24;

/// Bề ngang vùng chạm của tay nắm khi tấm thu; hẹp hơn khoảng giữa hai nút của hàng đầu trên màn 320dp.
const double _handleWidth = 96;

/// Tấm mở cao tối đa chừng này phần chiều cao màn (TASK-087 FR-T087-1).
const double _listHeightFactor = 0.6;

/// Chiều cao tấm khi mở danh sách chặng, đã trừ vùng an toàn dưới mà [TripMapSheet] tự cộng.
double tripMapListHeight(BuildContext context) =>
    MediaQuery.sizeOf(context).height * _listHeightFactor - MediaQuery.paddingOf(context).bottom;

/// Khung tấm dưới: nền bo góc trên, đổ bóng nhẹ, tay nắm. Nội dung do màn quyết định theo trạng thái.
class TripMapSheet extends StatelessWidget {
  const TripMapSheet({
    super.key,
    required this.height,
    required this.child,
    required this.expanded,
    required this.onExpanded,
    this.animate = false,
  });

  final double height;

  /// Đang hiện danh sách chặng.
  final bool expanded;

  /// Đổi mức bằng tay nắm; `null` thì tay nắm tắt.
  final ValueChanged<bool>? onExpanded;

  /// Đổi [height] thì co giãn dần thay vì đổi ngay.
  final bool animate;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      elevation: AppElevation.sheet,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
      clipBehavior: Clip.antiAlias,
      child: SafeArea(
        top: false,
        child: AnimatedContainer(
          duration: animate && !MediaQuery.disableAnimationsOf(context) ? AppMotion.base : Duration.zero,
          curve: AppMotion.easeStandard,
          height: height,
          child: Stack(
            children: [
              Positioned.fill(top: expanded ? AppSize.touchMin : tripMapHandleHeight, child: child),
              Align(
                alignment: Alignment.topCenter,
                child: SizedBox(
                  width: expanded ? double.infinity : _handleWidth,
                  height: AppSize.touchMin,
                  child: _Handle(key: const ValueKey('trip-map-handle'), expanded: expanded, onExpanded: onExpanded),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tay nắm: chạm để đổi mức, kéo lên để mở, kéo xuống để thu.
class _Handle extends StatefulWidget {
  const _Handle({super.key, required this.expanded, required this.onExpanded});

  final bool expanded;
  final ValueChanged<bool>? onExpanded;

  @override
  State<_Handle> createState() => _HandleState();
}

class _HandleState extends State<_Handle> {
  double _dragged = 0;

  void _onDragEnd(DragEndDetails details) {
    // Hất nhanh thì theo hướng hất, kéo chậm thì theo quãng đã kéo.
    final velocity = details.primaryVelocity ?? 0;
    final up = velocity.abs() >= kMinFlingVelocity ? velocity < 0 : _dragged < 0;
    if (up != widget.expanded) widget.onExpanded?.call(up);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final enabled = widget.onExpanded != null;
    void toggle() => widget.onExpanded?.call(!widget.expanded);
    return Semantics(
      container: true,
      button: true,
      enabled: enabled,
      label: widget.expanded ? l10n.mapSheetCollapse : l10n.mapSheetExpand,
      onTap: enabled ? toggle : null,
      child: GestureDetector(
        behavior: enabled ? HitTestBehavior.opaque : HitTestBehavior.deferToChild,
        excludeFromSemantics: true,
        onTap: enabled ? toggle : null,
        onVerticalDragStart: enabled ? (_) => _dragged = 0 : null,
        onVerticalDragUpdate: enabled ? (d) => _dragged += d.delta.dy : null,
        onVerticalDragEnd: enabled ? _onDragEnd : null,
        child: Align(
          alignment: Alignment.topCenter,
          child: Container(
            width: 44,
            height: 4,
            margin: const EdgeInsets.only(top: AppSpace.s3),
            decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(AppRadius.sm)),
          ),
        ),
      ),
    );
  }
}

/// Đầu danh sách khi không nơi nào có toạ độ: câu báo, nút về RD-63, vị trí nơi đang chọn (FR-T087-5). Cuộn cùng
/// danh sách, xếp dọc để cỡ chữ lớn không tràn.
class TripMapNoLocatableHeader extends StatelessWidget {
  const TripMapNoLocatableHeader({super.key, required this.index, required this.total, required this.onViewList});

  final int index;
  final int total;
  final VoidCallback onViewList;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.mapNoLocatable, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
        AppButton(label: l10n.mapViewList, variant: AppButtonVariant.text, onPressed: onViewList),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpace.s2),
          child: Text(
            l10n.mapSheetPosition(index + 1, total),
            style: AppTypography.label.copyWith(color: AppColors.textSecondary),
          ),
        ),
      ],
    );
  }
}

/// Số của một nơi trên nền màu ngày: "{thứ tự}", ở "Tất cả" là "{ngày}·{thứ tự}". Trình đọc màn hình bỏ qua vì nhãn
/// của dòng, của thẻ đã có số.
class TripMapNumberBadge extends StatelessWidget {
  const TripMapNumberBadge({super.key, required this.entry, required this.allDays});

  final TripMapEntry entry;
  final bool allDays;

  @override
  Widget build(BuildContext context) {
    final day = entry.day;
    return ExcludeSemantics(
      child: Container(
        constraints: const BoxConstraints(minWidth: 32),
        height: 32,
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.s2),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.mapDay[(day.dayNumber - 1) % AppColors.mapDay.length],
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Text(
          allDays ? '${day.dayNumber}·${entry.stop.order}' : '${entry.stop.order}',
          style: AppTypography.label.copyWith(color: AppColors.onPrimary),
        ),
      ),
    );
  }
}

/// Thẻ một nơi: vuốt ngang để đổi nơi, hai nút đổi nơi, hai nút hành động.
class TripMapStopPager extends StatelessWidget {
  const TripMapStopPager({
    super.key,
    required this.entries,
    required this.index,
    required this.controller,
    required this.allDays,
    required this.photosFit,
    required this.onPage,
    required this.onPrevious,
    required this.onNext,
    required this.onDetail,
    required this.onDirections,
  });

  final List<TripMapEntry> entries;
  final int index;
  final PageController controller;
  final bool allDays;

  /// Màn đủ cao để thêm dải ảnh. Không đủ thì không vẽ và không gọi mạng.
  final bool photosFit;
  final ValueChanged<int> onPage;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;
  final VoidCallback onDetail;
  final VoidCallback? onDirections;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final current = entries[index];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: tripMapSheetHeaderHeight,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.s2),
            child: Row(
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(left: AppSpace.s2),
                    child: Text(
                      l10n.mapSheetPosition(index + 1, entries.length),
                      style: AppTypography.label.copyWith(color: AppColors.textSecondary),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: l10n.mapPrevPlace,
                  onPressed: onPrevious,
                  icon: const Icon(AppIcons.caretLeft),
                  constraints: const BoxConstraints(minWidth: AppSize.touchMin, minHeight: AppSize.touchMin),
                ),
                IconButton(
                  tooltip: l10n.mapNextPlace,
                  onPressed: onNext,
                  icon: const Icon(AppIcons.caretRight),
                  constraints: const BoxConstraints(minWidth: AppSize.touchMin, minHeight: AppSize.touchMin),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: PageView.builder(
            controller: controller,
            onPageChanged: onPage,
            itemCount: entries.length,
            itemBuilder: (context, i) => _StopCard(
              key: ValueKey('trip-map-card-${entries[i].stop.activityId}'),
              entry: entries[i],
              position: i + 1,
              allDays: allDays,
              active: i == index,
              photosFit: photosFit,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s3, AppSpace.s4, AppSpace.s3),
          // Hai nút cao bằng nhau dù nhãn một nút xuống dòng còn nút kia không.
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _PressScale(
                    enabled: true,
                    child: AppButton(
                      label: l10n.mapOpenDetail,
                      variant: AppButtonVariant.secondary,
                      icon: AppIcons.arrowSquareOut,
                      block: true,
                      onPressed: onDetail,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpace.s3),
                Expanded(
                  child: _PressScale(
                    enabled: current.stop.hasPosition && onDirections != null,
                    child: AppButton(
                      label: l10n.mapDirections,
                      variant: AppButtonVariant.secondary,
                      icon: AppIcons.navigationArrow,
                      block: true,
                      onPressed: current.stop.hasPosition ? onDirections : null,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Nút thu nhẹ còn 97% khi đang nhấn. Chỉ nghe con trỏ, không giành thao tác chạm của nút.
class _PressScale extends StatefulWidget {
  const _PressScale({required this.enabled, required this.child});

  final bool enabled;
  final Widget child;

  @override
  State<_PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<_PressScale> {
  bool _down = false;

  void _set(bool down) {
    if (_down != down) setState(() => _down = down);
  }

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.disableAnimationsOf(context);
    return Listener(
      onPointerDown: (_) => _set(true),
      onPointerUp: (_) => _set(false),
      onPointerCancel: (_) => _set(false),
      child: AnimatedScale(
        scale: _down && widget.enabled && !reduce ? 0.97 : 1,
        duration: reduce ? Duration.zero : AppMotion.fast,
        curve: AppMotion.easeStandard,
        child: widget.child,
      ),
    );
  }
}

class _StopCard extends StatelessWidget {
  const _StopCard({
    super.key,
    required this.entry,
    required this.position,
    required this.allDays,
    required this.active,
    required this.photosFit,
  });

  final TripMapEntry entry;
  final int position;
  final bool allDays;
  final bool active;
  final bool photosFit;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final stop = entry.stop;
    final day = entry.day;
    final dayLine = [
      tripMapDayLabel(l10n, day),
      if (stop.startTime != null) stop.startTime!,
    ].join(' · ');
    final placeId = stop.placeId;
    final hasStrip = photosFit && placeId != null;
    final textScale = (MediaQuery.textScalerOf(context).scale(16) / 16).clamp(1.0, 2.0);
    return Semantics(
      container: true,
      label: l10n.mapStopSemantics(position, day.dayNumber, stop.name),
      child: SingleChildScrollView(
        physics: const ClampingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ConstrainedBox(
              // Có dải ảnh thì chừa sẵn chỗ chữ, để khoảng trống chia đều trên và dưới ảnh khi tên chỉ một dòng.
              constraints: BoxConstraints(minHeight: hasStrip ? _cardTextHeight * textScale - AppSpace.s3 : 0),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TripMapNumberBadge(entry: entry, allDays: allDays),
                    const SizedBox(width: AppSpace.s3),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            stop.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.titleSm.copyWith(color: AppColors.textPrimary),
                          ),
                          Text(dayLine, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
                          Text(_ratingLine(l10n, stop), style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
                          Text(
                            stop.hasPosition ? tripMapCardAddress(stop.address, l10n.placeDetailAddressUnknown) : l10n.mapUnlocatable,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.bodySm.copyWith(color: AppColors.textMuted),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (hasStrip)
              TripMapPhotoStrip(
                key: ValueKey('trip-map-photos-$placeId'),
                placeId: placeId,
                placeName: stop.name,
                active: active,
              ),
          ],
        ),
      ),
    );
  }

  /// "{điểm} ({số lượt})" hoặc "Đánh giá: chưa xác định", rồi loại nơi. Thiếu điểm thì không hiện 0 (BR-01).
  static String _ratingLine(AppLocalizations l10n, TripMapStop stop) {
    final rating = stop.rating;
    final count = stop.ratingCount;
    final score = rating == null
        ? l10n.mapRatingUnknown
        : count == null
        ? l10n.mapRatingOnly(_decimal(rating))
        : l10n.mapRatingWithCount(_decimal(rating), count);
    final type = switch (stop.type) {
      TripMapPlaceType.attraction => l10n.mapTypeAttraction,
      TripMapPlaceType.dining => l10n.mapTypeDining,
      TripMapPlaceType.lodging => l10n.mapTypeLodging,
      null => l10n.mapTypeUnknown,
    };
    return '$score · $type';
  }

  static String _decimal(double value) => value.toStringAsFixed(1).replaceAll('.', ',');
}
