// TASK-037 · AC 1, 3 đến 12: collab-api v0.1 §2.1 đến §2.14 và `travelerCount` của trip-api v0.6 §2.4, §2.5.

import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/trip_list/domain/trip_manage.dart';
import 'package:travel_connect/core/shared/trip_members/data/remote_trip_members_repository.dart';
import 'package:travel_connect/core/shared/trip_members/data/trip_members_api.dart';
import 'package:travel_connect/core/shared/trip_members/domain/trip_members.dart';

class _Adapter implements HttpClientAdapter {
  _Adapter(this.handler);
  final ResponseBody Function(RequestOptions options) handler;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<List<int>>? requestStream, Future<void>? cancel) async {
    requests.add(options);
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _json(Object body, {int status = 200}) => ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );

ResponseBody _ok(Object? data) => _json({'success': true, 'data': data, 'error': null});

ResponseBody _error(int status, String code, String messageVi) => _json({
      'success': false,
      'data': null,
      'error': {'code': code, 'messageVi': messageVi, 'messageEn': 'x'},
    }, status: status);

(RemoteTripMembersRepository, _Adapter) _repo(ResponseBody Function(RequestOptions) handler) {
  final adapter = _Adapter(handler);
  final client = ApiClient(
    baseUrl: 'https://api.example.com',
    tokens: const StaticAccessTokenSource('t'),
    adapter: adapter,
  );
  addTearDown(client.close);
  return (RemoteTripMembersRepository(TripMembersApi(client)), adapter);
}

/// Gọi một việc rồi trả yêu cầu đã gửi.
Future<RequestOptions> _sent(Object? data, Future<Object?> Function(RemoteTripMembersRepository) call) async {
  final (repo, adapter) = _repo((_) => _ok(data));
  await call(repo);
  return adapter.requests.single;
}

const _trip = '01900000-0000-7000-8000-0000000b0001';
const _base = '/api/app/v1/trip';

const _minh = {
  'accountId': 'a-minh',
  'displayName': 'Minh Anh',
  'username': 'minhanh',
  'avatar': null,
  'isFollowing': true,
};

Map<String, Object?> _member(String id, {String role = 'viewer', Object? profile = _minh, String name = 'Minh Anh'}) => {
      'id': id,
      'role': role,
      'name': name,
      'profile': profile,
      'isMe': false,
      'joinedAt': '2026-12-31T02:00:00Z',
    };

Map<String, Object?> _invitation(String id, String status) => {
      'id': id,
      'invitee': _minh,
      'role': 'editor',
      'status': status,
      'createdAt': '2026-12-31T02:00:00Z',
      'expiresAt': '2027-01-07T02:00:00Z',
    };

Map<String, Object?> _members({String myRole = 'owner'}) => {
      'myRole': myRole,
      'members': [
        {..._member('m1', role: 'owner'), 'isMe': true},
        _member('m2', role: 'named_only', profile: null, name: 'Bà ngoại'),
        _member('m3', role: 'co_owner'),
      ],
      'invitations': [
        _invitation('i1', 'pending'),
        _invitation('i2', 'declined'),
        _invitation('i3', 'expired'),
        _invitation('i4', 'gone'),
      ],
      'joinRequests': [
        {'id': 'r1', 'applicant': _minh, 'createdAt': '2026-12-31T02:00:00Z'},
      ],
      'memberLimit': 10,
    };

const _invite = {
  'id': 'i9',
  'tripTitle': 'Đà Nẵng · Hội An',
  'startDate': '2027-02-01',
  'endDate': '2027-02-03',
  'inviter': _minh,
  'role': 'viewer',
  'createdAt': '2026-12-31T02:00:00Z',
  'expiresAt': '2027-01-07T02:00:00Z',
};

const _joinRequest = {'id': 'r9', 'ownerName': 'Minh Anh', 'createdAt': '2026-12-31T02:00:00Z'};

ResponseBody _pageOf(List<Object?> rows) => _json({
      'success': true,
      'data': rows,
      'pagination': {'total': rows.length, 'limit': 50, 'offset': 0},
      'error': null,
    });

Map<String, Object?> _tripBody({int? travelerCount = 2, Object? planning}) => {
      'id': _trip,
      'version': 7,
      'destinations': [
        {'destinationId': 'd2', 'name': 'Hội An', 'order': 2},
        {'destinationId': 'd1', 'name': 'Đà Nẵng', 'order': 1},
      ],
      'travelerCount': travelerCount,
      'planning': planning,
    };

T _value<T>(Result<T> result) => (result as Ok<T>).value;

