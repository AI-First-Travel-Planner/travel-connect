import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../design_system/tokens/app_colors.dart';
import '../../../design_system/tokens/app_dimens.dart';
import '../../../design_system/tokens/app_icons.dart';
import '../../../design_system/tokens/app_typography.dart';
import '../../../l10n/l10n_context.dart';
import '../../../media/image_source_client.dart';
import '../../../media/photo_library.dart';
import '../../../widgets/app_widgets.dart';
import '../state/photo_grid_controller.dart';

/// Người dùng chọn gì ở lưới ảnh; đóng tấm mà không chọn thì không có kết quả.
sealed class PhotoGridResult {
  const PhotoGridResult();
}

/// Tệp gốc còn EXIF, [PhotoCache] đang được giữ cho nó: đưa cho `MediaUploadController.uploadFile`, hoặc tự `clear` rồi
/// `release`.
final class PhotoGridPicked extends PhotoGridResult {
  const PhotoGridPicked(this.path);

  final String path;
}

final class PhotoGridCamera extends PhotoGridResult {
  const PhotoGridCamera({required this.hasPermission});

  /// Đã có quyền máy ảnh; chưa có thì giải thích trước.
  final bool hasPermission;
}

/// Mở trình chọn ảnh của Android: người dùng muốn vậy, hoặc quyền xem ảnh không còn.
final class PhotoGridSystemPicker extends PhotoGridResult {
  const PhotoGridSystemPicker();
}

/// Tấm "Chọn ảnh": ảnh trong máy, mới nhất trước (TASK-178). Chỉ mở khi `PhotoLibrary.access` cho xem.
/// [emptyHint]: câu gợi ý khi máy chưa có ảnh, theo việc của màn gọi.
Future<PhotoGridResult?> showPhotoGridSheet(BuildContext context, {required String emptyHint}) =>
    showAppSheet<PhotoGridResult>(context: context, child: _PhotoGridSheet(emptyHint: emptyHint));

/// Người dùng làm gì ở lưới chọn nhiều ảnh (TASK-190).
sealed class PhotoMultiGridResult {
  const PhotoMultiGridResult();
}

/// Các tệp gốc còn EXIF, theo thứ tự đã bấm. [PhotoCache] đang được giữ một lần cho cả nhóm: làm sạch xong thì `clear`
/// rồi `release`.
final class PhotoMultiPicked extends PhotoMultiGridResult {
  const PhotoMultiPicked(this.paths);

  final List<String> paths;
}

/// Bấm "Chụp ảnh" khi máy chưa có ảnh nào.
final class PhotoMultiCamera extends PhotoMultiGridResult {
  const PhotoMultiCamera({required this.hasPermission});

  final bool hasPermission;
}

/// Như [PhotoGridSystemPicker].
final class PhotoMultiSystemPicker extends PhotoMultiGridResult {
  const PhotoMultiSystemPicker();
}

/// Tấm "Chọn ảnh" cho chọn tới [limit] ảnh, có số thứ tự. Bấm thêm khi đã đủ thì báo [limitMessage]. Lưới không có ô
/// "Chụp ảnh": chụp giữa chừng sẽ mất các ảnh đang chọn.
Future<PhotoMultiGridResult?> showPhotoMultiGridSheet(
  BuildContext context, {
  required String emptyHint,
  required int limit,
  required String limitMessage,
}) => showAppSheet<PhotoMultiGridResult>(
  context: context,
  child: _PhotoGridSheet(emptyHint: emptyHint, multi: (limit: limit, limitMessage: limitMessage)),
);

class _PhotoGridSheet extends ConsumerStatefulWidget {
  const _PhotoGridSheet({required this.emptyHint, this.multi});

  final String emptyHint;

  /// `null`: bấm một ảnh là chọn xong.
  final ({int limit, String limitMessage})? multi;

  @override
  ConsumerState<_PhotoGridSheet> createState() => _PhotoGridSheetState();
}

class _PhotoGridSheetState extends ConsumerState<_PhotoGridSheet> {
  late final PhotoCache _cache;
  bool _picking = false;
  bool _returnsPhoto = false;
  bool _checkingCamera = false;

  /// Ảnh đang chọn ở chế độ chọn nhiều, theo thứ tự bấm.
  final _chosen = <LibraryPhoto>[];
  bool _overLimit = false;

  PhotoGridController get _controller => ref.read(photoGridControllerProvider.notifier);

