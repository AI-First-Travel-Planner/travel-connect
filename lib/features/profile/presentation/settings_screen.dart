import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/account_scope.dart';
import '../../../app/launch_store.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/shared/push_device/state/push_permission_controller.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/verify_email_banner.dart';
import '../../onboarding/presentation/intro_screen.dart';
import '../domain/my_profile.dart';
import '../state/legal_documents.dart';
import '../state/my_profile_controller.dart';
import 'account_delete_screen.dart';
import 'blocked_people_screen.dart';
import 'notifications_settings_screen.dart';
import 'offline_screen.dart';
import 'privacy_screen.dart';
import 'profile_screen.dart';
import 'sheets/settings_sheets.dart';
import 'widgets/me_avatar.dart';

/// Cài đặt (RD-39): tài khoản và xác minh email, hồ sơ du lịch, ngôn ngữ, tiền
/// tệ, giao diện tối, loại thông báo, dùng khi mất mạng, văn bản pháp lý, đăng xuất.
/// Dòng chưa có máy chủ thì không hiện (TASK-103). Prototype: `spikes/design/man-39.js` (`SCREEN.settings`).
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> with LegalDocumentLinks {
  LaunchStore? _launch;
  String _open = '';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _launch = LaunchScope.maybeOf(context)?.store;
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  void _save() => LaunchScope.maybeOf(context)?.onChanged?.call();

  void _notice(String text) {
    legalNoticeReplaced();
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _openScreen(Widget screen) async {
    leaveLegal();
    await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
    _refresh();
  }

  void _replayGuide() {
    leaveLegal();
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (route) => IntroScreen(
        onFinish: () => Navigator.of(route).pop(),
        onSkip: () => Navigator.of(route).pop(),
      ),
    ));
  }

  void _toggleOpen(String key) => setState(() => _open = _open == key ? '' : key);

  void _pickLanguage(String code) {
    final store = _launch;
    if (store == null || store.language == code) return;
    store.language = code;
    _open = '';
    _save();
    _refresh();
    _notice(L10n.settingsLanguageSavedToast);
  }

  void _pickCurrency(String code) {
    final store = _launch;
    if (store == null || store.currency == code) return;
    store.currency = code;
    _open = '';
    _save();
    _refresh();
    _notice(code == 'VND' ? L10n.settingsCurrencyVndSaved : L10n.settingsCurrencySaved(currencyLabel(code)));
  }

  void _toggleDark(bool value) {
    final store = _launch;
    if (store == null) return;
    store.darkMode = value;
    _save();
    _refresh();
    _notice(L10n.settingsDarkSaved);
  }

  void _toggleAutoTranslate(bool value) {
    final store = _launch;
    if (store == null) return;
    store.autoTranslate = value;
    _save();
    _refresh();
    _notice(value ? L10n.settingsAutoTranslateOn : L10n.settingsAutoTranslateOff);
  }

  Future<void> _openNotifications() async {
    await _openScreen(const NotificationsSettingsScreen());
    if (mounted) await ref.read(pushPermissionControllerProvider.notifier).refresh();
  }

  Future<void> _signOut() async {
    final ok = await showAppDialog(
      context: context,
      title: L10n.settingsSignOutTitle,
      message: L10n.settingsSignOutBody,
      cancel: L10n.settingsSignOutCancel,
      confirm: L10n.settingsSignOut,
      destructive: true,
    );
    if (ok != true || !mounted) return;
    final signOut = LaunchScope.maybeOf(context)?.signOut;
    if (signOut == null) return;
    final navigator = Navigator.of(context, rootNavigator: true);
    final messenger = ScaffoldMessenger.of(context);
    // Đăng xuất xong thì app đóng mọi màn, kể cả hộp chờ này.
    showDialog<void>(context: context, barrierDismissible: false, builder: (_) => const _SigningOutDialog());
    if (await signOut()) return;
    navigator.pop();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text(L10n.settingsSignOutFailed)));
  }

  @override
  Widget build(BuildContext context) {
    final launch = _launch;
    // Có tài khoản từ GET /me thì thẻ và dải nhắc theo backend; chưa có thì thẻ đọc bản lưu trên máy (TASK-018).
    final account = AccountScope.maybeOf(context);
    final verified = account?.verified ?? launch?.verified ?? false;
    final offline = launch?.offline;

    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) leaveLegal();
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              AppHeader(title: L10n.settingsTitle, onBack: () => Navigator.of(context).maybePop()),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.only(bottom: AppSpace.s6),
                  children: [
                    // Tên lấy từ hồ sơ của Trang cá nhân (TASK-027); đang tải hoặc lỗi thì ẩn dòng tên.
                    Consumer(
                      builder: (context, ref, _) {
                        final profile = ref.watch(myProfileControllerProvider);
                        return _AccountCard(
                          name: profile is AsyncData<MyProfile> ? (profile.value.displayName ?? L10n.meUnnamed) : null,
                          photoUrl: profile.value?.avatar?.thumbUrl,
                          email: launch?.email,
                          phone: account?.maskedPhone,
                          google: account?.google ?? launch?.google ?? false,
                          verified: verified,
                        );
                      },
                    ),
                    if (account != null && account.showVerifyBanner)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(AppSize.layoutGutter, AppSpace.s3, AppSize.layoutGutter, 0),
                        child: VerifyEmailBanner(busy: account.busy, onResend: () => account.resend(context)),
                      ),
                    _Group(children: [
                      _Row(
                        icon: Icons.luggage_outlined,
                        title: L10n.settingsTravelProfile,
                        subtitle: L10n.settingsTravelProfileSub,
                        onTap: () => _openScreen(const ProfileScreen()),
                      ),
                    ]),
                    const AppSection(title: L10n.settingsPreferences),
                    _Group(spaced: true, children: [
                      _Row(
                        icon: Icons.translate,
                        title: L10n.settingsLanguage,
                        value: launch == null ? null : languageLabel(launch.language),
                        caret: _open == 'lang' ? Icons.expand_less : Icons.expand_more,
                        onTap: () => _toggleOpen('lang'),
                      ),
                      if (_open == 'lang')
                        _PickOptions(
                          options: [
                            for (final code in L10n.languageCodes) (code, languageLabel(code)),
                          ],
                          current: launch?.language ?? 'vi',
                          onPick: _pickLanguage,
                        ),
                      _SwitchRow(
                        icon: Icons.translate,
                        title: L10n.settingsAutoTranslate,
                        value: launch?.autoTranslate ?? false,
                        onChanged: _toggleAutoTranslate,
                      ),
                      _Row(
                        icon: Icons.paid_outlined,
                        title: L10n.settingsCurrency,
                        value: launch?.currency,
                        caret: _open == 'cur' ? Icons.expand_less : Icons.expand_more,
                        onTap: () => _toggleOpen('cur'),
                      ),
                      if (_open == 'cur')
                        _PickOptions(
                          options: [
                            for (var i = 0; i < L10n.currencyCodes.length; i++)
                              (L10n.currencyCodes[i], '${L10n.currencySymbols[i]}  ${L10n.currencyNames[i]}'),
                          ],
                          current: launch?.currency ?? 'VND',
                          note: L10n.settingsCurrencyNote,
                          onPick: _pickCurrency,
                        ),
                      _SwitchRow(
                        key: const ValueKey('setting-dark'),
                        icon: Icons.dark_mode_outlined,
                        title: L10n.settingsDark,
                        value: launch?.darkMode ?? false,
                        onChanged: _toggleDark,
                      ),
                      _Row(
                        icon: Icons.notifications_none,
                        title: L10n.settingsNotifications,
                        // `null` là đang đọc quyền lần đầu: chưa ghi gì.
                        value: ref.watch(pushPermissionControllerProvider) == false
                            ? L10n.settingsNotificationsOff
                            : null,
                        onTap: _openNotifications,
                      ),
                      _Row(
                        icon: Icons.wifi_off,
                        title: L10n.settingsOffline,
                        value: offline?.on == true ? L10n.settingsOfflineOn : null,
                        onTap: () => _openScreen(const OfflineScreen()),
                      ),
                    ]),
                    const AppSection(title: L10n.settingsSupport),
                    _Group(children: [
                      _Row(
                        icon: Icons.explore_outlined,
                        title: L10n.settingsReplayGuide,
                        onTap: _replayGuide,
                      ),
                      _Row(
                        icon: Icons.lock_outline,
                        title: L10n.settingsPrivacy,
                        onTap: () => _openScreen(const PrivacyScreen()),
                      ),
                      _Row(
                        icon: Icons.block,
                        title: L10n.settingsBlockedPeople,
                        onTap: () => _openScreen(const BlockedPeopleScreen()),
                      ),
                    ]),
                    const AppSection(title: L10n.settingsAccount),
                    _Group(children: [
                      _Row(
                        icon: Icons.logout,
                        title: L10n.settingsSignOut,
                        showCaret: false,
                        onTap: _signOut,
                      ),
                      _Row(
                        icon: Icons.delete_outline,
                        title: L10n.settingsDeleteAccount,
                        destructive: true,
                        onTap: () => _openScreen(const AccountDeleteScreen()),
                      ),
                    ]),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(AppSize.layoutGutter, AppSpace.s5, AppSize.layoutGutter, 0),
                      child: Column(
                        children: [
                          Wrap(
                            alignment: WrapAlignment.center,
                            spacing: AppSpace.s3,
                            children: [
                              _FooterLink(
                                label: L10n.settingsPrivacyPolicy,
                                busy: openingLegal == LegalDocument.privacyPolicy,
                                onTap: () => openLegal(LegalDocument.privacyPolicy),
                              ),
                              _FooterLink(
                                label: L10n.settingsTerms,
                                busy: openingLegal == LegalDocument.terms,
                                onTap: () => openLegal(LegalDocument.terms),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpace.s1),
                          Text(
                            L10n.settingsVersion,
                            style: AppTypography.caption.copyWith(color: AppColors.textMuted),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AccountCard extends StatelessWidget {
  const _AccountCard({
    required this.name,
    required this.photoUrl,
    required this.email,
    required this.phone,
    required this.google,
    required this.verified,
  });

  /// `null` khi hồ sơ đang tải hoặc lỗi: ẩn dòng tên.
  final String? name;
  final String? photoUrl;
  final String? email;

  /// Số dạng che của tài khoản số; hiện thay email.
  final String? phone;
  final bool google;
  final bool verified;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(AppSize.layoutGutter, AppSpace.s3, AppSize.layoutGutter, 0),
      padding: const EdgeInsets.all(AppSpace.s4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          MeAvatar(imageUrl: photoUrl, size: 56, showCamera: false),
          const SizedBox(width: AppSpace.s3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (name case final name?)
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary),
                  ),
                Text(
                  phone ?? email ?? L10n.settingsEmailUnknown,
                  semanticsLabel: phone == null ? null : L10n.settingsPhoneLabel(phone!.substring(phone!.length - 4)),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                ),
                // Chưa biết cả email lẫn số thì cũng chưa biết cách đăng nhập. "Đã xác minh" nói về email.
                if (phone != null || email != null) ...[
                  const SizedBox(height: 2),
                  Wrap(
                    spacing: AppSpace.s2,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        phone != null
                            ? L10n.settingsLoginPhone
                            : google
                                ? L10n.settingsLoginGoogle
                                : L10n.settingsLoginEmail,
                        style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                      ),
                      if (verified && phone == null)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.check_circle, size: 14, color: AppColors.success),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                L10n.settingsVerified,
                                style: AppTypography.caption.copyWith(color: AppColors.success),
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PickOptions extends StatelessWidget {
  const _PickOptions({required this.options, required this.current, required this.onPick, this.note});

  final List<(String, String)> options;
  final String current;
  final ValueChanged<String> onPick;
  final String? note;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpace.s4, 0, AppSpace.s4, AppSpace.s3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: AppSpace.s2,
            runSpacing: AppSpace.s2,
            children: [
              for (final (value, label) in options)
                AppChip(
                  label: label,
                  selected: value == current,
                  onPressed: () => onPick(value),
                ),
            ],
          ),
          if (note != null)
            Padding(
              padding: const EdgeInsets.only(top: AppSpace.s2),
              child: Text(note!, style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
            ),
        ],
      ),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.children, this.spaced = false});

  final List<Widget> children;
  final bool spaced;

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
            if (i > 0 && (!spaced || children[i] is! _PickOptions))
              Divider(height: 1, thickness: 1, color: AppColors.border.withValues(alpha: 0.16)),
            children[i],
          ],
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.icon,
    required this.title,
    this.subtitle,
    this.value,
    this.onTap,
    this.destructive = false,
    this.showCaret = true,
    this.caret,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final String? value;
  final VoidCallback? onTap;
  final bool destructive;
  final bool showCaret;
  final IconData? caret;

  @override
  Widget build(BuildContext context) {
    final fg = destructive ? AppColors.error : AppColors.textPrimary;
    return AppRowLayout(
      icon: icon,
      iconColor: destructive ? AppColors.error : AppColors.textSecondary,
      onTap: onTap,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(title, style: AppTypography.bodyMd.copyWith(color: fg)),
          if (subtitle != null)
            Text(subtitle!, style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
        ],
      ),
      trailing: [
        if (value != null)
          Text(
            value!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.end,
            style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
          ),
        if (showCaret) Icon(caret ?? Icons.chevron_right, size: 20, color: AppColors.textMuted),
      ],
    );
  }
}

