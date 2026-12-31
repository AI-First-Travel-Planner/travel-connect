import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design_system/app_theme.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_icons.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/location/location_service.dart';
import '../../../core/media/image_source_client.dart';
import '../../../core/widgets/app_widgets.dart';
import '../domain/checkin_photo.dart';
import '../domain/photo_look.dart';
import '../state/checkin_photos_controller.dart';
import 'checkin_photo_sources.dart';
import 'widgets/checkin_photo_strip.dart';
import 'widgets/photo_look_bar.dart';

enum _AddFrom { camera, library }

/// RD-50 bước 1: chụp, chọn, xem, xoá ảnh của bài check-in (TASK-190). Nền tối ở cả hai giao diện để nhìn rõ ảnh.
class CheckinPhotosScreen extends ConsumerStatefulWidget {
  const CheckinPhotosScreen({
    super.key,
    required this.session,
    required this.onNext,
    this.hasOtherInput,
    this.discardTitle,
  });

  final CheckinPhotoSession session;

  /// Bấm "Tiếp": ảnh bắt đầu tải rồi gọi ngay, không chờ tải xong.
  final VoidCallback onNext;

  /// Đã nhập gì ở bước khác chưa, hỏi lúc đóng màn.
  final ValueGetter<bool>? hasOtherInput;

  /// Câu hỏi khi đóng; `null` thì "Bỏ những gì bạn đã nhập?".
  final String? discardTitle;

  @override
  ConsumerState<CheckinPhotosScreen> createState() => _CheckinPhotosScreenState();
}

class _CheckinPhotosScreenState extends ConsumerState<CheckinPhotosScreen> {
  late final AppLifecycleListener _lifecycle;
  bool _picking = false;
  bool _cameraDenied = false;
  String? _viewingId;

  /// Ảnh của lần dựng cuối, để dọn bộ nhớ ảnh khi đóng.
  List<CheckinPhoto> _photos = const [];

