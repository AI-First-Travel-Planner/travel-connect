import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../../../core/shared/community/state/community_providers.dart';
import '../../../core/shared/community/state/request_keys.dart';
import '../../../core/shared/saved/domain/saved_models.dart';
import '../../../core/shared/saved/state/saved_controller.dart';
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

/// Gửi [item], lưu [place] trước nếu nơi đó chưa lưu. `null` là đã đổi phiên giữa chừng: dừng, không lưu và không gửi
/// dưới tên người đăng nhập sau. Dùng [container] vì tấm có thể đóng trong lúc chờ.
Future<Result<Set<String>>?> shareToPeople(
  ProviderContainer container,
  ShareItem item,
  Set<String> accountIds,
  String text, {
  SavedPlace? place,
}) async {
  final session = container.read(communitySessionProvider);
  bool changed() => !identical(container.read(communitySessionProvider), session);
  final share = container.read(chatShareProvider);

  if (place != null) {
    if (container.read(savedPlacesProvider).hasError) container.invalidate(savedPlacesProvider);
    try {
      await container.read(savedPlacesProvider.future);
      await _settled(container, place.id);
    } on Failure catch (failure) {
      return changed() ? null : Err(failure);
    }
    if (changed()) return null;
    if (container.read(savedPlacesProvider).value?.of(place.id) == null) {
      final failure = await container.read(savedPlacesProvider.notifier).save(place);
      if (changed()) return null;
      if (failure != null) return Err(failure);
    }
  }

  final result = await share.send(item, accountIds, text);
  if (changed()) return null;
  // Nơi đã bị bỏ lưu ở máy khác: đọc lại để nút đổi sang "Lưu và gửi".
  if (place != null && result is Err<Set<String>>) {
    if (result.failure case ApiFailure(code: 'CHAT_SHARE_NOT_ALLOWED')) container.invalidate(savedPlacesProvider);
  }
  return result;
}

/// Chờ lệnh lưu, bỏ lưu đang chạy của nơi này: danh sách đổi trước khi máy chủ trả lời.
Future<void> _settled(ProviderContainer container, String placeId) async {
  final done = Completer<void>();
  final sub = container.listen(savedPlacesProvider, (_, next) {
    final busy = !next.hasError && (next.value?.isBusy(placeId) ?? false);
    if (!busy && !done.isCompleted) done.complete();
  }, fireImmediately: true);
  await done.future;
  sub.close();
}
