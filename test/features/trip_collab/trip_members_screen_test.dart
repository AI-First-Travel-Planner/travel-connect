// TASK-037 · AC 1 đến 8: màn Thành viên (RD-13) và các tấm của màn.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/shared/community/presentation/community_widgets.dart';
import 'package:travel_connect/core/shared/trip_list/domain/trip_manage.dart';
import 'package:travel_connect/core/shared/trip_members/domain/trip_members.dart';
import 'package:travel_connect/core/widgets/state_view.dart';
import 'package:travel_connect/features/trip_collab/presentation/trip_members_screen.dart';

import '../../support/fake_trip_members_repository.dart';
import 'collab_rig.dart';

const _screen = TripMembersScreen(tripId: tripId, title: 'Đà Nẵng');

TripInvitation _invitation(InvitationStatus status) =>
    TripInvitation(id: 'i1', invitee: haRef, role: TripRole.editor, status: status);

const _request = TripJoinRequest(id: 'r1', applicant: namRef);

Future<CollabRig> _open(
  WidgetTester tester, {
  TripMembers? members,
  TripParty? party,
  void Function(CollabRig rig)? prepare,
  Size size = const Size(420, 900),
  double textScale = 1,
}) =>
    pumpCollab(
      tester,
      _screen,
      repo: party == null
          ? FakeTripMembersRepository(members: members)
          : FakeTripMembersRepository(members: members, party: party),
      prepare: prepare,
      size: size,
      textScale: textScale,
    );

