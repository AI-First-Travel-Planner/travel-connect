import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_icons.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/gen/app_localizations.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/l10n/strings.dart';
import '../../../../core/location/location_service.dart';
import '../../state/avatar_controller.dart';

/// Ảnh đại diện của mình (`.av36`): ảnh trên máy chủ hoặc hình mặc định, kèm nút máy ảnh nhỏ ở góc dưới.
/// Đang đổi ([working]) thì ảnh mờ, có vòng chờ; dừng được thì nút thành dấu x (RD-36, TASK-169).
class MeAvatar extends StatelessWidget {
  const MeAvatar({super.key, this.imageUrl, this.size = 100, this.working, this.onTap, this.showCamera = true});

  /// `null` hoặc tải lỗi thì hiện hình mặc định.
  final String? imageUrl;
  final double size;
  final AvatarWorking? working;
  final VoidCallback? onTap;
  final bool showCamera;

  @override
  Widget build(BuildContext context) {
    final working = this.working;
    final canStop = working?.canStop ?? false;
    final placeholder = Icon(Icons.person, size: size * 0.56, color: AppColors.primary);
    Widget failed(BuildContext _, Object _, StackTrace? _) => placeholder;
    final image = switch ((working?.preview, imageUrl)) {
      (final bytes?, _) => Image.memory(bytes, fit: BoxFit.cover, errorBuilder: failed),
      (null, final url?) => Image.network(url, fit: BoxFit.cover, gaplessPlayback: true, errorBuilder: failed),
      (null, null) => placeholder,
    };

    return Semantics(
      container: true,
      button: onTap != null,
      label: canStop
          ? context.l10n.avatarStop
          : onTap == null
          ? L10n.mePhotoTitle
          : context.l10n.avatarChange,
      onTap: onTap,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.textPrimary.withValues(alpha: 0.08),
                    offset: const Offset(0, 1),
                    blurRadius: 2,
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: Opacity(opacity: working == null ? 1 : 0.45, child: image),
            ),
            if (working != null)
              Positioned.fill(
                left: -5,
                top: -5,
                right: -5,
                bottom: -5,
                child: CircularProgressIndicator(
                  strokeWidth: 4,
                  color: AppColors.primary,
                  backgroundColor: AppColors.primaryContainer,
                ),
              ),
            if (showCamera && (working == null || canStop))
              Positioned(
                right: -4,
                bottom: -2,
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.textPrimary.withValues(alpha: 0.08),
                        offset: const Offset(0, 2),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                  child: Icon(canStop ? AppIcons.x : AppIcons.camera, size: 20, color: AppColors.primary),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Chạm ảnh: đang tải thì dừng, đang gắn hoặc bỏ ảnh thì không làm gì, còn lại mở tấm chọn.
VoidCallback? avatarTap(WidgetRef ref, AvatarState state, VoidCallback onOpen) => switch (state) {
  AvatarWorking(canStop: true) => ref.read(avatarControllerProvider.notifier).stop,
  AvatarWorking() => null,
  AvatarIdle() || AvatarChanged() || AvatarFailed() => onOpen,
};

/// Dòng dưới ảnh: đang tải, hoặc câu lỗi kèm nút. Trong tấm Sửa hồ sơ ([inSheet]) thì thêm câu "Ảnh đổi ngay…" và kết quả
/// kèm Hoàn tác, vì tấm che mất snackbar (TASK-169 §4).
class AvatarStatusLine extends ConsumerStatefulWidget {
  const AvatarStatusLine({super.key, required this.onPickOther, this.inSheet = false});

  final VoidCallback onPickOther;
  final bool inSheet;

  @override
  ConsumerState<AvatarStatusLine> createState() => _AvatarStatusLineState();
}

class _AvatarStatusLineState extends ConsumerState<AvatarStatusLine> {
  late final AppLifecycleListener _lifecycle;

  bool get inSheet => widget.inSheet;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _recheckCamera);
    // Trang cuộn xa thì dòng này bị gỡ và không nghe được lúc app trở lại, nên dựng lại cũng đọc.
    _recheckCamera();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _recheckCamera() => ref.read(avatarControllerProvider.notifier).recheckCamera();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final controller = ref.read(avatarControllerProvider.notifier);
    return switch (ref.watch(avatarControllerProvider)) {
      AvatarWorking(isUploading: true) => _line(l10n.avatarUploading),
      AvatarFailed(:final problem, :final fix, :final message) => _line(
        message ?? _problemText(l10n, problem),
        isError: true,
        action: switch (fix) {
          AvatarFix.retry => (l10n.stateRetry, controller.retry),
          AvatarFix.pickOther => (l10n.avatarPickOther, widget.onPickOther),
          // Trang cài đặt chung của app, không riêng vị trí.
          AvatarFix.openSettings => (l10n.permissionOpenSettings, ref.read(locationServiceProvider).openAppSettings),
        },
      ),
      AvatarChanged(:final removed) when inSheet => _line(
        removed ? l10n.avatarRemoved : L10n.mePhotoChanged,
        action: (L10n.meUndo, controller.undo),
      ),
      AvatarIdle() when inSheet => _line(l10n.avatarAppliesNow, live: false),
      AvatarIdle() || AvatarChanged() || AvatarWorking() => const SizedBox.shrink(),
    };
  }

  Widget _line(String text, {bool isError = false, bool live = true, (String, VoidCallback)? action}) {
    final color = isError ? AppColors.error : AppColors.textSecondary;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.s3),
      child: Row(
        mainAxisAlignment: inSheet && action == null ? MainAxisAlignment.center : MainAxisAlignment.start,
        children: [
          if (isError) ...[
            ExcludeSemantics(child: Icon(AppIcons.warning, size: 20, color: color)),
            const SizedBox(width: AppSpace.s2),
          ],
          Flexible(
            fit: action == null ? FlexFit.loose : FlexFit.tight,
            child: Semantics(
              liveRegion: live,
              child: Text(
                text,
                style: AppTypography.bodySm.copyWith(
                  color: color,
                  fontWeight: isError ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
          ),
          if (action case (final label, final onPressed))
            TextButton(
              onPressed: onPressed,
              style: TextButton.styleFrom(
                minimumSize: const Size(AppSize.touchMin, AppSize.touchMin),
                foregroundColor: AppColors.primary,
                textStyle: AppTypography.bodySm.copyWith(fontWeight: FontWeight.w700),
              ),
              child: Text(label),
            ),
        ],
      ),
    );
  }

  static String _problemText(AppLocalizations l10n, AvatarProblem problem) => switch (problem) {
    AvatarProblem.rejected => l10n.avatarRejected,
    AvatarProblem.tooBig => l10n.avatarTooBig,
    AvatarProblem.unsupported => l10n.avatarUnsupported,
    AvatarProblem.unusable => l10n.avatarUnusable,
    AvatarProblem.cameraDenied => l10n.cameraDenied,
    AvatarProblem.pickerFailed => l10n.avatarPickerFailed,
    AvatarProblem.offline => l10n.stateOfflineMessage,
    AvatarProblem.generic => l10n.stateErrorMessage,
  };
}
