import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/data/mock_community_repository.dart';
import 'package:travel_connect/core/shared/community/domain/community_models.dart';
import 'package:travel_connect/features/people/presentation/person_screen.dart';

import '../../support/fake_community_navigator.dart';
import '../../support/profile_count.dart';

class _SpyRepo extends MockCommunityRepository {
  _SpyRepo() : super(latency: Duration.zero);

  final reports = <(ReportTarget, String, ReportReason)>[];

  @override
  Future<Result<void>> report({
    required ReportTarget target,
    required String targetId,
    required ReportReason reason,
    required String idempotencyKey,
  }) {
    reports.add((target, targetId, reason));
    return super.report(target: target, targetId: targetId, reason: reason, idempotencyKey: idempotencyKey);
  }
}

class _NoTripRepo extends MockCommunityRepository {
  _NoTripRepo() : super(latency: Duration.zero);

  @override
  Future<Result<List<TripPick>>> fetchTripsToInvite(String accountId) async => const Ok([]);
}

/// Minh Anh có ảnh đại diện trên máy chủ.
class _AvatarRepo extends MockCommunityRepository {
  _AvatarRepo() : super(latency: Duration.zero);

  @override
  Future<Result<PersonProfile>> fetchProfile(String accountId) async => const Ok(
    PersonProfile(
      accountId: 'u-minh-anh',
      displayName: 'Minh Anh',
      avatar: CommunityPhoto.network('https://i.test/minh-anh'),
    ),
  );
}

/// Máy chủ chưa có route mời.
class _UnsupportedRepo extends MockCommunityRepository {
  _UnsupportedRepo() : super(latency: Duration.zero);

  @override
  Future<Result<void>> inviteToTrip({required String accountId, required String tripId, required String idempotencyKey}) async =>
      const Err(UnsupportedFailure());
}

