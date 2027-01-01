import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_icons.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/app_spacing.dart' show AppShadows;
import '../../domain/chat_thread.dart';

/// Chân màn cuộc trò chuyện (MASTER `Composer`): ô "Nhắn tin" và nút "Gửi". Enter xuống dòng (TASK-136 §11 A8).
class MessageComposer extends StatelessWidget {
  const MessageComposer({super.key, required this.controller, required this.focusNode, required this.onSend});

  final TextEditingController controller;
  final FocusNode focusNode;

  /// Nhận chữ trong ô; ô đã được xoá trước khi gọi.
  final void Function(String text) onSend;

  void _send() {
    final text = controller.text;
    controller.clear();
    onSend(text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final body = AppTypography.body;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSize.layoutGutter, vertical: AppSpace.s2),
      child: Container(
        padding: const EdgeInsets.only(left: AppSpace.s4, right: AppSpace.s1),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          boxShadow: AppShadows.field,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                focusNode: focusNode,
                minLines: 1,
                maxLines: 4,
                textInputAction: TextInputAction.newline,
                keyboardType: TextInputType.multiline,
                textCapitalization: TextCapitalization.sentences,
                inputFormatters: [LengthLimitingTextInputFormatter(threadTextMax)],
                style: body.copyWith(color: AppColors.textPrimary),
                decoration: InputDecoration(
                  hintText: l10n.chatInputHint,
                  hintStyle: body.copyWith(color: AppColors.textMuted),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  filled: false,
                  contentPadding: const EdgeInsets.symmetric(vertical: AppSpace.s4),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpace.s1),
              child: ValueListenableBuilder(
                valueListenable: controller,
                builder: (context, value, _) => Tooltip(
                  message: l10n.chatSend,
                  excludeFromSemantics: true,
                  child: IconButton(
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.onPrimary,
                      disabledBackgroundColor: AppColors.surfaceVariant,
                      disabledForegroundColor: AppColors.textMuted,
                      minimumSize: const Size(AppSize.touchMin, AppSize.touchMin),
                    ),
                    icon: Icon(AppIcons.paperPlaneTilt, semanticLabel: l10n.chatSend),
                    onPressed: value.text.trim().isEmpty ? null : _send,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
