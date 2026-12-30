import 'package:flutter/material.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_overlay.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/app_spacing.dart' show AppShadows;
import '../../../../core/widgets/app_mascot.dart';

/// La Cà ở góc dưới phải của RD-31 khi mở từ chat, kèm bong bóng nhắc xem lại (TASK-210 FR-T210-4). Bong bóng ẩn khi
/// chạm vào nó hoặc khi có tấm, màn nào mở đè lên (bắt đầu sửa), và không hiện lại; hình không nhận chạm.
class LaCaPrefilledHint extends StatefulWidget {
  const LaCaPrefilledHint({super.key});

  static const double mascotWidth = 64;

  /// Khoảng danh sách phải chừa thêm ở đáy để cuộn được dòng cuối ra khỏi hình.
  static const double clearance = mascotWidth * 320 / 280 + AppSpace.s4 * 2;

  @override
  State<LaCaPrefilledHint> createState() => _LaCaPrefilledHintState();
}

class _LaCaPrefilledHintState extends State<LaCaPrefilledHint> {
  bool _showBubble = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (ModalRoute.isCurrentOf(context) == false) _showBubble = false;
  }

  void _hide() => setState(() => _showBubble = false);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    // Vị trí nổi của Scaffold chỉ chừa lề bên phải.
    constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width - AppSpace.s4 * 2),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (_showBubble) ...[
          Flexible(child: _Bubble(onTap: _hide)),
          const SizedBox(width: AppSpace.s2),
        ],
        const IgnorePointer(
          child: ExcludeSemantics(
            child: AppMascot(key: ValueKey('la-ca-prefilled-mascot'), size: LaCaPrefilledHint.mascotWidth),
          ),
        ),
      ],
    ),
  );
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppRadius.md);
    return Semantics(
      key: const ValueKey('la-ca-prefilled-bubble'),
      container: true,
      liveRegion: true,
      child: DecoratedBox(
        // Không dùng `surface`: bong bóng nằm đè lên thẻ thông tin cũng màu đó nên sẽ chìm.
        decoration: BoxDecoration(color: AppColors.primaryContainer, borderRadius: radius, boxShadow: AppShadows.card),
        child: Material(
          color: AppOverlay.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: radius,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AppSize.touchMin),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4, vertical: AppSpace.s3),
                child: Text(
                  context.l10n.tripPrefilledByLaCa,
                  style: AppTypography.bodySm.copyWith(color: AppColors.textPrimary),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
