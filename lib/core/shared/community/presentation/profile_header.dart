import 'package:flutter/material.dart';

import '../../../design_system/tokens/app_colors.dart';
import '../../../design_system/tokens/app_dimens.dart';
import '../../../design_system/tokens/app_typography.dart';

/// Dòng trên cùng của RD-36 và RD-08: "@tên người dùng" cỡ lớn, chưa đặt thì tên hiển thị. Dài hơn một dòng thì nhỏ chữ
/// và xuống dòng, không cắt, vì bạn bè cần gõ đúng tên này.
class ProfileTitle extends StatelessWidget {
  const ProfileTitle({super.key, this.username, this.name, this.onEdit, this.editLabel});

  final String? username;
  final String? name;

  /// Có thì cả dòng là nút, kèm bút.
  final VoidCallback? onEdit;
  final String? editLabel;

  @override
  Widget build(BuildContext context) {
    final text = username == null ? name ?? '' : '@$username';
    final title = LayoutBuilder(
      builder: (context, box) {
        final large = AppTypography.titleLg.copyWith(fontWeight: FontWeight.w700, color: AppColors.textPrimary);
        final painter = TextPainter(
          text: TextSpan(text: text, style: DefaultTextStyle.of(context).style.merge(large)),
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
          maxLines: 1,
        )..layout(maxWidth: box.maxWidth);
        final fits = !painter.didExceedMaxLines;
        painter.dispose();
        final small = AppTypography.bodyLg.copyWith(
          height: large.height,
          fontWeight: large.fontWeight,
          color: large.color,
        );
        return Text(text, style: fits ? large : small);
      },
    );
    final line = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppSize.touchMin),
      child: Row(
        children: [
          Flexible(child: title),
          if (onEdit != null) ...[
            const SizedBox(width: AppSpace.s2),
            Icon(Icons.edit_outlined, size: 20, color: AppColors.textSecondary),
          ],
        ],
      ),
    );
    if (onEdit == null) return line;
    return Semantics(
      container: true,
      button: true,
      label: [text, ?editLabel].join(', '),
      onTap: onEdit,
      excludeSemantics: true,
      child: InkWell(onTap: onEdit, borderRadius: BorderRadius.circular(AppRadius.md), child: line),
    );
  }
}

/// Ảnh đại diện, bên cạnh là tên hiển thị và hàng [details] (hai số, hoặc câu báo riêng tư).
class ProfileIdentity extends StatelessWidget {
  const ProfileIdentity({super.key, required this.avatar, this.name, this.details = const []});

  static const double avatarSize = 92;

  final Widget avatar;

  /// `null` khi dòng trên cùng đã là tên hiển thị.
  final String? name;
  final List<Widget> details;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s2, AppSpace.s4, 0),
      child: Row(
        children: [
          avatar,
          const SizedBox(width: AppSpace.s4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (name case final name?)
                  Text(
                    name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.titleSm.copyWith(color: AppColors.textPrimary),
                  ),
                if (details.isNotEmpty)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final (i, detail) in details.indexed) ...[
                        if (i > 0) const SizedBox(width: AppSpace.s4),
                        Flexible(child: detail),
                      ],
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Một số ở đầu trang: số đậm ở trên, chữ ở dưới. Trình đọc màn hình đọc liền "128 người theo dõi".
class ProfileCount extends StatelessWidget {
  const ProfileCount({super.key, required this.value, required this.unit, this.onTap});

  final int value;
  final String unit;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppSize.touchMin),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$value',
            style: AppTypography.subtitle.copyWith(fontWeight: FontWeight.w700, color: AppColors.textPrimary),
          ),
          Text(unit, style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
        ],
      ),
    );
    return Semantics(
      container: true,
      button: onTap != null,
      label: '$value $unit',
      onTap: onTap,
      excludeSemantics: true,
      child: onTap == null
          ? content
          : InkWell(onTap: onTap, borderRadius: BorderRadius.circular(AppRadius.md), child: content),
    );
  }
}
