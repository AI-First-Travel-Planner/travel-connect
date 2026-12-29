import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_icons.dart';
import '../../../core/design_system/tokens/app_overlay.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/shared/community/domain/community_models.dart';
import '../../../core/shared/community/presentation/community_widgets.dart';
import '../../../core/shared/community/state/community_providers.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/place_image.dart';
import '../domain/itinerary.dart';
import '../domain/place_suggestions.dart';
import '../state/day_suggestions_controller.dart';

const _maxCards = 10;
const _placeWidth = 156.0;
const _placePhotoHeight = 116.0;
const _tripWidth = 232.0;
const _tripPhotoHeight = 116.0;

/// Giữ chỗ khi dải đang tải, để phần dưới không nhảy.
const _pendingHeight = 240.0;

/// Các dải gợi ý dưới lịch của một ngày ở RD-63: nơi tham quan, quán ăn quanh nơi cuối ngày và chuyến công khai tới
/// cùng điểm đến (journal 2026-12-29-rd-63-dai-goi-y). Chỉ lịch đã lưu trên máy chủ.
class DaySuggestionsSection extends ConsumerStatefulWidget {
  const DaySuggestionsSection({
    super.key,
    required this.itinerary,
    required this.dayIndex,
    required this.city,
    required this.addressOf,
    required this.onAdd,
    required this.onSeeAll,
  });

  final Itinerary itinerary;

  /// Vị trí của ngày trong `itinerary.days`.
  final int dayIndex;

  /// Tên điểm đến của ngày.
  final String city;

  /// Địa chỉ gọn trên thẻ.
  final String Function(String? address) addressOf;
  final ValueChanged<ActivityPlace> onAdd;
  final ValueChanged<ActivityKind> onSeeAll;

  @override
  ConsumerState<DaySuggestionsSection> createState() => _DaySuggestionsSectionState();
}

class _DaySuggestionsSectionState extends ConsumerState<DaySuggestionsSection> with AutomaticKeepAliveClientMixin {
  /// Cuộn lên rồi xuống lại không tải lần nữa.
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = context.l10n;
    final DaySuggestionsSection(:itinerary, :city) = widget;
    final day = itinerary.days[widget.dayIndex];
    // Nơi tự nhập, tự ghim không có trong danh mục nên máy chủ không tìm quanh được.
    final anchor = day.activities
        .map((a) => a.place)
        .where((p) => p.position != null && p.origin != PlaceOrigin.userManual && p.origin != PlaceOrigin.userPinned)
        .lastOrNull;
    final planned = {for (final d in itinerary.days) for (final a in d.activities) a.place.id};

    Widget places(ActivityKind type, {required String title, required String all, required String Function(String) near}) {
      final value = ref.watch(
        placeSuggestionsProvider((destinationId: day.destinationId, anchorId: anchor?.id, type: type)),
      );
      final result = value.value;
      if (result == null) return value.isLoading ? const SizedBox(height: _pendingHeight) : const SizedBox.shrink();
      final shown = result.places.where((p) => !planned.contains(p.place.id)).take(_maxCards);
      return _Strip(
        title: title,
        subtitle: result.nearAnchor && anchor != null ? near(anchor.name) : all,
        onSeeAll: () => widget.onSeeAll(type),
        children: [
          for (final suggestion in shown)
            _PlaceCard(
              key: ValueKey('rd63-suggest-${suggestion.place.id}'),
              suggestion: suggestion,
              address: suggestion.place.address == null ? null : widget.addressOf(suggestion.place.address),
              dayNumber: widget.dayIndex + 1,
              onAdd: () => widget.onAdd(suggestion.place),
            ),
        ],
      );
    }