  @override
  void initState() {
    super.initState();
    _cache = ref.read(photoCacheProvider);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _load();
    });
  }

  @override
  void dispose() {
    // Trả ảnh rồi thì nơi làm sạch dọn.
    if (!_returnsPhoto) _cache.clear();
    super.dispose();
  }

  /// Đóng tấm với [result]. `false` khi tấm đã đóng hoặc đang có màn khác đè lên.
  bool _close(Object result) {
    if (!mounted || !(ModalRoute.of(context)?.isCurrent ?? false)) return false;
    _returnsPhoto = result is PhotoGridPicked || result is PhotoMultiPicked;
    Navigator.pop(context, result);
    return true;
  }

  bool _closeForSystemPicker() =>
      _close(widget.multi == null ? const PhotoGridSystemPicker() : const PhotoMultiSystemPicker());

  Future<void> _load() => _leaveWithoutAccess(_controller.load());
  Future<void> _loadMore() => _leaveWithoutAccess(_controller.loadMore());

  /// Người dùng có thể bỏ quyền xem ảnh đang chọn: bỏ chọn các ảnh đó, nếu không chúng vẫn chiếm chỗ mà không hiện ra.
  Future<void> _selectMore() async {
    await _leaveWithoutAccess(_controller.selectMore());
    if (!mounted || _chosen.isEmpty) return;
    _cache.hold();
    final lost = await _controller.lostPhotos([..._chosen]);
    _cache.release();
    if (!mounted || lost.isEmpty) return;
    setState(() {
      _overLimit = false;
      _chosen.removeWhere((photo) => lost.contains(photo.id));
    });
  }

  Future<void> _leaveWithoutAccess(Future<bool> reading) async {
    if (await reading || !mounted) return;
    if (!_closeForSystemPicker() && mounted) _controller.fail();
  }

  Future<void> _pick(LibraryPhoto photo) async {
    if (_picking) return;
    _picking = true;
    _cache.hold();
    final path = await _controller.originPath(photo);
    _picking = false;
    // Tấm đóng cùng ảnh thì phần giữ cache đi theo ảnh.
    if (path == null || !_close(PhotoGridPicked(path))) _cache.release();
  }

  void _toggle(LibraryPhoto photo, int limit) {
    if (_picking) return;
    final chosen = _orderOf(photo);
    setState(() {
      _overLimit = chosen == null && _chosen.length >= limit;
      if (chosen != null) {
        _chosen.removeAt(chosen - 1);
      } else if (!_overLimit) {
        _chosen.add(photo);
      }
    });
  }

  /// Số thứ tự của [photo] trong các ảnh đang chọn, từ 1. So theo mã vì đọc lại danh sách thì ảnh là đối tượng mới.
  int? _orderOf(LibraryPhoto photo) {
    final index = _chosen.indexWhere((p) => p.id == photo.id);
    return index < 0 ? null : index + 1;
  }

  /// Trả các ảnh đang chọn. Có ảnh không lấy được tệp thì ở lại, chỉ bỏ chọn các ảnh đó.
  Future<void> _addChosen() async {
    if (_picking) return;
    setState(() {
      _picking = true;
      _overLimit = false;
    });
    _cache.hold();
    final photos = [..._chosen];
    final paths = await _controller.originPaths(photos);
    final found = paths.nonNulls.toList();
    // Tấm đóng cùng ảnh thì phần giữ cache đi theo ảnh.
    if (found.length == photos.length && _close(PhotoMultiPicked(found))) return;
    _cache.release();
    if (!mounted) return;
    setState(() {
      _picking = false;
      for (final (i, path) in paths.indexed) {
        if (path == null) _chosen.remove(photos[i]);
      }
    });
  }

  /// Đọc quyền khi tấm còn mở, để chạm đúp không mở hai tấm.
  Future<void> _useCamera() async {
    if (_checkingCamera) return;
    _checkingCamera = true;
    final granted = await ref.read(imageSourceClientProvider).hasCameraPermission();
    _checkingCamera = false;
    _close(widget.multi == null ? PhotoGridCamera(hasPermission: granted) : PhotoMultiCamera(hasPermission: granted));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = ref.watch(photoGridControllerProvider);
    final multi = widget.multi;
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.82,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, AppSpace.s2, AppSpace.s2, 0),
            child: Row(
              children: [
                Expanded(
                  child: multi == null
                      ? Text(l10n.photoGridTitle, style: AppTypography.titleMd)
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(l10n.photoGridTitle, style: AppTypography.titleMd),
                            Text(
                              l10n.photoGridRemaining(multi.limit - _chosen.length),
                              style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                  icon: const Icon(AppIcons.x),
                ),
              ],
            ),
          ),
          if (state.isLimited) _LimitedLine(total: state.total, onSelectMore: _selectMore),
          if (state.photoUnusable) _ErrorLine(l10n.avatarUnusable),
          if (multi != null && _overLimit) _ErrorLine(multi.limitMessage),
          Expanded(
            child: switch (state.phase) {
              PhotoGridPhase.failed => _Message(
                icon: AppIcons.warning,
                title: l10n.photoGridErrorTitle,
                hint: l10n.photoGridErrorHint,
                actions: [
                  AppButton(label: l10n.stateRetry, block: true, onPressed: _load),
                  AppButton(
                    label: l10n.photoGridOpenPicker,
                    variant: AppButtonVariant.text,
                    block: true,
                    onPressed: _closeForSystemPicker,
                  ),
                ],
              ),
              PhotoGridPhase.ready when state.isEmpty => _Message(
                icon: AppIcons.image,
                title: l10n.photoGridEmptyTitle,
                hint: widget.emptyHint,
                actions: [AppButton(label: l10n.avatarPickCamera, block: true, onPressed: _useCamera)],
              ),
              PhotoGridPhase.loading => Semantics(
                container: true,
                explicitChildNodes: true,
                liveRegion: true,
                label: l10n.photoGridLoading,
                child: _grid(11, (_) => const _Placeholder()),
              ),
              PhotoGridPhase.ready => _grid(
                state.photos.length + (state.hasMore ? 1 : 0),
                (index) => _cell(state, index),
              ),
            },
          ),
          if (multi != null && state.phase == PhotoGridPhase.ready && !state.isEmpty)
            SafeArea(
              top: false,
              minimum: const EdgeInsets.fromLTRB(20, AppSpace.s2, 20, AppSpace.s4),
              child: AppButton(
                label: l10n.photoGridAdd(_chosen.length),
                block: true,
                busy: _picking,
                onPressed: _chosen.isEmpty ? null : _addChosen,
              ),
            ),
        ],
      ),
    );
  }

  /// [count] ô, thêm ô "Chụp ảnh" ở đầu khi chọn một ảnh.
  Widget _grid(int count, Widget Function(int index) cell) => GridView.builder(
    padding: EdgeInsets.fromLTRB(
      AppSpace.s1,
      AppSpace.s2,
      AppSpace.s1,
      AppSpace.s5 + MediaQuery.viewPaddingOf(context).bottom,
    ),
    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: 3,
      mainAxisSpacing: AppSpace.s1,
      crossAxisSpacing: AppSpace.s1,
    ),
    itemCount: count + _leading,
    itemBuilder: (_, index) => index < _leading ? CameraTile(onTap: _useCamera) : cell(index - _leading),
  );

  int get _leading => widget.multi == null ? 1 : 0;

  Widget _cell(PhotoGridState state, int index) {
    if (index < state.photos.length) {
      final photo = state.photos[index];
      return PhotoTile(
        key: ValueKey(photo.id),
        photo: photo,
        number: index + 1,
        order: _orderOf(photo),
        onTap: switch (widget.multi) {
          (:final limit, limitMessage: _) => () => _toggle(photo, limit),
          null => () => _pick(photo),
        },
      );
    }
    if (state.moreFailed) {
      return TextButton(
        onPressed: _loadMore,
        style: TextButton.styleFrom(
          backgroundColor: AppColors.surfaceVariant,
          foregroundColor: AppColors.primary,
          padding: const EdgeInsets.all(AppSpace.s1),
          shape: _tileShape,
          textStyle: AppTypography.label,
        ),
        child: Text(context.l10n.stateRetry, textAlign: TextAlign.center),
      );
    }
    return _NextPage(key: ValueKey(state.nextPage), onReached: _loadMore);
  }
}

