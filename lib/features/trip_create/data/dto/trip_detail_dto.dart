import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/shared/trip_list/data/dto/staging_trip_dto.dart';
import '../../../../core/shared/trip_members/domain/trip_access.dart';
import '../../domain/trip_detail.dart';
import '../../domain/trip_input.dart';

part 'trip_detail_dto.freezed.dart';
part 'trip_detail_dto.g.dart';

// DTO của `Trip` (trip-api v0.2 §3.4), chỉ field app dùng; field khác bị bỏ qua (rule 04).

@freezed
abstract class TripDetailPlanningDto with _$TripDetailPlanningDto {
  const factory TripDetailPlanningDto({
    required String jobId,
    required String jobStatus,
    required bool optionsPending,
  }) = _TripDetailPlanningDto;
  factory TripDetailPlanningDto.fromJson(Map<String, dynamic> json) => _$TripDetailPlanningDtoFromJson(json);
}

@freezed
abstract class TripDetailDto with _$TripDetailDto {
  const factory TripDetailDto({
    required String id,
    required int version,
    required List<StagingTripStopDto> destinations,
    required String startDate,
    required String endDate,
    required int budgetVnd,
    String? departureTime,
    String? returnTime,
    int? travelerCount,
    List<String>? interests,
    String? preferredTransport,
    String? intercityTransport,
    required bool hasItinerary,
    required bool itineraryMismatch,
    TripDetailPlanningDto? planning,
    String? myRole,
  }) = _TripDetailDto;
  factory TripDetailDto.fromJson(Map<String, dynamic> json) => _$TripDetailDtoFromJson(json);
}

extension TripDetailDtoMapper on TripDetailDto {
  /// Ném `FormatException` khi ngày sai định dạng. Giá trị enum lạ, giờ sai định dạng thì bỏ, không lỗi (FR-T026-1).
  TripDetail toDomain() {
    final stops = [...destinations]..sort((a, b) => a.order.compareTo(b.order));
    return TripDetail(
      id: id,
      version: version,
      destinations: [
        for (final s in stops) TripStop(destinationId: s.destinationId, name: s.name, order: s.order),
      ],
      startDate: DateTime.parse(startDate),
      endDate: DateTime.parse(endDate),
      budgetVnd: budgetVnd,
      goTime: _minutes(departureTime),
      backTime: _minutes(returnTime),
      travelerCount: travelerCount,
      interests: [
        for (final code in interests ?? const <String>[])
          if (interestCodes.contains(code)) code,
      ],
      preferredTransport: _known(preferredTransport, const [...nearTransportCodes, ...farTransportCodes]),
      intercityTransport: _known(intercityTransport, farTransportCodes),
      hasItinerary: hasItinerary,
      itineraryMismatch: itineraryMismatch,
      planning: switch (planning) {
        null => null,
        final p => TripPlanning(jobId: p.jobId, jobStatus: p.jobStatus, optionsPending: p.optionsPending),
      },
      myRole: tripRoleOf(myRole),
    );
  }
}

final _hhmm = RegExp(r'^([01]\d|2[0-3]):([0-5]\d)$');

/// `HH:mm` → số phút từ 0 giờ; sai định dạng thì `null`.
int? _minutes(String? time) {
  final m = time == null ? null : _hhmm.firstMatch(time);
  return m == null ? null : int.parse(m[1]!) * 60 + int.parse(m[2]!);
}

String? _known(String? code, List<String> table) => table.contains(code) ? code : null;
