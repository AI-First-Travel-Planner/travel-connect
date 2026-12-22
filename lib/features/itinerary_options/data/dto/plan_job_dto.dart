import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/plan_job.dart';

part 'plan_job_dto.freezed.dart';
part 'plan_job_dto.g.dart';

// DTO của `itinerary-api.md` v0.11 §3.1. Chỉ khai field có trong contract; field lạ bị bỏ qua (rule 04).
// `status`, `stage`, `kind`, `cancelReason` giữ chuỗi để giá trị lạ thành `unknown`, không làm hỏng cả lượt.

@freezed
abstract class PlanJobFailureDto with _$PlanJobFailureDto {
  const factory PlanJobFailureDto({required String code, String? messageVi, String? messageEn}) = _PlanJobFailureDto;
  factory PlanJobFailureDto.fromJson(Map<String, dynamic> json) => _$PlanJobFailureDtoFromJson(json);
}

@freezed
abstract class PlanJobDto with _$PlanJobDto {
  const factory PlanJobDto({
    required String id,
    required String tripId,
    required String kind,
    required String status,
    String? stage,
    int? optionCount,
    PlanJobFailureDto? failure,
    String? cancelReason,
  }) = _PlanJobDto;
  factory PlanJobDto.fromJson(Map<String, dynamic> json) => _$PlanJobDtoFromJson(json);
}

extension PlanJobDtoMapper on PlanJobDto {
  PlanJob toDomain() => PlanJob(
    id: id,
    tripId: tripId,
    kind: PlanJobKind.parse(kind),
    status: PlanJobStatus.parse(status),
    stage: stage == null ? null : PlanJobStage.parse(stage!),
    optionCount: optionCount,
    failure: failure == null
        ? null
        : PlanJobFailure(code: failure!.code, messageVi: failure!.messageVi, messageEn: failure!.messageEn),
    cancelReason: cancelReason == null ? null : PlanCancelReason.parse(cancelReason!),
  );
}
