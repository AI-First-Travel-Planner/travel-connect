// TASK-169 · TC-T169-4 → 10, 19 → 21: đổi, dừng, bỏ, hoàn tác ảnh đại diện; lỗi và thử lại; vòng đời.

import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:travel_connect/core/media/image_sanitizer.dart';
import 'package:travel_connect/core/media/image_source_client.dart';
import 'package:travel_connect/core/media/photo_library.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/media/domain/media_object.dart';
import 'package:travel_connect/core/shared/media/domain/media_repository.dart';
import 'package:travel_connect/core/shared/media/state/media_upload_controller.dart';
import 'package:travel_connect/features/profile/data/fake_profile_repository.dart';
import 'package:travel_connect/features/profile/domain/my_profile.dart';
import 'package:travel_connect/features/profile/state/avatar_controller.dart';
import 'package:travel_connect/features/profile/state/my_profile_controller.dart';

import '../../../support/fake_image_source.dart';
import '../../../support/fake_photo_library.dart';

class _MockMedia extends Mock implements MediaRepository {}

typedef _Signed = ({MediaObject media, MediaUploadTicket ticket});

final _bytes = Uint8List.fromList([1, 2, 3]);

MediaObject _media(String id, MediaStatus status, {RejectionReason? rejection, FailureReason? failure}) => MediaObject(
  mediaId: id,
  kind: MediaKind.avatar,
  status: status,
  moderation: null,
  rejectionReason: rejection,
  failureReason: failure,
  width: null,
  height: null,
  url: null,
  thumbUrl: null,
);

MediaUploadTicket _ticket(String id) => MediaUploadTicket(
  url: 'https://upload.test/$id',
  method: 'POST',
  fileField: 'file',
  fields: const {},
  expiresAt: DateTime.now().add(const Duration(minutes: 15)),
);

const _avatarA = ProfileAvatar(mediaId: 'A', url: 'https://i.test/A', thumbUrl: 'https://i.test/A?t');

MyProfile _profile({ProfileAvatar? avatar}) => FakeProfileRepository.demo.withAvatar(avatar);

