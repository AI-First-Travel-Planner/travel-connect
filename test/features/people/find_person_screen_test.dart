// TASK-187 · Màn "Tìm bạn bè" (RD-03o): ô gõ, kết quả, không thấy, lỗi, cỡ chữ, trình đọc màn hình (§3, §4, §10).

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/design_system/tokens/app_colors.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/shared/community/state/community_interactions.dart';
import 'package:travel_connect/core/shared/community/state/community_providers.dart';
import 'package:travel_connect/features/people/presentation/find_person_screen.dart';

import '../../support/fake_community_navigator.dart';
import 'find_person_controller_test.dart' show FindRepo, person;

const _field = 'Tên hoặc tên người dùng';
const _guide =
    'Gõ tên hoặc tên người dùng của bạn mình, như hoai_an. Tài khoản riêng tư thì phải gõ đủ tên người dùng.';
const _notFound = 'Không tìm thấy người này';
const _tooShort = 'Cần ít nhất 2 ký tự';
const _skeleton = ValueKey('findPersonSkeleton');

/// Mở một trang thật che màn tìm, để thử lúc quay lại.
class _RouteNavigator extends FakeCommunityNavigator {
  @override
  Future<void> openPerson(BuildContext context, String accountId, {bool isMe = false}) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const Scaffold(body: Text('trang người đó'))));
}

