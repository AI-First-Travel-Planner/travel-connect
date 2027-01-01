import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/data/community_mock_data.dart';
import 'package:travel_connect/core/shared/community/domain/community_models.dart';
import 'package:travel_connect/core/utils/format.dart';
import 'package:travel_connect/features/chat/domain/chat_models.dart';
import 'package:travel_connect/features/chat/domain/chat_repository.dart';

/// Bản mẫu của RD-03 cho test (TASK-196 chuyển từ `lib`). Cuộc và tin chép từ prototype (`man-03.js`, `STATE.ct`),
/// người lấy từ dữ liệu mẫu cộng đồng. Còn giữ cuộc nhóm để kiểm phần hiện của TASK-137.
class SampleChatRepository implements ChatRepository {
  SampleChatRepository({
    this.latency = const Duration(milliseconds: 350),
    required this.isBlocked,
    required this.isFollowing,
    this.blockedMeIds = const {},
    DateTime Function()? now,
    this._conversations,
  }) : _now = now ?? DateTime.now;

  final Duration latency;

  /// Mình đang chặn, đang theo dõi người này không; đọc ở mỗi lần gọi.
  final bool Function(String accountId) isBlocked;
  final bool Function(String accountId) isFollowing;

  /// Người đang chặn mình.
  final Set<String> blockedMeIds;
  final DateTime Function() _now;

  /// Thay cho bốn cuộc mẫu, để test phân trang và tài khoản mới.
  final List<Conversation>? _conversations;

  /// Cuộc vừa mở, chưa có tin; mất khi tắt app.
  final _opened = <String, Conversation>{};

  Future<Result<T>> _reply<T>(Result<T> Function() body) async {
    if (latency > Duration.zero) await Future<void>.delayed(latency);
    return body();
  }

  @override
  Future<Result<ConversationPage>> listConversations({
    ConversationKind? kind,
    int limit = chatPageSize,
    int offset = 0,
  }) =>
      _reply(() {
        final all = _all().where((c) => kind == null || c.kind == kind).toList();
        return Ok(ConversationPage(items: all.skip(offset).take(limit).toList(), total: all.length));
      });

  @override
  Future<Result<Conversation>> openDirect(String accountId) => _reply(() {
        if (accountId == mockMeId) {
          return const Err(ApiFailure(
            code: 'CHAT_SELF_TARGET',
            messageVi: 'Bạn không thể nhắn cho chính mình.',
            messageEn: "You can't message yourself.",
          ));
        }
        final person = mockPeople.where((p) => p.id == accountId).firstOrNull;
        if (person == null || !_reachable(accountId)) {
          return const Err(ApiFailure(
            code: 'PROFILE_NOT_FOUND',
            messageVi: 'Không tìm thấy người này.',
            messageEn: 'Profile not found.',
          ));
        }
        final existing = _all()
            .where((c) => c.kind == ConversationKind.direct && c.other?.accountId == accountId)
            .firstOrNull;
        return Ok(existing ??
            _opened.putIfAbsent(
              accountId,
              () => Conversation(
                id: 'c-$accountId',
                kind: ConversationKind.direct,
                title: person.name,
                participants: [_author(accountId)],
                memberCount: 2,
              ),
            ));
      });

  @override
  Future<Result<ChatSearchResult>> search(String q) => _reply(() {
        final key = bare(q.trim());
        final all = _all();
        final chats = _conversations == null ? _chats(_now()) : const <_Chat>[];
        final messages = [
          for (final c in all)
            for (final chat in chats.where((x) => x.id == c.id))
              for (final (i, m) in chat.messages.indexed)
                if (_shown(m) && m.searchable != null && bare(m.searchable!).contains(key))
                  ChatSearchHit(
                    conversation: c,
                    messageId: '${c.id}.$i',
                    senderName: _name(m.who),
                    isMine: m.who == mockMeId,
                    text: m.preview,
                    createdAt: m.at.toUtc(),
                  ),
        ]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
        return Ok(ChatSearchResult(
          conversations: all.where((c) => bare(c.title).contains(key)).toList(),
          messages: messages,
        ));
      });

  @override
  Future<Result<CommunityPage<AuthorRef>>> contacts({int offset = 0}) => _reply(() {
        final known = {for (final c in _all()) ...c.participants.map((p) => p.accountId)};
        final people = [
          for (final p in mockPeople)
            if (p.id != mockMeId && _reachable(p.id) && (known.contains(p.id) || isFollowing(p.id))) _author(p.id),
        ]..sort((a, b) => bare(a.displayName).compareTo(bare(b.displayName)));
        return Ok(CommunityPage(items: people.skip(offset).toList(), total: people.length));
      });

  /// Mọi người đều nhận được.
  @override
  Future<Result<Set<String>>> share(
    ShareItem item, {
    required List<String> accountIds,
    String? text,
    required String idempotencyKey,
  }) => _reply(() => Ok(accountIds.toSet()));

  /// Hai bên không chặn nhau.
  bool _reachable(String accountId) => !isBlocked(accountId) && !blockedMeIds.contains(accountId);

  /// Trong nhóm chỉ ẩn tin của người mình chặn; người chặn mình thì tin vẫn hiện (chat.md §1.2).
  bool _shown(_Message m) => !isBlocked(m.who);

