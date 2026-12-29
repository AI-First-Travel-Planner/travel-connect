import 'package:flutter/material.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../data/rd50_filters.dart';
import '../../data/rd50_models.dart';
import 'rd50_widgets.dart';

class Rd50CameraScreen extends StatefulWidget {
  const Rd50CameraScreen({
    super.key,
    required this.draft,
    required this.permissionGranted,
    required this.onChanged,
    required this.onAllow,
    required this.onOpenFrame,
    required this.onOpenRoll,
    required this.onDelete,
    required this.onFinish,
    required this.onClose,
    this.openAlbumOnStart = false,
  });

  final Rd50Draft draft;
  final bool permissionGranted;
  final ValueChanged<VoidCallback> onChanged;
  final VoidCallback onAllow;
  final VoidCallback onOpenFrame;
  final VoidCallback onOpenRoll;
  final VoidCallback onDelete;
  final VoidCallback onFinish;
  final VoidCallback onClose;
  final bool openAlbumOnStart;

  @override
  State<Rd50CameraScreen> createState() => _Rd50CameraScreenState();
}

class _Rd50CameraScreenState extends State<Rd50CameraScreen> {
  final _thumbs = ScrollController();
  final _fx = ScrollController();
  bool _flashEffect = false;
  bool _albumOpened = false;

