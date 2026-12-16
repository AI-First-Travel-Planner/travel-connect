/// Kết quả gửi thư.
enum SendOutcome { sent, failed }

/// Kết quả yêu cầu đặt lại mật khẩu.
enum ResetRequest { sent, failed, noAccount, googleAccount, unverified }

/// Kết quả mở liên kết xác minh email.
enum VerifyOutcome { verified, alreadyVerified, invalid }

/// Một tài khoản trong phiên chạy.
class Account {
  Account(this.email, {this.password, this.google = false, this.verified = false});

  final String email;
  String? password;
  final bool google;
  bool verified;

  String get masked {
    final at = email.indexOf('@');
    if (at <= 2) return email;
    return '${email.substring(0, 2)}•••${email.substring(at)}';
  }
}

/// Tài khoản, mã xác minh và mã đặt lại mật khẩu trong bộ nhớ.
/// Chưa có backend email: lớp này ghi nhận yêu cầu và cấp liên kết để các màn
/// RD-72 hiển thị đúng trạng thái; nối API thật chỉ cần thay phần gửi.
class LocalAccountService {
  LocalAccountService({this.latency = const Duration(milliseconds: 400)}) {
    _accounts.addAll([
      Account('hoaian@example.com', password: 'dulich2026', verified: true),
      Account('an.nguyen@example.com', google: true, verified: true),
    ]);
  }

  /// Thời gian chờ mô phỏng một lần gửi; test đặt về 0.
  final Duration latency;

  final List<Account> _accounts = [];
  final Map<String, String> _verification = {};
  final Map<String, String> _reset = {};
  final Set<String> _usedReset = {};
  int _seq = 0;

  /// Kết quả cho lần gửi kế tiếp; test đặt [SendOutcome.failed] để thử mất kết nối.
  SendOutcome nextSend = SendOutcome.sent;

  Account? account(String email) {
    for (final account in _accounts) {
      if (account.email == email) return account;
    }
    return null;
  }

  String _newToken() => 't${++_seq}';

  String? _tokenFor(Map<String, String> tokens, String email) {
    for (final entry in tokens.entries) {
      if (entry.value == email) return entry.key;
    }
    return null;
  }

  /// Bảo đảm tài khoản tồn tại và có mã xác minh, trả về mã đó.
  String issueVerification(String email) {
    if (account(email) == null) _accounts.add(Account(email));
    final existing = _tokenFor(_verification, email);
    if (existing != null) return existing;
    final token = _newToken();
    _verification[token] = email;
    return token;
  }

  String? verificationToken(String email) => _tokenFor(_verification, email);

  String? resetToken(String email) => _tokenFor(_reset, email);

  Future<SendOutcome> sendVerification(String email) {
    issueVerification(email);
    return _deliver();
  }

  /// Gửi liên kết đặt lại mật khẩu; trả lý do khi không thể.
  Future<ResetRequest> requestPasswordReset(String email) async {
    final account = this.account(email);
    if (account == null) return ResetRequest.noAccount;
    if (account.google) return ResetRequest.googleAccount;
    if (!account.verified) return ResetRequest.unverified;
    final token = _newToken();
    _reset[token] = email;
    final outcome = await _deliver();
    return outcome == SendOutcome.sent ? ResetRequest.sent : ResetRequest.failed;
  }

  Future<SendOutcome> _deliver() async {
    if (latency > Duration.zero) await Future<void>.delayed(latency);
    return nextSend;
  }

  String? emailForVerification(String token) => _verification[token];

  String? emailForReset(String token) => _reset[token];

  VerifyOutcome verifyEmail(String token) {
    final email = _verification[token];
    if (email == null) return VerifyOutcome.invalid;
    final account = this.account(email);
    if (account == null) return VerifyOutcome.invalid;
    if (account.verified) return VerifyOutcome.alreadyVerified;
    account.verified = true;
    return VerifyOutcome.verified;
  }

  bool resetLinkValid(String token) => _reset.containsKey(token) && !_usedReset.contains(token);

  bool resetPassword(String token, String password) {
    if (!resetLinkValid(token)) return false;
    final account = this.account(_reset[token]!);
    if (account == null) return false;
    account.password = password;
    _usedReset.add(token);
    return true;
  }
}
