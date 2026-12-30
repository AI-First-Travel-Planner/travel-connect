import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/launch_store.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/result/failure.dart';
import '../../../core/shared/push_device/state/push_permission_controller.dart';
import '../../../core/widgets/app_mascot.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/state_view.dart';
import '../domain/notification_settings.dart';
import '../state/notification_settings_controller.dart';

/// Chọn loại thông báo hiện trên điện thoại (RD-39 e), đọc và lưu qua notification-api §2.6 (TASK-102).
/// Máy chưa cho phép thông báo thì có khối bật ở trên cùng; công tắc vẫn dùng được (TASK-155).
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

  /// Báo lại lần lưu lỗi gần nhất, tới khi người dùng làm việc khác. Lỗi lưu cần làm tiếp nên thắng câu về quyền.
  VoidCallback? _showUnsaved;

  Future<void> _set(NotificationKind kind, bool on) async {
    _showUnsaved = null;
    _messenger.currentState?.hideCurrentSnackBar();
    final saving = ref.read(notificationSettingsControllerProvider.notifier).setKind(kind, on: on);
    if (on) unawaited(_askOnFirstEnable());
    final failure = await saving;
    if (failure == null || !mounted) return;
    final l10n = context.l10n;
    _showUnsaved = () => _show(SnackBar(
      content: Text(_message(l10n, failure)),
      action: SnackBarAction(label: l10n.stateRetry, onPressed: () => _set(kind, on)),
      persist: false,
    ));
    _showUnsaved!();
  }

  void _show(SnackBar snackBar) => _messenger.currentState
    ?..clearSnackBars()
    ..showSnackBar(snackBar);

  PushPermissionController get _permission => ref.read(pushPermissionControllerProvider.notifier);

  Future<void> _askOnFirstEnable() async {
    if (await _permission.shouldAskOnEnable() && mounted) await _askPermission();
  }

  Future<void> _askPermission() async {
    final allowed = await _permission.request();
    if (allowed == null || !mounted) return;
    final launch = LaunchScope.maybeOf(context);
    if (launch != null && launch.store.notificationsOn != allowed) {
      launch.store.notificationsOn = allowed;
      launch.onChanged?.call();
    }
    if (_showUnsaved case final show?) return show();
    _show(SnackBar(content: Text(allowed ? L10n.noticePermissionOnToast : L10n.noticePermissionOffToast)));
  }

  void _turnOn() {
    _showUnsaved = null;
    _askPermission();
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(notificationSettingsControllerProvider);
    final off = ref.watch(pushPermissionControllerProvider) == false;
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
                  loading: () => _stateView(const StateView.loading(), off: off),
                  error: (error, _) => _stateView(
                    StateView.failure(
                      error,
                      onRetry: () => ref.read(notificationSettingsControllerProvider.notifier).retry(),
                    ),
                    off: off,
                  ),
                  data: (state) => _list(state, off: off),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Quyền của máy không cần mạng: chưa đọc được công tắc thì khối bật thông báo vẫn ở trên.
  Widget _stateView(StateView view, {required bool off}) => Column(
        children: [
          if (off) _PermissionOffCard(onEnable: _turnOn),
          Expanded(child: view),
        ],
      );

  Widget _list(NotificationSettingsState state, {required bool off}) {
    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpace.s6),
      children: [
        if (off) _PermissionOffCard(onEnable: _turnOn),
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

class _PermissionOffCard extends StatelessWidget {
  const _PermissionOffCard({required this.onEnable});

  final VoidCallback onEnable;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(AppSize.layoutGutter, AppSpace.s3, AppSize.layoutGutter, 0),
      padding: const EdgeInsets.all(AppSpace.s4),
      decoration: BoxDecoration(
        color: AppColors.primaryContainer,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const ExcludeSemantics(child: AppMascot(size: 92)),
              const SizedBox(width: AppSpace.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      L10n.settingsPushOffTitle,
                      style: AppTypography.subtitle.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(height: AppSpace.s1),
                    Text(
                      L10n.settingsPushOffBody,
                      style: AppTypography.bodyMd.copyWith(color: AppColors.onPrimaryContainer),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.s3),
          AppButton(label: L10n.noticePermissionTurnOn, onPressed: onEnable),
        ],
      ),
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
