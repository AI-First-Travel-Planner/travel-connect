// TASK-016 · TC-13, TASK-167 · TC-T167-13, TASK-169 · TC-T169-18: gọi `travel-backend` staging thật cho community-api §2.1, không mock. Bỏ qua khi không truyền
// API_BASE_URL. Chạy:
//   flutter test test/staging --dart-define-from-file=config/staging.json
//
// Ca không token luôn chạy. Ca đọc, lưu, kiểm tên cần ID token của một tài khoản thử trên staging; truyền thêm
// `--dart-define=STAGING_ID_TOKEN=<token>` thì chạy, không truyền thì bỏ qua (CI chưa có tài khoản thật).
// Ca lưu đổi hồ sơ của tài khoản thử: chỉ dùng tài khoản dành cho test.

import 'dart:convert';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/media/image_sanitizer.dart';
import 'package:travel_connect/core/media/image_source_client.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/media/data/direct_uploader.dart';
import 'package:travel_connect/core/shared/media/data/media_api.dart';
import 'package:travel_connect/core/shared/media/data/remote_media_repository.dart';
import 'package:travel_connect/core/shared/media/domain/media_object.dart';
import 'package:travel_connect/core/shared/media/state/media_upload_controller.dart';
import 'package:travel_connect/features/profile/data/community_profile_api.dart';
import 'package:travel_connect/features/profile/data/remote_profile_repository.dart';
import 'package:travel_connect/features/profile/domain/my_profile.dart';

import '../support/fake_image_source.dart';

const _baseUrl = String.fromEnvironment('API_BASE_URL');
const _idToken = String.fromEnvironment('STAGING_ID_TOKEN');

/// JPEG 64×32, không có EXIF.
final _jpeg = base64Decode(
  '/9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAAYEBQYFBAYGBQYHBwYIChAKCgkJChQODwwQFxQYGBcUFhYaHSUfGhsjHBYWICwgIyYn'
  'KSopGR8tMC0oMCUoKSj/2wBDAQcHBwoIChMKChMoGhYaKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgo'
  'KCgoKCgoKCj/wAARCAAgAEADASIAAhEBAxEB/8QAFgABAQEAAAAAAAAAAAAAAAAAAAUG/8QAFBABAAAAAAAAAAAAAAAAAAAAAP/E'
  'ABcBAQEBAQAAAAAAAAAAAAAAAAAIBgf/xAAUEQEAAAAAAAAAAAAAAAAAAAAA/9oADAMBAAIRAxEAPwDJAM67OAAggKBT8AAvAJ+U'
  'CAAggKBT8AA//9k=',
);

RemoteProfileRepository _repo(String? token, void Function(ApiClient) keep) {
  final client = ApiClient(baseUrl: _baseUrl, tokens: StaticAccessTokenSource(token));
  keep(client);
  return RemoteProfileRepository(api: CommunityProfileApi(client));
}

