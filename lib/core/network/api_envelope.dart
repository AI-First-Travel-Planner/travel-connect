import 'package:freezed_annotation/freezed_annotation.dart';

part 'api_envelope.freezed.dart';
part 'api_envelope.g.dart';

// Envelope lỗi theo api-contracts/README.md §1.1, §1.3 và account.md §3.6.
// Chỉ khai field có trong contract; field lạ bị json_serializable bỏ qua (rule 04).

/// `{ "success": false, "error": {...} }`
@freezed
abstract class ApiErrorEnvelopeDto with _$ApiErrorEnvelopeDto {
  const factory ApiErrorEnvelopeDto({
    required bool success,
    required ApiErrorDto error,
  }) = _ApiErrorEnvelopeDto;

  factory ApiErrorEnvelopeDto.fromJson(Map<String, dynamic> json) => _$ApiErrorEnvelopeDtoFromJson(json);
}

@freezed
abstract class ApiErrorDto with _$ApiErrorDto {
  const factory ApiErrorDto({
    required String code,

    /// Contract bảo luôn có, nhưng app vẫn chịu `null` (BR-02).
    String? messageVi,
    String? messageEn,
    ErrorDetailsDto? details,
  }) = _ApiErrorDto;

  factory ApiErrorDto.fromJson(Map<String, dynamic> json) => _$ApiErrorDtoFromJson(json);
}

@freezed
abstract class ErrorDetailsDto with _$ErrorDetailsDto {
  const factory ErrorDetailsDto({
    String? correlationId,

    /// Lý do phụ cho một số mã lỗi (vd `ACCOUNT_PASSWORD_RESET_NOT_AVAILABLE`: `not_found` | `google_only` | `email_unverified`).
    String? reason,

    /// Mảng có thể vắng.
    List<FieldErrorDto>? fieldErrors,
  }) = _ErrorDetailsDto;

  factory ErrorDetailsDto.fromJson(Map<String, dynamic> json) => _$ErrorDetailsDtoFromJson(json);
}

@freezed
abstract class FieldErrorDto with _$FieldErrorDto {
  const factory FieldErrorDto({
    /// Đường dẫn JSON của request, vd `email`, `interests[2]`.
    required String field,
    required String code,
    required String messageVi,
  }) = _FieldErrorDto;

  factory FieldErrorDto.fromJson(Map<String, dynamic> json) => _$FieldErrorDtoFromJson(json);
}