  List<Conversation> _all() {
    final list = [
      for (final c in _conversations ?? _chats(_now()).map(_conversation))
        if (c.lastMessage != null && (c.kind == ConversationKind.tripGroup || c.other == null || _reachable(c.other!.accountId)))
          c,
    ];
    return list..sort((a, b) => b.lastMessage!.createdAt.compareTo(a.lastMessage!.createdAt));
  }

  Conversation _conversation(_Chat chat) {
    final shown = chat.messages.indexed.where((e) => _shown(e.$2)).toList();
    final m = shown.lastOrNull?.$2;
    return Conversation(
      id: chat.id,
      kind: chat.tripId == null ? ConversationKind.direct : ConversationKind.tripGroup,
      title: chat.title,
      tripId: chat.tripId,
      participants: [for (final id in chat.people) _author(id)],
      memberCount: chat.tripId == null ? 2 : chat.people.length,
      lastMessage: m == null
          ? null
          : LastMessage(
              preview: m.preview,
              isMine: m.who == mockMeId,
              senderName: _name(m.who),
              createdAt: m.at.toUtc(),
            ),
      unreadCount: shown.where((e) => e.$2.unread).length,
      muted: chat.muted,
    );
  }
}

String _name(String id) => switch (id) {
      _laCa => 'La Cà',
      _system => '',
      _ => mockPeople.firstWhere((p) => p.id == id).name,
    };

AuthorRef _author(String id) {
  final p = mockPeople.firstWhere((p) => p.id == id);
  return AuthorRef(accountId: id, displayName: p.name, username: p.username);
}

const _laCa = 'la-ca';
const _system = 'system';

class _Chat {
  const _Chat(this.id, this.title, this.people, this.messages, {this.tripId, this.muted = false});

  final String id;
  final String title;
  final List<String> people;

  /// Cũ trước, mới sau.
  final List<_Message> messages;
  final String? tripId;
  final bool muted;
}

class _Message {
  const _Message(this.who, this.at, this.preview, {this.unread = false}) : searchable = preview;

  const _Message.special(this.who, this.at, this.preview, {this.searchable, this.unread = false});

  final String who;
  final DateTime at;
  final String preview;

  /// Phần tìm được của tin; `null` là tin hệ thống, tin ảnh, bài gửi.
  final String? searchable;
  final bool unread;
}

List<_Chat> _chats(DateTime now) {
  DateTime today(int hour, int minute) => DateTime(now.year, now.month, now.day, hour, minute);
  DateTime yesterday(int hour, int minute) => DateTime(now.year, now.month, now.day - 1, hour, minute);
  return [
    _Chat('c-da-nang', 'Đà Nẵng', const [mockMeId, 'u-minh-anh', 'u-quoc-huy', 'u-thu-ha'], tripId: 'my-da-nang', [
      _Message.special(
        _system,
        DateTime(2026, 12, 10, 20, 15),
        'Đã tạo nhóm chat cho chuyến đi',
      ),
      _Message(
        _laCa,
        DateTime(2026, 12, 10, 20, 15),
        'Chào cả nhóm, mình là La Cà. Gọi @La Cà để hỏi về lịch trình, quán ăn hay chi tiêu của chuyến Đà Nẵng nhé.',
      ),
      _Message('u-minh-anh', yesterday(21, 5), 'Mình đổi giờ Cầu Rồng một chút cho kịp bữa tối nhé'),
      _Message(mockMeId, yesterday(21, 8), 'Được đó, đi sau bữa tối cho đỡ vội'),
      _Message.special(
        'u-minh-anh',
        today(7, 50),
        'Bình chọn: Tối nay ăn ở đâu?',
        searchable: 'Tối nay ăn ở đâu?',
        unread: true,
      ),
      _Message('u-minh-anh', today(8, 12), 'Ngày cuối mình ghé Sơn Trà nhé, đường đẹp lắm', unread: true),
    ]),
    _Chat('c-quoc-huy', 'Quốc Huy', const ['u-quoc-huy'], [
      _Message(
        'u-quoc-huy',
        today(8, 30),
        'Mình thấy lời mời đi Đà Nẵng rồi, để xem lịch làm rồi trả lời nhé',
        unread: true,
      ),
    ]),
    _Chat('c-minh-anh', 'Minh Anh', const ['u-minh-anh'], [
      _Message.special(
        'u-minh-anh',
        DateTime(2026, 12, 10, 12, 40),
        'Đã gửi bài ở Mì Quảng Bà Mua',
      ),
      _Message('u-minh-anh', DateTime(2026, 12, 10, 12, 41), 'Quán này ngon, hôm nào mình dẫn bạn đi'),
      _Message(mockMeId, DateTime(2026, 12, 10, 13, 2), 'Nhìn ngon quá, đi sớm cho khỏi chờ nhé'),
    ]),
    _Chat(
      'c-vung-tau',
      'Vũng Tàu',
      const [mockMeId, 'u-quoc-huy', 'u-thu-ha'],
      tripId: 'sample-vung-tau',
      muted: true,
      [
        _Message.special(
          'u-quoc-huy',
          DateTime(2026, 11, 8, 19, 20),
          'Đã gửi một ảnh',
        ),
        _Message('u-quoc-huy', DateTime(2026, 11, 8, 19, 20), 'Gửi cả nhà ảnh trên hải đăng'),
        _Message('u-thu-ha', DateTime(2026, 11, 8, 20, 1), 'Chuyến sau rủ thêm Minh Anh nhé'),
        _Message(mockMeId, DateTime(2026, 11, 8, 20, 5), 'Nhất trí'),
      ],
    ),
  ];
}
