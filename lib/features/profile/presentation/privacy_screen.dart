import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/launch_store.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/location/location_consent.dart';
import '../../../core/location/location_service.dart';
import '../../../core/widgets/app_widgets.dart';
import '../state/legal_documents.dart';
import '../state/notification_settings_controller.dart';
import 'account_delete_screen.dart';
import 'notifications_settings_screen.dart';

/// Quyền riêng tư (RD-47 a–d): lựa chọn dữ liệu, quyền trên điện thoại, văn bản
/// và tài khoản. Prototype: `spikes/design/man-47.js` (`SCREEN.privacy`).
class PrivacyScreen extends ConsumerStatefulWidget {
  const PrivacyScreen({super.key});

  @override
  ConsumerState<PrivacyScreen> createState() => _PrivacyScreenState();
}

class _PrivacyScreenState extends ConsumerState<PrivacyScreen> with LegalDocumentLinks {
  LaunchStore? _launch;
  late final LocationService _location = ref.read(locationServiceProvider);
  late final AppLifecycleListener _lifecycle;

  /// App đang được dùng vị trí. Quyền chưa đọc xong thì theo cờ, sau đó theo quyền thật.
  late final ValueNotifier<bool> _locationOn = ValueNotifier(ref.read(locationConsentProvider));
  int _locationChecks = 0;
  bool _requestingLocation = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _onResume);
    _checkLocation();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _locationOn.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _launch = LaunchScope.maybeOf(context)?.store;
  }

  void _save() => LaunchScope.maybeOf(context)?.onChanged?.call();

  void _refresh() {
    if (mounted) setState(() {});
  }

  void _notice(String text, {SnackBarAction? action}) {
    legalNoticeReplaced();
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(persist: false, content: Text(text), action: action));
  }

  void _open(Widget screen) {
    leaveLegal();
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

  /// Người dùng có thể thu hồi quyền ở Cài đặt máy rồi quay lại. Hộp quyền bị hệ điều hành huỷ thì plugin không trả lời,
  /// nên về lại app là cho bấm lại.
  void _onResume() {
    _requestingLocation = false;
    _checkLocation();
  }

  /// Đọc quyền thật, không hỏi quyền. Chỉ lần đọc mới nhất được dùng.
  Future<void> _checkLocation() async {
    final check = ++_locationChecks;
    final access = await _location.check();
    if (mounted && check == _locationChecks) _locationOn.value = access == LocationAccess.granted;
  }

  void _openLocation() {
    _checkLocation();
    showAppSheet<void>(
      context: context,
      child: _LocationSheet(on: _locationOn, onAllow: _allowLocation, onStop: _stopLocation),
    );
  }

  Future<void> _allowLocation(BuildContext sheet) async {
    if (_requestingLocation) return;
    _requestingLocation = true;
    final access = await _location.request();
    _requestingLocation = false;
    if (sheet.mounted) _closeSheet(sheet);
    if (!mounted) return;
    // Cờ có thể đã bật sẵn (quyền bị thu hồi rồi cấp lại) nên không chờ cờ đổi.
    _checkLocation();
    switch (access) {
      case LocationAccess.granted:
        _notice(L10n.privacyLocationAllowed);
      case LocationAccess.denied:
        _notice(L10n.privacyLocationNotAllowed);
      case LocationAccess.serviceDisabled:
        _notice(L10n.privacyLocationServiceOff);
      case LocationAccess.deniedForever:
        // Plugin trả giá trị này ngay lúc vừa bị từ chối lần hai, nên không tự đẩy người dùng sang Cài đặt.
        _notice(
          L10n.privacyLocationNotAllowed,
          action: SnackBarAction(label: L10n.privacyLocationOpenSettings, onPressed: _openAppSettings),
        );
    }
  }

  Future<void> _openAppSettings() async {
    final opened = await _location.openAppSettings();
    if (!opened && mounted) _notice(L10n.privacyLocationNotAllowed);
  }

  void _stopLocation(BuildContext sheet) {
    ref.read(locationConsentProvider.notifier).set(false);
    _closeSheet(sheet);
    _notice(L10n.privacyLocationStopped);
  }

  /// Người dùng có thể đã tự đóng tấm; khi đó không đóng nhầm màn phía dưới.
  void _closeSheet(BuildContext sheet) {
    if (ModalRoute.of(sheet)?.isCurrent ?? false) Navigator.of(sheet).pop();
  }

  Widget _legalCaret(LegalDocument document) => openingLegal == document
      ? const SizedBox.square(
          dimension: 20,
          child: Padding(padding: EdgeInsets.all(2), child: CircularProgressIndicator(strokeWidth: 2)),
        )
      : Icon(Icons.chevron_right, size: 20, color: AppColors.textMuted);

  @override
  Widget build(BuildContext context) {
    final launch = _launch;
    ref.listen(locationConsentProvider, (_, on) {
      _locationOn.value = on;
      _checkLocation();
    });
    // Chưa đọc được thì không có nhãn, không đoán bật hay tắt (TASK-102 FR-T102-4).
    final pushLabel = switch (ref.watch(notificationSettingsControllerProvider)) {
      AsyncData(:final value) => value.settings.anyOn ? L10n.privacyNotificationsOn : L10n.privacyNotificationsOff,
      _ => null,
    };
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
                    ]),
                    const AppSection(title: L10n.privacyDevicePermissions),
                    _Group(children: [
                      AppRowLayout(
                        icon: Icons.my_location,
                        onTap: _openLocation,
                        title: Text(L10n.privacyLocation, style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary)),
                        trailing: [
                          ValueListenableBuilder(
                            valueListenable: _locationOn,
                            builder: (_, on, _) => Text(
                              on ? L10n.privacyLocationWhileUsing : L10n.privacyLocationOff,
                              style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                            ),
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
                        onTap: () => openLegal(LegalDocument.privacyPolicy),
                        title: Text(L10n.privacyPolicy, style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary)),
                        trailing: [_legalCaret(LegalDocument.privacyPolicy)],
                      ),
                      AppRowLayout(
                        icon: Icons.description_outlined,
                        onTap: () => openLegal(LegalDocument.terms),
                        title: Text(L10n.privacyTerms, style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary)),
                        trailing: [_legalCaret(LegalDocument.terms)],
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
      ),
    );
  }
}

/// Tấm chọn quyền vị trí (RD-47 d). Hai nút nhận context của tấm để tự đóng tấm.
class _LocationSheet extends StatelessWidget {
  const _LocationSheet({required this.on, required this.onAllow, required this.onStop});

  final ValueListenable<bool> on;
  final ValueChanged<BuildContext> onAllow;
  final ValueChanged<BuildContext> onStop;

  @override
  Widget build(BuildContext context) {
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
          ValueListenableBuilder(
            valueListenable: on,
            builder: (_, on, _) => on
                ? AppButton(
                    label: L10n.privacyLocationStop,
                    variant: AppButtonVariant.tonal,
                    block: true,
                    onPressed: () => onStop(context),
                  )
                : AppButton(
                    label: L10n.privacyLocationAllow,
                    block: true,
                    onPressed: () => onAllow(context),
                  ),
          ),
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
