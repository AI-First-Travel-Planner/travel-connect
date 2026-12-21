import 'package:flutter/material.dart';

import '../../../../app/launch_store.dart';
import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/strings.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../data/account_scope.dart';
import '../../data/account_service.dart';

class VerifyEmailBanner extends StatefulWidget {
  const VerifyEmailBanner({super.key, this.showTitle = false});

  final bool showTitle;

  @override
  State<VerifyEmailBanner> createState() => _VerifyEmailBannerState();
}

class _VerifyEmailBannerState extends State<VerifyEmailBanner> {
  bool _sending = false;

  Future<void> _resend(String email) async {
    final service = AccountScope.maybeOf(context)?.service;
    if (service == null) return;
    setState(() => _sending = true);
    final outcome = await service.sendVerification(email);
    if (!mounted) return;
    setState(() => _sending = false);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(outcome == SendOutcome.sent ? L10n.authResendSuccess : L10n.authResendFailed)));
  }

  @override
  Widget build(BuildContext context) {
    final launch = LaunchScope.maybeOf(context)?.store;
    if (launch == null || launch.verified || launch.google) return const SizedBox.shrink();
    final email = launch.email;
    return Padding(
      padding: EdgeInsets.fromLTRB(AppSize.layoutGutter, widget.showTitle ? 0 : AppSpace.s3, AppSize.layoutGutter, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.showTitle) ...[
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpace.s2),
              child: Text(
                L10n.authVerifyTitle,
                style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary),
              ),
            ),
          ],
          const AppBanner(text: L10n.settingsVerifyBanner, tone: AppBannerTone.warning),
          const SizedBox(height: AppSpace.s2),
          Align(
            alignment: Alignment.centerLeft,
            child: AppButton(
              key: const Key('verify-banner-resend'),
              label: L10n.settingsResendEmail,
              variant: AppButtonVariant.tonal,
              icon: Icons.mail_outline,
              busy: _sending,
              onPressed: email == null ? null : () => _resend(email),
            ),
          ),
        ],
      ),
    );
  }
}
