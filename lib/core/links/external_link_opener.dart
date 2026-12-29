import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

/// Chỉ mở trang `https` có tên máy chủ và không kèm tài khoản trong địa chỉ (TASK-138 §6.2).
/// Cùng luật với `openLegalDocument` ở `MainActivity.kt`.
bool isOpenableLink(Uri uri) => uri.scheme == 'https' && uri.host.isNotEmpty && uri.userInfo.isEmpty;

/// Mở một trang bằng trình duyệt hoặc app ngoài. Không ghi nhật ký địa chỉ (NFR-02).
abstract interface class ExternalLinkOpener {
  /// `false` khi liên kết không hợp lệ hoặc máy không mở được.
  Future<bool> open(Uri uri);
}

/// Nơi duy nhất dùng `url_launcher` (rule 03 luật 4).
class UrlLauncherLinkOpener implements ExternalLinkOpener {
  const UrlLauncherLinkOpener({this.launch = launchUrl});

  final Future<bool> Function(Uri uri, {LaunchMode mode}) launch;

  @override
  Future<bool> open(Uri uri) async {
    if (!isOpenableLink(uri)) return false;
    try {
      return await launch(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }
}

final externalLinkOpenerProvider = Provider<ExternalLinkOpener>((_) => const UrlLauncherLinkOpener());
