// TASK-180 · TC-T180-5, 6: bộ nhớ ảnh điểm đến theo phiên và cách tra ảnh.

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/destinations/domain/destination_catalog_repository.dart';
import 'package:travel_connect/core/shared/destinations/state/destination_photos_provider.dart';

const _daLat = Destination(id: 'id-dl', name: 'Đà Lạt', province: '');
const _hue = Destination(id: 'id-hue', name: 'Huế', province: '');

class _Repo implements DestinationCatalogRepository {
  _Repo(this.handler);
  final FutureOr<Result<List<Destination>>> Function(int call) handler;
  int calls = 0;

  @override
  Future<Result<List<Destination>>> fetchAll() async => handler(++calls);
}

ProviderContainer _container(_Repo repo) {
  final container = ProviderContainer(overrides: [destinationPhotosRepositoryProvider.overrideWithValue(repo)]);
  addTearDown(container.dispose);
  return container;
}

/// Nghe provider như một màn đang mở, chờ xong rồi đóng màn.
Future<AsyncValue<List<Destination>>> _visit(ProviderContainer container) async {
  final sub = container.listen(destinationPhotosProvider, (_, _) {});
  await pumpEventQueue();
  final value = sub.read();
  sub.close();
  await pumpEventQueue();
  return value;
}

void main() {
  test('TC-T180-5 · AC-T180-7 · đọc được rồi thì mở lại màn không gọi máy chủ nữa', () async {
    final repo = _Repo((_) => const Ok([_daLat]));
    final container = _container(repo);

    expect((await _visit(container)).value, [_daLat]);
    expect((await _visit(container)).value, [_daLat]);

    expect(repo.calls, 1);
  });

  test('TC-T180-5 (b) · AC-T180-7 · lượt trước lỗi thì mở lại màn gọi lại một lần', () async {
    final repo = _Repo((call) => call == 1 ? const Err(OfflineFailure()) : const Ok([_daLat]));
    final container = _container(repo);

    final first = await _visit(container);
    expect(first.error, isA<OfflineFailure>());
    expect(repo.calls, 1, reason: 'không tự gọi lại');

    expect((await _visit(container)).value, [_daLat]);
    expect(repo.calls, 2);
  });

  test('đóng màn khi đang tải: kết quả vẫn được giữ, không gọi lần hai', () async {
    final gate = Completer<Result<List<Destination>>>();
    final repo = _Repo((_) => gate.future);
    final container = _container(repo);

    await _visit(container);
    gate.complete(const Ok([_daLat]));
    await pumpEventQueue();

    expect((await _visit(container)).value, [_daLat]);
    expect(repo.calls, 1);
  });

  group('dropFailedDestinationPhotos', () {
    test('chưa ai đọc thì không gọi máy chủ', () async {
      final repo = _Repo((_) => const Ok([_daLat]));
      final container = _container(repo);

      dropFailedDestinationPhotos(container);
      await pumpEventQueue();

      expect(repo.calls, 0);
    });

    test('đang tải hoặc đã có ảnh thì để nguyên; đang lỗi và còn màn lắng nghe thì gọi lại', () async {
      var gate = Completer<Result<List<Destination>>>();
      final repo = _Repo((_) => gate.future);
      final container = _container(repo);
      container.listen(destinationPhotosProvider, (_, _) {});
      await pumpEventQueue();

      dropFailedDestinationPhotos(container);
      await pumpEventQueue();
      expect(repo.calls, 1, reason: 'đang tải');

      gate.complete(const Err(OfflineFailure()));
      await pumpEventQueue();
      gate = Completer()..complete(const Ok([_daLat]));
      dropFailedDestinationPhotos(container);
      await pumpEventQueue();
      expect(repo.calls, 2, reason: 'lượt trước lỗi');
      expect(container.read(destinationPhotosProvider).value, [_daLat]);

      dropFailedDestinationPhotos(container);
      await pumpEventQueue();
      expect(repo.calls, 2, reason: 'đã có ảnh');
    });
  });

  test('TC-T180-6 · tra theo id; không có id thì theo tên trùng khớp; id lạ thì không mượn theo tên', () {
    const all = [_hue, _daLat];

    expect(destinationWithPhotos(all, id: 'id-dl', name: 'tên khác'), same(_daLat));
    expect(destinationWithPhotos(all, name: 'Đà Lạt'), same(_daLat));
    expect(destinationWithPhotos(all, id: 'id-la', name: 'Đà Lạt'), isNull);
    expect(destinationWithPhotos(all, name: 'Đà lạt'), isNull);
  });
}
