// Check-in trên `travel-backend` staging thật (community-api v0.3 §2.7, §2.10, §2.12), không mock: TC-T188-21, TC-T191-19,
// TC-T192-22, TC-T193-18.
// Bỏ qua khi không truyền API_BASE_URL. Chạy:
//   flutter test test/staging/community_checkin_staging_test.dart --dart-define-from-file=config/staging.json
//
// Ca cần đăng nhập chạy khi truyền thêm `--dart-define=STAGING_ID_TOKEN=<token>` của một tài khoản thử.

import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/location/location_service.dart';
import 'package:travel_connect/core/media/image_sanitizer.dart';
import 'package:travel_connect/core/media/image_source_client.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/network/uuid_v7.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/data/feed_api.dart';
import 'package:travel_connect/core/shared/community/data/remote_feed_repository.dart';
import 'package:travel_connect/core/shared/community/domain/community_models.dart';
import 'package:travel_connect/core/shared/media/data/direct_uploader.dart';
import 'package:travel_connect/core/shared/media/data/media_api.dart';
import 'package:travel_connect/core/shared/media/data/remote_media_repository.dart';
import 'package:travel_connect/core/shared/media/domain/media_object.dart';
import 'package:travel_connect/core/shared/media/state/media_upload_controller.dart';
import 'package:travel_connect/features/checkin/data/checkin_api.dart';
import 'package:travel_connect/features/checkin/data/remote_checkin_repository.dart';
import 'package:travel_connect/features/checkin/domain/checkin_repository.dart';
import 'package:travel_connect/features/checkin/state/checkin_form_controller.dart';

import '../support/fake_image_source.dart';

const _baseUrl = String.fromEnvironment('API_BASE_URL');
const _idToken = String.fromEnvironment('STAGING_ID_TOKEN');

T _ok<T>(Result<T> result) => (result as Ok<T>).value;

/// Trung tâm Đà Nẵng, không phải vị trí của ai.
const _center = GeoPoint(16.0678, 108.2208);

CheckinRepository _repo(String? token) {
  final client = ApiClient(baseUrl: _baseUrl, tokens: StaticAccessTokenSource(token));
  addTearDown(client.close);
  return RemoteCheckinRepository(CheckinApi(client));
}

