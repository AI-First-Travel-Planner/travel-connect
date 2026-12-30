// TASK-151 · TC-T151-4 → 11: luồng chọn, làm sạch, ký, tải, báo xong, chờ kiểm, với đồng hồ giả.

import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/media/image_sanitizer.dart';
import 'package:travel_connect/core/media/image_source_client.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/media/domain/media_object.dart';
import 'package:travel_connect/core/shared/media/domain/media_repository.dart';
import 'package:travel_connect/core/shared/media/state/media_upload_controller.dart';

import '../../../support/fake_image_source.dart';

final _uuidV7 = RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-7[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$');
final _start = DateTime.utc(2027, 1, 10, 13);

MediaObject _media(
  MediaStatus status, {
  String id = 'm1',
  RejectionReason? rejection,
  FailureReason? failure,
}) => MediaObject(
  mediaId: id,
  kind: MediaKind.avatar,
  status: status,
  moderation: null,
  rejectionReason: rejection,
  failureReason: failure,
  width: status == MediaStatus.ready ? 2048 : null,
  height: status == MediaStatus.ready ? 1536 : null,
  url: status == MediaStatus.ready ? 'https://i.test/a' : null,
  thumbUrl: status == MediaStatus.ready ? 'https://i.test/b' : null,
);

/// Ghi mọi lời gọi; mỗi hàng đợi hết thì trả giá trị mặc định.
class _FakeRepo implements MediaRepository {
  _FakeRepo(this._clock);
  final _Clock _clock;

  final log = <String>[];
  final signKeys = <String>[];
  final signs = <({MediaKind kind, String contentType, int sizeBytes})>[];
  final completeKeys = <String>[];
  final sentTickets = <MediaUploadTicket>[];
  final fetchTimes = <Duration>[];

  final signReplies = <Result<({MediaObject media, MediaUploadTicket ticket})>>[];
  final sendReplies = <MediaUploadError?>[];
  final completeReplies = <Result<MediaObject>>[];
  final fetchReplies = <Result<MediaObject>>[];
  Completer<void>? sendGate;

  ({MediaObject media, MediaUploadTicket ticket}) signed({String id = 'm1', Duration validFor = const Duration(minutes: 15)}) => (
    media: _media(MediaStatus.awaitingUpload, id: id),
    ticket: MediaUploadTicket(
      url: 'https://upload.test/$id',
      method: 'POST',
      fileField: 'file',
      fields: const {'a': '1'},
      expiresAt: _clock.now().add(validFor),
    ),
  );

  @override
  Future<Result<({MediaObject media, MediaUploadTicket ticket})>> requestUpload({
    required MediaKind kind,
    required String contentType,
    required int sizeBytes,
    required String idempotencyKey,
  }) async {
    log.add('sign');
    signKeys.add(idempotencyKey);
    signs.add((kind: kind, contentType: contentType, sizeBytes: sizeBytes));
    return signReplies.isEmpty ? Ok(signed()) : signReplies.removeAt(0);
  }

  @override
  Future<MediaUploadError?> sendBytes(MediaUploadTicket ticket, Uint8List bytes) async {
    log.add('send');
    sentTickets.add(ticket);
    await sendGate?.future;
    return sendReplies.isEmpty ? null : sendReplies.removeAt(0);
  }

  @override
  Future<Result<MediaObject>> complete(String mediaId, {required String idempotencyKey}) async {
    log.add('complete $mediaId');
    completeKeys.add(idempotencyKey);
    return completeReplies.isEmpty ? Ok(_media(MediaStatus.ready, id: mediaId)) : completeReplies.removeAt(0);
  }

  @override
  Future<Result<MediaObject>> fetch(String mediaId) async {
    log.add('get');
    fetchTimes.add(_clock.elapsed);
    return fetchReplies.isEmpty ? Ok(_media(MediaStatus.processing)) : fetchReplies.removeAt(0);
  }
}

class _Clock {
  Duration elapsed = Duration.zero;
  final _timers = <_FakeTimer>[];

  bool get hasPending => _timers.any((t) => t.isActive);
  DateTime now() => _start.add(elapsed);

  Timer create(Duration d, void Function() cb) {
    final t = _FakeTimer(elapsed + d, cb);
    _timers.add(t);
    return t;
  }

  Future<void> advance(Duration d) async {
    final target = elapsed + d;
    while (true) {
      final due = _timers.where((t) => t.isActive && t.at <= target).toList()..sort((a, b) => a.at.compareTo(b.at));
      if (due.isEmpty) break;
      elapsed = due.first.at;
      due.first.fire();
      await pumpEventQueue();
    }
    elapsed = target;
    await pumpEventQueue();
  }
}

class _FakeTimer implements Timer {
  _FakeTimer(this.at, this._cb);
  final Duration at;
  final void Function() _cb;
  bool _active = true;

  void fire() {
    _active = false;
    _cb();
  }

  @override
  void cancel() => _active = false;
  @override
  bool get isActive => _active;
  @override
  int get tick => 0;
}

class _Rig {
  _Rig() {
    container = ProviderContainer(
      overrides: [
        imageSourceClientProvider.overrideWithValue(source),
        imageSanitizerProvider.overrideWithValue(sanitizer),
        mediaRepositoryProvider.overrideWithValue(repo),
        mediaUploadTimingProvider.overrideWithValue(MediaUploadTiming(createTimer: clock.create, now: clock.now)),
      ],
    );
    addTearDown(container.dispose);
    subscription = container.listen(mediaUploadControllerProvider, (_, next) => states.add(next));
  }

  final clock = _Clock();
  final source = FakeImageSource();
  final sanitizer = FakeImageSanitizer(SanitizedImage(Uint8List(1234)));
  late final repo = _FakeRepo(clock);
  final states = <MediaUploadState>[];
  late final ProviderContainer container;
  late final ProviderSubscription<MediaUploadState> subscription;

  MediaUploadController get controller => container.read(mediaUploadControllerProvider.notifier);
  MediaUploadState get state => container.read(mediaUploadControllerProvider);

  /// Bấm chọn ảnh rồi để mọi việc không cần giờ chạy hết.
  Future<void> upload({MediaKind kind = MediaKind.avatar}) async {
    unawaited(controller.pickAndUpload(kind: kind, origin: ImageOrigin.gallery));
    await pumpEventQueue();
  }

  MediaUploadIssue? get issue => switch (state) {
    MediaUploadStopped(error: MediaIssue(:final issue)) => issue,
    _ => null,
  };

  Failure? get failure => switch (state) {
    MediaUploadStopped(error: MediaRequestFailed(:final failure)) => failure,
    _ => null,
  };
}

const _busy = Err<MediaObject>(ServerFailure(code: 'COMMON_SERVICE_UNAVAILABLE'));

void main() {
  test('AC-T151-1, TC-T151-5: receipt ready ngay, không GET; đủ các bước', () async {
    final rig = _Rig();
    await rig.upload(kind: MediaKind.receipt);

    expect(rig.sanitizer.paths, ['/cache/anh.jpg']);
    expect(rig.repo.signs, [(kind: MediaKind.receipt, contentType: 'image/jpeg', sizeBytes: 1234)]);
    expect(rig.repo.signKeys.single, matches(_uuidV7));
    expect(rig.repo.completeKeys.single, matches(_uuidV7));
    expect(rig.repo.completeKeys.single, isNot(rig.repo.signKeys.single));
    expect(rig.repo.log, ['sign', 'send', 'complete m1']);
    expect(rig.states.map((s) => s.runtimeType), [
      MediaPicking,
      MediaPreparing,
      MediaUploading,
      MediaChecking,
      MediaUploadReady,
    ]);
    final media = (rig.state as MediaUploadReady).media;
    expect((media.mediaId, media.url, media.thumbUrl, media.width, media.height),
        ('m1', 'https://i.test/a', 'https://i.test/b', 2048, 1536));
    expect(rig.clock.hasPending, isFalse);
  });

  test('TC-T151-4: kho từ chối thì không gọi complete', () async {
    final rig = _Rig();
    rig.repo.sendReplies.add(const MediaIssue(MediaUploadIssue.storeRejected));
    await rig.upload();

    expect(rig.repo.log, ['sign', 'send']);
    expect(rig.issue, MediaUploadIssue.storeRejected);
  });

  test('FR-T151-3: §2.1 trả lỗi thì không tải', () async {
    for (final code in ['MEDIA_TOO_LARGE', 'MEDIA_TYPE_UNSUPPORTED', 'COMMON_VALIDATION_FAILED', 'COMMON_RATE_LIMITED']) {
      final rig = _Rig();
      rig.repo.signReplies.add(Err(ApiFailure(code: code)));
      await rig.upload();

      expect(rig.repo.log, ['sign']);
      expect((rig.failure! as ApiFailure).code, code);
    }
  });

  test('TC-T151-6: processing thì hỏi mỗi 2 giây tới ready', () async {
    final rig = _Rig();
    rig.repo.completeReplies.add(Ok(_media(MediaStatus.processing)));
    rig.repo.fetchReplies.addAll([Ok(_media(MediaStatus.processing)), Ok(_media(MediaStatus.ready))]);
    await rig.upload();
    expect(rig.state, isA<MediaChecking>());
    expect(rig.repo.fetchTimes, isEmpty);

    await rig.clock.advance(const Duration(seconds: 10));

    expect(rig.repo.fetchTimes, const [Duration(seconds: 2), Duration(seconds: 4)]);
    expect(rig.state, isA<MediaUploadReady>());
    expect(rig.clock.hasPending, isFalse);
  });

  test('TC-T151-7: processing mãi thì sau 60 giây báo checkTimeout và ngừng hỏi', () async {
    final rig = _Rig();
    rig.repo.completeReplies.add(Ok(_media(MediaStatus.processing)));
    await rig.upload();
    await rig.clock.advance(const Duration(seconds: 58));
    expect(rig.state, isA<MediaChecking>());

    await rig.clock.advance(const Duration(seconds: 30));
    expect(rig.issue, MediaUploadIssue.checkTimeout);
    expect(rig.repo.fetchTimes.last, const Duration(seconds: 60));
    expect(rig.clock.hasPending, isFalse);
  });

  test('FR-T151-5: GET mất mạng, 5xx thì hỏi tiếp; 404, 401 thì dừng', () async {
    final rig = _Rig();
    rig.repo.completeReplies.add(Ok(_media(MediaStatus.processing)));
    rig.repo.fetchReplies.addAll(const [Err(OfflineFailure()), Err(NetworkFailure()), Err(ServerFailure())]);
    rig.repo.fetchReplies.add(Ok(_media(MediaStatus.ready)));
    await rig.upload();
    await rig.clock.advance(const Duration(seconds: 8));
    expect(rig.state, isA<MediaUploadReady>());

    for (final failure in const <Failure>[
      ApiFailure(code: 'MEDIA_NOT_FOUND'),
      UnauthenticatedFailure(code: 'AUTH_TOKEN_EXPIRED'),
    ]) {
      final stopped = _Rig();
      stopped.repo.completeReplies.add(Ok(_media(MediaStatus.processing)));
      stopped.repo.fetchReplies.add(Err(failure));
      await stopped.upload();
      await stopped.clock.advance(const Duration(seconds: 10));
      expect(stopped.failure, same(failure));
      expect(stopped.repo.fetchTimes, hasLength(1));
    }
  });

  test('TC-T151-8: rejected, failed trả đúng lý do; lý do lạ thành chung (null)', () async {
    Future<MediaUploadState> after(MediaObject media) async {
      final rig = _Rig();
      rig.repo.completeReplies.add(Ok(media));
      await rig.upload();
      return rig.state;
    }

    final rejected = await after(_media(MediaStatus.rejected, rejection: RejectionReason.moderationFailed));
    expect((rejected as MediaUploadRejected).reason, RejectionReason.moderationFailed);
    final failed = await after(_media(MediaStatus.failed, failure: FailureReason.gpsStripFailed));
    expect((failed as MediaUploadFailed).reason, FailureReason.gpsStripFailed);
    expect((await after(_media(MediaStatus.failed)) as MediaUploadFailed).reason, isNull);
    expect((await after(_media(MediaStatus.rejected)) as MediaUploadRejected).reason, isNull);
  });

  test('TC-T151-9: complete 503 hoặc mất mạng gọi lại cùng key một lần sau 2 giây', () async {
    for (final first in const [_busy, Err<MediaObject>(OfflineFailure()), Err<MediaObject>(NetworkFailure())]) {
      final rig = _Rig();
      rig.repo.completeReplies.add(first);
      await rig.upload();
      expect(rig.repo.completeKeys, hasLength(1));

      await rig.clock.advance(const Duration(seconds: 2));
      expect(rig.repo.completeKeys, hasLength(2));
      expect(rig.repo.completeKeys.toSet(), hasLength(1));
      expect(rig.state, isA<MediaUploadReady>());
    }

    final twice = _Rig();
    twice.repo.completeReplies.addAll([_busy, _busy]);
    await twice.upload();
    await twice.clock.advance(const Duration(seconds: 30));
    expect(twice.repo.completeKeys, hasLength(2));
    expect(twice.failure, isA<ServerFailure>());
  });

  test('TC-T151-9: 409 MEDIA_UPLOAD_MISSING trả lỗi ngay', () async {
    final rig = _Rig();
    rig.repo.completeReplies.add(const Err(ApiFailure(code: 'MEDIA_UPLOAD_MISSING')));
    await rig.upload();
    await rig.clock.advance(const Duration(seconds: 10));

    expect(rig.repo.completeKeys, hasLength(1));
    expect((rig.failure! as ApiFailure).code, 'MEDIA_UPLOAD_MISSING');
  });

  test('TC-T151-10: chữ ký đã hết hạn thì xin lại một lần bằng key khác', () async {
    final rig = _Rig();
    rig.repo.signReplies.addAll([
      Ok(rig.repo.signed(id: 'cu', validFor: Duration.zero)),
      Ok(rig.repo.signed(id: 'moi', validFor: Duration.zero)),
    ]);
    await rig.upload();

    expect(rig.repo.signKeys.toSet(), hasLength(2));
    expect(rig.repo.sentTickets.single.url, 'https://upload.test/moi');
    expect(rig.repo.log, ['sign', 'sign', 'send', 'complete moi']);
  });

  test('TC-T151-11, AC-T151-8: huỷ chọn ảnh thì về idle, không gọi API', () async {
    final rig = _Rig()..source.outcome = const ImagePickCancelled();
    await rig.upload();

    expect(rig.state, isA<MediaUploadIdle>());
    expect(rig.sanitizer.paths, isEmpty);
    expect(rig.repo.log, isEmpty);
  });

  test('TC-T151-11, AC-T151-2: làm sạch báo lỗi thì không gọi API', () async {
    for (final (error, issue) in [
      (ImageSanitizeError.tooLarge, MediaUploadIssue.tooLarge),
      (ImageSanitizeError.metadataNotRemoved, MediaUploadIssue.metadataNotRemoved),
      (ImageSanitizeError.unsupported, MediaUploadIssue.unsupported),
    ]) {
      final rig = _Rig()..sanitizer.outcome = ImageNotSanitized(error);
      await rig.upload();
      expect(rig.issue, issue);
      expect(rig.repo.log, isEmpty);
    }
  });

  test('không mở được máy ảnh hoặc thư viện: báo lỗi, không gọi API', () async {
    final rig = _Rig()..source.outcome = const ImagePickFailed();
    await rig.upload();
    expect(rig.issue, MediaUploadIssue.pickerFailed);
    expect(rig.repo.log, isEmpty);
  });

  test('TC-T177-3: bị từ chối quyền máy ảnh thì dừng với lý do riêng, không gọi API', () async {
    final rig = _Rig()..source.outcome = const ImagePickDenied();
    await rig.upload();
    expect(rig.issue, MediaUploadIssue.cameraDenied);
    expect(rig.sanitizer.paths, isEmpty);
    expect(rig.repo.log, isEmpty);
  });

  test('thử lại sau moderation_timeout: ký lại bằng key mới, không chọn lại ảnh', () async {
    final rig = _Rig();
    rig.repo.completeReplies.add(Ok(_media(MediaStatus.failed, failure: FailureReason.moderationTimeout)));
    await rig.upload();
    rig.repo.signReplies.add(Ok(rig.repo.signed(id: 'm2')));
    unawaited(rig.controller.retry());
    await pumpEventQueue();

    expect(rig.source.origins, hasLength(1));
    expect(rig.repo.signKeys.toSet(), hasLength(2));
    expect((rig.state as MediaUploadReady).media.mediaId, 'm2');
  });

  test('ký mất mạng rồi thử lại: giữ nguyên Idempotency-Key (rule 04)', () async {
    final rig = _Rig();
    rig.repo.signReplies.add(const Err(OfflineFailure()));
    await rig.upload();
    expect(rig.failure, isA<OfflineFailure>());
    unawaited(rig.controller.retry());
    await pumpEventQueue();

    expect(rig.repo.signKeys, hasLength(2));
    expect(rig.repo.signKeys.toSet(), hasLength(1));
    expect(rig.state, isA<MediaUploadReady>());
  });

  test('chọn ảnh khác sau khi ký mất mạng: key mới', () async {
    final rig = _Rig();
    rig.repo.signReplies.add(const Err(OfflineFailure()));
    await rig.upload();
    await rig.upload();
    expect(rig.repo.signKeys.toSet(), hasLength(2));
  });

  test('thử lại khi không còn ảnh (chưa chọn, đã ready) thì không làm gì', () async {
    final rig = _Rig();
    await rig.controller.retry();
    expect(rig.states, isEmpty);

    await rig.upload();
    await rig.controller.retry();
    expect(rig.repo.signKeys, hasLength(1));
  });

  test('§6: lần gọi sau chờ lần trước xong, không chạy song song', () async {
    final rig = _Rig()..repo.sendGate = Completer();
    await rig.upload();
    await rig.upload();
    expect(rig.source.origins, hasLength(1));

    rig.repo.sendGate!.complete();
    await pumpEventQueue();
    expect(rig.source.origins, hasLength(2));
    expect(rig.repo.log, ['sign', 'send', 'complete m1', 'sign', 'send', 'complete m1']);
  });

  test('§6: huỷ giữa chừng thì ngừng hỏi, về idle, chọn lại được ngay', () async {
    final rig = _Rig();
    rig.repo.completeReplies.add(Ok(_media(MediaStatus.processing)));
    final running = rig.controller.pickAndUpload(kind: MediaKind.avatar, origin: ImageOrigin.camera);
    await pumpEventQueue();
    await rig.clock.advance(const Duration(seconds: 2));
    expect(rig.repo.fetchTimes, hasLength(1));

    rig.controller.cancel();
    await running;
    expect(rig.state, isA<MediaUploadIdle>());
    await rig.clock.advance(const Duration(seconds: 30));
    expect(rig.repo.fetchTimes, hasLength(1));

    await rig.upload();
    expect(rig.state, isA<MediaUploadReady>());
  });

  test('§6: huỷ lúc đang tải thì không gọi complete, kết quả cũ không đổi trạng thái', () async {
    final gate = Completer<void>();
    final rig = _Rig()..repo.sendGate = gate;
    await rig.upload();
    rig.controller.cancel();
    gate.complete();
    await pumpEventQueue();

    expect(rig.repo.log, ['sign', 'send']);
    expect(rig.state, isA<MediaUploadIdle>());
  });

  test('§6: huỷ lúc đang chọn ảnh: ảnh chọn xong sau đó bị bỏ, lượt đang chờ cũng bỏ', () async {
    final gate = Completer<void>();
    final rig = _Rig()..source.gate = gate;
    await rig.upload();
    await rig.upload();
    rig.controller.cancel();
    gate.complete();
    await pumpEventQueue();

    expect(rig.source.origins, hasLength(1));
    expect(rig.sanitizer.paths, isEmpty);
    expect(rig.repo.log, isEmpty);
    expect(rig.state, isA<MediaUploadIdle>());
  });

  test('TASK-190: tải ảnh đã làm sạch, không mở máy ảnh, không làm sạch lại; thử lại giữ key', () async {
    final rig = _Rig();
    rig.repo.signReplies.add(const Err(OfflineFailure()));
    final image = SanitizedImage(Uint8List(77));
    await rig.controller.uploadPrepared(kind: MediaKind.checkin, image: image);
    expect(rig.failure, isA<OfflineFailure>());
    expect(rig.controller.previewBytes, same(image.bytes));

    await rig.controller.retry();
    expect(rig.state, isA<MediaUploadReady>());
    expect(rig.source.origins, isEmpty);
    expect(rig.sanitizer.paths, isEmpty);
    expect(rig.repo.signs.last, (kind: MediaKind.checkin, contentType: 'image/jpeg', sizeBytes: 77));
    expect(rig.repo.signKeys, hasLength(2));
    expect(rig.repo.signKeys.toSet(), hasLength(1));
  });

  test('TASK-190: mỗi lượt riêng một trạng thái, không đụng lượt của ảnh đại diện', () async {
    final rig = _Rig();
    final own = mediaUploadSlotProvider(Object());
    final sub = rig.container.listen(own, (_, _) {});
    final image = SanitizedImage(Uint8List(5));
    await rig.container.read(own.notifier).uploadPrepared(kind: MediaKind.checkin, image: image);
    expect(sub.read(), isA<MediaUploadReady>());
    expect(rig.state, isA<MediaUploadIdle>());
  });

  test('§6: huỷ lúc đang làm sạch thì không gọi API', () async {
    final gate = Completer<void>();
    final rig = _Rig()..sanitizer.gate = gate;
    await rig.upload();
    expect(rig.state, isA<MediaPreparing>());
    rig.controller.cancel();
    gate.complete();
    await pumpEventQueue();

    expect(rig.repo.log, isEmpty);
    expect(rig.state, isA<MediaUploadIdle>());
  });

  test('§6: huỷ lúc chờ gọi lại complete thì không gọi nữa', () async {
    final rig = _Rig();
    rig.repo.completeReplies.add(_busy);
    await rig.upload();
    rig.controller.cancel();
    await rig.clock.advance(const Duration(seconds: 10));
    expect(rig.repo.completeKeys, hasLength(1));
    expect(rig.clock.hasPending, isFalse);
  });

  test('§6: màn gọi đóng (không ai nghe nữa) thì ngừng hỏi, không lỗi', () async {
    final rig = _Rig();
    rig.repo.completeReplies.add(Ok(_media(MediaStatus.processing)));
    await rig.upload();
    rig.subscription.close();
    await pumpEventQueue();
    await rig.clock.advance(const Duration(seconds: 30));

    expect(rig.repo.fetchTimes, isEmpty);
    expect(rig.clock.hasPending, isFalse);
  });
}
