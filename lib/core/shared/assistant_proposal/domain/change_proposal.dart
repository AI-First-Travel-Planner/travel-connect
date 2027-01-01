import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../result/failure.dart';

// Đề xuất sửa lịch của La Cà (`assistant-api.md` v0.2 §3.4) và cổng áp dụng (TASK-122 FR-T122-1, FR-T122-3).
// Ở `core` để feature `assistant` hiện thẻ và feature `itinerary` áp dụng mà không import lẫn nhau (rule 03).
// Giờ là số phút trong ngày, ngày là ngày địa phương lúc 0 giờ, như lịch trình.

/// Loại một dòng thay đổi (§3.4 `Change.kind`).
enum ProposalChangeKind {
  changeTime,
  moveDay,
  replacePlace,
  add,
  remove,
  changeDining,
  changeLodging;

  /// Giá trị lạ trả `null`: người đọc bỏ cả đề xuất.
  static ProposalChangeKind? parse(String? value) => switch (value) {
    'change_time' => changeTime,
    'move_day' => moveDay,
    'replace_place' => replacePlace,
    'add' => add,
    'remove' => remove,
    'change_dining' => changeDining,
    'change_lodging' => changeLodging,
    _ => null,
  };

  /// Đổi quán hoặc chỗ ở: không chạm hoạt động có giờ.
  bool get touchesActivities => this != changeDining && this != changeLodging;
}

/// Bữa của quán (`itinerary-api.md` §2.8 `meals[].meal`). [name] là chuỗi gửi lên máy chủ.
enum ProposalMealKind {
  lunch,
  dinner,
  cafe;

  static ProposalMealKind? parse(String? value) => switch (value) {
    'lunch' => lunch,
    'dinner' => dinner,
    'cafe' => cafe,
    _ => null,
  };
}

/// Một phía của dòng thay đổi (`before` hoặc `after`). Trường nào máy chủ để `null` thì giữ `null`.
class ProposalPoint {
  const ProposalPoint({this.date, this.startTime, this.endTime, this.placeId, this.placeName, this.meal});

  final DateTime? date;
  final int? startTime;
  final int? endTime;
  final String? placeId;
  final String? placeName;
  final ProposalMealKind? meal;
}

class ProposalChange {
  const ProposalChange({
    required this.kind,
    this.activityId,
    this.before,
    this.after,
    this.openingHoursUnknown = false,
  });

  final ProposalChangeKind kind;
  final String? activityId;
  final ProposalPoint? before;
  final ProposalPoint? after;

  /// Chưa biết giờ mở cửa của nơi ở [after].
  final bool openingHoursUnknown;
}

/// Một hoạt động trong `days` của đề xuất, đúng shape body `PUT` để gửi lại nguyên văn.
class ProposalActivity {
  const ProposalActivity({
    required this.id,
    required this.placeId,
    required this.startTime,
    required this.endTime,
    this.isPinned,
  });

  /// `null` là hoạt động mới.
  final String? id;
  final String placeId;
  final int startTime;
  final int endTime;

  /// Vắng thì không gửi (máy chủ giữ giá trị cũ).
  final bool? isPinned;
}

class ProposalMeal {
  const ProposalMeal({required this.meal, this.selectedPlaceIds = const [], this.alternativePlaceIds = const []});

  final ProposalMealKind meal;
  final List<String> selectedPlaceIds;
  final List<String> alternativePlaceIds;
}

class ProposalDay {
  const ProposalDay({required this.date, required this.activities, this.meals});

  final DateTime date;
  final List<ProposalActivity> activities;

  /// Chỉ có ở ngày có đổi quán; `null` thì không gửi.
  final List<ProposalMeal>? meals;
}

class ProposalLodging {
  const ProposalLodging({required this.destinationId, required this.placeIds});

  final String destinationId;
  final List<String> placeIds;
}

/// Tiền cả chuyến trước và sau. [differenceVnd] `null` là "chưa xác định"; không tự tính từ hai số kia.
class ProposalCost {
  const ProposalCost({this.beforeVnd, this.afterVnd, this.differenceVnd});

  final int? beforeVnd;
  final int? afterVnd;
  final int? differenceVnd;
}

class ChangeProposal {
  const ChangeProposal({
    required this.baseVersion,
    required this.expiresAt,
    required this.isExpired,
    required this.changes,
    required this.days,
    this.lodgingOptions = const [],
    this.cost = const ProposalCost(),
  });

  /// `version` của lịch lúc đề xuất: gửi làm `version` khi áp dụng.
  final int baseVersion;

  /// Gửi làm `validUntil` khi áp dụng.
  final DateTime expiresAt;