Future<FakeCommunityNavigator> _open(
  WidgetTester tester,
  String accountId, {
  MockCommunityRepository? repo,
  Size size = const Size(390, 844),
  double textScale = 1,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
  final navigator = FakeCommunityNavigator();
  await tester.pumpWidget(ProviderScope(
    overrides: communityOverrides(repo ?? MockCommunityRepository(latency: Duration.zero), navigator),
    child: MaterialApp(
      theme: AppTheme.light(),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: PersonScreen(accountId: accountId),
    ),
  ));
  await tester.pumpAndSettle();
  return navigator;
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _menu(WidgetTester tester, String item) async {
  await _tap(tester, find.byKey(const Key('person-menu')));
  await _tap(tester, find.text(item));
}

/// Cho snackbar đang hiện tự đi để không che nút ở đáy.
Future<void> _closeSnack(WidgetTester tester) async {
  tester.state<ScaffoldMessengerState>(find.byType(ScaffoldMessenger)).removeCurrentSnackBar();
  await tester.pumpAndSettle();
}

Finder _inSheet(String text) => find.descendant(of: find.byType(BottomSheet), matching: find.text(text));

Finder _inFollow(String text) =>
    find.descendant(of: find.byKey(const Key('person-follow')), matching: find.text(text));

void main() {
  testWidgets('menu có đủ bốn việc', (tester) async {
    await _open(tester, 'u-quoc-huy');

    await _tap(tester, find.byKey(const Key('person-menu')));

    for (final item in ['Mời vào chuyến đi', 'Ẩn bài của Quốc Huy', 'Chặn Quốc Huy', 'Báo cáo']) {
      expect(find.text(item), findsOneWidget);
    }
  });

  testWidgets('TC-T092-3, AC-T092-1, 2: chặn rồi bỏ chặn khi đang theo dõi', (tester) async {
    await _open(tester, 'u-minh-anh');
    await _tap(tester, find.byKey(const Key('person-follow')));

    await _menu(tester, 'Chặn Minh Anh');
    expect(find.text('Chặn Minh Anh?'), findsOneWidget);
    expect(find.textContaining('Chuyến đang đi chung vẫn giữ nguyên.'), findsOneWidget);
    await _tap(tester, find.text('Chặn'));

    expect(find.text('Bạn đã chặn Minh Anh'), findsOneWidget);
    expect(find.text('Hai bạn không thấy bài của nhau.'), findsOneWidget);
    expect(find.text('Đã chặn Minh Anh'), findsOneWidget);
    expect(find.byKey(const Key('person-follow')), findsNothing);
    expect(find.textContaining('người theo dõi'), findsNothing);

    await _closeSnack(tester);
    await _tap(tester, find.byKey(const Key('person-menu')));
    expect(find.text('Báo cáo'), findsOneWidget);
    expect(find.text('Mời vào chuyến đi'), findsNothing);
    expect(find.text('Chặn Minh Anh'), findsNothing);
    await tester.tapAt(const Offset(10, 800));
    await tester.pumpAndSettle();

    await _tap(tester, find.text('Bỏ chặn'));
    expect(find.text('Đã bỏ chặn Minh Anh'), findsOneWidget);
    expect(_inFollow('Theo dõi'), findsOneWidget);
    expect(findProfileCount('128 người theo dõi'), findsOneWidget);
  });

  testWidgets('BUG-040: chặn xong hiện chữ tắt thay ảnh, bỏ chặn thì ảnh hiện lại', (tester) async {
    final photo = find.byWidgetPredicate(
      (w) => w is Image && w.image is NetworkImage && (w.image as NetworkImage).url == 'https://i.test/minh-anh',
    );
    await _open(tester, 'u-minh-anh', repo: _AvatarRepo());
    expect(photo, findsWidgets);

    await _menu(tester, 'Chặn Minh Anh');
    await _tap(tester, find.text('Chặn'));
    expect(find.text('Bạn đã chặn Minh Anh'), findsOneWidget);
    expect(photo, findsNothing);
    expect(find.text('MA'), findsOneWidget);

    await _closeSnack(tester);
    await _tap(tester, find.text('Bỏ chặn'));
    expect(photo, findsWidgets);
  });

  testWidgets('mở trang người đang bị chặn, bỏ chặn thì tải lại đủ hồ sơ và bài', (tester) async {
    final repo = MockCommunityRepository(latency: Duration.zero);
    await repo.setBlocked('u-minh-anh', true);
    await _open(tester, 'u-minh-anh', repo: repo, size: const Size(390, 2400));
    expect(find.text('Bạn đã chặn Minh Anh'), findsOneWidget);

    await _tap(tester, find.text('Bỏ chặn'));

    expect(findProfileCount('128 người theo dõi'), findsOneWidget);
    expect(find.textContaining('Ăn là chính'), findsOneWidget);
    expect(find.text('Chuyến đi 1'), findsOneWidget);
  });

  testWidgets('không có chuyến chung thì hộp thoại chặn không nhắc chuyến; Huỷ giữ nguyên', (tester) async {
    await _open(tester, 'u-nam-phong');

    await _menu(tester, 'Chặn Nam Phong');
    expect(find.textContaining('Chuyến đang đi chung'), findsNothing);
    await _tap(tester, find.text('Huỷ'));

    expect(find.text('Bạn đã chặn Nam Phong'), findsNothing);
  });

  testWidgets('ẩn bài của một người, menu đổi chữ, Hoàn tác được', (tester) async {
    await _open(tester, 'u-quoc-huy');

    await _menu(tester, 'Ẩn bài của Quốc Huy');
    expect(find.text('Đã ẩn bài của Quốc Huy khỏi bảng tin'), findsOneWidget);
    await _tap(tester, find.byKey(const Key('person-menu')));
    expect(find.text('Hiện lại bài của Quốc Huy'), findsOneWidget);
    await _tap(tester, find.text('Hiện lại bài của Quốc Huy'));
    expect(find.text('Bài của Quốc Huy sẽ hiện lại ở bảng tin'), findsOneWidget);

    await _tap(tester, find.text('Hoàn tác'));
    await _tap(tester, find.byKey(const Key('person-menu')));
    expect(find.text('Hiện lại bài của Quốc Huy'), findsOneWidget);
  });

  testWidgets('TC-T092-5, AC-T092-3: mời Nam Phong vào Đà Lạt, mở lại thấy đã mời', (tester) async {
    await _open(tester, 'u-nam-phong');

    await _menu(tester, 'Mời vào chuyến đi');
    expect(find.text('Mời Nam Phong đi cùng'), findsOneWidget);
    expect(find.text('Đồng ý rồi mới xem và sửa được lịch trình'), findsOneWidget);
    expect(_inSheet('20/2 – 22/2/2027'), findsOneWidget);
    await _tap(tester, _inSheet('Đà Lạt'));
    expect(find.text('Đã mời Nam Phong vào chuyến Đà Lạt'), findsOneWidget);

    await _menu(tester, 'Mời vào chuyến đi');
    expect(_inSheet('Đã mời, đang chờ trả lời'), findsOneWidget);
    await _tap(tester, _inSheet('Đà Lạt'));
    expect(find.text('Mời Nam Phong đi cùng'), findsOneWidget);
  });

  testWidgets('Hoàn tác lời mời thì chuyến mở lại', (tester) async {
    await _open(tester, 'u-nam-phong');

    await _menu(tester, 'Mời vào chuyến đi');
    await _tap(tester, _inSheet('Đà Lạt'));
    await _tap(tester, find.text('Hoàn tác'));
    await _menu(tester, 'Mời vào chuyến đi');

    expect(_inSheet('Đã mời, đang chờ trả lời'), findsNothing);
  });

  testWidgets('chuyến đã tham gia bị khoá', (tester) async {
    await _open(tester, 'u-minh-anh');

    await _menu(tester, 'Mời vào chuyến đi');
    expect(_inSheet('Đã tham gia'), findsOneWidget);
    await _tap(tester, _inSheet('Đà Nẵng'));

    expect(find.text('Mời Minh Anh đi cùng'), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('chưa có chuyến nào thì mời lên lịch', (tester) async {
    final navigator = await _open(tester, 'u-nam-phong', repo: _NoTripRepo());

    await _menu(tester, 'Mời vào chuyến đi');
    expect(find.text('Bạn chưa có chuyến nào sắp đi.'), findsOneWidget);
    await _tap(tester, find.text('Lên lịch với AI'));

    expect(navigator.calls, ['create-trip']);
  });

  testWidgets('máy chủ chưa mời được thì báo tính năng có ở bản sau', (tester) async {
    await _open(tester, 'u-nam-phong', repo: _UnsupportedRepo());

    await _menu(tester, 'Mời vào chuyến đi');
    await _tap(tester, _inSheet('Đà Lạt'));

    expect(find.text('Tính năng này sẽ có ở bản sau.'), findsOneWidget);
  });

  testWidgets('TC-T092-6, AC-T092-4: báo cáo quảng cáo gửi đúng lý do', (tester) async {
    final repo = _SpyRepo();
    await _open(tester, 'u-quoc-huy', repo: repo);

    await _menu(tester, 'Báo cáo');
    expect(find.text('Báo cáo Quốc Huy'), findsOneWidget);
    expect(find.text('Người này không biết ai báo cáo'), findsOneWidget);
    await _tap(tester, find.text('Quảng cáo, làm phiền'));

    expect(repo.reports, [(ReportTarget.account, 'u-quoc-huy', ReportReason.spam)]);
    expect(find.text('Đã gửi báo cáo'), findsOneWidget);
  });

  testWidgets('cỡ chữ 130%, rộng 360: menu, tấm trượt, hộp thoại không tràn', (tester) async {
    await _open(tester, 'u-minh-anh', size: const Size(360, 640), textScale: 1.3);

    await _menu(tester, 'Mời vào chuyến đi');
    await _tap(tester, find.byKey(const Key('community-sheet-close')));
    await _menu(tester, 'Báo cáo');
    await _tap(tester, find.byKey(const Key('community-sheet-close')));
    await _menu(tester, 'Chặn Minh Anh');
    await _tap(tester, find.text('Huỷ'));

    expect(tester.takeException(), isNull);
  });
}
