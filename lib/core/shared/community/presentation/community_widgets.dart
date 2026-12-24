import 'package:flutter/material.dart';

import '../../../design_system/tokens/app_colors.dart';
import '../../../design_system/tokens/app_typography.dart';
import '../../../l10n/l10n_context.dart';
import '../../../result/failure.dart';
import '../../../widgets/app_widgets.dart';
import '../../../widgets/place_image.dart';
import '../domain/community_models.dart';

/// Ảnh của cộng đồng, từ máy chủ hoặc từ bộ ảnh mẫu.
class CommunityImage extends StatelessWidget {
  const CommunityImage({super.key, required this.photo});

  final CommunityPhoto photo;

  @override
  Widget build(BuildContext context) {
    final url = photo.url;
    if (url == null) return PlacePhoto(name: photo.assetKey!);
    return Image.network(
      url,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => ColoredBox(
        color: AppColors.surfaceVariant,
        child: Center(child: Icon(Icons.landscape_outlined, color: AppColors.primary)),
      ),
    );
  }
}

/// Ảnh đại diện tròn; chưa có ảnh thì hiện chữ tắt của tên.
class CommunityAvatar extends StatelessWidget {
  const CommunityAvatar({super.key, required this.name, this.photo, this.size = 40});

  final String name;
  final CommunityPhoto? photo;
  final double size;

  @override
  Widget build(BuildContext context) {
    final words = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
    final initials = words.take(2).map((w) => w.characters.first.toUpperCase()).join();
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(color: AppColors.primaryContainer, shape: BoxShape.circle),
        child: photo != null
            ? CommunityImage(photo: photo!)
            : Center(
                // Chữ tắt phóng theo cỡ ảnh, không theo cỡ chữ hệ thống.
                child: SizedBox(
                  height: size / 2,
                  child: FittedBox(
                    child: Text(
                      initials,
                      textScaler: TextScaler.noScaling,
                      style: AppTypography.label.copyWith(color: AppColors.onPrimaryContainer),
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}

/// Báo ngắn, có thể kèm Hoàn tác.
void showCommunitySnack(BuildContext context, String text, {VoidCallback? onUndo}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(text),
      // Có nút thì Flutter mặc định giữ mãi; ở đây hết giờ là thôi Hoàn tác.
      persist: false,
      action: onUndo == null ? null : SnackBarAction(label: context.l10n.communityUndo, onPressed: onUndo),
    ));
}

/// Câu báo khi một thao tác không xong.
String communityFailureText(BuildContext context, Failure failure) => switch (failure) {
      UnsupportedFailure() => context.l10n.communityUnsupported,
      OfflineFailure() => context.l10n.stateOfflineMessage,
      _ => failure.displayMessage ?? context.l10n.communityActionFailed,
    };

/// Hộp thoại "Báo cáo bài này?" dùng ở RD-60, RD-09, RD-10; `true` là đồng ý gửi.
/// Màn bài không hỏi lý do như RD-08l nên gửi `offensive` (TASK-089 §11 Q2).
Future<bool> confirmReportPost(BuildContext context, String authorName) async =>
    await showAppDialog(
      context: context,
      title: context.l10n.communityReportPostTitle,
      message: context.l10n.communityReportPostBody(authorName),
      confirm: context.l10n.communityReport,
      destructive: true,
    ) ??
    false;
