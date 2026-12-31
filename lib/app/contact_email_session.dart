import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:travel_connect/features/auth/domain/auth_models.dart';
import 'package:travel_connect/features/auth/domain/auth_repository.dart';

import '../core/network/uuid_v7.dart';
import '../core/result/failure.dart';
import '../core/result/result.dart';
import 'account_scope.dart';

/// Kết quả một lượt lấy lại phiên.
sealed class RenewResult {
  const RenewResult();
}

/// Không còn cần phiên mới.
final class RenewDone extends RenewResult {
  const RenewDone();
}

final class RenewFailed extends RenewResult {
  const RenewFailed(this.failure);

  final Failure failure;
}

/// Người dùng vừa bấm Lưu hoặc Gỡ: lượt này nhường, không phải lỗi.
final class RenewPreempted extends RenewResult {
  const RenewPreempted();
}

/// Phiên đã hoặc đang đóng.
final class RenewEnded extends RenewResult {
  const RenewEnded();
}

/// Điều phối email liên hệ của tài khoản số (TASK-175 §6): lưu, gỡ, gửi lại thư, và giữ người dùng đăng nhập.
///
/// Máy chủ đổi email thì Firebase huỷ phiên cũ. Từ lúc đó tới khi mở được phiên mới là "cần phiên mới"
/// ([needsSession]): ID token cũ còn dùng được tới khi hết hạn, nhưng ép làm mới là mất luôn. Mọi việc ở đây chạy lần
/// lượt, và chỉ nằm trong bộ nhớ.
class ContactEmailSession extends ChangeNotifier implements ContactEmailActions {
  ContactEmailSession({
    required this._repository,
    required this._readAccount,
    required this._onAccount,
    required this._onRejected,
    required this._readsDone,
    required this._refresh,
    required this._onRenewed,
    this._now = DateTime.now,
  });

  final AuthRepository _repository;

  /// Tài khoản app đang giữ.
  final AuthAccount? Function() _readAccount;

  /// Tài khoản mới từ máy chủ. `false`: là tài khoản khác, phiên đang bị đóng.
  final bool Function(AuthAccount account) _onAccount;

  /// Máy chủ hoặc Firebase từ chối phiên.
  final void Function(Failure failure) _onRejected;

  /// Lần đọc tài khoản đang chạy ở app đã xong.
  final Future<void> Function() _readsDone;

  /// Đọc lại tài khoản như lúc quay lại app.
  final Future<void> Function() _refresh;

  /// Phía sau vừa có phiên mới.
  final void Function() _onRenewed;
  final DateTime Function() _now;

  /// Đủ để lần `PUT` chưa rõ kết quả kịp xong ở máy chủ (§11 A2).
  static const settleWait = Duration(seconds: 30);

  /// Hạn 1 giờ của ID token cộng 5 phút: sau mốc này token cũ chắc chắn đã hết hạn.
  static const needLimit = Duration(minutes: 65);
  static const _openLimit = Duration(seconds: 10);
  static const _openRetryGap = Duration(seconds: 2);
  static const _signOutLimit = Duration(seconds: 5);
  static const _retryMinutes = [1, 2, 4, 8, 16];

  /// Tăng khi phiên kết thúc hoặc bắt đầu kết thúc: việc của số cũ về muộn thì bỏ.
  int _session = 0;
  bool _suspended = false;
  bool _disposed = false;

  // Trạng thái "cần phiên mới" (§6 mục 1).
  DateTime? _needsSince;
  DateTime? _unclearSentAt;
  Timer? _limit;

  /// Lần `200` gần nhất mà phiên chưa mở lại được: tầng data đang giữ token của nó.
  ContactEmailChange? _held;
  bool? _lastSent;

  /// Email đã lưu mà chưa gửi được thư.
  String? _notSentEmail;
  String? _resendKey;
  int _renewals = 0;

  /// Số thứ tự lời gọi §2.14, để biết lần mở phiên nào đã cũ.
  int _calls = 0;
  DateTime? _callingSince;

  /// Số lần bấm Lưu, Gỡ đang chạy hoặc đang chờ.
  int _changing = 0;
  Completer<void>? _changesDone;
  Future<void> _tail = Future.value();
  Future<RenewResult>? _turn;
  Completer<void>? _pause;
  Future<void>? _opening;
  Timer? _retry;
  int _retryIndex = 0;

