import 'dart:math';

import 'package:flutter/material.dart';

import '../design_system/tokens/app_colors.dart';
import '../design_system/tokens/app_dimens.dart';
import '../l10n/l10n_context.dart';

/// Khung xương mặc định của ST-LOADING: 3 dải bo 8dp màu `surfaceVariant`, lấp lánh.
/// Màn có hình khối riêng truyền khung của mình vào `StateView` thay cho widget này.
class Skeleton extends StatefulWidget {
  const Skeleton({super.key});

  @override
  State<Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<Skeleton> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Hệ thống tắt hiệu ứng thì khung đứng yên (NFR-11).
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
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
      child: ExcludeSemantics(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final glow = 0.55 + 0.45 * (0.5 - 0.5 * cos(_controller.value * 2 * pi));
            return Padding(
              padding: const EdgeInsets.all(AppSize.layoutGutter),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < 3; i++) ...[
                    if (i > 0) const SizedBox(height: AppSpace.s3),
                    Container(
                      height: 72,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceVariant.withValues(alpha: glow),
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                    ),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