    final trips = ref.watch(destinationTripsProvider(day.destinationId)).value ?? const <SharedTripPost>[];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        places(
          ActivityKind.attraction,
          title: l10n.suggestAttractionTitle(city),
          all: l10n.suggestAttractionAll,
          near: l10n.suggestAttractionNear,
        ),
        places(
          ActivityKind.dining,
          title: l10n.suggestDiningTitle(city),
          all: l10n.suggestDiningAll,
          near: l10n.suggestDiningNear,
        ),
        _Strip(
          title: l10n.suggestTripsTitle(city),
          subtitle: l10n.suggestTripsHint,
          children: [for (final post in trips) _TripCard(key: ValueKey('rd63-trip-${post.id}'), post: post, city: city)],
        ),
      ],
    );
  }
}

/// Tiêu đề, dòng phụ và các thẻ trượt ngang. Không có thẻ thì ẩn cả dải.
class _Strip extends StatelessWidget {
  const _Strip({required this.title, required this.subtitle, required this.children, this.onSeeAll});

  final String title;
  final String subtitle;
  final List<Widget> children;

  /// `null` thì không có mũi tên.
  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s5, AppSpace.s1, AppSpace.s2),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(header: true, child: Text(title, style: AppTypography.titleSm)),
                    Text(subtitle, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
                  ],
                ),
              ),
              if (onSeeAll != null)
                IconButton(
                  onPressed: onSeeAll,
                  tooltip: context.l10n.suggestSeeAll(title),
                  icon: Icon(AppIcons.arrowRight, color: AppColors.textPrimary),
                ),
            ],
          ),
        ),
        // Thẻ tự cao theo chữ, không đặt chiều cao cố định để chữ 130% không tràn.
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, spacing: AppSpace.s3, children: children),
        ),
      ],
    );
  }
}

class _PlaceCard extends StatelessWidget {
  const _PlaceCard({
    super.key,
    required this.suggestion,
    required this.address,
    required this.dayNumber,
    required this.onAdd,
  });

  final SuggestedPlace suggestion;

