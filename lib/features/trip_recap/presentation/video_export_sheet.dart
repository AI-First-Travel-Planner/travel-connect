import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_icons.dart';
import '../../../core/design_system/tokens/app_overlay.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/export/file_export_service.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/result/result.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/video/video_exporter.dart';
import '../../../core/widgets/app_widgets.dart';
import '../domain/video_export.dart';
import '../state/video_export_controller.dart';
import 'film_options_sheet.dart';

const double _barHeight = 8;
const double _doneIcon = 56;

/// RD-15f · Xuất video. Trả khung hình đã chọn khi người dùng bấm "Tạo video" và app được phép lưu; `null` khi đóng.
Future<VideoShape?> showVideoExportSheet(BuildContext context, {required String subtitle}) =>
    _showSheet<VideoShape>(context, dismissible: true, child: _ExportForm(subtitle: subtitle));

/// RD-15g, 15h · Tiến độ của lượt đang dựng, rồi tới kết quả. Tự đóng khi lượt dựng dừng mà không có video.
/// Vuốt xuống hay chạm nền không đóng, để không có lượt dựng nào chạy mà không ai thấy.
Future<void> showVideoProgressSheet(BuildContext context, {required String length}) =>
    _showSheet<void>(context, dismissible: false, child: _Progress(length: length));

void _snack(BuildContext context, String message) => ScaffoldMessenger.of(context)
  ..hideCurrentSnackBar()
  ..showSnackBar(SnackBar(content: Text(message)));

/// Tấm có `ScaffoldMessenger` riêng để câu báo hiện ngay trên tấm, không nằm sau lớp mờ.
Future<T?> _showSheet<T>(BuildContext context, {required bool dismissible, required Widget child}) =>
    showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      isDismissible: dismissible,
      enableDrag: dismissible,
      backgroundColor: AppOverlay.transparent,
      elevation: 0,
      builder: (context) => ScaffoldMessenger(
        child: Scaffold(
          backgroundColor: AppOverlay.transparent,
          body: GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTap: dismissible ? () => Navigator.of(context).pop() : null,
            child: const SizedBox.expand(),
          ),
          bottomNavigationBar: Material(
            color: AppColors.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
            clipBehavior: Clip.antiAlias,
            child: SafeArea(top: false, child: child),
          ),
        ),
      ),
    );

class _ExportForm extends ConsumerStatefulWidget {
  const _ExportForm({required this.subtitle});

  final String subtitle;

  @override
  ConsumerState<_ExportForm> createState() => _ExportFormState();
}

class _ExportFormState extends ConsumerState<_ExportForm> {
  VideoShape _shape = VideoShape.portrait;
  bool _busy = false;

  Future<void> _make() async {
    setState(() => _busy = true);
    final allowed = await _ensureCanSave();
    if (!mounted) return;
    setState(() => _busy = false);
    if (allowed) Navigator.of(context).pop(_shape);
  }

  Future<bool> _ensureCanSave() async {
    final exporter = ref.read(videoExporterProvider);
    if (await exporter.canSave()) return true;
    if (!mounted) return false;
    final proceed = await showAppSheet<bool>(context: context, child: const _SavePermission());
    if (proceed != true) return false;
    if (await exporter.requestSavePermission()) return true;
    if (mounted) _snack(context, context.l10n.recapSaveDenied);
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return FilmSheetBody(
      title: l.recapExport,
      subtitle: widget.subtitle,
      children: [
        FilmChoices<VideoShape>(
          title: l.recapFrame,
          options: {VideoShape.portrait: l.recapPortrait, VideoShape.square: l.recapSquare},
          selected: _shape,
          onSelected: (shape) => setState(() => _shape = shape),
        ),
        const SizedBox(height: AppSpace.s4),
        Text(l.recapExportNote, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
        const SizedBox(height: AppSpace.s4),
        AppButton(label: l.recapMake, icon: AppIcons.filmSlate, block: true, onPressed: _busy ? null : _make),
      ],
    );
  }
}

/// Giải thích trước hộp quyền của hệ thống (rule 04). Chỉ Android 8, 9 mới tới đây.
class _SavePermission extends StatelessWidget {
  const _SavePermission();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return FilmSheetBody(
      title: l.recapSaveTitle,
      children: [
        Text(l.recapSaveBody, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
        const SizedBox(height: AppSpace.s4),
        AppButton(label: l.permissionContinue, block: true, onPressed: () => Navigator.of(context).pop(true)),
        const SizedBox(height: AppSpace.s2),
        AppButton(
          label: l.permissionLater,
          variant: AppButtonVariant.text,
          block: true,
          onPressed: () => Navigator.of(context).pop(false),
        ),
      ],
    );
  }
}

class _Progress extends ConsumerStatefulWidget {
  const _Progress({required this.length});

