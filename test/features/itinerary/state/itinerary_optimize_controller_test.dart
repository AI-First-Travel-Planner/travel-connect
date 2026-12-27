// TASK-123 · TC-06, TC-07: `ItineraryOptimizeController` xem trước, áp dụng, kiểm ngày, xung đột, thử lại; Hoàn tác
// đi qua `itineraryEditorProvider` của TASK-120 (`itinerary-api.md` v0.13 §2.10, §2.8).

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/itinerary/data/itinerary_mapper.dart';
import 'package:travel_connect/features/itinerary/data/itinerary_repository_provider.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary_optimization.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary_save.dart';
import 'package:travel_connect/features/itinerary/state/activity_detail_controller.dart';
import 'package:travel_connect/features/itinerary/state/itinerary_optimize_controller.dart';
import 'package:travel_connect/features/itinerary/state/saved_itinerary_controller.dart';

import '../../../support/fake_server_itinerary.dart';
import '../../../support/optimization_fixture.dart';

const _trip = optimizeTripId;

/// Máy chủ tối ưu giả: ghi `version` mỗi lần gọi; câu trả lời xếp sẵn, hết thì trả kết quả mẫu theo `version` gửi.
class _Optimizer implements ItineraryOptimizeRepository {
  final versions = <int>[];
  final replies = <Result<ItineraryOptimization> Function(int version)>[];

  @override
  Future<Result<ItineraryOptimization>> preview(String tripId, int version) async {
    versions.add(version);
    if (replies.isNotEmpty) return replies.removeAt(0)(version);
    return Ok(sampleOptimization(baseVersion: version));
  }
}

class _Env {
  _Env(this.container, this.server, this.optimizer);

  final ProviderContainer container;
  final FakeServerItinerary server;
  final _Optimizer optimizer;

  /// Giờ hiện tại; mặc định 10:00 ngày 30/11/2026 giờ Việt Nam.
  DateTime now = DateTime.utc(2026, 11, 30, 3);

  ItineraryOptimizeController get controller => container.read(itineraryOptimizeProvider(_trip).notifier);

  OptimizeState get state => container.read(itineraryOptimizeProvider(_trip));

  SavedItineraryController get saved => container.read(savedItineraryProvider(_trip).notifier);

  Itinerary get held => container.read(savedItineraryProvider(_trip)).requireValue;
}

/// Mở RD-63 (lịch v5 đã đọc) và RD-65, chưa xem trước.
Future<_Env> _open() async {
  final server = FakeServerItinerary(optimizeItinerary());
  final optimizer = _Optimizer();
  late final _Env env;
  final container = ProviderContainer(
    retry: (_, _) => null,
    overrides: [
      itineraryRepositoryProvider.overrideWithValue(server),
      itinerarySaveRepositoryProvider.overrideWithValue(server),
      itineraryOptimizeRepositoryProvider.overrideWithValue(optimizer),
      itineraryClockProvider.overrideWithValue(() => env.now),
    ],
  );
  env = _Env(container, server, optimizer);
  addTearDown(container.dispose);
  container.listen(savedItineraryProvider(_trip), (_, _) {});
  container.listen(itineraryOptimizeProvider(_trip), (_, _) {});
  await container.read(savedItineraryProvider(_trip).future);
  return env;
}

/// Mở và xem trước xong với lịch v5.
Future<_Env> _previewed() async {
  final env = await _open();
  await env.controller.preview();
  expect(env.state.result, isNotNull);
  return env;
}

ItinerarySaveDraft _undoBody() => ItinerarySaveDraft.restoreOf(optimizeItinerary()).undoOnto(optimizeItinerary(version: 6));

