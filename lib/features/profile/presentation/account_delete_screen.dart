import 'package:flutter/material.dart';

import '../../../app/app_state.dart';
import '../../../app/launch_store.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/widgets/app_widgets.dart';

/// Xoá tài khoản (RD-74 a–d): nói rõ dữ liệu bị xoá, xác nhận hai bước, đang
/// xoá, rồi đóng phiên về màn chào. Prototype: `spikes/design/man-74.js`.
class AccountDeleteScreen extends StatefulWidget {
  const AccountDeleteScreen({super.key, this.hold = const Duration(milliseconds: 1400)});

  final Duration hold;

  @override
  State<AccountDeleteScreen> createState() => _AccountDeleteScreenState();
}

class _AccountDeleteScreenState extends State<AccountDeleteScreen> {
  bool _deleting = false;

  Future<void> _ask() async {
    final messenger = ScaffoldMessenger.of(context);
    final app = AppScope.of(context);
    final launch = LaunchScope.maybeOf(context);
    var deleting = false;
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          Future<void> erase() async {
            setDialogState(() => deleting = true);
            setState(() => _deleting = true);
            await Future<void>.delayed(widget.hold);
            if (!ctx.mounted) return;
            app.wipe();
            Navigator.of(ctx).pop();
            launch?.onSignOut?.call();
            messenger
              ..hideCurrentSnackBar()
              ..showSnackBar(const SnackBar(content: Text(L10n.deleteDone)));
          }

          return AlertDialog(
            title: Text(L10n.deleteAskTitle, style: AppTypography.titleMd),
            content: Text(L10n.deleteAskBody, style: AppTypography.bodySm),
            actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            actions: [
              AppButton(
                label: L10n.cancel,
                variant: AppButtonVariant.text,
                onPressed: deleting ? null : () => Navigator.pop(ctx),
              ),
              AppButton(
                label: deleting ? L10n.deleteDeleting : L10n.deleteConfirm,
                variant: AppButtonVariant.destructive,
                busy: deleting,
                onPressed: deleting ? null : erase,
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final launch = LaunchScope.maybeOf(context)?.store;
    final trips = state.trips.length;
    final lead = state.trips.any((t) => (t.people ?? 0) > 1);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            AppHeader(title: L10n.deleteTitle, onBack: () => Navigator.of(context).maybePop()),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(bottom: AppSpace.s6),
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(AppSize.layoutGutter, 0, AppSize.layoutGutter, AppSpace.s2),
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(text: L10n.deleteIntro, style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary)),
                          TextSpan(
                            text: launch?.email ?? '',
                            style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const AppSection(title: L10n.deleteNow),
                  _Group(children: [
                    _DataRow(icon: Icons.person_outline, title: L10n.deleteAccountRow, sub: L10n.deleteAccountRowSub),
                    _DataRow(
                      icon: Icons.luggage_outlined,
                      title: trips > 0 ? L10n.deleteTripCount(trips) : L10n.deleteTripsRow,
                      sub: lead ? L10n.deleteTripsRowLeadSub : L10n.deleteTripsRowSub,
                    ),
                    _DataRow(icon: Icons.photo_camera_outlined, title: L10n.deletePostsRow, sub: L10n.deletePostsRowSub),
                  ]),
                  const AppSection(title: L10n.deleteCyclic),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSize.layoutGutter),
                    child: Text(
                      L10n.deleteCyclicBody,
                      style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                    ),
                  ),
                  Container(
                    margin: const EdgeInsets.fromLTRB(AppSize.layoutGutter, AppSpace.s4, AppSize.layoutGutter, 0),
                    padding: const EdgeInsets.all(AppSpace.s3),
                    decoration: BoxDecoration(
                      color: AppColors.warningContainer,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.warning_amber_rounded, size: 20, color: AppColors.onWarningContainer),
                        const SizedBox(width: AppSpace.s2),
                        Expanded(
                          child: Text(
                            L10n.deleteWarning,
                            style: AppTypography.bodySm.copyWith(color: AppColors.onWarningContainer),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSize.layoutGutter, AppSpace.s2, AppSize.layoutGutter, AppSpace.s4),
              child: Column(
                children: [
                  AppButton(
                    label: L10n.settingsDeleteAccount,
                    variant: AppButtonVariant.destructive,
                    block: true,
                    busy: _deleting,
                    onPressed: _deleting ? null : _ask,
                  ),
                  const SizedBox(height: AppSpace.s2),
                  AppButton(
                    label: L10n.deleteKeep,
                    variant: AppButtonVariant.text,
                    block: true,
                    onPressed: _deleting ? null : () => Navigator.of(context).maybePop(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DataRow extends StatelessWidget {
  const _DataRow({required this.icon, required this.title, required this.sub});

  final IconData icon;
  final String title;
  final String sub;

  @override
  Widget build(BuildContext context) {
    return AppRowLayout(
      icon: icon,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(title, style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary)),
          Text(sub, style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppSize.layoutGutter),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) Divider(height: 1, thickness: 1, color: AppColors.border.withValues(alpha: 0.16)),
            children[i],
          ],
        ],
      ),
    );
  }
}
