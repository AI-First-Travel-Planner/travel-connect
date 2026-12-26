import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Văn bản pháp lý do máy chủ giữ địa chỉ (`GET /api/app/v1/account/legal`, account-api §2.1).
enum LegalDocument { privacyPolicy, terms }

/// Lấy địa chỉ rồi mở trang trong app. Lỗi thì tự báo ở [messenger] kèm "Thử lại" hoặc "Sao chép đường dẫn".
/// [isVisible] trả `false` thì không mở, không báo. [onBusy] báo lúc bắt đầu và kết thúc, kể cả khi bấm "Thử lại".
typedef OpenLegalDocument = Future<void> Function(
  LegalDocument document, {
  required ScaffoldMessengerState messenger,
  required bool Function() isVisible,
  required ValueChanged<bool> onBusy,
});

/// RD-39, RD-47 mở văn bản qua đây để feature `profile` không import feature `auth`.
/// `lib/core/di/data_overrides.dart` gắn `AuthLegalDocuments`; test gắn bản giả.
final legalDocumentsProvider = Provider<OpenLegalDocument>(
  (ref) => throw UnimplementedError('legalDocumentsProvider chưa được override'),
);

/// Lối mở văn bản của một màn: mỗi lúc một văn bản, rời màn thì bỏ lượt đang chờ (TASK-103 FR-T103-2).
mixin LegalDocumentLinks<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  LegalDocument? _busy;
  int _turn = 0;
  bool _mayHaveNotice = false;

  /// Văn bản đang lấy địa chỉ; `null` khi không chờ gì.
  LegalDocument? get openingLegal => _busy;

  void openLegal(LegalDocument document) {
    if (_busy != null) return;
    final turn = ++_turn;
    ref.read(legalDocumentsProvider)(
      document,
      messenger: ScaffoldMessenger.of(context)..hideCurrentSnackBar(),
      // Rời màn thì `leaveLegal` đổi lượt. Tấm trượt, hộp thoại che màn không tính là rời: vẫn mở hoặc báo lỗi.
      isVisible: () => mounted && turn == _turn,
      onBusy: (busy) {
        if (!mounted || turn != _turn) return;
        // Câu lỗi, nếu có, vừa hiện hoặc đang xếp hàng khi lượt này kết thúc.
        _mayHaveNotice = true;
        setState(() => _busy = busy ? document : null);
      },
    );
  }

  /// Gọi khi đóng màn hoặc mở màn khác: lượt đang chờ không mở nữa, câu báo có "Thử lại" không đi theo sang màn khác.
  void leaveLegal() {
    _turn++;
    if (_busy != null) setState(() => _busy = null);
    if (!_mayHaveNotice) return;
    _mayHaveNotice = false;
    ScaffoldMessenger.of(context).clearSnackBars();
  }

  /// Màn vừa thay câu báo bằng câu của việc khác: rời màn không đóng câu đó.
  void legalNoticeReplaced() => _mayHaveNotice = false;
}
