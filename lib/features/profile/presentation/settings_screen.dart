import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/account_scope.dart';
import '../../../app/launch_store.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/shared/push_device/state/push_permission_controller.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/verify_email_banner.dart';
import '../../notifications/presentation/notifications_screen.dart';
import '../../onboarding/presentation/intro_screen.dart';
import '../domain/my_profile.dart';
import '../state/legal_documents.dart';
import '../state/my_profile_controller.dart';
import 'blocked_people_screen.dart';
import 'notifications_settings_screen.dart';
import 'privacy_screen.dart';
import 'profile_screen.dart';
import 'sheets/contact_email_sheets.dart';
import 'widgets/me_avatar.dart';

/// Cài đặt (RD-39): tài khoản và xác minh email, hồ sơ du lịch, giao diện tối,
/// loại thông báo, lời mời và yêu cầu (mở thẻ ở RD-05), quyền riêng tư, văn bản pháp lý, đăng xuất. Xoá tài khoản nằm ở
/// Quyền riêng tư (RD-47).
/// Danh sách phẳng kiểu Zalo, việc chưa có gom một nhóm hiện mờ (Sang chốt 31/12/2026); làm xong việc nào
/// thì đổi [_SoonRow] thành [_Row] và đưa lên nhóm trên. Không có mục Ngôn ngữ (AC-TK-11.3). Prototype: `spikes/design/man-39.js` (`SCREEN.settings`).
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> with LegalDocumentLinks {
  LaunchStore? _launch;

  @override
  void initState() {
    super.initState();
    // Email liên hệ có thể vừa được xác minh trên trình duyệt (TASK-175).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.getInheritedWidgetOfExactType<AccountScope>()?.contactEmail?.settingsOpened();
    });
  }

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

  void _toggleDark(bool value) {
    final store = _launch;
    if (store == null) return;
    store.darkMode = value;
    _save();
    _refresh();
    _notice(L10n.settingsDarkSaved);
  }

  Future<void> _openContactEmail(ContactEmailActions contact) async {
    leaveLegal();
    final message = await showContactEmail(context, contact);
    if (message != null && mounted) _notice(message);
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

    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) leaveLegal();
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: _lightStatusBar,
        child: Scaffold(
          backgroundColor: AppColors.background,
          body: Column(
            children: [
              _Header(onBack: () => Navigator.of(context).maybePop()),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.only(bottom: AppSpace.s4 + MediaQuery.viewPaddingOf(context).bottom),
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
                        padding: const EdgeInsets.fromLTRB(AppSize.layoutGutter, AppSpace.s2, AppSize.layoutGutter, 0),
                        child: VerifyEmailBanner(busy: account.busy, onResend: () => account.resend(context)),
                      ),
                    _Group(children: [
                      _Row(
                        icon: Icons.luggage_outlined,
                        title: L10n.settingsTravelProfile,
                        onTap: () => _openScreen(const ProfileScreen()),
                      ),
                      // Chỉ tài khoản số điện thoại có email liên hệ (AC-TK-92.1).
                      if (account?.contactEmail case final contact? when contact.applicable)
                        _ContactEmailRow(
                          email: contact.email,
                          verified: contact.verified,
                          onTap: () => _openContactEmail(contact),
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
                        icon: Icons.group_add_outlined,
                        title: L10n.settingsInvitesAndRequests,
                        onTap: () => _openScreen(const NotificationsScreen(initialTab: NotificationsTab.invites)),
                      ),
                      _SwitchRow(
                        key: const ValueKey('setting-dark'),
                        icon: Icons.dark_mode_outlined,
                        title: L10n.settingsDark,
                        value: launch?.darkMode ?? false,
                        onChanged: _toggleDark,
                      ),
                    ]),
                    _Group(children: [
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
                      _Row(
                        icon: Icons.explore_outlined,
                        title: L10n.settingsReplayGuide,
                        onTap: _replayGuide,
                      ),
                    ]),
                    const _Group(children: [
                      _SoonRow(icon: Icons.paid_outlined, title: L10n.settingsCurrency),
                      _SoonRow(icon: Icons.translate, title: L10n.settingsAutoTranslate),
                      _SoonRow(icon: Icons.wifi_off, title: L10n.settingsOffline),
                      _SoonRow(icon: Icons.add_location_alt_outlined, title: L10n.settingsContributePlace),
                      _SoonRow(icon: Icons.feedback_outlined, title: L10n.settingsFeedback),
                    ]),
                    _Group(children: [_SignOutButton(onTap: _signOut)]),
                    const SizedBox(height: AppSpace.s2),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: AppSpace.s4,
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
                    Text(
                      L10n.settingsVersion,
                      textAlign: TextAlign.center,
                      style: AppTypography.captionSm.copyWith(color: AppColors.textMuted),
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

  /// Thanh trên luôn sẫm màu nên chữ thanh trạng thái luôn sáng.
  static const _lightStatusBar = SystemUiOverlayStyle(
    statusBarIconBrightness: Brightness.light,
    statusBarBrightness: Brightness.dark,
  );
}

/// Thanh trên nền xanh; giao diện tối dùng nền thẻ vì màu chính bản tối quá sáng cho cả thanh.
class _Header extends StatelessWidget {
  const _Header({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return ColoredBox(
      color: dark ? AppColors.surface : AppColors.primary,
      child: SafeArea(
        bottom: false,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppMetrics.field),
          child: Row(
            children: [
              const SizedBox(width: AppSpace.s1),
              AppIconButton(icon: Icons.arrow_back, label: L10n.back, onPressed: onBack, onSurface: !dark),
              const SizedBox(width: AppSpace.s1),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    L10n.settingsTitle,
                    style: AppTypography.subtitle.copyWith(
                      fontWeight: FontWeight.w600,
                      color: dark ? AppColors.textPrimary : AppColors.onPrimary,
                    ),
                  ),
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
      padding: const EdgeInsets.symmetric(horizontal: AppSize.layoutGutter, vertical: AppSpace.s3),
      color: AppColors.surface,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          MeAvatar(imageUrl: photoUrl, size: 52, showCamera: false),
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

/// Một nhóm hàng tràn hai mép; dải nền phía trên ngăn với nhóm trước.
class _Group extends StatelessWidget {
  const _Group({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.s2),
      child: Material(
        color: AppColors.surface,
        child: Column(
          children: [
            for (final (i, child) in children.indexed) ...[
              if (i > 0)
                Divider(
                  height: 1,
                  thickness: 1,
                  // Thẳng mép trái của chữ.
                  indent: AppSize.layoutGutter + AppMetrics.icon + AppSpace.s4,
                  color: AppColors.border.withValues(alpha: 0.16),
                ),
              child,
            ],
          ],
        ),
      ),
    );
  }
}

/// Khung một hàng cao 48dp: icon, chữ, phần bên phải.
class _Tile extends StatelessWidget {
  const _Tile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.titleColor,
    required this.trailing,
    this.subtitle,
    this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final Color titleColor;

  /// Dòng dưới tên hàng, một dòng, dài thì cắt "…".
  final String? subtitle;
  final List<Widget> trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSize.touchMin),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSize.layoutGutter),
          child: Row(
            children: [
              Icon(icon, size: AppMetrics.icon, color: iconColor),
              const SizedBox(width: AppSpace.s4),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpace.s1),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: AppTypography.bodyMd.copyWith(color: titleColor)),
                      if (subtitle case final subtitle?)
                        Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: AppSpace.s2),
              ...trailing,
            ],
          ),
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.icon,
    required this.title,
    required this.onTap,
    this.value,
  });

  final IconData icon;
  final String title;
  final String? value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return _Tile(
      icon: icon,
      iconColor: AppColors.primary,
      title: title,
      titleColor: AppColors.textPrimary,
      onTap: onTap,
      trailing: [
        if (value case final value?) ...[
          Text(value, style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
          const SizedBox(width: AppSpace.s1),
        ],
        Icon(Icons.chevron_right, size: 20, color: AppColors.textMuted),
      ],
    );
  }
}

