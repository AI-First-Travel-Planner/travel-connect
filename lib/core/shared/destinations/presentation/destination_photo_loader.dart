import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../design_system/tokens/app_colors.dart';
import '../../../models/models.dart';
import '../state/destination_photos_provider.dart';

/// Ảnh lớn là một ảnh trong `photos`, ảnh nhỏ là `coverPhoto`.
enum DestinationPhotoKind { large, cover }

/// Ảnh máy chủ đã tải và giải mã xong: [image] để vẽ, [photo] để ghi công. [provider] cho nơi tự cắt ảnh (`PlaceImage`).
class LoadedDestinationPhoto {
  const LoadedDestinationPhoto._(this.photo, this.provider, this.image);

  final DestinationPhoto photo;
  final ImageProvider provider;
  final Widget image;
}

/// Tải ảnh điểm đến từ máy chủ (TASK-180). [builder] nhận `null` cho tới khi ảnh tải xong, và mãi `null` khi không có
/// ảnh hoặc tải lỗi: nơi gọi vẽ ảnh đóng gói, không có nút ⓘ, nên không bao giờ ghi công nhầm.
class DestinationPhotoLoader extends ConsumerWidget {
  const DestinationPhotoLoader({
    super.key,
    required this.destinationId,
    required this.name,
    required this.kind,
    this.index = 0,
    required this.frame,
    required this.builder,
  });

  final String? destinationId;
  final String name;
  final DestinationPhotoKind kind;

  /// Vị trí trong `photos`, chỉ dùng với [DestinationPhotoKind.large].
  final int index;

  /// Cỡ khung vẽ ảnh, để giải mã vừa đủ.
  final Size frame;
  final Widget Function(BuildContext context, LoadedDestinationPhoto? loaded) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = ref.watch(destinationPhotosProvider).value ?? const <Destination>[];
    final place = destinationWithPhotos(all, id: destinationId, name: name);
    final photo = switch (kind) {
      DestinationPhotoKind.large => place?.photos.elementAtOrNull(index),
      DestinationPhotoKind.cover => place?.coverPhoto,
    };
    return ServerPhotoLoader(photo: photo, frame: frame, builder: builder);
  }
}

/// Tải [photo] mà máy chủ gửi kèm. [builder] nhận `null` như ở [DestinationPhotoLoader].
class ServerPhotoLoader extends StatelessWidget {
  const ServerPhotoLoader({super.key, required this.photo, required this.frame, required this.builder});

  final DestinationPhoto? photo;

  /// Cỡ khung vẽ ảnh, để giải mã vừa đủ.
  final Size frame;
  final Widget Function(BuildContext context, LoadedDestinationPhoto? loaded) builder;

  @override
  Widget build(BuildContext context) {
    final photo = this.photo;
    final provider = photo == null
        ? null
        : destinationPhotoProvider(photo, frame: frame, devicePixelRatio: MediaQuery.devicePixelRatioOf(context));
    return _WhenLoaded(
      provider: provider,
      builder: (context, ready) => builder(
        context,
        !ready
            ? null
            : LoadedDestinationPhoto._(
                photo!,
                provider!,
                Image(
                  image: provider,
                  fit: BoxFit.cover,
                  excludeFromSemantics: true,
                  // Bắt buộc có: thiếu thì lỗi tải lại, có chứa URL ký, rơi vào nhật ký gỡ lỗi. Không về ảnh đóng gói
                  // vì nút ⓘ đang ghi công ảnh máy chủ.
                  errorBuilder: (_, _, _) => ColoredBox(color: AppColors.surfaceVariant),
                ),
              ),
      ),
    );
  }
}

/// Bề rộng giải mã đủ phủ [frame], làm tròn lên bội của 640 để các màn dùng chung ảnh đã tải, không vượt bề rộng ảnh.
ResizeImage destinationPhotoProvider(DestinationPhoto photo, {required Size frame, required double devicePixelRatio}) {
  const step = 640;
  final cover = max(frame.width, frame.height * photo.width / photo.height) * devicePixelRatio;
  return ResizeImage(
    NetworkImage(photo.url.toString()),
    width: min((cover.ceil() / step).ceil() * step, photo.width),
  );
}

/// Nghe [provider] và báo `ready` khi ảnh đã giải mã. Ảnh còn trong bộ đệm thì `ready` ngay ở khung hình đầu.
class _WhenLoaded extends StatefulWidget {
  const _WhenLoaded({required this.provider, required this.builder});

  final ImageProvider? provider;
  final Widget Function(BuildContext context, bool ready) builder;

  @override
  State<_WhenLoaded> createState() => _WhenLoadedState();
}

class _WhenLoadedState extends State<_WhenLoaded> {
  // Giữ `onError`: lỗi tải mà không ai nghe thì vào nhật ký gỡ lỗi, kèm URL ký. Tải lỗi thì vẫn chưa `ready`.
  late final _listener = ImageStreamListener(_onImage, onError: (_, _) {});
  ImageStream? _stream;
  bool _ready = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _resolve();
  }

  @override
  void didUpdateWidget(_WhenLoaded old) {
    super.didUpdateWidget(old);
    if (old.provider != widget.provider) _resolve();
  }

  void _resolve() {
    final stream = widget.provider?.resolve(createLocalImageConfiguration(context));
    if (stream?.key == _stream?.key) return;
    _stream?.removeListener(_listener);
    _ready = false;
    _stream = stream?..addListener(_listener);
  }

  void _onImage(ImageInfo info, bool synchronousCall) {
    info.dispose();
    if (_ready) return;
    _ready = true;
    // Gọi đồng bộ là đang trong `_resolve`, `build` chạy ngay sau đó.
    if (!synchronousCall) setState(() {});
  }

  @override
  void dispose() {
    _stream?.removeListener(_listener);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _ready);
}
