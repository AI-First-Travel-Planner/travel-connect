/// Trạng thái lượt lên lịch (`PlanJob.status`, itinerary-api v0.11 §3.1). Giá trị lạ thành [unknown].
enum PlanJobStatus {
  queued,
  running,
  succeeded,
  failed,
  cancelled,
  unknown;

  static PlanJobStatus parse(String? raw) => switch (raw) {
    'queued' => queued,
    'running' => running,
    'succeeded' => succeeded,
    'failed' => failed,
    'cancelled' => cancelled,
    _ => unknown,
  };
}

/// Giai đoạn đang chạy. App không hiện theo giai đoạn (design: bốn câu cố định), chỉ giữ để TASK sau dùng.
enum PlanJobStage {
  analyzingRequest,
  loadingPlaceData,
  generatingCandidates,
  validatingAndCosting,
  unknown;

  static PlanJobStage parse(String raw) => switch (raw) {
    'analyzing_request' => analyzingRequest,
    'loading_place_data' => loadingPlaceData,
    'generating_candidates' => generatingCandidates,
    'validating_and_costing' => validatingAndCosting,
    _ => unknown,
  };
}

enum PlanJobKind {
  initial,
  regenerate,
  unknown;

  static PlanJobKind parse(String? raw) => switch (raw) {
    'initial' => initial,
    'regenerate' => regenerate,
    _ => unknown,
  };
}

enum PlanCancelReason {
  tripChanged,
  unknown;

  static PlanCancelReason parse(String raw) => switch (raw) {
    'trip_changed' => tripChanged,
    _ => unknown,
  };
}

/// Lý do thất bại của lượt (`PlanJob.failure`). Mã lạ vẫn giữ nguyên, câu hiện là của máy chủ.
class PlanJobFailure {
  const PlanJobFailure({required this.code, this.messageVi, this.messageEn});

  final String code;
  final String? messageVi;
  final String? messageEn;

  /// Câu hiện cho người dùng: `messageVi`, thiếu thì `messageEn`; cả hai trống thì `null` để màn hiện câu chung.
  String? get displayMessage {
    if (messageVi != null && messageVi!.isNotEmpty) return messageVi;
    if (messageEn != null && messageEn!.isNotEmpty) return messageEn;
    return null;
  }
}

/// Một lượt lên lịch trên máy chủ (`PlanJob`, §3.1).
class PlanJob {
  const PlanJob({
    required this.id,
    required this.tripId,
    required this.kind,
    required this.status,
    this.stage,
    this.optionCount,
    this.failure,
    this.cancelReason,
  });

  final String id;
  final String tripId;
  final PlanJobKind kind;
  final PlanJobStatus status;
  final PlanJobStage? stage;

  /// 1 đến 3 khi `succeeded`; `null` thì màn hiện câu không số (TASK-021 §11 A4).
  final int? optionCount;
  final PlanJobFailure? failure;
  final PlanCancelReason? cancelReason;

  /// `unknown` không tính là cuối: coi như đang chạy, hỏi tiếp tới hết giờ phía app.
  bool get isTerminal =>
      status == PlanJobStatus.succeeded || status == PlanJobStatus.failed || status == PlanJobStatus.cancelled;
}
