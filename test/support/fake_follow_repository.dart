import 'dart:async';

import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/data/mock_community_repository.dart';
import 'package:travel_connect/core/shared/community/domain/community_models.dart';
import 'package:travel_connect/core/shared/community/domain/community_repository.dart';

/// "Người 1", "Người 2"… mã `u1`, `u2`…, mới theo dõi trước.
List<AuthorRef> fakePeople(int count, {bool following = false}) => [
      for (var i = 1; i <= count; i++)
        AuthorRef(accountId: 'u$i', displayName: 'Người $i', username: 'nguoi_$i', isFollowing: following),
    ];

/// Hai danh sách theo dõi như máy chủ: bỏ theo dõi thì người đó rời danh sách, theo dõi thì vào đầu danh sách.
class FakeFollowRepository extends MockCommunityRepository {
  FakeFollowRepository({List<AuthorRef> followers = const [], List<AuthorRef> following = const []})
      : followers = [...followers],
        following = [...following],
        _people = {for (final p in [...followers, ...following]) p.accountId: p},
        super(latency: Duration.zero);

  /// Thứ tự máy chủ đang giữ; test đổi được giữa hai lần tải.
  final List<AuthorRef> followers;
  final List<AuthorRef> following;
  final Map<String, AuthorRef> _people;

  /// Mỗi lần đọc danh sách và mỗi lệnh theo dõi, theo thứ tự.
  final reads = <({String accountId, FollowListKind kind, int offset})>[];
  final writes = <(String, bool)>[];

  Failure? listFailure;
  Failure? writeFailure;

  /// Máy chủ đã ghi rồi mới mất phản hồi, nên app nhận [writeFailure] dù lệnh có tác dụng.
  bool writeLost = false;

  /// Giữ lời gọi tới khi test mở. Danh sách tính lúc trả lời, nên lệnh theo dõi về trước thì đã có tác dụng.
  Completer<void>? listGate;
  Completer<void>? writeGate;

  /// Gọi khi máy chủ đã nhận một lệnh theo dõi, bỏ theo dõi hoặc chặn.
  void Function()? onWrite;

  bool _follows(String id) => following.any((p) => p.accountId == id);

  @override
  Future<Result<CommunityPage<AuthorRef>>> fetchFollowList(
    String accountId,
    FollowListKind kind, {
    int limit = 20,
    int offset = 0,
  }) async {
    reads.add((accountId: accountId, kind: kind, offset: offset));
    await listGate?.future;
    if (listFailure case final failure?) return Err(failure);
    final all = kind == FollowListKind.followers ? followers : following;
    return Ok(CommunityPage(
      items: [
        for (final p in all.skip(offset).take(limit))
          AuthorRef(
            accountId: p.accountId,
            displayName: p.displayName,
            username: p.username,
            isFollowing: _follows(p.accountId),
          ),
      ],
      total: all.length,
    ));
  }

  @override
  Future<Result<({bool isFollowing, int? followerCount})>> setFollowing(String accountId, bool following) async {
    writes.add((accountId, following));
    await writeGate?.future;
    if (writeFailure case final failure? when !writeLost) return Err(failure);
    this.following.removeWhere((p) => p.accountId == accountId);
    if (following) this.following.insert(0, _people[accountId]!);
    onWrite?.call();
    if (writeFailure case final failure?) return Err(failure);
    return Ok((isFollowing: following, followerCount: null));
  }

  @override
  Future<Result<void>> setBlocked(String accountId, bool blocked) async {
    if (blocked) {
      followers.removeWhere((p) => p.accountId == accountId);
      following.removeWhere((p) => p.accountId == accountId);
    }
    onWrite?.call();
    return const Ok(null);
  }
}