final _tileShape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.sm));

/// Ô đầu lưới, đi theo luồng quyền máy ảnh của TASK-177.
class CameraTile extends StatelessWidget {
  const CameraTile({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: Material(
      color: AppColors.primaryContainer,
      shape: _tileShape,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.s1),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(AppIcons.camera, size: 28, color: AppColors.onPrimaryContainer),
              const SizedBox(height: AppSpace.s1),
              Text(
                context.l10n.avatarPickCamera,
                textAlign: TextAlign.center,
                style: AppTypography.bodySm.copyWith(color: AppColors.onPrimaryContainer, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Một ảnh trong lưới. Chưa có hoặc không đọc được ảnh nhỏ thì là ô xám, vẫn chạm được.
class PhotoTile extends ConsumerStatefulWidget {
  const PhotoTile({super.key, required this.photo, required this.number, required this.onTap, this.order});

  final LibraryPhoto photo;

  /// Thứ tự trong lưới, từ 1, cho trình đọc màn hình.
  final int number;
  final VoidCallback onTap;

  /// Thứ tự đã chọn, từ 1; `null` khi chưa chọn.
  final int? order;

  @override
  ConsumerState<PhotoTile> createState() => _PhotoTileState();
}

class _PhotoTileState extends ConsumerState<PhotoTile> {
  late final Future<Uint8List?> _thumbnail = _read();

  Future<Uint8List?> _read() {
    final cache = ref.read(photoCacheProvider)..hold();
    return ref.read(photoLibraryProvider).thumbnail(widget.photo).whenComplete(cache.release);
  }

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: switch (widget.order) {
      final order? => context.l10n.photoGridItemChosen(widget.number, order),
      null => context.l10n.photoGridItem(widget.number),
    },
    onTap: widget.onTap,
    excludeSemantics: true,
    child: Material(
      color: AppColors.surfaceVariant,
      shape: _tileShape,
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          FutureBuilder(
            future: _thumbnail,
            builder: (_, snapshot) => switch (snapshot.data) {
              final bytes? => Image.memory(
                bytes,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
              null => const SizedBox.shrink(),
            },
          ),
          if (widget.order case final order?) _ChosenMark(order),
          Material(type: MaterialType.transparency, child: InkWell(onTap: widget.onTap)),
        ],
      ),
    ),
  );
}

/// Viền và số thứ tự trên ảnh đang chọn.
class _ChosenMark extends StatelessWidget {
  const _ChosenMark(this.order);

  final int order;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      border: Border.all(color: AppColors.primary, width: 3),
      borderRadius: BorderRadius.circular(AppRadius.sm),
    ),
    child: Align(
      alignment: Alignment.topRight,
      child: Container(
        margin: const EdgeInsets.all(AppSpace.s2),
        width: 24,
        height: 24,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
        child: Text(
          '$order',
          textScaler: TextScaler.noScaling,
          style: AppTypography.label.copyWith(color: AppColors.onPrimary),
        ),
      ),
    ),
  );
}

class _Placeholder extends StatelessWidget {
  const _Placeholder();

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(color: AppColors.surfaceVariant, borderRadius: BorderRadius.circular(AppRadius.sm)),
  );
}

