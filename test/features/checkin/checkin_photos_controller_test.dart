// TASK-190 · TC-T190-1 → 8, 19, 21: danh sách ảnh của bài check-in và lượt tải của từng ảnh.
// TASK-194 · TC-T194-2, 7 → 11: dựng ảnh có bộ lọc, khung trước khi tải.

import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/media/image_sanitizer.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/media/domain/media_object.dart';
import 'package:travel_connect/core/shared/media/state/media_upload_controller.dart';
import 'package:travel_connect/features/checkin/data/photo_renderer.dart';
import 'package:travel_connect/features/checkin/domain/checkin_photo.dart';
import 'package:travel_connect/features/checkin/domain/photo_look.dart';
import 'package:travel_connect/features/checkin/state/checkin_photos_controller.dart';

import '../../support/fake_image_source.dart';

const _remote = [
  CheckinPhoto.onServer(mediaId: 'cu1', url: 'https://i.test/1'),
  CheckinPhoto.onServer(mediaId: 'cu2', url: 'https://i.test/2'),
];

/// Ảnh ở đường dẫn `a`, `b`… có cỡ 1, 2… byte, để nhận ra từng ảnh.
class _Rig {
  _Rig({List<CheckinPhoto> existing = const []}) : session = CheckinPhotoSession(existing: existing) {
    for (var i = 0; i < 10; i++) {
      sanitizer.outcomes[String.fromCharCode(97 + i)] = SanitizedImage(Uint8List(i + 1));
    }
    container = ProviderContainer(
      overrides: [
        imageSanitizerProvider.overrideWithValue(sanitizer),
        photoRendererProvider.overrideWithValue(renderer),
        mediaRepositoryProvider.overrideWithValue(repo),
        mediaUploadTimingProvider.overrideWithValue(
          MediaUploadTiming(
            createTimer: (duration, callback) {
              final timer = Timer(duration, callback);
              timers.add(timer);
              return timer;
            },
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    subscription = container.listen(checkinPhotosControllerProvider(session), (_, _) {});
  }

  final CheckinPhotoSession session;
  final sanitizer = FakeImageSanitizer(const ImageNotSanitized(ImageSanitizeError.unsupported));
  final renderer = FakePhotoRenderer();
  final repo = FakeMediaRepository();
  final timers = <Timer>[];
  late final ProviderContainer container;
  late final ProviderSubscription<List<CheckinPhoto>> subscription;

  CheckinPhotosController get controller => container.read(checkinPhotosControllerProvider(session).notifier);
  List<CheckinPhoto> get photos => container.read(checkinPhotosControllerProvider(session));
  List<int?> get sizes => [for (final photo in photos) photo.bytes?.length];
  List<CheckinPhotoStatus> get statuses => [for (final photo in photos) photo.status];
  List<String?> get mediaIds => [for (final photo in photos) photo.mediaId];

  Future<void> uploadAll() async {
    controller.uploadAll();
    await pumpEventQueue();
  }

  Future<void> setLook(
    int index, {
    PhotoFilter filter = PhotoFilter.original,
    PhotoFrame frame = PhotoFrame.none,
  }) async {
    controller.setLook(photos[index].id, (filter: filter, frame: frame));
    await pumpEventQueue();
  }

  Future<void> setCaption(String place, [int day = 30]) async {
    controller.setCaption((place: place, day: DateTime.utc(2026, 12, day)));
    await pumpEventQueue();
  }

  Future<void> retry(int index) async {
    controller.retry(photos[index].id);
    await pumpEventQueue();
  }
}

Result<MediaObject> _rejected(RejectionReason? reason) =>
    Ok(FakeMediaRepository.media('x', MediaStatus.rejected, rejection: reason));

void main() {
  test('TC-T190-1: ảnh mới nối vào cuối, đúng thứ tự chọn', () async {
    final rig = _Rig();
    await rig.controller.add(['c']);
    await rig.controller.add(['b', 'a']);
    expect(rig.sizes, [3, 2, 1]);
    expect(rig.statuses, everyElement(CheckinPhotoStatus.idle));
    expect(rig.repo.signs, isEmpty, reason: 'chưa bấm Tiếp thì chưa tải');
  });

  test('TC-T190-2: đang có 4 ảnh, thêm 3 thì lấy 2 và báo quá số', () async {
    final rig = _Rig();
    expect((await rig.controller.add(['a', 'b', 'c', 'd'])).overLimit, isFalse);
    expect((await rig.controller.add(['e', 'f', 'g'])).overLimit, isTrue);
    expect(rig.sizes, [1, 2, 3, 4, 5, 6]);
    expect(rig.sanitizer.paths, isNot(contains('g')));
  });

  test('ảnh vừa chọn hiện ngay là đang chuẩn bị; xoá lúc đó rồi hoàn tác vẫn có ảnh', () async {
    final rig = _Rig()..sanitizer.gate = Completer();
    final adding = rig.controller.add(['a', 'b']);
    await pumpEventQueue();
    expect(rig.statuses, [CheckinPhotoStatus.preparing, CheckinPhotoStatus.preparing]);
    rig.controller.remove(rig.photos.first.id);
    rig.sanitizer.gate!.complete();
    await adding;
    expect(rig.sizes, [2]);
    expect(rig.controller.undoRemove(), isTrue);
    expect(rig.sizes, [1, 2]);
    expect(rig.statuses, everyElement(CheckinPhotoStatus.idle));
  });

  test('§6.2, AC-T190-8: ảnh không làm sạch được thì bỏ và báo, ảnh khác vẫn vào', () async {
    final rig = _Rig();
    rig.sanitizer.outcomes
      ..['b'] = const ImageNotSanitized(ImageSanitizeError.tooLarge)
      ..['c'] = const ImageNotSanitized(ImageSanitizeError.unsupported)
      ..['d'] = const ImageNotSanitized(ImageSanitizeError.metadataNotRemoved);
    final result = await rig.controller.add(['a', 'b', 'c', 'd', 'e']);
    expect(rig.sizes, [1, 5]);
    expect(result.issues, [CheckinPhotoIssue.tooBig, CheckinPhotoIssue.unsupported, CheckinPhotoIssue.unusable]);
  });

  test('TC-T190-3: xoá ảnh 2 trong 3 rồi hoàn tác thì về đúng chỗ', () async {
    final rig = _Rig();
    await rig.controller.add(['a', 'b', 'c']);
    rig.controller.remove(rig.photos[1].id);
    expect(rig.sizes, [1, 3]);
    expect(rig.controller.undoRemove(), isTrue);
    expect(rig.sizes, [1, 2, 3]);
    expect(rig.controller.undoRemove(), isTrue, reason: 'không còn gì để hoàn tác thì không đổi');
    expect(rig.sizes, [1, 2, 3]);
  });

  test('hoàn tác khi đã đủ 6 ảnh thì không vượt quá', () async {
    final rig = _Rig();
    await rig.controller.add(['a', 'b', 'c', 'd', 'e', 'f']);
    rig.controller.remove(rig.photos.first.id);
    await rig.controller.add(['g']);
    expect(rig.controller.undoRemove(), isFalse);
    expect(rig.sizes, [2, 3, 4, 5, 6, 7]);
  });

  test('TC-T190-4: hai lượt cùng lúc, lượt ba chờ; cả ba gửi kind checkin', () async {
    final rig = _Rig();
    final gates = [for (var i = 1; i <= 3; i++) rig.repo.sendGates[i] = Completer<void>()];
    await rig.controller.add(['a', 'b', 'c']);
    await rig.uploadAll();
    expect(rig.repo.sent, [1, 2]);
    expect(rig.statuses, everyElement(CheckinPhotoStatus.uploading));
    gates[1].complete();
    await pumpEventQueue();
    expect(rig.repo.sent, [1, 2, 3]);
    expect(rig.statuses[1], CheckinPhotoStatus.ready);
    gates[0].complete();
    gates[2].complete();
    await pumpEventQueue();
    expect(rig.statuses, everyElement(CheckinPhotoStatus.ready));
    expect(rig.mediaIds, ['m1', 'm2', 'm3']);
    expect(rig.repo.signs.map((s) => s.kind).toSet(), {MediaKind.checkin});
  });

  test('TC-T190-5: ảnh 2 mất mạng lúc xin chữ ký; thử lại gửi đúng key cũ, ảnh 1 giữ nguyên', () async {
    final rig = _Rig();
    rig.repo.signReplies.addAll([null, const Err(OfflineFailure())]);
    await rig.controller.add(['a', 'b']);
    await rig.uploadAll();
    expect(rig.statuses, [CheckinPhotoStatus.ready, CheckinPhotoStatus.failed]);
    expect(rig.photos[1].issue, CheckinPhotoIssue.offline);
    expect(rig.sizes, [1, 2]);

    await rig.retry(1);
    expect(rig.mediaIds, ['m1', 'm2']);
    expect(rig.repo.signKeys, hasLength(3));
    expect(rig.repo.signKeys[2], rig.repo.signKeys[1]);
    expect(rig.repo.signKeys[1], isNot(rig.repo.signKeys[0]));
  });

  group('TC-T190-6', () {
    final cases = <(String, void Function(FakeMediaRepository), CheckinPhotoIssue, bool)>[
      ('nội dung', (r) => r.completeReplies[1] = _rejected(RejectionReason.moderationFailed), CheckinPhotoIssue.rejected, false),
      ('quá cỡ', (r) => r.completeReplies[1] = _rejected(RejectionReason.tooLarge), CheckinPhotoIssue.tooBig, false),
      ('không đọc được', (r) => r.completeReplies[1] = _rejected(RejectionReason.unreadableImage), CheckinPhotoIssue.unusable, false),
      ('lý do lạ', (r) => r.completeReplies[1] = _rejected(null), CheckinPhotoIssue.unusable, false),
      (
        'kiểm quá lâu',
        (r) => r.completeReplies[1] = Ok(
          FakeMediaRepository.media('x', MediaStatus.failed, failure: FailureReason.moderationTimeout),
        ),
        CheckinPhotoIssue.checkTimeout,
        true,
      ),
      (
        'kho trả 4xx',
        (r) => r.sendErrors[1] = const MediaIssue(MediaUploadIssue.storeRejected),
        CheckinPhotoIssue.uploadFailed,
        true,
      ),
    ];
    for (final (name, arrange, issue, canRetry) in cases) {
      test(name, () async {
        final rig = _Rig();
        arrange(rig.repo);
        await rig.controller.add(['a']);
        await rig.uploadAll();
        expect(rig.photos.single.issue, issue);
        expect(rig.photos.single.canRetry, canRetry);

        await rig.retry(0);
        await rig.uploadAll();
        expect(rig.statuses.single, canRetry ? CheckinPhotoStatus.ready : CheckinPhotoStatus.failed);
        expect(rig.repo.signKeys.toSet(), hasLength(canRetry ? 2 : 1));
      });
    }
  });

  test('§7: mã lỗi máy chủ', () async {
    for (final (code, issue, canRetry, message) in [
      ('MEDIA_TOO_LARGE', CheckinPhotoIssue.tooBig, false, null),
      ('MEDIA_TYPE_UNSUPPORTED', CheckinPhotoIssue.unsupported, false, null),
      ('MEDIA_UPLOAD_MISSING', CheckinPhotoIssue.notReceived, true, null),
      ('MEDIA_NOT_FOUND', CheckinPhotoIssue.uploadFailed, true, 'câu của máy chủ'),
      ('COMMON_VALIDATION_FAILED', CheckinPhotoIssue.uploadFailed, true, 'câu của máy chủ'),
      ('COMMON_RATE_LIMITED', CheckinPhotoIssue.uploadFailed, true, 'câu của máy chủ'),
    ]) {
      final rig = _Rig();
      rig.repo.signReplies.add(Err(ApiFailure(code: code, messageVi: 'câu của máy chủ')));
      await rig.controller.add(['a']);
      await rig.uploadAll();
      expect((rig.photos.single.issue, rig.photos.single.canRetry), (issue, canRetry), reason: code);
      expect(rig.photos.single.serverMessage, message, reason: code);
    }
    for (final failure in const [NetworkFailure(), ServerFailure()]) {
      final rig = _Rig();
      rig.repo.signReplies.add(Err(failure));
      await rig.controller.add(['a']);
      await rig.uploadAll();
      expect(rig.photos.single.issue, CheckinPhotoIssue.uploadFailed);
      expect(rig.photos.single.canRetry, isTrue);
    }
  });

  test('TC-T190-7: thêm ảnh sau khi tải xong thì chỉ tải ảnh mới', () async {
    final rig = _Rig();
    await rig.controller.add(['a', 'b']);
    await rig.uploadAll();
    await rig.controller.add(['c']);
    await rig.uploadAll();
    expect(rig.repo.sent, [1, 2, 3]);
    expect(rig.mediaIds, ['m1', 'm2', 'm3']);
  });

  test('TC-T190-19: ảnh đã có trên máy chủ không tải lại, đứng trước ảnh mới', () async {
    final rig = _Rig(existing: _remote);
    expect(rig.controller.isChanged, isFalse);
    await rig.controller.add(['a']);
    expect(rig.controller.isChanged, isTrue);
    await rig.uploadAll();
    expect(rig.repo.sent, [1]);
    expect(rig.mediaIds, ['cu1', 'cu2', 'm1']);
    rig.controller.remove(rig.photos.last.id);
    expect(rig.controller.isChanged, isFalse);
  });

  test('TC-T190-21: tải lại tất cả từ byte đã giữ; ảnh trên máy chủ giữ nguyên', () async {
    final rig = _Rig(existing: [_remote.first]);
    await rig.controller.add(['a', 'b', 'c']);
    await rig.uploadAll();
    expect(rig.mediaIds, ['cu1', 'm1', 'm2', 'm3']);
    rig.controller.uploadAgain();
    expect(rig.mediaIds, ['cu1', null, null, null]);
    await pumpEventQueue();
    expect(rig.mediaIds, ['cu1', 'm4', 'm5', 'm6']);
    expect(rig.sizes, [null, 1, 2, 3]);
    expect(rig.repo.signKeys.toSet(), hasLength(6));
  });

  test('§6.5: xoá ảnh đang tải thì dừng, nhường chỗ cho ảnh chờ; hoàn tác thì chờ bấm lại', () async {
    final rig = _Rig();
    final gate = rig.repo.sendGates[1] = Completer<void>();
    rig.repo.sendGates[2] = Completer<void>();
    await rig.controller.add(['a', 'b', 'c']);
    await rig.uploadAll();
    rig.controller.remove(rig.photos.first.id);
    await pumpEventQueue();
    expect(rig.repo.sent, [1, 2, 3]);
    expect(rig.controller.undoRemove(), isTrue);
    expect(rig.statuses.first, CheckinPhotoStatus.idle);
    gate.complete();
    await pumpEventQueue();
    expect(rig.statuses.first, CheckinPhotoStatus.idle, reason: 'lượt đã dừng về muộn thì bỏ');
    await rig.uploadAll();
    expect(rig.statuses.first, CheckinPhotoStatus.ready);
    expect(rig.repo.sent, [1, 2, 3, 1]);
  });

  test('§6.5: hoàn tác ảnh đã tải xong thì dùng tiếp; ảnh lỗi thì còn thử lại đúng key', () async {
    final rig = _Rig();
    rig.repo.signReplies.addAll([null, const Err(OfflineFailure())]);
    await rig.controller.add(['a', 'b']);
    await rig.uploadAll();
    rig.controller.remove(rig.photos.first.id);
    rig.controller.undoRemove();
    expect(rig.mediaIds.first, 'm1');
    rig.controller.remove(rig.photos.last.id);
    rig.controller.undoRemove();
    expect(rig.photos.last.canRetry, isTrue);
    await rig.uploadAll();
    expect(rig.mediaIds, ['m1', 'm2']);
    expect(rig.repo.signKeys[2], rig.repo.signKeys[1]);
    expect(rig.repo.sent, [1, 2]);
  });

  test('TC-T190-8: đóng màn khi đang tải thì ngừng hỏi và không giữ ảnh', () async {
    final rig = _Rig();
    rig.repo.completeReplies[1] = Ok(FakeMediaRepository.media('m1', MediaStatus.processing));
    await rig.controller.add(['a']);
    await rig.uploadAll();
    expect(rig.statuses.single, CheckinPhotoStatus.checking);
    expect(rig.timers.where((t) => t.isActive), isNotEmpty);

    rig.subscription.close();
    await pumpEventQueue();
    expect(rig.timers.where((t) => t.isActive), isEmpty);
    // Riverpod 3.5.0 chưa có `provider.exist` mà lời báo bỏ `exists` nhắc tới.
    // ignore: deprecated_member_use
    expect(rig.container.exists(checkinPhotosControllerProvider(rig.session)), isFalse);
    expect(rig.photos, isEmpty, reason: 'mở lại là danh sách mới');
    expect(rig.repo.fetches, isEmpty);
  });

  group('TASK-194 · bộ lọc và khung', () {
    test('TC-T194-2: Gốc, Không khung thì tải thẳng ảnh đã làm sạch', () async {
      final rig = _Rig();
      await rig.controller.add(['a', 'b']);
      await rig.setLook(0, filter: PhotoFilter.sea);
      await rig.setLook(0);
      await rig.uploadAll();
      expect(rig.renderer.calls, isEmpty);
      expect(rig.repo.sent, [1, 2]);
    });

    test('AC-T194-1, 2: mỗi ảnh một lựa chọn; bản gửi lên là bản đã dựng từ ảnh gốc', () async {
      final rig = _Rig();
      await rig.controller.add(['a', 'b']);
      await rig.setLook(1, filter: PhotoFilter.night, frame: PhotoFrame.film);
      expect([for (final p in rig.photos) p.look], [
        originalLook,
        (filter: PhotoFilter.night, frame: PhotoFrame.film),
      ]);
      expect(rig.renderer.calls, isEmpty, reason: 'chưa bấm Tiếp thì chưa dựng');
      await rig.uploadAll();
      expect(rig.repo.sent, unorderedEquals([1, 200 + PhotoFilter.night.index]));
      expect(rig.sizes, [1, 2], reason: 'ảnh gốc còn nguyên');
      expect(rig.statuses, everyElement(CheckinPhotoStatus.ready));
    });

    test('TC-T194-7: đổi bộ lọc của ảnh 2 đã tải thì chỉ ảnh 2 dựng và tải lại', () async {
      final rig = _Rig();
      await rig.controller.add(['a', 'b', 'c']);
      await rig.uploadAll();
      expect(rig.mediaIds, ['m1', 'm2', 'm3']);
      await rig.setLook(1, filter: PhotoFilter.warm);
      expect(rig.mediaIds, ['m1', null, 'm3']);
      await rig.uploadAll();
      expect(rig.mediaIds, ['m1', 'm4', 'm3']);
      expect(rig.renderer.calls.single.source, 2);
      expect(rig.repo.sent.last, 200 + PhotoFilter.warm.index);
      expect(rig.repo.signKeys.toSet(), hasLength(4));

      await rig.setLook(1, filter: PhotoFilter.warm);
      expect(rig.mediaIds[1], 'm4', reason: 'chọn lại đúng mục đang chọn thì không đổi gì');
    });

    test('TC-T194-8: bấm Biển, Ấm, Phim cũ liền nhau: bản cuối là Phim cũ, một lượt tải', () async {
      final rig = _Rig();
      await rig.controller.add(['a']);
      for (final filter in [PhotoFilter.sea, PhotoFilter.warm, PhotoFilter.oldFilm]) {
        await rig.setLook(0, filter: filter);
      }
      await rig.uploadAll();
      expect(rig.repo.sent, [100 + PhotoFilter.oldFilm.index]);
    });

    test('§6.7: đổi trong lúc đang dựng thì bỏ bản cũ về muộn', () async {
      final rig = _Rig();
      final gate = rig.renderer.gates[1] = Completer<void>();
      await rig.controller.add(['a']);
      await rig.setLook(0, filter: PhotoFilter.sea);
      await rig.uploadAll();
      expect(rig.statuses, [CheckinPhotoStatus.rendering]);
      expect(rig.photos.single.isBusy, isTrue);
      await rig.setLook(0, filter: PhotoFilter.warm);
      expect(rig.statuses, [CheckinPhotoStatus.idle]);
      await rig.uploadAll();
      expect(rig.renderer.calls, hasLength(1), reason: 'mỗi lần dựng một ảnh');
      gate.complete();
      await pumpEventQueue();
      expect([for (final call in rig.renderer.calls) call.look.filter], [PhotoFilter.sea, PhotoFilter.warm]);
      expect(rig.repo.sent, [100 + PhotoFilter.warm.index]);
      expect(rig.statuses, [CheckinPhotoStatus.ready]);
    });

    test('đổi trong lúc đang tải thì dừng lượt cũ, tải bản mới bằng key khác', () async {
      final rig = _Rig();
      final gate = rig.repo.sendGates[1] = Completer<void>();
      await rig.controller.add(['a']);
      await rig.uploadAll();
      await rig.setLook(0, filter: PhotoFilter.clear);
      gate.complete();
      await pumpEventQueue();
      expect(rig.mediaIds, [null]);
      await rig.uploadAll();
      expect(rig.mediaIds, ['m2']);
      expect(rig.repo.signKeys.toSet(), hasLength(2));
    });

    test('đổi sau khi tải lỗi: tải bản mới bằng key mới, không gửi lại bản cũ', () async {
      final rig = _Rig();
      rig.repo.signReplies.add(const Err(OfflineFailure()));
      await rig.controller.add(['a']);
      await rig.uploadAll();
      expect(rig.photos.single.issue, CheckinPhotoIssue.offline);
      await rig.setLook(0, filter: PhotoFilter.sea);
      expect(rig.photos.single.issue, isNull);
      await rig.uploadAll();
      expect(rig.repo.sent, [100 + PhotoFilter.sea.index]);
      expect(rig.repo.signKeys.toSet(), hasLength(2));
    });

    test('§6.6: mỗi lần dựng một ảnh, ảnh không cần dựng tải ngay', () async {
      final rig = _Rig();
      final gate = rig.renderer.gates[1] = Completer<void>();
      await rig.controller.add(['a', 'b', 'c']);
      await rig.setLook(0, filter: PhotoFilter.sea);
      await rig.setLook(1, filter: PhotoFilter.sea);
      await rig.uploadAll();
      expect(rig.repo.sent, [3]);
      gate.complete();
      await pumpEventQueue();
      expect(rig.renderer.mostAtOnce, 1);
      expect(rig.repo.sent, [3, 101, 201]);
      expect(rig.statuses, everyElement(CheckinPhotoStatus.ready));
    });

    test('TC-T194-9: ảnh có khung in tên nơi chỉ dựng và tải sau khi có nơi', () async {
      final rig = _Rig();
      await rig.controller.add(['a', 'b']);
      await rig.setLook(1, frame: PhotoFrame.placeCard);
      await rig.uploadAll();
      expect(rig.repo.sent, [1]);
      expect(rig.statuses, [CheckinPhotoStatus.ready, CheckinPhotoStatus.idle]);
      expect(rig.renderer.calls, isEmpty);

      await rig.setCaption('Quán nhỏ');
      expect(rig.renderer.calls.single.caption, (place: 'Quán nhỏ', day: DateTime.utc(2026, 12, 30)));
      expect(rig.repo.sent, [1, 200]);
      expect(rig.mediaIds, ['m1', 'm2']);
    });

    test('TC-T194-10: đổi ngày, đổi nơi thì chỉ ảnh có khung in chữ dựng và tải lại', () async {
      final rig = _Rig();
      await rig.controller.add(['a', 'b', 'c', 'd']);
      await rig.setLook(1, frame: PhotoFrame.instant);
      await rig.setLook(2, filter: PhotoFilter.sea, frame: PhotoFrame.film);
      await rig.uploadAll();
      await rig.setCaption('Quán nhỏ');
      final before = rig.mediaIds;
      expect(before, everyElement(isNotNull));
      final renders = rig.renderer.calls.length;

      await rig.setCaption('Quán nhỏ');
      expect(rig.mediaIds, before, reason: 'không đổi gì thì không tải lại');

      await rig.setCaption('Quán nhỏ', 29);
      expect([for (var i = 0; i < 4; i++) rig.mediaIds[i] == before[i]], [true, false, true, true]);
      expect(rig.renderer.calls.length, renders + 1);
      expect(rig.renderer.calls.last.caption.day, DateTime.utc(2026, 12, 29));

      await rig.setCaption('Biển Mỹ Khê', 29);
      expect(rig.renderer.calls.length, renders + 2);
      expect(rig.renderer.calls.last.caption.place, 'Biển Mỹ Khê');
      expect(rig.mediaIds, everyElement(isNotNull));
    });

    test('đổi ngày trong lúc đang dựng: bản in ngày cũ không được tải', () async {
      final rig = _Rig();
      final gate = rig.renderer.gates[1] = Completer<void>();
      await rig.controller.add(['a']);
      await rig.setLook(0, frame: PhotoFrame.placeCard);
      await rig.setCaption('Quán nhỏ');
      await rig.setCaption('Quán nhỏ', 28);
      gate.complete();
      await pumpEventQueue();
      expect([for (final call in rig.renderer.calls) call.caption.day!.day], [30, 28]);
      expect(rig.repo.sent, [100]);
      expect(rig.statuses, [CheckinPhotoStatus.ready]);
    });

    test('đổi ngày khi ảnh có khung vừa bị xoá: hoàn tác rồi tải thì in ngày mới', () async {
      final rig = _Rig();
      await rig.controller.add(['a', 'b']);
      await rig.setLook(0, frame: PhotoFrame.placeCard);
      await rig.setCaption('Quán nhỏ');
      rig.controller.remove(rig.photos.first.id);
      await rig.setCaption('Quán nhỏ', 28);
      rig.controller.undoRemove();
      expect(rig.mediaIds.first, isNull);
      await rig.uploadAll();
      expect(rig.renderer.calls.last.caption.day!.day, 28);
    });

    test('TC-T194-11: dựng lỗi thì giữ ảnh; Thử lại dựng lại; Dùng ảnh gốc tải ảnh gốc', () async {
      final rig = _Rig();
      const broken = ImageNotSanitized(ImageSanitizeError.unsupported);
      rig.renderer.outcomes.addAll([broken, broken]);
      await rig.controller.add(['a', 'b']);
      await rig.setLook(0, filter: PhotoFilter.sea);
      await rig.uploadAll();
      expect((rig.photos.first.issue, rig.photos.first.canRetry), (CheckinPhotoIssue.lookFailed, true));
      expect(rig.sizes, [1, 2]);
      expect(rig.statuses.last, CheckinPhotoStatus.ready, reason: 'ảnh khác vẫn tải');

      await rig.retry(0);
      expect(rig.renderer.calls, hasLength(2));
      expect(rig.photos.first.issue, CheckinPhotoIssue.lookFailed);

      rig.controller.useOriginal(rig.photos.first.id);
      await pumpEventQueue();
      expect(rig.renderer.calls, hasLength(2));
      expect(rig.photos.first.look, originalLook);
      expect(rig.repo.sent, [2, 1]);
      expect(rig.statuses, everyElement(CheckinPhotoStatus.ready));
    });

    test('§7: dựng xong quá 10 MB thì báo quá lớn; đổi bộ lọc thì dùng lại được', () async {
      final rig = _Rig();
      rig.renderer.outcomes.add(const ImageNotSanitized(ImageSanitizeError.tooLarge));
      await rig.controller.add(['a']);
      await rig.setLook(0, filter: PhotoFilter.sea);
      await rig.uploadAll();
      expect((rig.photos.single.issue, rig.photos.single.canRetry), (CheckinPhotoIssue.tooBig, false));
      await rig.setLook(0);
      await rig.uploadAll();
      expect(rig.statuses, [CheckinPhotoStatus.ready]);
    });

    test('xoá ảnh đang dựng: không tải; hoàn tác thì chờ bấm lại', () async {
      final rig = _Rig();
      final gate = rig.renderer.gates[1] = Completer<void>();
      await rig.controller.add(['a']);
      await rig.setLook(0, filter: PhotoFilter.sea);
      await rig.uploadAll();
      rig.controller.remove(rig.photos.single.id);
      gate.complete();
      await pumpEventQueue();
      expect(rig.repo.sent, isEmpty);
      rig.controller.undoRemove();
      expect(rig.statuses, [CheckinPhotoStatus.idle]);
      await rig.uploadAll();
      expect(rig.repo.sent, [101]);
    });

    test('máy chủ mất ảnh: tải lại bản đã dựng, không dựng lần nữa', () async {
      final rig = _Rig();
      await rig.controller.add(['a']);
      await rig.setLook(0, filter: PhotoFilter.sea);
      await rig.uploadAll();
      rig.controller.uploadAgain();
      await pumpEventQueue();
      expect(rig.repo.sent, [101, 101]);
      expect(rig.renderer.calls, hasLength(1));
      expect(rig.mediaIds, ['m2']);
    });

    test('đóng màn lúc đang dựng: không lỗi, không dựng ảnh sau', () async {
      final rig = _Rig();
      final gate = rig.renderer.gates[1] = Completer<void>();
      await rig.controller.add(['a', 'b']);
      await rig.setLook(0, filter: PhotoFilter.sea);
      await rig.setLook(1, filter: PhotoFilter.sea);
      await rig.uploadAll();
      rig.subscription.close();
      await pumpEventQueue();
      gate.complete();
      await pumpEventQueue();
      expect(rig.renderer.calls, hasLength(1));
      expect(rig.repo.sent, isEmpty);
    });

    test('ảnh đã có trên máy chủ: không đổi được, không đổi theo ngày', () async {
      final rig = _Rig(existing: _remote);
      await rig.setLook(0, filter: PhotoFilter.sea, frame: PhotoFrame.placeCard);
      await rig.setCaption('Quán nhỏ');
      expect(rig.photos.first.look, originalLook);
      expect(rig.mediaIds, ['cu1', 'cu2']);
      expect(rig.controller.isChanged, isFalse);
    });
  });

  test('đóng màn lúc đang làm sạch: không lỗi, không làm sạch ảnh sau', () async {
    final rig = _Rig()..sanitizer.gate = Completer();
    final adding = rig.controller.add(['a', 'b']);
    await pumpEventQueue();
    rig.subscription.close();
    await pumpEventQueue();
    rig.sanitizer.gate!.complete();
    await adding;
    expect(rig.sanitizer.paths, ['a']);
  });
}
