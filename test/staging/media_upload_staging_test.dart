// TASK-151 · TC-T151-13: gọi `travel-backend` staging và kho ảnh thật cho media-api v0.1.1 §2.1 → §2.3, không mock.
// Bỏ qua khi không truyền API_BASE_URL và STAGING_ID_TOKEN. Chạy:
//   flutter test test/staging/media_upload_staging_test.dart --dart-define-from-file=config/staging.json \
//     --dart-define=STAGING_ID_TOKEN=<token>
//
// Ảnh tải lên bị xoá ngay bằng §2.4, nên không để lại gì ở tài khoản thử.

import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/media/image_sanitizer.dart';
import 'package:travel_connect/core/media/image_source_client.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/media/data/direct_uploader.dart';
import 'package:travel_connect/core/shared/media/data/media_api.dart';
import 'package:travel_connect/core/shared/media/data/remote_media_repository.dart';
import 'package:travel_connect/core/shared/media/domain/media_object.dart';
import 'package:travel_connect/core/shared/media/state/media_upload_controller.dart';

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

const _skip = _baseUrl == '' || _idToken == '' ? 'chưa truyền API_BASE_URL và STAGING_ID_TOKEN' : null;

void main() {
  // `checkin`: TC-T190-18 (TASK-190).
  for (final kind in [MediaKind.receipt, MediaKind.avatar, MediaKind.checkin]) {
    test('${kind.wire}: ký, tải lên kho, báo xong, tới ready', () async {
      final client = ApiClient(baseUrl: _baseUrl, tokens: const StaticAccessTokenSource(_idToken));
      final uploader = DirectUploader();
      final container = ProviderContainer(
        overrides: [
          imageSourceClientProvider.overrideWithValue(FakeImageSource()),
          imageSanitizerProvider.overrideWithValue(FakeImageSanitizer(SanitizedImage(_jpeg))),
          mediaRepositoryProvider.overrideWithValue(RemoteMediaRepository(api: MediaApi(client), uploader: uploader)),
        ],
      );
      addTearDown(client.close);
      addTearDown(uploader.close);
      addTearDown(container.dispose);
      container.listen(mediaUploadControllerProvider, (_, _) {});

      await container
          .read(mediaUploadControllerProvider.notifier)
          .pickAndUpload(kind: kind, origin: ImageOrigin.gallery);

      final state = container.read(mediaUploadControllerProvider);
      expect(state, isA<MediaUploadReady>());
      final media = (state as MediaUploadReady).media;
      expect(media.kind, kind);
      expect(media.url, startsWith('https://'));
      expect(media.thumbUrl, startsWith('https://'));
      expect((media.width, media.height), (64, 32));
      expect(await client.delete<void>(MediaPaths.media(media.mediaId), parse: (_) {}), isA<Ok<void>>());
    }, timeout: const Timeout(Duration(minutes: 3)), skip: _skip);
  }
}