void main() {
  group('Danh sách', () {
    testWidgets('Trưởng nhóm: tên chuyến, "Bạn" đứng đầu, vai trò và tên người dùng, người chỉ có tên', (tester) async {
      await _open(tester, members: ownedTrip(others: const [viewerMinh, editorHa, namedGrandma]));

      expect(find.text('Đà Nẵng'), findsOneWidget);
      expect(find.text('Bạn'), findsOneWidget);
      expect(find.text('Trưởng nhóm'), findsOneWidget);
      expect(find.text('Lan'), findsNothing);
      expect(find.text('Người xem, @minhanh'), findsOneWidget);
      expect(find.text('Người sửa, @ha_tran'), findsOneWidget);
      expect(find.text('Bà ngoại'), findsOneWidget);
      expect(find.text('Chưa có tài khoản'), findsOneWidget);
      expect(find.text('Thêm người'), findsOneWidget);
      expect(tester.getTopLeft(find.text('Bạn')).dy, lessThan(tester.getTopLeft(find.text('Minh Anh')).dy));
    });

    testWidgets('không có tên chuyến thì lấy tên đọc từ máy chủ', (tester) async {
      await pumpCollab(tester, const TripMembersScreen(tripId: tripId));

      expect(find.text('Đà Nẵng, Hội An'), findsOneWidget);
    });

    testWidgets('chỉ có mình: rủ thêm người', (tester) async {
      await _open(tester, members: ownedTrip(others: const []));

      expect(find.text('Rủ thêm người đi cùng'), findsOneWidget);
      expect(find.text('Mọi người cùng sửa lịch, bình chọn và chia tiền.'), findsOneWidget);
      expect(find.text('Thêm người'), findsOneWidget);
    });

    testWidgets('đang tải, lỗi rồi thử lại, mất mạng', (tester) async {
      final repo = FakeTripMembersRepository()..gates['members'] = Completer();
      await pumpCollab(tester, _screen, repo: repo, settle: false);
      expect(find.byType(StateView), findsOneWidget);
      expect(find.text('Bạn'), findsNothing);

      repo.failures['members'] = failOffline;
      repo.gates.remove('members')!.complete();
      await tester.pumpAndSettle();
      expect(find.textContaining('Không có kết nối mạng'), findsOneWidget);
      expect(find.text('Thêm người'), findsNothing);

      await tapOn(tester, find.text('Thử lại'));
      expect(find.text('Bạn'), findsOneWidget);
    });

    testWidgets('không còn trong chuyến: báo không tìm thấy chuyến, không mời Thử lại', (tester) async {
      await _open(
        tester,
        prepare: (rig) => rig.repo.failures['members'] = apiFailure('TRIP_NOT_FOUND', 'Không tìm thấy chuyến đi.'),
      );

      expect(find.text('Không tìm thấy chuyến đi.'), findsOneWidget);
      expect(find.text('Thử lại'), findsNothing);
    });

    testWidgets('không phải Trưởng nhóm: chỉ xem danh sách và rời chuyến', (tester) async {
      final rig = await _open(tester, members: joinedTrip(), party: const TripParty(version: 1, planning: false));

      expect(find.text('Trưởng nhóm, @minhanh'), findsOneWidget);
      expect(find.text('Người xem'), findsOneWidget);
      expect(find.text('Thêm người'), findsNothing);
      expect(find.text('Đã mời'), findsNothing);
      expect(find.textContaining('Tính cho'), findsNothing);

      await tapOn(tester, find.text('Minh Anh'));
      expect(find.text('Vai trò'), findsNothing);
      expect(find.text('Đưa ra khỏi chuyến'), findsNothing);
      await tapOn(tester, find.text('Xem trang cá nhân'));
      expect(rig.navigator.calls, ['person:a-minh']);
    });

    testWidgets('chữ 130%, màn 360 × 640: không tràn, vùng chạm đủ 48dp', (tester) async {
      await _open(
        tester,
        members: ownedTrip(
          others: const [viewerMinh, namedGrandma],
          invitations: [_invitation(InvitationStatus.pending)],
          joinRequests: const [_request],
        ),
        size: const Size(360, 640),
        textScale: 1.3,
      );

      expect(tester.takeException(), isNull);
      for (final label in ['Từ chối', 'Đồng ý']) {
        final button = find.ancestor(of: find.text(label), matching: find.byType(InkWell)).first;
        expect(tester.getSize(button).height, greaterThanOrEqualTo(48), reason: label);
      }
      await tapOn(tester, find.text('Minh Anh'));
      expect(tester.takeException(), isNull);
    });
  });

  group('Người xin vào', () {
    testWidgets('Đồng ý: người đó vào danh sách, khối xin vào biến mất', (tester) async {
      final rig = await _open(tester, members: ownedTrip(joinRequests: const [_request]));
      expect(find.text('Nam muốn tham gia chuyến đi'), findsOneWidget);

      await tapOn(tester, find.text('Đồng ý'));

      expect(rig.repo.calls, contains('approve:r1'));
      expect(find.text('Nam muốn tham gia chuyến đi'), findsNothing);
      expect(find.text('Người xem, @nam_ng'), findsOneWidget);
      expect(find.text('Nam đã vào chuyến'), findsOneWidget);
    });

    testWidgets('bấm Đồng ý hai lần liền chỉ gửi một', (tester) async {
      final rig = await _open(tester, members: ownedTrip(joinRequests: const [_request]));

      final gate = rig.repo.gates['approve'] = Completer();
      await tester.tap(find.text('Đồng ý'));
      await tester.tap(find.text('Đồng ý'));
      gate.complete();
      await tester.pumpAndSettle();

      expect(rig.repo.calls.where((c) => c == 'approve:r1'), hasLength(1));
    });

    testWidgets('từ chối nhiều người thật nhanh rồi màn khác dọn thanh báo: vẫn gửi đủ', (tester) async {
      const requests = [
        _request,
        TripJoinRequest(id: 'r2', applicant: haRef),
        TripJoinRequest(id: 'r3', applicant: minhRef),
      ];
      final rig = await _open(tester, members: ownedTrip(others: const [], joinRequests: requests));

      await tapOn(tester, find.text('Từ chối').first);
      // Thanh báo đầu còn đang trượt xuống khi từ chối hai người sau.
      for (var i = 1; i < requests.length; i++) {
        await tester.tap(find.text('Từ chối').first);
        await tester.pump(const Duration(milliseconds: 50));
      }
      // Lịch trình (RD-63) bỏ hết thanh báo đang chờ khi đổi chỗ ở.
      rootMessengerOf(tester.element(find.byType(TripMembersScreen))).clearSnackBars();
      await tester.pumpAndSettle();
      await waitSnackGone(tester);

      expect(rig.repo.calls.where((c) => c.startsWith('reject:')), unorderedEquals(['reject:r1', 'reject:r2', 'reject:r3']));
    });

    testWidgets('Từ chối: ẩn ngay, hết giờ hoàn tác mới gửi', (tester) async {
      final rig = await _open(tester, members: ownedTrip(joinRequests: const [_request]));

      await tapOn(tester, find.text('Từ chối'));
      expect(find.text('Đã từ chối Nam'), findsOneWidget);
      expect(find.text('Nam muốn tham gia chuyến đi'), findsNothing);
      expect(rig.repo.calls, isNot(contains('reject:r1')));

      await waitSnackGone(tester);
      expect(rig.repo.calls, contains('reject:r1'));
      expect(find.text('Nam muốn tham gia chuyến đi'), findsNothing);
    });

    testWidgets('Từ chối rồi Hoàn tác: khối trở lại, không gửi gì', (tester) async {
      final rig = await _open(tester, members: ownedTrip(joinRequests: const [_request]));

      await tapOn(tester, find.text('Từ chối'));
      await tapOn(tester, find.text('Hoàn tác'));
      await waitSnackGone(tester);

      expect(find.text('Nam muốn tham gia chuyến đi'), findsOneWidget);
      expect(rig.repo.calls, isNot(contains('reject:r1')));
    });

    testWidgets('rời màn trước khi hết giờ vẫn gửi từ chối, đúng một lần', (tester) async {
      final rig = await _open(tester, members: ownedTrip(joinRequests: const [_request]));

      await tapOn(tester, find.text('Từ chối'));
      Navigator.of(tester.element(find.byType(TripMembersScreen))).pop();
      await tester.pumpAndSettle();
      await waitSnackGone(tester);

      expect(rig.repo.calls.where((c) => c == 'reject:r1'), hasLength(1));
    });

    testWidgets('gửi từ chối lỗi: khối trở lại kèm câu lỗi', (tester) async {
      await _open(
        tester,
        members: ownedTrip(joinRequests: const [_request]),
        prepare: (rig) => rig.repo.failures['reject'] = failOffline,
      );

      await tapOn(tester, find.text('Từ chối'));
      await waitSnackGone(tester);

      expect(find.text('Nam muốn tham gia chuyến đi'), findsOneWidget);
      expect(find.textContaining('Không có kết nối mạng'), findsOneWidget);
    });

    testWidgets('Hoàn tác rồi từ chối lại ngay: lần sau vẫn hoàn tác được, chưa gửi gì', (tester) async {
      final rig = await _open(tester, members: ownedTrip(joinRequests: const [_request]));

      await tapOn(tester, find.text('Từ chối'));
      await tester.tap(find.text('Hoàn tác'));
      await tester.pump();
      // Thanh báo cũ còn đang trượt xuống.
      await tester.tap(find.text('Từ chối'));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      expect(rig.repo.calls, isNot(contains('reject:r1')));

      await tapOn(tester, find.text('Hoàn tác'));
      await waitSnackGone(tester);
      expect(rig.repo.calls, isNot(contains('reject:r1')));
      expect(find.text('Nam muốn tham gia chuyến đi'), findsOneWidget);
    });

    testWidgets('không phải Trưởng nhóm: không có khối xin vào, không có "Đã mời" dù máy chủ có trả', (tester) async {
      await _open(
        tester,
        members: joinedTrip(TripRole.editor).copyWith(
          joinRequests: const [_request],
          invitations: [_invitation(InvitationStatus.pending)],
        ),
      );

      expect(find.text('Nam muốn tham gia chuyến đi'), findsNothing);
      expect(find.text('Đã mời'), findsNothing);
      expect(find.text('Hà Trần'), findsNothing);
    });

    testWidgets('BUG-063 · từ chối khi không còn là Trưởng nhóm: báo và đọc lại danh sách', (tester) async {
      final rig = await _open(tester, members: ownedTrip(joinRequests: const [_request]));
      rig.repo
        ..failures['reject'] = apiFailure('TRIP_NOT_OWNER', 'Chỉ trưởng nhóm làm được việc này.')
        ..members = joinedTrip();

      await tapOn(tester, find.text('Từ chối'));
      await waitSnackGone(tester);

      expect(rig.repo.calls.where((c) => c.startsWith('members')), hasLength(2));
      expect(find.text('Thêm người'), findsNothing);
      expect(find.text('Nam muốn tham gia chuyến đi'), findsNothing);
    });

    testWidgets('chuyến đủ người: giữ khối và hiện câu của máy chủ', (tester) async {
      await _open(
        tester,
        members: ownedTrip(joinRequests: const [_request]),
        prepare: (rig) =>
            rig.repo.failures['approve'] = apiFailure('TRIP_MEMBER_LIMIT_REACHED', 'Chuyến này đã đủ người.'),
      );

      await tapOn(tester, find.text('Đồng ý'));

      expect(find.text('Chuyến này đã đủ người.'), findsOneWidget);
      expect(find.text('Nam muốn tham gia chuyến đi'), findsOneWidget);
    });
  });

  group('Một thành viên', () {
    testWidgets('cho quyền sửa: gửi editor, dòng đổi theo, Hoàn tác trả về Người xem', (tester) async {
      final rig = await _open(tester);

      await tapOn(tester, find.text('Minh Anh'));
      expect(find.text('Vai trò'), findsOneWidget);
      await tapOn(tester, find.text('Người sửa'));

      expect(rig.repo.calls, contains('role:m-minh:editor'));
      expect(find.text('Người sửa, @minhanh'), findsOneWidget);
      expect(find.text('Minh Anh giờ là Người sửa'), findsOneWidget);

      await tapOn(tester, find.text('Hoàn tác'));
      expect(rig.repo.calls, contains('role:m-minh:viewer'));
      expect(find.text('Người xem, @minhanh'), findsOneWidget);
    });

    testWidgets('chọn lại vai trò đang có thì không gửi', (tester) async {
      final rig = await _open(tester);

      await tapOn(tester, find.text('Minh Anh'));
      await tapOn(tester, find.text('Người xem').last);

      expect(rig.repo.calls.where((c) => c.startsWith('role:')), isEmpty);
    });

    testWidgets('đưa ra: hỏi trước, Huỷ thì thôi, đồng ý thì bỏ khỏi danh sách', (tester) async {
      final rig = await _open(tester);

      await tapOn(tester, find.text('Minh Anh'));
      await tapOn(tester, find.text('Đưa ra khỏi chuyến'));
      expect(find.text('Đưa Minh Anh ra khỏi chuyến?'), findsOneWidget);
      expect(find.text('Minh Anh sẽ không xem và sửa được lịch trình nữa.'), findsOneWidget);
      await tapOn(tester, find.text('Huỷ'));
      expect(rig.repo.calls.where((c) => c.startsWith('remove')), isEmpty);

      await tapOn(tester, find.text('Minh Anh'));
      await tapOn(tester, find.text('Đưa ra khỏi chuyến'));
      await tapOn(tester, find.text('Đưa ra'));
      expect(rig.repo.calls, contains('remove:m-minh'));
      expect(find.text('Đã bỏ Minh Anh khỏi chuyến'), findsOneWidget);
      expect(find.text('Người xem, @minhanh'), findsNothing);
    });

    testWidgets('người chỉ có tên: mời hoặc bỏ, không có trang cá nhân và vai trò', (tester) async {
      final rig = await _open(tester);

      await tapOn(tester, find.text('Bà ngoại'));
      expect(find.text('Mời vào chuyến đi'), findsOneWidget);
      expect(find.text('Xem trang cá nhân'), findsNothing);
      expect(find.text('Vai trò'), findsNothing);
      expect(find.text('Chuyển quyền trưởng nhóm'), findsNothing);
      await tapOn(tester, find.text('Bỏ khỏi chuyến'));
      expect(find.text('Bỏ Bà ngoại?'), findsOneWidget);
      expect(find.text('Tên này sẽ không còn trong chuyến đi.'), findsOneWidget);
      await tapOn(tester, find.text('Bỏ'));

      expect(rig.repo.calls, contains('remove:m-ba'));
    });

    testWidgets('chuyển quyền: hỏi trước, xong thì mình thành Người sửa và hết nút quản lý', (tester) async {
      final rig = await _open(tester);

      await tapOn(tester, find.text('Minh Anh'));
      await tapOn(tester, find.text('Chuyển quyền trưởng nhóm'));
      expect(find.text('Chuyển quyền trưởng nhóm cho Minh Anh?'), findsOneWidget);
      await tapOn(tester, find.text('Chuyển quyền'));

      expect(rig.repo.calls, contains('transfer:m-minh'));
      expect(find.text('Trưởng nhóm, @minhanh'), findsOneWidget);
      expect(find.text('Người sửa'), findsOneWidget);
      expect(find.text('Thêm người'), findsNothing);
    });

    testWidgets('máy chủ báo không còn là Trưởng nhóm: đọc lại danh sách', (tester) async {
      final rig = await _open(tester);
      rig.repo
        ..failures['role'] = apiFailure('TRIP_NOT_OWNER', 'Chỉ trưởng nhóm làm được việc này.')
        ..members = joinedTrip();

      await tapOn(tester, find.text('Minh Anh'));
      await tapOn(tester, find.text('Người sửa'));

      expect(find.text('Chỉ trưởng nhóm làm được việc này.'), findsOneWidget);
      expect(find.text('Thêm người'), findsNothing);
    });
  });

  group('Thêm người', () {
    testWidgets('chưa có tài khoản: trùng tên thì báo và giữ chữ; gửi lại sau lỗi mạng giữ khoá', (tester) async {
      final rig = await _open(tester);
      await tapOn(tester, find.text('Thêm người'));
      await tapOn(tester, find.text('Người chưa có tài khoản'));
      expect(find.text('Thêm người chưa có tài khoản'), findsOneWidget);
      expect(find.text('Để chia tiền và tính số người. Người này không xem được chuyến đi.'), findsOneWidget);

      rig.repo.failures['add'] = apiFailure('TRIP_MEMBER_NAME_DUPLICATE', 'Đã có người tên này.');
      await tester.enterText(find.byType(TextField), '  Ông ngoại ');
      await tester.pump();
      await tapOn(tester, find.text('Thêm'));
      expect(find.text('Đã có người tên này.'), findsOneWidget);
      expect(tester.widget<TextField>(find.byType(TextField)).controller!.text, '  Ông ngoại ');

      rig.repo.failures['add'] = failOffline;
      await tapOn(tester, find.text('Thêm'));
      await tapOn(tester, find.text('Thêm'));
      expect(rig.repo.calls.where((c) => c == 'add:Ông ngoại'), hasLength(3));
      // Trùng tên là câu trả lời dứt khoát nên khoá mới; mất mạng thì giữ khoá.
      expect(rig.repo.keys[1], isNot(rig.repo.keys[0]));
      expect(rig.repo.keys[2], rig.repo.keys[1]);
      expect(find.text('Đã thêm Ông ngoại'), findsOneWidget);
      expect(find.text('Ông ngoại'), findsOneWidget);
    });

    testWidgets('mời: người đang theo dõi, mặc định Người xem, mời xong ghi "Đã mời"', (tester) async {
      final rig = await _open(tester);
      await tapOn(tester, find.text('Thêm người'));
      await tapOn(tester, find.text('Mời bằng tên người dùng'));

      expect(find.text('Mời ai đi cùng?'), findsOneWidget);
      expect(find.text('Đã tham gia'), findsOneWidget);
      await tapOn(tester, find.text('Mời'));

      expect(rig.repo.calls, contains('invite:a-ha:viewer'));
      expect(find.text('Đã mời'), findsWidgets);
      expect(find.text('Mời'), findsNothing);
    });

    testWidgets('mời đúng tên người dùng với vai trò Người sửa; không thấy thì chỉ cách khác', (tester) async {
      final rig = await _open(tester);
      await tapOn(tester, find.text('Thêm người'));
      await tapOn(tester, find.text('Mời bằng tên người dùng'));

      await tester.enterText(find.byType(TextField), 'khong_co');
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();
      expect(find.text('Không tìm thấy người này'), findsOneWidget);
      expect(find.text('Kiểm tra lại tên người dùng, hoặc mời bằng mã.'), findsOneWidget);

      await tester.enterText(find.byType(TextField), '@Nam_ng');
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();
      await tapOn(tester, find.text('Người sửa'));
      await tapOn(tester, find.text('Mời'));
      expect(rig.people.searches, ['khong_co', 'nam_ng']);
      expect(rig.repo.calls, contains('invite:a-nam:editor'));
    });

    testWidgets('BUG-063 · chữ chưa phải tên người dùng: chỉ cách gõ, không nói là không tìm thấy', (tester) async {
      final rig = await _open(tester, prepare: (rig) => rig.people.following = const []);
      await tapOn(tester, find.text('Thêm người'));
      await tapOn(tester, find.text('Mời bằng tên người dùng'));

      for (final text in ['hà', 'ab']) {
        await tester.enterText(find.byType(TextField), text);
        await tester.pump(const Duration(milliseconds: 500));
        await tester.pumpAndSettle();
        expect(find.text('Gõ đúng tên người dùng để tìm.'), findsOneWidget, reason: text);
        expect(find.text('Không tìm thấy người này'), findsNothing, reason: text);
      }
      expect(rig.people.searches, isEmpty);
    });

    testWidgets('mời lỗi: hiện câu lỗi trong tấm, vẫn mời lại được với khoá cũ', (tester) async {
      final rig = await _open(tester, prepare: (rig) => rig.repo.failures['invite'] = failOffline);
      await tapOn(tester, find.text('Thêm người'));
      await tapOn(tester, find.text('Mời bằng tên người dùng'));

      await tapOn(tester, find.text('Mời'));
      expect(find.textContaining('Không có kết nối mạng'), findsOneWidget);
      await tapOn(tester, find.text('Mời'));

      expect(rig.repo.keys, hasLength(2));
      expect(rig.repo.keys.toSet(), hasLength(1));
    });

    testWidgets('mã: chép, gửi link, đổi mã', (tester) async {
      final rig = await _open(tester);
      await tapOn(tester, find.text('Thêm người'));
      await tapOn(tester, find.text('Mời bằng mã'));

      expect(find.text('Ai nhập mã này cũng cần bạn đồng ý mới vào được'), findsOneWidget);
      expect(find.text('K7M29Q'), findsOneWidget);
      expect(find.text('Dùng được trong 7 ngày'), findsOneWidget);

      await tapOn(tester, find.text('Sao chép'));
      expect(rig.copied, ['K7M29Q']);
      expect(find.text('Đã sao chép mã'), findsOneWidget);

      await tapOn(tester, find.text('Gửi mã'));
      expect(rig.share.texts.single, contains('https://example.com/j/K7M29Q'));
      expect(rig.share.texts.single, contains('K7M29Q'));

      await tapOn(tester, find.text('Đổi mã khác'));
      expect(rig.repo.calls.where((c) => c.startsWith('code:')), ['code:false', 'code:true']);
      expect(find.text('P4XW8H'), findsOneWidget);
      expect(find.text('Mã cũ không dùng được nữa'), findsOneWidget);
    });

    testWidgets('BUG-063 · lấy mã khi không còn là Trưởng nhóm: đóng tấm, báo câu của máy chủ, đọc lại', (tester) async {
      final rig = await _open(tester);
      rig.repo
        ..failures['code'] = apiFailure('TRIP_NOT_OWNER', 'Chỉ trưởng nhóm làm được việc này.')
        ..members = joinedTrip();
      await tapOn(tester, find.text('Thêm người'));
      await tapOn(tester, find.text('Mời bằng mã'));

      expect(find.text('Chỉ trưởng nhóm làm được việc này.'), findsOneWidget);
      expect(find.text('Thử lại'), findsNothing);
      expect(find.text('Ai nhập mã này cũng cần bạn đồng ý mới vào được'), findsNothing);
      expect(find.text('Thêm người'), findsNothing);
    });

    testWidgets('lấy mã lỗi: có Thử lại; đổi mã lỗi: giữ mã cũ', (tester) async {
      final rig = await _open(tester, prepare: (rig) => rig.repo.failures['code'] = failOffline);
      await tapOn(tester, find.text('Thêm người'));
      await tapOn(tester, find.text('Mời bằng mã'));
      await tapOn(tester, find.text('Thử lại'));
      expect(find.text('K7M29Q'), findsOneWidget);

      rig.repo.failures['code'] = failOffline;
      await tapOn(tester, find.text('Đổi mã khác'));
      expect(find.text('K7M29Q'), findsOneWidget);
      expect(find.textContaining('Không có kết nối mạng'), findsOneWidget);
    });
  });

  group('Lời mời đã gửi', () {
    testWidgets('trạng thái và nhắc lại giữ vai trò cũ', (tester) async {
      final rig = await _open(tester, members: ownedTrip(invitations: [_invitation(InvitationStatus.pending)]));

      expect(find.text('Đã mời'), findsOneWidget);
      expect(find.text('Chưa nhận lời thì chưa xem được lịch trình'), findsOneWidget);
      expect(find.text('Chờ trả lời'), findsOneWidget);
      await tapOn(tester, find.text('Hà Trần'));
      await tapOn(tester, find.text('Nhắc lại'));

      expect(rig.repo.calls, contains('invite:a-ha:editor'));
      expect(find.text('Đã gia hạn lời mời của Hà Trần'), findsOneWidget);
    });

    testWidgets('vai trò của lời mời là loại chưa biết: nhắc lại thì mời làm Người xem', (tester) async {
      const invitation =
          TripInvitation(id: 'i1', invitee: haRef, role: TripRole.unknown, status: InvitationStatus.pending);
      final rig = await _open(tester, members: ownedTrip(invitations: const [invitation]));

      await tapOn(tester, find.text('Hà Trần'));
      await tapOn(tester, find.text('Nhắc lại'));

      expect(rig.repo.calls, contains('invite:a-ha:viewer'));
    });

    testWidgets('đã từ chối, hết hạn: mời lại hoặc xoá khỏi danh sách', (tester) async {
      final rig = await _open(tester, members: ownedTrip(invitations: [_invitation(InvitationStatus.declined)]));

      expect(find.text('Đã từ chối'), findsOneWidget);
      await tapOn(tester, find.text('Hà Trần'));
      expect(find.text('Mời lại'), findsOneWidget);
      await tapOn(tester, find.text('Xoá khỏi danh sách'));

      expect(rig.repo.calls, contains('revoke:i1'));
      expect(find.text('Hà Trần'), findsNothing);
    });

    testWidgets('thu hồi lời mời đang chờ', (tester) async {
      final rig = await _open(tester, members: ownedTrip(invitations: [_invitation(InvitationStatus.pending)]));

      await tapOn(tester, find.text('Hà Trần'));
      await tapOn(tester, find.text('Thu hồi lời mời'));

      expect(rig.repo.calls, contains('revoke:i1'));
      expect(find.text('Đã thu hồi lời mời'), findsOneWidget);
      expect(find.text('Đã mời'), findsNothing);
    });
  });

  group('Số người tính chi phí', () {
    testWidgets('nhiều thành viên hơn số người đang tính: tính lại, có Hoàn tác', (tester) async {
      final rig = await _open(tester);
      expect(find.text('Chi phí đang tính cho 1 người'), findsOneWidget);

      await tapOn(tester, find.text('Tính cho 3 người'));
      expect(rig.repo.calls, contains('count:4:3'));
      expect(find.text('Chi phí tính cho 3 người'), findsOneWidget);
      expect(find.text('Tính cho 3 người'), findsNothing);

      await tapOn(tester, find.text('Hoàn tác'));
      expect(rig.repo.calls, contains('count:5:1'));
      expect(find.text('Tính cho 3 người'), findsOneWidget);
    });

    testWidgets('rời màn rồi mới bấm Hoàn tác: vẫn đổi lại số người cũ', (tester) async {
      final rig = await _open(tester);
      await tapOn(tester, find.text('Tính cho 3 người'));
      Navigator.of(tester.element(find.byType(TripMembersScreen))).pop();
      await tester.pumpAndSettle();

      await tapOn(tester, find.text('Hoàn tác'));

      expect(rig.repo.calls, contains('count:5:1'));
      expect(rig.repo.party.travelerCount, 1);
    });

    testWidgets('chưa có số người thì coi như 1; đủ rồi thì không hiện khối', (tester) async {
      await _open(tester, party: const TripParty(version: 4, planning: false));
      expect(find.text('Chi phí đang tính cho 1 người'), findsOneWidget);
    });

    testWidgets('số người đã đủ: không có khối', (tester) async {
      await _open(tester, party: const TripParty(version: 4, travelerCount: 3, planning: false));
      expect(find.textContaining('Chi phí đang tính'), findsNothing);
    });

    testWidgets('đang có phương án chờ: hỏi trước vì đổi số người sẽ bỏ phương án', (tester) async {
      final rig = await _open(tester, party: const TripParty(version: 4, travelerCount: 1, planning: true));

      await tapOn(tester, find.text('Tính cho 3 người'));
      expect(rig.repo.calls.where((c) => c.startsWith('count')), isEmpty);
      await tapOn(tester, find.text('Huỷ'));
      expect(rig.repo.calls.where((c) => c.startsWith('count')), isEmpty);

      await tapOn(tester, find.text('Tính cho 3 người'));
      await tapOn(tester, find.text('Tính lại'));
      expect(rig.repo.calls, contains('count:4:3'));
    });

    testWidgets('không đọc được số người: ẩn khối, danh sách vẫn dùng được', (tester) async {
      await _open(tester, prepare: (rig) => rig.repo.failures['party'] = failOffline);

      expect(find.textContaining('Chi phí đang tính'), findsNothing);
      expect(find.text('Bạn'), findsOneWidget);
    });
  });

  group('Rời chuyến', () {
    testWidgets('hỏi trước, rời xong về danh sách chuyến', (tester) async {
      final rig = await _open(tester, members: joinedTrip());

      await tapOn(tester, find.text('Rời chuyến đi'));
      expect(find.text('Rời chuyến Đà Nẵng?'), findsOneWidget);
      expect(
        find.text('Bạn sẽ không xem và sửa được lịch trình nữa. Muốn vào lại thì cần được mời.'),
        findsOneWidget,
      );
      await tapOn(tester, find.text('Rời chuyến'));

      expect(rig.repo.calls, contains('leave:$tripId'));
      expect(find.byType(TripMembersScreen), findsNothing);
      expect(rig.navigator.calls, ['my-trips']);
      expect(find.text('Đã rời chuyến đi.'), findsOneWidget);
    });
  });
}
