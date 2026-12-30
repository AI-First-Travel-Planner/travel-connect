import '../../../core/result/result.dart';
import 'my_profile.dart';

/// Hồ sơ của mình trên RD-36 (`community-api.md` v0.2 §2.1). Lỗi trả về dạng `Failure`, không throw (rule 04).
abstract interface class ProfileRepository {
  /// `GET /community/me/profile`.
  Future<Result<MyProfile>> fetchMine();

  /// `PUT /community/me/profile`; trả hồ sơ máy chủ đã lưu.
  Future<Result<MyProfile>> saveMine(ProfileEdit edit);

  /// `GET /community/usernames/{username}/availability`; tên đang là của mình ⇒ `true`.
  Future<Result<bool>> isUsernameAvailable(String username);

  /// `PUT /community/me/profile/avatar`; [mediaId] là ảnh của mình, `kind = avatar`, đã `ready` (TASK-169).
  Future<Result<MyProfile>> setAvatar(String mediaId);

  /// `DELETE /community/me/profile/avatar`: về hình mặc định. Đang không có ảnh vẫn thành công.
  Future<Result<MyProfile>> removeAvatar();
}
