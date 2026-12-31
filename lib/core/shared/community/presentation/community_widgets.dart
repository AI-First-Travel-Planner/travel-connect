import 'package:flutter/material.dart';

import '../../../design_system/tokens/app_colors.dart';
import '../../../design_system/tokens/app_icons.dart';
import '../../../design_system/tokens/app_typography.dart';
import '../../../l10n/l10n_context.dart';
import '../../../result/failure.dart';
import '../../../widgets/place_image.dart';
import '../domain/community_models.dart';

/// Ảnh của cộng đồng, từ máy chủ hoặc từ bộ ảnh mẫu.
class CommunityImage extends StatelessWidget {
  const CommunityImage({super.key, required this.photo, this.placeholder});

  final CommunityPhoto photo;

  /// Hiện lúc đang tải và khi tải lỗi; bỏ trống thì chỉ có khung chung khi lỗi.
  final Widget? placeholder;

  @override
  Widget build(BuildContext context) {
    final url = photo.url;
    if (url == null) return PlacePhoto(name: photo.assetKey!);
    return Image.network(
      url,
      fit: BoxFit.cover,
      frameBuilder: switch (placeholder) {
        final waiting? => (_, child, frame, _) => frame == null ? waiting : child,
        null => null,
      },
      errorBuilder: (_, _, _) =>
          placeholder ??
          ColoredBox(
            color: AppColors.surfaceVariant,
            child: Center(child: Icon(Icons.landscape_outlined, color: AppColors.primary)),
          ),
    );
  }
}

/// Ảnh đại diện tròn; chưa có ảnh hoặc ảnh không tải được thì hiện chữ tắt của tên, chưa có tên thì icon người.
class CommunityAvatar extends StatelessWidget {
  const CommunityAvatar({super.key, required this.name, this.photo, this.size = 40});

  final String name;
  final CommunityPhoto? photo;
  final double size;

  @override
  Widget build(BuildContext context) {
    final words = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
    final initials = words.take(2).map((w) => w.characters.first.toUpperCase()).join();
    final fallback = Center(
      // Chữ tắt phóng theo cỡ ảnh, không theo cỡ chữ hệ thống.
      child: SizedBox(
        height: size / 2,
        child: FittedBox(
          child: initials.isEmpty
              ? Icon(AppIcons.navMe, color: AppColors.onPrimaryContainer)
              : Text(
                  initials,
                  textScaler: TextScaler.noScaling,
                  style: AppTypography.label.copyWith(color: AppColors.onPrimaryContainer),
                ),
        ),
      ),
    );
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(color: AppColors.primaryContainer, shape: BoxShape.circle),
        child: switch (photo) {
          CommunityPhoto(:final url?) => Image.network(url, fit: BoxFit.cover, errorBuilder: (_, _, _) => fallback),
          final sample? => CommunityImage(photo: sample),
          null => fallback,
        },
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

/// Messenger ngoài cùng, còn sống khi màn hoặc tấm gọi đã đóng. Lấy trước khi gửi rồi đưa vào [showCommunityFailure].
ScaffoldMessengerState rootMessengerOf(BuildContext context) =>
    context.findRootAncestorStateOfType<ScaffoldMessengerState>() ?? ScaffoldMessenger.of(context);

/// Báo lỗi ở màn đang xem, kể cả khi màn gọi đã đóng hoặc bị che. [root] lấy từ [rootMessengerOf].
void showCommunityFailure(ScaffoldMessengerState root, Failure failure) {
  if (!root.mounted) return;
  visibleMessengerOf(root)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(communityFailureText(root.context, failure))));
}

/// Messenger của `Scaffold` trên cùng. RD-09 và vài tấm có messenger riêng, báo ở [root] thì khuất sau chúng; menu, hộp
/// thoại không có `Scaffold` nên vẫn báo ở màn bên dưới. Màn đang trượt ra thì bỏ qua.
ScaffoldMessengerState visibleMessengerOf(ScaffoldMessengerState root) {
  var top = root;
  void visit(Element element) {
    if (element is StatefulElement && element.state is ScaffoldState && (ModalRoute.of(element)?.isActive ?? true)) {
      top = ScaffoldMessenger.of(element);
    }
    element.visitChildren(visit);
  }

  root.context.visitChildElements(visit);
  return top;
}

/// Câu báo khi một thao tác không xong.
String communityFailureText(BuildContext context, Failure failure) => switch (failure) {
      UnsupportedFailure() => context.l10n.communityUnsupported,
      OfflineFailure() => context.l10n.stateOfflineMessage,
      _ => failure.displayMessage ?? context.l10n.communityActionFailed,
    };