void main() {
  test('không token thì bị từ chối', () async {
    final result = await _repo(null).suggestPlaces();
    expect((result as Err).failure, isA<UnauthenticatedFailure>());
  }, skip: _baseUrl.isEmpty ? 'chưa truyền API_BASE_URL' : null);

  test('TC-T191-19: gợi ý quanh trung tâm Đà Nẵng, tìm không dấu', () async {
    final repo = _repo(_idToken);
    final suggestions = (await repo.suggestPlaces(near: _center) as Ok<CheckinSuggestions>).value;
    expect(suggestions.nearby, isNotEmpty);
    expect([for (final p in suggestions.nearby) p.distanceMeters], everyElement(lessThanOrEqualTo(2000)));

    final found = (await repo.searchPlaces('bao tang', near: _center) as Ok<List<CheckinPlace>>).value;
    expect(found, isNotEmpty);
    expect(found.length, lessThanOrEqualTo(8));
  }, skip: _baseUrl.isEmpty || _idToken.isEmpty ? 'cần API_BASE_URL và STAGING_ID_TOKEN' : null);

  test('TC-T188-21: đọc bảng tin, mở bài check-in đầu tiên, lưu rồi bỏ lưu', () async {
    final client = ApiClient(baseUrl: _baseUrl, tokens: StaticAccessTokenSource(_idToken));
    addTearDown(client.close);
    final repo = RemoteFeedRepository(feed: FeedApi(client));

    final feed = _ok(await repo.fetchFeed(FeedTab.forYou, limit: 50));
    final first = feed.items.whereType<CheckinPost>().where((p) => !p.isMine && !p.isSaved).firstOrNull;
    if (first == null) {
      markTestSkipped('Bảng tin chưa có check-in của người khác: mới kiểm phần đọc bảng tin.');
      return;
    }

    expect(_ok(await repo.fetchPost(first.id)), isA<CheckinPost>());
    addTearDown(() => repo.setCheckinSaved(first.id, false));
    expect(_ok(await repo.setCheckinSaved(first.id, true)), isTrue);
    expect(_ok(await repo.fetchPost(first.id)).isSaved, isTrue);
    expect(_ok(await repo.setCheckinSaved(first.id, false)), isFalse);
    expect(_ok(await repo.fetchPost(first.id)).isSaved, isFalse);
  }, skip: _baseUrl.isEmpty || _idToken.isEmpty ? 'cần API_BASE_URL và STAGING_ID_TOKEN' : null);

  test('TC-T192-22, TC-T193-18: đăng bài Chỉ mình tôi, gửi lại, sửa, sửa bằng bản cũ, xoá hai lần', () async {
    final client = ApiClient(baseUrl: _baseUrl, tokens: StaticAccessTokenSource(_idToken));
    addTearDown(client.close);
    final repo = RemoteCheckinRepository(CheckinApi(client));
    final place = _ok(await repo.searchPlaces('bao tang', near: _center)).first;

    final uploader = DirectUploader();
    addTearDown(uploader.close);
    final container = ProviderContainer(
      overrides: [
        imageSourceClientProvider.overrideWithValue(FakeImageSource()),
        imageSanitizerProvider.overrideWithValue(
          FakeImageSanitizer(SanitizedImage(File('assets/photos/cham.jpg').readAsBytesSync())),
        ),
        mediaRepositoryProvider.overrideWithValue(RemoteMediaRepository(api: MediaApi(client), uploader: uploader)),
      ],
    );
    addTearDown(container.dispose);
    container.listen(mediaUploadControllerProvider, (_, _) {});
    await container
        .read(mediaUploadControllerProvider.notifier)
        .pickAndUpload(kind: MediaKind.checkin, origin: ImageOrigin.gallery);
    final photo = (container.read(mediaUploadControllerProvider) as MediaUploadReady).media;

    final draft = CheckinDraft(
      placeId: place.id,
      mediaIds: [photo.mediaId],
      story: 'Bài thử, **chỉ mình tôi**',
      ratings: const {CheckinAspect.space: 4},
      costVnd: 60000,
      visibility: PostVisibility.private,
      visitedOn: vietnamToday(DateTime.now()),
    );
    final key = generateUuidV7();
    final id = _ok(await repo.createPost(draft, idempotencyKey: key));
    // Bài thử không để lại trên staging, kể cả khi ca đỏ giữa chừng.
    addTearDown(() => client.delete('/api/app/v1/community/posts/$id', parse: (_) {}));

    final feed = RemoteFeedRepository(feed: FeedApi(client));
    final post = _ok(await feed.fetchPost(id)) as CheckinPost;
    expect((post.place.placeId, post.caption), (place.id, 'Bài thử, **chỉ mình tôi**'));
    expect((post.ratings?.space, post.costVnd, post.visibility), (4, 60000, PostVisibility.private));
    expect(post.isVerified, isFalse);
    expect(_ok(await repo.createPost(draft, idempotencyKey: key)), id);

    String? codeOf(Result<Object?> result) => switch (result) {
      Err(failure: ApiFailure(:final code)) => code,
      _ => null,
    };
    final edit = CheckinEdit(version: post.version, story: 'Bài thử đã sửa', cost: (vnd: null));
    expect(await repo.updatePost(id, edit), isA<Ok<void>>());
    final edited = _ok(await feed.fetchPost(id)) as CheckinPost;
    expect((edited.version, edited.caption, edited.costVnd), (post.version + 1, 'Bài thử đã sửa', null));
    expect((edited.ratings?.space, edited.photos.length), (4, 1));
    expect(codeOf(await repo.updatePost(id, edit)), 'COMMUNITY_POST_VERSION_CONFLICT');

    expect(await repo.deletePost(id), isA<Ok<void>>());
    expect(codeOf(await feed.fetchPost(id)), 'COMMUNITY_POST_NOT_FOUND');
    expect(codeOf(await client.delete<void>('/api/app/v1/community/posts/$id', parse: (_) {})), 'COMMUNITY_POST_NOT_FOUND');
    expect(await repo.deletePost(id), isA<Ok<void>>());
  }, timeout: const Timeout(Duration(minutes: 3)), skip: _baseUrl.isEmpty || _idToken.isEmpty ? 'cần API_BASE_URL và STAGING_ID_TOKEN' : null);
}
