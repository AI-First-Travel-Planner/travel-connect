import 'package:flutter/material.dart';

import '../../../design_system/tokens/app_dimens.dart';
import '../../../design_system/tokens/app_colors.dart';
import '../../../design_system/tokens/app_overlay.dart';
import '../../../design_system/tokens/app_typography.dart';
import '../../../l10n/l10n_context.dart';
import '../../../utils/format.dart';
import '../../../widgets/place_image.dart';
import '../../../widgets/ticket.dart';
import '../domain/community_models.dart';
import 'community_widgets.dart';
import 'trip_photo.dart';

/// Vé một chuyến được chia sẻ, xem khung (RD-08).
class SharedTripTicket extends StatelessWidget {
  const SharedTripTicket({super.key, required this.trip, required this.onTap});

  final SharedTripSummary trip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return TripCover(
      trip: trip,
      size: const Size.square(TicketCard.imageSize),
      radius: AppRadius.md,
      builder: (_, cover) => TicketCard(
        title: trip.title.isEmpty ? l10n.notDetermined : trip.title,
        image: cover,
        onTap: onTap,
        facts: [
          (label: l10n.personTripDays, value: '${trip.dayCount}'),
          (label: l10n.personTripStops, value: '${trip.activityCount}'),
          if (trip.travelerCount case final people?) (label: l10n.personTripPeople, value: '$people'),
        ],
      ),
    );
  }
}

/// Vé đứng của một chuyến được chia sẻ: xem lưới ở RD-08, thẻ ở RD-01, RD-63 và lịch đã lưu.
class SharedTripTicketTile extends StatelessWidget {
  const SharedTripTicketTile({
    super.key,
    required this.trip,
    required this.onTap,
    this.subtitle,
    this.city,
    this.corner,
    this.footer,
    this.serverPhoto = false,
  });

  final SharedTripSummary trip;
  final VoidCallback onTap;

  /// `null` thì ghi số ngày và số điểm dừng.
  final String? subtitle;

  /// Nơi lấy ảnh khi chuyến đi qua nhiều nơi; `null` thì nơi đầu tiên.
  final String? city;
  final Widget? corner;
  final Widget? footer;

  /// Ảnh điểm đến từ máy chủ kèm nút thông tin ảnh, như [SharedTripTicket]. Màn gọi phải nghe
  /// `destinationPhotosProvider`. `false` thì dùng ảnh đóng gói.
  final bool serverPhoto;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return TicketTile(
      title: trip.title.isEmpty ? l10n.notDetermined : trip.title,
      subtitle: subtitle ?? '${l10n.postCardDays(trip.dayCount)} · ${l10n.postCardStops(trip.activityCount)}',
      image: serverPhoto
          ? LayoutBuilder(
              builder: (_, box) => TripCover(
                trip: trip,
                size: box.biggest,
                radius: 0,
                builder: (_, cover) => cover ?? const TicketNoImage(),
              ),
            )
          : _bundledCover(trip, city),
      corner: corner,
      footer: footer,
      onTap: onTap,
    );
  }
}

/// Ảnh của chuyến, không có thì ảnh đóng gói của nơi đến; `null` khi nơi đó chưa có ảnh, không mượn ảnh nơi khác.
Widget? _bundledCover(SharedTripSummary trip, String? city) {
  if (trip.photos.firstOrNull case final photo?) return ExcludeSemantics(child: CommunityImage(photo: photo));
  final key = PlaceImage.photoKeyOf(city ?? trip.destinationNames.firstOrNull ?? '');
  return key == null ? null : ExcludeSemantics(child: PlacePhoto(name: key));
}

/// Ảnh và tên người đăng ở chân vé.
class TicketAuthor extends StatelessWidget {
  const TicketAuthor({super.key, required this.author, this.note});

  final AuthorRef author;
  final String? note;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          CommunityAvatar(name: author.displayName, photo: author.avatar, size: note == null ? 24 : 32),
          const SizedBox(width: AppSpace.s2),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  author.displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodySm.copyWith(color: AppColors.textPrimary),
                ),
                if (note case final note?)
                  Text(note, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppTypography.captionSm.copyWith(color: AppColors.textSecondary)),
              ],
            ),
          ),
        ],
      );
}

/// Ô ảnh kín của một bài check-in khi xem lưới, cao bằng vé bên cạnh (RD-08, RD-36). Thích, bình luận ở trong bài.
class CheckinPhotoTile extends StatelessWidget {
  const CheckinPhotoTile({super.key, required this.post, required this.onTap});

  final CheckinPost post;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final white = AppOverlay.photoWhite;
    return Material(
      color: AppColors.surfaceVariant,
      elevation: AppElevation.card,
      shadowColor: AppColors.textPrimary.withValues(alpha: 0.4),
      borderRadius: BorderRadius.circular(AppRadius.lg),
      clipBehavior: Clip.antiAlias,
      child: MergeSemantics(
        child: Semantics(
          button: true,
          child: Stack(
            fit: StackFit.expand,
            children: [
              ExcludeSemantics(
                child: switch (post.photos.firstOrNull) {
                  final photo? => CommunityImage(photo: photo),
                  null => const TicketNoImage(),
                },
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(AppSpace.s3, AppSpace.s6, AppSpace.s3, AppSpace.s3),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: AppOverlay.scrim,
                      stops: [0, 0.45, 1],
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        post.place.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.label.copyWith(fontWeight: FontWeight.w700, color: white),
                      ),
                      Text(
                        context.l10n.checkinTileDate(dm(post.visitedOn ?? post.publishedAt.toLocal())),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.caption.copyWith(color: white),
                      ),
                    ],
                  ),
                ),
              ),
              Material(type: MaterialType.transparency, child: InkWell(onTap: onTap)),
            ],
          ),
        ),
      ),
    );
  }
}
