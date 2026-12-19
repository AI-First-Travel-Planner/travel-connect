import 'package:flutter/material.dart';

import '../../../app/launch_store.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/widgets/app_widgets.dart';

/// Chọn loại thông báo hiện trên điện thoại (RD-39 e).
/// Prototype: `spikes/design/man-39.js` (`SCREEN.push39`, `PUSH39`).
class NotificationsSettingsScreen extends StatefulWidget {
  const NotificationsSettingsScreen({super.key, this.onChanged});

  /// Gọi sau mỗi lần bật/tắt để nơi mở lưu lại lựa chọn.
  final VoidCallback? onChanged;

  @override
  State<NotificationsSettingsScreen> createState() => _NotificationsSettingsScreenState();
}

class _NotificationsSettingsScreenState extends State<NotificationsSettingsScreen> {
  static const _groups = [
    (L10n.settingsPushOnTheWay, [
      ('r', L10n.settingsPushReminder, L10n.settingsPushReminderSub),
      ('l', L10n.settingsPushDelay, L10n.settingsPushDelaySub),
    ]),
    (L10n.settingsPushTogether, [
      ('i', L10n.settingsPushInvite, L10n.settingsPushInviteSub),
      ('g', L10n.settingsPushTrip, L10n.settingsPushTripSub),
      ('m', L10n.settingsPushMessage, ''),
    ]),
    (L10n.settingsPushCommunity, [
      ('f', L10n.settingsPushFollow, ''),
    ]),
  ];

  LaunchStore? _launch;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _launch = LaunchScope.maybeOf(context)?.store;
  }

  void _toggle(String kind, bool on) {
    final store = _launch;
    if (store == null) return;
    setState(() {
      if (on) {
        store.pushKinds.add(kind);
      } else {
        store.pushKinds.remove(kind);
      }
    });
    widget.onChanged?.call();
  }

  @override
  Widget build(BuildContext context) {
    final kinds = _launch?.pushKinds ?? LaunchStore.defaultPushKinds;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            AppHeader(title: L10n.settingsNotificationsTitle, onBack: () => Navigator.of(context).maybePop()),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(bottom: AppSpace.s6),
                children: [
                  for (final (heading, items) in _groups) ...[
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
                          for (var i = 0; i < items.length; i++) ...[
                            if (i > 0) Divider(height: 1, thickness: 1, color: AppColors.border.withValues(alpha: 0.16)),
                            _PushRow(
                              title: items[i].$2,
                              subtitle: items[i].$3,
                              value: kinds.contains(items[i].$1),
                              onChanged: (on) => _toggle(items[i].$1, on),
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
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PushRow extends StatelessWidget {
  const _PushRow({required this.title, required this.subtitle, required this.value, required this.onChanged});

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return AppRowLayout(
      onTap: () => onChanged(!value),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(title, style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary)),
          if (subtitle.isNotEmpty)
            Text(subtitle, style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
        ],
      ),
      trailing: [Switch(value: value, onChanged: onChanged)],
    );
  }
}
