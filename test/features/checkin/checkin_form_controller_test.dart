// TASK-192 · TC-T192-3 → 11, 19: nội dung bài check-in, lúc đăng và các lỗi khi đăng.

import 'dart:async';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/location/location_consent.dart';
import 'package:travel_connect/core/location/location_service.dart';
import 'package:travel_connect/core/media/image_sanitizer.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/domain/community_models.dart';
import 'package:travel_connect/core/shared/community/presentation/story_text.dart';
import 'package:travel_connect/core/shared/community/state/shared_post_revision.dart';
import 'package:travel_connect/core/shared/media/domain/media_object.dart';
import 'package:travel_connect/core/shared/media/state/media_upload_controller.dart';
import 'package:travel_connect/features/checkin/domain/checkin_photo.dart';
import 'package:travel_connect/features/checkin/domain/checkin_repository.dart';
import 'package:travel_connect/features/checkin/presentation/checkin_form_screen.dart';
import 'package:travel_connect/features/checkin/state/checkin_form_controller.dart';
import 'package:travel_connect/features/checkin/state/checkin_photos_controller.dart';
import 'package:travel_connect/features/checkin/state/checkin_places_controller.dart';

import '../../support/fake_checkin_repository.dart';
import '../../support/fake_image_source.dart';

const _here = GeoPoint(16.0544, 108.2022);

/// 10:00 ngày 31/12 giờ Việt Nam.
final _morning = DateTime.utc(2026, 12, 31, 3);
final _today = DateTime.utc(2026, 12, 31);

Result<Never> _api(String code) => Err(ApiFailure(code: code, messageVi: 'câu của máy chủ'));

/// Ảnh ở đường dẫn `a`, `b`… có cỡ 1, 2… byte, để nhận ra từng ảnh.
class _Rig {
  _Rig({DateTime? now, List<CheckinPhoto> existing = const []})
    : now = now ?? _morning,
      session = CheckinPhotoSession(existing: existing) {
    for (var i = 0; i < 6; i++) {
      sanitizer.outcomes[String.fromCharCode(97 + i)] = SanitizedImage(Uint8List(i + 1));
    }
    container = ProviderContainer(
      overrides: [
        imageSanitizerProvider.overrideWithValue(sanitizer),
        mediaRepositoryProvider.overrideWithValue(media),
        checkinRepositoryProvider.overrideWithValue(repo),
        checkinClockProvider.overrideWithValue(() => this.now),
      ],
      retry: (_, _) => null,
    );
    addTearDown(container.dispose);
    subscription = container.listen(checkinFormControllerProvider(session), (_, _) {});
    container.listen(checkinPhotosControllerProvider(session), (_, _) {});
  }

  DateTime now;
  final CheckinPhotoSession session;
  final sanitizer = FakeImageSanitizer(const ImageNotSanitized(ImageSanitizeError.unsupported));
  final media = FakeMediaRepository();
  final repo = FakeCheckinRepository();
  late final ProviderContainer container;
  late final ProviderSubscription<CheckinFormState> subscription;

  CheckinFormController get form => container.read(checkinFormControllerProvider(session).notifier);
  CheckinFormState get state => container.read(checkinFormControllerProvider(session));
  CheckinPhotosController get photos => container.read(checkinPhotosControllerProvider(session).notifier);
  List<CheckinPhoto> get photoList => container.read(checkinPhotosControllerProvider(session));

  /// Có [paths] trong bài và một quán ăn cách 100 m.
  Future<void> fill([List<String> paths = const ['a', 'b']]) async {
    await photos.add(paths);
    form.setPlace(checkinPlace('p1', type: CheckinPlaceType.dining, distanceMeters: 100), _here);
  }

  List<String> get keys => [for (final post in repo.posts) post.key];
  CheckinDraft get lastDraft => repo.posts.last.draft;
}

CheckinPostIssue _issue(CheckinPostResult? result) => (result as CheckinNotPosted).issue;

