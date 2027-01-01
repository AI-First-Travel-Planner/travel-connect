// TASK-090 · PostCard dùng chung với RD-08: thích, lưu, dịch, vị trí, đường đi (§9, §10).

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/design_system/tokens/app_colors.dart';
import 'package:travel_connect/core/design_system/tokens/app_icons.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/data/mock_community_repository.dart';
import 'package:travel_connect/core/shared/community/domain/community_models.dart';
import 'package:travel_connect/core/shared/community/presentation/community_widgets.dart';
import 'package:travel_connect/core/shared/community/presentation/post_card.dart';
import 'package:travel_connect/core/shared/community/presentation/story_text.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart';

import '../../../support/fake_community_navigator.dart';

late FakeCommunityNavigator _navigator;

Future<FeedPost> _post(MockCommunityRepository repo, String id) async =>
    (await repo.fetchPost(id) as Ok<FeedPost>).value;

/// Ghi lại lời gọi lưu theo loại bài.
class _SaveLog extends MockCommunityRepository {
  _SaveLog() : super(latency: Duration.zero);

  final calls = <(String, String, bool)>[];

  @override
  Future<Result<bool>> setSaved(String postId, bool saved) {
    calls.add(('trip', postId, saved));
    return super.setSaved(postId, saved);
  }

  @override
  Future<Result<bool>> setCheckinSaved(String postId, bool saved) async {
    calls.add(('check-in', postId, saved));
    return Ok(saved);
  }
}

CheckinPost _checkin({String? caption}) => CheckinPost(
      id: 'x',
      author: const AuthorRef(accountId: 'u', displayName: 'An Nhiên'),
      place: const PostPlace(placeId: 'pl', name: 'Bến đò'),
      publishedAt: DateTime(2026, 12, 1, 8),
      caption: caption,
    );

final _mine = CheckinPost(
  id: 'x',
  author: const AuthorRef(accountId: 'me', displayName: 'Bạn'),
  place: const PostPlace(placeId: 'pl', name: 'Bến đò'),
  publishedAt: DateTime(2026, 12, 1, 8),
  isMine: true,
);

/// Mỗi dòng: có phải mục danh sách, và các đoạn (chữ, kiểu); kiểu gồm `b` đậm, `i` nghiêng.
List<List<Object>> _parsed(String story) => [
      for (final line in parseStory(story))
        [line.isBullet, [for (final r in line.runs) (r.text, '${r.bold ? 'b' : ''}${r.italic ? 'i' : ''}')]],
    ];

String _plain(String story) => parseStory(story).map((l) => l.runs.map((r) => r.text).join()).join('\n');

