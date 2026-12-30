import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_icons.dart';
import '../../../../core/design_system/tokens/app_overlay.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/shared/community/presentation/community_widgets.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../../core/widgets/place_image.dart';
import '../../domain/chat_models.dart';
import '../../state/chat_list_controller.dart';

/// Lề hai bên của RD-03, theo prototype (`.rw03`).
const double chatGutter = AppSpace.s4 + AppSpace.s1;

const double chatAvatarSize = 56;

/// Một dòng của RD-03: ảnh tròn, tên, câu phụ, giờ, số chưa đọc hoặc icon tắt thông báo.
class ChatRow extends StatelessWidget {
  const ChatRow({
    super.key,
    required this.avatar,
    required this.title,
    required this.subtitle,
    this.time,
    this.unreadCount = 0,
    this.muted = false,
    required this.onTap,
  });

  final Widget avatar;
  final String title;
  final String subtitle;
  final String? time;
  final int unreadCount;
  final bool muted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final unread = unreadCount > 0;
    final count = unreadCount >= chatUnreadMax ? '$chatUnreadMax+' : '$unreadCount';
    return Semantics(
      container: true,
      button: true,
      label: [
        title,
        subtitle,
        ?time,
        if (unread) l10n.chatUnreadLabel(count) else if (muted) l10n.chatMuted,
      ].join(', '),
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: AppOverlay.transparent,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 80),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: chatGutter, vertical: 10),
              child: Row(
                children: [
                  SizedBox.square(dimension: chatAvatarSize, child: ClipOval(child: avatar)),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.bodyLg.copyWith(
                            fontWeight: unread ? FontWeight.w700 : FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.bodyMd.copyWith(
                            fontWeight: unread ? FontWeight.w600 : null,
                            color: unread ? AppColors.textPrimary : AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (time case final time?) ...[
                    const SizedBox(width: 14),
                    ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 46),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(time, style: AppTypography.caption.copyWith(color: AppColors.textMuted)),
                          const SizedBox(height: AppSpace.s1),
                          if (unread)
                            _Badge(count)
                          else if (muted)
                            Icon(AppIcons.moonFill, size: 17, color: AppColors.textMuted),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge(this.count);

  final String count;

  @override
  Widget build(BuildContext context) => Container(
        constraints: const BoxConstraints(minWidth: 22, minHeight: 22),
        padding: const EdgeInsets.symmetric(horizontal: 6),
        decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(AppRadius.lg)),
        // Bọc theo chữ, không giãn theo cột.
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: Text(
            count,
            style: AppTypography.caption.copyWith(color: AppColors.onPrimary, fontWeight: FontWeight.w700),
          ),
        ),
      );
}

/// Dòng một cuộc ở danh sách và ở nhóm "Cuộc trò chuyện" của kết quả tìm.
class ConversationRow extends ConsumerWidget {
  const ConversationRow({super.key, required this.conversation, required this.onTap});

  final Conversation conversation;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final last = conversation.lastMessage;
    return ChatRow(
      avatar: _avatar(conversation),
      title: conversation.title,
      subtitle: last == null ? '' : _subtitle(context, last),
      time: last == null ? null : _time(context, last.createdAt.toLocal(), ref.watch(chatClockProvider)()),
      unreadCount: conversation.unreadCount,
      muted: conversation.muted,
      onTap: onTap,
    );
  }

  String _subtitle(BuildContext context, LastMessage last) {
    final l10n = context.l10n;
    if (conversation.kind == ConversationKind.tripGroup) return _said(context, last.senderName, last.preview);
    return last.isMine ? l10n.chatSaid(l10n.chatMe, last.preview) : last.preview;
  }

  static String _time(BuildContext context, DateTime at, DateTime now) =>
      _isSameDay(at, now) ? clock(at.hour * 60 + at.minute) : _day(context, at, now);
}

/// Dòng một tin khớp chữ tìm: ảnh và tên của cuộc, lời nhắn, ngày.
class ChatHitRow extends ConsumerWidget {
  const ChatHitRow({super.key, required this.hit, required this.onTap});

  final ChatSearchHit hit;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ChatRow(
        avatar: _avatar(hit.conversation),
        title: hit.conversation.title,
        subtitle: _said(context, hit.isMine ? context.l10n.chatMe : hit.senderName, hit.text),
        time: _day(context, hit.createdAt.toLocal(), ref.watch(chatClockProvider)()),
        onTap: onTap,
      );
}

/// Cuối danh sách khi còn trang sau, là phần tử cuối nên cuộn gần tới mới dựng và tải tiếp.
class ChatMoreFooter extends StatelessWidget {
  const ChatMoreFooter({super.key, required this.list, this.message, required this.onLoadMore});

  final ChatList<Object> list;

  /// Câu báo trên nút Thử lại khi trang tiếp tải hỏng.
  final String? message;
  final VoidCallback onLoadMore;

  @override
  Widget build(BuildContext context) {
    if (list.moreFailure == null && !list.loadingMore) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) onLoadMore();
      });
    }
    return Padding(
      padding: const EdgeInsets.all(AppSpace.s4),
      child: list.moreFailure == null
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                if (message case final message?)
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                  ),
                AppButton(label: context.l10n.stateRetry, variant: AppButtonVariant.text, onPressed: onLoadMore),
              ],
            ),
    );
  }
}

/// Nhóm dùng ảnh điểm đến theo tên chuyến, không khớp thì ảnh mặc định; nhắn riêng dùng ảnh người kia.
Widget _avatar(Conversation c) => switch (c.kind) {
      ConversationKind.tripGroup => ExcludeSemantics(child: PlaceImage(name: PlaceImage.keyFor(c.title))),
      ConversationKind.direct =>
        CommunityAvatar(name: c.title, photo: c.other?.avatar, size: chatAvatarSize),
    };

/// Tin hệ thống không có người gửi.
String _said(BuildContext context, String sender, String text) =>
    sender.isEmpty ? text : context.l10n.chatSaid(sender, text);

bool _isSameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

String _day(BuildContext context, DateTime at, DateTime now) {
  if (_isSameDay(at, now)) return context.l10n.chatToday;
  if (_isSameDay(at, DateTime(now.year, now.month, now.day - 1))) return context.l10n.chatYesterday;
  return dayMonth(at);
}
