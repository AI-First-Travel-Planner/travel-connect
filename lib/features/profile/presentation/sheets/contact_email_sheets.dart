import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../app/account_scope.dart';
import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/l10n/strings.dart';
import '../../../../core/result/failure.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_widgets.dart';

/// Email liên hệ của tài khoản số (RD-39r đến RD-39y, TASK-175): tấm Thêm hoặc Đổi, tấm xem, hộp thoại Gỡ.
/// Trả câu cần báo, `null` khi người dùng chỉ đóng hoặc phiên đã hết.
Future<String?> showContactEmail(BuildContext context, ContactEmailActions contact) async {
  var editing = contact.email == null;
  while (true) {
    final next = editing ? await _showForm(context, contact) : await _showDetail(context, contact);
    switch (next) {
      case null:
        return null;
      case _Message(:final text):
        return text;
      case _Edit():
        editing = true;
      case _Detail():
        editing = false;
    }
    if (!context.mounted) return null;
  }
}

/// Đóng một tấm rồi thì làm gì tiếp.
sealed class _Next {
  const _Next();
}

final class _Message extends _Next {
  const _Message(this.text);

  final String text;
}

final class _Edit extends _Next {
  const _Edit();
}

final class _Detail extends _Next {
  const _Detail();
}

Future<_Next?> _showForm(BuildContext context, ContactEmailActions contact) async {
  final next = await _showSheet(context, _FormSheet(contact: contact));
  contact.formClosed();
  return next;
}

Future<_Next?> _showDetail(BuildContext context, ContactEmailActions contact) =>
    _showSheet(context, _DetailSheet(contact: contact));

Future<_Next?> _showSheet(BuildContext context, Widget sheet) => showModalBottomSheet<_Next>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      // Kéo tấm xuống gọi thẳng pop, `PopScope` không chặn được: đang lưu mà kéo thì mất câu báo (BUG-065).
      enableDrag: false,
      // Đệm theo bàn phím bằng context của tấm, để tấm được dựng lại khi bàn phím mở.
      builder: (context) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: sheet,
      ),
    );

/// Phần chung của tấm nhập, tấm xem và hộp thoại: một việc đang chạy, lỗi trên nút, và xét lại khi phía sau vừa lấy
/// lại được phiên.
abstract class _ContactState<T extends StatefulWidget> extends State<T> {
  ContactEmailActions get contact;

  bool busy = false;

  /// Lỗi ngay trên nút.
  Failure? failure;

  /// Người dùng đã bấm nút ở chính lần mở này: chỉ khi đó tấm mới tự đóng (§6 mục 6).
  bool _submitted = false;
  late int _renewals = contact.renewals;

  /// Xong trong lúc màn khác (thông báo, link chia sẻ) đè lên: đóng khi tấm trở về trên cùng.
  VoidCallback? _closeLater;

  /// Việc vừa bấm đã đúng như người dùng muốn chưa, theo tài khoản hiện có.
  bool get satisfied;

  /// Làm xong: đóng và báo.
  void finish(ContactEmailDone done);

  /// Lỗi cần đóng tấm, hoặc đặt ở chỗ khác. `false`: hiện ngay trên nút.
  bool settleFailure(Failure failure);