void main() {
  group('Thành viên', () {
    test('đọc danh sách: vai trò, người chỉ có tên, lời mời, người xin vào; giá trị lạ không làm hỏng', () async {
      final (repo, adapter) = _repo((_) => _ok(_members()));

      final members = _value(await repo.fetchMembers(_trip));

      expect(adapter.requests.single.method, 'GET');
      expect(adapter.requests.single.path, '$_base/trips/$_trip/members');
      expect(members.myRole, TripRole.owner);
      expect(members.members.map((m) => m.role), [TripRole.owner, TripRole.namedOnly, TripRole.unknown]);
      expect(members.members.first.isMe, isTrue);
      expect(members.members.first.profile?.username, 'minhanh');
      expect(members.members[1].profile, isNull);
      expect(members.members[1].name, 'Bà ngoại');
      expect(members.invitations.map((i) => i.status), [
        InvitationStatus.pending,
        InvitationStatus.declined,
        InvitationStatus.expired,
        InvitationStatus.unknown,
      ]);
      expect(members.invitations.first.role, TripRole.editor);
      expect(members.invitations.first.invitee.accountId, 'a-minh');
      expect(members.joinRequests.single.applicant.displayName, 'Minh Anh');
    });

    test('phản hồi sai hình dạng là lỗi máy chủ', () async {
      final (repo, _) = _repo((_) => _ok({'myRole': 'owner'}));

      expect((await repo.fetchMembers(_trip) as Err).failure, isA<ServerFailure>());
    });

    test('mời gửi accountId, vai trò và khoá', () async {
      final sent = await _sent(
        _invitation('i1', 'pending'),
        (r) => r.invite(_trip, accountId: 'a-minh', role: TripRole.editor, idempotencyKey: 'k1'),
      );

      expect((sent.method, sent.path), ('POST', '$_base/trips/$_trip/invitations'));
      expect(sent.data, {'accountId': 'a-minh', 'role': 'editor'});
      expect(sent.headers['Idempotency-Key'], 'k1');
    });

    test('thu hồi lời mời, đổi vai trò, đưa ra gọi đúng đường', () async {
      final revoke = await _sent({'id': 'i1'}, (r) => r.revokeInvitation(_trip, 'i1'));
      expect((revoke.method, revoke.path), ('DELETE', '$_base/trips/$_trip/invitations/i1'));

      final role = await _sent(_member('m3'), (r) => r.setRole(_trip, 'm3', TripRole.viewer));
      expect((role.method, role.path), ('PATCH', '$_base/trips/$_trip/members/m3'));
      expect(role.data, {'role': 'viewer'});

      final remove = await _sent({'id': 'm3'}, (r) => r.removeMember(_trip, 'm3'));
      expect((remove.method, remove.path), ('DELETE', '$_base/trips/$_trip/members/m3'));
    });

    test('thêm người chỉ có tên gửi tên và khoá', () async {
      final sent = await _sent(
        _member('m2', role: 'named_only', profile: null, name: 'Bà ngoại'),
        (r) => r.addNamed(_trip, 'Bà ngoại', idempotencyKey: 'k2'),
      );

      expect((sent.method, sent.path), ('POST', '$_base/trips/$_trip/members'));
      expect(sent.data, {'name': 'Bà ngoại'});
      expect(sent.headers['Idempotency-Key'], 'k2');
    });

    test('mã tham gia: lấy mã đang dùng và đổi mã, không gửi khoá', () async {
      final (repo, adapter) = _repo(
        (_) => _ok({'code': 'K7M29Q', 'joinUrl': 'https://x/j/K7M29Q', 'expiresAt': '2027-01-07T02:00:00Z'}),
      );

      final code = _value(await repo.joinCode(_trip));
      await repo.joinCode(_trip, renew: true);

      expect(code.code, 'K7M29Q');
      expect(code.joinUrl, 'https://x/j/K7M29Q');
      expect(code.expiresAt, DateTime.utc(2027, 1, 7, 2));
      expect(adapter.requests.map((r) => r.path).toSet(), {'$_base/trips/$_trip/join-code'});
      expect(adapter.requests.map((r) => r.data), [
        {'renew': false},
        {'renew': true},
      ]);
      expect(adapter.requests.first.headers.containsKey('Idempotency-Key'), isFalse);
    });

    test('duyệt không gửi vai trò, từ chối; đều không cần khoá', () async {
      final approve = await _sent(_member('m5'), (r) => r.approve(_trip, 'r1'));
      expect((approve.method, approve.path), ('POST', '$_base/trips/$_trip/join-requests/r1/approve'));
      expect(approve.data, isNull);
      expect(approve.headers.containsKey('Idempotency-Key'), isFalse);

      final reject = await _sent({'id': 'r1'}, (r) => r.reject(_trip, 'r1'));
      expect((reject.method, reject.path), ('POST', '$_base/trips/$_trip/join-requests/r1/reject'));
    });

    test('chuyển quyền trả danh sách mới như người gọi thấy', () async {
      final (repo, adapter) = _repo((_) => _ok(_members(myRole: 'editor')));

      final members = _value(await repo.transferOwnership(_trip, 'm3'));

      expect(adapter.requests.single.path, '$_base/trips/$_trip/ownership-transfer');
      expect(adapter.requests.single.data, {'memberId': 'm3'});
      expect(members.myRole, TripRole.editor);
    });

    test('rời chuyến; gọi lại nhận 404 thì coi là đã rời, lỗi khác giữ nguyên', () async {
      final sent = await _sent({'tripId': _trip}, (r) => r.leave(_trip));
      expect((sent.method, sent.path), ('POST', '$_base/trips/$_trip/leave'));

      final (gone, _) = _repo((_) => _error(404, 'TRIP_NOT_FOUND', 'Không tìm thấy chuyến đi.'));
      expect(await gone.leave(_trip), isA<Ok<void>>());

      final (owner, _) = _repo((_) => _error(409, 'TRIP_OWNER_CANNOT_LEAVE', 'Bạn cần chuyển quyền.'));
      expect(((await owner.leave(_trip) as Err).failure as ApiFailure).code, 'TRIP_OWNER_CANNOT_LEAVE');
    });
  });

  group('Số người đang tính chi phí', () {
    test('đọc số người, phiên bản, tên chuyến theo thứ tự điểm đến và lượt phương án đang mở', () async {
      final (repo, adapter) = _repo(
        (_) => _ok(_tripBody(planning: {'jobId': 'j', 'jobStatus': 'succeeded', 'optionsPending': true})),
      );

      final party = _value(await repo.fetchParty(_trip));

      expect(adapter.requests.single.path, '$_base/trips/$_trip');
      expect((party.version, party.travelerCount, party.title, party.planning), (7, 2, 'Đà Nẵng, Hội An', true));
    });

    test('chưa có số người là null, không phải 0', () async {
      final (repo, _) = _repo((_) => _ok(_tripBody(travelerCount: null)));

      final party = _value(await repo.fetchParty(_trip));

      expect(party.travelerCount, isNull);
      expect(party.planning, isFalse);
    });

    test('đổi số người dùng merge-patch, chỉ gửi version và travelerCount', () async {
      final sent = await _sent(_tripBody(travelerCount: 3), (r) => r.setTravelerCount(_trip, version: 7, travelerCount: 3));

      expect((sent.method, sent.path), ('PATCH', '$_base/trips/$_trip'));
      expect(sent.data, {'version': 7, 'travelerCount': 3});
      expect(sent.contentType, contains('merge-patch+json'));
    });
  });

  group('Lời mời và yêu cầu của tôi', () {
    test('lời mời của tôi, nhận, từ chối', () async {
      final (repo, adapter) = _repo((options) => switch (options.path) {
            '$_base/invitations' => _pageOf([_invite]),
            '$_base/invitations/i9/accept' => _ok({'tripId': _trip, 'role': 'viewer'}),
            _ => _ok({'id': 'i9'}),
          });

      final rows = _value(await repo.myInvitations());
      expect(adapter.requests.single.queryParameters, {'limit': 50, 'offset': 0});
      expect(rows.single.tripTitle, 'Đà Nẵng · Hội An');
      expect((rows.single.startDate, rows.single.endDate), ('2027-02-01', '2027-02-03'));
      expect(rows.single.inviter.displayName, 'Minh Anh');

      expect(_value(await repo.acceptInvitation('i9')), _trip);
      await repo.declineInvitation('i9');
      expect(adapter.requests.last.path, '$_base/invitations/i9/decline');
      expect(adapter.requests.last.method, 'POST');
    });

    test('xin vào bằng mã gửi khoá; danh sách đang chờ; thu hồi', () async {
      final (repo, adapter) = _repo((options) => switch (options.method) {
            'GET' => _pageOf([_joinRequest]),
            'DELETE' => _ok({'id': 'r9'}),
            _ => _ok(_joinRequest),
          });

      final request = _value(await repo.requestJoin('K7M29Q', idempotencyKey: 'k3'));
      expect((request.id, request.ownerName), ('r9', 'Minh Anh'));
      expect(adapter.requests.single.path, '$_base/join-requests');
      expect(adapter.requests.single.data, {'code': 'K7M29Q'});
      expect(adapter.requests.single.headers['Idempotency-Key'], 'k3');

      expect(_value(await repo.myJoinRequests()).single.id, 'r9');
      await repo.withdrawJoinRequest('r9');
      expect((adapter.requests.last.method, adapter.requests.last.path), ('DELETE', '$_base/join-requests/r9'));
    });

    test('mã sai giữ mã lỗi và câu của máy chủ', () async {
      final (repo, _) = _repo((_) => _error(404, 'TRIP_JOIN_CODE_INVALID', 'Không có chuyến nào dùng mã này.'));

      final failure = (await repo.requestJoin('AAAAAA', idempotencyKey: 'k') as Err).failure as ApiFailure;

      expect((failure.code, failure.displayMessage), ('TRIP_JOIN_CODE_INVALID', 'Không có chuyến nào dùng mã này.'));
    });
  });

  test('DTO có tên người, mã không in nội dung khi ghi ra chuỗi', () {
    final (repo, _) = _repo((_) => _ok(_members()));
    return repo.fetchMembers(_trip).then((result) {
      expect('${_value(result)}', isNot(contains('Minh Anh')));
      expect('${_value(result).members.first}', isNot(contains('minhanh')));
    });
  });
}
