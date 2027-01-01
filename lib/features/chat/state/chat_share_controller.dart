import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result/result.dart';
import '../../../core/shared/community/state/community_providers.dart';
import '../../../core/shared/community/state/request_keys.dart';
import '../domain/chat_repository.dart';
import 'chat_list_controller.dart';

/// Gửi một bài hoặc một nơi cho nhiều người. Sống cùng phiên, không theo tấm: đóng tấm rồi gửi lại đúng nội dung cũ sau
/// khi mất mạng thì vẫn cùng khoá, không thành hai tin.
final chatShareProvider = Provider<ChatShare>((ref) {
  ref.watch(communitySessionProvider);
  return ChatShare(ref.watch(chatRepositoryProvider)!);
});

class ChatShare {
  ChatShare(this._repository);

  final ChatRepository _repository;
  final _keys = RequestKeys();

  /// Trả về người đã nhận được trong [accountIds].
  Future<Result<Set<String>>> send(ShareItem item, Set<String> accountIds, String text) async {
    // Cùng khoá thì thân phải y hệt, nên không theo thứ tự chạm.
    final ids = [...accountIds]..sort();
    final note = text.trim();
    final payload = (item, ids.join(','), note);
    final result = await _repository.share(
      item,
      accountIds: ids,
      text: note.isEmpty ? null : note,
      idempotencyKey: _keys.of(payload),
    );
    if (isFinalAnswer(result)) _keys.done(payload);
    return result;
  }
}
