/// Kết quả gửi thư.
enum SendOutcome { sent, failed }

/// Kết quả yêu cầu đặt lại mật khẩu.
enum ResetRequest { sent, failed, noAccount, googleAccount, unverified }

/// Kết quả mở liên kết xác minh email.
enum VerifyOutcome { verified, alreadyVerified, invalid }

/// Kết quả một lần đăng nhập bằng email và mật khẩu.
enum LoginOutcome { ok, wrong, locked, missing }

/// Số lần sai liên tiếp tối đa trước khi tạm khoá đăng nhập.
const int maxLoginAttempts = 5;

/// Thời gian tạm khoá sau [maxLoginAttempts] lần sai.
const Duration loginLockDuration = Duration(minutes: 15);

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

/// Một tài khoản Google hiện trong tấm chọn tài khoản.
class GoogleChoice {
  const GoogleChoice(this.email, this.name);

  final String email;
  final String name;
}

/// Tài khoản, mã xác minh và mã đặt lại mật khẩu trong bộ nhớ.
/// Chưa có backend email: lớp này ghi nhận yêu cầu và cấp liên kết để các màn
/// RD-72 hiển thị đúng trạng thái; nối API thật chỉ cần thay phần gửi.
class LocalAccountService {
  LocalAccountService({
    this.latency = const Duration(milliseconds: 400),
    DateTime Function()? clock,
    List<GoogleChoice>? googleChoices,
  })  : clock = clock ?? DateTime.now,
        googleChoices = googleChoices ??
            [
              const GoogleChoice('hoaian@example.com', 'Hoài An'),
              const GoogleChoice('an.nguyen@example.com', 'Nguyễn An'),
              const GoogleChoice('minh.tran@example.com', 'Minh Trần'),
            ] {
    _accounts.addAll([
      Account('hoaian@example.com', password: 'dulich2026', verified: true),
      Account('an.nguyen@example.com', google: true, verified: true),
    ]);
  }

  /// Thời gian chờ mô phỏng một lần gửi; test đặt về 0.
  final Duration latency;

  /// Đồng hồ dùng cho đếm ngược khoá đăng nhập; test thay bằng giờ cố định.
  final DateTime Function() clock;

  /// Tài khoản Google gợi ý ở tấm chọn tài khoản.
  List<GoogleChoice> googleChoices;

  final List<Account> _accounts = [];
  final Map<String, String> _verification = {};
  final Map<String, String> _reset = {};
  final Set<String> _usedReset = {};
  final Map<String, int> _failures = {};
  final Map<String, DateTime> _lockedUntil = {};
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

  /// Số lần sai liên tiếp còn lại trước khi khoá.
  int attemptsLeft(String email) => maxLoginAttempts - (_failures[email] ?? 0);

  /// Thời gian còn khoá đăng nhập của [email]; hết hạn thì mở khoá và trả 0.
  Duration lockRemaining(String email) {
    final until = _lockedUntil[email];
    if (until == null) return Duration.zero;
    final left = until.difference(clock());
    if (left > Duration.zero) return left;
    _lockedUntil.remove(email);
    _failures.remove(email);
    return Duration.zero;
  }

  /// Đăng nhập bằng email và mật khẩu; đếm lần sai, khoá sau [maxLoginAttempts] lần.
  LoginOutcome login(String email, String password) {
    if (lockRemaining(email) > Duration.zero) return LoginOutcome.locked;
    final account = this.account(email);
    if (account == null || account.password != password) {
      final bad = (_failures[email] ?? 0) + 1;
      _failures[email] = bad;
      if (bad >= maxLoginAttempts) _lockedUntil[email] = clock().add(loginLockDuration);
      return LoginOutcome.wrong;
    }
    _failures.remove(email);
    _lockedUntil.remove(email);
    return LoginOutcome.ok;
  }

  /// Các tài khoản Google để chọn ở tấm đăng nhập.
  List<GoogleChoice> get googleAccounts => googleChoices;

  /// Tài khoản đã có (Google hoặc email) theo địa chỉ, dùng khi chọn tài khoản Google.
  Account? accountByEmail(String email) => account(email);

  /// Hoàn tất đăng ký bằng Google: tạo tài khoản đã xác minh nếu chưa có.
  Account completeGoogleSignup(String email) {
    final existing = account(email);
    if (existing != null) return existing;
    final created = Account(email, google: true, verified: true);
    _accounts.add(created);
    return created;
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
