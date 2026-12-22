import 'package:flutter/material.dart';

import '../../../core/l10n/l10n_context.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/network/uuid_v7.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_overlay.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_mascot.dart';
import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../domain/auth_models.dart';
import '../domain/auth_repository.dart';
import 'widgets/auth_field.dart';
import 'widgets/auth_hero.dart';
import 'widgets/google_button.dart';

enum AuthPage { welcome, signup, login, googleConsent, emailConsent }

/// RD-71: màn chào, đăng ký, đăng nhập, chọn tài khoản Google và hoàn tất đăng ký.
class AuthScreen extends StatefulWidget {
  const AuthScreen({
    super.key,
    this.initialPage = AuthPage.welcome,
    required this.repository,
    this.sessionExpired = false,
    this.onGoogle,
    this.onLogin,
    this.onAccount,
    this.onForgotPassword,
    this.onVerifyEmail,
    this.onTerms,
    this.onPrivacy,
  });

  final AuthPage initialPage;
  /// Đăng ký, đăng nhập và Google đi qua Firebase + backend (`account-api.md`).
  final AuthRepository repository;
  final bool sessionExpired;
  final VoidCallback? onGoogle;
  final VoidCallback? onLogin;

  /// Tài khoản vừa đăng nhập (email), để lưu vào phiên.
  final ValueChanged<String>? onAccount;
  final ValueChanged<String>? onForgotPassword;
  /// Trả về true khi người dùng chọn Tiếp tục ở RD-72.
  final Future<bool> Function(String email)? onVerifyEmail;
  final VoidCallback? onTerms;
  final VoidCallback? onPrivacy;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  late AuthPage _page = widget.initialPage;
  late bool _expired = widget.sessionExpired;

  final _username = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _usernameFocus = FocusNode();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();
  final _consentKey = GlobalKey();

  bool _showPassword = false;
  bool _consent = false;
  String _message = '';

  String? _usernameError;
  String? _emailError;
  String? _passwordError;
  String? _consentError;

  String _googleEmail = '';
  String? _googleName;

  /// Email của tài khoản đã có ở IdP nhưng chưa có tài khoản app (trang `emailConsent`).
  String _pendingEmail = '';
  bool _busy = false;

  // Một Idempotency-Key cho mỗi lượt tạo tài khoản app (`POST /account/me`): Thử lại giữ nguyên key (rule 04);
  // đổi tên hay bản điều khoản thì body khác nên sinh key mới.
  String? _accountKey;
  String? _accountKeyBody;

  String _accountKeyFor(String termsVersion, String? displayName) {
    final body = '$termsVersion|${displayName ?? ''}';
    if (_accountKey == null || _accountKeyBody != body) {
      _accountKey = generateUuidV7();
      _accountKeyBody = body;
    }
    return _accountKey!;
  }

  static const _invalidCredential = 'AUTH_IDENTITY_INVALID_CREDENTIAL';

  @override
  void initState() {
    super.initState();
    if (_expired) _page = AuthPage.login;
  }

