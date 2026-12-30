// TASK-136 · TC-T136-32, 33: gọi `travel-backend` staging thật cho chat-api §2.2, §2.4, §2.5, §2.8, không mock.
// Bỏ qua khi không truyền API_BASE_URL. Chạy:
//   flutter test test/staging/chat_thread_staging_test.dart --dart-define-from-file=config/staging.json
//
// Ca có token gửi thật một tin tới tài khoản thử thứ hai, nên cần cả hai biến:
//   --dart-define=STAGING_ID_TOKEN=<token> --dart-define=STAGING_PEER_ACCOUNT_ID=<accountId của tài khoản thử kia>

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/network/uuid_v7.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/chat/data/chat_api.dart';
import 'package:travel_connect/features/chat/data/remote_chat_thread_repository.dart';

const _baseUrl = String.fromEnvironment('API_BASE_URL');
const _idToken = String.fromEnvironment('STAGING_ID_TOKEN');
const _peerId = String.fromEnvironment('STAGING_PEER_ACCOUNT_ID');

RemoteChatThreadRepository _repository(String? token) {
  final client = ApiClient(baseUrl: _baseUrl, tokens: StaticAccessTokenSource(token));
  addTearDown(client.close);
  return RemoteChatThreadRepository(ChatApi(client));
}

T _ok<T>(Result<T> result, String step) => switch (result) {
      Ok(:final value) => value,
      // Chỉ nêu mã lỗi, không in nội dung.
      Err(:final failure) => fail('$step: ${failure is ApiFailure ? failure.code : failure.runtimeType}'),
    };

void main() {
  test('TC-T136-32: mở cuộc không token bị từ chối bằng lỗi chưa đăng nhập', () async {
    final result = await _repository(null).openDirect('00000000-0000-7000-8000-000000000000');
    expect((result as Err).failure, isA<UnauthenticatedFailure>());
  }, skip: _baseUrl.isEmpty ? 'chưa truyền API_BASE_URL' : null);

  test('TC-T136-33: mở cuộc, gửi, gửi lại cùng khoá, bù tin, đánh dấu đã đọc', () async {
    final repository = _repository(_idToken);
    final thread = _ok(await repository.openDirect(_peerId), 'mở cuộc');
    expect(_ok(await repository.openDirect(_peerId), 'mở lại').id, thread.id);

    final first = _ok(await repository.messages(thread.id), 'tải tin');
    final (clientId, key) = (generateUuidV7(), generateUuidV7());
    final sent = [
      for (var i = 0; i < 2; i++)
        _ok(
          await repository.send(thread.id, clientMessageId: clientId, text: 'Tin thử TASK-136', idempotencyKey: key),
          'gửi',
        ),
    ];
    expect(sent.first.id, sent.last.id);
    expect((sent.first.isMine, sent.first.clientMessageId), (true, clientId));

    final missed = _ok(await repository.messages(thread.id, since: first.latestSyncSeq), 'bù tin');
    expect([for (final m in missed.messages) m.id], contains(sent.first.id));
    expect(await repository.markRead(thread.id, sent.first.seq), isA<Ok<void>>());
  },
      skip: _baseUrl.isEmpty || _idToken.isEmpty || _peerId.isEmpty
          ? 'chưa truyền API_BASE_URL, STAGING_ID_TOKEN hoặc STAGING_PEER_ACCOUNT_ID'
          : null);
}