Future<({ProviderContainer container, FakeCommunityNavigator navigator})> _pump(
  WidgetTester tester,
  FindRepo repo, {
  double width = 390,
  double textScale = 1,
  Brightness brightness = Brightness.light,
  double keyboard = 0,
  FakeCommunityNavigator? navigator,
}) async {
  tester.view.physicalSize = Size(width * 3, 844 * 3);
  tester.view.devicePixelRatio = 3;
  tester.view.viewInsets = FakeViewPadding(bottom: keyboard * 3);
  addTearDown(tester.view.reset);
  AppColors.apply(brightness);
  addTearDown(() => AppColors.apply(Brightness.light));
  navigator ??= FakeCommunityNavigator();
  await tester.pumpWidget(
    ProviderScope(
      overrides: communityOverrides(repo, navigator),
      retry: (_, _) => null,
      child: MaterialApp(
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: brightness == Brightness.dark ? ThemeMode.dark : ThemeMode.light,
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: const FindPersonScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return (container: ProviderScope.containerOf(tester.element(find.byType(FindPersonScreen))), navigator: navigator);
}

Future<void> _type(WidgetTester tester, String text) async {
  await tester.enterText(find.byType(TextField), text);
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pumpAndSettle();
}

Future<void> _pressSearch(WidgetTester tester) async {
  await tester.testTextInput.receiveAction(TextInputAction.search);
  await tester.pumpAndSettle();
}

EditableText _box(WidgetTester tester) => tester.widget<EditableText>(find.byType(EditableText));
Finder get _clear => find.byTooltip('Xoá chữ đang tìm');

void main() {
  testWidgets('TC-T187-10: mở màn: con trỏ trong ô, có câu hướng dẫn, chưa gọi máy chủ', (tester) async {
    final repo = FindRepo();
    await _pump(tester, repo);
    expect(_box(tester).focusNode.hasFocus, isTrue);
    expect(find.text('Tìm bạn bè'), findsOneWidget);
    expect(find.text(_guide), findsOneWidget);
    expect(_clear, findsNothing);
    expect(repo.finds, isEmpty);
  });

  testWidgets('TC-T187-11: dán có @, chữ hoa, khoảng trắng đầu vẫn ra đúng người', (tester) async {
    final repo = FindRepo(people: [person('binh_ng')]);
    await _pump(tester, repo);
    await _type(tester, ' @Binh_NG');
    expect(repo.finds, ['binh_ng']);
    expect(find.text('Bình Nguyễn'), findsOneWidget);
    expect(find.text('@binh_ng'), findsOneWidget);
    await _type(tester, '@${'a' * 60}');
    expect(repo.finds.last, 'a' * 50);
  });

  testWidgets('TC-T187-12: gõ chưa đủ 2 ký tự thì bấm Tìm mới báo dưới ô, không gọi máy chủ', (tester) async {
    final repo = FindRepo();
    await _pump(tester, repo);
    await _type(tester, 'b');
    expect(find.text(_guide), findsOneWidget);
    expect(find.text(_tooShort), findsNothing);
    await _pressSearch(tester);
    expect(find.text(_tooShort), findsOneWidget);
    await _type(tester, '');
    await _pressSearch(tester);
    expect(find.text(_tooShort), findsNothing);
    expect(repo.finds, isEmpty);
  });

  testWidgets('TC-T187-13: tên không có, người mình đã chặn hiện cùng một câu', (tester) async {
    final repo = FindRepo(people: [person('binh_ng')]);
    final (:container, navigator: _) = await _pump(tester, repo);
    await _type(tester, 'khong_co');
    expect(find.text(_notFound), findsOneWidget);
    expect(find.text('Kiểm tra lại tên người dùng rồi tìm lại.'), findsOneWidget);
    await container.read(communityInteractionsProvider.notifier).setBlocked('u-binh_ng', true);
    await _type(tester, 'binh_ng');
    expect(find.text(_notFound), findsOneWidget);
    expect(find.text('Kiểm tra lại tên người dùng rồi tìm lại.'), findsOneWidget);
    expect(find.text('Bình Nguyễn'), findsNothing);
  });

  testWidgets('TC-T187-14: dòng quan hệ', (tester) async {
    await _pump(tester, FindRepo(people: [person('nguoi_la'), person('minh_theo', isFollowing: true)]));
    for (final (username, relation) in [('nguoi_la', findsNothing), ('minh_theo', findsOneWidget)]) {
      await _type(tester, username);
      expect(find.text('@$username'), findsOneWidget);
      expect(find.text('Đang theo dõi'), relation, reason: username);
    }
  });

  testWidgets('TC-T187-15: chạm dòng mở trang người đó', (tester) async {
    final (:navigator, container: _) = await _pump(tester, FindRepo(people: [person('binh_ng'), person('binh_an')]));
    await _type(tester, 'binh');
    await tester.tap(find.text('@binh_an'));
    await tester.pump();
    expect(_box(tester).focusNode.hasFocus, isFalse);
    expect(navigator.calls, ['person:u-binh_an']);
  });

  testWidgets('TC-T187-15, 16: quay lại thì còn chữ và kết quả, không bật bàn phím, dòng khớp thao tác', (tester) async {
    final repo = FindRepo(people: [person('binh_ng', isFollowing: true)]);
    final (:container, navigator: _) = await _pump(tester, repo, navigator: _RouteNavigator());
    await _type(tester, 'binh_ng');
    await tester.tap(find.text('@binh_ng'));
    await tester.pumpAndSettle();
    expect(find.text('trang người đó'), findsOneWidget);
    // Chặn rồi bỏ chặn ngay ở trang đó: máy chủ bỏ theo dõi cả hai chiều (AC-KP-69.2).
    final interactions = container.read(communityInteractionsProvider.notifier);
    await interactions.setBlocked('u-binh_ng', true);
    repo.people = [person('binh_ng')];
    await interactions.setBlocked('u-binh_ng', false);
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();
    expect(_box(tester).controller.text, 'binh_ng');
    expect(find.text('@binh_ng'), findsOneWidget);
    expect(find.text('Đang theo dõi'), findsNothing);
    expect(_box(tester).focusNode.hasFocus, isFalse);
    expect(tester.testTextInput.isVisible, isFalse);
  });

  testWidgets('TC-T187-16: theo dõi rồi chặn ở nơi khác thì dòng đổi theo', (tester) async {
    final (:container, navigator: _) = await _pump(tester, FindRepo(people: [person('binh_ng')]));
    await _type(tester, 'binh_ng');
    final interactions = container.read(communityInteractionsProvider.notifier);
    await interactions.setFollowing('u-binh_ng', true);
    await tester.pumpAndSettle();
    expect(find.text('Đang theo dõi'), findsOneWidget);
    await interactions.setBlocked('u-binh_ng', true);
    await tester.pumpAndSettle();
    expect(find.text('Bình Nguyễn'), findsNothing);
    expect(find.text(_notFound), findsOneWidget);
  });

  testWidgets('TC-T187-16: chặn rồi bỏ chặn thì tìm lại, không còn quan hệ cũ', (tester) async {
    final repo = FindRepo(people: [person('binh_ng', isFollowing: true)]);
    final (:container, navigator: _) = await _pump(tester, repo);
    await _type(tester, 'binh_ng');
    expect(find.text('Đang theo dõi'), findsOneWidget);
    final interactions = container.read(communityInteractionsProvider.notifier);
    await interactions.setBlocked('u-binh_ng', true);
    // Máy chủ bỏ theo dõi cả hai chiều khi chặn (AC-KP-69.2).
    repo.people = [person('binh_ng')];
    await interactions.setBlocked('u-binh_ng', false);
    await tester.pumpAndSettle();
    expect(find.text('@binh_ng'), findsOneWidget);
    expect(find.text('Đang theo dõi'), findsNothing);
  });

  testWidgets('TC-T187-17: đang tìm có khung xương', (tester) async {
    final slow = Completer<void>();
    await _pump(tester, FindRepo(people: [person('binh_ng')])..hold['binh_ng'] = slow);
    await _type(tester, 'binh_ng');
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byKey(_skeleton), findsOneWidget);
    slow.complete();
    await tester.pumpAndSettle();
    expect(find.byKey(_skeleton), findsNothing);
    expect(find.text('@binh_ng'), findsOneWidget);
  });

  for (final (name, failure, text) in [
    ('lỗi máy chủ', const ServerFailure() as Failure, 'Đã có lỗi'),
    ('mất mạng', const OfflineFailure(), 'Không có kết nối mạng'),
  ]) {
    testWidgets('TC-T187-17: $name thì giữ chữ, Thử lại ra kết quả', (tester) async {
      final repo = FindRepo(people: [person('binh_ng')])..fail = failure;
      await _pump(tester, repo);
      await _type(tester, 'binh_ng');
      expect(find.textContaining(text), findsOneWidget);
      expect(find.text(_notFound), findsNothing);
      expect(_box(tester).controller.text, 'binh_ng');
      repo.fail = null;
      await tester.tap(find.text('Thử lại'));
      await tester.pumpAndSettle();
      expect(repo.finds, ['binh_ng', 'binh_ng']);
      expect(find.text('@binh_ng'), findsOneWidget);
    });
  }

  testWidgets('TC-T187-18: gõ thêm thì bỏ kết quả ngay; xoá chữ thì về Chưa tìm', (tester) async {
    final repo = FindRepo(people: [person('binh_ng')]);
    await _pump(tester, repo);
    await _type(tester, 'binh_ng');
    await tester.enterText(find.byType(TextField), 'binh_ngo');
    await tester.pump();
    expect(find.text('@binh_ng'), findsNothing);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byKey(_skeleton), findsOneWidget);
    await tester.tap(_clear);
    await tester.pumpAndSettle();
    expect(find.text(_guide), findsOneWidget);
    expect(_box(tester).controller.text, isEmpty);
    expect(_box(tester).focusNode.hasFocus, isTrue);
    expect(_clear, findsNothing);
    await tester.pump(const Duration(seconds: 1));
    expect(repo.finds, ['binh_ng']);
  });

  testWidgets('TC-T187-6: hết phiên thì chữ trong ô cũng xoá', (tester) async {
    final (:container, navigator: _) = await _pump(tester, FindRepo(people: [person('binh_ng')]));
    await _type(tester, 'binh_ng');
    container.invalidate(communitySessionProvider);
    await tester.pumpAndSettle();
    expect(_box(tester).controller.text, isEmpty);
    expect(find.text(_guide), findsOneWidget);
  });

  testWidgets('TC-T187-19: khung 360, chữ 130%, sáng và tối, mở bàn phím không tràn, vùng chạm đủ 48', (tester) async {
    final long = 'a' * 30;
    final people = [
      for (var i = 0; i < 25; i++)
        person('$long$i', name: 'Nguyễn Hoàng Thị Phương Thảo ' * 4, isFollowing: true),
    ];
    for (final brightness in Brightness.values) {
      for (final keyboard in [0.0, 300.0]) {
        await _pump(
          tester,
          FindRepo(people: people),
          width: 360,
          textScale: 1.3,
          brightness: brightness,
          keyboard: keyboard,
        );
        for (final text in ['', 'b', long, 'khong_co']) {
          await _type(tester, text);
          if (text == 'b') await _pressSearch(tester);
          expect(tester.takeException(), isNull, reason: '$brightness, bàn phím $keyboard, "$text"');
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        }
        await tester.pumpWidget(const SizedBox());
      }
    }
  });

  testWidgets('TC-T187-20: trình đọc màn hình đọc ô, dòng người, câu báo, câu không thấy', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(tester, FindRepo(people: [person('binh_ng', isFollowing: true)]));
    SemanticsNode box() => tester.getSemantics(find.byType(EditableText));
    bool live(String text) => tester.getSemantics(find.text(text)).flagsCollection.isLiveRegion;
    expect(box().label, _field);
    await _type(tester, 'binh_ng');
    expect(box().label, _field);
    expect(find.bySemanticsLabel('Bình Nguyễn, @binh_ng, Đang theo dõi'), findsOneWidget);
    await _type(tester, 'khong_co');
    expect(live(_notFound), isTrue);
    await _type(tester, 'b');
    await _pressSearch(tester);
    expect(live(_tooShort), isTrue);
    handle.dispose();
  });

  testWidgets('TC-T187-25: nhiều người thì mỗi người một dòng, đúng thứ tự; vừa chặn ai thì ẩn đúng dòng đó',
      (tester) async {
    final repo = FindRepo(people: [person('binh_ng'), person('an_binh'), person('binhan')]);
    final (:container, navigator: _) = await _pump(tester, repo);
    await _type(tester, 'binh');
    double top(String username) => tester.getTopLeft(find.text('@$username')).dy;
    expect(top('binh_ng'), lessThan(top('an_binh')));
    expect(top('an_binh'), lessThan(top('binhan')));
    await container.read(communityInteractionsProvider.notifier).setBlocked('u-an_binh', true);
    await tester.pumpAndSettle();
    expect(find.text('@an_binh'), findsNothing);
    expect(find.text('@binh_ng'), findsOneWidget);
    expect(find.text('@binhan'), findsOneWidget);
  });

  testWidgets('TC-T187-26: cuộn tới cuối thì tải tiếp; trang sau lỗi thì giữ danh sách, Thử lại', (tester) async {
    final repo = FindRepo(people: [for (var i = 0; i < 30; i++) person('an_${100 + i}')]);
    await _pump(tester, repo);
    await _type(tester, 'an_');
    expect(repo.offsets, [0]);
    repo.fail = const OfflineFailure();
    await tester.scrollUntilVisible(find.text('Thử lại'), 400, scrollable: find.byType(Scrollable).last);
    await tester.pumpAndSettle();
    expect(find.textContaining('Không có kết nối mạng'), findsOneWidget);
    expect(find.text('@an_119'), findsOneWidget);
    // Lỗi rồi thì không tự gọi lại.
    expect(repo.offsets, [0, 20]);
    repo.fail = null;
    await tester.tap(find.text('Thử lại'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('@an_129'), 400, scrollable: find.byType(Scrollable).last);
    expect(repo.offsets, [0, 20, 20]);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('TC-T187-27: ô nhận chữ có dấu, có khoảng trắng; không tắt gợi ý của bàn phím', (tester) async {
    final repo = FindRepo();
    await _pump(tester, repo);
    await _type(tester, 'Bình Nguyễn');
    expect(_box(tester).controller.text, 'Bình Nguyễn');
    expect(repo.finds, ['bình nguyễn']);
    // Vài bàn phím Android không gõ được Telex khi tắt gợi ý.
    expect(_box(tester).enableSuggestions, isTrue);
    expect(_box(tester).autocorrect, isFalse);
  });
}
