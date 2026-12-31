import '../../../network/uuid_v7.dart';
import '../../../result/failure.dart';
import '../../../result/result.dart';

/// Khoá chống gửi trùng: gửi lại cùng nội dung thì giữ khoá, xong rồi hoặc đổi nội dung thì khoá mới (rule 04).
class RequestKeys {
  final _keys = <Object, String>{};

  String of(Object payload) => _keys[payload] ??= generateUuidV7();

  void done(Object payload) => _keys.remove(payload);
}

/// Máy chủ đã trả lời xong cho khoá này: thành công, hoặc lỗi nghiệp vụ. Mất mạng, lỗi máy chủ và `COMMON_*` (quá tải,
/// đang xử lý) thì chưa biết, gửi lại phải giữ khoá.
bool isFinalAnswer(Result<Object?> result) => switch (result) {
      Ok() => true,
      Err(failure: ApiFailure(:final code)) => !code.startsWith('COMMON_'),
      Err() => false,
    };
