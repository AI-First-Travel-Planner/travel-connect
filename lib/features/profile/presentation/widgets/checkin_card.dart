import 'package:flutter/material.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/strings.dart';
import '../../../../core/models/me_content.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/place_image.dart';

/// Bài check-in của mình (`.post` của RD-60 hiện ở Trang cá nhân, RD-36):
/// người đăng, ảnh, tên nơi, điểm và khoảng cách, hàng nút, cảm nghĩ.
class CheckinCard extends StatelessWidget {
  const CheckinCard({
    super.key,
    required this.checkin,
    this.avatarUrl,
    this.avatarName = '',
    this.onPlace,
    this.onLike,
    this.onSave,
    this.liked = false,
    this.saved = false,
  });

  final Checkin checkin;
  /// Ảnh đại diện của mình; `null` hoặc tải lỗi thì hiện chữ tắt của [avatarName] (TASK-171).
  final String? avatarUrl;
  final String avatarName;
  final VoidCallback? onPlace;
  final VoidCallback? onLike;
  final VoidCallback? onSave;
  final bool liked;
  final bool saved;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, AppSpace.s3, 16, AppSpace.s3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _Face(photoUrl: avatarUrl, name: avatarName),
              const SizedBox(width: AppSpace.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(L10n.meYou, style: AppTypography.bodySm.copyWith(fontWeight: FontWeight.w700)),
                    Text(
                      '${L10n.meCheckinKind} · ${dayMonth(checkin.at)}',
                      style: AppTypography.captionSm.copyWith(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.s2),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            child: AspectRatio(
              aspectRatio: 4 / 3,
              child: checkin.photo == null
                  ? ColoredBox(
                      color: AppColors.surfaceVariant,
                      child: Center(child: Icon(Icons.photo_camera_outlined, size: 40, color: AppColors.primary)),
                    )
                  : PlaceImage(name: checkin.photo!),
            ),
          ),
          const SizedBox(height: AppSpace.s2),
          InkWell(
            onTap: onPlace,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(checkin.place, style: AppTypography.body.copyWith(fontWeight: FontWeight.w700)),
                Text(
                  '${checkin.rating > 0 ? '★ ${_rating(checkin.rating)} · ' : ''}${checkin.km} km',
                  style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          Row(
            children: [
              _Act(
                icon: liked ? Icons.favorite : Icons.favorite_border,
                label: L10n.meLike,
                onTap: onLike,
              ),
              _Act(icon: Icons.chat_bubble_outline, label: L10n.meComment, onTap: null),
              _Act(icon: Icons.send_outlined, label: L10n.meShare, onTap: null),
              const Spacer(),
              _Act(
                icon: saved ? Icons.bookmark : Icons.bookmark_border,
                label: L10n.meSave,
                onTap: onSave,
              ),
            ],
          ),
          if (checkin.text.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: AppSpace.s1),
              child: Text(checkin.text, style: AppTypography.bodySm),
            ),
        ],
      ),
    );
  }

  static String _rating(double rating) => rating.toStringAsFixed(1);
}

class _Act extends StatelessWidget {
  const _Act({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppMetrics.pill),
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.s3),
          child: Icon(icon, size: 22, color: AppColors.textPrimary),
        ),
      ),
    );
  }
}

class _Face extends StatelessWidget {
  const _Face({required this.photoUrl, required this.name});

  final String? photoUrl;
  final String name;

  @override
  Widget build(BuildContext context) {
    final initials = name.trim().isEmpty
        ? ''
        : name.trim().split(RegExp(r'\s+')).take(2).map((w) => w.characters.first.toUpperCase()).join();
    final fallback = Center(
      child: Text(
        initials,
        style: AppTypography.bodySm.copyWith(fontWeight: FontWeight.w700, color: AppColors.primary),
      ),
    );
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(color: AppColors.surfaceVariant, shape: BoxShape.circle),
      clipBehavior: Clip.antiAlias,
      child: switch (photoUrl) {
        null => fallback,
        final url => Image.network(
          url,
          fit: BoxFit.cover,
          excludeFromSemantics: true,
          errorBuilder: (_, _, _) => fallback,
        ),
      },
    );
  }
}
