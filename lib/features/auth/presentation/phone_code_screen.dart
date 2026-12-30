import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../domain/auth_repository.dart';
import '../domain/identity_client.dart' show PhoneCodeTicket;
import '../domain/phone_number.dart';
import 'widgets/auth_field.dart';
import 'widgets/auth_form_page.dart';
import 'widgets/auth_hero.dart';

/// RD-71j Nhập mã xác minh. Kiểm mã xong thì chạy [afterVerified]; xong cả hai thì đóng với `true`.
///
/// Màn không biết việc sau là gì: màn gọi đưa vào, nên đăng ký và đặt lại mật khẩu dùng chung.
class PhoneCodeScreen extends StatefulWidget {
  const PhoneCodeScreen({
    super.key,
    required this.phoneNumber,
    required this.repository,
    required this.ticket,
    required this.onVerified,
    required this.afterVerified,
    this.now = DateTime.now,
  });

  /// Dạng `+84…`.
  final String phoneNumber;
  final AuthRepository repository;

  /// Lần gửi mã vừa có; `null` khi số đã xác minh từ trước, màn làm thẳng [afterVerified].
  final PhoneCodeTicket? ticket;

  /// Firebase đã nhận mã: từ lúc này có phiên tạm.
  final VoidCallback onVerified;

  /// Việc sau khi đúng mã. Trả lỗi thì màn ở lại và cho thử lại đúng việc này; `null` thì đóng màn.
  final Future<Failure?> Function() afterVerified;

  final DateTime Function() now;

  @override
  State<PhoneCodeScreen> createState() => _PhoneCodeScreenState();
}

class _PhoneCodeScreenState extends State<PhoneCodeScreen> {
  static const _codeLength = 6;

  final _code = TextEditingController();
  Timer? _ticker;
  PhoneCodeTicket? _ticket;
  late DateTime _resendAt;

  late bool _verified = widget.ticket == null;
  late bool _busy = _verified;
  bool _resending = false;

  /// Máy đã tự xác minh số nhưng chưa kiểm xong với Firebase.
  bool _autoReady = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (widget.ticket case final ticket?) {
      _use(ticket);
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) => _finish());
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _code.dispose();
    super.dispose();
  }

  void _use(PhoneCodeTicket ticket) {
    _ticket = ticket;
    _autoReady = false;
    _resendAt = widget.now().add(ticket.resendIn);
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsLeft == 0) timer.cancel();
      setState(() {});
    });
    ticket.autoVerified.then((_) {
      if (!mounted || !identical(ticket, _ticket)) return;
      _autoReady = true;
      _verifyAuto();
    });
  }

  /// Tính theo mốc giờ, không đếm số nhịp: app xuống nền để đọc tin nhắn thì nhịp có thể dừng.
  int get _secondsLeft => math.max(0, (_resendAt.difference(widget.now()).inMilliseconds / 1000).ceil());

  /// Màn đã đóng (kể cả đang trượt ra) thì bỏ: kiểm lúc này sẽ thay phiên mà không ai chờ.
  void _verifyAuto() {
    if (!_autoReady || _resending || ModalRoute.of(context)?.isCurrent == false) return;
    _verify(null);
  }

  void _submit() {
    if (_code.text.length < _codeLength) {
      setState(() => _error = L10n.authCodeIncomplete);
      return;
    }
    _verify(_code.text);
  }

  void _onChanged(String code) {
    setState(() => _error = null);
    if (code.length == _codeLength && (_ticket?.codeSent ?? false)) _verify(code);
  }

  /// [code] trống thì kiểm bằng thông tin máy đã tự xác minh.
  Future<void> _verify(String? code) async {
    if (!mounted || _busy || _resending || _verified) return;
    _start();
    final result = await widget.repository.verifyPhoneCode(widget.phoneNumber, smsCode: code);
    if (!mounted) return;
    switch (result) {
      case Ok():
        widget.onVerified();
        _ticker?.cancel();
        setState(() => _verified = true);
        await _finish();
      case Err(:final failure):
        if (code == null && failure is! OfflineFailure) _autoReady = false;
        setState(() => _busy = false);
        if (code != null && _autoReady) return _verifyAuto();
        _show(failure, () => _verify(code));
    }
  }

  Future<void> _finish() async {
    final failure = await widget.afterVerified();
    if (!mounted) return;
    if (failure == null) {
      Navigator.of(context).pop(true);
      return;
    }
    setState(() => _busy = false);
    _show(failure, _retryFinish);
  }

  void _retryFinish() {
    if (!mounted || _busy) return;
    _start();
    _finish();
  }

  Future<void> _resend() async {
    if (!mounted || _busy || _resending || _verified) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    setState(() {
      _resending = true;
      _error = null;
    });
    final result = await widget.repository.sendPhoneCode(widget.phoneNumber);
    if (!mounted) return;
    setState(() => _resending = false);
    switch (result) {
      case Ok(value: final ticket):
        _code.clear();
        setState(() => _use(ticket));
      case Err(:final failure):
        _show(failure, _resend);
        _verifyAuto();
    }
  }

  void _start() {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    setState(() {
      _busy = true;
      _error = null;
    });
  }

  void _show(Failure failure, VoidCallback retry) {
    if (failure is OfflineFailure) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(context.l10n.stateOfflineMessage),
        action: SnackBarAction(label: L10n.retry, onPressed: retry),
      ));
      return;
    }
    setState(() => _error = failure.displayMessage ?? L10n.authLiveError);
  }

  @override
  Widget build(BuildContext context) {
    final phone = formatPhone(widget.phoneNumber);
    return PopScope(
      canPop: !_busy,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          top: false,
          child: AuthFormPage(
            hero: const AuthHero(title: L10n.authCodeTitle),
            onBack: () => Navigator.of(context).pop(),
            backLocked: _busy,
            fields: [
              Text(
                _verified ? L10n.authCodeVerified(phone) : L10n.authCodeSentTo(phone),
                style: AppTypography.bodyMd.copyWith(height: 22 / 15, color: AppColors.textSecondary),
              ),
              AuthField(
                label: L10n.authCode,
                controller: _code,
                icon: Icons.sms_outlined,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.oneTimeCode],
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(_codeLength),
                ],
                enabled: !_busy && !_verified,
                autofocus: !_verified,
                error: _error,
                onChanged: _onChanged,
              ),
            ],
            actions: [
              if (_verified)
                AuthSubmitButton(label: L10n.retry, onPressed: _retryFinish, loading: _busy)
              else ...[
                AuthSubmitButton(
                  label: L10n.authCodeConfirm,
                  onPressed: (_ticket?.codeSent ?? false) && !_resending ? _submit : null,
                  loading: _busy,
                ),
                const SizedBox(height: 2),
                _resendButton(),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _resendButton() {
    final left = _secondsLeft;
    return TextButton(
      onPressed: left > 0 || _busy || _resending ? null : _resend,
      style: TextButton.styleFrom(
        foregroundColor: AppColors.primary,
        disabledForegroundColor: AppColors.textMuted,
        minimumSize: const Size(0, 48),
        textStyle: AppTypography.bodyMd.copyWith(fontWeight: FontWeight.w700),
      ),
      // Nhãn đọc cố định để trình đọc màn hình không đọc lại từng giây.
      child: Text(
        left > 0 ? L10n.authCodeResendIn(left) : L10n.authCodeResend,
        semanticsLabel: L10n.authCodeResend,
      ),
    );
  }
}