  /// `null` thì không có dòng địa chỉ.
  final String? address;
  final int dayNumber;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final place = suggestion.place;
    final distance = switch (suggestion.distanceMeters) {
      null => null,
      final meters when meters < 1000 => '$meters m',
      final meters => km(meters),
    };
    final rating = place.rating;
    final muted = AppTypography.bodySm.copyWith(color: AppColors.textSecondary);
    return SizedBox(
      width: _placeWidth,
      child: Stack(
        children: [
          MergeSemantics(
            child: Semantics(
              button: true,
              child: InkWell(
                borderRadius: BorderRadius.circular(AppRadius.md),
                onTap: () => ProviderScope.containerOf(
                  context,
                  listen: false,
                ).read(communityNavigatorProvider).openPlace(context, placeId: place.id, name: place.name),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _Photo(
                      width: _placeWidth,
                      height: _placePhotoHeight,
                      child: _placePhoto(context, suggestion.photoUrl, place.type),
                    ),
                    const SizedBox(height: AppSpace.s2),
                    Text(place.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppTypography.titleMd),
                    if (rating != null || distance != null)
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: AppSpace.s1,
                        children: [
                          if (rating != null) ...[
                            Icon(
                              AppIcons.starFill,
                              size: 14,
                              color: AppColors.warning,
                              semanticLabel: context.l10n.stayRatingLabel,
                            ),
                            Text(
                              rating.toStringAsFixed(1),
                              style: AppTypography.bodySm.copyWith(fontWeight: FontWeight.w700),
                            ),
                            if (place.ratingCount case final count?) Text('(${money(count).split(' ').first})', style: muted),
                            if (distance != null) ExcludeSemantics(child: Text('·', style: muted)),
                          ],
                          if (distance != null) Text(distance, style: muted),
                        ],
                      ),
                    if (address case final text?)
                      Text(
                        text,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.captionSm.copyWith(color: AppColors.textSecondary),
                      ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: 0,
            right: 0,
            child: IconButton(
              onPressed: onAdd,
              tooltip: context.l10n.suggestAddToDay(place.name, dayNumber),
              // Vòng tròn nhìn thấy 32dp, vùng chạm vẫn 48dp.
              icon: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppOverlay.photoWhite.withValues(alpha: 0.9),
                  shape: BoxShape.circle,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpace.s1),
                  child: Icon(AppIcons.plus, size: 24, color: AppOverlay.photoInk),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static Widget _placePhoto(BuildContext context, Uri? url, ActivityKind type) {
    final fallback = Center(
      child: Icon(
        type == ActivityKind.dining ? AppIcons.forkKnife : AppIcons.mapPin,
        size: 32,
        color: AppColors.primary,
      ),
    );
    if (url == null) return fallback;
    return Image.network(
      url.toString(),
      fit: BoxFit.cover,
      cacheWidth: (_placeWidth * MediaQuery.devicePixelRatioOf(context)).round(),
      excludeFromSemantics: true,
      // Bắt buộc có: thiếu thì lỗi tải ảnh, có chứa URL ký, rơi vào nhật ký gỡ lỗi.
      errorBuilder: (_, _, _) => fallback,
    );
  }
}

class _TripCard extends StatelessWidget {
  const _TripCard({super.key, required this.post, required this.city});

  final SharedTripPost post;

  /// Điểm đến của ngày đang xem: chuyến nằm trong dải vì có đi qua nơi này.
  final String city;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final trip = post.trip;
    final at = trip.publishedAt.toLocal();
    final date = '${'${at.day}'.padLeft(2, '0')}/${'${at.month}'.padLeft(2, '0')}/${at.year}';
    final muted = AppTypography.bodySm.copyWith(color: AppColors.textSecondary);
    // Máy chủ chưa có ảnh của chuyến: dùng ảnh điểm đến có sẵn, không có thì khung biểu tượng.
    final cityPhoto = PlaceImage.photoKeyOf(city);
    return SizedBox(
      width: _tripWidth,
      child: MergeSemantics(
        child: Semantics(
          button: true,
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadius.md),
            onTap: () => ProviderScope.containerOf(
              context,
              listen: false,
            ).read(communityNavigatorProvider).openPost(context, post),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Photo(
                  width: _tripWidth,
                  height: _tripPhotoHeight,
                  child: ExcludeSemantics(
                    child: switch (trip.photos.firstOrNull) {
                      final photo? => CommunityImage(photo: photo),
                      null when cityPhoto != null => PlacePhoto(name: cityPhoto),
                      null => Center(child: Icon(AppIcons.mapPin, size: 32, color: AppColors.primary)),
                    },
                  ),
                ),
                const SizedBox(height: AppSpace.s2),
                Text(trip.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.titleMd),
                if (trip.caption case final caption? when caption.isNotEmpty)
                  Text(caption, maxLines: 2, overflow: TextOverflow.ellipsis, style: muted),
                const SizedBox(height: AppSpace.s1),
                Wrap(
                  spacing: AppSpace.s3,
                  children: [
                    _fact(AppIcons.calendar, l10n.suggestTripDays(trip.dayCount), muted),
                    if (trip.travelerCount case final people?)
                      _fact(AppIcons.users, l10n.suggestTripPeople(people), muted),
                  ],
                ),
                const SizedBox(height: AppSpace.s2),
                Row(
                  children: [
                    CommunityAvatar(name: trip.author.displayName, photo: trip.author.avatar, size: 32),
                    const SizedBox(width: AppSpace.s2),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            trip.author.displayName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.bodySm.copyWith(fontWeight: FontWeight.w700),
                          ),
                          Text(
                            l10n.suggestTripShared(date),
                            style: AppTypography.captionSm.copyWith(color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static Widget _fact(IconData icon, String text, TextStyle style) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 16, color: AppColors.textSecondary),
      const SizedBox(width: AppSpace.s1),
      Text(text, style: style),
    ],
  );
}

class _Photo extends StatelessWidget {
  const _Photo({required this.width, required this.height, required this.child});

  final double width;
  final double height;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(color: AppColors.primaryContainer, borderRadius: BorderRadius.circular(AppRadius.md)),
    child: child,
  );
}
