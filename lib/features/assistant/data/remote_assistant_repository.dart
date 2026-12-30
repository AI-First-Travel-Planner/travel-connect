import '../../../core/result/result.dart';
import '../domain/assistant.dart';
import 'assistant_api.dart';
import 'dto/assistant_dto.dart';

/// La Cà trên `travel-backend`. Lỗi giữ nguyên `Failure` của `ApiClient`. Không log câu hỏi, câu trả lời (NFR-02).
class RemoteAssistantRepository implements AssistantRepository {
  const RemoteAssistantRepository({required this._api});

  final AssistantApi _api;

  @override
  Future<Result<AssistantSendReceipt>> send({
    String? conversationId,
    String? tripId,
    required String text,
    required String idempotencyKey,
  }) async {
    final result = await _api.sendMessage(
      conversationId: conversationId,
      // Từ câu thứ hai chỉ gửi `conversationId` (contract §2.1).
      tripId: conversationId == null ? tripId : null,
      text: text.trim(),
      idempotencyKey: idempotencyKey,
    );
    return switch (result) {
      Ok(:final value) => Ok(value.toDomain()),
      Err(:final failure) => Err(failure),
    };
  }

  @override
  Future<Result<AssistantReply>> fetchReply(String messageId) async => switch (await _api.getMessage(messageId)) {
    Ok(:final value) => Ok(value.toDomain()),
    Err(:final failure) => Err(failure),
  };

  @override
  Future<Result<AssistantHistory>> fetchHistory(String tripId, {String? before}) async =>
      switch (await _api.getTripMessages(tripId, before: before)) {
        Ok(:final value) => Ok(value.toDomain()),
        Err(:final failure) => Err(failure),
      };
}
