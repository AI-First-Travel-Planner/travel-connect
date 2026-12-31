import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/shared/community/data/dto/community_dto.dart';

part 'place_review_dto.freezed.dart';
part 'place_review_dto.g.dart';

// DTO của `community-api.md` v0.2 §3.10, §3.11. Chỉ khai field app dùng, field khác bị bỏ qua (rule 04).
// Không sinh `toString` vì lời đánh giá và tên người viết không được vào nhật ký (NFR-02).

/// `Review` §3.10.
@Freezed(toStringOverride: false)
abstract class PlaceReviewDto with _$PlaceReviewDto {
  const factory PlaceReviewDto({
    required String id,
    required ProfileSummaryDto author,
    required int stars,
    String? content,
    @Default(false) bool isMine,
    required DateTime createdAt,
  }) = _PlaceReviewDto;
  factory PlaceReviewDto.fromJson(Map<String, dynamic> json) => _$PlaceReviewDtoFromJson(json);
}

/// `ReviewSummary` §3.11.
@Freezed(toStringOverride: false)
abstract class PlaceReviewSummaryDto with _$PlaceReviewSummaryDto {
  const factory PlaceReviewSummaryDto({required int count, double? averageStars, PlaceReviewDto? myReview}) =
      _PlaceReviewSummaryDto;
  factory PlaceReviewSummaryDto.fromJson(Map<String, dynamic> json) => _$PlaceReviewSummaryDtoFromJson(json);
}
