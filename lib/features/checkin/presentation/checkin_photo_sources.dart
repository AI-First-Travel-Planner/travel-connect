import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/l10n_context.dart';
import '../../../core/media/image_source_client.dart';
import '../../../core/media/photo_library.dart';
import '../../../core/shared/media/presentation/media_permission_sheet.dart';
import '../../../core/shared/media/presentation/photo_grid_sheet.dart';

enum CheckinSourceProblem { cameraDenied, cannotOpen }

/// Ảnh người dùng vừa chụp hoặc chọn. [paths] là tệp gốc còn EXIF, rỗng khi người dùng đổi ý hoặc có [problem].
class CheckinPicked {
  const CheckinPicked(this.paths, {this.problem, this._cache});

  static const none = CheckinPicked([]);

  final List<String> paths;
  final CheckinSourceProblem? problem;
  final PhotoCache? _cache;

  /// Gọi đúng một lần khi đã làm sạch xong [paths], hoặc không dùng tới: dọn bản chép ảnh gốc của lưới ảnh. Tệp do máy
  /// ảnh hoặc trình chọn của Android trả về còn nằm trong cache của app, chưa có chỗ dọn (có từ TASK-151).
  void done() => _cache
    ?..clear()
    ..release();
}

/// Chụp một ảnh bằng máy ảnh của điện thoại; chưa có quyền thì giải thích trước (NFR-06, TASK-177).
Future<CheckinPicked> takeCheckinPhoto(BuildContext context, WidgetRef ref) async {
  final source = ref.read(imageSourceClientProvider);
  final hasPermission = await source.hasCameraPermission();
  if (!context.mounted) return CheckinPicked.none;
  return _take(context, source, hasPermission: hasPermission);
}

/// Chọn tới [limit] ảnh: ở lưới ảnh khi được xem ảnh trong máy, không thì ở trình chọn của Android. Đã từ chối quyền thì
/// không hỏi lại (TASK-178).
Future<CheckinPicked> pickCheckinPhotos(BuildContext context, WidgetRef ref, {required int limit}) async {
  final library = ref.read(photoLibraryProvider);
  final source = ref.read(imageSourceClientProvider);
  final cache = ref.read(photoCacheProvider);

  var access = await library.access();
  if (!context.mounted) return CheckinPicked.none;
  if (access == PhotoAccess.notAsked) {
    final answer = await showPhotosPermissionSheet(context);
    if (answer == null) return CheckinPicked.none;
    if (answer == PermissionAnswer.proceed) access = await library.request();
    if (!context.mounted) return CheckinPicked.none;
  }
  if (!access.canRead) return _pickWithSystem(source, limit);

  final l10n = context.l10n;
  final result = await showPhotoMultiGridSheet(
    context,
    emptyHint: l10n.checkinGridEmptyHint,
    limit: limit,
    limitMessage: l10n.checkinPhotosMax,
  );
  switch (result) {
    case PhotoMultiPicked(:final paths):
      return CheckinPicked(paths, cache: cache);
    case PhotoMultiCamera(:final hasPermission):
      return context.mounted ? _take(context, source, hasPermission: hasPermission) : CheckinPicked.none;
    case PhotoMultiSystemPicker():
      return _pickWithSystem(source, limit);
    case null:
      return CheckinPicked.none;
  }
}

Future<CheckinPicked> _take(BuildContext context, ImageSourceClient source, {required bool hasPermission}) async {
  if (!hasPermission && await showCameraPermissionSheet(context) != PermissionAnswer.proceed) return CheckinPicked.none;
  return switch (await source.pick(ImageOrigin.camera)) {
    ImagePicked(:final path) => CheckinPicked([path]),
    ImagePickCancelled() => CheckinPicked.none,
    ImagePickDenied() => const CheckinPicked([], problem: CheckinSourceProblem.cameraDenied),
    ImagePickFailed() => const CheckinPicked([], problem: CheckinSourceProblem.cannotOpen),
  };
}

Future<CheckinPicked> _pickWithSystem(ImageSourceClient source, int limit) async =>
    switch (await source.pickMany(limit: limit)) {
      final paths? => CheckinPicked(paths),
      null => const CheckinPicked([], problem: CheckinSourceProblem.cannotOpen),
    };