void main() {
  test('đăng được khi chỉ có ảnh và nơi; danh sách đang mở được báo đọc lại', () async {
    final rig = _Rig();
    await rig.fill();
    final result = await rig.form.submit();
    expect((result as CheckinPosted).postId, 'bai-1');
    expect(result.visibility, PostVisibility.followers);
    final draft = rig.lastDraft;
    expect((draft.placeId, draft.story, draft.costVnd), ('p1', null, null));
    expect(draft.ratings, isEmpty);
    expect((draft.visitedOn, draft.location?.lat), (_today, _here.lat));
    expect(rig.container.read(sharedPostRevisionProvider), 1);
  });

  group('TC-T192-3: khoá gửi lại', () {
    for (final failure in const [OfflineFailure(), NetworkFailure(), ServerFailure()]) {
      test('${failure.runtimeType} rồi bấm lại: cùng khoá, dữ liệu còn nguyên', () async {
        final rig = _Rig();
        await rig.fill();
        rig.form.setStory('Ngon');
        rig.repo.postReplies.add(Err(failure));
        final first = await rig.form.submit();
        expect(_issue(first), failure is OfflineFailure ? CheckinPostIssue.offline : CheckinPostIssue.other);
        expect((rig.state.story, rig.state.place?.id, rig.photoList.length), ('Ngon', 'p1', 2));
        expect(await rig.form.submit(), isA<CheckinPosted>());
        expect(rig.keys[1], rig.keys[0]);
        expect(rig.container.read(sharedPostRevisionProvider), 1);
      });
    }

    test('chọn lại đúng nơi đó, GPS lệch vài mét: cùng khoá', () async {
      final rig = _Rig();
      await rig.fill();
      rig.repo.postReplies.add(const Err(NetworkFailure()));
      await rig.form.submit();
      rig.form.setPlace(rig.state.place!, GeoPoint(_here.lat + 0.00002, _here.lng - 0.00002));
      await rig.form.submit();
      expect(rig.keys[1], rig.keys[0]);
    });

    test('sửa lời kể rồi bấm lại: khoá mới', () async {
      final rig = _Rig();
      await rig.fill();
      rig.repo.postReplies.add(const Err(OfflineFailure()));
      await rig.form.submit();
      rig.form.setStory('Ngon');
      await rig.form.submit();
      expect(rig.keys[1], isNot(rig.keys[0]));
    });
  });

  test('ngừng dùng vị trí khi đang viết: bỏ toạ độ, cho lại cũng không gửi toạ độ cũ', () async {
    final rig = _Rig();
    final consent = rig.container.read(locationConsentProvider.notifier)..set(true);
    await rig.fill();
    consent.set(false);
    await pumpEventQueue();
    expect(rig.state.location, isNull);
    consent.set(true);
    await rig.form.submit();
    expect(rig.lastDraft.location, isNull);
  });

  test('TC-T192-4: còn ảnh đang tải thì chờ rồi gửi đúng một lần, theo thứ tự', () async {
    final rig = _Rig();
    await rig.fill();
    final gates = [rig.media.sendGates[1] = Completer<void>(), rig.media.sendGates[2] = Completer<void>()];
    final submitting = rig.form.submit();
    await pumpEventQueue();
    expect((rig.state.phase, rig.repo.posts.length), (CheckinPostPhase.waitingPhotos, 0));
    gates[1].complete();
    await pumpEventQueue();
    expect((rig.state.phase, rig.repo.posts.length), (CheckinPostPhase.waitingPhotos, 0));
    gates[0].complete();
    await submitting;
    expect(rig.lastDraft.mediaIds, [for (final photo in rig.photoList) photo.mediaId]);
    expect((rig.repo.posts.length, rig.lastDraft.mediaIds.length), (1, 2));
    expect(rig.state.phase, CheckinPostPhase.idle);
  });

  group('TC-T192-5: ảnh hỏng', () {
    test('một ảnh bị từ chối: không gửi', () async {
      final rig = _Rig();
      await rig.fill();
      rig.media.completeReplies[2] = Ok(
        FakeMediaRepository.media('m2', MediaStatus.rejected, rejection: RejectionReason.moderationFailed),
      );
      expect(_issue(await rig.form.submit()), CheckinPostIssue.photosUnusable);
      expect((rig.repo.posts.length, rig.state.phase), (0, CheckinPostPhase.idle));
    });

    test('ảnh mất mạng: báo mất mạng, bấm lại thì tải lại rồi gửi', () async {
      final rig = _Rig();
      await rig.fill();
      rig.media.sendErrors[2] = const MediaRequestFailed(OfflineFailure());
      expect(_issue(await rig.form.submit()), CheckinPostIssue.offline);
      expect(rig.repo.posts, isEmpty);
      expect(await rig.form.submit(), isA<CheckinPosted>());
    });
  });

  group('TC-T192-6: tự gửi lại', () {
    for (final code in ['MEDIA_NOT_READY', 'COMMON_IDEMPOTENCY_IN_PROGRESS']) {
      testWidgets('$code một lần rồi được: chờ 2 giây, cùng khoá', (tester) async {
        final rig = _Rig();
        await rig.fill();
        rig.repo.postReplies.add(_api(code));
        CheckinPostResult? result;
        unawaited(rig.form.submit().then((value) => result = value));
        await tester.pump(const Duration(milliseconds: 1900));
        expect((rig.repo.posts.length, rig.state.phase), (1, CheckinPostPhase.posting));
        await tester.pump(const Duration(milliseconds: 200));
        expect(result, isA<CheckinPosted>());
        expect(rig.keys, [rig.keys[0], rig.keys[0]]);
      });
    }

    testWidgets('vẫn lỗi thì báo câu của máy chủ, bấm lại dùng khoá cũ', (tester) async {
      final rig = _Rig();
      await rig.fill();
      rig.repo.postReplies.addAll([_api('MEDIA_NOT_READY'), _api('MEDIA_NOT_READY')]);
      CheckinPostResult? result;
      unawaited(rig.form.submit().then((value) => result = value));
      await tester.pump(const Duration(seconds: 2));
      await tester.pump(const Duration(seconds: 5));
      expect((_issue(result), (result! as CheckinNotPosted).message), (CheckinPostIssue.other, 'câu của máy chủ'));
      expect(rig.repo.posts.length, 2);
      unawaited(rig.form.submit());
      await tester.pump();
      expect(rig.keys.toSet().length, 1);
    });

    test('COMMON_IDEMPOTENCY_KEY_MISMATCH: bấm lại dùng khoá mới', () async {
      final rig = _Rig();
      await rig.fill();
      rig.repo.postReplies.add(_api('COMMON_IDEMPOTENCY_KEY_MISMATCH'));
      expect(_issue(await rig.form.submit()), CheckinPostIssue.other);
      await rig.form.submit();
      expect(rig.keys[1], isNot(rig.keys[0]));
    });
  });

  test('TC-T192-7: MEDIA_NOT_FOUND thì tải lại mọi ảnh, giữ thứ tự và nội dung', () async {
    final rig = _Rig();
    await rig.fill();
    rig.form.setStory('Ngon');
    rig.repo.postReplies.add(_api('MEDIA_NOT_FOUND'));
    expect(_issue(await rig.form.submit()), CheckinPostIssue.photosReloading);
    await pumpEventQueue();
    expect(rig.media.signKeys.length, 4);
    expect(await rig.form.submit(), isA<CheckinPosted>());
    expect(rig.repo.posts[0].draft.mediaIds, ['m1', 'm2']);
    expect(rig.lastDraft.mediaIds, ['m3', 'm4']);
    expect([for (final photo in rig.photoList) photo.bytes!.length], [1, 2]);
    expect(rig.lastDraft.story, 'Ngon');
    expect(rig.keys[1], isNot(rig.keys[0]));
  });

  group('TC-T192-8: MEDIA_IN_USE', () {
    test('sau một lần gửi không có trả lời: bài có thể đã lên', () async {
      final rig = _Rig();
      await rig.fill();
      rig.repo.postReplies.addAll([const Err(OfflineFailure()), _api('MEDIA_IN_USE')]);
      await rig.form.submit();
      rig.form.setStory('Ngon');
      expect(_issue(await rig.form.submit()), CheckinPostIssue.maybePosted);
    });

    test('ngay lần đầu: ảnh nằm trong bài khác', () async {
      final rig = _Rig();
      await rig.fill();
      rig.repo.postReplies.add(_api('MEDIA_IN_USE'));
      expect(_issue(await rig.form.submit()), CheckinPostIssue.photoInOtherPost);
    });
  });

  for (final (code, issue) in [
    ('COMMUNITY_PLACE_NOT_FOUND', CheckinPostIssue.placeGone),
    ('MEDIA_KIND_MISMATCH', CheckinPostIssue.photoRefused),
    ('MEDIA_REJECTED', CheckinPostIssue.photoRefused),
    ('COMMON_RATE_LIMITED', CheckinPostIssue.other),
    ('COMMON_VALIDATION_FAILED', CheckinPostIssue.other),
    ('COMMUNITY_PHOTO_LIMIT_EXCEEDED', CheckinPostIssue.other),
  ]) {
    test('$code kèm câu của máy chủ', () async {
      final rig = _Rig();
      await rig.fill();
      rig.repo.postReplies.add(_api(code));
      final result = await rig.form.submit() as CheckinNotPosted;
      expect((result.issue, result.message), (issue, 'câu của máy chủ'));
      expect(rig.state.phase, CheckinPostPhase.idle);
    });
  }

  group('TC-T192-9: đổi sang nơi không bán đồ ăn', () {
    test('bỏ điểm Đồ ăn, giữ các mặt khác', () async {
      final rig = _Rig();
      await rig.fill();
      rig.form
        ..rate(CheckinAspect.food, 5)
        ..rate(CheckinAspect.price, 4)
        ..setPlace(checkinPlace('bien'), _here);
      await rig.form.submit();
      expect(rig.lastDraft.ratings, {CheckinAspect.price: 4});
    });

    test('chỉ chấm Đồ ăn: không còn điểm nào', () async {
      final rig = _Rig();
      await rig.fill();
      rig.form
        ..rate(CheckinAspect.food, 5)
        ..setPlace(checkinPlace('bien'), _here);
      await rig.form.submit();
      expect(rig.lastDraft.ratings, isEmpty);
    });
  });

  test('bỏ điểm đã chấm', () async {
    final rig = _Rig();
    await rig.fill();
    rig.form
      ..rate(CheckinAspect.space, 3)
      ..rate(CheckinAspect.space, null);
    expect(rig.state.ratings, isEmpty);
  });

  test('lời kể: bỏ khoảng trắng hai đầu, trống thì không gửi', () async {
    final rig = _Rig();
    await rig.fill();
    rig.form.setStory('  Ngon \n');
    rig.repo.postReplies.add(const Err(OfflineFailure()));
    await rig.form.submit();
    expect(rig.lastDraft.story, 'Ngon');
    rig.form.setStory(' \n ');
    await rig.form.submit();
    expect(rig.lastDraft.story, isNull);
  });

  group('TC-T192-11: ngày theo giờ Việt Nam', () {
    test('mở lúc 23:50, đăng lúc 00:10: giữ ngày đã chọn, không gửi vị trí', () async {
      final rig = _Rig(now: DateTime.utc(2026, 12, 31, 16, 50));
      await rig.fill();
      expect(rig.state.visitedOn, _today);
      rig.now = DateTime.utc(2026, 12, 31, 17, 10);
      await rig.form.submit();
      expect((rig.lastDraft.visitedOn, rig.lastDraft.location), (_today, null));
    });

    test('00:10 giờ Việt Nam đã là ngày mới dù giờ quốc tế chưa sang', () {
      expect(_Rig(now: DateTime.utc(2026, 12, 31, 17, 10)).state.visitedOn, DateTime.utc(2027));
    });

    test('chọn ngày đã qua: không gửi vị trí', () async {
      final rig = _Rig();
      await rig.fill();
      rig.form.setVisitedOn(DateTime.utc(2026, 12, 29));
      await rig.form.submit();
      expect((rig.lastDraft.visitedOn, rig.lastDraft.location), (DateTime.utc(2026, 12, 29), null));
    });
  });

  test('TC-T192-19: gọi đăng hai lần liền chỉ gửi một lần', () async {
    final rig = _Rig();
    await rig.fill();
    final first = rig.form.submit();
    expect(await rig.form.submit(), isNull);
    expect(await first, isA<CheckinPosted>());
    expect(rig.repo.posts.length, 1);
  });

  group('bỏ luồng giữa chừng', () {
    test('lúc chờ ảnh: không gửi bài', () async {
      final rig = _Rig();
      await rig.fill();
      final gate = rig.media.sendGates[1] = Completer<void>();
      final submitting = rig.form.submit();
      await pumpEventQueue();
      rig.container.dispose();
      gate.complete();
      expect(await submitting, isNull);
      expect(rig.repo.posts, isEmpty);
    });

    test('hết phiên lúc đang gửi: bỏ nội dung và kết quả của phiên trước', () async {
      final rig = _Rig();
      await rig.fill();
      rig.form.setStory('Ngon');
      final gate = rig.repo.postGate = Completer<void>();
      final submitting = rig.form.submit();
      await pumpEventQueue();
      expect(rig.state.phase, CheckinPostPhase.posting);
      rig.container.updateOverrides([
        imageSanitizerProvider.overrideWithValue(rig.sanitizer),
        mediaRepositoryProvider.overrideWithValue(rig.media),
        checkinRepositoryProvider.overrideWithValue(FakeCheckinRepository()),
        checkinClockProvider.overrideWithValue(() => rig.now),
      ]);
      expect((rig.state.story, rig.state.place, rig.state.phase), ('', null, CheckinPostPhase.idle));
      gate.complete();
      expect(await submitting, isNull);
      expect(rig.state.phase, CheckinPostPhase.idle);
    });
  });

  group('TC-T192-10: dòng vị trí', () {
    final l10n = lookupAppLocalizations(const Locale('vi'));
    ({String text, bool isHere}) note({
      int? meters,
      bool isKnown = true,
      GeoPoint? location = _here,
      DateTime? visitedOn,
    }) => checkinLocationNote(
      l10n,
      place: isKnown ? checkinPlace('p', distanceMeters: meters) : checkinPlace('p').withoutDistance(),
      location: location,
      visitedOn: visitedOn ?? _today,
      today: _today,
    );
    const unverified = 'Bài sẽ ghi “Chưa xác thực vị trí”.';

    test('theo khoảng cách và ngày', () {
      expect(note(meters: 1000), (text: 'Bạn đang ở đây', isHere: true));
      expect(note(meters: 1010), (text: 'Bạn đang cách địa điểm này 1,0 km. $unverified', isHere: false));
      expect(note().text, 'Nơi này chưa có vị trí trên bản đồ. $unverified');
      expect(note(location: null).text, 'Chưa bật vị trí. $unverified');
      expect(
        note(meters: 10, visitedOn: DateTime.utc(2026, 12, 30)).text,
        'Check-in cho ngày đã qua. $unverified',
      );
    });

    test('chưa đo được khoảng cách thì không nói nơi thiếu vị trí', () {
      expect(
        note(isKnown: false),
        (text: 'Chưa biết bạn cách địa điểm này bao xa. Bài có thể ghi “Chưa xác thực vị trí”.', isHere: false),
      );
    });
  });

  group('ô lời kể', () {
    StoryEditingController editor([String text = '']) {
      final controller = StoryEditingController();
      addTearDown(controller.dispose);
      if (text.isNotEmpty) {
        controller.value = TextEditingValue(text: text, selection: TextSelection.collapsed(offset: text.length));
      }
      return controller;
    }

    void select(StoryEditingController c, int from, int to) =>
        c.selection = TextSelection(baseOffset: from, extentOffset: to);
    void type(StoryEditingController c, String text) {
      final at = c.selection;
      c.value = TextEditingValue(
        text: at.textBefore(c.text) + text + at.textAfter(c.text),
        selection: TextSelection.collapsed(offset: at.start + text.length),
      );
    }

    test('đậm, nghiêng đoạn đang chọn; bấm lại thì bỏ', () {
      final c = editor('Mì rất ngon');
      select(c, 3, 11);
      c.toggle(StoryStyle.bold);
      expect((c.markdown, c.has(StoryStyle.bold)), ('Mì **rất ngon**', true));
      select(c, 7, 11);
      c.toggle(StoryStyle.italic);
      expect(c.markdown, 'Mì **rất *ngon***');
      select(c, 3, 11);
      c.toggle(StoryStyle.bold);
      expect(c.markdown, 'Mì rất *ngon*');
    });

    test('bật In đậm rồi gõ tiếng Việt: chữ bộ gõ thay vẫn đậm, tắt rồi gõ thì thường', () {
      final c = editor('a ');
      c.toggle(StoryStyle.bold);
      type(c, 'd');
      c.value = const TextEditingValue(text: 'a đ', selection: TextSelection.collapsed(offset: 3));
      type(c, 'ẹp');
      expect(c.markdown, 'a **đẹp**');
      c.toggle(StoryStyle.bold);
      type(c, ' quá');
      expect(c.markdown, 'a **đẹp** quá');
    });

    test('chèn, xoá chữ trước đoạn đậm không làm lệch', () {
      final c = editor('aab');
      select(c, 2, 3);
      c.toggle(StoryStyle.bold);
      c.selection = const TextSelection.collapsed(offset: 1);
      type(c, 'xx');
      expect(c.markdown, 'axxa**b**');
      c.value = const TextEditingValue(text: 'ab', selection: TextSelection.collapsed(offset: 1));
      expect(c.markdown, 'a**b**');
    });

    test('danh sách: thêm, bỏ ở mọi dòng đang chọn', () {
      final c = editor('một\nhai\nba');
      c.selection = const TextSelection.collapsed(offset: 5);
      c.toggleList();
      expect((c.text, c.markdown, c.isList), ('một\n• hai\nba', 'một\n- hai\nba', true));
      expect(c.selection, const TextSelection.collapsed(offset: 7));
      select(c, 0, c.text.length);
      c.toggleList();
      expect(c.markdown, '- một\n- hai\n- ba');
      c.toggleList();
      expect(c.markdown, 'một\nhai\nba');
    });

    test('dòng danh sách chưa có chữ thì không gửi dấu', () {
      final c = editor();
      c.toggleList();
      expect((c.text, c.markdown), ('• ', ''));
    });

    test('tối đa 2.000 ký tự, đếm cả dấu định dạng; dán dài thì cắt', () {
      final c = editor('a' * 1998);
      type(c, 'bcd');
      expect(c.markdown, '${'a' * 1998}bc');
      select(c, 0, 5);
      c.toggle(StoryStyle.bold);
      expect((c.markdown.length, c.has(StoryStyle.bold)), (2000, false));
      c.toggleList();
      expect(c.text.startsWith('•'), isFalse);
      type(c, '');
      c.selection = const TextSelection.collapsed(offset: 1);
      type(c, '😀' * 10);
      expect(c.markdown.length, inInclusiveRange(1999, 2000));
      expect(c.markdown.runes.any((r) => r >= 0xD800 && r <= 0xDFFF), isFalse);
    });

    test('định dạng bất kỳ: bài hiện ra đúng như ô chữ', () {
      final random = Random(192);
      for (var round = 0; round < 3000; round++) {
        final c = editor([for (var i = 0; i < 12; i++) 'abc  \n'[random.nextInt(6)]].join());
        final marks = {for (final style in StoryStyle.values) style: <int>{}};
        for (var i = 0; i < 4; i++) {
          final from = random.nextInt(12);
          final to = from + 1 + random.nextInt(12 - from);
          final style = StoryStyle.values[random.nextInt(2)];
          select(c, from, to);
          final isOn = c.has(style);
          c.toggle(style);
          final range = [for (var k = from; k < to; k++) k];
          isOn ? marks[style]!.removeAll(range) : marks[style]!.addAll(range);
        }
        final seen = <String>[];
        for (final line in parseStory(c.markdown)) {
          for (final run in line.runs) {
            for (final char in run.text.split('')) {
              if (char.trim().isNotEmpty) seen.add('$char${run.bold}${run.italic}');
            }
          }
        }
        expect(seen, [
          for (final (i, char) in c.text.split('').indexed)
            if (char.trim().isNotEmpty)
              '$char${marks[StoryStyle.bold]!.contains(i)}${marks[StoryStyle.italic]!.contains(i)}',
        ], reason: 'lượt $round: ${c.markdown}');
      }
    });
  });
}
