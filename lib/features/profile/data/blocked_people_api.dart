import '../../../core/network/api_client.dart';
import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import 'dto/blocked_person_dto.dart';

/// Đường dẫn chặn của community-api, gom một chỗ.
abstract final class BlockedPeoplePaths {
  static const _base = '/api/app/v1/community';
  static const mine = '$_base/me/blocks';
  static String person(String accountId) => '$_base/blocks/${Uri.encodeComponent(accountId)}';
}

/// Client HTTP typed cho `community-api.md` v0.1.3 §2.3. Chỉ tầng `data` được gọi lớp này (rule 03 luật 2).
class BlockedPeopleApi {
  const BlockedPeopleApi(this._client);

  final ApiClient _client;

  /// `pagination.total` nằm ngoài `data` nên đọc cả envelope.
  Future<Result<({List<BlockedPersonDto> items, int total})>> list({required int limit, required int offset}) async {
    final result = await _client.getEnvelope(BlockedPeoplePaths.mine, query: {'limit': limit, 'offset': offset});
    switch (result) {
      case Err(:final failure):
        return Err(failure);
      case Ok(value: final body):
        try {
          return Ok((
            items: [
              for (final row in body['data'] as List) BlockedPersonDto.fromJson(row as Map<String, dynamic>),
            ],
            total: (body['pagination'] as Map<String, dynamic>)['total'] as int,
          ));
        } catch (_) {
          // Sai hình dạng contract: lỗi máy chủ, không lộ chi tiết (NFR-02).
          return const Err(ServerFailure());
        }
    }
  }

  // PUT, DELETE tự idempotent nên không gửi `Idempotency-Key`.
  Future<Result<void>> block(String accountId) =>
      _client.put<void>(BlockedPeoplePaths.person(accountId), parse: (_) {});

  Future<Result<void>> unblock(String accountId) =>
      _client.delete<void>(BlockedPeoplePaths.person(accountId), parse: (_) {});
}
