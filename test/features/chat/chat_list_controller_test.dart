// TASK-135 · Trạng thái danh sách RD-03: thẻ, trang tiếp, tải lại, chặn, hết phiên (§3, §6, §10).

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/data/mock_community_repository.dart';
import 'package:travel_connect/core/shared/community/state/community_interactions.dart';
import 'package:travel_connect/core/shared/community/state/community_providers.dart';
import 'package:travel_connect/features/chat/domain/chat_models.dart';
import 'package:travel_connect/features/chat/state/chat_list_controller.dart';

import '../../support/fake_community_navigator.dart';
import 'chat_harness.dart';

ProviderContainer _container(ChatRepo repo) {
  final container = ProviderContainer(
    overrides: [
      ...communityOverrides(MockCommunityRepository(latency: Duration.zero), FakeCommunityNavigator()),
      chatRepositoryProvider.overrideWithValue(repo),
    ],
    retry: (_, _) => null,
  );
  addTearDown(container.dispose);
  container.listen(chatListControllerProvider, (_, _) {});
  return container;
}

ChatListState _state(ProviderContainer c) => c.read(chatListControllerProvider);
ChatListController _controller(ProviderContainer c) => c.read(chatListControllerProvider.notifier);
List<String> _titles(ProviderContainer c) => [for (final x in _state(c).visible) x.title];
Future<void> _settle() => pumpEventQueue();

