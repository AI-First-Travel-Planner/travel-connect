import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/shared/community/data/dto/community_dto.dart';

part 'trip_memory_dto.freezed.dart';
part 'trip_memory_dto.g.dart';

/// `TripMemory` của `community-api.md` v0.6 §3.17. `createdAt` app không dùng nên không khai.
@freezed
abstract class TripMemoryDto with _$TripMemoryDto {
  const factory TripMemoryDto({
    required String id,
    required String source,
    required DateTime visitedOn,
    required ProfileSummaryDto createdBy,
    MediaRefDto? photo,
    String? checkInId,
    String? placeName,
  }) = _TripMemoryDto;
  factory TripMemoryDto.fromJson(Map<String, dynamic> json) => _$TripMemoryDtoFromJson(json);
}
