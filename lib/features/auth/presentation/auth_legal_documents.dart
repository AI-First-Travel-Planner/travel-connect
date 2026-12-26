import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/l10n/l10n_context.dart';
import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../domain/auth_repository.dart';

/// Mở tài liệu pháp lý do backend trả về, giữ người dùng ở màn đang mở khi quay lại.
class AuthLegalDocuments {
  static const _channel = MethodChannel('vn.travelconnect.app/legal');

  bool _opening = false;

  Future<void> open({
    required AuthRepository repository,
    required ScaffoldMessengerState messenger,
    required bool terms,
    required bool Function() isAuthVisible,
    ValueChanged<bool>? onBusy,
  }) async {
    if (_opening || !isAuthVisible()) return;
    _opening = true;
    onBusy?.call(true);
    try {
      final legal = await repository.fetchLegal();
      if (!messenger.mounted || !isAuthVisible()) return;
      final l10n = messenger.context.l10n;

      void showLoadFailure({bool offline = false}) {
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              offline ? l10n.stateOfflineMessage : l10n.stateErrorMessage,
            ),
            action: SnackBarAction(
              label: l10n.stateRetry,
              onPressed: () => open(
                repository: repository,
                messenger: messenger,
                terms: terms,
                isAuthVisible: isAuthVisible,
                onBusy: onBusy,
              ),
            ),
          ),
        );
      }

      switch (legal) {
        case Err(:final failure):
          showLoadFailure(offline: failure is OfflineFailure);
        case Ok(value: final info):
          final uri = Uri.tryParse(
            terms ? info.termsUrl : info.privacyPolicyUrl,
          );
          if (uri == null ||
              uri.scheme != 'https' ||
              uri.host.isEmpty ||
              uri.userInfo.isNotEmpty) {
            showLoadFailure();
            return;
          }
          final url = uri.toString();
          if (await _openInBrowser(url) ||
              !messenger.mounted ||
              !isAuthVisible()) {
            return;
          }
          messenger.showSnackBar(
            SnackBar(
              content: Text(l10n.authLegalOpenFailed),
              action: SnackBarAction(
                label: l10n.authCopyLegalLink,
                onPressed: () => Clipboard.setData(ClipboardData(text: url)),
              ),
            ),
          );
      }
    } finally {
      _opening = false;
      onBusy?.call(false);
    }
  }

  Future<bool> _openInBrowser(String url) async {
    try {
      return await _channel.invokeMethod<bool>('open', url) ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }
}
