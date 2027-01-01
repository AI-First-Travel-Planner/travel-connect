import 'package:flutter/material.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_icons.dart';
import '../../../../core/l10n/l10n_context.dart';

/// Thao tác với một tin (RD-03h).
enum MessageAction { heart, unheart, reply, copy, recall }

/// Chỗ của một bong bóng trên màn. Danh sách dựng lại dòng đó thì bong bóng mới tự gắn vào đây.
class BubbleAnchor {
  BuildContext? _bubble;

  // Gọi trong `build` của bong bóng.
  void attach(BuildContext bubble) => _bubble = bubble;

  /// `null` là bong bóng không còn trên màn.
  Rect? rectIn(RenderObject ancestor) {
    final bubble = _bubble;
    if (bubble == null || !bubble.mounted) return null;
    final box = bubble.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return null;
    return box.localToGlobal(Offset.zero, ancestor: ancestor) & box.size;
  }
}

/// Menu ngay dưới tin, canh theo bên của tin. Bàn phím đóng làm danh sách dịch thì menu dịch theo.
Future<MessageAction?> showMessageMenu(
  BuildContext context, {
  required BubbleAnchor anchor,
  required bool mine,
  required bool hearted,
  required bool canReply,
  required bool canCopy,
}) async {
  final l10n = context.l10n;
  final overlay = Navigator.of(context).overlay!.context.findRenderObject()! as RenderBox;
  var rect = anchor.rectIn(overlay) ?? Rect.zero;
  Element? menu;
  var open = true;

  // Menu được xếp chỗ trước danh sách trong cùng khung hình, nên so lại sau mỗi khung hình.
  void follow(Duration _) {
    if (!open) return;
    if (menu case final menu?) {
      if (!menu.mounted) return;
      if ((anchor.rectIn(overlay) ?? rect) != rect) menu.markNeedsBuild();
    }
    WidgetsBinding.instance.addPostFrameCallback(follow);
  }

  WidgetsBinding.instance.addPostFrameCallback(follow);
  final picked = await showMenu<MessageAction>(
    context: context,
    positionBuilder: (context, _) {
      menu = context as Element;
      rect = anchor.rectIn(overlay) ?? rect;
      final side = mine ? rect.right : rect.left;
      return RelativeRect.fromLTRB(side, rect.bottom + AppSpace.s1, overlay.size.width - side, 0);
    },
    items: [
      hearted
          ? _item(MessageAction.unheart, AppIcons.heartFill, l10n.chatUnheart)
          : _item(MessageAction.heart, AppIcons.heart, l10n.chatHeart),
      if (canReply) _item(MessageAction.reply, AppIcons.quotes, l10n.commentReply),
      if (canCopy) _item(MessageAction.copy, AppIcons.copy, l10n.chatCopy),
      if (mine) _item(MessageAction.recall, AppIcons.trash, l10n.chatRecall, AppColors.error),
    ],
  );
  open = false;
  return picked;
}

PopupMenuItem<MessageAction> _item(MessageAction action, IconData icon, String label, [Color? color]) => PopupMenuItem(
      value: action,
      child: Row(
        children: [
          Icon(icon, size: 20, color: color ?? AppColors.textSecondary),
          const SizedBox(width: AppSpace.s3),
          Flexible(child: Text(label, style: color == null ? null : TextStyle(color: color))),
        ],
      ),
    );