class _FooterLink extends StatelessWidget {
  const _FooterLink({required this.label, required this.busy, required this.onTap});

  final String label;

  /// Đang lấy địa chỉ trang: vòng chờ chồng lên chữ để chân trang không xê dịch.
  final bool busy;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSize.touchMin),
        child: Center(
          child: Stack(
            alignment: Alignment.center,
            children: [
              Opacity(
                opacity: busy ? 0.4 : 1,
                child: Text(label, style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
              ),
              if (busy) const SizedBox.square(dimension: 16, child: CircularProgressIndicator(strokeWidth: 2)),
            ],
          ),
        ),
      ),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return AppRowLayout(
      icon: icon,
      onTap: () => onChanged(!value),
      title: Text(title, style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary)),
      trailing: [Switch(value: value, onChanged: onChanged)],
    );
  }
}

/// Hộp chờ khi đang đăng xuất: không đóng được bằng Back hay chạm nền ngoài.
class _SigningOutDialog extends StatelessWidget {
  const _SigningOutDialog();

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: AlertDialog(
        content: Semantics(
          liveRegion: true,
          child: Row(
            children: [
              const SizedBox.square(dimension: 24, child: CircularProgressIndicator(strokeWidth: 2)),
              const SizedBox(width: AppSpace.s4),
              Expanded(child: Text(L10n.settingsSigningOut, style: AppTypography.bodyMd)),
            ],
          ),
        ),
      ),
    );
  }
}