  @override
  void dispose() {
    _username.dispose();
    _email.dispose();
    _password.dispose();
    _usernameFocus.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  void _go(AuthPage page) {
    // Snackbar của thao tác ở trang cũ (kể cả "Thử lại") không còn nghĩa ở trang mới.
    ScaffoldMessenger.maybeOf(context)?.hideCurrentSnackBar();
    setState(() {
      _page = page;
      _message = '';
      _usernameError = null;
      _emailError = null;
      _passwordError = null;
      _consentError = null;
      _password.clear();
      _showPassword = false;
    });
  }

  void _back() {
    if (_page == AuthPage.welcome) return;
    _go(AuthPage.welcome);
  }

  void _submitSignup() {
    final username = _username.text.trim();
    final email = _email.text.trim();
    final password = _password.text;

    setState(() {
      _usernameError = username.isEmpty ? L10n.authDisplayNameRequired : null;
      _emailError = email.isEmpty
          ? L10n.authEmailRequired
          : !_emailPattern.hasMatch(email)
              ? L10n.authEmailInvalid
              : null;
      _passwordError = password.isEmpty
          ? L10n.authPasswordRequired
          : password.length < 8
              ? L10n.authPasswordShort
              : null;
      _consentError = _consent ? null : L10n.authConsentError;
    });

    final invalid = _usernameError != null ||
        _emailError != null ||
        _passwordError != null ||
        _consentError != null;
    if (invalid) {
      _focusFirstError();
      return;
    }

    // Đóng bàn phím ngay khi gửi: lúc chờ backend (có khi hơn 8 giây) khỏi che màn.
    FocusManager.instance.primaryFocus?.unfocus();
    _registerLive(widget.repository, username, email, password);
  }

  /// Đưa con trỏ vào ô lỗi đầu tiên theo thứ tự trên màn; ô đồng ý không có con trỏ nên chỉ cuộn tới.
  void _focusFirstError() {
    final focus = _usernameError != null
        ? _usernameFocus
        : _emailError != null
            ? _emailFocus
            : _passwordError != null
                ? _passwordFocus
                : null;
    focus?.requestFocus();
    // Chờ khung hình sau để ô lỗi đã dựng lại, rồi mới cuộn (kể cả khi màn đang cuộn xuống dưới).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = focus?.context ?? _consentKey.currentContext;
      if (!mounted || target == null) return;
      Scrollable.ensureVisible(target, alignment: 0.2, duration: const Duration(milliseconds: 200));
    });
  }

  void _submitLogin() {
    final email = _email.text.trim();
    final password = _password.text;

    setState(() {
      _emailError = email.isEmpty ? L10n.authEmailRequired : !_emailPattern.hasMatch(email) ? L10n.authEmailInvalid : null;
      _passwordError = password.isEmpty ? L10n.authPasswordRequired : null;
      _message = '';
    });
    if (_emailError != null || _passwordError != null) return;

    _signInLive(widget.repository, email, password);
  }

  Future<void> _openGoogleSheet() => _googleLive(widget.repository);

  void _completeEmailSignup() {
    final name = _username.text.trim();
    setState(() {
      _usernameError = name.isEmpty ? L10n.authDisplayNameRequired : null;
      _consentError = _consent ? null : L10n.authConsentError;
    });
    if (_usernameError != null || _consentError != null) return;
    _completeEmailLive(widget.repository, name);
  }

  void _completeGoogleSignup() {
    if (!_consent) {
      setState(() => _consentError = L10n.authConsentError);
      return;
    }
    _completeGoogleLive(widget.repository);
  }

  /// Đăng ký thật: `GET /account/legal` lấy phiên bản điều khoản, rồi tạo danh tính và `POST /account/me`.
  /// Backend gửi thư xác minh khi tạo tài khoản (account-api §2.3), nên chỉ cần sang bước xác minh.
  Future<void> _registerLive(AuthRepository repository, String username, String email, String password) async {
    if (!mounted || _busy) return; // "Thử lại" của snackbar cũ có thể chạy sau khi màn đã đóng
    setState(() => _busy = true);
    final legal = await repository.fetchLegal();
    if (legal case Err(failure: final failure)) {
      _endLive(failure, signup: true, retry: () => _registerLive(repository, username, email, password));
      return;
    }
    final termsVersion = (legal as Ok<LegalInfo>).value.termsVersion;
    final created = await repository.registerWithEmail(
      displayName: username,
      email: email,
      password: password,
      termsVersion: termsVersion,
    );
    if (!mounted) return;
    setState(() => _busy = false);
    switch (created) {
      case Ok():
        await _toVerifyEmail(repository, email, password);
      case Err(failure: ApiFailure(code: 'AUTH_IDENTITY_EMAIL_IN_USE')):
        // Lần đăng ký trước có thể mới tạo được danh tính, chưa kịp `POST /account/me`.
        // Mật khẩu vừa nhập đăng nhập được mà backend báo chưa đăng ký thì tạo nốt tài khoản app.
        if (!await _finishHalfCreated(repository, termsVersion, username, email, password)) return;
        await _toVerifyEmail(repository, email, password);
      case Err(failure: final failure):
        _showFailure(failure, signup: true, retry: () => _registerLive(repository, username, email, password));
    }
  }

  /// Trả false khi đã dừng vì lỗi tạo tài khoản app (lỗi đã hiện cho người dùng).
  Future<bool> _finishHalfCreated(
    AuthRepository repository,
    String termsVersion,
    String username,
    String email,
    String password,
  ) async {
    setState(() => _busy = true);
    final signedIn = await repository.signInWithEmail(email: email, password: password);
    if (!mounted) return false;
    if (signedIn case Ok(value: NeedsConsent())) {
      final created = await repository.completeGoogleSignUp(
        termsVersion: termsVersion,
        displayName: username,
        idempotencyKey: _accountKeyFor(termsVersion, username),
      );
      if (!mounted) return false;
      if (created case Err(failure: final failure)) {
        setState(() => _busy = false);
        _showFailure(failure, signup: true, retry: () => _registerLive(repository, username, email, password));
        return false;
      }
    }
    // Sai mật khẩu hay đã có tài khoản đầy đủ: giữ cách cũ, không cho biết email đã dùng.
    setState(() => _busy = false);
    return true;
  }

  Future<void> _toVerifyEmail(AuthRepository repository, String email, String password) async {
    // Rời màn nhập liệu: bỏ focus để bàn phím không mang sang RD-72, màn không có ô nhập.
    FocusManager.instance.primaryFocus?.unfocus();
    // Chỉ giữ mật khẩu trong lần gọi này, không chuyển nó cho route RD-72.
    _email.text = email;
    _go(AuthPage.login);
    final proceed = await widget.onVerifyEmail?.call(email);
    if (mounted && proceed == true) await _signInLive(repository, email, password);
  }

  Future<void> _signInLive(AuthRepository repository, String email, String password) async {
    if (!mounted || _busy) return;
    setState(() => _busy = true);
    final result = await repository.signInWithEmail(email: email, password: password);
    if (!mounted) return;
    setState(() => _busy = false);
    switch (result) {
      case Ok(value: SignedInAccount(account: final account)):
        _expired = false;
        widget.onAccount?.call(account.email ?? email);
        widget.onLogin?.call();
      case Ok(value: NeedsConsent(displayName: final name)):
        // Danh tính đã có ở IdP, chưa có tài khoản app: hỏi tên và đồng ý 18+ rồi tạo (account-api §2.3).
        setState(() {
          _pendingEmail = email;
          if (_username.text.trim().isEmpty && name != null) _username.text = name;
          _consent = false;
          _consentError = null;
          _usernameError = null;
          _message = '';
          _page = AuthPage.emailConsent;
        });
      case Ok():
        setState(() => _message = L10n.authLiveError);
      case Err(failure: final failure):
        _showFailure(failure, retry: () => _signInLive(repository, email, password));
    }
  }

  Future<void> _completeEmailLive(AuthRepository repository, String displayName) async {
    if (!mounted || _busy) return;
    setState(() => _busy = true);
    final legal = await repository.fetchLegal();
    if (legal case Err(failure: final failure)) {
      _endLive(failure, retry: () => _completeEmailLive(repository, displayName));
      return;
    }
    // Cùng `POST /account/me` với nhánh Google; backend bắt buộc displayName cho tài khoản email.
    final termsVersion = (legal as Ok<LegalInfo>).value.termsVersion;
    final created = await repository.completeGoogleSignUp(
      termsVersion: termsVersion,
      displayName: displayName,
      idempotencyKey: _accountKeyFor(termsVersion, displayName),
    );
    if (!mounted) return;
    setState(() => _busy = false);
    switch (created) {
      case Ok(value: final account):
        _expired = false;
        widget.onAccount?.call(account.email ?? _pendingEmail);
        widget.onLogin?.call();
      case Err(failure: final failure):
        _showFailure(failure, retry: () => _completeEmailLive(repository, displayName));
    }
  }

  /// Hộp chọn tài khoản Google do hệ điều hành hiện; không dùng bảng chọn giả.
  Future<void> _googleLive(AuthRepository repository) async {
    if (!mounted || _busy) return;
    setState(() => _busy = true);
    final result = await repository.signInWithGoogle();
    if (!mounted) return;
    setState(() => _busy = false);
    switch (result) {
      case Ok(value: SignedInAccount(account: final account)):
        _expired = false;
        widget.onAccount?.call(account.email ?? '');
        widget.onGoogle?.call();
      case Ok(value: NeedsConsent(email: final email, displayName: final name)):
        setState(() {
          _googleEmail = email ?? '';
          _googleName = name;
          _consent = false;
          _consentError = null;
          _page = AuthPage.googleConsent;
        });
      case Ok():
        break;
      case Err(failure: final failure):
        _showFailure(failure, retry: () => _googleLive(repository));
    }
  }

  Future<void> _completeGoogleLive(AuthRepository repository) async {
    if (!mounted || _busy) return;
    setState(() => _busy = true);
    final legal = await repository.fetchLegal();
    if (legal case Err(failure: final failure)) {
      _endLive(failure, retry: () => _completeGoogleLive(repository));
      return;
    }
    final termsVersion = (legal as Ok<LegalInfo>).value.termsVersion;
    final created = await repository.completeGoogleSignUp(
      termsVersion: termsVersion,
      displayName: _googleName,
      idempotencyKey: _accountKeyFor(termsVersion, _googleName),
    );
    if (!mounted) return;
    setState(() => _busy = false);
    switch (created) {
      case Ok(value: final account):
        _expired = false;
        widget.onAccount?.call(account.email ?? _googleEmail);
        widget.onGoogle?.call();
      case Err(failure: final failure):
        _showFailure(failure, retry: () => _completeGoogleLive(repository));
    }
  }

  void _endLive(Failure failure, {bool signup = false, VoidCallback? retry}) {
    if (!mounted) return;
    setState(() => _busy = false);
    _showFailure(failure, signup: signup, retry: retry);
  }

  /// Lỗi của đường backend: ô form nếu liên quan một ô, còn lại hiện ở dòng thông báo (đăng nhập) hoặc snackbar.
  /// Mất mạng hiện snackbar MSG-NET kèm "Thử lại" gọi lại đúng thao tác (page spec auth-*, MASTER).
  void _showFailure(Failure failure, {bool signup = false, VoidCallback? retry}) {
    if (failure is OfflineFailure) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(
        content: Text(context.l10n.stateOfflineMessage),
        action: retry == null ? null : SnackBarAction(label: L10n.retry, onPressed: retry),
      ));
      return;
    }
    final code = failure is ApiFailure ? failure.code : null;
    final text = code == _invalidCredential
        ? L10n.authWrongCredentials
        : failure.displayMessage ?? L10n.authLiveError;
    if (signup) {
      if (code == 'AUTH_IDENTITY_INVALID_EMAIL') {
        setState(() => _emailError = text);
        return;
      }
      if (code == 'AUTH_IDENTITY_WEAK_PASSWORD') {
        setState(() => _passwordError = text);
        return;
      }
    }
    if (_page == AuthPage.login) {
      setState(() => _message = text);
      return;
    }
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(content: Text(text)));
  }

  void _clear(void Function() clear) {
    if (!mounted) return;
    setState(clear);
  }

  Widget _expiredNotice() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.warningContainer,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.schedule, size: 20, color: AppColors.onWarningContainer),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              L10n.authSessionExpired,
              style: AppTypography.bodySm.copyWith(color: AppColors.onWarningContainer),
            ),
          ),
          TextButton(
            onPressed: () => setState(() => _expired = false),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.primary,
              padding: const EdgeInsets.symmetric(horizontal: 6),
              minimumSize: const Size(0, 40),
              textStyle: AppTypography.bodySm.copyWith(fontWeight: FontWeight.w700),
            ),
            child: const Text(L10n.authLoginAgain),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        top: false,
        child: switch (_page) {
          AuthPage.welcome => _Welcome(
              onGoogle: _openGoogleSheet,
              onSignup: () => _go(AuthPage.signup),
              onLogin: () => _go(AuthPage.login),
              onPrivacy: widget.onPrivacy,
            ),
          AuthPage.signup => _FormPage(
              hero: const AuthHero(title: L10n.authSignup, subtitle: L10n.authSignupSub),
              onBack: _back,
              fields: [
                AuthField(
                  label: L10n.authDisplayName,
                  controller: _username,
                  icon: Icons.person_outline,
                  hint: L10n.authDisplayNameHint,
                  focusNode: _usernameFocus,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  error: _usernameError,
                  onChanged: (_) => _clear(() => _usernameError = null),
                ),
                AuthField(
                  label: L10n.authEmail,
                  controller: _email,
                  icon: Icons.mail_outline,
                  hint: L10n.authEmailHint,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.email],
                  focusNode: _emailFocus,
                  error: _emailError,
                  onChanged: (_) => _clear(() => _emailError = null),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AuthField(
                      label: L10n.authPassword,
                      controller: _password,
                      icon: Icons.lock_outline,
                      obscure: !_showPassword,
                      hint: L10n.authPasswordHint,
                      textInputAction: TextInputAction.done,
                      autofillHints: const [AutofillHints.newPassword],
                      focusNode: _passwordFocus,
                      error: _passwordError,
                      onSubmitted: (_) => _submitSignup(),
                      onChanged: (_) => _clear(() => _passwordError = null),
                      trailing: _EyeButton(
                        shown: _showPassword,
                        onPressed: () => setState(() => _showPassword = !_showPassword),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(left: 4, top: 6),
                      child: Text(
                        L10n.authPasswordHelper,
                        style: AppTypography.label.copyWith(color: AppColors.textMuted),
                      ),
                    ),
                  ],
                ),
                KeyedSubtree(
                  key: _consentKey,
                  child: _ConsentCheckbox(
                    key: const Key('consent'),
                    checked: _consent,
                    invalid: _consentError != null,
                    onChanged: (value) => setState(() {
                      _consent = value;
                      _consentError = null;
                    }),
                    onTerms: widget.onTerms,
                    onPrivacy: widget.onPrivacy,
                  ),
                ),
                if (_consentError != null)
                  Padding(
                    padding: const EdgeInsets.only(left: 4, top: 2),
                    child: Text(
                      _consentError!,
                      style: AppTypography.label.copyWith(fontWeight: FontWeight.w600, color: AppColors.error),
                    ),
                  ),
              ],
              actions: [
                _PrimaryButton(label: L10n.authCreateAccount, onPressed: _submitSignup, loading: _busy),
                _SwitchLine(
                  text: L10n.authHaveAccount,
                  action: L10n.authLogin,
                  onPressed: () => _go(AuthPage.login),
                ),
              ],
            ),
          AuthPage.login => _FormPage(
              hero: const AuthHero(title: L10n.authLogin, subtitle: L10n.authLoginSub, mood: MascotMood.happy),
              onBack: _expired ? null : _back,
              fields: [
                if (_expired) _expiredNotice(),
                AuthField(
                  label: L10n.authEmail,
                  controller: _email,
                  icon: Icons.mail_outline,
                  hint: L10n.authLoginEmailHint,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.email],
                  error: _emailError,
                  onChanged: (_) => _clear(() => _emailError = null),
                ),
                AuthField(
                  label: L10n.authPassword,
                  controller: _password,
                  icon: Icons.lock_outline,
                  obscure: !_showPassword,
                  hint: L10n.authPasswordHint,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.password],
                  error: _passwordError,
                  onSubmitted: (_) => _submitLogin(),
                  onChanged: (_) => _clear(() => _passwordError = null),
                  trailing: _EyeButton(
                    shown: _showPassword,
                    onPressed: () => setState(() => _showPassword = !_showPassword),
                  ),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: _busy || widget.onForgotPassword == null
                        ? null
                        : () => widget.onForgotPassword?.call(_email.text.trim()),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      minimumSize: const Size(0, 48),
                      textStyle: AppTypography.bodyMd.copyWith(fontWeight: FontWeight.w700),
                    ),
                    child: const Text(L10n.authForgot),
                  ),
                ),
              ],
              actions: [
                _PrimaryButton(label: L10n.authLogin, onPressed: _submitLogin, loading: _busy),
                if (_message.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: AppColors.error.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.error_outline, size: 20, color: AppColors.error),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(_message, style: AppTypography.bodySm.copyWith(color: AppColors.error)),
                        ),
                      ],
                    ),
                  ),
                Row(
                  children: [
                    Expanded(child: Divider(color: AppColors.border)),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(L10n.authOr, style: AppTypography.bodySm.copyWith(color: AppColors.textMuted)),
                    ),
                    Expanded(child: Divider(color: AppColors.border)),
                  ],
                ),
                GoogleButton(label: L10n.authContinueGoogle, onPressed: _busy ? null : _openGoogleSheet),
                _SwitchLine(
                  text: L10n.authNoAccount,
                  action: L10n.authSignup,
                  onPressed: () => _go(AuthPage.signup),
                ),
              ],
            ),
          AuthPage.googleConsent => _FormPage(
              hero: const AuthHero(title: L10n.authGoogleConsentTitle),
              onBack: _back,
              fields: [
                Text(
                  L10n.authGoogleConsentBody(_googleEmail),
                  style: AppTypography.bodyMd.copyWith(height: 22 / 15, color: AppColors.textSecondary),
                ),
                _ConsentCheckbox(
                  key: const Key('google-consent'),
                  checked: _consent,
                  invalid: _consentError != null,
                  onChanged: (value) => setState(() {
                    _consent = value;
                    _consentError = null;
                  }),
                  onTerms: widget.onTerms,
                  onPrivacy: widget.onPrivacy,
                ),
                if (_consentError != null)
                  Padding(
                    padding: const EdgeInsets.only(left: 4, top: 2),
                    child: Text(
                      _consentError!,
                      style: AppTypography.label.copyWith(fontWeight: FontWeight.w600, color: AppColors.error),
                    ),
                  ),
              ],
              actions: [
                _PrimaryButton(label: L10n.authCreateAccount, onPressed: _completeGoogleSignup, loading: _busy),
                TextButton(
                  onPressed: _back,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.textSecondary,
                    minimumSize: const Size(0, 48),
                    textStyle: AppTypography.bodyMd.copyWith(fontWeight: FontWeight.w600),
                  ),
                  child: const Text(L10n.authCancel),
                ),
              ],
            ),
          AuthPage.emailConsent => _FormPage(
              hero: const AuthHero(title: L10n.authGoogleConsentTitle),
              onBack: () => _go(AuthPage.login),
              fields: [
                Text(
                  L10n.authEmailConsentBody(_pendingEmail),
                  style: AppTypography.bodyMd.copyWith(height: 22 / 15, color: AppColors.textSecondary),
                ),
                AuthField(
                  label: L10n.authDisplayName,
                  controller: _username,
                  icon: Icons.person_outline,
                  hint: L10n.authDisplayNameHint,
                  textInputAction: TextInputAction.done,
                  error: _usernameError,
                  onChanged: (_) => _clear(() => _usernameError = null),
                ),
                _ConsentCheckbox(
                  key: const Key('email-consent'),
                  checked: _consent,
                  invalid: _consentError != null,
                  onChanged: (value) => setState(() {
                    _consent = value;
                    _consentError = null;
                  }),
                  onTerms: widget.onTerms,
                  onPrivacy: widget.onPrivacy,
                ),
                if (_consentError != null)
                  Padding(
                    padding: const EdgeInsets.only(left: 4, top: 2),
                    child: Text(
                      _consentError!,
                      style: AppTypography.label.copyWith(fontWeight: FontWeight.w600, color: AppColors.error),
                    ),
                  ),
              ],
              actions: [
                _PrimaryButton(label: L10n.authCreateAccount, onPressed: _completeEmailSignup, loading: _busy),
                TextButton(
                  onPressed: () => _go(AuthPage.login),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.textSecondary,
                    minimumSize: const Size(0, 48),
                    textStyle: AppTypography.bodyMd.copyWith(fontWeight: FontWeight.w600),
                  ),
                  child: const Text(L10n.authCancel),
                ),
              ],
            ),
        },
      ),
    );
  }
}

