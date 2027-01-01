import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/shared/assistant_proposal/domain/change_proposal.dart';
import '../../../../core/shared/assistant_proposal/domain/partial_trip.dart';
import '../../../../core/shared/assistant_proposal/domain/planned_trip.dart';
import '../../domain/assistant.dart';

part 'assistant_dto.freezed.dart';
part 'assistant_dto.g.dart';

// DTO của `assistant-api.md` v0.6 §2.1, §2.5, §3.1. Chỉ khai field app đọc; field lạ bị bỏ qua (rule 04).
// `quota`, `createdAt`, `completedAt` không khai (TASK-121 §5). `role` chỉ cần ở lịch sử nên để null được
// (TASK-208 §11 A10). `role`, `status`, `type` giữ chuỗi để giá trị lạ
// không làm hỏng cả câu trả lời. Thẻ nơi đi đọc phòng thủ: thiếu `place.id` hoặc `place.name` thì bỏ thẻ.
// `proposal` (§3.4, TASK-122) giữ dạng thô rồi mới đọc: đọc thiếu hay sai kiểu thì bỏ cả đề xuất, câu trả lời vẫn còn.
// `tripDraft` (§3.8, TASK-210) cũng vậy.
// `place.coverPhoto` (`place-api.md` §3.7, BUG-062) cũng giữ thô: ảnh sai thì chỉ mất ảnh, thẻ vẫn còn.

@freezed
abstract class AssistantReplyRefDto with _$AssistantReplyRefDto {
  const factory AssistantReplyRefDto({required String id}) = _AssistantReplyRefDto;
  factory AssistantReplyRefDto.fromJson(Map<String, dynamic> json) => _$AssistantReplyRefDtoFromJson(json);
}

@freezed
abstract class AssistantSendDto with _$AssistantSendDto {
  const factory AssistantSendDto({
    required String conversationId,
    required String userMessageId,
    required AssistantReplyRefDto reply,
  }) = _AssistantSendDto;
  factory AssistantSendDto.fromJson(Map<String, dynamic> json) => _$AssistantSendDtoFromJson(json);
}

@freezed
abstract class SuggestedPlaceDto with _$SuggestedPlaceDto {
  const factory SuggestedPlaceDto({
    String? id,
    String? name,
    String? type,

    /// Có URL ký, không ghi ra JSON.
    @JsonKey(includeToJson: false) Object? coverPhoto,
  }) = _SuggestedPlaceDto;
  factory SuggestedPlaceDto.fromJson(Map<String, dynamic> json) => _$SuggestedPlaceDtoFromJson(json);
}

@freezed
abstract class PlaceSuggestionDto with _$PlaceSuggestionDto {
  const factory PlaceSuggestionDto({SuggestedPlaceDto? place, String? destinationName, String? reason}) =
      _PlaceSuggestionDto;
  factory PlaceSuggestionDto.fromJson(Map<String, dynamic> json) => _$PlaceSuggestionDtoFromJson(json);
}

@freezed
abstract class AssistantMessageDto with _$AssistantMessageDto {
  const factory AssistantMessageDto({
    required String id,
    required String conversationId,
    String? role,
    required String status,
    String? unsupportedReason,
    String? text,
    @Default(<PlaceSuggestionDto>[]) List<PlaceSuggestionDto> placeSuggestions,
    Object? proposal,
    Object? tripDraft,
  }) = _AssistantMessageDto;
  factory AssistantMessageDto.fromJson(Map<String, dynamic> json) => _$AssistantMessageDtoFromJson(json);
}

@freezed
abstract class AssistantHistoryDto with _$AssistantHistoryDto {
  const factory AssistantHistoryDto({
    String? conversationId,
    String? greeting,
    required List<AssistantMessageDto> messages,
    @Default(false) bool hasMore,
  }) = _AssistantHistoryDto;
  factory AssistantHistoryDto.fromJson(Map<String, dynamic> json) => _$AssistantHistoryDtoFromJson(json);
}

@freezed
abstract class PlannedDestinationDto with _$PlannedDestinationDto {
  const factory PlannedDestinationDto({String? id, String? name}) = _PlannedDestinationDto;
  factory PlannedDestinationDto.fromJson(Map<String, dynamic> json) => _$PlannedDestinationDtoFromJson(json);
}