  @override
  void initState() {
    super.initState();
    contact.addListener(_changed);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Nghe cả lúc tấm trở về trên cùng.
    final onTop = ModalRoute.of(context)?.isCurrent ?? false;
    if (!onTop || _closeLater == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _closeLater?.call();
    });
  }

  @override
  void dispose() {
    contact.removeListener(_changed);
    super.dispose();
  }

  void _changed() {
    if (!mounted) return;
    final renewed = contact.renewals != _renewals;
    _renewals = contact.renewals;
    setState(() {});
    if (!renewed || busy || !_submitted) return;
    if (satisfied) return finish(ContactEmailDone(email: contact.email, verificationSent: contact.lastVerificationSent));
    // Lỗi `4xx` là của chính email vừa gõ: giữ tới khi gõ lại hoặc bấm lại.
    if (failure is! ApiFailure) setState(() => failure = null);
  }

  Future<void> submit(Future<ContactEmailOutcome> Function() action) async {
    if (busy) return;
    setState(() {
      busy = _submitted = true;
      failure = null;
    });
    final outcome = await action();
    if (!mounted) return;
    setState(() => busy = false);
    switch (outcome) {
      case ContactEmailDone():
        finish(outcome);
      case ContactEmailFailed(failure: final failed):
        if (!settleFailure(failed)) setState(() => failure = failed);
      case ContactEmailEnded():
        break;
    }
  }

  /// Đóng đúng tấm này. Đang có màn khác ở trên thì chờ, kẻo đóng nhầm màn đó.
  void close([_Next? next]) {
    final route = ModalRoute.of(context);
    if (route == null || !route.isActive) return;
    if (!route.isCurrent) {
      _closeLater = () => close(next);
      return;
    }
    _closeLater = null;
    Navigator.of(context).pop(next);
  }

  String failureText(Failure failure) => switch (failure) {
        OfflineFailure() => context.l10n.stateOfflineMessage,
        _ => failure.displayMessage ?? context.l10n.stateErrorMessage,
      };

  /// Lỗi đọc được ngay khi hiện, đặt sát trên nút.
  Widget failureLine() {
    final current = failure;
    if (current == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.s3),
      child: _LiveError(failureText(current)),
    );
  }
}

/// Loại tài khoản không có email liên hệ, hoặc email đã bị gỡ ở máy khác: đóng tấm, app đọc lại tài khoản.
bool _gone(Failure failure) =>
    failure is ApiFailure &&
    (failure.code == 'ACCOUNT_CONTACT_EMAIL_NOT_APPLICABLE' || failure.code == 'ACCOUNT_CONTACT_EMAIL_NOT_SET');

/// Tấm "Thêm email liên hệ" hoặc "Đổi email liên hệ".
class _FormSheet extends StatefulWidget {
  const _FormSheet({required this.contact});

  final ContactEmailActions contact;

  @override
  State<_FormSheet> createState() => _FormSheetState();
}

class _FormSheetState extends _ContactState<_FormSheet> {
  /// Cùng luật với ô email ở Đăng ký.
  static final _pattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static const _maxLength = 254;

  @override
  ContactEmailActions get contact => widget.contact;

  late final _adding = contact.email == null;
  late final _input = TextEditingController(text: contact.email);
  String? _inputError;

  String get _email => _input.text.trim();

  @override
  bool get satisfied => _email.toLowerCase() == contact.email?.toLowerCase();

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _save() {
    if (!_pattern.hasMatch(_email)) {
      setState(() => _inputError = L10n.authEmailInvalid);
      return;
    }
    setState(() => _inputError = null);
    submit(() => contact.save(_email));
  }

  @override
  void finish(ContactEmailDone done) => close(switch (done.verificationSent) {
        true => _Message(L10n.contactEmailSentTo(done.email ?? _email)),
        false => const _Detail(),
        null => const _Message(L10n.contactEmailSaved),
      });

  @override
  bool settleFailure(Failure failure) {
    if (failure case ApiFailure(code: 'ACCOUNT_EMAIL_INVALID' || 'ACCOUNT_CONTACT_EMAIL_IN_USE')) {
      setState(() => _inputError = failureText(failure));
      return true;
    }
    if (!_gone(failure)) return false;
    close(_Message(failureText(failure)));
    return true;
  }