class _Welcome extends StatelessWidget {
  const _Welcome({
    required this.onGoogle,
    required this.onSignup,
    required this.onLogin,
    required this.onPrivacy,
  });

  final VoidCallback? onGoogle;
  final VoidCallback onSignup;
  final VoidCallback onLogin;
  final VoidCallback? onPrivacy;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(bottom: Radius.circular(AppRadius.lg)),
                  child: Image.asset(
                    'assets/photos/hoian.jpg',
                    fit: BoxFit.cover,
                    errorBuilder: (context, _, _) => DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [AppColors.surfaceVariant, AppColors.surfaceVariant, AppColors.warningContainer],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: -56,
                child: Center(
                  child: Container(
                    width: 112,
                    height: 112,
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      shape: BoxShape.circle,
                      boxShadow: AppShadows.card,
                    ),
                    alignment: Alignment.center,
                    child: const AppMascot(size: 70),
                  ),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 68, 24, 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                L10n.authWelcomeTitle,
                textAlign: TextAlign.center,
                style: AppTypography.headlineXs.copyWith(
                  height: 34 / 26,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.4,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 20),
              GoogleButton(label: L10n.authContinueGoogle, onPressed: onGoogle),
              const SizedBox(height: 12),
              _PrimaryButton(label: L10n.authSignupEmail, onPressed: onSignup),
              const SizedBox(height: 2),
              _SwitchLine(text: L10n.authHaveAccount, action: L10n.authLogin, onPressed: onLogin),
            ],
          ),
        ),
        SizedBox(
          height: 44,
          child: TextButton(
            onPressed: onPrivacy,
            style: TextButton.styleFrom(foregroundColor: AppColors.textSecondary),
            child: Text(L10n.authPrivacy, style: AppTypography.caption.copyWith(fontWeight: FontWeight.w500)),
          ),
        ),
      ],
    );
  }
}

