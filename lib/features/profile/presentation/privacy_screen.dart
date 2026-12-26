import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/launch_store.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/widgets/app_widgets.dart';
import '../state/notification_settings_controller.dart';
import 'account_delete_screen.dart';
import 'notifications_settings_screen.dart';
import 'text_page_screen.dart';

/// Quyền riêng tư (RD-47 a–d): lựa chọn dữ liệu, quyền trên điện thoại, văn bản
/// và tài khoản. Prototype: `spikes/design/man-47.js` (`SCREEN.privacy`).
class PrivacyScreen extends ConsumerStatefulWidget {
  const PrivacyScreen({super.key});

  @override
  ConsumerState<PrivacyScreen> createState() => _PrivacyScreenState();
}

class _PrivacyScreenState extends ConsumerState<PrivacyScreen> {
  LaunchStore? _launch;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _launch = LaunchScope.maybeOf(context)?.store;
  }

  void _save() => LaunchScope.maybeOf(context)?.onChanged?.call();

  void _refresh() {
    if (mounted) setState(() {});
  }

  void _notice(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  void _open(Widget screen) {
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => screen))
        .then((_) => _refresh());
  }

  void _toggleBug(bool value) {
    _launch?.sendBugReports = value;
    _save();
    _refresh();
    _notice(value ? L10n.privacyBugOn : L10n.privacyBugOff);
  }

  void _toggleGoogle(bool value) {
    _launch?.shareOnGoogle = value;
    _save();
    _refresh();
    _notice(value ? L10n.privacyGoogleOn : L10n.privacyGoogleOff);
  }

  void _toggleMemory(bool value) {
    final store = _launch;
    if (store == null) return;
    final was = List.of(store.aiNotes);
    store.aiMemory = value;
    if (!value) store.aiNotes.clear();
    _save();
    _refresh();
    if (!value && was.isNotEmpty) _notice(L10n.privacyAiMemoryOff);
  }

  Future<void> _openLocation() async {
    final store = _launch;
    if (store == null) return;
    await showAppSheet<void>(
      context: context,
      child: _LocationSheet(
        store: store,
        onChanged: () {
          _save();
          _refresh();
        },
        onStopped: () => _notice(L10n.privacyLocationStopped),
        onAllowed: () => _notice(L10n.privacyLocationAllowed),
      ),
    );
  }

  String get _locationLabel {
    final store = _launch;
    if (store == null || !store.locationOn) return L10n.privacyLocationOff;
    return store.locationBackground ? L10n.privacyLocationAlways : L10n.privacyLocationWhileUsing;
  }

  @override
  Widget build(BuildContext context) {
    final launch = _launch;
    // Chưa đọc được thì không có nhãn, không đoán bật hay tắt (TASK-102 FR-T102-4).
    final pushLabel = switch (ref.watch(notificationSettingsControllerProvider)) {
      AsyncData(:final value) => value.settings.anyOn ? L10n.privacyNotificationsOn : L10n.privacyNotificationsOff,
      _ => null,
    };
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            AppHeader(title: L10n.privacyTitle, onBack: () => Navigator.of(context).maybePop()),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(bottom: AppSpace.s6),
                children: [
                  const AppSection(title: L10n.privacyYourChoices),
                  _Group(children: [
                    AppSwitchRow(
                      icon: Icons.warning_amber_rounded,
                      title: L10n.privacyBugReports,
                      subtitle: L10n.privacyBugReportsSub,
                      value: launch?.sendBugReports ?? false,
                      onChanged: _toggleBug,
                    ),
                    AppSwitchRow(
                      icon: Icons.psychology_outlined,
                      title: L10n.privacyAiMemory,
                      subtitle: L10n.privacyAiMemorySub,
                      value: launch?.aiMemory ?? false,
                      onChanged: _toggleMemory,
                    ),
                    if (launch?.aiMemory ?? false)
                      AppRowLayout(
                        icon: Icons.description_outlined,
                        onTap: () => _open(const AiMemoryScreen()),
                        title: Text(L10n.privacyAiNotes, style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary)),
                        trailing: [
                          Text(
                            launch == null || launch.aiNotes.isEmpty ? L10n.privacyAiNotesNone : '${launch.aiNotes.length}',
                            style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                          ),
                          Icon(Icons.chevron_right, size: 20, color: AppColors.textMuted),
                        ],
                      ),
                    AppSwitchRow(
                      icon: Icons.manage_search,
                      title: L10n.privacyGoogle,
                      subtitle: L10n.privacyGoogleSub,
                      value: launch?.shareOnGoogle ?? false,
                      onChanged: _toggleGoogle,
                    ),
                  ]),
                  const AppSection(title: L10n.privacyDevicePermissions),
                  _Group(children: [
                    AppRowLayout(
                      icon: Icons.my_location,
                      onTap: _openLocation,
                      title: Text(L10n.privacyLocation, style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary)),
                      trailing: [
                        Text(
                          _locationLabel,
                          style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                        ),
                        Icon(Icons.chevron_right, size: 20, color: AppColors.textMuted),
                      ],
                    ),
                    AppRowLayout(
                      icon: Icons.notifications_none,
                      onTap: () => _open(const NotificationsSettingsScreen()),
                      title: Text(L10n.settingsNotifications, style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary)),
                      trailing: [
                        if (pushLabel != null)
                          Text(pushLabel, style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
                        Icon(Icons.chevron_right, size: 20, color: AppColors.textMuted),
                      ],
                    ),
                  ]),
                  const AppSection(title: L10n.privacyTexts),
                  _Group(children: [
                    AppRowLayout(
                      icon: Icons.verified_user_outlined,
                      onTap: () => _open(const TextPageScreen(kind: TextPageKind.policy)),
                      title: Text(L10n.privacyPolicy, style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary)),
                      trailing: [Icon(Icons.chevron_right, size: 20, color: AppColors.textMuted)],
                    ),
                    AppRowLayout(
                      icon: Icons.description_outlined,
                      onTap: () => _open(const TextPageScreen(kind: TextPageKind.terms)),
                      title: Text(L10n.privacyTerms, style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary)),
                      trailing: [Icon(Icons.chevron_right, size: 20, color: AppColors.textMuted)],
                    ),
                    AppRowLayout(
                      icon: Icons.delete_outline,
                      iconColor: AppColors.error,
                      onTap: () => _open(const AccountDeleteScreen()),
                      title: Text(
                        L10n.settingsDeleteAccount,
                        style: AppTypography.bodyMd.copyWith(color: AppColors.error),
                      ),
                      trailing: [Icon(Icons.chevron_right, size: 20, color: AppColors.textMuted)],
                    ),
                  ]),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tấm chọn quyền vị trí (RD-47 d): chỉ là lựa chọn giao diện, không theo dõi GPS.
