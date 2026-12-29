import '../../../result/result.dart';

/// Trạng thái quyền thông báo hệ điều hành trả về.
enum PushAuthorization { authorized, provisional, denied, notDetermined }

/// `PushPermission` của notification-api §3.5.
enum PushPermission { granted, denied, unknown }

bool isPushAllowed(PushAuthorization? authorization) =>
    authorization == PushAuthorization.authorized || authorization == PushAuthorization.provisional;

/// Android chỉ trả được phép hoặc bị từ chối, máy chưa hỏi cũng ra bị từ chối: [asked] phân biệt hai trường hợp.
PushPermission pushPermissionFor(PushAuthorization authorization, {required bool asked}) => switch (authorization) {
  PushAuthorization.authorized || PushAuthorization.provisional => PushPermission.granted,
  PushAuthorization.denied when asked => PushPermission.denied,
  _ => PushPermission.unknown,
};

/// Token FCM và quyền thông báo của máy. Mọi hàm trả `null` khi không dùng được, không ném lỗi.
abstract interface class PushClient {
  Future<String?> token();
  Future<void> deleteToken();
  Stream<String> get tokenRefresh;
  Future<PushAuthorization?> authorization();

  /// Mở hộp xin quyền của hệ điều hành (nếu còn mở được) rồi trả câu trả lời.
  Future<PushAuthorization?> requestPermission();
}

/// Chưa gắn FCM (test): không có token, không có quyền.
class UnavailablePushClient implements PushClient {
  const UnavailablePushClient();

  @override
  Future<String?> token() async => null;

  @override
  Future<void> deleteToken() async {}

  @override
  Stream<String> get tokenRefresh => const Stream.empty();

  @override
  Future<PushAuthorization?> authorization() async => null;

  @override
  Future<PushAuthorization?> requestPermission() async => null;
}

/// notification-api §2.5.
abstract interface class PushDeviceRepository {
  Future<Result<void>> register(
    String deviceId, {
    required String fcmToken,
    required PushPermission permission,
    required String appVersion,
  });

  Future<Result<void>> unregister(String deviceId);
}