  @override
  Widget build(BuildContext context) {
    // Cần phiên mới thì lưu lại đúng email đang có vẫn có ích.
    final ready = _email.isNotEmpty && (!satisfied || contact.needsSession);
    return PopScope(
      canPop: !busy,
      child: _SheetBody(
        title: _adding ? L10n.contactEmailAddTitle : L10n.contactEmailChangeTitle,
        busy: busy,
        footer: [
          const SizedBox(height: AppSpace.s4),
          failureLine(),
          _LiveRegion(
            active: busy,
            child: AppButton(
              label: busy ? L10n.contactEmailSaving : L10n.contactEmailSave,
              block: true,
              busy: busy,
              onPressed: ready ? _save : null,
            ),
          ),
        ],
        children: [
          Text(
            L10n.contactEmailPurpose,
            style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppSpace.s4),
          _LiveRegion(
            active: _inputError != null,
            child: AppField(
              label: L10n.authEmail,
              error: _inputError,
              child: TextField(
                key: const Key('contact-email-field'),
                controller: _input,
                autofocus: true,
                readOnly: busy,
                keyboardType: TextInputType.emailAddress,
                autocorrect: false,
                autofillHints: const [AutofillHints.email],
                inputFormatters: [LengthLimitingTextInputFormatter(_maxLength)],
                onChanged: (_) => setState(() => _inputError = null),
                onSubmitted: (_) {
                  if (ready) _save();
                },
                decoration: InputDecoration(
                  border: InputBorder.none,
                  hintText: L10n.contactEmailHint,
                  icon: Icon(Icons.mail_outline, size: AppMetrics.icon, color: AppColors.textMuted),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpace.s3),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline, size: 20, color: AppColors.textSecondary),
              const SizedBox(width: AppSpace.s2),
              Expanded(
                child: Text(
                  L10n.contactEmailOtherDevices,
                  style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Tấm xem "Email liên hệ".
class _DetailSheet extends StatefulWidget {
  const _DetailSheet({required this.contact});

  final ContactEmailActions contact;

  @override
  State<_DetailSheet> createState() => _DetailSheetState();
}

class _DetailSheetState extends _ContactState<_DetailSheet> {
  @override
  ContactEmailActions get contact => widget.contact;

  /// Email đọc được gần nhất: lúc đang gỡ, đang gửi lại mà tài khoản đã mất email thì vẫn còn chữ để hiện.
  late String _email = contact.email ?? '';
  bool _removing = false;

  // Tấm này không có việc nào để phía sau làm thay.
  @override
  bool get satisfied => false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Nghe `account` mới.
    AccountScope.maybeOf(context);
    _follow();
  }

  /// Email đã mất ở phía sau thì đóng, không báo. Hộp thoại Gỡ còn mở hoặc đang gửi lại thì chờ xong (§6 mục 6).
  void _follow() {
    if (contact.email case final email? when contact.applicable) {
      _email = email;
      return;
    }
    if (busy || _removing) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !busy && !_removing && (contact.email == null || !contact.applicable)) close();
    });
  }

  Future<void> _remove() async {
    setState(() => _removing = true);
    final next = await showDialog<_Next>(
      context: context,
      builder: (_) => _RemoveDialog(contact: contact, email: _email),
    );
    contact.formClosed();
    if (!mounted) return;
    setState(() => _removing = false);
    if (next != null) return close(next);
    _follow();
  }

  @override
  void finish(ContactEmailDone done) =>
      close(_Message(context.l10n.authVerificationResentTo(done.email ?? _email)));

  @override
  bool settleFailure(Failure failure) {
    if (_gone(failure) || failure is ApiFailure && failure.code == 'ACCOUNT_EMAIL_ALREADY_VERIFIED') {
      close(_Message(failureText(failure)));
      return true;
    }
    // Email mất trong lúc gửi lại mà gửi lại cũng lỗi: giờ mới đóng được.
    _follow();
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final verified = contact.verified;
    final notSent = contact.verificationNotSent;
    return PopScope(
      canPop: !busy,
      child: _SheetBody(
        title: L10n.contactEmail,
        busy: busy,
        children: [
          Text(_email, style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w600)),
          const SizedBox(height: AppSpace.s1),
          Text(
            verified ? L10n.settingsVerified : L10n.contactEmailUnverified,
            style: AppTypography.bodySm.copyWith(color: verified ? AppColors.success : AppColors.warning),
          ),
          if (!verified) ...[
            const SizedBox(height: AppSpace.s3),
            Text(
              notSent ? L10n.contactEmailNotSent : L10n.contactEmailVerifyGuide,
              style: AppTypography.bodyMd.copyWith(color: notSent ? AppColors.warning : AppColors.textSecondary),
            ),
            const SizedBox(height: AppSpace.s4),
            failureLine(),
            _LiveRegion(
              active: busy,
              child: AppButton(
                label: busy ? L10n.authSending : L10n.authResendVerification,
                block: true,
                busy: busy,
                onPressed: () => submit(contact.resendVerification),
              ),
            ),
          ],
          const SizedBox(height: AppSpace.s3),
          _ActionRow(
            icon: Icons.edit_outlined,
            label: L10n.contactEmailChange,
            color: AppColors.textPrimary,
            onTap: busy ? null : () => close(const _Edit()),
          ),
          _ActionRow(
            icon: Icons.delete_outline,
            label: L10n.contactEmailRemove,
            color: AppColors.error,
            onTap: busy ? null : _remove,
          ),
        ],
      ),
    );
  }
}

/// Hộp thoại "Gỡ email liên hệ?". Gỡ ngay trong hộp thoại và khoá nó tới khi có phiên mới.
class _RemoveDialog extends StatefulWidget {
  const _RemoveDialog({required this.contact, required this.email});

  final ContactEmailActions contact;
  final String email;

  @override
  State<_RemoveDialog> createState() => _RemoveDialogState();
}

class _RemoveDialogState extends _ContactState<_RemoveDialog> {
  @override
  ContactEmailActions get contact => widget.contact;

  @override
  bool get satisfied => contact.email == null;

  @override
  void finish(ContactEmailDone done) => close(const _Message(L10n.contactEmailRemoved));

  @override
  bool settleFailure(Failure failure) {
    if (!_gone(failure)) return false;
    close(_Message(failureText(failure)));
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !busy,
      child: AlertDialog(
        // Email dài, cỡ chữ lớn: cuộn được, hai nút luôn thấy.
        scrollable: true,
        title: Text(L10n.contactEmailRemoveTitle, style: AppTypography.titleMd),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(L10n.contactEmailRemoveBody(widget.email), style: AppTypography.bodySm),
            if (failure case final failure?) ...[
              const SizedBox(height: AppSpace.s3),
              _LiveError(failureText(failure)),
            ],
          ],
        ),
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        actions: [
          AppButton(label: L10n.cancel, variant: AppButtonVariant.text, onPressed: busy ? null : close),
          _LiveRegion(
            active: busy,
            child: AppButton(
              label: busy ? L10n.contactEmailRemoving : L10n.contactEmailRemoveConfirm,
              variant: AppButtonVariant.destructive,
              busy: busy,
              onPressed: () => submit(contact.remove),
            ),
          ),
        ],
      ),
    );
  }
}

/// Khung tấm: tên, nút X, phần thân cuộn được, phần chân luôn thấy kể cả khi bàn phím mở trên máy nhỏ.
class _SheetBody extends StatelessWidget {
  const _SheetBody({required this.title, required this.busy, required this.children, this.footer = const []});