  CheckinPhotosController get _controller => ref.read(checkinPhotosControllerProvider(widget.session).notifier);

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _recheckCamera);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    for (final photo in _photos) {
      checkinPhotoImage(photo)?.evict();
    }
    super.dispose();
  }

  /// Bỏ câu "Chưa có quyền…" khi người dùng đã cho quyền trong Cài đặt. Không mở máy ảnh.
  Future<void> _recheckCamera() async {
    if (!_cameraDenied) return;
    final granted = await ref.read(imageSourceClientProvider).hasCameraPermission();
    if (granted && mounted) setState(() => _cameraDenied = false);
  }

  Future<void> _take() => _addFrom(() => takeCheckinPhoto(context, ref));

  Future<void> _choose() =>
      _addFrom(() => pickCheckinPhotos(context, ref, limit: maxCheckinPhotos - _photos.length));

  Future<void> _addFrom(Future<CheckinPicked> Function() source) async {
    if (_picking) return;
    _picking = true;
    final controller = _controller;
    final picked = await source();
    _picking = false;
    try {
      if (!mounted) return;
      final l10n = context.l10n;
      switch (picked.problem) {
        case CheckinSourceProblem.cameraDenied:
          setState(() => _cameraDenied = true);
        case CheckinSourceProblem.cannotOpen:
          _showSnack(l10n.avatarPickerFailed);
        case null:
          break;
      }
      if (picked.paths.isEmpty) return;

      final before = _photos.length;
      final adding = controller.add(picked.paths);
      final photos = ref.read(checkinPhotosControllerProvider(widget.session));
      if (photos.length > before) setState(() => _viewingId = photos[before].id);
      final (:overLimit, :issues) = await adding;
      if (!mounted) return;
      final messages = {
        for (final issue in issues) _issueText(l10n, issue),
        if (overLimit) l10n.checkinPhotosMax,
      };
      if (messages.isNotEmpty) _showSnack(messages.join('\n'));
    } finally {
      picked.done();
    }
  }

  Future<void> _openAddSheet() async {
    final choice = await showAppSheet<_AddFrom>(context: context, child: const _AddSheet());
    if (!mounted) return;
    switch (choice) {
      case _AddFrom.camera:
        await _take();
      case _AddFrom.library:
        await _choose();
      case null:
        break;
    }
  }

  void _remove(int index) {
    final photo = _photos[index];
    final rest = [..._photos]..removeAt(index);
    _controller.remove(photo.id);
    checkinPhotoImage(photo)?.evict();
    setState(() => _viewingId = rest.isEmpty ? null : rest[min(index, rest.length - 1)].id);
    final l10n = context.l10n;
    _showSnack(
      l10n.checkinPhotoRemoved,
      action: SnackBarAction(label: l10n.communityUndo, onPressed: () => _undoRemove(photo.id)),
    );
  }

  void _undoRemove(String id) {
    if (!mounted) return;
    if (_controller.undoRemove()) {
      setState(() => _viewingId = id);
    } else {
      _showSnack(context.l10n.checkinPhotosMax);
    }
  }

  Future<void> _chooseFrame(CheckinPhoto photo) async {
    final frame = await showAppSheet<PhotoFrame>(
      context: context,
      child: PhotoFrameSheet(
        image: checkinPhotoImage(photo)!,
        look: photo.look,
        caption: _shownCaption(context.l10n, photo),
      ),
    );
    if (frame != null && mounted) _controller.setLook(photo.id, (filter: photo.look.filter, frame: frame));
  }

  void _next() {
    ScaffoldMessenger.of(context).removeCurrentSnackBar();
    _controller.uploadAll();
    widget.onNext();
  }

  Future<void> _close() async {
    if (_controller.isChanged || (widget.hasOtherInput?.call() ?? false)) {
      final l10n = context.l10n;
      final leave = await showAppDialog(
        context: context,
        title: widget.discardTitle ?? l10n.checkinDiscardTitle,
        message: l10n.checkinDiscardBody,
        cancel: l10n.checkinDiscardStay,
        confirm: l10n.checkinDiscardLeave,
        destructive: true,
      );
      if (leave != true || !mounted) return;
    }
    ScaffoldMessenger.of(context).removeCurrentSnackBar();
    Navigator.pop(context);
  }

  void _showSnack(String text, {SnackBarAction? action}) => ScaffoldMessenger.of(context)
    ..removeCurrentSnackBar()
    // Có nút thì Flutter mặc định giữ mãi; ở đây hết giờ là thôi Hoàn tác.
    ..showSnackBar(SnackBar(content: Text(text), persist: false, action: action));

  @override
  Widget build(BuildContext context) {
    final photos = _photos = ref.watch(checkinPhotosControllerProvider(widget.session));
    final found = photos.indexWhere((photo) => photo.id == _viewingId);
    final viewing = found < 0 ? 0 : found;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _close();
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
        ),
        child: Theme(
          data: AppTheme.dark(),
          child: Scaffold(
            body: SafeArea(
              child: Column(
                children: [
                  _Header(onClose: _close),
                  Expanded(
                    child: photos.isEmpty
                        ? _Empty(notice: _cameraNotice(), onTake: _take, onChoose: _choose)
                        : _Viewer(
                            photos: photos,
                            viewing: viewing,
                            notice: _cameraNotice(),
                            onView: (photo) => setState(() => _viewingId = photo.id),
                            onRetry: () => _controller.retry(photos[viewing].id),
                            onUseOriginal: () => _controller.useOriginal(photos[viewing].id),
                            onFilter: (filter) => _controller.setLook(photos[viewing].id, (
                              filter: filter,
                              frame: photos[viewing].look.frame,
                            )),
                            onOpenFrames: () => _chooseFrame(photos[viewing]),
                            onAdd: photos.length < maxCheckinPhotos ? _openAddSheet : null,
                          ),
                  ),
                ],
              ),
            ),
            bottomNavigationBar: photos.isEmpty
                ? null
                : _BottomBar(
                    count: photos.length,
                    onRemove: () => _remove(viewing),
                    // Ảnh đang chuẩn bị còn có thể bị loại, chờ xong mới biết bài có mấy ảnh.
                    onNext: photos.any((p) => p.status == CheckinPhotoStatus.preparing) ? null : _next,
                  ),
          ),
        ),
      ),
    );
  }

  Widget? _cameraNotice() => _cameraDenied
      ? _Notice(
          text: context.l10n.cameraDenied,
          // Trang cài đặt chung của app, không riêng vị trí.
          actions: [
            (context.l10n.permissionOpenSettings, () => ref.read(locationServiceProvider).openAppSettings()),
          ],
        )
      : null;
}

