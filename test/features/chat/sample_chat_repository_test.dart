// TASK-135 · Bản mẫu của RD-03: danh sách, tin cuối, chặn, tìm, người để nhắn (§5, §6, §10).

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/domain/community_models.dart';
import 'package:travel_connect/features/chat/domain/chat_models.dart';

import 'chat_harness.dart';

Future<List<Conversation>> _list(ChatRepo repo, {ConversationKind? kind}) async =>
    (await repo.listConversations(kind: kind) as Ok<ConversationPage>).value.items;

Future<ChatSearchResult> _find(ChatRepo repo, String q) async => (await repo.search(q) as Ok<ChatSearchResult>).value;

Future<List<String>> _contacts(ChatRepo repo) async =>
    [for (final p in (await repo.contacts() as Ok<CommunityPage<AuthorRef>>).value.items) p.displayName];

List<String> _titles(List<Conversation> l) => [for (final c in l) c.title];

void main() {
  test('TC-T135-1: bốn cuộc mẫu, tin mới nhất trước', () async {
    final all = await _list(ChatRepo());
    expect(_titles(all), ['Quốc Huy', 'Đà Nẵng', 'Minh Anh', 'Vũng Tàu']);
    expect([for (final c in all) c.unreadCount], [1, 2, 0, 0]);
    expect([for (final c in all) c.muted], [false, false, false, true]);
    expect(all[1].lastMessage!.preview, 'Ngày cuối mình ghé Sơn Trà nhé, đường đẹp lắm');
    expect(all[1].lastMessage!.senderName, 'Minh Anh');
    expect(all[1].lastMessage!.createdAt, DateTime(2026, 12, 27, 8, 12).toUtc());
    expect(all[1].tripId, 'my-da-nang');
    expect(all[1].memberCount, 4);
  });

  test('Lọc theo loại; trang theo limit, offset kèm tổng', () async {
    final repo = ChatRepo();
    expect(_titles(await _list(repo, kind: ConversationKind.tripGroup)), ['Đà Nẵng', 'Vũng Tàu']);
    expect(_titles(await _list(repo, kind: ConversationKind.direct)), ['Quốc Huy', 'Minh Anh']);
    final page = (await repo.listConversations(limit: 2, offset: 1) as Ok<ConversationPage>).value;
    expect(_titles(page.items), ['Đà Nẵng', 'Minh Anh']);
    expect(page.total, 4);
  });

  test('TC-T135-24: chặn Minh Anh thì mất cuộc riêng, nhóm lấy tin trước đó, tìm không ra tin của người đó', () async {
    final repo = ChatRepo(isBlocked: (id) => id == 'u-minh-anh');
    final all = await _list(repo);
    expect(_titles(all), ['Quốc Huy', 'Đà Nẵng', 'Vũng Tàu']);
    expect(all[1].lastMessage!.preview, 'Được đó, đi sau bữa tối cho đỡ vội');
    expect(all[1].lastMessage!.senderName, 'Bạn');
    expect(all[1].unreadCount, 0);
    final found = await _find(repo, 'son tra');
    expect(found.conversations, isEmpty);
    expect(found.messages, isEmpty);
  });

  test('TC-T135-18: người chặn mình thì mất cuộc riêng, trong nhóm vẫn thấy tin', () async {
    final repo = ChatRepo(blockedMeIds: {'u-minh-anh'});
    final all = await _list(repo);
    expect(_titles(all), ['Quốc Huy', 'Đà Nẵng', 'Vũng Tàu']);
    expect(all[1].lastMessage!.senderName, 'Minh Anh');
    expect(_titles((await _find(repo, 'minh anh')).conversations), isEmpty);
    expect(await _contacts(repo), ['Quốc Huy', 'Thu Hà']);
  });

  test('TC-T135-9: tìm "minh anh" ra cuộc và tin', () async {
    final found = await _find(ChatRepo(), 'minh anh');
    expect(_titles(found.conversations), ['Minh Anh']);
    final hit = found.messages.single;
    expect((hit.conversation.title, hit.senderName, hit.text), ('Vũng Tàu', 'Thu Hà', 'Chuyến sau rủ thêm Minh Anh nhé'));
  });

  test('TC-T135-10: tìm không phân biệt dấu, hoa thường', () async {
    for (final q in ['SON TRA', 'sơn trà']) {
      final hit = (await _find(ChatRepo(), q)).messages.single;
      expect((hit.conversation.title, hit.text), ('Đà Nẵng', 'Ngày cuối mình ghé Sơn Trà nhé, đường đẹp lắm'));
    }
  });

  test('Tìm bỏ tin hệ thống và tin ảnh, thấy câu hỏi bình chọn, tin mới trước', () async {
    final repo = ChatRepo();
    expect((await _find(repo, 'tạo nhóm chat')).messages, isEmpty);
    expect((await _find(repo, 'đã gửi một ảnh')).messages, isEmpty);
    expect((await _find(repo, 'tối nay')).messages.single.text, 'Bình chọn: Tối nay ăn ở đâu?');
    final times = [for (final m in (await _find(repo, 'minh')).messages) m.createdAt];
    expect(times.length, greaterThan(2));
    expect(times, [...times]..sort((a, b) => b.compareTo(a)));
  });

  test('Người để nhắn: người trong các cuộc và người đang theo dõi, xếp theo tên, không có mình', () async {
    expect(await _contacts(ChatRepo()), ['Minh Anh', 'Quốc Huy', 'Thu Hà']);
    expect(
      await _contacts(ChatRepo(isFollowing: (id) => id == 'u-nam-phong')),
      ['Minh Anh', 'Nam Phong', 'Quốc Huy', 'Thu Hà'],
    );
    expect(await _contacts(ChatRepo(isBlocked: (id) => id == 'u-quoc-huy')), ['Minh Anh', 'Thu Hà']);
  });

  test('Mở nhắn riêng: cuộc đã có thì trả lại; người mới thì cuộc rỗng, không hiện ở danh sách', () async {
    final repo = ChatRepo();
    expect((await repo.openDirect('u-minh-anh') as Ok<Conversation>).value.id, 'c-minh-anh');
    final fresh = (await repo.openDirect('u-thu-ha') as Ok<Conversation>).value;
    expect((fresh.title, fresh.lastMessage), ('Thu Hà', null));
    expect((await repo.openDirect('u-thu-ha') as Ok<Conversation>).value.id, fresh.id);
    expect(_titles(await _list(repo)), hasLength(4));
  });

  test('Mở nhắn riêng với người đã chặn, người không có, chính mình thì báo lỗi theo contract', () async {
    String code(Result<Conversation> r) => ((r as Err<Conversation>).failure as ApiFailure).code;
    expect(code(await ChatRepo(isBlocked: (_) => true).openDirect('u-minh-anh')), 'PROFILE_NOT_FOUND');
    expect(code(await ChatRepo(blockedMeIds: {'u-minh-anh'}).openDirect('u-minh-anh')), 'PROFILE_NOT_FOUND');
    expect(code(await ChatRepo().openDirect('u-khong-co')), 'PROFILE_NOT_FOUND');
    final self = (await ChatRepo().openDirect('me') as Err<Conversation>).failure as ApiFailure;
    expect((self.code, self.messageVi), ('CHAT_SELF_TARGET', 'Bạn không thể nhắn cho chính mình.'));
  });
}