  AuthAccount? get _account => _readAccount();

  @override
  String? get email => _account?.contactEmail;

  @override
  bool get applicable => _account?.isPhone ?? false;

  @override
  bool get verified => _account?.contactEmailVerification == EmailVerificationStatus.verified;

  @override
  bool get verificationNotSent {
    final failed = _notSentEmail;
    return failed != null && _account?.contactEmail == failed && !verified;
  }

  @override
  bool get needsSession {
    final since = _needsSince;
    return since != null && _now().difference(since) < needLimit;
  }

  @override
  int get renewals => _renewals;

  @override
  bool? get lastVerificationSent => _lastSent;

  /// Đang lưu hoặc gỡ, kể cả bước mở lại phiên.
  bool get changing => _changing > 0;

  /// Ép làm mới ID token lúc này có thể mất phiên (§6 mục 3).
  bool get holdsRefresh {
    _dropExpiredNeed();
    return changing || needsSession;
  }

  /// Chờ việc lưu, gỡ đang chạy.
  Future<void> changesDone() => _changesDone?.future ?? Future.value();

  // --- Việc người dùng bấm ---

  @override
  Future<ContactEmailOutcome> save(String email) {
    final wanted = email.trim();
    return _change(
      send: () => _repository.saveContactEmail(wanted),
      satisfied: () => this.email?.toLowerCase() == wanted.toLowerCase(),
    );
  }

  @override
  Future<ContactEmailOutcome> remove() => _change(send: _repository.removeContactEmail, satisfied: () => email == null);

  Future<ContactEmailOutcome> _change({
    required Future<Result<ContactEmailChange>> Function() send,
    required bool Function() satisfied,
  }) async {
    if (_suspended) return const ContactEmailEnded();
    final session = _session;
    final neededBefore = needsSession;
    ApiFailure? refused;
    _changing++;
    _changesDone ??= Completer<void>();
    _retry?.cancel();
    // Lượt lấy lại phiên ở phía sau dừng sau bước đang chạy.
    _wake();
    try {
      return await _exclusive(() async {
        await _readsDone();
        if (session != _session) return const ContactEmailEnded();
        if (neededBefore && satisfied()) {
          // Phía sau vừa mở được phiên, tài khoản đã đúng: không gọi thêm.
          if (!needsSession) return _done(_lastSent);
          if (_held case final held?) return _openFor(held, session);
        }
        switch (await _call(send, session)) {
          case null:
            return const ContactEmailEnded();
          case Err(:final failure):
            if (_endsSession(failure)) return const ContactEmailEnded();
            if (failure is ApiFailure) refused = failure;
            return ContactEmailFailed(failure);
          case Ok(:final value):
            return _openFor(value, session);
        }
      });
    } finally {
      if (session == _session && --_changing == 0) {
        _changesDone?.complete();
        _changesDone = null;
        if (refused case final failure?) _afterRefused(failure);
      }
    }
  }

  Future<ContactEmailOutcome> _openFor(ContactEmailChange change, int session) async {
    final failure = await _open(session);
    if (session != _session) return const ContactEmailEnded();
    return failure == null ? _done(change.verificationEmailSent) : ContactEmailFailed(failure);
  }

  ContactEmailDone _done(bool? sent) => ContactEmailDone(email: email, verificationSent: sent);

  /// `4xx`: lần này không đổi gì, nhưng lần trước có thể đã huỷ phiên (§6 mục 6).
  void _afterRefused(ApiFailure failure) {
    if (needsSession) {
      _renewBehind();
    } else if (_changedElsewhere(failure)) {
      unawaited(_refresh());
    }
  }

  /// Tài khoản đã đổi ở máy khác: phải đọc lại (§6 mục 11).
  static bool _changedElsewhere(Failure failure) =>
      failure is ApiFailure &&
      (failure.code == 'ACCOUNT_CONTACT_EMAIL_NOT_SET' || failure.code == 'ACCOUNT_CONTACT_EMAIL_NOT_APPLICABLE');

