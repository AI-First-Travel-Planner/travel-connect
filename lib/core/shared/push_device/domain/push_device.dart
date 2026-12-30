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

/// Một lần bấm thông báo đẩy. Chỉ mang mã thông báo: app không đọc chữ trong đẩy (ADR-E12 mục 7).
class PushOpen {
  const PushOpen({this.notificationId});

  final String? notificationId;
}

/// Một đẩy tới lúc app đang mở. [title] là câu cố định của máy chủ, chỉ để hiện lại nguyên văn; `null` khi đẩy không có
/// phần `notification`.
class PushArrival {
  const PushArrival({this.title, this.type, this.notificationId});

  final String? title;
  final String? type;
  final String? notificationId;
}

/// Token FCM và quyền thông báo của máy. Mọi hàm trả `null` khi không dùng được, không ném lỗi.
abstract interface class PushClient {
  Future<String?> token();
  Future<void> deleteToken();
  Stream<String> get tokenRefresh;
  Future<PushAuthorization?> authorization();

  /// Mở hộp xin quyền của hệ điều hành (nếu còn mở được) rồi trả câu trả lời.
  Future<PushAuthorization?> requestPermission();

  /// Đẩy tới lúc app đang mở; hệ điều hành không tự hiện (notification-api §3.6).
  Stream<PushArrival> get arrived;

  /// Lần bấm thông báo lúc app đang ở nền.
  Stream<PushOpen> get opened;

  /// Lần bấm đã mở app từ trạng thái tắt; đọc một lần lúc khởi động.
  Future<PushOpen?> initialOpen();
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

  @override
  Stream<PushArrival> get arrived => const Stream.empty();

  @override
  Stream<PushOpen> get opened => const Stream.empty();

  @override
  Future<PushOpen?> initialOpen() async => null;
}

/// Thông báo app tự hiện bằng thông báo của hệ điều hành (TASK-152). Các hàm có thể ném lỗi; nơi gọi bỏ qua.
abstract interface class LocalBannerClient {
  /// Tạo kênh thông báo và nhận lần bấm. Gọi trước [show].
  Future<void> prepare();

  /// Cùng [notificationId] thì thay dòng đang hiện, kể cả dòng FCM hiện lúc app ở nền.
  Future<void> show({required String title, String? notificationId});

  /// Lần bấm lúc app còn chạy.
  Stream<PushOpen> get opened;

  /// Lần bấm đã mở app từ trạng thái tắt; đọc một lần lúc khởi động.
  Future<PushOpen?> initialOpen();
}

/// Chưa gắn package (test): không hiện gì.
class UnavailableLocalBannerClient implements LocalBannerClient {
  const UnavailableLocalBannerClient();

  @override
  Future<void> prepare() async {}

  @override
  Future<void> show({required String title, String? notificationId}) async {}

  @override
  Stream<PushOpen> get opened => const Stream.empty();

  @override
  Future<PushOpen?> initialOpen() async => null;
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
