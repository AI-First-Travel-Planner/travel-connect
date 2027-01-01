import '../../../core/links/external_link_opener.dart' show isOpenableLink;
import '../../../core/result/result.dart';
import '../domain/tour.dart';
import '../domain/tour_repository.dart';
import 'dto/tour_dto.dart';
import 'tour_api.dart';

/// Tour qua `travel-backend` (tour-api v0.1, TASK-034).
class RemoteTourRepository implements TourRepository {
  RemoteTourRepository({required this._api});

  final TourApi _api;

  @override
  Future<Result<TourPage>> fetchTours(String destinationId, {String? q, int limit = 20, int offset = 0}) async =>
      switch (await _api.list(destinationId, q: q, limit: limit, offset: offset)) {
        Ok(:final value) => Ok(TourPage(items: [for (final dto in value.items) _summary(dto)], total: value.total)),
        Err(:final failure) => Err(failure),
      };

  @override
  Future<Result<Tour>> fetchTour(String tourId) async => switch (await _api.detail(tourId)) {
    Ok(:final value) => Ok(_tour(value)),
    Err(:final failure) => Err(failure),
  };
}

/// Trần số ảnh của một tour theo contract §3.2.
const _maxPhotos = 5;

TourSummary _summary(TourSummaryDto dto) => TourSummary(
  id: dto.id,
  destinationId: dto.destinationId,
  name: dto.name,
  providerName: _text(dto.providerName),
  cover: dto.coverImage,
  priceVnd: _price(dto.price),
  durationMinutes: _minutes(dto.duration),
  isSample: dto.isSample,
);

Tour _tour(TourDto dto) => Tour(
  id: dto.id,
  destinationId: dto.destinationId,
  name: dto.name,
  providerName: _text(dto.providerName),
  providerUrl: _link(dto.providerUrl),
  photos: dto.images.take(_maxPhotos).toList(),
  priceVnd: _price(dto.price),
  durationMinutes: _minutes(dto.duration),
  includes: [for (final item in dto.includes) ?_text(item)],
  excludes: [for (final item in dto.excludes) ?_text(item)],
  isSample: dto.isSample,
);

/// `status` lạ coi như chưa xác định, không đoán.
const _known = 'known';

int? _price(TourPriceDto price) => switch (price.amountVnd) {
  final amount? when price.status == _known && amount >= 0 => amount,
  _ => null,
};

int? _minutes(TourDurationDto duration) => switch (duration.minutes) {
  final minutes? when duration.status == _known && minutes > 0 => minutes,
  _ => null,
};

String? _text(String? value) {
  final text = value?.trim() ?? '';
  return text.isEmpty ? null : text;
}

Uri? _link(String? value) {
  final uri = value == null ? null : Uri.tryParse(value);
  return uri != null && isOpenableLink(uri) ? uri : null;
}
