import 'package:freezed_annotation/freezed_annotation.dart';

part 'blocked_person_dto.freezed.dart';
part 'blocked_person_dto.g.dart';

/// `ProfileSummary` của `community-api.md` v0.1.3 §3.2, chỉ khai field RD-47e dùng.
@freezed
abstract class BlockedPersonDto with _$BlockedPersonDto {
  const factory BlockedPersonDto({required String accountId, String? displayName, String? username}) =
      _BlockedPersonDto;
  factory BlockedPersonDto.fromJson(Map<String, dynamic> json) => _$BlockedPersonDtoFromJson(json);
}