  @override
  void initState() {
    super.initState();
    if (widget.openAlbumOnStart && !_albumOpened) {
      _albumOpened = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onOpenRoll();
      });
    }
  }

  @override
  void dispose() {
    _thumbs.dispose();
    _fx.dispose();
    super.dispose();
  }

  void _update(VoidCallback fn) => widget.onChanged(fn);

  void _snap() {
    final c = widget.draft;
    if (c.photos.length >= Rd50Data.maxPhotos) return;
    _update(() {
      c.photos.add(Rd50Photo(
        photo: Rd50Data.sceneOf(c),
        filter: c.filter,
        frame: c.frame,
        ratio: c.ratio,
        mirror: c.front == 1,
      ));
      c.captureCount++;
      c.current = null;
    });
    setState(() => _flashEffect = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_thumbs.hasClients) _thumbs.jumpTo(_thumbs.position.maxScrollExtent);
    });
    Future<void>.delayed(AppMotion.slow, () {
      if (mounted) setState(() => _flashEffect = false);
    });
  }

  void _toggleThumb(int i) => _update(() {
        widget.draft.current = widget.draft.current == i ? null : i;
      });

  void _setFx(int index) => _update(() {
        final c = widget.draft;
        final target = c.editingPhoto;
        if (target != null) {
          target.filter = index;
        } else {
          c.filter = index;
        }
      });

  double _aspect(int ratio) => switch (ratio) {
        0 => 2 / 3,
        1 => 3 / 4,
        _ => 1.0,
      };

  @override
  Widget build(BuildContext context) {
    final c = widget.draft;
    final on = c.editingPhoto != null;
    final ready = widget.permissionGranted || on;
    final v = c.previewPhoto();
    final canSnap = widget.permissionGranted && (on || c.photos.length < Rd50Data.maxPhotos);
    final fxList = Rd50Filters.forGroup(c.category);
    final placeName = c.place?.name ?? L10n.rd50PlaceFallback;
    final date = Rd50Data.frameDate(c.dayOffset);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpace.s2, AppSpace.s3, AppSpace.s2, AppSpace.s1),
              child: Row(
                children: [
                  Rd50IconButton(
                    icon: Icons.close,
                    tooltip: L10n.rd50Close,
                    onPressed: widget.onClose,
                  ),
                  const Spacer(),
                  if (widget.permissionGranted && !on) ...[
                    if (c.photos.isNotEmpty)
                      Rd50IconButton(
                        icon: Icons.cameraswitch_outlined,
                        tooltip: L10n.rd50FlipCamera,
                        onPressed: () => _update(() => c.front = c.front == 1 ? 0 : 1),
                        tonal: false,
                      ),
                    Material(
                      color: AppColors.surface.withValues(alpha: 0),
                      child: InkWell(
                        onTap: () => _update(() => c.ratio = (c.ratio + 1) % 3),
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: AppSize.touchMin, minWidth: 52),
                          child: Center(
                            child: Text(
                              Rd50Data.ratios[c.ratio],
                              style: AppTypography.bodyMd.copyWith(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Rd50IconButton(
                      icon: c.flash ? Icons.flash_on : Icons.flash_off,
                      tooltip: c.flash ? L10n.rd50TurnFlashOff : L10n.rd50TurnFlashOn,
                      selected: c.flash,
                      onPressed: () => _update(() => c.flash = !c.flash),
                      tonal: false,
                    ),
                  ],
                ],
              ),
            ),
            Expanded(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpace.s2),
                    child: ready
                        ? LayoutBuilder(
                            builder: (context, constraints) {
                              final maxW = constraints.maxWidth;
                              final maxH = constraints.maxHeight;
                              final ratio = _aspect(on ? v.ratio : c.ratio);
                              var w = maxW;
                              var h = w / ratio;
                              if (h > maxH) {
                                h = maxH;
                                w = h * ratio;
                              }
                              return Container(
                                width: w,
                                height: h,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(32),
                                  color: AppColors.surfaceVariant,
                                ),
                                clipBehavior: Clip.antiAlias,
                                child: Rd50PhotoView(
                                  shot: v,
                                  placeName: placeName,
                                  date: date,
                                  full: true,
                                  constrainFrame: false,
                                ),
                              );
                            },
                          )
                        : SingleChildScrollView(child: _PermissionPrompt(onAllow: widget.onAllow)),
                  ),
                  if (_flashEffect)
                    Positioned.fill(
                      child: IgnorePointer(
                        child: AnimatedOpacity(
                          opacity: _flashEffect ? 1 : 0,
                          duration: AppMotion.slow,
                          child: Container(color: AppColors.surface),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (c.photos.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpace.s3, vertical: AppSpace.s1),
                child: Text(
                  on
                      ? L10n.rd50PhotoIndex(c.current! + 1, c.photos.length)
                      : (c.photos.length < Rd50Data.maxPhotos
                          ? L10n.rd50CaptureMore
                          : L10n.rd50MaxPhotos(Rd50Data.maxPhotos)),
                  textAlign: TextAlign.center,
                  style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
                ),
              ),
              SizedBox(
                height: 70,
                child: ListView.separated(
                  controller: _thumbs,
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 7),
                  itemCount: c.photos.length + (c.photos.length < Rd50Data.maxPhotos ? 1 : 0),
                  separatorBuilder: (_, _) => const SizedBox(width: AppSpace.s3),
                  itemBuilder: (_, i) {
                    if (i == c.photos.length) {
                      return Semantics(
                        button: true,
                        label: L10n.rd50AddPhoto,
                        child: Material(
                          color: AppColors.surface.withValues(alpha: 0),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadius.lg),
                            side: BorderSide(color: AppColors.primary, width: 2),
                          ),
                          child: IconButton(
                            onPressed: () => _update(() => c.current = null),
                            tooltip: L10n.rd50AddPhoto,
                            icon: Icon(Icons.add, color: AppColors.primary),
                          ),
                        ),
                      );
                    }
                    return Semantics(
                      button: true,
                      selected: c.current == i,
                      label: L10n.rd50ViewPhoto(i + 1),
                      child: Material(
                        color: AppColors.surface.withValues(alpha: 0),
                        child: InkWell(
                          onTap: () => _toggleThumb(i),
                          borderRadius: BorderRadius.circular(AppRadius.lg),
                          child: Rd50Thumb(
                            shot: c.photos[i],
                            selected: c.current == i,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
            if (ready) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s2, 0, 0),
                child: Row(
                  children: [
                    Material(
                      color: AppColors.primaryContainer,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      child: InkWell(
                        onTap: widget.onOpenFrame,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: AppSize.touchMin),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: AppSpace.s3),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.image_outlined, size: 20),
                                const SizedBox(width: 6),
                                Text(
                                  L10n.rd50FrameTitle,
                                  style: AppTypography.bodyMd.copyWith(
                                    color: AppColors.onPrimaryContainer,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(width: 2),
                                const Icon(Icons.keyboard_arrow_up, size: 18),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: SizedBox(
                        height: AppSize.touchMin,
                        child: ListView.builder(
                          controller: _fx,
                          scrollDirection: Axis.horizontal,
                          itemCount: Rd50Data.categories.length,
                          itemBuilder: (_, i) {
                            final selected = c.category == i;
                            return Material(
                              color: AppColors.surface.withValues(alpha: 0),
                              child: InkWell(
                                onTap: () => _update(() => c.category = i),
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(minWidth: 68),
                                  child: Container(
                                    alignment: Alignment.center,
                                    padding: const EdgeInsets.symmetric(horizontal: 10),
                                    decoration: BoxDecoration(
                                      border: selected ? Border(bottom: BorderSide(color: AppColors.primary, width: 3)) : null,
                                    ),
                                    child: Text(
                                      Rd50Data.categories[i],
                                      style: AppTypography.bodyMd.copyWith(
                                        color: selected ? AppColors.textPrimary : AppColors.textMuted,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 56,
                child: ListView.separated(
                  key: ValueKey(c.category),
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s2, AppSpace.s4, 0),
                  itemCount: fxList.length,
                  separatorBuilder: (_, _) => const SizedBox(width: AppSpace.s2),
                  itemBuilder: (_, i) {
                    final f = fxList[i];
                    return Rd50Chip(
                      label: f.name,
                      icon: f.icon,
                      compact: true,
                      selected: v.filter == f.index,
                      onPressed: () => _setFx(f.index),
                    );
                  },
                ),
              ),
            ],
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s2, AppSpace.s4, AppSpace.s5),
              child: Row(
                children: [
                  Expanded(
                    child: Center(
                      child: on ? Rd50IconButton(
                      icon: Icons.delete_outline,
                      tooltip: L10n.rd50DeletePhoto,
                      onPressed: widget.onDelete,
                    ) : Rd50IconButton(
                      icon: Icons.photo_library_outlined,
                      tooltip: L10n.rd50PickExisting,
                      disabled: c.photos.length >= Rd50Data.maxPhotos,
                      onPressed: widget.onOpenRoll,
                    ),
                    ),
                  ),
                  const SizedBox(width: AppSpace.s2),
                  Semantics(
                    button: true,
                    enabled: canSnap,
                    label: on ? L10n.rd50BackToLive : L10n.rd50Shutter,
                    child: Material(
                      color: AppColors.primary,
                      shape: const CircleBorder(),
                      child: InkWell(
                        onTap: canSnap ? (on ? () => _update(() => c.current = null) : _snap) : null,
                        customBorder: const CircleBorder(),
                        child: Container(
                          width: 76,
                          height: 76,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.onPrimary, width: 4),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpace.s2),
                  Expanded(
                    child: Center(
                      child: c.photos.isEmpty
                        ? (widget.permissionGranted
                            ? Rd50IconButton(
                                icon: Icons.cameraswitch_outlined,
                                tooltip: L10n.rd50FlipCamera,
                                onPressed: () => _update(() => c.front = c.front == 1 ? 0 : 1),
                              )
                            : const SizedBox.shrink())
                        : Material(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                            child: InkWell(
                              onTap: widget.onFinish,
                              borderRadius: BorderRadius.circular(AppRadius.pill),
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(minHeight: 54),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Flexible(child: Text(
                                    L10n.rd50NextCount(c.photos.length),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.bodyMd.copyWith(
                                      color: AppColors.onPrimary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                    )),
                                    Icon(Icons.arrow_forward, size: 18, color: AppColors.onPrimary),
                                  ],
                                ),
                              ),
                            ),
                          ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PermissionPrompt extends StatelessWidget {
  const _PermissionPrompt({required this.onAllow});

  final VoidCallback onAllow;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.s5),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                color: AppColors.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.camera_alt_outlined, size: 40, color: AppColors.primary),
            ),
            const SizedBox(height: AppSpace.s3),
            Text(
              L10n.rd50AllowCamera,
              textAlign: TextAlign.center,
              style: AppTypography.titleLg.copyWith(color: AppColors.textPrimary),
            ),
            const SizedBox(height: AppSpace.s2),
            Text(
              L10n.rd50AllowCameraBody,
              textAlign: TextAlign.center,
              style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: AppSpace.s4),
            AppButton(
              label: L10n.rd50Allow,
              onPressed: onAllow,
            ),
          ],
        ),
      );
}