class _FormPage extends StatelessWidget {
  const _FormPage({
    required this.hero,
    required this.onBack,
    required this.fields,
    required this.actions,
  });

  final Widget hero;
  final VoidCallback? onBack;
  final List<Widget> fields;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Stack(
          children: [
            hero,
            if (onBack != null)
              Positioned(
                left: 4,
                top: MediaQuery.paddingOf(context).top + 4,
                child: IconButton(
                  onPressed: onBack,
                  icon: const Icon(Icons.arrow_back),
                  color: AppColors.textPrimary,
                  tooltip: L10n.back,
                ),
              ),
          ],
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 18, 24, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final field in fields) ...[field, const SizedBox(height: 14)],
                const SizedBox(height: 2),
                ...actions,
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton({required this.label, required this.onPressed, this.loading = false});

  final String label;
  final VoidCallback? onPressed;

  /// Đang chờ backend: hiện vòng chờ thay chữ, khoá bấm, giữ nguyên màu nút.
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.md),
          boxShadow: [BoxShadow(color: AppColors.primary.withValues(alpha: 0.6), offset: const Offset(0, 8), blurRadius: 18, spreadRadius: -8)],
        ),
        child: FilledButton(
          onPressed: loading ? null : onPressed,
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.onPrimary,
            disabledBackgroundColor: AppColors.primary,
            disabledForegroundColor: AppColors.onPrimary,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
            elevation: 0,
            textStyle: AppTypography.body.copyWith(fontWeight: FontWeight.w700),
          ),
          child: loading
              ? SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: AppColors.onPrimary,
                    semanticsLabel: L10n.loading,
                  ),
                )
              : Text(label),
        ),
      ),
    );
  }
}