Future<void> _pump(
  WidgetTester tester,
  MockCommunityRepository repo,
  FeedPost post, {
  bool canEdit = true,
  bool opensAuthor = true,
  Size size = const Size(390, 844),
  double textScale = 1,
}) async {
  tester.view.physicalSize = size * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  _navigator = FakeCommunityNavigator()..canEdit = canEdit;
  await tester.pumpWidget(
    ProviderScope(
      overrides: communityOverrides(repo, _navigator),
      retry: (_, _) => null,
      child: MaterialApp(
        theme: AppTheme.light(),
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: Scaffold(body: SingleChildScrollView(child: PostCard(post: post, opensAuthor: opensAuthor, now: () => DateTime(2026, 12, 14)))),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Finder _button(String label) => find.byWidgetPredicate((w) => w is AppIconButton && w.label == label);

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

MockCommunityRepository _repo() => MockCommunityRepository(latency: Duration.zero);

void main() {
  testWidgets('TC-T090-4: thích p3 từ 23 lên 24, bấm lại về 23', (tester) async {
    final repo = _repo();
    await _pump(tester, repo, await _post(repo, 'p3'));
    expect(find.text('23'), findsOneWidget);

    await _tap(tester, find.byIcon(AppIcons.heart));
    expect(find.text('24'), findsOneWidget);
    expect(find.byIcon(AppIcons.heartFill), findsOneWidget);

    await _tap(tester, find.byIcon(AppIcons.heartFill));
    expect(find.text('23'), findsOneWidget);
    expect(find.byIcon(AppIcons.heartFill), findsNothing);
  });

  testWidgets('§7: thích lỗi thì trả lại số cũ và báo mất mạng', (tester) async {
    final repo = _repo();
    await _pump(tester, repo, await _post(repo, 'p3'));
    repo.failWith = const OfflineFailure();

    await _tap(tester, find.byIcon(AppIcons.heart));

    expect(find.text('23'), findsOneWidget);
    expect(find.text('Không có kết nối mạng. Kiểm tra kết nối rồi thử lại.'), findsOneWidget);
  });

  testWidgets('FR-T090-2: lưu và bỏ lưu đổi dấu trang', (tester) async {
    final repo = _repo();
    await _pump(tester, repo, await _post(repo, 'p3'));

    await _tap(tester, find.byIcon(AppIcons.bookmarkSimple));
    expect(find.byIcon(AppIcons.bookmarkSimpleFill), findsOneWidget);
    await _tap(tester, find.byIcon(AppIcons.bookmarkSimpleFill));
    expect(find.byIcon(AppIcons.bookmarkSimpleFill), findsNothing);
  });

  testWidgets('FR-T090-3: nút thông tin báo vị trí đã hoặc chưa xác thực', (tester) async {
    final repo = _repo();
    await _pump(tester, repo, await _post(repo, 'p3'));
    await _tap(tester, find.byTooltip('Vị trí của bài'));
    expect(find.text('Đã xác thực vị trí'), findsOneWidget);

    await tester.tapAt(const Offset(5, 800));
    await tester.pumpAndSettle();
    expect(find.text('Đã xác thực vị trí'), findsNothing);

    await tester.pumpWidget(const SizedBox());
    await _pump(tester, repo, await _post(repo, 'p4'));
    await _tap(tester, find.byTooltip('Vị trí của bài'));
    expect(find.text('Chưa xác thực vị trí'), findsOneWidget);
  });

  testWidgets('§6.2: điểm và khoảng cách null thì ẩn, không hiện 0', (tester) async {
    final post = CheckinPost(
      id: 'x',
      author: const AuthorRef(accountId: 'u', displayName: 'An Nhiên'),
      place: const PostPlace(placeId: 'pl', name: 'Bến đò'),
      publishedAt: DateTime(2026, 12, 1, 8),
      photos: const [CommunityPhoto.asset('hue')],
    );
    await _pump(tester, _repo(), post);

    expect(find.text('Bến đò'), findsOneWidget);
    expect(find.textContaining('km'), findsNothing);
    expect(find.byIcon(AppIcons.starFill), findsNothing);
  });

  testWidgets('FR-T090-2: bài có điểm hiện sao, số đánh giá và khoảng cách', (tester) async {
    final repo = _repo();
    await _pump(tester, repo, await _post(repo, 'p3'));

    expect(find.byIcon(AppIcons.starFill), findsOneWidget);
    expect(find.text('4.2'), findsOneWidget);
    expect(find.text('(8.640)'), findsOneWidget);
    expect(find.text('594 km'), findsOneWidget);
    expect(find.text('07:40, 13 thg 12'), findsOneWidget);
  });

  testWidgets('FR-T090-2: bài chuyến đi ghi số ngày, điểm dừng, người; ảnh vuốt đổi chấm', (tester) async {
    final repo = _repo();
    await _pump(tester, repo, await _post(repo, 't1'));

    expect(find.text('Chia sẻ chuyến đi · 12 thg 12'), findsOneWidget);
    expect(find.text('Đà Nẵng, Hội An'), findsOneWidget);
    expect(find.text('3 ngày · 21 điểm dừng · 2 người'), findsOneWidget);
    expect(find.byTooltip('Vị trí của bài'), findsNothing);
    expect(find.byKey(const ValueKey('postCardDot-0-on')), findsOneWidget);

    await tester.fling(find.byType(PageView), const Offset(-300, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('postCardDot-1-on')), findsOneWidget);
  });

  testWidgets('FR-T090-4: bài của mình không có menu ẩn, báo cáo', (tester) async {
    final repo = _repo();
    await _pump(tester, repo, await _post(repo, 'mine'));

    await _tap(tester, _button('Tuỳ chọn bài của Bạn'));
    expect(find.text('Ẩn bài này'), findsNothing);
    expect(find.text('Ẩn bài của Bạn'), findsNothing);
    expect(find.text('Báo cáo'), findsNothing);
    await tester.tapAt(const Offset(5, 800));
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Bạn'));
    expect(_navigator.calls, ['me']);
  });

  testWidgets('thẻ ở trang cá nhân của chính người đăng: chạm tên không mở chồng trang đó', (tester) async {
    await _pump(tester, _repo(), _mine, opensAuthor: false);
    await tester.tap(find.text('Bạn'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(_navigator.calls, isEmpty);
  });

  testWidgets('TASK-193: bài bớt ảnh khi đang xem ảnh cuối thì chấm của ảnh cuối còn lại sáng', (tester) async {
    CheckinPost withPhotos(int count) => CheckinPost(
      id: 'x',
      author: _mine.author,
      place: _mine.place,
      publishedAt: _mine.publishedAt,
      photos: List.filled(count, const CommunityPhoto.asset('hue')),
    );
    final repo = _repo();
    await _pump(tester, repo, withPhotos(3));
    for (var i = 0; i < 2; i++) {
      await tester.fling(find.byType(PageView), const Offset(-300, 0), 1000);
      await tester.pumpAndSettle();
    }
    expect(find.byKey(const ValueKey('postCardDot-2-on')), findsOneWidget);
    await _pump(tester, repo, withPhotos(2));
    expect(find.byKey(const ValueKey('postCardDot-1-on')), findsOneWidget);
  });

  group('TASK-179 · menu trên bài của mình', () {
    const edit = 'Sửa bài đăng';
    const audience = 'Ai xem được';

    testWidgets('TC-T179-5: bài chuyến đi của mình có đúng hai mục', (tester) async {
      final repo = _repo();
      await _pump(tester, repo, await _post(repo, 'mine'));
      await _tap(tester, _button('Tuỳ chọn bài của Bạn'));

      expect(find.text(edit), findsOneWidget);
      expect(find.text(audience), findsOneWidget);
      expect(find.byIcon(AppIcons.notePencil), findsOneWidget);
      expect(find.byIcon(AppIcons.eye), findsOneWidget);
      expect(find.byType(CircleAvatar), findsNWidgets(2));
    });

    testWidgets('TC-T179-5: cờ tắt thì chỉ còn "Ai xem được"', (tester) async {
      final repo = _repo();
      await _pump(tester, repo, await _post(repo, 'mine'), canEdit: false);
      await _tap(tester, _button('Tuỳ chọn bài của Bạn'));

      expect(find.text(edit), findsNothing);
      expect(find.text(audience), findsOneWidget);
    });

    // Sang cho đổi 31/12/2026 (TASK-193 §11 A1): trước đó bài check-in của mình không có nút.
    testWidgets('TC-T179-5, TC-T193-9: bài check-in của mình có đúng ba mục', (tester) async {
      await _pump(tester, _repo(), _mine, canEdit: false);
      await _tap(tester, _button('Tuỳ chọn bài của Bạn'));

      for (final item in ['Sửa bài', audience, 'Gắn vào chuyến', 'Xoá bài']) {
        expect(find.text(item), findsOneWidget);
      }
      expect(find.byType(CircleAvatar), findsNWidgets(4));
      expect(tester.widget<Text>(find.text('Xoá bài')).style?.color, AppColors.error);
    });

    for (final (item, call) in [
      ('Sửa bài', 'edit-checkin:x'),
      (audience, 'checkin-audience:x'),
      ('Xoá bài', 'delete-checkin:x'),
    ]) {
      testWidgets('TC-T193-9: chọn "$item" gọi đúng việc, đúng mã bài, một lần', (tester) async {
        await _pump(tester, _repo(), _mine);
        await _tap(tester, _button('Tuỳ chọn bài của Bạn'));
        await tester.tap(find.text(item));
        await tester.tap(find.text(item), warnIfMissed: false);
        await tester.pumpAndSettle();

        expect(_navigator.calls, [call]);
        expect(find.text('Đã xoá bài'), item == 'Xoá bài' ? findsOneWidget : findsNothing);
      });
    }

    testWidgets('TC-T193-14: không xoá thì không báo gì', (tester) async {
      await _pump(tester, _repo(), _mine);
      _navigator.deletes = false;
      await _tap(tester, _button('Tuỳ chọn bài của Bạn'));
      await _tap(tester, find.text('Xoá bài'));
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('TASK-193 §4: đang lưu mức xem thì khoá nút tuỳ chọn', (tester) async {
      await _pump(tester, _repo(), _mine);
      final gate = _navigator.audienceGate = Completer<void>();
      await _tap(tester, _button('Tuỳ chọn bài của Bạn'));
      await _tap(tester, find.text(audience));
      expect(tester.widget<AppIconButton>(_button('Tuỳ chọn bài của Bạn')).onPressed, isNull);
      gate.complete();
      await tester.pumpAndSettle();
      expect(tester.widget<AppIconButton>(_button('Tuỳ chọn bài của Bạn')).onPressed, isNotNull);
    });

    for (final (item, call) in [(edit, 'edit-post:mine'), (audience, 'audience:mine')]) {
      testWidgets('TC-T179-6: chọn "$item" mở đúng đường, đúng mã bài, một lần', (tester) async {
        final repo = _repo();
        await _pump(tester, repo, await _post(repo, 'mine'));
        await _tap(tester, _button('Tuỳ chọn bài của Bạn'));

        // Chạm hai lần trước khi menu kịp đóng.
        await tester.tap(find.text(item));
        await tester.tap(find.text(item), warnIfMissed: false);
        await tester.pumpAndSettle();

        expect(_navigator.calls, [call]);
        expect(find.byType(PostCard), findsOneWidget);
      });
    }

    testWidgets('TC-T179-6: chạm nút ba chấm hai lần liền chỉ mở một menu', (tester) async {
      final repo = _repo();
      await _pump(tester, repo, await _post(repo, 'mine'));
      await tester.tap(_button('Tuỳ chọn bài của Bạn'));
      await tester.tap(_button('Tuỳ chọn bài của Bạn'), warnIfMissed: false);
      await tester.pumpAndSettle();

      expect(find.text(audience), findsOneWidget);
    });

    testWidgets('TC-T179-14: chữ 130%, 360×640: không tràn, nút và mục từ 48dp', (tester) async {
      final repo = _repo();
      await _pump(tester, repo, await _post(repo, 'mine'), size: const Size(360, 640), textScale: 1.3);
      final button = tester.getSize(_button('Tuỳ chọn bài của Bạn'));
      expect(button.shortestSide, greaterThanOrEqualTo(48));
      await _tap(tester, _button('Tuỳ chọn bài của Bạn'));

      expect(tester.takeException(), isNull);
      for (final item in [edit, audience]) {
        final row = find.ancestor(of: find.text(item), matching: find.byType(InkWell)).first;
        expect(tester.getSize(row).height, greaterThanOrEqualTo(48));
      }
    });
  });

  testWidgets('TC-T090-6: dịch t1 rồi xem bản gốc', (tester) async {
    final repo = _repo();
    await _pump(tester, repo, await _post(repo, 't1'));

    await _tap(tester, find.text('Dịch sang tiếng Việt'));
    expect(find.textContaining('Chuyến 3 ngày 2 đêm'), findsOneWidget);
    expect(find.textContaining('Đã dịch từ tiếng Anh'), findsOneWidget);

    await _tap(tester, find.textContaining('Xem bản gốc'));
    expect(find.textContaining('A 3 days 2 nights trip'), findsOneWidget);
    expect(find.text('Dịch sang tiếng Việt'), findsOneWidget);
  });

  testWidgets('§7: dịch máy chủ chưa có thì báo bản sau', (tester) async {
    final repo = _repo();
    await _pump(tester, repo, await _post(repo, 't1'));
    repo.failWith = const UnsupportedFailure();

    await _tap(tester, find.text('Dịch sang tiếng Việt'));

    expect(find.text('Tính năng này sẽ có ở bản sau.'), findsOneWidget);
    expect(find.textContaining('A 3 days 2 nights trip'), findsOneWidget);
  });

  testWidgets('FR-T090-2: chạm người, ảnh, tên nơi, bình luận, gửi đi qua lớp điều hướng', (tester) async {
    final repo = _repo();
    await _pump(tester, repo, await _post(repo, 'p3'));

    await _tap(tester, find.text('Nam Phong'));
    await _tap(tester, find.byType(CommunityImage));
    await _tap(tester, find.text('Bánh khọt Gốc Vú Sữa'));
    await _tap(tester, find.byIcon(AppIcons.chatCircle));
    await _tap(tester, find.byIcon(AppIcons.paperPlaneTilt));

    expect(_navigator.calls,
        ['person:u-nam-phong', 'post:p3', 'place:Bánh khọt Gốc Vú Sữa', 'comments:p3', 'send:p3']);
  });

  testWidgets('FR-T090-2: tên chuyến chia sẻ mở chuyến đó', (tester) async {
    final repo = _repo();
    await _pump(tester, repo, await _post(repo, 't1'));

    await _tap(tester, find.text('Đà Nẵng, Hội An'));

    expect(_navigator.calls, ['trip:t1']);
  });

  group('TASK-188 · lưu theo loại bài', () {
    for (final (id, kind) in [('p3', 'check-in'), ('t1', 'trip')]) {
      testWidgets('TC-T188-9: lưu, bỏ lưu bài $kind gọi đúng việc của loại đó', (tester) async {
        final repo = _SaveLog();
        await _pump(tester, repo, await _post(repo, id));

        await _tap(tester, find.byIcon(AppIcons.bookmarkSimple));
        await _tap(tester, find.byIcon(AppIcons.bookmarkSimpleFill));

        expect(repo.calls, [(kind, id, true), (kind, id, false)]);
      });
    }
  });

  group('TASK-188 · lời kể có định dạng', () {
    test('TC-T188-10: thường, đậm, nghiêng', () {
      const story = 'Mì **rất đậm vị**, *đi sớm*';
      expect(_parsed(story), [
        [false, [('Mì ', ''), ('rất đậm vị', 'b'), (', ', ''), ('đi sớm', 'i')]],
      ]);
      expect(_plain(story), 'Mì rất đậm vị, đi sớm');
    });

    test('TC-T188-11: dòng danh sách', () {
      expect(_parsed('- Đi sớm\n- Mang nước'), [
        [true, [('Đi sớm', '')]],
        [true, [('Mang nước', '')]],
      ]);
      expect(_parsed('-5 độ'), [
        [false, [('-5 độ', '')]],
      ]);
    });

    test('TC-T188-12: dấu không đủ cặp thì hiện nguyên chữ', () {
      for (final text in ['Giá **50k', '2 * 3 = 6', '2 * 3 * 4', '**', '****', '* *', 'a ** b ** c', 'abc**']) {
        expect(_parsed(text), [
          [false, [(text, '')]],
        ], reason: text);
      }
    });

    test('đậm và nghiêng lồng nhau', () {
      for (final (text, runs) in [
        ('***cả hai***', [('cả hai', 'bi')]),
        ('**a *b* c**', [('a ', 'b'), ('b', 'bi'), (' c', 'b')]),
        ('**a *b***', [('a ', 'b'), ('b', 'bi')]),
        ('*a **b** c*', [('a ', 'i'), ('b', 'bi'), (' c', 'i')]),
        ('*a **b***', [('a ', 'i'), ('b', 'bi')]),
        ('***a** b*', [('a', 'bi'), (' b', 'i')]),
        ('***a* b**', [('a', 'bi'), (' b', 'b')]),
        ('**a***b*', [('a', 'b'), ('b', 'i')]),
        ('***a** b', [('*', ''), ('a', 'b'), (' b', '')]),
      ]) {
        expect(_parsed(text), [[false, runs]], reason: text);
      }
    });

    test('dòng trống giữ nguyên; đậm không kéo sang dòng sau', () {
      expect(_plain('Một\n\nHai'), 'Một\n\nHai');
      expect(_plain('**Một\nHai**'), '**Một\nHai**');
    });

    testWidgets('TC-T188-13, AC-T188-4: thẻ check-in hiện chữ đậm, không hiện dấu sao', (tester) async {
      await _pump(tester, _repo(), _checkin(caption: 'Mì **ngon**'));

      expect(find.text('Mì ngon'), findsOneWidget);
      expect(find.textContaining('**'), findsNothing);
      final bold = <String>[];
      tester.widget<Text>(find.text('Mì ngon')).textSpan!.visitChildren((span) {
        if (span is TextSpan && span.style?.fontWeight == FontWeight.w700) bold.add(span.text ?? '');
        return true;
      });
      expect(bold, ['ngon']);
    });

    testWidgets('thẻ check-in ẩn dòng nguồn ảnh ở cuối, giữ nguyên lời kể', (tester) async {
      await _pump(
        tester,
        _repo(),
        _checkin(caption: 'Leo lên **hải đăng** hơi mệt.\nĐáng công.\n\nẢnh: Ray (Manila) (CC BY-SA 4.0), Wikimedia Commons.'),
      );

      expect(find.text('Leo lên hải đăng hơi mệt.\nĐáng công.', findRichText: true), findsOneWidget);
      expect(find.textContaining('Wikimedia', findRichText: true), findsNothing);
    });

    for (final story in [
      'Ảnh: Lan (bạn mình), Wikimedia Commons.\n\nChiều nay gió lớn.',
      'Chiều nay gió lớn.\n\nẢnh: Lan chụp giúp.',
      'Mình hay tìm ảnh ở Wikimedia Commons.',
    ]) {
      testWidgets('chữ giống nguồn ảnh nhưng khác dạng thì hiện nguyên: "$story"', (tester) async {
        await _pump(tester, _repo(), _checkin(caption: story));

        expect(find.text(story, findRichText: true), findsOneWidget);
      });
    }

    testWidgets('danh sách hiện chấm đầu dòng, trình đọc màn hình chỉ đọc chữ', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, _repo(), _checkin(caption: 'Nên biết:\n- Đi **sớm**\n- Mang nước'));

      expect(find.text('Nên biết:'), findsOneWidget);
      expect(find.text('Đi sớm'), findsOneWidget);
      expect(find.text('Mang nước'), findsOneWidget);
      expect(find.bySemanticsLabel('Đi sớm'), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('[•*]')), findsNothing);
      handle.dispose();
    });

    testWidgets('TC-T188-14: lời giới thiệu của chuyến là chữ thường, giữ dấu sao', (tester) async {
      final post = SharedTripPost(SharedTripSummary(
        id: 't',
        author: const AuthorRef(accountId: 'u', displayName: 'An Nhiên'),
        destinationNames: const ['Huế'],
        dayCount: 3,
        activityCount: 5,
        caption: 'Đi *3 ngày*',
        publishedAt: DateTime(2026, 12, 1, 8),
      ));
      await _pump(tester, _repo(), post);

      expect(find.text('Đi *3 ngày*'), findsOneWidget);
    });
  });
}
