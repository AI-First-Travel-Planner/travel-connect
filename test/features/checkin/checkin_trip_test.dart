// TASK-237 · AC 1 → 5: gắn, gỡ chuyến cho bài check-in.

import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/media/image_sanitizer.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/domain/community_models.dart';
import 'package:travel_connect/core/shared/community/state/shared_post_revision.dart';
import 'package:travel_connect/core/shared/media/state/media_upload_controller.dart';
import 'package:travel_connect/core/shared/trip_list/domain/trip_manage.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart';
import 'package:travel_connect/features/checkin/data/checkin_api.dart';
import 'package:travel_connect/features/checkin/data/photo_renderer.dart';
import 'package:travel_connect/features/checkin/data/remote_checkin_repository.dart';
import 'package:travel_connect/features/checkin/domain/checkin_photo.dart';
import 'package:travel_connect/features/checkin/domain/checkin_repository.dart';
import 'package:travel_connect/features/checkin/presentation/my_checkin_actions.dart';
import 'package:travel_connect/features/checkin/state/checkin_form_controller.dart';
import 'package:travel_connect/features/checkin/state/checkin_photos_controller.dart';
import 'package:travel_connect/features/checkin/state/checkin_places_controller.dart';
import 'package:travel_connect/features/checkin/state/checkin_trips.dart';

import '../../support/fake_checkin_repository.dart';
import '../../support/fake_image_source.dart';

TripSummary _trip(
  String id, {
  String destinationId = 'da-nang',
  TripPhase phase = TripPhase.ongoing,
  TripRole role = TripRole.owner,
}) => TripSummary(
  id: id,
  title: 'Chuyến $id',
  startDate: '2026-12-30',
  endDate: '2027-01-02',
  phase: phase,
  myRole: role,
  destinations: [TripDestinationRef(destinationId: destinationId, name: 'Đà Nẵng', order: 1)],
  membership: const TripMembership(status: MembershipStatus.active),
);

class _Trips extends Fake implements TripManageRepository {
  _Trips(this.items);

  final List<TripSummary> items;

  @override
  Future<Result<TripListResult>> fetchTrips({TripPhase? phase, int limit = 20, int offset = 0}) async => Ok(
    TripListResult(
      items: items,
      pagination: (limit: limit, offset: offset, total: items.length),
      counts: (ongoing: 0, upcoming: 0, past: 0),
    ),
  );
}

