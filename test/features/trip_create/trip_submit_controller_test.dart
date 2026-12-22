// TASK-025 · TC-08, TC-09: bộ gửi `TripSubmitController` giữ `Idempotency-Key` khi thử lại và chặn gửi trùng.

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/destinations/state/destination_catalog_provider.dart';
import 'package:travel_connect/features/trip_create/domain/trip_create_repository.dart';
import 'package:travel_connect/features/trip_create/domain/trip_input.dart';
import 'package:travel_connect/features/trip_create/state/trip_submit_controller.dart';

class _Repo implements TripCreateRepository {
  _Repo(this.answers);

  /// Lần gọi thứ i trả `answers[i]` (hết thì lặp phần tử cuối).
  final List<FutureOr<Result<CreatedTrip>>> answers;
  final calls = <(TripInput, String)>[];

  @override
  Future<Result<CreatedTrip>> create(TripInput input, {required String idempotencyKey}) async {
    calls.add((input, idempotencyKey));
    return answers[(calls.length - 1).clamp(0, answers.length - 1)];
  }
}

class _ThrowingRepo implements TripCreateRepository {
  @override
  Future<Result<CreatedTrip>> create(TripInput input, {required String idempotencyKey}) async =>
      throw StateError('lỗi bất ngờ');
}

const _created = Ok<CreatedTrip>(CreatedTrip(id: '01900000-0000-7000-8000-0000000b0001', version: 1));
const _daNang = Destination(id: '01900000-0000-7000-8000-000000000002', name: 'Đà Nẵng', province: '');

TripDraft _draft({List<Destination> destinations = const [_daNang], int budget = 10000000}) => TripDraft(
  destinations: destinations,
  start: DateTime(2026, 12, 1),
  end: DateTime(2026, 12, 3),
  budget: budget,
);

ProviderContainer _container(_Repo repo, {Future<List<Destination>> Function()? catalog}) {
  // Tắt tự thử lại như `appRoot`: provider lỗi trả lỗi ngay, không chờ vòng thử lại của Riverpod.
  final container = ProviderContainer(
    retry: (_, _) => null,
    overrides: [
      tripCreateRepositoryProvider.overrideWithValue(repo),
      destinationCatalogProvider.overrideWith((ref) => (catalog ?? () async => const [_daNang])()),
    ],
  );
  addTearDown(container.dispose);
  // Giữ controller sống như màn đang mở (autoDispose).
  container.listen(tripSubmitControllerProvider, (_, _) {});
  return container;
}

void main() {
  test('TC-08 · lỗi mạng rồi "Thử lại" không sửa form: hai request cùng key', () async {
    final repo = _Repo([const Err(OfflineFailure()), _created]);
    final c = _container(repo);
    final notifier = c.read(tripSubmitControllerProvider.notifier);

    await notifier.submit(_draft());
    expect(c.read(tripSubmitControllerProvider), isA<TripSubmitFailed>());
    expect((c.read(tripSubmitControllerProvider) as TripSubmitFailed).failure, isA<OfflineFailure>());

    await notifier.submit(_draft());
    expect(c.read(tripSubmitControllerProvider), isA<TripSubmitCreated>());

    expect(repo.calls, hasLength(2));
    expect(repo.calls[0].$2, repo.calls[1].$2);
    expect(repo.calls[0].$2, matches(RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-7[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$')));
  });

  test('TC-08 · sửa ngân sách rồi gửi: request sau có key khác', () async {
    final repo = _Repo([const Err(ServerFailure()), _created]);
    final c = _container(repo);
    final notifier = c.read(tripSubmitControllerProvider.notifier);

    await notifier.submit(_draft());
    await notifier.submit(_draft(budget: 12000000));

    expect(repo.calls, hasLength(2));
    expect(repo.calls[0].$2 == repo.calls[1].$2, isFalse);
    expect(repo.calls[1].$1.budgetVnd, 12000000);
  });

  test('TC-09 · gọi gửi hai lần liền khi đang submitting: một request', () async {
    final pending = Completer<Result<CreatedTrip>>();
    final repo = _Repo([pending.future]);
    final c = _container(repo);
    final notifier = c.read(tripSubmitControllerProvider.notifier);

    final first = notifier.submit(_draft());
    await Future<void>.delayed(Duration.zero);
    expect(c.read(tripSubmitControllerProvider), isA<TripSubmitting>());
    await notifier.submit(_draft());

    pending.complete(_created);
    await first;
    expect(repo.calls, hasLength(1));
    expect((c.read(tripSubmitControllerProvider) as TripSubmitCreated).trip.id, '01900000-0000-7000-8000-0000000b0001');
  });

  test('nơi ngoài danh mục: TripSubmitUnsupported, không gửi request', () async {
    final repo = _Repo([_created]);
    final c = _container(repo);

    await c.read(tripSubmitControllerProvider.notifier).submit(
      _draft(destinations: const [Destination(name: 'Huế', province: 'Huế')]),
    );

    expect(c.read(tripSubmitControllerProvider), isA<TripSubmitUnsupported>());
    expect((c.read(tripSubmitControllerProvider) as TripSubmitUnsupported).names, ['Huế']);
    expect(repo.calls, isEmpty);
  });

  test('nơi từ câu kể khớp danh mục: gửi id của danh mục', () async {
    final repo = _Repo([_created]);
    final c = _container(repo);

    await c.read(tripSubmitControllerProvider.notifier).submit(
      _draft(destinations: const [Destination(name: 'Đà Nẵng', province: 'Đà Nẵng')]),
    );

    expect(repo.calls.single.$1.destinationIds, [_daNang.id]);
  });

  test('danh mục mất mạng: TripSubmitFailed(OfflineFailure), không gửi; thử lại tải lại danh mục', () async {
    var offline = true;
    final repo = _Repo([_created]);
    final c = _container(
      repo,
      catalog: () async => offline ? throw const OfflineFailure() : const [_daNang],
    );
    final notifier = c.read(tripSubmitControllerProvider.notifier);
    final fromPrompt = _draft(destinations: const [Destination(name: 'Đà Nẵng', province: 'Đà Nẵng')]);

    await notifier.submit(fromPrompt);
    expect((c.read(tripSubmitControllerProvider) as TripSubmitFailed).failure, isA<OfflineFailure>());
    expect(repo.calls, isEmpty);

    offline = false;
    await notifier.submit(fromPrompt);
    expect(c.read(tripSubmitControllerProvider), isA<TripSubmitCreated>());
  });

  test('mọi nơi đã có id: không cần tải danh mục', () async {
    final repo = _Repo([_created]);
    final c = _container(repo, catalog: () async => throw const OfflineFailure());

    await c.read(tripSubmitControllerProvider.notifier).submit(_draft());

    expect(c.read(tripSubmitControllerProvider), isA<TripSubmitCreated>());
  });

  // Review n1: repository ném lỗi bất ngờ thì về TripSubmitFailed, không kẹt ở đang gửi.
  test('repository ném lỗi: TripSubmitFailed(ServerFailure), không kẹt ở đang gửi', () async {
    final c = ProviderContainer(
      retry: (_, _) => null,
      overrides: [tripCreateRepositoryProvider.overrideWithValue(_ThrowingRepo())],
    );
    addTearDown(c.dispose);
    c.listen(tripSubmitControllerProvider, (_, _) {});

    await c.read(tripSubmitControllerProvider.notifier).submit(_draft());

    expect((c.read(tripSubmitControllerProvider) as TripSubmitFailed).failure, isA<ServerFailure>());
  });
}