  final String title;

  /// Đang chạy thì nút X cũng khoá.
  final bool busy;
  final List<Widget> children;
  final List<Widget> footer;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, AppSpace.s2, 20, AppSpace.s5),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: Semantics(header: true, child: Text(title, style: AppTypography.titleMd))),
                AppIconButton(
                  icon: Icons.close,
                  label: L10n.close,
                  onPressed: busy ? null : () => Navigator.of(context).maybePop(),
                ),
              ],
            ),
            const SizedBox(height: AppSpace.s2),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: children,
                ),
              ),
            ),
            ...footer,
          ],
        ),
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({required this.icon, required this.label, required this.color, required this.onTap});

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final shown = onTap == null ? AppColors.textMuted : color;
    return Semantics(
      button: true,
      enabled: onTap != null,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSize.touchMin),
          child: Row(
            children: [
              Icon(icon, size: AppMetrics.icon, color: shown),
              const SizedBox(width: AppSpace.s4),
              Expanded(child: Text(label, style: AppTypography.bodyMd.copyWith(color: shown))),
            ],
          ),
        ),
      ),
    );
  }
}

/// Trình đọc màn hình tự đọc lại phần này khi nó đổi.
class _LiveRegion extends StatelessWidget {
  const _LiveRegion({required this.active, required this.child});

  final bool active;
  final Widget child;

  @override
  Widget build(BuildContext context) => Semantics(liveRegion: active, child: child);
}

class _LiveError extends StatelessWidget {
  const _LiveError(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.warning_amber_rounded, size: 16, color: AppColors.error),
          const SizedBox(width: 6),
          Expanded(child: Text(text, style: AppTypography.bodySm.copyWith(color: AppColors.error))),
        ],
      ),
    );
  }
}