void main() {
  test('TC-T135-4: thẻ gọi đúng loại, "Chưa đọc" lọc trên "Tất cả"; quay lại thẻ đã tải thì không gọi nữa', () async {
    final repo = ChatRepo();
    final c = _container(repo);
    await _settle();
    expect(_titles(c), ['Quốc Huy', 'Đà Nẵng', 'Minh Anh', 'Vũng Tàu']);
    _controller(c).select(ChatTab.unread);
    expect(_titles(c), ['Quốc Huy', 'Đà Nẵng']);
    _controller(c).select(ChatTab.group);
    await _settle();
    expect(_titles(c), ['Đà Nẵng', 'Vũng Tàu']);
    _controller(c).select(ChatTab.direct);
    await _settle();
    expect(_titles(c), ['Quốc Huy', 'Minh Anh']);
    _controller(c)
      ..select(ChatTab.all)
      ..select(ChatTab.group);
    await _settle();
    expect(repo.lists, [(null, 0), (ConversationKind.tripGroup, 0), (ConversationKind.direct, 0)]);
  });

  test('TC-T135-8: 35 cuộc: trang đầu 30, thêm 5, hết thì không gọi thêm', () async {
    final repo = ChatRepo(conversations: [for (var i = 0; i < 35; i++) conversation(i)]);
    final c = _container(repo);
    await _settle();
    expect(_titles(c), hasLength(30));
    await Future.wait([_controller(c).loadMore(), _controller(c).loadMore()]);
    expect(_titles(c), hasLength(35));
    expect(_titles(c).toSet(), hasLength(35));
    await _controller(c).loadMore();
    expect(repo.lists, [(null, 0), (null, 30)]);
  });

  test('TC-T135-8: trang hai lỗi thì giữ 30 dòng, gọi lại thì đủ 35', () async {
    final repo = ChatRepo(conversations: [for (var i = 0; i < 35; i++) conversation(i)])
      ..failNextPage = const NetworkFailure();
    final c = _container(repo);
    await _settle();
    await _controller(c).loadMore();
    expect(_titles(c), hasLength(30));
    expect(_state(c).list!.value!.moreFailure, isA<NetworkFailure>());
    repo.failNextPage = null;
    await _controller(c).loadMore();
    expect(_titles(c), hasLength(35));
    expect(_state(c).list!.value!.moreFailure, isNull);
  });

  test('Trang sau trùng dòng thì bỏ dòng trùng; cuộc chưa có tin không hiện', () async {
    final repo = _Pages([
      ConversationPage(items: [conversation(0), conversation(1), conversation(2, empty: true)], total: 5),
      ConversationPage(items: [conversation(1), conversation(3)], total: 5),
    ]);
    final c = _container(repo);
    await _settle();
    expect(_titles(c), ['Người 0', 'Người 1']);
    await _controller(c).loadMore();
    expect(_titles(c), ['Người 0', 'Người 1', 'Người 3']);
    expect(_state(c).list!.value!.hasMore, isFalse);
    expect(repo.offsets, [0, 3]);
  });

  test('Kéo tải lại: lỗi thì giữ danh sách và trả lỗi; được thì thay bằng bản mới', () async {
    final repo = ChatRepo();
    final c = _container(repo);
    await _settle();
    repo.fail = const OfflineFailure();
    expect(await _controller(c).refresh(), isA<OfflineFailure>());
    expect(_titles(c), hasLength(4));
    repo.fail = null;
    expect(await _controller(c).refresh(), isNull);
    expect(_titles(c), hasLength(4));
  });

  test('Kéo tải lại lúc lần tải đầu chưa xong mà lỗi thì hiện lỗi, không kẹt ở đang tải', () async {
    final repo = ChatRepo();
    final hold = repo.holdList = Completer<void>();
    final c = _container(repo);
    repo
      ..holdList = null
      ..fail = const OfflineFailure();
    expect(await _controller(c).refresh(), isA<OfflineFailure>());
    hold.complete();
    await _settle();
    expect(_state(c).list, isA<AsyncError<Object?>>());
  });

  test('Đang tải trang tiếp mà kéo tải lại thì bỏ trang tiếp về muộn', () async {
    final repo = ChatRepo(conversations: [for (var i = 0; i < 35; i++) conversation(i)]);
    final c = _container(repo);
    await _settle();
    final hold = repo.holdList = Completer<void>();
    final more = _controller(c).loadMore();
    repo.holdList = null;
    await _controller(c).refresh();
    hold.complete();
    await more;
    expect(_titles(c), hasLength(30));
    expect(_state(c).list!.value!.loadingMore, isFalse);
  });

  test('Lỗi lần đầu rồi Thử lại', () async {
    final repo = ChatRepo()..fail = const ServerFailure();
    final c = _container(repo);
    await _settle();
    expect(_state(c).list, isA<AsyncError<Object?>>());
    repo.fail = null;
    _controller(c).retry();
    await _settle();
    expect(_titles(c), hasLength(4));
  });

  test('TC-T135-17: chặn xong thì tải lại thẻ đang chọn, thẻ khác tải lại khi mở', () async {
    var blocked = <String>{};
    final repo = ChatRepo(isBlocked: (id) => blocked.contains(id));
    final c = _container(repo);
    await _settle();
    _controller(c).select(ChatTab.direct);
    await _settle();
    blocked = {'u-quoc-huy'};
    await c.read(communityInteractionsProvider.notifier).setBlocked('u-quoc-huy', true);
    await _settle();
    expect(_titles(c), ['Minh Anh']);
    _controller(c).select(ChatTab.all);
    await _settle();
    expect(_titles(c), ['Đà Nẵng', 'Minh Anh', 'Vũng Tàu']);
  });

  test('TC-T135-22: hết phiên thì về thẻ đầu và tải lại; kết quả của phiên trước về muộn bị bỏ', () async {
    final repo = ChatRepo();
    final c = _container(repo);
    await _settle();
    final hold = repo.holdList = Completer<void>();
    _controller(c).select(ChatTab.group);
    repo.holdList = null;
    c.invalidate(communitySessionProvider);
    await _settle();
    expect(_state(c).tab, ChatTab.all);
    expect(_titles(c), hasLength(4));
    hold.complete();
    await _settle();
    expect(_state(c).lists.keys, [null]);
  });

  test('TC-T135-15: mở nhắn riêng hai lần liền chỉ gọi một lần', () async {
    final repo = ChatRepo()..holdOpen = Completer<void>();
    final c = _container(repo);
    await _settle();
    final first = _controller(c).openDirect('u-thu-ha');
    expect(await _controller(c).openDirect('u-thu-ha'), isNull);
    repo.holdOpen!.complete();
    expect(await first, isA<Ok<Conversation>>());
    expect(repo.opened, ['u-thu-ha']);
  });
}

/// Trả lần lượt các trang cho sẵn.
class _Pages extends ChatRepo {
  _Pages(this.pages);

  final List<ConversationPage> pages;
  final offsets = <int>[];

  @override
  Future<Result<ConversationPage>> listConversations({
    ConversationKind? kind,
    int limit = chatPageSize,
    int offset = 0,
  }) async {
    offsets.add(offset);
    return Ok(pages[offsets.length - 1]);
  }
}
