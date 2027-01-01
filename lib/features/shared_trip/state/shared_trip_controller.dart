import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/uuid_v7.dart';
import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../../../core/shared/community/domain/community_models.dart';
import '../../../core/shared/community/state/community_interactions.dart';
import '../../../core/shared/community/state/community_providers.dart';

/// Hôm nay, không kèm giờ. Test gắn ngày cố định để không phụ thuộc ngày chạy.
final sharedTripTodayProvider = Provider.autoDispose<DateTime>((ref) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day);
});

final sharedTripProvider = FutureProvider.autoDispose.family<SharedTripDetail, String>(
  (ref, sharedTripId) async {
    final result = await ref.watch(sharedTripRepositoryProvider).fetchSharedTrip(sharedTripId);
    return switch (result) { Ok(:final value) => value, Err(:final failure) => throw failure };
  },
  // Màn có nút Thử lại, không tự thử ngầm.
  retry: (_, _) => null,
);

/// Chuyến không còn mở được: đã gỡ, đổi link, về Riêng tư hoặc hai người chặn nhau.
bool isSharedTripGone(Object? error) =>
    error is ApiFailure && error.code == 'COMMUNITY_SHARED_TRIP_NOT_FOUND';

/// Một lần mở link chia sẻ. So theo đối tượng: mỗi màn một lượt gọi riêng, không dùng lại kết quả của phiên trước.
class SharedTripLink {
  SharedTripLink(this.token, {required this.recheckSession});

  /// Mang quyền xem chuyến: không ghi nhật ký (NFR-02).
  final String token;

  /// Khung app đọc lại tài khoản; trả lỗi của lượt đọc, `null` là đọc được. Màn này đã đóng, hoặc đóng theo phiên, thì
  /// không trả lời.
  final Future<Failure?> Function() recheckSession;

  /// Đã ra chuyến, hoặc biết chắc link hỏng: hết phiên thì không mở lại sau khi đăng nhập (§6 mục 4).
  bool settled = false;
}

/// Đổi link thành mã chuyến (TASK-195).
final sharedTripLinkProvider = FutureProvider.autoDispose.family<String, SharedTripLink>(
  (ref, link) async {
    // `read`, không `watch`: phiên đóng làm cổng dữ liệu dựng lại, nghe theo thì gọi lại máy chủ khi đã hết phiên.
    final result = await ref.read(sharedTripRepositoryProvider).resolveLink(link.token);
    switch (result) {
      case Ok(:final value):
        link.settled = true;
        return value;
      case Err(:final failure):
        link.settled = isSharedTripGone(failure);
        final sessionLost =
            failure is UnauthenticatedFailure || failure is ApiFailure && failure.code == 'ACCOUNT_NOT_REGISTERED';
        if (!sessionLost) throw failure;
        final read = await link.recheckSession();
        throw read is OfflineFailure ? read : failure;
    }
  },
  // Màn có nút Thử lại, không tự thử ngầm.
  retry: (_, _) => null,
);

/// Lời kể đã dịch và đang xem bản nào.
typedef TripTranslation = ({String? text, bool shown});

final tripTranslationProvider = NotifierProvider.autoDispose
    .family<TripTranslationController, TripTranslation, String>(TripTranslationController.new);

class TripTranslationController extends Notifier<TripTranslation> {
  TripTranslationController(this.sharedTripId);

  final String sharedTripId;
  bool _busy = false;

  @override
  TripTranslation build() => (text: null, shown: false);

  /// Đổi giữa bản dịch và bản gốc; chỉ gọi dịch lần đầu.
  Future<Failure?> toggle() async {
    if (state.shown || state.text != null) {
      state = (text: state.text, shown: !state.shown);
      return null;
    }
    if (_busy) return null;
    _busy = true;
    final result = await ref.read(communityInteractionsProvider.notifier).translate(sharedTripId);
    _busy = false;
    if (!ref.mounted) return null;
    switch (result) {
      case Ok(:final value):
        state = (text: value, shown: true);
        return null;
      case Err(:final failure):
        return failure;
    }
  }
}

/// Gửi lại cùng nội dung thì giữ khoá, đổi nội dung thì khoá mới (rule 04).
class _RequestKey {
  Object? _payload;
  String? _key;

  String of(Object payload) {
    if (payload != _payload) {
      _payload = payload;
      _key = null;
    }
    return _key ??= generateUuidV7();
  }
}

/// Chép nguyên lịch; trạng thái là đang gửi.
final copyTripControllerProvider =
    NotifierProvider.autoDispose.family<CopyTripController, bool, String>(CopyTripController.new);

class CopyTripController extends Notifier<bool> {
  CopyTripController(this.sharedTripId);

  final String sharedTripId;
  final _key = _RequestKey();

  @override
  bool build() => false;

  /// Trả mã chuyến và `isNew` (`false` là đã chép từ trước, R-08.5); `null` là bỏ qua vì lượt trước chưa xong.
  Future<Result<({String tripId, bool isNew})>?> submit({
    required String startDate,
    required int budgetVnd,
    int? travelerCount,
  }) async {
    if (state) return null;
    state = true;
    final result = await ref.read(sharedTripRepositoryProvider).copyTrip(
          sharedTripId,
          startDate: startDate,
          budgetVnd: budgetVnd,
          travelerCount: travelerCount,
          idempotencyKey: _key.of((startDate, budgetVnd, travelerCount)),
        );
    if (!ref.mounted) return null;
    state = false;
    switch (result) {
      case Ok(:final value):
        // Tải lại để có `copiedTripId` và số lượt dùng mới.
        ref.invalidate(sharedTripProvider(sharedTripId));
        return Ok(value);
      case Err(:final failure):
        return Err(failure);
    }
  }
}

/// Lựa chọn ở màn Nhờ AI chỉnh. Contract chưa chốt giá trị gửi đi nên tạm gửi tên của enum.
enum AdjustCompanions { solo, couple, friends, family }

enum AdjustWish { relaxed, cheaper, food, lessTravel }

/// Điền sẵn theo số người của chuyến gốc.
AdjustCompanions companionsFor(int? travelerCount) => switch (travelerCount) {
      1 => AdjustCompanions.solo,
      2 => AdjustCompanions.couple,
      _ => AdjustCompanions.friends,
    };

const adjustMinDays = 1;
const adjustMaxDays = 14;

final adjustTripControllerProvider =
    NotifierProvider.autoDispose.family<AdjustTripController, bool, String>(AdjustTripController.new);

class AdjustTripController extends Notifier<bool> {
  AdjustTripController(this.sharedTripId);

  final String sharedTripId;
  final _key = _RequestKey();

  @override
  bool build() => false;

  /// `null` là bỏ qua vì lượt trước chưa xong.
  Future<Result<String>?> submit({
    required int dayCount,
    required AdjustCompanions companions,
    int? budgetVnd,
    required Set<AdjustWish> wishes,
    required String note,
  }) async {
    if (state) return null;
    state = true;
    final picked = [for (final w in AdjustWish.values) if (wishes.contains(w)) w.name];
    final text = note.trim().isEmpty ? null : note.trim();
    final result = await ref.read(sharedTripRepositoryProvider).requestAdjustment(
          sharedTripId,
          dayCount: dayCount,
          companions: companions.name,
          budgetVnd: budgetVnd,
          wishes: picked,
          note: text,
          idempotencyKey: _key.of((dayCount, companions, budgetVnd, picked.join(','), text)),
        );
    if (!ref.mounted) return null;
    state = false;
    return result;
  }
}
