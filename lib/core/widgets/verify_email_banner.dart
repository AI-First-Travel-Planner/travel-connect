import 'package:flutter/material.dart';

import '../design_system/tokens/app_dimens.dart';
import '../l10n/strings.dart';
import 'app_widgets.dart';

/// Dải nhắc xác minh email dùng chung cho RD-11 và RD-39 (RD-72d). Chỉ là giao diện:
/// màn đọc trạng thái và hàm gửi lại từ `AccountScope`. Không có nút đóng (page spec).
class VerifyEmailBanner extends StatelessWidget {
  const VerifyEmailBanner({super.key, required this.busy, required this.onResend});

  /// Đang gửi lại hoặc đang đọc lại trạng thái: nút chờ, bấm không gọi.
  final bool busy;
  final VoidCallback onResend;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        const AppBanner(text: L10n.settingsVerifyBanner, tone: AppBannerTone.warning),
        const SizedBox(height: AppSpace.s2),
        AppButton(
          label: L10n.settingsResendEmail,
          variant: AppButtonVariant.secondary,
          icon: Icons.mail_outline,
          busy: busy,
          onPressed: onResend,
        ),
      ],
    );
  }
}