  @override
  Future<ContactEmailOutcome> resendVerification() async {
    if (_suspended) return const ContactEmailEnded();
    final session = _session;
    if (await sessionReady() case final failure?) {
      return session == _session ? ContactEmailFailed(failure) : const ContactEmailEnded();
    }
    if (session != _session) return const ContactEmailEnded();
    return _exclusive(() async {
      if (session != _session) return const ContactEmailEnded();
      final to = email;
      final result = await _repository.resendContactEmailVerification(
        idempotencyKey: _resendKey ??= generateUuidV7(),
      );
      if (session != _session) return const ContactEmailEnded();
      // Chưa rõ kết quả thì giữ khoá: lần bấm sau là cùng một thao tác (rule 04).
      final unsettled = switch (result) {
        Err(failure: OfflineFailure() || NetworkFailure() || ApiFailure(code: 'COMMON_IDEMPOTENCY_IN_PROGRESS')) => true,
        _ => false,
      };
      if (!unsettled) _resendKey = null;
      switch (result) {
        case Ok():
          _notSentEmail = null;
          notifyListeners();
          return ContactEmailDone(email: to, verificationSent: true);
        case Err(:final failure):
          if (_endsSession(failure)) return const ContactEmailEnded();
          if (failure case ApiFailure(code: 'ACCOUNT_EMAIL_ALREADY_VERIFIED')) {
            if (_account case final account?) _onAccount(account.withContactEmailVerified());
          } else if (_changedElsewhere(failure)) {
            unawaited(_refresh());
          }
          return ContactEmailFailed(failure);
      }
    });
  }

  @override
  void formClosed() {
    if (needsSession) _renewBehind();
  }

  @override
  void settingsOpened() {
    if (!_suspended && (_account?.contactEmailUnverified ?? false)) unawaited(_refresh());
  }

  // --- Lấy lại phiên ---

  /// Có phiên dùng được chưa, chờ đúng một lượt lấy lại (§6 mục 8). `null`: dùng được.
  Future<Failure?> sessionReady() async {
    while (true) {
      await changesDone();
      _dropExpiredNeed();
      if (_suspended) return const NetworkFailure();
      if (!needsSession) return null;
      switch (await renew()) {
        case RenewDone():
          return null;
        case RenewFailed(:final failure):
          return failure;
        case RenewEnded():
          return const NetworkFailure();
        case RenewPreempted():
          continue;
      }
    }
  }

  /// Một lượt lấy lại phiên (§6 mục 6). Đang có lượt thì dùng chung. [restart] tính lại nhịp thử từ đầu.
  Future<RenewResult> renew({bool restart = false}) {
    if (_suspended) return Future.value(const RenewEnded());
    if (restart) _retryIndex = 0;
    _retry?.cancel();
    if (_turn case final turn?) {
      // Vừa quay lại app sau khi máy ngủ: đồng hồ chờ có thể đã đứng, tính lại.
      _wake();
      return turn;
    }
    final session = _session;
    late final Future<RenewResult> turn;
    turn = _exclusive(() => _runTurn(session)).then((result) {
      if (identical(_turn, turn)) _turn = null;
      if (session != _session) return const RenewEnded();
      if (result is RenewFailed) _scheduleRetry();
      if (result is RenewDone) _onRenewed();
      return result;
    });
    return _turn = turn;
  }

  void _renewBehind() => unawaited(renew(restart: true));

  Future<RenewResult> _runTurn(int session) async {
    if (session != _session) return const RenewEnded();
    if (!needsSession) return const RenewDone();
    if (_held == null) {
      if (await _waitSettled(session) case final stop?) return stop;
      final read = await _repository.fetchAccount();
      if (session != _session) return const RenewEnded();
      switch (read) {
        case Err(:final failure):
          return _endsSession(failure) ? const RenewEnded() : RenewFailed(failure);
        case Ok(value: final account):
          if (!_onAccount(account)) return const RenewEnded();
      }
      if (changing) return const RenewPreempted();
      final current = email;
      final changed = await _call(
        current == null ? _repository.removeContactEmail : () => _repository.saveContactEmail(current),
        session,
      );
      if (changed == null) return const RenewEnded();
      if (changed case Err(:final failure)) {
        return _endsSession(failure) ? const RenewEnded() : RenewFailed(failure);
      }
      if (changing) return const RenewPreempted();
    }
    final failure = await _open(session, yields: true);
    if (session != _session) return const RenewEnded();
    if (needsSession) return changing ? const RenewPreempted() : RenewFailed(failure ?? const OfflineFailure());
    // Tấm còn mở tự xét lại theo tài khoản hiện có.
    _renewals++;
    notifyListeners();
    return const RenewDone();
  }