@freezed
abstract class TripDraftDto with _$TripDraftDto {
  const factory TripDraftDto({
    List<PlannedDestinationDto>? destinations,
    String? startDate,
    String? endDate,
    int? budgetVnd,
    String? departureTime,
    String? returnTime,
    int? travelerCount,
    List<String>? interests,
    String? preferredTransport,
    String? intercityTransport,
    bool? isReady,
  }) = _TripDraftDto;
  factory TripDraftDto.fromJson(Map<String, dynamic> json) => _$TripDraftDtoFromJson(json);
}

@freezed
abstract class ProposalPointDto with _$ProposalPointDto {
  const factory ProposalPointDto({
    String? date,
    String? startTime,
    String? endTime,
    String? placeId,
    String? placeName,
    String? meal,
  }) = _ProposalPointDto;
  factory ProposalPointDto.fromJson(Map<String, dynamic> json) => _$ProposalPointDtoFromJson(json);
}

@freezed
abstract class ProposalChangeDto with _$ProposalChangeDto {
  const factory ProposalChangeDto({
    String? kind,
    String? activityId,
    ProposalPointDto? before,
    ProposalPointDto? after,
    bool? openingHoursUnknown,
  }) = _ProposalChangeDto;
  factory ProposalChangeDto.fromJson(Map<String, dynamic> json) => _$ProposalChangeDtoFromJson(json);
}

@freezed
abstract class ProposalActivityDto with _$ProposalActivityDto {
  const factory ProposalActivityDto({String? id, String? placeId, String? startTime, String? endTime, bool? isPinned}) =
      _ProposalActivityDto;
  factory ProposalActivityDto.fromJson(Map<String, dynamic> json) => _$ProposalActivityDtoFromJson(json);
}

@freezed
abstract class ProposalMealDto with _$ProposalMealDto {
  const factory ProposalMealDto({String? meal, List<String>? selectedPlaceIds, List<String>? alternativePlaceIds}) =
      _ProposalMealDto;
  factory ProposalMealDto.fromJson(Map<String, dynamic> json) => _$ProposalMealDtoFromJson(json);
}

@freezed
abstract class ProposalDayDto with _$ProposalDayDto {
  const factory ProposalDayDto({String? date, List<ProposalActivityDto>? activities, List<ProposalMealDto>? meals}) =
      _ProposalDayDto;
  factory ProposalDayDto.fromJson(Map<String, dynamic> json) => _$ProposalDayDtoFromJson(json);
}

@freezed
abstract class ProposalLodgingDto with _$ProposalLodgingDto {
  const factory ProposalLodgingDto({String? destinationId, List<String>? placeIds}) = _ProposalLodgingDto;
  factory ProposalLodgingDto.fromJson(Map<String, dynamic> json) => _$ProposalLodgingDtoFromJson(json);
}

@freezed
abstract class ProposalCostDto with _$ProposalCostDto {
  const factory ProposalCostDto({int? beforeVnd, int? afterVnd, int? differenceVnd}) = _ProposalCostDto;
  factory ProposalCostDto.fromJson(Map<String, dynamic> json) => _$ProposalCostDtoFromJson(json);
}

@freezed
abstract class ChangeProposalDto with _$ChangeProposalDto {
  const factory ChangeProposalDto({
    int? baseVersion,
    String? expiresAt,
    bool? isExpired,
    List<ProposalChangeDto>? changes,
    List<ProposalDayDto>? days,
    List<ProposalLodgingDto>? lodgingOptions,
    ProposalCostDto? cost,
  }) = _ChangeProposalDto;
  factory ChangeProposalDto.fromJson(Map<String, dynamic> json) => _$ChangeProposalDtoFromJson(json);
}

extension AssistantSendDtoMapper on AssistantSendDto {
  AssistantSendReceipt toDomain() =>
      AssistantSendReceipt(conversationId: conversationId, userMessageId: userMessageId, replyId: reply.id);
}

