import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/result/failure.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/state_view.dart';
import '../domain/notification_settings.dart';
import '../state/notification_settings_controller.dart';

/// Chọn loại thông báo hiện trên điện thoại (RD-39 e), đọc và lưu qua notification-api §2.6 (TASK-102).
/// Prototype: `spikes/design/man-39.js` (`SCREEN.push39`, `PUSH39`).
class NotificationsSettingsScreen extends ConsumerStatefulWidget {
  const NotificationsSettingsScreen({super.key});

  @override
  ConsumerState<NotificationsSettingsScreen> createState() => _NotificationsSettingsScreenState();
}

class _NotificationsSettingsScreenState extends ConsumerState<NotificationsSettingsScreen> {
  static const _groups = [
    (
      L10n.settingsPushTogether,
      [(NotificationKind.tripChanges, L10n.settingsPushTrip, L10n.settingsPushTripSub)],
    ),
    (
      L10n.settingsPushCommunity,
      [(NotificationKind.community, L10n.settingsPushFollow, L10n.settingsPushFollowSub)],
    ),
  ];

  // Câu báo thuộc riêng màn này: rời màn thì "Thử lại" không còn nằm trên màn khác.
  final _messenger = GlobalKey<ScaffoldMessengerState>();

  static String _message(AppLocalizations l10n, Failure failure) => switch (failure) {
        OfflineFailure() => l10n.stateOfflineMessage,
        ServerFailure() || NetworkFailure() => l10n.stateErrorMessage,
        _ => failure.displayMessage ?? l10n.stateErrorMessage,
      };

  Future<void> _set(NotificationKind kind, bool on) async {
    _messenger.currentState?.hideCurrentSnackBar();
    final failure = await ref.read(notificationSettingsControllerProvider.notifier).setKind(kind, on: on);
    if (failure == null || !mounted) return;
    final l10n = context.l10n;
    _messenger.currentState?.showSnackBar(SnackBar(
      content: Text(_message(l10n, failure)),
      action: SnackBarAction(label: l10n.stateRetry, onPressed: () => _set(kind, on)),
      persist: false,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(notificationSettingsControllerProvider);
    return ScaffoldMessenger(
      key: _messenger,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              AppHeader(title: L10n.settingsNotificationsTitle, onBack: () => Navigator.of(context).maybePop()),
              Expanded(
                child: settings.when(
                  loading: () => const StateView.loading(),
                  error: (error, _) => StateView.failure(
                    error,
                    onRetry: () => ref.read(notificationSettingsControllerProvider.notifier).retry(),
                  ),
                  data: _list,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _list(NotificationSettingsState state) {
    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpace.s6),
      children: [
        for (final (heading, all) in _groups)
          if ([for (final item in all) if (state.settings[item.$1] != null) item] case final items
              when items.isNotEmpty) ...[
            AppSection(title: heading),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: AppSize.layoutGutter),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  for (final (i, (kind, title, subtitle)) in items.indexed) ...[
                    if (i > 0) Divider(height: 1, thickness: 1, color: AppColors.border.withValues(alpha: 0.16)),
                    _PushRow(
                      title: title,
                      subtitle: subtitle,
                      value: state.settings[kind]!,
                      onChanged: state.saving ? null : (on) => _set(kind, on),
                    ),
                  ],
                ],
              ),
            ),
          ],
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSize.layoutGutter, AppSpace.s4, AppSize.layoutGutter, 0),
          child: Text(
            L10n.settingsPushNote,
            style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
          ),
        ),
      ],
    );
  }
}

class _PushRow extends StatelessWidget {
  const _PushRow({required this.title, required this.subtitle, required this.value, required this.onChanged});

  final String title;
  final String subtitle;
  final bool value;

  /// `null` khi đang lưu: cả dòng khoá.
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final onChanged = this.onChanged;
    // Gộp chữ và công tắc để trình đọc màn hình đọc tên kèm bật hay tắt trong một lần.
    return MergeSemantics(
      child: AppRowLayout(
        onTap: onChanged == null ? null : () => onChanged(!value),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title, style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary)),
            Text(subtitle, style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
          ],
        ),
        trailing: [Switch(value: value, onChanged: onChanged)],
      ),
    );
  }
}