/// Ô cuối khi còn trang sau: cuộn tới gần là đọc. Khoá theo số trang để mỗi trang báo một lần, kể cả khi trang vừa đọc
/// không thêm được ảnh nào.
class _NextPage extends StatefulWidget {
  const _NextPage({super.key, required this.onReached});

  final VoidCallback onReached;

  @override
  State<_NextPage> createState() => _NextPageState();
}

class _NextPageState extends State<_NextPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onReached();
    });
  }

  @override
  Widget build(BuildContext context) => const _Placeholder();
}

class _LimitedLine extends StatelessWidget {
  const _LimitedLine({required this.total, required this.onSelectMore});

  final int total;
  final VoidCallback onSelectMore;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 0, AppSpace.s3, 0),
    child: Row(
      children: [
        Expanded(
          child: Text(
            context.l10n.photoGridLimited(total),
            style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
          ),
        ),
        const SizedBox(width: AppSpace.s2),
        TextButton(
          onPressed: onSelectMore,
          style: TextButton.styleFrom(
            minimumSize: const Size(AppSize.touchMin, AppSize.touchMin),
            foregroundColor: AppColors.primary,
            textStyle: AppTypography.bodySm.copyWith(fontWeight: FontWeight.w700),
          ),
          child: Text(context.l10n.photoGridSelectMore),
        ),
      ],
    ),
  );
}

class _ErrorLine extends StatelessWidget {
  const _ErrorLine(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, AppSpace.s1, 20, AppSpace.s1),
    child: Row(
      children: [
        ExcludeSemantics(child: Icon(AppIcons.warning, size: 20, color: AppColors.error)),
        const SizedBox(width: AppSpace.s2),
        Expanded(
          child: Semantics(
            liveRegion: true,
            child: Text(
              text,
              style: AppTypography.bodySm.copyWith(color: AppColors.error, fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ],
    ),
  );
}

/// Trạng thái rỗng và lỗi của lưới (`StateView` chỉ có một câu, một nút).
class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.title, required this.hint, required this.actions});

  final IconData icon;
  final String title;
  final String hint;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: AppColors.primaryContainer,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Icon(icon, size: 30, color: AppColors.primary),
          ),
          const SizedBox(height: AppSpace.s2),
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppTypography.body.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: AppSpace.s2),
          Text(
            hint,
            textAlign: TextAlign.center,
            style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppSpace.s4),
          for (final action in actions) Padding(padding: const EdgeInsets.only(bottom: AppSpace.s1), child: action),
        ],
      ),
    ),
  );
}
