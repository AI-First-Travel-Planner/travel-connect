// TASK-193 · TC-T193-11 → 17: sửa, đổi người xem, xoá bài check-in của mình (RD-50p).

import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/community_navigator.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/design_system/tokens/app_icons.dart';
import 'package:travel_connect/core/media/image_sanitizer.dart';
import 'package:travel_connect/core/media/image_source_client.dart';
import 'package:travel_connect/core/media/photo_library.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/data/mock_community_repository.dart';
import 'package:travel_connect/core/shared/community/domain/community_models.dart';
import 'package:travel_connect/core/shared/community/state/community_providers.dart';
import 'package:travel_connect/core/shared/community/state/shared_post_revision.dart';
import 'package:travel_connect/core/shared/media/state/media_upload_controller.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart';
import 'package:travel_connect/features/checkin/domain/checkin_repository.dart';
import 'package:travel_connect/features/checkin/presentation/checkin_form_screen.dart';
import 'package:travel_connect/features/checkin/presentation/checkin_photos_screen.dart';
import 'package:travel_connect/features/checkin/presentation/my_checkin_actions.dart';
import 'package:travel_connect/features/checkin/presentation/widgets/photo_look_bar.dart';
import 'package:travel_connect/features/checkin/state/checkin_places_controller.dart';
import 'package:travel_connect/features/post/presentation/post_screen.dart';
import 'package:travel_connect/features/share/state/trip_share_controller.dart';

import '../../support/fake_checkin_repository.dart';
import '../../support/fake_community_navigator.dart';
import '../../support/fake_image_source.dart';
import '../../support/fake_photo_library.dart';

const _save = 'Lưu bài';
const _saved = 'Đã lưu bài';
const _reload = 'Tải lại';
const _discard = 'Bỏ các thay đổi?';
const _delete = 'Xoá bài';
const _deleteTitle = 'Xoá bài này?';
const _conflictText = 'Bài này vừa được sửa ở nơi khác. Vui lòng tải lại.';
const _goneText = 'Không tìm thấy bài đăng.';

const _conflict = ApiFailure(code: 'COMMUNITY_POST_VERSION_CONFLICT', messageVi: _conflictText);
const _gone = ApiFailure(code: 'COMMUNITY_POST_NOT_FOUND', messageVi: _goneText);

final _pixel = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==',
);

class _Feed extends MockCommunityRepository {
  _Feed() : super(latency: Duration.zero);

  /// Bài đang có trên máy chủ.
  Result<FeedPost> latest = const Err(ServerFailure());
  var reads = 0;
  Completer<void>? gate;

  @override
  Future<Result<FeedPost>> fetchPost(String postId) async {
    reads++;
    await gate?.future;
    return latest;
  }
}

CheckinPost _posted({
  int version = 3,
  String? story = '**Ngon**',
  PostVisibility visibility = PostVisibility.followers,
  List<String> photos = const ['anh-1', 'anh-2'],
}) => CheckinPost(
  id: 'c1',
  author: const AuthorRef(accountId: 'toi', displayName: 'Tôi'),
  place: const PostPlace(
    placeId: 'quan',
    name: 'Mì Quảng Bà Mua',
    type: StopType.dining,
    address: '1 Bạch Đằng',
    destinationName: 'Đà Nẵng',
  ),
  publishedAt: DateTime.utc(2026, 12, 30, 3),
  visitedOn: DateTime(2026, 12, 30),
  isMine: true,
  version: version,
  caption: story,
  costVnd: 60000,
  ratings: const FourRatings(price: 4),
  visibility: visibility,
  photos: [for (final id in photos) CommunityPhoto.network('https://anh.test/$id', mediaId: id)],
);

class _Rig {
  final repo = FakeCheckinRepository();
  final feed = _Feed();
  final source = FakeImageSource();
  late ProviderContainer container;
  bool? isDeleted;

  int get reloads => container.read(sharedPostRevisionProvider);