String _issueText(AppLocalizations l10n, CheckinPhotoIssue issue) => switch (issue) {
  CheckinPhotoIssue.rejected => l10n.avatarRejected,
  CheckinPhotoIssue.tooBig => l10n.avatarTooBig,
  CheckinPhotoIssue.unsupported => l10n.avatarUnsupported,
  CheckinPhotoIssue.unusable => l10n.avatarUnusable,
  CheckinPhotoIssue.notReceived => l10n.checkinUploadNotReceived,
  CheckinPhotoIssue.uploadFailed => l10n.checkinUploadFailed,
  CheckinPhotoIssue.checkTimeout => l10n.checkinCheckTimeout,
  CheckinPhotoIssue.lookFailed => l10n.checkinLookFailed,
  CheckinPhotoIssue.offline => l10n.checkinUploadOffline,
};

/// Chữ trên khung của bản xem trước: chưa chọn nơi thì ghi "Tên nơi".
PhotoCaption _shownCaption(AppLocalizations l10n, CheckinPhoto photo) =>
    (place: photo.caption.place ?? l10n.checkinFramePlace, day: photo.caption.day);

/// Chữ lớn thì hai nút xếp dọc (§4).
bool _stacksButtons(BuildContext context) => MediaQuery.textScalerOf(context).scale(10) >= 13;

class _Header extends StatelessWidget {
  const _Header({required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(AppSpace.s1, AppSpace.s1, AppSpace.s4, AppSpace.s1),
    child: Row(
      children: [
        IconButton(
          onPressed: onClose,
          tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
          icon: const Icon(AppIcons.x),
        ),
        const SizedBox(width: AppSpace.s1),
        Expanded(
          child: Semantics(header: true, child: Text(context.l10n.quickCheckIn, style: AppTypography.titleMd)),
        ),
      ],
    ),
  );
}

class _Empty extends StatelessWidget {
  const _Empty({required this.notice, required this.onTake, required this.onChoose});

  final Widget? notice;
  final VoidCallback onTake;
  final VoidCallback onChoose;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;
    final take = AppButton(label: l10n.avatarPickCamera, block: true, onPressed: onTake);
    final choose = AppButton(
      label: l10n.checkinPickExisting,
      variant: AppButtonVariant.secondary,
      block: true,
      onPressed: onChoose,
    );
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSize.layoutGutter),
        child: Column(
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(color: colors.surfaceContainerHighest, shape: BoxShape.circle),
              child: Icon(AppIcons.camera, size: 36, color: colors.primary),
            ),
            const SizedBox(height: AppSpace.s4),
            Text(l10n.checkinPhotosEmpty, textAlign: TextAlign.center, style: AppTypography.titleMd),
            const SizedBox(height: AppSpace.s5),
            if (notice != null) Padding(padding: const EdgeInsets.only(bottom: AppSpace.s4), child: notice),
            if (_stacksButtons(context)) ...[
              take,
              const SizedBox(height: AppSpace.s2),
              choose,
            ] else
              Row(
                spacing: AppSpace.s2,
                children: [
                  Expanded(child: take),
                  Expanded(child: choose),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

/// Ảnh đang xem, vị trí trong bài, câu lỗi, dải ảnh nhỏ, bộ lọc. Cuộn được khi màn thấp hoặc chữ lớn.
class _Viewer extends StatelessWidget {
  const _Viewer({
    required this.photos,
    required this.viewing,
    required this.notice,
    required this.onView,
    required this.onRetry,
    required this.onUseOriginal,
    required this.onFilter,
    required this.onOpenFrames,
    required this.onAdd,
  });

  final List<CheckinPhoto> photos;
  final int viewing;
  final Widget? notice;
  final ValueChanged<CheckinPhoto> onView;
  final VoidCallback onRetry;
  final VoidCallback onUseOriginal;
  final ValueChanged<PhotoFilter> onFilter;
  final VoidCallback onOpenFrames;
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;
    final photo = photos[viewing];
    final image = checkinPhotoImage(photo);
    // Ảnh đã có trên máy chủ thì không có ảnh gốc để dựng lại (TASK-194 §6.9).
    final canStyle = photo.bytes != null;
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: AppSize.layoutGutter, vertical: AppSpace.s2),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              height: max(160, constraints.maxHeight - (canStyle ? 276 : 160)),
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(color: colors.surface, borderRadius: BorderRadius.circular(AppRadius.lg)),
              child: image == null
                  ? Icon(AppIcons.image, size: 48, color: colors.onSurfaceVariant)
                  : canStyle
                  ? PhotoLookView(image: image, look: photo.look, caption: _shownCaption(l10n, photo))
                  : Image(
                      image: image,
                      fit: BoxFit.contain,
                      excludeFromSemantics: true,
                      errorBuilder: (_, _, _) => Icon(AppIcons.image, size: 48, color: colors.onSurfaceVariant),
                    ),
            ),
            const SizedBox(height: AppSpace.s3),
            Text(
              l10n.checkinPhotoPosition(viewing + 1, photos.length),
              style: AppTypography.bodySm.copyWith(color: colors.onSurfaceVariant),
            ),
            if (onAdd == null)
              Text(l10n.checkinPhotosFull, style: AppTypography.bodySm.copyWith(color: colors.onSurfaceVariant)),
            if (photo.issue case final issue?)
              _Notice(
                text: photo.serverMessage ?? _issueText(l10n, issue),
                actions: [
                  if (photo.canRetry) (l10n.stateRetry, onRetry),
                  if (issue == CheckinPhotoIssue.lookFailed) (l10n.checkinUseOriginal, onUseOriginal),
                ],
              ),
            ?notice,
            const SizedBox(height: AppSpace.s3),
            CheckinPhotoStrip(photos: photos, viewingId: photo.id, onTap: onView, onAdd: onAdd),
            if (canStyle) ...[
              const SizedBox(height: AppSpace.s3),
              PhotoLookBar(photoId: photo.id, look: photo.look, onFilter: onFilter, onOpenFrames: onOpenFrames),
            ],
          ],
        ),
      ),
    );
  }
}