  /// Chờ đủ [settleWait] kể từ lần gọi chưa rõ kết quả, để không gỡ nhầm email máy chủ còn đang lưu.
  Future<RenewResult?> _waitSettled(int session) async {
    while (true) {
      if (session != _session) return const RenewEnded();
      if (changing) return const RenewPreempted();
      var sentAt = _unclearSentAt;
      if (sentAt == null) return null;
      final now = _now();
      // Đồng hồ máy vừa lùi lại: tính từ bây giờ, không chờ theo mốc ở tương lai.
      if (sentAt.isAfter(now)) sentAt = _unclearSentAt = now;
      final left = settleWait - now.difference(sentAt);
      if (left <= Duration.zero) return null;
      final pause = _pause = Completer<void>();
      final timer = Timer(left, _wake);
      await pause.future;
      timer.cancel();
    }
  }

  void _wake() {
    final pause = _pause;
    _pause = null;
    pause?.complete();
  }

  void _scheduleRetry() {
    _retry?.cancel();
    if (!needsSession || _retryIndex >= _retryMinutes.length) return;
    _retry = Timer(Duration(minutes: _retryMinutes[_retryIndex++]), () {
      // App đang ở nền thì thôi: quay lại app sẽ thử ngay.
      final state = WidgetsBinding.instance.lifecycleState;
      if (state != null && state != AppLifecycleState.resumed && state != AppLifecycleState.inactive) return;
      unawaited(renew());
    });
  }

  /// Gọi §2.14. `null`: phiên đã kết thúc trong lúc chờ.
  Future<Result<ContactEmailChange>?> _call(Future<Result<ContactEmailChange>> Function() send, int session) async {
    final sentAt = _now();
    _calls++;
    _callingSince = sentAt;
    _held = null;
    _lastSent = null;
    final before = email;
    final result = await send();
    if (session != _session) return null;
    _callingSince = null;
    switch (result) {
      case Ok(:final value):
        _held = value;
        _lastSent = value.verificationEmailSent;
        final saved = value.account.contactEmail;
        if (saved?.toLowerCase() != before?.toLowerCase()) _resendKey = null;
        if (saved == null || value.verificationEmailSent == true) _notSentEmail = null;
        if (value.verificationEmailSent == false) _notSentEmail = saved;
        _need();
        if (!_onAccount(value.account)) return null;
      case Err(failure: UnauthenticatedFailure() || ApiFailure()):
        break;
      case Err():
        _unclearSentAt = sentAt;
        _need();
    }
    return result;
  }

  /// Mở phiên bằng token tầng data đang giữ, thử lại một lần. `null`: đã có phiên mới.
  /// [yields]: nhường khi người dùng vừa bấm Lưu, Gỡ.
  Future<Failure?> _open(int session, {bool yields = false}) async {
    for (var attempt = 0; ; attempt++) {
      final call = _calls;
      final opening = _repository.openContactEmailSession();
      _opening = opening;
      final result = await opening.then<Result<void>?>((r) => r).timeout(_openLimit, onTimeout: () {
        unawaited(opening.then((late) => _openedLate(opening, late, call)));
        return null;
      });
      if (identical(_opening, opening) && result != null) _opening = null;
      // Xét trước khi bỏ kết quả của phiên cũ: đăng xuất lỗi mà phiên vừa mở xong thì hết cần phiên mới.
      if (result is Ok && _held != null && call == _calls) _clearNeed();
      if (session != _session) return const NetworkFailure();
      // Lần trước xong muộn trong lúc chờ lần này.
      if (_held == null) return null;
      switch (result) {
        case Err(failure: UnauthenticatedFailure() && final failure):
          _onRejected(failure);
          return failure;
        case Err(failure: ApiFailure(code: AuthRepository.contactSessionTokenMissing)):
          // Không còn token để mở: lượt sau xin token mới.
          _held = null;
          return const OfflineFailure();
        case null || Ok() || Err():
          break;
      }
      if (attempt == 1 || (yields && changing)) return const OfflineFailure();
      await Future<void>.delayed(_openRetryGap);
      if (session != _session) return const NetworkFailure();
      if (_held == null) return null;
      if (yields && changing) return const OfflineFailure();
    }
  }

