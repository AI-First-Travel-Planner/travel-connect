import 'package:flutter/material.dart';

import '../design_system/tokens/app_colors.dart';
import '../design_system/tokens/app_dimens.dart';
import '../l10n/l10n_context.dart';

// Một nhịp lấp lánh đi từ mờ sang đậm rồi về mờ mất 1400 ms; mỗi chiều 700 ms.
const Duration _pulseHalfPeriod = Duration(milliseconds: 700);
const double _minGlow = 0.55;
const double _maxGlow = 1.0;
const int _blockCount = 3;
const double _blockHeight = 72;

/// Khung xương mặc định của ST-LOADING: 3 dải bo 8dp màu `surfaceVariant`, lấp lánh.
/// Màn có hình khối riêng truyền khung của mình vào `StateView` thay cho widget này.
class Skeleton extends StatefulWidget {
  const Skeleton({super.key});

  @override
  State<Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<Skeleton> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this, duration: _pulseHalfPeriod);
  late final Animation<double> _glow = Tween<double>(begin: _minGlow, end: _maxGlow)
      .animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOutSine));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Hệ thống tắt hiệu ứng thì khung đứng yên ở độ mờ thấp nhất (NFR-11), không dừng giữa chừng.
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller
        ..stop()
        ..value = 0;
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: context.l10n.stateLoading,
      container: true,
      liveRegion: true,
      child: ExcludeSemantics(
        // Chỉ độ mờ đổi theo từng khung hình; cây khối dựng một lần (const) và nằm trong lớp vẽ riêng.
        child: RepaintBoundary(
          child: FadeTransition(opacity: _glow, child: const _SkeletonBlocks()),
        ),
      ),
    );
  }
}

class _SkeletonBlocks extends StatelessWidget {
  const _SkeletonBlocks();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSize.layoutGutter),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < _blockCount; i++) ...[
            if (i > 0) const SizedBox(height: AppSpace.s3),
            DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: const SizedBox(height: _blockHeight),
            ),
          ],
        ],
      ),
    );
  }
}
