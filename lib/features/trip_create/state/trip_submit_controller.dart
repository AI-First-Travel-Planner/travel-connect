import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/models.dart';
import '../../../core/network/uuid_v7.dart';
import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../../../core/shared/destinations/state/destination_catalog_provider.dart';
import '../domain/trip_create_repository.dart';
import '../domain/trip_draft_mapper.dart';
import '../domain/trip_input.dart';

/// Provider nền: mặc định ném lỗi để quên override là biết ngay. Gắn ở `data_overrides.dart`.
final tripCreateRepositoryProvider = Provider<TripCreateRepository>(
  (ref) => throw UnimplementedError('tripCreateRepositoryProvider chưa được override'),
);

/// Trạng thái gửi chuyến mới ở RD-31 (FR-T025-3).
sealed class TripSubmitState {
  const TripSubmitState();
}

final class TripSubmitIdle extends TripSubmitState {
  const TripSubmitIdle();
}

final class TripSubmitting extends TripSubmitState {
  const TripSubmitting();
}

final class TripSubmitFailed extends TripSubmitState {
  const TripSubmitFailed(this.failure);

  final Failure failure;
}

/// Có nơi không có trong danh mục máy chủ: không gửi request.
final class TripSubmitUnsupported extends TripSubmitState {
  const TripSubmitUnsupported(this.names);

  final List<String> names;
}

final class TripSubmitCreated extends TripSubmitState {
  const TripSubmitCreated(this.trip);

  final CreatedTrip trip;
}

/// `autoDispose`: rời màn là bỏ key và trạng thái (đổi tài khoản không mang key sang).
final tripSubmitControllerProvider = NotifierProvider.autoDispose<TripSubmitController, TripSubmitState>(
  TripSubmitController.new,
);

/// Gửi `POST /trip/trips` cho chuyến mới.
///
/// `Idempotency-Key` sinh ở lần gửi đầu và giữ cho "Thử lại" khi `TripInput` không đổi, kể cả khi lần trước quá giờ
/// mà máy chủ thực ra đã tạo. Người dùng sửa form thì lần gửi sau dùng key mới (rule 04, R-04).
class TripSubmitController extends Notifier<TripSubmitState> {
  String? _key;
  TripInput? _keyFor;

  @override
  TripSubmitState build() => const TripSubmitIdle();

  /// Đang gửi thì bỏ qua lần chạm thêm.
  Future<void> submit(TripDraft draft) async {
    if (state is TripSubmitting) return;
    state = const TripSubmitting();

    final List<Destination> catalog;
    if (draft.destinations.every((d) => d.id != null)) {
      catalog = const [];
    } else {
      // Nơi từ câu kể chưa có `id`: cần danh mục để gán. Lỗi thì xử lý như POST lỗi và lần sau tải lại.
      // Danh mục là `autoDispose`: giữ một subscription trong lúc chờ, không thì nó bị huỷ giữa chừng.
      final keepAlive = ref.listen(destinationCatalogProvider, (_, _) {});
      try {
        catalog = await ref.read(destinationCatalogProvider.future);
      } catch (error) {
        if (!ref.mounted) return;
        ref.invalidate(destinationCatalogProvider);
        state = TripSubmitFailed(error is Failure ? error : const ServerFailure());
        return;
      } finally {
        keepAlive.close();
      }
      if (!ref.mounted) return;
    }

    final Result<CreatedTrip> result;
    try {
      final TripInput input;
      switch (tripInputFromDraft(draft, catalog)) {
        case TripInputUnsupported(:final names):
          state = TripSubmitUnsupported(names);
          return;
        case TripInputReady(input: final ready):
          input = ready;
      }

      if (_key == null || _keyFor != input) {
        _key = generateUuidV7();
        _keyFor = input;
      }
      result = await ref.read(tripCreateRepositoryProvider).create(input, idempotencyKey: _key!);
    } catch (_) {
      // Lỗi bất ngờ (mapper, repository): không để trạng thái kẹt ở "đang gửi", không ném xuyên lớp (rule 04).
      if (ref.mounted) state = const TripSubmitFailed(ServerFailure());
      return;
    }
    if (!ref.mounted) return;
    switch (result) {
      case Ok(:final value):
        _key = null;
        _keyFor = null;
        state = TripSubmitCreated(value);
      case Err(:final failure):
        state = TripSubmitFailed(failure);
    }
  }
}