class _LocationSheet extends StatelessWidget {
  const _LocationSheet({required this.store, required this.onChanged, required this.onStopped, required this.onAllowed});

  final LaunchStore store;
  final VoidCallback onChanged;
  final VoidCallback onStopped;
  final VoidCallback onAllowed;

  @override
  Widget build(BuildContext context) {
    final on = store.locationOn;
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s3, AppSpace.s5, AppSpace.s5),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(L10n.privacyLocationTitle, style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary)),
          const SizedBox(height: AppSpace.s2),
          Text(L10n.privacyLocationBody, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
          const SizedBox(height: AppSpace.s3),
          if (on) ...[
            AppSwitchRow(
              title: L10n.privacyLocationBackground,
              subtitle: L10n.privacyLocationBackgroundSub,
              value: store.locationBackground,
              onChanged: (value) {
                store.locationBackground = value;
                onChanged();
              },
            ),
            const SizedBox(height: AppSpace.s2),
            AppButton(
              label: L10n.privacyLocationStop,
              variant: AppButtonVariant.tonal,
              block: true,
              onPressed: () {
                store
                  ..locationOn = false
                  ..locationBackground = false;
                onChanged();
                Navigator.of(context).pop();
                onStopped();
              },
            ),
          ] else
            AppButton(
              label: L10n.privacyLocationAllow,
              block: true,
              onPressed: () {
                store
                  ..locationOn = true
                  ..locationBackground = false;
                onChanged();
                Navigator.of(context).pop();
                onAllowed();
              },
            ),
        ],
      ),
    );
  }
}

/// La Cà đang nhớ (RD-47 c): danh sách điều AI nhớ, xoá từng điều.
class AiMemoryScreen extends StatefulWidget {
  const AiMemoryScreen({super.key});

  @override
  State<AiMemoryScreen> createState() => _AiMemoryScreenState();
}

class _AiMemoryScreenState extends State<AiMemoryScreen> {
  void _forget(int index) {
    final scope = LaunchScope.maybeOf(context);
    final store = scope?.store;
    if (store == null) return;
    final note = store.aiNotes[index];
    setState(() => store.aiNotes.removeAt(index));
    scope?.onChanged?.call();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text('${L10n.privacyForgot}$note'),
        action: SnackBarAction(
          label: L10n.undo,
          onPressed: () {
            setState(() => store.aiNotes.insert(index, note));
            scope?.onChanged?.call();
          },
        ),
      ));
  }

  @override
  Widget build(BuildContext context) {
    final store = LaunchScope.of(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            AppHeader(title: L10n.privacyAiNotesTitle, onBack: () => Navigator.of(context).maybePop()),
            Expanded(
              child: store.aiNotes.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(AppSpace.s5),
                      child: Text(L10n.privacyAiNotesEmpty, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(AppSize.layoutGutter, 0, AppSize.layoutGutter, AppSpace.s6),
                      itemCount: store.aiNotes.length,
                      separatorBuilder: (_, _) => const SizedBox(height: AppSpace.s2),
                      itemBuilder: (context, i) {
                        final note = store.aiNotes[i];
                        return AppRowLayout(
                          title: Text(note, style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary)),
                          trailing: [
                            AppIconButton(
                              icon: Icons.delete_outline,
                              label: '${L10n.privacyForget}$note',
                              onPressed: () => _forget(i),
                            ),
                          ],
                        );
                      },
                    ),
            ),
          ],
        ),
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
