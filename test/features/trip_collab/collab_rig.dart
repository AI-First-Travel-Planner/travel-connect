import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/export/file_export_service.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/domain/community_models.dart';
import 'package:travel_connect/core/shared/community/domain/community_repository.dart';
import 'package:travel_connect/core/shared/community/state/community_providers.dart';
import 'package:travel_connect/core/shared/trip_members/state/trip_members_providers.dart';

import '../../support/fake_community_navigator.dart';
import '../../support/fake_trip_members_repository.dart';

const tripId = '01900000-0000-7000-8000-0000000b0001';

/// Người đang theo dõi và người tìm được theo đúng tên người dùng.
class FakePeople extends Fake implements PeopleRepository {
  List<AuthorRef> following = const [minhRef, haRef];
  Map<String, AuthorRef> byUsername = {'nam_ng': namRef};
  Failure? failure;
  final searches = <String>[];

  @override
  Future<Result<CommunityPage<AuthorRef>>> fetchFollowList(
    String accountId,
    FollowListKind kind, {
    int limit = 20,
    int offset = 0,
  }) async =>
      failure == null ? Ok(CommunityPage(items: following, total: following.length)) : Err(failure!);

  @override
  Future<Result<PersonProfile?>> findByUsername(String username) async {
    searches.add(username);
    if (failure case final failure?) return Err(failure);
    final person = byUsername[username];
    return Ok(
      person == null
          ? null
          : PersonProfile(
              accountId: person.accountId,
              displayName: person.displayName,
              username: person.username,
              isMe: person.accountId == meRef.accountId,
            ),
    );
  }
}

class FakeTextShare implements TextShareService {
  final texts = <String>[];

  @override
  Future<Result<void>> shareText(String text, {String? subject}) async {
    texts.add(text);
    return const Ok(null);
  }
}

class CollabRig {
  CollabRig(this.repo);

  final FakeTripMembersRepository repo;
  final people = FakePeople();
  final navigator = FakeCommunityNavigator();
  final share = FakeTextShare();

  /// Chữ đã chép vào bảng nhớ tạm.
  final copied = <String>[];
  String? clipboard;
}

/// Dựng [screen] trên một màn gốc có nút "Mở", để thấy màn đóng.
Future<CollabRig> pumpCollab(
  WidgetTester tester,
  Widget screen, {
  FakeTripMembersRepository? repo,
  void Function(CollabRig rig)? prepare,
  Size size = const Size(420, 900),
  double textScale = 1,
  bool settle = true,
}) async {
  tester.view.devicePixelRatio = 3;
  tester.view.physicalSize = size * 3;
  addTearDown(tester.view.reset);
  final rig = CollabRig(repo ?? FakeTripMembersRepository());
  prepare?.call(rig);
  final messenger = tester.binding.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
    if (call.method == 'Clipboard.setData') rig.copied.add((call.arguments as Map)['text'] as String);
    if (call.method == 'Clipboard.getData') return {'text': rig.clipboard};
    return null;
  });
  addTearDown(() => messenger.setMockMethodCallHandler(SystemChannels.platform, null));
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        tripMembersRepositoryProvider.overrideWithValue(rig.repo),
        peopleRepositoryProvider.overrideWithValue(rig.people),
        communityNavigatorProvider.overrideWithValue(rig.navigator),
        textShareServiceProvider.overrideWithValue(rig.share),
      ],
      child: MaterialApp(
        theme: AppTheme.light(),
        locale: const Locale('vi'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen)),
              child: const Text('Mở'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Mở'));
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  }
  return rig;
}

Future<void> tapOn(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Snackbar có Hoàn tác tự đóng sau 4 giây.
Future<void> waitSnackGone(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 5));
  await tester.pumpAndSettle();
}