void main() {
  final clients = <ApiClient>[];
  tearDown(() {
    for (final c in clients) {
      c.close();
    }
    clients.clear();
  });

  group('community-api trên staging, không token', skip: _baseUrl.isEmpty ? 'chưa truyền API_BASE_URL' : null, () {
    test('GET /community/me/profile bị từ chối bằng lỗi chưa đăng nhập', () async {
      final result = await _repo(null, clients.add).fetchMine();

      expect((result as Err).failure, isA<UnauthenticatedFailure>());
    });

    test('PUT /community/me/profile bị từ chối, không lưu được gì', () async {
      final result = await _repo(null, clients.add).saveMine(const ProfileEdit(displayName: 'Thử', username: 'thu_staging'));

      expect((result as Err).failure, isA<UnauthenticatedFailure>());
    });
  });

  group(
    'community-api trên staging, có token',
    skip: _baseUrl.isEmpty || _idToken.isEmpty ? 'chưa truyền API_BASE_URL hoặc STAGING_ID_TOKEN' : null,
    () {
      test('đọc, lưu tên người dùng ngẫu nhiên, kiểm lại tên vừa lưu là của mình', () async {
        final repo = _repo(_idToken, clients.add);
        final before = ((await repo.fetchMine()) as Ok<MyProfile>).value;

        final username = 'tc13_${Random().nextInt(1 << 30).toRadixString(36)}';
        final saved = await repo.saveMine(ProfileEdit(
          displayName: before.displayName ?? 'Tài khoản thử',
          username: username,
          bio: before.bio,
        ));

        expect((saved as Ok<MyProfile>).value.username, username);
        expect(((await repo.isUsernameAvailable(username)) as Ok<bool>).value, isTrue);
      });

      test('TC-T167-13 · lưu public rồi private, đọc lại đúng; trả lại giá trị ban đầu', () async {
        final repo = _repo(_idToken, clients.add);
        final before = ((await repo.fetchMine()) as Ok<MyProfile>).value;
        // Tài khoản thử chưa có tên người dùng thì giữ tên thử (PUT bắt buộc có tên).
        final username = before.username ?? 'tc167_${Random().nextInt(1 << 30).toRadixString(36)}';
        ProfileEdit edit(ProfileVisibility visibility) => ProfileEdit(
              displayName: before.displayName ?? 'Tài khoản thử',
              username: username,
              bio: before.bio,
              visibility: visibility,
            );
        addTearDown(() async {
          final restore = _repo(_idToken, clients.add);
          expect(await restore.saveMine(edit(before.visibility)), isA<Ok<MyProfile>>());
        });

        for (final visibility in [ProfileVisibility.public, ProfileVisibility.private]) {
          expect(await repo.saveMine(edit(visibility)), isA<Ok<MyProfile>>());
          expect(((await repo.fetchMine()) as Ok<MyProfile>).value.visibility, visibility);
        }
      });

      test('TC-T169-18 · tải ảnh, đặt làm ảnh đại diện, bỏ hai lần, đặt lại ảnh cũ; trả lại ảnh ban đầu', () async {
        final repo = _repo(_idToken, clients.add);
        final before = ((await repo.fetchMine()) as Ok<MyProfile>).value.avatar;
        addTearDown(() async {
          final restore = _repo(_idToken, clients.add);
          final back = before == null ? await restore.removeAvatar() : await restore.setAvatar(before.mediaId);
          expect(back, isA<Ok<MyProfile>>());
        });
        final client = ApiClient(baseUrl: _baseUrl, tokens: const StaticAccessTokenSource(_idToken));
        clients.add(client);
        final uploader = DirectUploader();
        addTearDown(uploader.close);
        final container = ProviderContainer(
          overrides: [
            imageSourceClientProvider.overrideWithValue(FakeImageSource()),
            imageSanitizerProvider.overrideWithValue(FakeImageSanitizer(SanitizedImage(_jpeg))),
            mediaRepositoryProvider.overrideWithValue(RemoteMediaRepository(api: MediaApi(client), uploader: uploader)),
          ],
        );
        addTearDown(container.dispose);
        container.listen(mediaUploadControllerProvider, (_, _) {});
        await container
            .read(mediaUploadControllerProvider.notifier)
            .pickAndUpload(kind: MediaKind.avatar, origin: ImageOrigin.gallery);
        final mediaId = (container.read(mediaUploadControllerProvider) as MediaUploadReady).media.mediaId;

        expect(((await repo.setAvatar(mediaId)) as Ok<MyProfile>).value.avatar!.mediaId, mediaId);
        expect(((await repo.fetchMine()) as Ok<MyProfile>).value.avatar!.url, startsWith('https://'));
        for (var i = 0; i < 2; i++) {
          expect(((await repo.removeAvatar()) as Ok<MyProfile>).value.avatar, isNull);
        }
        expect(((await repo.setAvatar(mediaId)) as Ok<MyProfile>).value.avatar!.mediaId, mediaId);
      }, timeout: const Timeout(Duration(minutes: 3)));
    },
  );
}