extension AssistantMessageDtoMapper on AssistantMessageDto {
  AssistantReply toDomain() => AssistantReply(
    id: id,
    conversationId: conversationId,
    status: AssistantReplyStatus.parse(status),
    unsupportedReason: unsupportedReason,
    text: text,
    placeSuggestions: [
      for (final s in placeSuggestions)
        if (s.place case SuggestedPlaceDto(id: final id?, name: final name?) when id.isNotEmpty && name.isNotEmpty)
          AssistantPlaceSuggestion(
            placeId: id,
            name: name,
            type: SuggestedPlaceType.parse(s.place?.type),
            reason: s.reason ?? '',
            destinationName: s.destinationName,
            photoUrl: _photoUrl(s.place?.coverPhoto),
          ),
    ],
    proposal: _readProposal(proposal),
    isPlanningTrip: tripDraft != null,
    plannedTrip: _readObject(tripDraft, (json) => TripDraftDto.fromJson(json).toDomain()),
    partialTrip: _readObject(tripDraft, (json) => TripDraftDto.fromJson(json).toPartial()),
  );
}

/// Cùng luật ảnh với RD-06 (TASK-138 §6.1): `https`, có tác giả để ghi công, có kích thước. Trượt thì không có ảnh.
Uri? _photoUrl(Object? raw) {
  if (raw case {
    'url': final String url,
    'author': final String author,
    'width': final int width,
    'height': final int height,
  } when author.trim().isNotEmpty && width > 0 && height > 0) {
    final uri = Uri.tryParse(url);
    if (uri != null && uri.isScheme('https') && uri.host.isNotEmpty) return uri;
  }
  return null;
}

extension AssistantHistoryDtoMapper on AssistantHistoryDto {
  /// Tin có `role` lạ thì bỏ, nhưng `id` của nó vẫn tính vào mốc tải tiếp (TASK-208 §6 quy tắc 4, 8).
  AssistantHistory toDomain() => AssistantHistory(
    conversationId: conversationId,
    greeting: greeting ?? '',
    messages: [
      for (final m in messages)
        ...switch (m.role) {
          'user' => [AssistantQuestion(id: m.id, text: m.text ?? '')],
          'assistant' => [m.toDomain()],
          _ => const <AssistantMessage>[],
        },
    ],
    hasMore: hasMore,
    oldestId: messages.firstOrNull?.id,
  );
}

/// Đọc `proposal`; thiếu field bắt buộc, `kind` hay bữa lạ, giờ hay ngày sai dạng, sai kiểu ⇒ `null` (FR-T122-1):
/// không áp một đề xuất đọc thiếu.
ChangeProposal? _readProposal(Object? json) =>
    _readObject(json, (object) => ChangeProposalDto.fromJson(object).toDomain());

/// Đọc một object kèm theo câu trả lời; sai dạng thì chỉ bỏ object đó, câu trả lời vẫn đọc được.
T? _readObject<T>(Object? json, T? Function(Map<String, dynamic> object) read) {
  if (json is! Map<String, dynamic>) return null;
  try {
    return read(json);
  } on FormatException {
    return null;
  } on TypeError {
    // json_serializable ép kiểu bằng `as`: sai kiểu thì ném TypeError.
    return null;
  }
}

T _need<T>(T? value) => value ?? (throw const FormatException('thiếu field bắt buộc'));

final _clockPattern = RegExp(r'^([01]\d|2[0-3]):([0-5]\d)$');
final _datePattern = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

/// `HH:mm` → số phút trong ngày.
int _clock(String value) {
  final m = _clockPattern.firstMatch(value) ?? (throw FormatException('giờ sai dạng', value));
  return int.parse(m[1]!) * 60 + int.parse(m[2]!);
}

/// `YYYY-MM-DD` → ngày địa phương lúc 0 giờ.
DateTime _date(String value) {
  final m = _datePattern.firstMatch(value) ?? (throw FormatException('ngày sai dạng', value));
  return DateTime(int.parse(m[1]!), int.parse(m[2]!), int.parse(m[3]!));
}

ProposalMealKind _meal(String? value) =>
    ProposalMealKind.parse(value) ?? (throw FormatException('bữa lạ', value));

/// Như [_date], thêm ngày phải có thật: `DateTime` tự dồn 30/02 hay tháng 13 sang ngày khác.
DateTime _realDate(String value) {
  final date = _date(value);
  if (date.month != int.parse(value.substring(5, 7)) || date.day != int.parse(value.substring(8))) {
    throw FormatException('ngày không có thật', value);
  }
  return date;
}