class _SwitchLine extends StatelessWidget {
  const _SwitchLine({required this.text, required this.action, required this.onPressed});

  final String text;
  final String action;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 2),
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(text, style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary)),
          TextButton(
            onPressed: onPressed,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.primary,
              minimumSize: const Size(0, 48),
              padding: const EdgeInsets.symmetric(horizontal: 6),
              textStyle: AppTypography.bodyMd.copyWith(fontWeight: FontWeight.w700),
            ),
            child: Text(action),
          ),
        ],
      ),
    );
  }
}

class _EyeButton extends StatelessWidget {
  const _EyeButton({required this.shown, required this.onPressed});

  final bool shown;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      tooltip: shown ? L10n.authHidePassword : L10n.authShowPassword,
      icon: Icon(shown ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 22),
      color: AppColors.textMuted,
    );
  }
}

class _ConsentCheckbox extends StatelessWidget {
  const _ConsentCheckbox({
    super.key,
    required this.checked,
    required this.invalid,
    required this.onChanged,
    required this.onTerms,
    required this.onPrivacy,
  });

  final bool checked;
  final bool invalid;
  final ValueChanged<bool> onChanged;
  final VoidCallback? onTerms;
  final VoidCallback? onPrivacy;

  @override
  Widget build(BuildContext context) {
    final link = AppTypography.bodyMd.copyWith(
      height: 24 / 15,
      fontWeight: FontWeight.w600,
      color: AppColors.primary,
      decoration: TextDecoration.underline,
    );
    return InkWell(
      onTap: () => onChanged(!checked),
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: checked ? AppColors.primary : AppOverlay.transparent,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  border: Border.all(
                    color: invalid ? AppColors.error : checked ? AppColors.primary : AppColors.textMuted,
                    width: 2,
                  ),
                ),
                child: checked ? Icon(Icons.check, size: 16, color: AppColors.onPrimary) : null,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text.rich(
                TextSpan(
                  style: AppTypography.bodyMd.copyWith(height: 24 / 15, color: AppColors.textSecondary),
                  children: [
                    const TextSpan(text: L10n.authConsentPrefix),
                    WidgetSpan(
                      alignment: PlaceholderAlignment.baseline,
                      baseline: TextBaseline.alphabetic,
                      child: GestureDetector(
                        onTap: onTerms,
                        child: Text(L10n.authTerms, style: link),
                      ),
                    ),
                    const TextSpan(text: L10n.authConsentAnd),
                    WidgetSpan(
                      alignment: PlaceholderAlignment.baseline,
                      baseline: TextBaseline.alphabetic,
                      child: GestureDetector(
                        onTap: onPrivacy,
                        child: Text(L10n.authPrivacy, style: link),
                      ),
                    ),
                    const TextSpan(text: L10n.authConsentEnd),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