void main() {
  group('TC-06 · áp dụng (FR-T123-5, §6 luật 8, 9)', () {
    test('(a) áp dụng thành công: một saveActivities, đã áp dụng mang ngày đầu được áp dụng và undoToken', () async {
      final env = await _previewed();

      final notice = await env.controller.apply();

      expect(env.server.puts, hasLength(1));
      expect(env.server.puts.single.version, 5);
      final done = (notice! as OptimizeDone).applied;
      expect(done.firstAppliedDate, DateTime(2026, 12, 2));
      expect(done.undoToken, isNotNull);
      expect(env.held.find('a2003')!.activity.startTime, 615);
    });

    test('(b) áp dụng khi đã qua nửa đêm giờ Việt Nam: không saveActivities, xem trước lần hai, báo tính lại', () async {
      final env = await _previewed();
      env.now = DateTime.utc(2026, 11, 30, 17, 1);

      final notice = await env.controller.apply();

      expect(env.server.puts, isEmpty);
      expect(env.optimizer.versions, [5, 5]);
      expect((notice! as OptimizeMessage).text, L10n.optimizeRecomputed);
      expect(env.state.result, isNotNull);
    });

    test('(c) PUT áp dụng 409: đọc lại, xem trước lần hai trên lịch mới, báo messageVi', () async {
      final env = await _previewed();
      env.server.editElsewhere();
      final loads = env.server.loads;

      final notice = await env.controller.apply();

      expect(env.server.loads, loads + 1);
      expect(env.optimizer.versions, [5, 6]);
      expect((notice! as OptimizeMessage).text, versionConflictMessage);
      expect(env.state.result!.baseVersion, 6);
    });

    test('(d) mất mạng, "Thử lại" gặp 409, đọc lại thấy giờ mới v6: coi là đã áp dụng, có undoToken', () async {
      final env = await _previewed();
      env.server.lateFailures.add(const OfflineFailure());

      final first = await env.controller.apply();
      expect(first, isA<OptimizeRetry>());

      final notice = await env.controller.apply();

      expect(env.server.puts, hasLength(2));
      expect(env.server.puts.last.version, 5);
      final done = (notice! as OptimizeDone).applied;
      expect(done.undoToken, isNotNull);
      expect(env.held.version, 6);
    });

    test('(e) như (d) nhưng lần đầu chưa vào, máy khác sửa: đi nhánh xung đột', () async {
      final env = await _previewed();
      env.server.failures.add(const OfflineFailure());

      expect(await env.controller.apply(), isA<OptimizeRetry>());
      env.server.editElsewhere();
      final notice = await env.controller.apply();

      expect((notice! as OptimizeMessage).text, versionConflictMessage);
      expect(env.optimizer.versions, [5, 6]);
    });

    test('(f) đang có lần lưu khác: apply trả null, không đổi state, gọi lại được', () async {
      final env = await _previewed();
      env.server.gate = Completer<void>();
      final other = env.saved.save(ItinerarySaveDraft.from(env.held).retime('a3001', 600, 660));
      final before = env.state;

      expect(await env.controller.apply(), isNull);
      expect(identical(env.state, before), isTrue);
      expect(env.state.applying, isFalse);

      env.server.gate!.complete();
      await other;
      env.server.gate = null;
      expect(await env.controller.apply(), isNotNull);
    });

    test('(g) như (d) nhưng lịch đọc lại có version 7: coi là đã áp dụng, undoToken null', () async {
      final env = await _previewed();
      env.server.lateFailures.add(const OfflineFailure());

      expect(await env.controller.apply(), isA<OptimizeRetry>());
      env.server.editElsewhere();
      final notice = await env.controller.apply();

      final done = (notice! as OptimizeDone).applied;
      expect(done.firstAppliedDate, DateTime(2026, 12, 2));
      expect(done.undoToken, isNull);
      expect(env.container.read(itineraryEditorProvider(_trip)), isNull);
    });

    test('(h) mất mạng, qua nửa đêm mới chạm "Thử lại": không gửi lại, xem trước lần hai với version 5', () async {
      final env = await _previewed();
      env.server.failures.add(const OfflineFailure());

      expect(await env.controller.apply(), isA<OptimizeRetry>());
      env.now = DateTime.utc(2026, 11, 30, 17, 1);
      final notice = await env.controller.apply();

      expect(env.server.puts, hasLength(1));
      expect(env.optimizer.versions, [5, 5]);
      expect((notice! as OptimizeMessage).text, L10n.optimizeRecomputed);
    });

    test('(h) tiếp: xem trước lần hai gặp 409 thì đi §6 luật 8', () async {
      final env = await _previewed();
      env.server.failures.add(const OfflineFailure());
      expect(await env.controller.apply(), isA<OptimizeRetry>());
      env.now = DateTime.utc(2026, 11, 30, 17, 1);
      env.server.editElsewhere();
      env.optimizer.replies.add((_) => const Err(versionConflict));

      final notice = await env.controller.apply();

      expect(env.optimizer.versions, [5, 5, 6]);
      expect((notice! as OptimizeMessage).text, versionConflictMessage);
    });

    test('(i) POST xem trước 409, reload() lỗi mạng: đúng một preview, state lỗi có Thử lại', () async {
      final env = await _open();
      env.optimizer.replies.add((_) => const Err(versionConflict));
      env.server.loadReplies.add(() => const Err(OfflineFailure()));

      final notice = await env.controller.preview();

      expect(env.optimizer.versions, [5]);
      expect(env.state.failure, isNotNull);
      expect(env.state.result, isNull);
      expect((notice! as OptimizeMessage).text, versionConflictMessage);
    });

    test('(j) POST xem trước 409, reload() trả v6: đúng hai preview, lần hai gửi version 6', () async {
      final env = await _open();
      env.server.editElsewhere();
      env.optimizer.replies.add((_) => const Err(versionConflict));

      await env.controller.preview();

      expect(env.optimizer.versions, [5, 6]);
      expect(env.state.result!.baseVersion, 6);
    });

    test('xem trước lỗi 5xx hoặc mất mạng: state lỗi, preview() lần nữa gọi lại POST', () async {
      final env = await _open();
      env.optimizer.replies.add((_) => const Err(OfflineFailure()));

      await env.controller.preview();
      expect(env.state.failure, isA<OfflineFailure>());

      await env.controller.preview();
      expect(env.optimizer.versions, [5, 5]);
      expect(env.state.result, isNotNull);
    });

    test('xem trước 404 ITINERARY_NOT_FOUND: báo đóng RD-65 bằng câu máy chủ', () async {
      final env = await _open();
      env.optimizer.replies.add(
        (_) => const Err(ApiFailure(code: 'ITINERARY_NOT_FOUND', messageVi: 'Chuyến đi chưa có lịch trình.')),
      );

      final notice = await env.controller.preview();

      expect((notice! as OptimizeGone).text, 'Chuyến đi chưa có lịch trình.');
    });

    test('tắt ngày 2: khoá áp dụng; bật lại thì mở', () async {
      final env = await _previewed();

      env.controller.toggle(2);
      expect(env.state.comparison!.canApply, isFalse);
      expect(env.state.off, {2});

      env.controller.toggle(2);
      expect(env.state.comparison!.canApply, isTrue);
    });
  });

  group('TC-07 · Hoàn tác (FR-T123-6) qua itineraryEditorProvider', () {
    Future<(_Env, String)> applied() async {
      final env = await _previewed();
      final done = ((await env.controller.apply())! as OptimizeDone).applied;
      return (env, done.undoToken!);
    }

    test('(a) trong 5 giây: một saveActivities mang thân của TC-04', () async {
      final (env, token) = await applied();

      final result = await undoOptimization(env.container, _trip, token);

      expect(result, isA<Ok<ItineraryEdit>>());
      expect(env.server.puts, hasLength(2));
      expect(env.server.puts.last.toJson(), _undoBody().toJson());
      expect(env.held.find('a2003')!.activity.startTime, 820);
    });

    test('(b) sau 5 giây: không gửi gì', () async {
      final (env, token) = await applied();
      env.container.read(itineraryEditorProvider(_trip).notifier).now =
          () => DateTime.now().add(const Duration(seconds: 6));

      expect(await undoOptimization(env.container, _trip, token), isNull);
      expect(env.server.puts, hasLength(1));
    });

    test('(c) gọi lần hai: không gửi gì', () async {
      final (env, token) = await applied();

      await undoOptimization(env.container, _trip, token);
      expect(await undoOptimization(env.container, _trip, token), isNull);
      expect(env.server.puts, hasLength(2));
    });

    test('(d) PUT hoàn tác 409: đọc lại ngay, không gửi lần hai', () async {
      final (env, token) = await applied();
      env.server.editElsewhere();
      final loads = env.server.loads;

      final result = await undoOptimization(env.container, _trip, token);

      expect((result! as Err).failure, versionConflict);
      expect(env.server.loads, loads + 1);
      expect(env.server.puts, hasLength(2));
      expect(env.held.version, 7);
    });

    test('(e) hoàn tác mất mạng: báo lỗi, có đọc lại, không có Thử lại', () async {
      final (env, token) = await applied();
      env.server.failures.add(const OfflineFailure());
      final loads = env.server.loads;

      final result = await undoOptimization(env.container, _trip, token);
      await Future<void>.delayed(Duration.zero);

      expect((result! as Err).failure, isA<OfflineFailure>());
      expect(env.server.loads, loads + 1);
      expect(await undoOptimization(env.container, _trip, token), isNull);
    });
  });

  group('Review TASK-123 · công tắc và lịch đã đổi', () {
    test('(A2) đổi công tắc rồi bật lại sau lần áp dụng chưa rõ đã vào: 409 thấy bản nháp cũ, coi là đã áp dụng (§6 luật 9)', () async {
      final env = await _previewed();
      env.server.lateFailures.add(const OfflineFailure());
      expect(await env.controller.apply(), isA<OptimizeRetry>());

      env.controller
        ..toggle(2)
        ..toggle(2);
      final notice = await env.controller.apply();

      expect(env.server.puts, hasLength(2));
      expect((notice! as OptimizeDone).applied.undoToken, isNotNull);
      expect(env.optimizer.versions, [5]);
    });

    test('(B1) lịch đang giữ đã mới hơn kết quả xem trước: không gửi PUT, xem trước lại trên lịch mới', () async {
      final env = await _previewed();
      env.server.editElsewhere();
      await env.saved.reload();

      final notice = await env.controller.apply();

      expect(env.server.puts, isEmpty);
      expect(env.optimizer.versions, [5, 6]);
      expect((notice! as OptimizeMessage).text, L10n.itineraryChangedElsewhere);
      expect(env.state.result!.baseVersion, 6);
    });
  });
}
