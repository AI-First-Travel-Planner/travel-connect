// TASK-196 · TC-T196-22, 23: gọi `travel-backend` staging thật cho chat-api §2.1, §2.3, §2.10, không mock.
// Bỏ qua khi không truyền API_BASE_URL. Chạy:
//   flutter test test/staging/chat_list_staging_test.dart --dart-define-from-file=config/staging.json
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
import 'package:travel_connect/features/chat/data/remote_chat_repository.dart';
import 'package:travel_connect/features/chat/data/remote_chat_thread_repository.dart';

const _baseUrl = String.fromEnvironment('API_BASE_URL');
const _idToken = String.fromEnvironment('STAGING_ID_TOKEN');
const _peerId = String.fromEnvironment('STAGING_PEER_ACCOUNT_ID');

ChatApi _api(String? token) {
  final client = ApiClient(baseUrl: _baseUrl, tokens: StaticAccessTokenSource(token));
  addTearDown(client.close);
  return ChatApi(client);
}

T _ok<T>(Result<T> result, String step) => switch (result) {
      Ok(:final value) => value,
      // Chỉ nêu mã lỗi, không in nội dung.
      Err(:final failure) => fail('$step: ${failure is ApiFailure ? failure.code : failure.runtimeType}'),
    };

void main() {
  test('TC-T196-22: không token thì danh sách, tìm, người để nhắn đều là lỗi chưa đăng nhập', () async {
    final repository = RemoteChatRepository(_api(null));
    for (final result in <Result<Object?>>[
      await repository.listConversations(),
      await repository.search('minh'),
      await repository.contacts(),
    ]) {
      expect((result as Err).failure, isA<UnauthenticatedFailure>());
    }
  }, skip: _baseUrl.isEmpty ? 'chưa truyền API_BASE_URL' : null);

  test('TC-T196-23: tin vừa gửi đứng đầu danh sách, tìm ra được; người kia có trong người để nhắn', () async {
    final api = _api(_idToken);
    final repository = RemoteChatRepository(api);
    final conversation = _ok(await repository.openDirect(_peerId), 'mở cuộc');
    final word = 'thử${generateUuidV7().substring(24)}';
    _ok(
      await RemoteChatThreadRepository(api).send(
        conversation.id,
        clientMessageId: generateUuidV7(),
        text: 'Tin TASK-196 $word',
        idempotencyKey: generateUuidV7(),
      ),
      'gửi',
    );

    final first = _ok(await repository.listConversations(), 'danh sách').items.first;
    expect(first.id, conversation.id);
    expect(first.lastMessage?.isMine, isTrue);
    expect(first.lastMessage?.preview.contains(word), isTrue);

    final found = _ok(await repository.search(word), 'tìm');
    expect([for (final hit in found.messages) hit.conversation.id], contains(conversation.id));

    final people = _ok(await repository.contacts(), 'người để nhắn');
    expect(people.items.any((p) => p.accountId == _peerId), isTrue);
  },
      skip: _baseUrl.isEmpty || _idToken.isEmpty || _peerId.isEmpty
          ? 'chưa truyền API_BASE_URL, STAGING_ID_TOKEN hoặc STAGING_PEER_ACCOUNT_ID'
          : null);
}