extension on TripDraftDto {
  /// Phần đã có, chưa cần đủ. Sai dạng thì ném `FormatException`; giá trị không dùng được thì để trống riêng phần đó
  /// (TASK-211 §6 luật 3, 4).
  PartialTrip toPartial() {
    final places = [for (final d in destinations ?? const <PlannedDestinationDto>[]) (id: _need(d.id), name: _need(d.name))];
    if (places.any((p) => p.id.isEmpty || p.name.isEmpty)) throw const FormatException('nơi đến thiếu id hoặc tên');
    final start = startDate == null ? null : _realDate(startDate!);
    final end = endDate == null ? null : _realDate(endDate!);
    final hasDates = start != null && end != null && !end.isBefore(start);
    final (budget, people) = (budgetVnd ?? 0, travelerCount ?? 0);
    return PartialTrip(
      destinations: places,
      startDate: hasDates ? start : null,
      endDate: hasDates ? end : null,
      budgetVnd: budget > 0 ? budget : null,
      departureTime: departureTime == null ? null : _clock(departureTime!),
      returnTime: returnTime == null ? null : _clock(returnTime!),
      travelerCount: people >= 1 && people <= PartialTrip.maxTravelers ? people : null,
      interests: interests ?? const [],
      preferredTransport: preferredTransport,
      intercityTransport: intercityTransport,
    );
  }

  /// `null` khi chưa đủ; thiếu hay sai giá trị thì ném `FormatException` (TASK-210 §6 luật 1).
  PlannedTrip? toDomain() {
    if (!(isReady ?? false)) return null;
    final places = [for (final d in _need(destinations)) (id: _need(d.id), name: _need(d.name))];
    final (start, end, budget) = (_realDate(_need(startDate)), _realDate(_need(endDate)), _need(budgetVnd));
    if (places.isEmpty || places.any((p) => p.id.isEmpty || p.name.isEmpty) || end.isBefore(start) || budget <= 0) {
      throw const FormatException('thông tin chuyến không dùng được');
    }
    return PlannedTrip(
      destinations: places,
      startDate: start,
      endDate: end,
      budgetVnd: budget,
      departureTime: departureTime == null ? null : _clock(departureTime!),
      returnTime: returnTime == null ? null : _clock(returnTime!),
      travelerCount: travelerCount,
      interests: interests ?? const [],
      preferredTransport: preferredTransport,
      intercityTransport: intercityTransport,
    );
  }
}

extension on ChangeProposalDto {
  ChangeProposal toDomain() => ChangeProposal(
    baseVersion: _need(baseVersion),
    expiresAt: DateTime.parse(_need(expiresAt)).toUtc(),
    isExpired: isExpired ?? false,
    changes: [for (final c in _need(changes)) c.toDomain()],
    days: [for (final d in _need(days)) d.toDomain()],
    lodgingOptions: [
      for (final l in lodgingOptions ?? const <ProposalLodgingDto>[])
        ProposalLodging(destinationId: _need(l.destinationId), placeIds: _need(l.placeIds)),
    ],
    cost: ProposalCost(beforeVnd: cost?.beforeVnd, afterVnd: cost?.afterVnd, differenceVnd: cost?.differenceVnd),
  );
}

extension on ProposalChangeDto {
  ProposalChange toDomain() => ProposalChange(
    kind: ProposalChangeKind.parse(kind) ?? (throw FormatException('kind lạ', kind)),
    activityId: activityId,
    before: before?.toDomain(),
    after: after?.toDomain(),
    openingHoursUnknown: openingHoursUnknown ?? false,
  );
}

extension on ProposalPointDto {
  ProposalPoint toDomain() => ProposalPoint(
    date: date == null ? null : _date(date!),
    startTime: startTime == null ? null : _clock(startTime!),
    endTime: endTime == null ? null : _clock(endTime!),
    placeId: placeId,
    placeName: placeName,
    meal: meal == null ? null : _meal(meal),
  );
}

extension on ProposalDayDto {
  ProposalDay toDomain() => ProposalDay(
    date: _date(_need(date)),
    activities: [
      for (final a in _need(activities))
        ProposalActivity(
          id: a.id,
          placeId: _need(a.placeId),
          startTime: _clock(_need(a.startTime)),
          endTime: _clock(_need(a.endTime)),
          isPinned: a.isPinned,
        ),
    ],
    meals: meals == null
        ? null
        : [
            for (final m in meals!)
              ProposalMeal(
                meal: _meal(m.meal),
                selectedPlaceIds: m.selectedPlaceIds ?? const [],
                alternativePlaceIds: m.alternativePlaceIds ?? const [],
              ),
          ],
  );
}