/// Lõi tải ảnh thật với kho giả. Ảnh thứ n tải lên có mã lấy từ [ids].
class _Rig {
  _Rig({ProfileAvatar? avatar, FakeProfileRepository? profiles, bool homeOpen = true})
    : profiles = profiles ?? FakeProfileRepository(profile: _profile(avatar: avatar)) {
    when(
      () => media.requestUpload(
        kind: any(named: 'kind'),
        contentType: any(named: 'contentType'),
        sizeBytes: any(named: 'sizeBytes'),
        idempotencyKey: any(named: 'idempotencyKey'),
      ),
    ).thenAnswer((call) async {
      kinds.add(call.namedArguments[#kind] as MediaKind);
      final gate = signGates.isEmpty ? null : signGates.removeAt(0);
      final id = ids.removeAt(0);
      final failure = signFailures.isEmpty ? null : signFailures.removeAt(0);
      await gate?.future;
      if (failure != null) return Err<_Signed>(failure);
      return Ok<_Signed>((media: _media(id, MediaStatus.awaitingUpload), ticket: _ticket(id)));
    });
    when(() => media.sendBytes(any(), any())).thenAnswer((_) async {
      await sendGate?.future;
      return sendError;
    });
    when(() => media.complete(any(), idempotencyKey: any(named: 'idempotencyKey'))).thenAnswer((call) async {
      final id = call.positionalArguments.single as String;
      return completed ?? Ok(_media(id, MediaStatus.ready));
    });
    container = ProviderContainer(
      overrides: [
        profileRepositoryProvider.overrideWithValue(this.profiles),
        imageSourceClientProvider.overrideWithValue(source),
        photoLibraryProvider.overrideWithValue(photos),
        imageSanitizerProvider.overrideWithValue(sanitizer),
        mediaRepositoryProvider.overrideWithValue(media),
      ],
      retry: (_, _) => null,
    );
    addTearDown(container.dispose);
    // Trang chủ theo dõi hồ sơ để chào bằng tên, Trang cá nhân theo dõi cả hai.
    if (homeOpen) container.listen(myProfileControllerProvider, (_, _) {});
    page = container.listen(myProfileControllerProvider, (_, _) {});
    screen = container.listen(avatarControllerProvider, (_, next) => states.add(next));
  }

  final media = _MockMedia();
  final FakeProfileRepository profiles;
  final source = FakeImageSource();
  final photos = FakePhotoLibrary();
  final sanitizer = FakeImageSanitizer(SanitizedImage(_bytes));
  final ids = ['B', 'C', 'D'];
  final kinds = <MediaKind>[];
  final states = <AvatarState>[];
  final signGates = <Completer<void>>[];
  final signFailures = <Failure?>[];
  Completer<void>? sendGate;
  MediaUploadError? sendError;
  Result<MediaObject>? completed;
  late final ProviderContainer container;
  late final ProviderSubscription<AsyncValue<MyProfile>> page;
  late final ProviderSubscription<AvatarState> screen;

  void closePage() {
    screen.close();
    page.close();
  }

  AvatarController get avatar => container.read(avatarControllerProvider.notifier);
  AvatarState get state => container.read(avatarControllerProvider);
  ProfileAvatar? get shown => container.read(myProfileControllerProvider).value?.avatar;
  AvatarFailed get failed => state as AvatarFailed;

  /// Lưới ảnh giữ cache từ lúc lấy đường dẫn tới khi giao ảnh.
  void hold() => container.read(photoCacheProvider).hold();

  Future<void> ready() => container.read(myProfileControllerProvider.future);

  /// Chọn ảnh rồi để mọi việc không bị giữ lại chạy hết.
  Future<void> pick() async {
    unawaited(avatar.pick(ImageOrigin.gallery));
    await pumpEventQueue();
  }
}

/// Máy chủ chụp hồ sơ lúc nhận yêu cầu, trả lời khi cổng mở: phản hồi về sau có thể mang giá trị cũ của phần kia.
class _SnapshotRepo extends FakeProfileRepository {
  _SnapshotRepo({super.profile});

  final saving = Completer<void>();
  final settingAvatar = Completer<void>();

  @override
  Future<Result<MyProfile>> saveMine(ProfileEdit edit) async {
    final reply = MyProfile(
      accountId: profile.accountId,
      displayName: edit.displayName,
      username: edit.username,
      bio: edit.bio,
      avatar: profile.avatar,
    );
    await saving.future;
    return Ok(reply);
  }

  @override
  Future<Result<MyProfile>> setAvatar(String mediaId) async {
    final reply = profile.withAvatar(ProfileAvatar(mediaId: mediaId, url: 'u', thumbUrl: 't'));
    await settingAvatar.future;
    return Ok(reply);
  }
}

void main() {
  setUpAll(() {
    registerFallbackValue(MediaKind.avatar);
    registerFallbackValue(_ticket('x'));
    registerFallbackValue(Uint8List(0));
  });

  test('TC-T169-4: tải kind = avatar rồi PUT đúng mediaId; ảnh mới chỉ hiện sau 200', () async {
    final rig = _Rig(avatar: _avatarA);
    await rig.ready();
    rig.profiles.avatarGate = Completer();
    await rig.pick();

    expect(rig.kinds, [MediaKind.avatar]);
    expect(rig.profiles.avatarCalls, ['B']);
    expect(rig.shown!.mediaId, 'A');
    expect(rig.state, isA<AvatarWorking>());

    rig.profiles.avatarGate!.complete();
    await pumpEventQueue();
    expect(rig.shown!.mediaId, 'B');
    expect((rig.state as AvatarChanged).removed, isFalse);
  });

  test('huỷ chọn ảnh: không đổi gì, không báo gì', () async {
    final rig = _Rig()..source.outcome = const ImagePickCancelled();
    await rig.ready();
    await rig.pick();

    expect(rig.state, isA<AvatarIdle>());
    expect(rig.profiles.avatarCalls, isEmpty);
    expect(rig.avatar.isBusy, isFalse);
  });

  group('TC-T169-5 · dừng', () {
    test('đang tải thì không gọi PUT, về ảnh cũ', () async {
      final rig = _Rig(avatar: _avatarA)..sendGate = Completer();
      await rig.ready();
      await rig.pick();
      expect((rig.state as AvatarWorking).canStop, isTrue);

      rig.avatar.stop();
      expect(rig.state, isA<AvatarIdle>());
      rig.sendGate!.complete();
      await pumpEventQueue();

      expect(rig.profiles.avatarCalls, isEmpty);
      expect(rig.shown!.mediaId, 'A');
      expect(rig.state, isA<AvatarIdle>());
    });

    test('đã gửi PUT thì không dừng được', () async {
      final rig = _Rig()..profiles.avatarGate = Completer();
      await rig.ready();
      await rig.pick();
      expect((rig.state as AvatarWorking).canStop, isFalse);

      rig.avatar.stop();
      expect(rig.state, isA<AvatarWorking>());
      rig.profiles.avatarGate!.complete();
      await pumpEventQueue();
      expect(rig.shown!.mediaId, 'B');
    });

    test('dừng ảnh trước rồi chọn ảnh khác: lời gọi cũ về muộn không gửi PUT lần nữa', () async {
      final late = Completer<void>();
      final rig = _Rig(avatar: _avatarA)..signGates.add(late);
      await rig.ready();
      await rig.pick();
      rig.avatar.stop();
      await rig.pick();
      expect(rig.profiles.avatarCalls, ['C']);

      late.complete();
      await pumpEventQueue();
      expect(rig.profiles.avatarCalls, ['C']);
      expect(rig.shown!.mediaId, 'C');

      await rig.avatar.undo();
      expect(rig.profiles.avatarCalls, ['C', 'A']);
    });
  });

  group('TC-T169-6 · hoàn tác', () {
    test('đổi A sang B: PUT lại A', () async {
      final rig = _Rig(avatar: _avatarA);
      await rig.ready();
      await rig.pick();
      await rig.avatar.undo();

      expect(rig.profiles.avatarCalls, ['B', 'A']);
      expect(rig.shown!.mediaId, 'A');
      expect(rig.state, isA<AvatarIdle>());
    });

    test('trước đó chưa có ảnh: DELETE', () async {
      final rig = _Rig();
      await rig.ready();
      await rig.pick();
      await rig.avatar.undo();

      expect(rig.profiles.avatarCalls, ['B', null]);
      expect(rig.shown, isNull);
    });

    test('bỏ ảnh A: báo đã bỏ, hoàn tác PUT lại A', () async {
      final rig = _Rig(avatar: _avatarA);
      await rig.ready();
      await rig.avatar.remove();
      expect((rig.state as AvatarChanged).removed, isTrue);
      expect(rig.shown, isNull);

      await rig.avatar.undo();
      expect(rig.profiles.avatarCalls, [null, 'A']);
      expect(rig.shown!.mediaId, 'A');
    });

    test('hết thông báo thì không hoàn tác được', () async {
      final rig = _Rig(avatar: _avatarA);
      await rig.ready();
      await rig.pick();
      rig.avatar.clear();
      await rig.avatar.undo();
      expect(rig.profiles.avatarCalls, ['B']);
    });
  });

  group('TASK-177 · quyền máy ảnh', () {
    Future<_Rig> denied() async {
      final rig = _Rig(avatar: _avatarA);
      await rig.ready();
      rig.source
        ..outcome = const ImagePickDenied()
        ..cameraGranted = false;
      await rig.avatar.pick(ImageOrigin.camera);
      return rig;
    }

    test('TC-T177-4: bị từ chối thì ảnh cũ còn, nút Mở Cài đặt, chọn ảnh khác được ngay', () async {
      final rig = await denied();
      expect((rig.failed.problem, rig.failed.fix), (AvatarProblem.cameraDenied, AvatarFix.openSettings));
      expect(rig.shown!.mediaId, 'A');
      expect(rig.profiles.avatarCalls, isEmpty);
      expect(rig.avatar.isBusy, isFalse);

      rig.source.outcome = const ImagePicked('/cache/anh.jpg');
      await rig.pick();
      expect(rig.shown!.mediaId, 'B');
    });

    test('AC-T177-7: đọc lại quyền, chưa có thì giữ câu, có rồi thì bỏ câu và không mở máy ảnh', () async {
      final rig = await denied();
      await rig.avatar.recheckCamera();
      expect(rig.failed.problem, AvatarProblem.cameraDenied);

      rig.source.cameraGranted = true;
      await rig.avatar.recheckCamera();
      expect(rig.state, isA<AvatarIdle>());
      expect(rig.source.origins, [ImageOrigin.camera]);
    });

    test('đọc lại quyền xong khi đã sang việc ảnh khác thì không xoá kết quả của việc đó', () async {
      final rig = await denied();
      final gate = rig.source.permissionGate = Completer<void>();
      rig.source.cameraGranted = true;
      final recheck = rig.avatar.recheckCamera();
      rig.source.outcome = const ImagePickFailed();
      await rig.pick();
      gate.complete();
      await recheck;
      expect(rig.failed.problem, AvatarProblem.pickerFailed);
    });

    test('đóng trang trong lúc đọc lại quyền thì không lỗi', () async {
      final rig = await denied();
      final gate = rig.source.permissionGate = Completer<void>();
      rig.source.cameraGranted = true;
      final recheck = rig.avatar.recheckCamera();
      rig.closePage();
      await pumpEventQueue();
      gate.complete();
      await expectLater(recheck, completes);
    });

    test('đang có câu lỗi khác thì không đọc quyền', () async {
      final rig = _Rig(avatar: _avatarA);
      await rig.ready();
      rig.source.outcome = const ImagePickFailed();
      await rig.pick();
      await rig.avatar.recheckCamera();
      expect(rig.source.permissionReads, 0);
      expect(rig.failed.problem, AvatarProblem.pickerFailed);
    });
  });

  group('TC-T178-12 · ảnh chọn từ lưới', () {
    const path = '/dcim/p1.jpg';

    Future<_Rig> start([void Function(_Rig rig)? arrange]) async {
      final rig = _Rig(avatar: _avatarA);
      await rig.ready();
      arrange?.call(rig);
      rig.hold();
      unawaited(rig.avatar.upload(path));
      await pumpEventQueue();
      return rig;
    }

    test('thành công: làm sạch đúng tệp, tải, gắn; không mở trình chọn ảnh', () async {
      final rig = await start((r) => r.sanitizer.gate = Completer());
      final working = rig.state as AvatarWorking;
      expect((working.isUploading, working.preview, working.canStop), (true, null, true));
      expect(rig.photos.clears, 0, reason: 'chưa làm sạch xong thì chưa dọn');

      rig.sanitizer.gate!.complete();
      await pumpEventQueue();
      expect(rig.sanitizer.paths, [path]);
      expect(rig.kinds, [MediaKind.avatar]);
      expect(rig.profiles.avatarCalls, ['B']);
      expect((rig.state as AvatarChanged).removed, isFalse);
      expect(rig.source.origins, isEmpty);
      expect(rig.photos.clears, 1);
    });

    test('dừng khi đang tải: không gọi PUT', () async {
      final rig = await start((r) => r.sendGate = Completer());
      rig.avatar.stop();
      rig.sendGate!.complete();
      await pumpEventQueue();
      expect(rig.profiles.avatarCalls, isEmpty);
      expect(rig.shown!.mediaId, 'A');
      expect(rig.photos.clears, 1);
    });

    test('dừng khi đang làm sạch: không tải lên, làm sạch xong mới dọn', () async {
      final rig = await start((r) => r.sanitizer.gate = Completer());
      rig.avatar.stop();
      await pumpEventQueue();
      expect(rig.photos.clears, 0);
      rig.sanitizer.gate!.complete();
      await pumpEventQueue();
      expect(rig.kinds, isEmpty);
      expect(rig.photos.clears, 1);
    });

    test('mất mạng rồi thử lại: tải lại ảnh đó, không đọc lại thư viện', () async {
      final rig = await start((r) => r.signFailures.add(const OfflineFailure()));
      expect((rig.failed.problem, rig.failed.fix), (AvatarProblem.offline, AvatarFix.retry));
      await rig.avatar.retry();
      expect(rig.sanitizer.paths, [path]);
      expect(rig.shown!.mediaId, 'C');
      expect(rig.photos.reads, isEmpty);
      expect(rig.source.origins, isEmpty);
      expect(rig.photos.clears, 1);
    });

    test('làm sạch lỗi: báo như TASK-169, vẫn dọn', () async {
      final rig = await start((r) => r.sanitizer.outcome = const ImageNotSanitized(ImageSanitizeError.unsupported));
      expect((rig.failed.problem, rig.failed.fix), (AvatarProblem.unsupported, AvatarFix.pickOther));
      expect(rig.kinds, isEmpty);
      expect(rig.photos.clears, 1);
    });

    test('đóng Trang cá nhân khi đang làm sạch: không tải lên, không lỗi, vẫn dọn', () async {
      final rig = await start((r) => r.sanitizer.gate = Completer());
      rig.closePage();
      await pumpEventQueue();
      rig.sanitizer.gate!.complete();
      await pumpEventQueue();
      expect(rig.kinds, isEmpty);
      expect(rig.profiles.avatarCalls, isEmpty);
      expect(rig.photos.clears, 1);
    });

    test('đang bận hoặc trang đã đóng: không nhận ảnh, báo lại để nơi gọi dọn', () async {
      final rig = await start((r) => r.sendGate = Completer());
      final avatar = rig.avatar;
      expect(await avatar.upload('/dcim/p2.jpg'), isFalse);
      rig.closePage();
      await pumpEventQueue();
      expect(await avatar.upload('/dcim/p2.jpg'), isFalse);
      expect(rig.sanitizer.paths, [path]);
    });

    test('ảnh đang xếp hàng ở lõi thì bị huỷ: không làm sạch, vẫn dọn', () async {
      final rig = _Rig()..source.gate = Completer();
      await rig.ready();
      final lane = rig.container.read(mediaUploadControllerProvider.notifier);
      unawaited(lane.pickAndUpload(kind: MediaKind.avatar, origin: ImageOrigin.gallery));
      rig.hold();
      final queued = lane.uploadFile(kind: MediaKind.avatar, path: path);
      await pumpEventQueue();
      lane.cancel();
      rig.source.gate!.complete();
      await queued;
      expect(rig.sanitizer.paths, isEmpty);
      expect(rig.photos.clears, 1);
    });

    test('ảnh từ máy ảnh, trình chọn ảnh: không dọn cache của thư viện ảnh', () async {
      final rig = _Rig();
      await rig.ready();
      await rig.pick();
      expect(rig.profiles.avatarCalls, ['B']);
      expect(rig.photos.clears, 0);
    });
  });

  group('TC-T169-7 · câu và nút theo §7', () {
    const other = AvatarFix.pickOther;
    const again = AvatarFix.retry;

    Future<AvatarFailed> afterUpload(void Function(_Rig rig) arrange) async {
      final rig = _Rig(avatar: _avatarA);
      await rig.ready();
      arrange(rig);
      await rig.pick();
      expect(rig.shown!.mediaId, 'A');
      expect(rig.profiles.avatarCalls, isEmpty);
      return rig.failed;
    }

    test('ảnh bị từ chối hoặc không xử lý được', () async {
      for (final (rejection, problem) in [
        (RejectionReason.moderationFailed, AvatarProblem.rejected),
        (RejectionReason.tooLarge, AvatarProblem.tooBig),
        (RejectionReason.unsupportedType, AvatarProblem.unsupported),
        (RejectionReason.unreadableImage, AvatarProblem.unusable),
        (null, AvatarProblem.unusable),
      ]) {
        final failed = await afterUpload(
          (r) => r.completed = Ok(_media('B', MediaStatus.rejected, rejection: rejection)),
        );
        expect((failed.problem, failed.fix), (problem, other), reason: '$rejection');
      }
      for (final (reason, problem, fix) in [
        (FailureReason.gpsStripFailed, AvatarProblem.unusable, other),
        (null, AvatarProblem.unusable, other),
        (FailureReason.moderationTimeout, AvatarProblem.generic, again),
      ]) {
        final failed = await afterUpload((r) => r.completed = Ok(_media('B', MediaStatus.failed, failure: reason)));
        expect((failed.problem, failed.fix), (problem, fix), reason: '$reason');
      }
    });

    test('lỗi trên máy và ở kho', () async {
      for (final (error, problem) in [
        (ImageSanitizeError.tooLarge, AvatarProblem.tooBig),
        (ImageSanitizeError.unsupported, AvatarProblem.unsupported),
        (ImageSanitizeError.metadataNotRemoved, AvatarProblem.unusable),
      ]) {
        final failed = await afterUpload((r) => r.sanitizer.outcome = ImageNotSanitized(error));
        expect((failed.problem, failed.fix), (problem, other), reason: '$error');
      }
      final picker = await afterUpload((r) => r.source.outcome = const ImagePickFailed());
      expect((picker.problem, picker.fix), (AvatarProblem.pickerFailed, other));
      for (final issue in [MediaUploadIssue.storeRejected, MediaUploadIssue.checkTimeout]) {
        final failed = await afterUpload((r) => r.sendError = MediaIssue(issue));
        expect((failed.problem, failed.fix), (AvatarProblem.generic, again), reason: '$issue');
      }
    });

    test('mã của Backend và lỗi mạng, cả lúc tải lẫn lúc gắn', () async {
      ApiFailure api(String code) => ApiFailure(code: code, messageVi: 'câu của $code');
      final cases = <(Failure, AvatarProblem, AvatarFix, String?)>[
        (api('MEDIA_NOT_FOUND'), AvatarProblem.unusable, other, 'câu của MEDIA_NOT_FOUND'),
        (api('MEDIA_KIND_MISMATCH'), AvatarProblem.unusable, other, 'câu của MEDIA_KIND_MISMATCH'),
        (api('MEDIA_REJECTED'), AvatarProblem.rejected, other, 'câu của MEDIA_REJECTED'),
        (api('MEDIA_NOT_READY'), AvatarProblem.generic, again, 'câu của MEDIA_NOT_READY'),
        (api('COMMON_RATE_LIMITED'), AvatarProblem.generic, again, 'câu của COMMON_RATE_LIMITED'),
        (api('COMMON_VALIDATION_FAILED'), AvatarProblem.unusable, other, null),
        (api('MEDIA_TOO_LARGE'), AvatarProblem.tooBig, other, null),
        (api('MEDIA_TYPE_UNSUPPORTED'), AvatarProblem.unsupported, other, null),
        (api('MEDIA_UPLOAD_MISSING'), AvatarProblem.generic, again, null),
        (const OfflineFailure(), AvatarProblem.offline, again, null),
        (const NetworkFailure(), AvatarProblem.generic, again, null),
        (const ServerFailure(messageVi: 'x'), AvatarProblem.generic, again, null),
        (const UnauthenticatedFailure(code: 'AUTH_TOKEN_EXPIRED'), AvatarProblem.generic, again, null),
      ];
      for (final (failure, problem, fix, message) in cases) {
        final uploading = await afterUpload((r) => r.signFailures.add(failure));
        expect((uploading.problem, uploading.fix, uploading.message), (problem, fix, message), reason: 'tải $failure');

        final rig = _Rig(avatar: _avatarA)..profiles.avatarFailure = failure;
        await rig.ready();
        await rig.pick();
        expect((rig.failed.problem, rig.failed.fix, rig.failed.message), (problem, fix, message), reason: 'gắn $failure');
        expect(rig.shown!.mediaId, 'A');
      }
    });
  });

  group('TC-T169-8 · thử lại', () {
    test('gắn lỗi: gửi lại đúng PUT, không tải lại', () async {
      final rig = _Rig()..profiles.avatarFailure = const OfflineFailure();
      await rig.ready();
      await rig.pick();
      rig.profiles.avatarFailure = null;
      await rig.avatar.retry();

      expect(rig.profiles.avatarCalls, ['B', 'B']);
      expect(rig.kinds, hasLength(1));
      expect(rig.state, isA<AvatarChanged>());
    });

    test('bỏ ảnh lỗi: gửi lại DELETE', () async {
      final rig = _Rig(avatar: _avatarA)..profiles.avatarFailure = const OfflineFailure();
      await rig.ready();
      await rig.avatar.remove();
      rig.profiles.avatarFailure = null;
      await rig.avatar.retry();

      expect(rig.profiles.avatarCalls, [null, null]);
      expect(rig.shown, isNull);
    });

    test('hoàn tác lỗi rồi thử lại: vẫn là hoàn tác, xong không báo thêm', () async {
      final rig = _Rig(avatar: _avatarA);
      await rig.ready();
      await rig.pick();
      rig.profiles.avatarFailure = const OfflineFailure();
      await rig.avatar.undo();
      expect(rig.failed.fix, AvatarFix.retry);
      rig.profiles.avatarFailure = null;
      await rig.avatar.retry();

      expect(rig.shown!.mediaId, 'A');
      expect(rig.state, isA<AvatarIdle>());
    });

    test('tải lỗi: tải lại, không mở thư viện lần nữa', () async {
      final rig = _Rig()..signFailures.add(const OfflineFailure());
      await rig.ready();
      await rig.pick();
      expect(rig.failed.problem, AvatarProblem.offline);
      await rig.avatar.retry();

      expect(rig.source.origins, hasLength(1));
      expect(rig.kinds, hasLength(2));
      expect(rig.shown!.mediaId, 'C');
    });
  });

  test('TC-T169-9: lưu hồ sơ và đổi ảnh cùng lúc, về theo thứ tự nào cũng còn cả tên mới và ảnh mới', () async {
    for (final saveFirst in [true, false]) {
      final repo = _SnapshotRepo(profile: _profile(avatar: _avatarA));
      final rig = _Rig(profiles: repo);
      await rig.ready();
      unawaited(
        rig.container
            .read(myProfileControllerProvider.notifier)
            .save(const ProfileEdit(displayName: 'Tên mới', username: 'ten_moi')),
      );
      await rig.pick();
      final gates = [repo.saving, repo.settingAvatar];
      for (final gate in saveFirst ? gates : gates.reversed) {
        gate.complete();
        await pumpEventQueue();
      }

      final profile = rig.container.read(myProfileControllerProvider).value!;
      expect((profile.displayName, profile.avatar?.mediaId), ('Tên mới', 'B'), reason: 'saveFirst: $saveFirst');
    }
  });

  test('TC-T169-10: đang tải thì đổi tài khoản, không gắn ảnh vào tài khoản sau', () async {
    final rig = _Rig()..sendGate = Completer();
    await rig.ready();
    await rig.pick();
    rig.profiles.profile = const MyProfile(accountId: 'tai-khoan-khac');
    rig.container.invalidate(myProfileControllerProvider);
    await rig.ready();
    rig.sendGate!.complete();
    await pumpEventQueue();

    expect(rig.profiles.avatarCalls, isEmpty);
    expect(rig.state, isA<AvatarIdle>());
    expect(rig.avatar.isBusy, isFalse);
  });

  group('TC-T169-19 · đóng Trang cá nhân', () {
    test('đang tải thì không gắn', () async {
      final rig = _Rig()..sendGate = Completer();
      await rig.ready();
      await rig.pick();
      rig.screen.close();
      await pumpEventQueue();
      rig.sendGate!.complete();
      await pumpEventQueue();
      expect(rig.profiles.avatarCalls, isEmpty);
    });

    test('PUT đã gửi thì hồ sơ vẫn nhận ảnh mới', () async {
      final rig = _Rig(avatar: _avatarA)..profiles.avatarGate = Completer();
      await rig.ready();
      await rig.pick();
      rig.screen.close();
      await pumpEventQueue();
      rig.profiles.avatarGate!.complete();
      await pumpEventQueue();
      expect(rig.shown!.mediaId, 'B');
    });

    // Đăng xuất đóng mọi màn; hồ sơ được dọn nhờ autoDispose nên không được giữ lại vì một lời gọi còn treo.
    test('đăng xuất khi PUT còn chờ rồi đăng nhập tài khoản khác: không thấy hồ sơ, ảnh của tài khoản trước', () async {
      final rig = _Rig(avatar: _avatarA, homeOpen: false)..profiles.avatarGate = Completer();
      await rig.ready();
      await rig.pick();
      rig.closePage();
      await pumpEventQueue();
      rig.profiles.profile = const MyProfile(accountId: 'tai-khoan-khac', displayName: 'Bình');
      rig.container.listen(myProfileControllerProvider, (_, _) {});
      await rig.ready();
      MyProfile profile() => rig.container.read(myProfileControllerProvider).value!;
      expect((profile().displayName, profile().avatar), ('Bình', null));

      rig.profiles.avatarGate!.complete();
      await pumpEventQueue();
      expect((profile().displayName, profile().avatar), ('Bình', null));
    });

    test('bấm Hoàn tác, Thử lại sau khi đã đóng trang: không lỗi, không gọi máy chủ', () async {
      final rig = _Rig(avatar: _avatarA);
      await rig.ready();
      await rig.pick();
      final avatar = rig.avatar;
      rig.closePage();
      await pumpEventQueue();
      await avatar.undo();
      await avatar.retry();
      expect(rig.profiles.avatarCalls, ['B']);
    });
  });

  test('TC-T169-20: màn khác đè lên lúc đang tải thì vẫn gắn, không chờ quay lại', () async {
    final rig = _Rig()..sendGate = Completer();
    await rig.ready();
    await rig.pick();
    rig.screen.pause();
    rig.sendGate!.complete();
    await pumpEventQueue();

    expect(rig.profiles.avatarCalls, ['B']);
    expect(rig.shown!.mediaId, 'B');
    rig.screen.resume();
    expect(rig.state, isA<AvatarChanged>());
  });

  test('TC-T169-21: chuẩn bị ảnh thì chưa có ảnh xem trước; tải tới khi gắn xong thì có', () async {
    final rig = _Rig()
      ..sanitizer.gate = Completer()
      ..sendGate = Completer()
      ..profiles.avatarGate = Completer();
    await rig.ready();
    await rig.pick();
    AvatarWorking working() => rig.state as AvatarWorking;
    expect((working().isUploading, working().preview, working().canStop), (true, null, true));

    rig.sanitizer.gate!.complete();
    await pumpEventQueue();
    expect((working().preview, working().canStop), (_bytes, true));

    rig.sendGate!.complete();
    await pumpEventQueue();
    expect((working().isUploading, working().preview, working().canStop), (true, _bytes, false));

    rig.profiles.avatarGate!.complete();
    await pumpEventQueue();
    expect(rig.state, isA<AvatarChanged>());
  });

  test('§4: đang bỏ ảnh, đang hoàn tác thì có vòng chờ, không phải đang tải', () async {
    final rig = _Rig(avatar: _avatarA)..profiles.avatarGate = Completer();
    await rig.ready();
    unawaited(rig.avatar.remove());
    await pumpEventQueue();
    final working = rig.state as AvatarWorking;
    expect((working.isUploading, working.canStop, working.preview), (false, false, null));
  });

  test('§6 mục 4: đang bận thì bỏ qua việc ảnh khác', () async {
    final rig = _Rig(avatar: _avatarA)..sendGate = Completer();
    await rig.ready();
    await rig.pick();
    await rig.avatar.remove();
    await rig.pick();
    expect(rig.profiles.avatarCalls, isEmpty);
    expect(rig.source.origins, hasLength(1));
  });
}
