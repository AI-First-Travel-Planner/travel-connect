import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app.dart' show AppTripSource;
import '../../../app/app_state.dart';
import '../../../app/launch_store.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../../../core/widgets/app_widgets.dart';
import '../state/account_deletion.dart';
import '../state/account_trip_count.dart';

/// Xoá tài khoản (RD-74 a–d): nói rõ dữ liệu bị xoá, xác nhận hai bước, gọi
/// `DELETE /api/app/v1/account/me` (account-api §2.9), xoá xong đóng phiên về màn chào.
/// Lỗi hoặc mất mạng: đóng hộp thoại, giữ màn và phiên, cho thử lại (BUG-008).
/// Prototype: `spikes/design/man-74.js`.
class AccountDeleteScreen extends ConsumerStatefulWidget {
  const AccountDeleteScreen({super.key});

  @override
  ConsumerState<AccountDeleteScreen> createState() => _AccountDeleteScreenState();
}

class _AccountDeleteScreenState extends ConsumerState<AccountDeleteScreen> {
  /// Đang gửi lại từ nút Thử lại (lần đầu gửi trong hộp thoại).
  bool _retrying = false;
  Failure? _failure;

  /// Giữ nguyên trong một lần mở màn: đóng phiên thay `AppState` cũng không đếm lại.
  late final _tripCount = accountTripCountProvider(AppTripSource.of(AppScope.read(context)));

  /// Đang xoá thì app không tự đọc tài khoản hay báo hết phiên (TASK-015).
  Future<Result<DateTime?>> _delete() {
    final delete = ref.read(accountDeletionProvider);
    final guard = LaunchScope.maybeOf(context)?.guardSessionEnd;
    return guard == null ? delete() : guard(delete);
  }

  Future<void> _ask() async {
    final result = await showDialog<Result<DateTime?>>(
      context: context,
      builder: (_) => _ConfirmDialog(delete: _delete),
    );
    // `null`: người dùng bấm Huỷ hoặc đóng hộp thoại trước khi xác nhận, không có lời gọi nào.
    if (result == null || !mounted) return;
    _settle(result);
  }

  Future<void> _retry() async {
    setState(() => _retrying = true);
    final result = await _delete();
    if (!mounted) return;
    _settle(result);
  }

  void _settle(Result<DateTime?> result) {
    switch (result) {
      case Ok():
        _finish();
      case Err(:final failure):
        setState(() {
          _retrying = false;
          _failure = failure;
        });
    }
  }

