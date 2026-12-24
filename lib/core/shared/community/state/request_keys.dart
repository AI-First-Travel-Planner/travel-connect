import '../../../network/uuid_v7.dart';

/// Khoá chống gửi trùng: gửi lại cùng nội dung thì giữ khoá, xong rồi hoặc đổi nội dung thì khoá mới (rule 04).
class RequestKeys {
  final _keys = <Object, String>{};

  String of(Object payload) => _keys[payload] ??= generateUuidV7();

  void done(Object payload) => _keys.remove(payload);
}