  /// Lần mở phiên quá giờ giờ mới xong.
  void _openedLate(Future<Result<void>> opening, Result<void> result, int call) {
    if (identical(_opening, opening)) _opening = null;
    if (_disposed || result is! Ok) return;
    if (call == _calls) {
      if (_held == null) return;
      _clearNeed();
      if (changing || _turn != null) return;
      _renewals++;
      notifyListeners();
      _onRenewed();
      return;
    }
    // Đã có email mới hơn và phiên của nó đã mở: phiên cũ vừa thay mất phiên đó, mở lại bằng token mới nhất.
    if (_suspended || needsSession || _reopenable == null) return;
    // Đang gọi §2.14 lần nữa thì token đó đã bỏ: chờ kết quả lần gọi này, bị từ chối thì lấy lại phiên từ đầu.
    if (_callingSince != null) return _need();
    _held = _reopenable;
    _need();
    _renewBehind();
  }

  /// Lần `200` đã mở được phiên gần nhất.
  ContactEmailChange? _reopenable;

  void _need() {
    _needsSince = _now();
    _limit?.cancel();
    _limit = Timer(needLimit, _dropNeed);
    notifyListeners();
  }

  void _clearNeed() {
    if (_held case final held?) _reopenable = held;
    _held = null;
    _needsSince = null;
    _unclearSentAt = null;
    _limit?.cancel();
    _retry?.cancel();
    _retryIndex = 0;
    notifyListeners();
  }

  /// Quá 65 phút: token cũ đã hết hạn, làm mới không còn gì để mất.
  void _dropExpiredNeed() {
    if (_needsSince != null && !needsSession) _dropNeed();
  }

  void _dropNeed() {
    if (_disposed) return;
    _clearNeed();
    _reopenable = null;
    _renewals++;
    notifyListeners();
  }

  bool _endsSession(Failure failure) {
    final ends = failure is UnauthenticatedFailure || failure is ApiFailure && failure.code == 'ACCOUNT_NOT_REGISTERED';
    if (ends) _onRejected(failure);
    return ends;
  }

  Future<T> _exclusive<T>(Future<T> Function() job) async {
    final previous = _tail;
    final done = Completer<void>();
    _tail = done.future;
    await previous;
    try {
      return await job();
    } finally {
      done.complete();
    }
  }

  // --- Kết thúc phiên ---

  /// Phiên sắp đóng: dừng hẹn giờ, bỏ kết quả các lời gọi đang chạy. Đăng xuất lỗi thì [resume].
  void suspend() {
    if (_callingSince case final sentAt?) {
      // Bỏ kết quả của lời gọi này nên coi như chưa rõ.
      _callingSince = null;
      _held = null;
      _unclearSentAt = sentAt;
      _need();
    }
    _session++;
    _suspended = true;
    _retry?.cancel();
    _turn = null;
    _tail = Future.value();
    _wake();
    _changing = 0;
    _changesDone?.complete();
    _changesDone = null;
  }

  void resume() => _suspended = false;

  /// Lần mở phiên đang chạy đã xong, chờ tối đa 5 giây.
  Future<void> openingDone() async {
    final opening = _opening;
    if (opening == null) return;
    await opening.then<void>((_) {}).timeout(_signOutLimit, onTimeout: () {});
  }

  /// Hết phiên: không để gì của tài khoản này sang tài khoản sau.
  void reset() {
    suspend();
    _suspended = false;
    _needsSince = null;
    _unclearSentAt = null;
    _limit?.cancel();
    _held = null;
    _reopenable = null;
    _lastSent = null;
    _notSentEmail = null;
    _resendKey = null;
    _opening = null;
    _retryIndex = 0;
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _session++;
    _suspended = true;
    _disposed = true;
    _limit?.cancel();
    _retry?.cancel();
    _wake();
    super.dispose();
  }
}