  /// Chỉ để mờ "Đồng ý"; máy chủ quyết lúc lưu.
  final bool isExpired;
  final List<ProposalChange> changes;
  final List<ProposalDay> days;
  final List<ProposalLodging> lodgingOptions;
  final ProposalCost cost;

  /// Ngày nhỏ nhất có thay đổi: lấy `after.date`, không có thì `before.date`. Chỉ đổi chỗ ở thì `null`.
  DateTime? get firstChangedDate {
    DateTime? first;
    for (final change in changes) {
      final date = change.after?.date ?? change.before?.date;
      if (date != null && (first == null || date.isBefore(first))) first = date;
    }
    return first == null ? null : DateTime(first.year, first.month, first.day);
  }

  /// Có dòng nào chạm hoạt động có giờ không (TASK-122 §6 luật 8).
  bool get touchesActivities => changes.any((c) => c.kind.touchesActivities);
}

/// Dấu của một lần áp dụng thành công. Lớp con ở feature `itinerary` giữ bản trước để Hoàn tác (TASK-124 FR-T124-2).
abstract class AppliedProposalHandle {
  const AppliedProposalHandle();

  /// Hạn bấm "Hoàn tác"; `null` là không có Hoàn tác (không có bản trước, hoặc kết luận qua đối chiếu).
  DateTime? get undoUntil => null;
}

/// Thời gian cho Hoàn tác sau khi áp (`PRD.md:431`).
const proposalUndoWindow = Duration(seconds: 5);

/// Đồng hồ của Hoàn tác đề xuất, dùng chung cho feature `itinerary` và RD-28; test override (FR-T124-4).
final proposalClockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// Kết quả "Hoàn tác" (FR-T124-4).
sealed class ProposalUndoResult {
  const ProposalUndoResult();
}

/// Lịch đã về như trước khi áp.
final class ProposalUndone extends ProposalUndoResult {
  const ProposalUndone();
}

/// `409 ITINERARY_VERSION_CONFLICT`: lịch đã bị sửa sau khi áp; đã đọc lại.
final class ProposalUndoConflict extends ProposalUndoResult {
  const ProposalUndoConflict();
}

/// 4xx khác: máy chủ không nhận thân Hoàn tác. Handle đã kết thúc.
final class ProposalUndoRejected extends ProposalUndoResult {
  const ProposalUndoRejected(this.failure);

  final Failure failure;
}

/// Quá hạn, không có bản trước, hoặc handle đã kết thúc: không gửi gì.
final class ProposalUndoExpired extends ProposalUndoResult {
  const ProposalUndoExpired();
}

/// Lịch đang được lưu dở; chưa gửi gì, Hoàn tác lại được.
final class ProposalUndoBusy extends ProposalUndoResult {
  const ProposalUndoBusy();
}

/// Mất mạng, 5xx: chưa rõ kết quả, Hoàn tác lại được nếu còn hạn.
final class ProposalUndoFailed extends ProposalUndoResult {
  const ProposalUndoFailed(this.failure);

  final Failure failure;
}

/// Kết quả "Đồng ý" (FR-T122-3).
sealed class ProposalApplyResult {
  const ProposalApplyResult();
}

/// Đã lưu. [firstChangedDate] để "Xem lịch trình" về đúng ngày.
final class ProposalApplied extends ProposalApplyResult {
  const ProposalApplied(this.handle, this.firstChangedDate);

  final AppliedProposalHandle handle;
  final DateTime? firstChangedDate;
}

/// `409 ITINERARY_PROPOSAL_EXPIRED`.
final class ProposalExpired extends ProposalApplyResult {
  const ProposalExpired();
}

/// `409 ITINERARY_VERSION_CONFLICT`: lịch đã khác lúc đề xuất.
final class ProposalConflict extends ProposalApplyResult {
  const ProposalConflict();
}

/// Lịch đang được lưu dở bởi thao tác khác; chưa gửi gì.
final class ProposalBusy extends ProposalApplyResult {
  const ProposalBusy();
}

final class ProposalFailed extends ProposalApplyResult {
  const ProposalFailed(this.failure);

  final Failure failure;
}

/// Cổng áp đề xuất vào lịch của một chuyến. Phần thực hiện ở feature `itinerary`.
abstract interface class ProposalApplier {
  /// `version` của lịch đang có; `null` khi chưa đọc xong (TASK-208 §6 quy tắc 11).
  int? get currentVersion;

  Future<ProposalApplyResult> apply(ChangeProposal proposal);

  /// Gửi lại lịch trước lần áp của [handle] (TASK-124 FR-T124-4).
  Future<ProposalUndoResult> undo(AppliedProposalHandle handle);
}