  Future<void> open(
    WidgetTester tester, {
    CheckinPost? post,
    bool canPostPublicly = true,
    Size size = const Size(360, 780),
    double textScale = 1,
  }) async {
    tester.view.physicalSize = size * 3;
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    container = ProviderContainer(
      overrides: [
        ...communityOverrides(feed, const AppCommunityNavigator()),
        shareLevelsEnabledProvider.overrideWithValue(canPostPublicly),
        imageSourceClientProvider.overrideWithValue(source),
        photoLibraryProvider.overrideWithValue(FakePhotoLibrary()),
        imageSanitizerProvider.overrideWithValue(FakeImageSanitizer(SanitizedImage(_pixel))),
        mediaRepositoryProvider.overrideWithValue(FakeMediaRepository()),
        checkinRepositoryProvider.overrideWith((ref) {
          ref.watch(communitySessionProvider);
          return _SessionRepository(repo);
        }),
        checkinClockProvider.overrideWithValue(() => DateTime.utc(2026, 12, 31, 3)),
      ],
      retry: (_, _) => null,
    );
    addTearDown(container.dispose);
    final mine = post ?? _posted();
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.light(),
          home: Builder(
            builder: (context) => Scaffold(
              body: Column(
                children: [
                  TextButton(
                    onPressed: () => editMyCheckin(context, mine, canPostPublicly: canPostPublicly),
                    child: const Text('sửa'),
                  ),
                  TextButton(
                    onPressed: () => changeMyCheckinAudience(context, mine, canPostPublicly: canPostPublicly),
                    child: const Text('người xem'),
                  ),
                  TextButton(
                    onPressed: () async => isDeleted = await deleteMyCheckin(context, mine),
                    child: const Text('xoá'),
                  ),
                  TextButton(
                    onPressed: () => const AppCommunityNavigator().openCheckin(context, mine.id),
                    child: const Text('xem bài'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> openEditor(WidgetTester tester, {CheckinPost? post, bool canPostPublicly = true}) async {
    await open(tester, post: post, canPostPublicly: canPostPublicly);
    await _tap(tester, find.text('sửa'));
    expect(_form, findsOneWidget);
  }
}

/// Mỗi phiên một bản, như `data_overrides.dart`.
class _SessionRepository implements CheckinRepository {
  _SessionRepository(this._repo);

  final FakeCheckinRepository _repo;

  @override
  Future<Result<void>> updatePost(String postId, CheckinEdit edit) => _repo.updatePost(postId, edit);

  @override
  Future<Result<void>> deletePost(String postId) => _repo.deletePost(postId);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final _form = find.byType(CheckinFormScreen);
final _story = find.descendant(of: _form, matching: find.byType(TextField));
final _close = find.descendant(of: _form, matching: find.widgetWithIcon(IconButton, AppIcons.x));

Finder _button(String label) => find.widgetWithText(AppButton, label);
bool _isOn(WidgetTester tester, String label) => tester.widget<AppButton>(_button(label)).onPressed != null;
String _text(WidgetTester tester) => tester.widget<TextField>(_story).controller!.text;

Future<void> _tap(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isNotEmpty) await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Bấm rồi còn quay vòng nên không `pumpAndSettle` được.
Future<void> _tapWhileSending(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

Future<void> _type(WidgetTester tester, String text) async {
  await tester.enterText(_story, text);
  await tester.pump();
}

void main() {
  group('sửa bài', () {
    testWidgets('TC-T193-11: nội dung cũ; nơi, ngày chỉ để xem; không có dòng vị trí', (tester) async {
      final rig = _Rig();
      await rig.openEditor(tester);
      expect(find.text('Sửa bài'), findsOneWidget);
      expect(_text(tester), 'Ngon');
      expect(find.bySemanticsLabel('Giá cả, 4 trên 5'), findsOneWidget);
      expect(find.text('60.000 đ'), findsOneWidget);
      expect(find.text('Bạn bè'), findsOneWidget);
      expect(_isOn(tester, _save), isFalse);

      expect(tester.widget<AppChip>(find.widgetWithText(AppChip, 'Hôm qua')).onPressed, isNull);
      final card = find.ancestor(of: find.text('Mì Quảng Bà Mua'), matching: find.byType(InkWell));
      expect(tester.widget<InkWell>(card).onTap, isNull);
      expect(find.bySemanticsLabel('Đổi nơi'), findsNothing);
      expect(find.textContaining('Chưa xác thực vị trí'), findsNothing);
      expect(find.byIcon(AppIcons.arrowLeft), findsNothing);
    });

    testWidgets('TC-T193-11: "Sửa ảnh" rồi "Tiếp" về thẳng màn sửa', (tester) async {
      final rig = _Rig();
      await rig.openEditor(tester);
      await _tap(tester, find.text('Sửa ảnh'));
      expect(find.byType(CheckinPhotosScreen), findsOneWidget);
      await _tap(tester, find.text('Xoá ảnh này'));
      await _tap(tester, find.text('Tiếp (1)'));
      expect(_form, findsOneWidget);
      expect(find.byType(CheckinPhotosScreen), findsNothing);
      await _tap(tester, _button(_save));
      expect(rig.repo.edits.single.edit.mediaIds, ['anh-2']);
    });

    testWidgets('AC-T193-1: lưu xong báo "Đã lưu bài", danh sách đọc lại', (tester) async {
      final rig = _Rig();
      await rig.openEditor(tester);
      await _type(tester, 'Rất ngon');
      await _tap(tester, _button(_save));
      expect(_form, findsNothing);
      expect(find.text(_saved), findsOneWidget);
      expect((rig.repo.edits.single.edit.version, rig.reloads), (3, 1));
    });

    testWidgets('AC-T194-3: khung của ảnh thêm lúc sửa in nơi và ngày của bài', (tester) async {
      final rig = _Rig();
      await rig.openEditor(tester);
      await _tap(tester, find.text('Sửa ảnh'));
      rig.source.many = ['/cache/moi.jpg'];
      await _tap(tester, find.bySemanticsLabel('Thêm ảnh'));
      await _tap(tester, find.text('Chọn ảnh có sẵn'));
      expect(
        tester.widget<PhotoLookView>(find.byType(PhotoLookView)).caption,
        (place: 'Mì Quảng Bà Mua', day: DateTime.utc(2026, 12, 30)),
      );
    });

    for (final (name, failure, text) in [
      ('mất mạng', const OfflineFailure(), 'Không có mạng. Những gì bạn sửa vẫn còn ở đây.'),
      ('lỗi máy chủ', const ServerFailure(), 'Đã có lỗi xảy ra. Vui lòng thử lại.'),
    ]) {
      testWidgets('TC-T193-16: $name thì giữ nội dung đang sửa', (tester) async {
        final rig = _Rig()..repo.editReplies.add(Err(failure));
        await rig.openEditor(tester);
        await _type(tester, 'Rất ngon');
        await _tap(tester, _button(_save));
        expect(find.text(text), findsOneWidget);
        expect((_text(tester), _isOn(tester, _save), rig.reloads), ('Rất ngon', true, 0));
      });
    }

    testWidgets('TC-T193-16: bài không còn thì đóng màn sửa, danh sách đọc lại', (tester) async {
      final rig = _Rig()..repo.editReplies.add(const Err(_gone));
      await rig.openEditor(tester);
      await _type(tester, 'Rất ngon');
      await _tap(tester, _button(_save));
      expect(_form, findsNothing);
      expect(find.text(_goneText), findsOneWidget);
      expect(rig.reloads, 1);
    });

    testWidgets('TC-T193-15: đổi ở nơi khác, "Ở lại" giữ chữ, "Bỏ" hiện bản mới nhất', (tester) async {
      final rig = _Rig()..repo.editReplies.addAll([const Err(_conflict), const Err(_conflict)]);
      rig.feed.latest = Ok(_posted(version: 5, story: 'Bản mới', photos: ['anh-2']));
      await rig.openEditor(tester);
      await _type(tester, 'Rất ngon');
      await _tap(tester, _button(_save));
      expect(find.text(_conflictText), findsOneWidget);
      await _tap(tester, find.text(_reload));
      expect(find.text(_discard), findsOneWidget);
      await _tap(tester, find.text('Ở lại'));
      expect((_text(tester), rig.feed.reads), ('Rất ngon', 0));

      await _tap(tester, _button(_save));
      await _tap(tester, find.text(_reload));
      await _tap(tester, find.text('Bỏ'));
      expect((_text(tester), _isOn(tester, _save), rig.reloads), ('Bản mới', false, 1));

      await _type(tester, 'Bản mới hơn');
      await _tap(tester, _button(_save));
      expect((rig.repo.edits.last.edit.version, rig.repo.edits.last.edit.mediaIds), (5, null));
      expect(find.text(_saved), findsOneWidget);
    });

    testWidgets('tải lại không được thì giữ nội dung; bài đã mất thì đóng màn', (tester) async {
      final rig = _Rig()..repo.editReplies.addAll([const Err(_conflict), const Err(_conflict)]);
      await rig.openEditor(tester);
      await _type(tester, 'Rất ngon');
      await _tap(tester, _button(_save));
      await _tap(tester, find.text(_reload));
      await _tap(tester, find.text('Bỏ'));
      expect(find.text('Đã có lỗi xảy ra. Vui lòng thử lại.'), findsOneWidget);
      expect(_text(tester), 'Rất ngon');

      rig.feed.latest = const Err(_gone);
      await _tap(tester, _button(_save));
      await _tap(tester, find.text(_reload));
      await _tap(tester, find.text('Bỏ'));
      expect(_form, findsNothing);
      expect(find.text(_goneText), findsOneWidget);
    });

    testWidgets('bấm quay lại lúc đang tải lại: bản mới về thì bỏ hộp thoại, màn sửa vẫn đóng được', (tester) async {
      final rig = _Rig()..repo.editReplies.add(const Err(_conflict));
      rig.feed.latest = Ok(_posted(version: 5, story: 'Bản mới'));
      final gate = rig.feed.gate = Completer<void>();
      await rig.openEditor(tester);
      await _type(tester, 'Rất ngon');
      await _tap(tester, _button(_save));
      await _tap(tester, find.text(_reload));
      await _tapWhileSending(tester, find.text('Bỏ'));
      await tester.binding.handlePopRoute();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text(_discard), findsOneWidget);
      gate.complete();
      await tester.pumpAndSettle();
      expect(find.text(_discard), findsNothing);
      expect(_text(tester), 'Bản mới');
      await _tap(tester, _close);
      expect(_form, findsNothing);
    });

    testWidgets('bỏ sửa lúc đang tải lại, bản mới về khi màn sửa còn đang đóng: màn trước vẫn còn', (tester) async {
      final rig = _Rig()..repo.editReplies.add(const Err(_conflict));
      rig.feed.latest = Ok(_posted(version: 5, story: 'Bản mới'));
      final gate = rig.feed.gate = Completer<void>();
      await rig.openEditor(tester);
      await _type(tester, 'Rất ngon');
      await _tap(tester, _button(_save));
      await _tap(tester, find.text(_reload));
      await _tapWhileSending(tester, find.text('Bỏ'));
      await tester.binding.handlePopRoute();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(find.text('Bỏ'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(_form, findsOneWidget);
      gate.complete();
      await tester.pumpAndSettle();
      expect(_form, findsNothing);
      expect(find.text('người xem'), findsOneWidget);
    });

    testWidgets('chưa đổi gì thì đóng ngay; đã đổi thì hỏi "Bỏ các thay đổi?"', (tester) async {
      final rig = _Rig();
      await rig.openEditor(tester);
      await _tap(tester, _close);
      expect(_form, findsNothing);

      await _tap(tester, find.text('sửa'));
      await _type(tester, 'Rất ngon');
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text(_discard), findsOneWidget);
      await _tap(tester, find.text('Ở lại'));
      expect(_text(tester), 'Rất ngon');
      await _tap(tester, _close);
      await _tap(tester, find.text('Bỏ'));
      expect(_form, findsNothing);
      expect(rig.repo.edits, isEmpty);
      expect(find.text(_saved), findsNothing);
    });

    testWidgets('màn ảnh: chưa đổi thì về màn sửa; bỏ hết ảnh rồi Đóng thì vẫn hỏi', (tester) async {
      final rig = _Rig();
      await rig.openEditor(tester, post: _posted(photos: ['anh-1']));
      await _tap(tester, find.text('Sửa ảnh'));
      await _tap(tester, find.widgetWithIcon(IconButton, AppIcons.x).last);
      expect(_form, findsOneWidget);

      await _tap(tester, find.text('Sửa ảnh'));
      await _tap(tester, find.text('Xoá ảnh này'));
      expect(find.text('Thêm ít nhất một ảnh nơi bạn đang ở'), findsOneWidget);
      await _tap(tester, find.widgetWithIcon(IconButton, AppIcons.x).last);
      expect(find.text(_discard), findsOneWidget);
      await _tap(tester, find.text('Bỏ'));
      expect(_form, findsNothing);
      expect(find.byType(CheckinPhotosScreen), findsNothing);
      expect(find.text('sửa'), findsOneWidget);
    });

    testWidgets('đóng lúc đang lưu: báo bài có thể vẫn được lưu, lưu được thì danh sách đọc lại', (tester) async {
      final rig = _Rig();
      final gate = rig.repo.editGate = Completer<void>();
      await rig.openEditor(tester);
      await _type(tester, 'Rất ngon');
      await _tapWhileSending(tester, _button(_save));
      expect(find.text('Đang lưu bài'), findsOneWidget);
      await _tapWhileSending(tester, _close);
      expect(find.text('Thay đổi đang được gửi, có thể vẫn được lưu.'), findsOneWidget);
      await tester.tap(find.text('Bỏ'));
      await tester.pumpAndSettle();
      expect(_form, findsNothing);
      gate.complete();
      await tester.pumpAndSettle();
      expect(rig.reloads, 1);
    });

    testWidgets('hết phiên thì đóng cả màn ảnh lẫn màn sửa', (tester) async {
      final rig = _Rig();
      await rig.openEditor(tester);
      await _tap(tester, find.text('Sửa ảnh'));
      rig.container.invalidate(communitySessionProvider);
      await tester.pumpAndSettle();
      expect(_form, findsNothing);
      expect(find.byType(CheckinPhotosScreen), findsNothing);
    });

    testWidgets('TC-T193-13: bản không có Công khai, bài đang Công khai', (tester) async {
      final rig = _Rig();
      await rig.openEditor(tester, post: _posted(visibility: PostVisibility.public), canPostPublicly: false);
      await _tap(tester, find.widgetWithText(AppChip, 'Công khai'));
      expect(find.text('Mọi người xem được ở Khám phá'), findsOneWidget);
      await _tap(tester, find.text('Người đang theo dõi bạn xem được'));
      await _tap(tester, _button(_save));
      expect(rig.repo.edits.single.edit.visibility, PostVisibility.followers);
    });

    testWidgets('TC-T193-17: 360×640, cỡ chữ 130%', (tester) async {
      final rig = _Rig();
      await rig.open(tester, size: const Size(360, 640), textScale: 1.3);
      await _tap(tester, find.text('sửa'));
      expect(tester.takeException(), isNull);
      await _tap(tester, _close);
      await _tap(tester, find.text('xoá'));
      expect(find.text(_deleteTitle), findsOneWidget);
      expect(tester.takeException(), isNull);
      for (final label in ['Giữ lại', _delete]) {
        expect(tester.getSize(_button(label)).height, greaterThanOrEqualTo(48));
      }
    });
  });

  group('đổi ai xem được', () {
    Future<void> choose(WidgetTester tester, _Rig rig, String level) async {
      await _tap(tester, find.text('người xem'));
      expect(find.text('Ai xem được bài này?'), findsOneWidget);
      await _tap(tester, find.text(level));
    }

    testWidgets('TC-T193-12: Bạn bè sang Chỉ mình tôi; chọn lại mức cũ thì không gửi', (tester) async {
      final rig = _Rig();
      await rig.open(tester);
      await choose(tester, rig, 'Bạn bè');
      expect(rig.repo.edits, isEmpty);
      await choose(tester, rig, 'Chỉ mình tôi');
      final (:postId, :edit) = rig.repo.edits.single;
      expect((postId, edit.version, edit.visibility), ('c1', 3, PostVisibility.private));
      expect((edit.story, edit.ratings, edit.cost, edit.mediaIds), (null, null, null, null));
      expect(find.text(_saved), findsOneWidget);
      expect(rig.reloads, 1);
    });

    for (final (visibility, canPostPublicly, shows) in [
      (PostVisibility.public, false, true),
      (PostVisibility.followers, false, false),
      (PostVisibility.followers, true, true),
    ]) {
      testWidgets('TC-T193-13: bài ${visibility.name}, cờ $canPostPublicly', (tester) async {
        final rig = _Rig();
        await rig.open(tester, post: _posted(visibility: visibility), canPostPublicly: canPostPublicly);
        await _tap(tester, find.text('người xem'));
        expect(find.text('Công khai'), shows ? findsOneWidget : findsNothing);
      });
    }

    testWidgets('mất mạng: báo lỗi, bài giữ nguyên', (tester) async {
      final rig = _Rig()..repo.editReplies.add(const Err(OfflineFailure()));
      await rig.open(tester);
      await choose(tester, rig, 'Chỉ mình tôi');
      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.text(_saved), findsNothing);
      expect(rig.reloads, 0);
    });

    testWidgets('đổi ở nơi khác: "Tải lại" thì danh sách đọc lại', (tester) async {
      final rig = _Rig()..repo.editReplies.add(const Err(_conflict));
      rig.feed.latest = Ok(_posted(version: 5));
      await rig.open(tester);
      await choose(tester, rig, 'Chỉ mình tôi');
      expect(find.text(_conflictText), findsOneWidget);
      expect(rig.reloads, 0);
      await _tap(tester, find.text(_reload));
      expect(rig.reloads, 1);
    });

    testWidgets('lần trước đã tới máy chủ mà không có trả lời: coi là đã lưu', (tester) async {
      final rig = _Rig()..repo.editReplies.add(const Err(_conflict));
      rig.feed.latest = Ok(_posted(version: 4, visibility: PostVisibility.private));
      await rig.open(tester);
      await choose(tester, rig, 'Chỉ mình tôi');
      expect(find.text(_saved), findsOneWidget);
      expect(rig.reloads, 1);
    });

    testWidgets('thẻ còn ghi mức cũ mà bài đã Công khai: chọn lại mức cũ thì vẫn lưu', (tester) async {
      final rig = _Rig();
      rig.feed.latest = Ok(_posted(version: 4, visibility: PostVisibility.public));
      await rig.open(tester, post: _posted(visibility: PostVisibility.private));
      await choose(tester, rig, 'Chỉ mình tôi');
      final edit = rig.repo.edits.single.edit;
      expect((edit.version, edit.visibility), (4, PostVisibility.private));
      expect(find.text(_saved), findsOneWidget);
      expect(rig.reloads, 1);
    });

    testWidgets('chọn lại đúng mức máy chủ đang giữ: không gửi, không báo', (tester) async {
      final rig = _Rig();
      rig.feed.latest = Ok(_posted());
      await rig.open(tester);
      await choose(tester, rig, 'Bạn bè');
      expect((rig.feed.reads, rig.repo.edits.length, rig.reloads), (1, 0, 0));
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('chọn lại mức cũ mà không hỏi được máy chủ: báo lỗi, không im lặng', (tester) async {
      final rig = _Rig()..feed.latest = const Err(OfflineFailure());
      await rig.open(tester);
      await choose(tester, rig, 'Bạn bè');
      expect(rig.repo.edits, isEmpty);
      expect(find.byType(SnackBar), findsOneWidget);
    });

    testWidgets('bài không còn: báo câu của máy chủ, danh sách đọc lại', (tester) async {
      final rig = _Rig()..repo.editReplies.add(const Err(_gone));
      await rig.open(tester);
      await choose(tester, rig, 'Chỉ mình tôi');
      expect(find.text(_goneText), findsOneWidget);
      expect(rig.reloads, 1);
    });
  });

  group('từ RD-09, đường đi thật', () {
    Future<void> choose(WidgetTester tester, String item) async {
      await _tap(tester, find.byWidgetPredicate((w) => w is AppIconButton && w.label == 'Tuỳ chọn'));
      await _tap(tester, find.text(item));
    }

    for (final (name, reply, text) in [
      ('mất mạng', const Err<void>(OfflineFailure()), null),
      ('đổi ở nơi khác', const Err<void>(_conflict), _conflictText),
      ('lưu được', const Ok<void>(null), _saved),
    ]) {
      testWidgets('đổi người xem rồi quay lại ngay, $name: vẫn báo ở màn trước', (tester) async {
        final rig = _Rig()..repo.editReplies.add(reply);
        rig.feed.latest = Ok(_posted());
        final gate = rig.repo.editGate = Completer<void>();
        await rig.open(tester);
        await _tap(tester, find.text('xem bài'));
        await choose(tester, 'Ai xem được');
        await _tap(tester, find.text('Chỉ mình tôi').last);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.byType(PostScreen), findsNothing);
        gate.complete();
        await tester.pumpAndSettle();
        expect(find.byType(SnackBar), findsOneWidget);
        if (text != null) expect(find.text(text), findsOneWidget);
      });
    }

    testWidgets('đổi người xem ở màn dưới rồi mở RD-09: báo ở RD-09', (tester) async {
      final rig = _Rig()..feed.latest = Ok(_posted());
      final gate = rig.repo.editGate = Completer<void>();
      await rig.open(tester);
      await _tap(tester, find.text('người xem'));
      await _tap(tester, find.text('Chỉ mình tôi'));
      await _tap(tester, find.text('xem bài'));
      gate.complete();
      await tester.pumpAndSettle();
      expect(find.descendant(of: find.byType(PostScreen), matching: find.text(_saved)), findsOneWidget);
    });

    testWidgets('sửa rồi xoá bài', (tester) async {
      final rig = _Rig()..feed.latest = Ok(_posted());
      await rig.open(tester);
      await _tap(tester, find.text('xem bài'));
      await choose(tester, 'Sửa bài');
      await _type(tester, 'Rất ngon');
      rig.feed.latest = Ok(_posted(version: 4, story: 'Rất ngon'));
      await _tap(tester, _button(_save));
      expect(find.text(_saved), findsOneWidget);
      expect(find.text('Rất ngon'), findsOneWidget);

      await choose(tester, _delete);
      await _tap(tester, _button(_delete));
      expect(rig.repo.deleted, ['c1']);
      expect(find.byType(PostScreen), findsNothing);
      expect(find.text('Đã xoá bài'), findsOneWidget);
    });
  });

  group('xoá bài', () {
    testWidgets('TC-T193-14: hỏi lại, nói rõ không lấy lại được; "Giữ lại" thì không gửi', (tester) async {
      final rig = _Rig();
      await rig.open(tester);
      await _tap(tester, find.text('xoá'));
      expect(find.text(_deleteTitle), findsOneWidget);
      expect(find.text('Bài cùng lượt thích và bình luận sẽ mất, không lấy lại được.'), findsOneWidget);
      await _tap(tester, find.text('Giữ lại'));
      expect(rig.isDeleted, false);
      expect(rig.repo.deleted, isEmpty);
    });

    testWidgets('đang xoá: nút quay vòng, bấm nữa hay bấm quay lại đều không ăn; xong thì trả true', (tester) async {
      final rig = _Rig();
      final gate = rig.repo.deleteGate = Completer<void>();
      await rig.open(tester);
      await _tap(tester, find.text('xoá'));
      await _tapWhileSending(tester, _button(_delete));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.tap(_button(_delete), warnIfMissed: false);
      await tester.tap(find.text('Giữ lại'), warnIfMissed: false);
      await tester.binding.handlePopRoute();
      await tester.tapAt(const Offset(5, 5));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text(_deleteTitle), findsOneWidget);
      gate.complete();
      await tester.pumpAndSettle();
      expect(rig.repo.deleted, ['c1']);
      expect((rig.isDeleted, rig.reloads), (true, 1));
      expect(find.text(_deleteTitle), findsNothing);
    });

    testWidgets('mất mạng: đóng hộp thoại, báo lỗi, bài giữ nguyên', (tester) async {
      final rig = _Rig()..repo.deleteReplies.add(const Err(OfflineFailure()));
      await rig.open(tester);
      await _tap(tester, find.text('xoá'));
      await _tap(tester, _button(_delete));
      expect(find.text(_deleteTitle), findsNothing);
      expect(find.byType(SnackBar), findsOneWidget);
      expect((rig.isDeleted, rig.reloads), (false, 0));
    });
  });
}
