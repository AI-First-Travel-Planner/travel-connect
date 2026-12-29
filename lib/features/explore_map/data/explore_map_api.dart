import '../../../core/map/map_types.dart';
import '../../../core/network/api_client.dart';
import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../domain/explore_map_repository.dart';
import '../domain/explore_place.dart';
import 'dto/explore_place_dto.dart';

/// Client HTTP typed cho `place-api.md` v0.6 §2.1. Chỉ tầng `data` được gọi lớp này (rule 03 luật 2).
class ExploreMapApi {
  const ExploreMapApi(this._client);

  final ApiClient _client;

  /// Mức tối đa của contract.
  static const pageSize = 50;

  static String placesPath(String destinationId) =>
      '/api/app/v1/place/destinations/${Uri.encodeComponent(destinationId)}/places';

  /// `pagination.total` nằm ngoài `data` nên đọc cả envelope.
  Future<Result<ExplorePlacePage>> places(String destinationId, ExplorePlaceKind kind, {required int offset}) async {
    final result = await _client.getEnvelope(
      placesPath(destinationId),
      query: {'type': kind.wire, 'limit': pageSize, 'offset': offset},
    );
    switch (result) {
      case Err(:final failure):
        return Err(failure);
      case Ok(value: final body):
        try {
          return Ok(ExplorePlacePage(
            items: [for (final row in body['data'] as List) ?_placeOrNull(row, kind)],
            total: (body['pagination'] as Map<String, dynamic>)['total'] as int,
          ));
        } catch (_) {
          // Sai hình dạng contract: lỗi máy chủ, không lộ chi tiết (NFR-02).
          return const Err(ServerFailure());
        }
    }
  }

  /// Mục sai hình dạng hoặc khác loại đã hỏi thì bỏ riêng mục đó.
  static ExplorePlace? _placeOrNull(Object? row, ExplorePlaceKind kind) {
    try {
      final json = row as Map<String, dynamic>;
      final dto = ExplorePlaceDto.fromJson(json);
      if (dto.type != kind.wire) return null;
      return ExplorePlace(
        id: dto.id,
        kind: kind,
        name: dto.name,
        address: _textOrNull(dto.address),
        category: dto.category,
        diningCategory: dto.diningCategory,
        position: switch (dto.coordinates) {
          final c? => MapLatLng(c.lat, c.lng),
          null => null,
        },
        rating: dto.rating,
        ratingCount: dto.ratingCount,
        photoUrl: _photoUrl(json['coverPhoto']),
      );
    } catch (_) {
      return null;
    }
  }

  /// §3.7, cùng luật với RD-06 (TASK-138 §6.1): `https`, có tác giả để ghi công, có kích thước. Trượt thì không có ảnh.
  static Uri? _photoUrl(Object? raw) {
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

  static String? _textOrNull(String? value) {
    final text = value?.trim();
    return text == null || text.isEmpty ? null : text;
  }
}