  final String length;

  @override
  ConsumerState<_Progress> createState() => _ProgressState();
}

class _ProgressState extends ConsumerState<_Progress> {
  bool _closing = false;

  /// Lượt dựng đã dừng mà không có video. Kiểm ngay lúc dựng widget, không chỉ khi trạng thái đổi: lượt dựng có thể
  /// hỏng trước cả khi tấm kịp hiện.
  void _closeAfterFrame() {
    if (_closing) return;
    _closing = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.of(context).pop();
    });
  }

  @override
  Widget build(BuildContext context) {
    final length = widget.length;
    final state = ref.watch(videoExportControllerProvider);
    if (state is VideoIdle) _closeAfterFrame();
    void stop() => ref.read(videoExportControllerProvider.notifier).cancel();
    return PopScope(
      canPop: state is! VideoMaking,
      // Nút quay lại của hệ thống lúc đang dựng là "Huỷ"; tấm đóng khi lượt dựng đã dừng. Đang lưu thì không huỷ được.
      onPopInvokedWithResult: (popped, _) {
        if (!popped && state is VideoMaking && !state.saving) stop();
      },
      child: switch (state) {
        VideoMade(:final fileName, :final path) => _Made(fileName: fileName, path: path),
        VideoMaking(:final percent, :final saving) => _Making(
          percent: percent,
          length: length,
          onCancel: saving ? null : stop,
        ),
        VideoIdle() => _Making(percent: 0, length: length, onCancel: stop),
      },
    );
  }
}

class _Making extends StatelessWidget {
  const _Making({required this.percent, required this.length, required this.onCancel});

  final int percent;
  final String length;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return FilmSheetBody(
      title: l.recapMaking,
      closable: false,
      children: [
        LinearProgressIndicator(
          value: percent / 100,
          minHeight: _barHeight,
          borderRadius: BorderRadius.circular(AppMetrics.pill),
          color: AppColors.primary,
          backgroundColor: AppColors.surfaceVariant,
          semanticsLabel: l.recapProgressLabel,
          semanticsValue: '$percent%',
        ),
        const SizedBox(height: AppSpace.s3),
        ExcludeSemantics(
          child: Text('$percent%', style: AppTypography.headlineXs.copyWith(color: AppColors.textPrimary)),
        ),
        Text(l.recapMakingHint(length), style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
        const SizedBox(height: AppSpace.s3),
        AppButton(label: l.tripsCancel, variant: AppButtonVariant.text, block: true, onPressed: onCancel),
      ],
    );
  }
}

class _Made extends ConsumerWidget {
  const _Made({required this.fileName, required this.path});

  final String fileName;
  final String path;

  Future<void> _share(BuildContext context, WidgetRef ref) async {
    final result = await ref.read(fileExportServiceProvider).shareFile(path, 'video/mp4');
    if (!context.mounted) return;
    _snack(context, result is Ok ? context.l10n.recapShared : context.l10n.stateErrorMessage);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return FilmSheetBody(
      title: l.recapMade,
      children: [
        Icon(AppIcons.checkCircleFill, size: _doneIcon, color: AppColors.success),
        const SizedBox(height: AppSpace.s2),
        Semantics(
          liveRegion: true,
          child: Text(
            l.recapSaved(fileName),
            textAlign: TextAlign.center,
            style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
          ),
        ),
        const SizedBox(height: AppSpace.s4),
        Row(
          children: [
            Expanded(
              child: AppButton(
                label: l.recapShare,
                icon: AppIcons.shareNetwork,
                variant: AppButtonVariant.tonal,
                block: true,
                onPressed: () => _share(context, ref),
              ),
            ),
            const SizedBox(width: AppSpace.s3),
            Expanded(
              child: AppButton(label: l.recapDone, block: true, onPressed: () => Navigator.of(context).pop()),
            ),
          ],
        ),
      ],
    );
  }
}
