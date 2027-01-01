import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../design_system/tokens/app_colors.dart';
import '../../../design_system/tokens/app_dimens.dart';
import '../../../models/models.dart';
import '../../../widgets/place_image.dart';
import '../../destinations/presentation/destination_photo_loader.dart';
import '../../destinations/state/destination_photos_provider.dart';
import '../../photos/photo_info_sheet.dart';
import '../domain/community_models.dart';
import 'community_widgets.dart';
import 'trip_photo_pages.dart';

/// Khung thay ảnh khi nơi đó chưa có ảnh nào.
class NoTripPhoto extends StatelessWidget {
  const NoTripPhoto({super.key});

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: AppColors.surfaceVariant,
    child: Center(child: Icon(Icons.landscape_outlined, color: AppColors.primary)),
  );
}

Widget _bundledPhoto(String place) => switch (PlaceImage.photoKeyOf(place)) {
  final key? => PlacePhoto(name: key),
  null => const NoTripPhoto(),
};

/// Một trang trong băng ảnh của chuyến chia sẻ: ảnh máy chủ kèm nút thông tin ảnh, chưa có thì ảnh đóng gói. Nút đi cùng
/// ảnh khi vuốt nên luôn ghi công đúng ảnh.
class TripPhoto extends StatelessWidget {
  const TripPhoto({
    super.key,
    required this.page,
    required this.height,
    this.infoInset = const EdgeInsets.all(AppSpace.s1),
    this.wrap,
  });

  final TripPhotoPage page;
  final double height;

  /// Khoảng cách từ góc trên phải của ảnh tới nút thông tin ảnh.
  final EdgeInsets infoInset;

  /// Bọc riêng phần ảnh (vd vùng chạm), không gồm nút thông tin ảnh.
  final Widget Function(Widget image)? wrap;

  @override
  Widget build(BuildContext context) {
    final (:destinationId, :name, :index) = page;
    return DestinationPhotoLoader(
      destinationId: destinationId,
      name: name,
      kind: DestinationPhotoKind.large,
      index: index,
      frame: Size(MediaQuery.sizeOf(context).width, height),
      builder: (_, loaded) {
        final image = loaded?.image ?? _bundledPhoto(name);
        return Stack(
          fit: StackFit.expand,
          children: [
            wrap?.call(image) ?? image,
            if (loaded != null)
              Positioned(
                top: infoInset.top,
                right: infoInset.right,
                child: PhotoInfoButton(photo: loaded.photo, placeName: name),
              ),
          ],
        );
      },
    );
  }
}

/// Ảnh nhỏ của chuyến chia sẻ: ảnh riêng của chuyến, không có thì ảnh thu nhỏ của điểm đến đầu (BUG-053). [builder] nhận
/// `null` khi không có ảnh nào, để nơi gọi dùng bố cục không ảnh.
class TripCover extends ConsumerWidget {
  const TripCover({
    super.key,
    required this.trip,
    required this.size,
    required this.radius,
    this.isInfoButton = false,
    required this.builder,
  });

  final SharedTripSummary trip;
  final Size size;
  final double radius;

  /// `true`: cả ảnh là nút thông tin ảnh. `false`: nút ở góc trên phải, phần còn lại để nơi gọi nhận chạm.
  final bool isInfoButton;
  final Widget Function(BuildContext context, Widget? cover) builder;

  Widget _frame(Widget child) => ClipRRect(
    borderRadius: BorderRadius.circular(radius),
    child: SizedBox.fromSize(size: size, child: child),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (trip.photos.firstOrNull case final photo?) {
      return builder(context, _frame(ExcludeSemantics(child: CommunityImage(photo: photo))));
    }
    final name = trip.destinationNames.firstOrNull;
    if (name == null) return builder(context, null);
    final id = trip.destinationIds.firstOrNull;
    final catalog = ref.watch(destinationPhotosProvider).value ?? const <Destination>[];
    final hasPhoto =
        PlaceImage.photoKeyOf(name) != null || destinationWithPhotos(catalog, id: id, name: name)?.coverPhoto != null;
    if (!hasPhoto) return builder(context, null);
    return builder(
      context,
      DestinationPhotoLoader(
        destinationId: id,
        name: name,
        kind: DestinationPhotoKind.cover,
        frame: size,
        builder: (_, loaded) {
          final image = ExcludeSemantics(child: loaded?.image ?? _bundledPhoto(name));
          if (loaded == null) return _frame(image);
          if (isInfoButton) return PhotoInfoButton.thumb(photo: loaded.photo, placeName: name, child: _frame(image));
          return _frame(
            Stack(
              fit: StackFit.expand,
              children: [
                image,
                Align(
                  alignment: Alignment.topRight,
                  child: PhotoInfoButton(photo: loaded.photo, placeName: name),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