/// "Email liên hệ": chưa có thì như hàng thường, có rồi thì thêm dòng email và nhãn xác minh ở bên phải.
class _ContactEmailRow extends StatelessWidget {
  const _ContactEmailRow({required this.email, required this.verified, required this.onTap});

  final String? email;
  final bool verified;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final email = this.email;
    if (email == null) {
      return _Row(icon: Icons.mail_outline, title: L10n.contactEmail, value: L10n.contactEmailNone, onTap: onTap);
    }
    final status = verified ? L10n.settingsVerified : L10n.contactEmailUnverified;
    return Semantics(
      button: true,
      label: L10n.contactEmailRowLabel(email, status),
      excludeSemantics: true,
      onTap: onTap,
      child: _Tile(
        icon: Icons.mail_outline,
        iconColor: AppColors.primary,
        title: L10n.contactEmail,
        titleColor: AppColors.textPrimary,
        subtitle: email,
        onTap: onTap,
        trailing: [
          Text(
            status,
            style: AppTypography.caption.copyWith(color: verified ? AppColors.success : AppColors.warning),
          ),
          const SizedBox(width: AppSpace.s1),
          Icon(Icons.chevron_right, size: 20, color: AppColors.textMuted),
        ],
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
    return _Tile(
      icon: icon,
      iconColor: AppColors.primary,
      title: title,
      titleColor: AppColors.textPrimary,
      onTap: () => onChanged(!value),
      // Cả hàng đã là vùng chạm 48dp nên công tắc không cần chừa thêm.
      trailing: [
        Switch(value: value, onChanged: onChanged, materialTapTargetSize: MaterialTapTargetSize.shrinkWrap),
      ],
    );
  }
}

/// Việc chưa có: hiện mờ, không bấm được.
class _SoonRow extends StatelessWidget {
  const _SoonRow({required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: false,
      label: title,
      excludeSemantics: true,
      child: _Tile(
        icon: icon,
        iconColor: AppColors.textMuted,
        title: title,
        titleColor: AppColors.textMuted,
        trailing: const [],
      ),
    );
  }
}

/// Nút xám dài cuối danh sách.
class _SignOutButton extends StatelessWidget {
  const _SignOutButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSize.layoutGutter, vertical: AppSpace.s3),
        child: Material(
          color: AppColors.surfaceVariant,
          shape: const StadiumBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AppSize.touchMin, minWidth: double.infinity),
              child: Center(
                heightFactor: 1,
                child: Text(
                  L10n.settingsSignOut,
                  style: AppTypography.label.copyWith(color: AppColors.textPrimary),
                ),
              ),
            ),
          ),
        ),
      ),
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
          widthFactor: 1,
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