/// Câu lỗi kèm nút, đọc lên khi hiện. Từ hai nút thì xuống dòng dưới.
class _Notice extends StatelessWidget {
  const _Notice({required this.text, required this.actions});

  final String text;
  final List<(String, VoidCallback)> actions;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final buttons = [
      for (final (label, onPressed) in actions)
        TextButton(
          onPressed: onPressed,
          style: TextButton.styleFrom(
            minimumSize: const Size(AppSize.touchMin, AppSize.touchMin),
            textStyle: AppTypography.bodySm.copyWith(fontWeight: FontWeight.w700),
          ),
          child: Text(label),
        ),
    ];
    final message = Row(
      children: [
        ExcludeSemantics(child: Icon(AppIcons.warning, size: 20, color: colors.error)),
        const SizedBox(width: AppSpace.s2),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpace.s2),
            child: Semantics(
              liveRegion: true,
              child: Text(
                text,
                style: AppTypography.bodySm.copyWith(color: colors.error, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ),
        if (buttons.length == 1) buttons.single,
      ],
    );
    if (buttons.length < 2) return message;
    return Column(
      children: [
        message,
        Wrap(alignment: WrapAlignment.center, children: buttons),
      ],
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.count, required this.onRemove, required this.onNext});

  final int count;
  final VoidCallback onRemove;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final remove = TextButton.icon(
      onPressed: onRemove,
      style: TextButton.styleFrom(
        minimumSize: const Size(AppSize.touchMin, AppSize.touchMin),
        foregroundColor: Theme.of(context).colorScheme.onSurface,
        textStyle: AppTypography.label,
      ),
      icon: const Icon(AppIcons.trash, size: 20),
      label: Text(l10n.checkinPhotoRemove),
    );
    final next = AppButton(label: l10n.checkinPhotosNext(count), block: true, onPressed: onNext);
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(AppSize.layoutGutter, AppSpace.s2, AppSize.layoutGutter, AppSpace.s4),
      child: _stacksButtons(context)
          ? Column(mainAxisSize: MainAxisSize.min, children: [next, const SizedBox(height: AppSpace.s1), remove])
          : Row(
              spacing: AppSpace.s2,
              children: [
                Expanded(child: remove),
                Expanded(child: next),
              ],
            ),
    );
  }
}

/// Ô "+": chụp hay chọn ảnh có sẵn.
class _AddSheet extends StatelessWidget {
  const _AddSheet();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, AppSpace.s2, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(child: Text(l10n.checkinAddPhoto, style: AppTypography.titleMd)),
              IconButton(
                onPressed: () => Navigator.pop(context),
                tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                icon: const Icon(AppIcons.x),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.s2),
          AppButton(
            label: l10n.avatarPickCamera,
            icon: AppIcons.camera,
            block: true,
            onPressed: () => Navigator.pop(context, _AddFrom.camera),
          ),
          const SizedBox(height: AppSpace.s2),
          AppButton(
            label: l10n.checkinPickExisting,
            icon: AppIcons.image,
            variant: AppButtonVariant.secondary,
            block: true,
            onPressed: () => Navigator.pop(context, _AddFrom.library),
          ),
        ],
      ),
    );
  }
}