  /// Đã xoá ở máy chủ (`200`, hoặc `401` vì danh tính đã xoá ở lần trước): repository đã đăng xuất danh tính;
  /// ở đây xoá dữ liệu trên máy, đóng phiên về màn chào và báo.
  void _finish() {
    setState(() {
      _retrying = false;
      _failure = null;
    });
    final messenger = ScaffoldMessenger.of(context);
    AppScope.of(context).wipe();
    LaunchScope.maybeOf(context)?.onSignOut?.call();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text(L10n.deleteDone)));
  }

  @override
  Widget build(BuildContext context) {
    final email = LaunchScope.maybeOf(context)?.store.email;
    final trips = ref.watch(_tripCount).value ?? 0;
    final failure = _failure;
    final screen = Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            AppHeader(title: L10n.deleteTitle, onBack: () => Navigator.of(context).maybePop()),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(bottom: AppSpace.s6),
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(AppSize.layoutGutter, 0, AppSize.layoutGutter, AppSpace.s2),
                    // Không có email thì bỏ đoạn "tài khoản {email}" (RD-74 "Dữ liệu hiển thị").
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: email == null ? L10n.deleteIntro.trim() : L10n.deleteIntro,
                            style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
                          ),
                          if (email != null)
                            TextSpan(
                              text: email,
                              style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w700),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const AppSection(title: L10n.deleteNow),
                  _Group(children: [
                    _DataRow(icon: Icons.person_outline, title: L10n.deleteAccountRow, sub: L10n.deleteAccountRowSub),
                    _DataRow(
                      icon: Icons.luggage_outlined,
                      title: trips > 0 ? L10n.deleteTripCount(trips) : L10n.deleteTripsRow,
                      // Câu "Người đi cùng cũng mất chuyến đó" ẩn tới khi contract có chuyến nhóm (FL-27).
                      sub: L10n.deleteTripsRowSub,
                    ),
                    _DataRow(icon: Icons.photo_camera_outlined, title: L10n.deletePostsRow, sub: L10n.deletePostsRowSub),
                  ]),
                  const AppSection(title: L10n.deleteCyclic),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSize.layoutGutter),
                    child: Text(
                      L10n.deleteCyclicBody,
                      style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                    ),
                  ),
                  Container(
                    margin: const EdgeInsets.fromLTRB(AppSize.layoutGutter, AppSpace.s4, AppSize.layoutGutter, 0),
                    padding: const EdgeInsets.all(AppSpace.s3),
                    decoration: BoxDecoration(
                      color: AppColors.warningContainer,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.warning_amber_rounded, size: 20, color: AppColors.onWarningContainer),
                        const SizedBox(width: AppSpace.s2),
                        Expanded(
                          child: Text(
                            L10n.deleteWarning,
                            style: AppTypography.bodySm.copyWith(color: AppColors.onWarningContainer),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (failure != null) _DeleteError(failure: failure, busy: _retrying, onRetry: _retry),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSize.layoutGutter, AppSpace.s2, AppSize.layoutGutter, AppSpace.s4),
              child: Column(
                children: [
                  AppButton(
                    label: L10n.settingsDeleteAccount,
                    variant: AppButtonVariant.destructive,
                    block: true,
                    onPressed: _retrying ? null : _ask,
                  ),
                  const SizedBox(height: AppSpace.s2),
                  AppButton(
                    label: L10n.deleteKeep,
                    variant: AppButtonVariant.text,
                    block: true,
                    onPressed: _retrying ? null : () => Navigator.of(context).maybePop(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    // Đang gửi lại thì ở yên đây: rời màn là mất kết quả xoá.
    return PopScope(
      canPop: !_retrying,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) LaunchScope.maybeOf(context)?.onDeletionLeft?.call();
      },
      child: screen,
    );
  }
}

/// Hộp thoại xác nhận lần hai (RD-74b). Bấm "Xoá vĩnh viễn" thì gửi xoá ngay trong hộp thoại và khoá nó
/// (RD-74c): hai nút tắt, chạm nền ngoài hay nút quay lại không đóng. Có kết quả thì đóng, trả kết quả về màn.
class _ConfirmDialog extends StatefulWidget {
  const _ConfirmDialog({required this.delete});

  final DeleteAccount delete;

  @override
  State<_ConfirmDialog> createState() => _ConfirmDialogState();
}

class _ConfirmDialogState extends State<_ConfirmDialog> {
  bool _busy = false;

  Future<void> _confirm() async {
    setState(() => _busy = true);
    final result = await widget.delete();
    if (!mounted) return;
    Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_busy,
      child: AlertDialog(
        title: Text(L10n.deleteAskTitle, style: AppTypography.titleMd),
        content: Text(L10n.deleteAskBody, style: AppTypography.bodySm),
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        actions: [
          AppButton(
            label: L10n.cancel,
            variant: AppButtonVariant.text,
            onPressed: _busy ? null : () => Navigator.of(context).pop(),
          ),
          AppButton(
            label: _busy ? L10n.deleteDeleting : L10n.deleteConfirm,
            variant: AppButtonVariant.destructive,
            busy: _busy,
            onPressed: _busy ? null : _confirm,
          ),
        ],
      ),
    );
  }
}

/// Xoá chưa thành: câu lỗi MASTER §6 (mất mạng hoặc lỗi chung kèm mã tham chiếu) và "Thử lại" gửi lại đúng yêu cầu.
class _DeleteError extends StatelessWidget {
  const _DeleteError({required this.failure, required this.busy, required this.onRetry});

  final Failure failure;
  final bool busy;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final offline = failure is OfflineFailure;
    // Câu chính luôn là câu chung của app, không hiện câu của máy chủ (như `AppStateView`).
    final reference = switch (failure) {
      ApiFailure(:final correlationId) => correlationId,
      ServerFailure(:final correlationId) => correlationId,
      UnauthenticatedFailure(:final correlationId) => correlationId,
      _ => null,
    };
    return Container(
      margin: const EdgeInsets.fromLTRB(AppSize.layoutGutter, AppSpace.s4, AppSize.layoutGutter, 0),
      padding: const EdgeInsets.all(AppSpace.s3),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.error),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(offline ? Icons.wifi_off_rounded : Icons.error_outline, size: 20, color: AppColors.error),
          const SizedBox(width: AppSpace.s2),
          Expanded(
            child: Semantics(
              liveRegion: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    offline ? l10n.stateOfflineMessage : l10n.stateErrorMessage,
                    style: AppTypography.bodySm.copyWith(color: AppColors.textPrimary),
                  ),
                  if (!offline && reference != null && reference.isNotEmpty)
                    Text(
                      l10n.stateErrorReference(reference),
                      style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                    ),
                  const SizedBox(height: AppSpace.s2),
                  AppButton(
                    label: l10n.stateRetry,
                    variant: AppButtonVariant.secondary,
                    busy: busy,
                    onPressed: busy ? null : onRetry,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DataRow extends StatelessWidget {
  const _DataRow({required this.icon, required this.title, required this.sub});

  final IconData icon;
  final String title;
  final String sub;

  @override
  Widget build(BuildContext context) {
    return AppRowLayout(
      icon: icon,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(title, style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary)),
          Text(sub, style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppSize.layoutGutter),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) Divider(height: 1, thickness: 1, color: AppColors.border.withValues(alpha: 0.16)),
            children[i],
          ],
        ],
      ),
    );
  }
}