class _Server implements HttpClientAdapter {
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<List<int>>? requestStream, Future<void>? cancel) async {
    requests.add(options);
    return ResponseBody.fromString(
      jsonEncode({
        'success': true,
        'data': {'id': 'c1'},
      }),
      200,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

final _trips = [
  _trip('dang-di'),
  _trip('da-di', phase: TripPhase.past, role: TripRole.editor),
  _trip('sap-di', phase: TripPhase.upcoming),
  _trip('chi-xem', role: TripRole.viewer),
];

ProviderContainer _container(FakeCheckinRepository repo) {
  final container = ProviderContainer(
    overrides: [
      checkinRepositoryProvider.overrideWithValue(repo),
      checkinTripRepositoryProvider.overrideWithValue(_Trips(_trips)),
      checkinClockProvider.overrideWithValue(() => DateTime.utc(2026, 12, 31, 3)),
      imageSanitizerProvider.overrideWithValue(FakeImageSanitizer(SanitizedImage(Uint8List(1)))),
      mediaRepositoryProvider.overrideWithValue(FakeMediaRepository()),
      photoRendererProvider.overrideWithValue(FakePhotoRenderer()),
    ],
    retry: (_, _) => null,
  );
  addTearDown(container.dispose);
  return container;
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  test('đăng kèm tripId; gắn là PUT, gỡ là DELETE đúng đường dẫn', () async {
    final server = _Server();
    final client = ApiClient(baseUrl: 'https://api.test', tokens: const StaticAccessTokenSource('t'), adapter: server);
    addTearDown(client.close);
    final repo = RemoteCheckinRepository(CheckinApi(client));
    final draft = CheckinDraft(
      placeId: 'p1',
      mediaIds: const ['m1'],
      visibility: PostVisibility.private,
      visitedOn: DateTime.utc(2026, 12, 31),
      tripId: 't1',
    );
    expect(await repo.createPost(draft, idempotencyKey: 'k'), isA<Ok<String>>());
    expect(await repo.attachTrip('c1', 't1'), isA<Ok<void>>());
    expect(await repo.detachTrip('c1'), isA<Ok<void>>());
    expect((server.requests[0].data as Map)['tripId'], 't1');
    expect(server.requests[1].data, {'tripId': 't1'});
    expect(
      [for (final request in server.requests.skip(1)) '${request.method} ${request.path}'],
      ['PUT /api/app/v1/community/posts/c1/trip', 'DELETE /api/app/v1/community/posts/c1/trip'],
    );
  });

  test(
    'gắn sẵn khi nơi thuộc chuyến được gợi ý; bỏ rồi thì không gắn lại; máy chủ từ chối thì bài còn nguyên',
    () async {
      final repo = FakeCheckinRepository();
      final container = _container(repo);
      final session = CheckinPhotoSession();
      final provider = checkinFormControllerProvider(session);
      container
        ..listen(provider, (_, _) {})
        ..listen(checkinPhotosControllerProvider(session), (_, _) {});
      final form = container.read(provider.notifier);
      CheckinPlace place(String destinationId) =>
          checkinPlace('p1', destinationId: destinationId, suggestedTripId: 'dang-di');

      // Danh sách chuyến về sau khi đã chọn nơi.
      form.setPlace(place('da-nang'), null);
      expect(container.read(provider).trip, isNull);
      await pumpEventQueue();
      expect(container.read(provider).trip?.id, 'dang-di');
      form.setPlace(place('hue'), null);
      expect(container.read(provider).trip, isNull);
      form.setPlace(place('da-nang'), null);
      expect(container.read(provider).trip?.id, 'dang-di');

      await container.read(checkinPhotosControllerProvider(session).notifier).add(['a']);
      form.setStory('Ngon');
      repo.postReplies.add(const Err(ApiFailure(code: 'TRIP_NOT_EDITOR', messageVi: 'câu của máy chủ')));
      final refused = await form.submit() as CheckinNotPosted;
      expect((refused.issue, refused.message), (CheckinPostIssue.tripRefused, 'câu của máy chủ'));
      expect((repo.posts.single.draft.tripId, container.read(provider).story), ('dang-di', 'Ngon'));

      form
        ..setTrip(null)
        ..setPlace(place('da-nang'), null);
      expect(await form.submit(), isA<CheckinPosted>());
      expect(repo.posts.last.draft.tripId, isNull);
    },
  );

  testWidgets('menu: gắn thì nói rõ cả nhóm xem ảnh và ghi chi; gỡ thì hỏi lại', (tester) async {
    final repo = FakeCheckinRepository();
    final container = _container(repo);
    final post = CheckinPost(
      id: 'c1',
      author: const AuthorRef(accountId: 'toi', displayName: 'Tôi'),
      place: const PostPlace(placeId: 'quan', name: 'Mì Quảng Bà Mua'),
      publishedAt: DateTime.utc(2026, 12, 31, 3),
      isMine: true,
      costVnd: 60000,
      visibility: PostVisibility.private,
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.light(),
          home: Builder(
            builder: (context) => Scaffold(
              body: Column(
                children: [
                  TextButton(onPressed: () => attachMyCheckin(context, post), child: const Text('gắn')),
                  TextButton(onPressed: () => detachMyCheckin(context, post), child: const Text('gỡ')),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    await _tap(tester, find.text('gắn'));
    expect(find.textContaining('kể cả khi bài chỉ mình bạn xem'), findsOneWidget);
    expect(find.text('Chi phí 60.000 đ cũng được ghi vào Chi tiêu của chuyến.'), findsOneWidget);
    expect(find.text('Chuyến da-di'), findsOneWidget);
    expect(find.text('Chuyến sap-di'), findsNothing);
    expect(find.text('Chuyến chi-xem'), findsNothing);
    await _tap(tester, find.text('Chuyến dang-di'));
    expect(repo.tripChanges, [(postId: 'c1', tripId: 'dang-di')]);
    expect(find.text('Đã gắn vào chuyến Chuyến dang-di'), findsOneWidget);

    await _tap(tester, find.text('gỡ'));
    expect(find.textContaining('kể cả khi bạn đã sửa'), findsOneWidget);
    await _tap(tester, find.text('Giữ lại'));
    expect(repo.tripChanges, hasLength(1));
    await _tap(tester, find.text('gỡ'));
    await _tap(tester, find.widgetWithText(AppButton, 'Gỡ khỏi chuyến'));
    expect(repo.tripChanges.last, (postId: 'c1', tripId: null));
    expect(container.read(sharedPostRevisionProvider), 2);
  });
}
