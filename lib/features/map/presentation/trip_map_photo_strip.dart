import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_icons.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/theme/app_spacing.dart';
import '../domain/trip_map_photos.dart';
import '../state/trip_map_photos_controller.dart';

const double _photoWidth = 156;
const double _photoHeight = 104;
const double _photoGap = AppSpace.s2;

/// Chỗ dải ảnh thêm vào tấm dưới: khoảng cách trên cộng chiều cao ảnh.
const double tripMapPhotoStripHeight = AppSpace.s3 + _photoHeight;

/// Dải ảnh cuộn ngang của một nơi (RD-56, TASK-145). Không có ảnh, lỗi, mất mạng thì không vẽ gì.
class TripMapPhotoStrip extends ConsumerStatefulWidget {
  const TripMapPhotoStrip({super.key, required this.placeId, required this.placeName, required this.active});

  final String placeId;
  final String placeName;

  /// Thẻ này là nơi đang chọn. Chỉ nơi đang chọn mới gọi mạng; nơi vừa rời đi vẫn vẽ ảnh đã tải cho tới
  /// khi trượt khỏi màn.
  final bool active;

  @override
  ConsumerState<TripMapPhotoStrip> createState() => _TripMapPhotoStripState();
}

class _TripMapPhotoStripState extends ConsumerState<TripMapPhotoStrip> {
  late bool _wasActive = widget.active;

  @override
  void didUpdateWidget(TripMapPhotoStrip old) {
    super.didUpdateWidget(old);
    _wasActive = _wasActive || widget.active;
  }

  @override
  Widget build(BuildContext context) {
    if (!_wasActive) return const SizedBox.shrink();
    final photos = ref.watch(tripMapPhotosProvider(widget.placeId));
    final list = photos.value;
    if (list == null) return photos.hasError ? const SizedBox.shrink() : const _LoadingPhoto();
    if (list.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.s3),
      child: SizedBox(
        height: _photoHeight,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = list.length == 1 ? constraints.maxWidth - 2 * AppSpace.s4 : _photoWidth;
            return ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4),
              // Luôn nhận vuốt ngang, kể cả khi chỉ có một ảnh, để không rơi xuống bộ vuốt đổi nơi.
              physics: _SnapPhysics(
                step: width + _photoGap,
                parent: const AlwaysScrollableScrollPhysics(parent: ClampingScrollPhysics()),
              ),
              itemCount: list.length,
              separatorBuilder: (_, _) => const SizedBox(width: _photoGap),
              itemBuilder: (context, i) => Semantics(
                image: true,
                label: context.l10n.mapPhotoSemantics(i + 1, list.length, widget.placeName),
                child: _Photo(photo: list[i], width: width),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Khung tĩnh, không lấp lánh, trong lúc chờ danh sách ảnh.
class _LoadingPhoto extends StatelessWidget {
  const _LoadingPhoto();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AppSpace.s3, left: AppSpace.s4),
    child: Align(
      alignment: Alignment.centerLeft,
      child: Semantics(
        label: context.l10n.mapPhotosLoading,
        child: const _Frame(key: ValueKey('trip-map-photo-loading'), width: _photoWidth),
      ),
    ),
  );
}

class _Frame extends StatelessWidget {
  const _Frame({super.key, required this.width, this.child});

  final double width;
  final Widget? child;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: _photoHeight,
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(color: AppColors.surfaceVariant, borderRadius: BorderRadius.circular(AppRadius.md)),
    child: child,
  );
}

class _Photo extends StatelessWidget {
  const _Photo({required this.photo, required this.width});

  final MapPhoto photo;
  final double width;

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.disableAnimationsOf(context);
    return _Frame(
      width: width,
      child: Image.network(
        photo.url.toString(),
        width: width,
        height: _photoHeight,
        fit: BoxFit.cover,
        cacheWidth: (width * MediaQuery.devicePixelRatioOf(context)).round(),
        excludeFromSemantics: true,
        // Bắt buộc có: thiếu thì lỗi tải ảnh, có chứa URL ký, rơi vào nhật ký gỡ lỗi.
        errorBuilder: (_, _, _) => Center(child: Icon(AppIcons.image, color: AppColors.textMuted)),
        frameBuilder: (_, child, frame, loadedAtOnce) => loadedAtOnce || reduce
            ? child
            : AnimatedOpacity(
                opacity: frame == null ? 0 : 1,
                duration: AppMotion.base,
                curve: AppMotion.easeStandard,
                child: child,
              ),
      ),
    );
  }
}

/// Thả tay thì dừng khớp mép ảnh. Điểm cuối là hết dải, vì chiều dài cuộn không chia hết cho bước.
class _SnapPhysics extends ScrollPhysics {
  const _SnapPhysics({required this.step, super.parent});

  final double step;

  @override
  _SnapPhysics applyTo(ScrollPhysics? ancestor) => _SnapPhysics(step: step, parent: buildParent(ancestor));

  @override
  Simulation? createBallisticSimulation(ScrollMetrics position, double velocity) {
    if (position.outOfRange || position.maxScrollExtent <= 0) {
      return super.createBallisticSimulation(position, velocity);
    }
    final tolerance = toleranceFor(position);
    var page = position.pixels / step;
    if (velocity < -tolerance.velocity) {
      page -= 0.5;
    } else if (velocity > tolerance.velocity) {
      page += 0.5;
    }
    final max = position.maxScrollExtent;
    var target = (page.roundToDouble() * step).clamp(position.minScrollExtent, max);
    // Cuối dải cũng là điểm dừng: gần cuối hơn thì dừng ở cuối, không bật ngược về mép ảnh trước.
    final aimed = page * step;
    if ((max - aimed).abs() < (target - aimed).abs()) target = max;
    if ((target - position.pixels).abs() < tolerance.distance) return null;
    return ScrollSpringSimulation(spring, position.pixels, target, velocity, tolerance: tolerance);
  }

  @override
  bool get allowImplicitScrolling => false;
}
