import 'package:flutter/material.dart';

import '../../core/design_system/tokens/app_colors.dart';
import '../../core/design_system/tokens/app_icons.dart';
import '../../core/l10n/strings.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_mascot.dart';
import '../../features/assistant/presentation/assistant_screen.dart';

/// La Cà nổi ở góc phải các tab cấp đầu, chạm mở Trợ lý RD-28 hỏi chung.
/// Đặt vào `floatingActionButton` cùng [location].
class AskLaCaButton extends StatefulWidget {
  const AskLaCaButton({super.key});

  static const FloatingActionButtonLocation location = _AboveBar();

  /// Phần La Cà nhô trên khối thanh dưới; màn cuộn chừa thêm đáy để không che nút của mục cuối.
  static const double clearance = 80;

  static const double _width = 72;

  static const double _bubble = 28;

  /// Chừa bên phải La Cà để bong bóng không che sừng lúc nhún lên mà vẫn nằm trong vùng chạm.
  static const double _bubbleOut = 8;

  @override
  State<AskLaCaButton> createState() => _AskLaCaButtonState();
}

class _AskLaCaButtonState extends State<AskLaCaButton> with SingleTickerProviderStateMixin {
  static const double _jumpHeight = 10;

  late final AnimationController _jump = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 260),
    reverseDuration: AppMotion.base,
  );

  /// Lún xuống lấy đà rồi bật lên.
  late final Animation<double> _squash = TweenSequence<double>([
    TweenSequenceItem(tween: Tween<double>(begin: 1, end: 0.92).chain(CurveTween(curve: Curves.easeInOut)), weight: 35),
    TweenSequenceItem(tween: Tween<double>(begin: 0.92, end: 1.04).chain(CurveTween(curve: Curves.easeInOut)), weight: 65),
  ]).animate(_jump);
  late final Animation<double> _rise = CurvedAnimation(parent: _jump, curve: const Interval(0.35, 1, curve: Curves.easeOut));

  bool _opening = false;

  @override
  void dispose() {
    _jump.dispose();
    super.dispose();
  }

  Future<void> _open() async {
    if (_opening) return;
    _opening = true;
    if (!MediaQuery.disableAnimationsOf(context)) await _jump.forward();
    if (!mounted) return;
    // Trong lúc bật lên, người dùng có thể đã đổi tab hoặc quay lại.
    if (!(ModalRoute.of(context)?.isCurrent ?? true)) {
      _jump.reverse();
      _opening = false;
      return;
    }
    final closed = Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const AssistantScreen()));
    _jump.reverse();
    await closed;
    _opening = false;
  }

  @override
  Widget build(BuildContext context) {
    // Bàn phím mở thì nhường chỗ cho ô đang gõ.
    if (MediaQuery.viewInsetsOf(context).bottom > 0) return const SizedBox.shrink();
    return Semantics(
      button: true,
      label: L10n.homeAskAi,
      onTap: _open,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: _open,
        behavior: HitTestBehavior.opaque,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: AskLaCaButton._bubble / 2, right: AskLaCaButton._bubbleOut),
              child: AnimatedBuilder(
                animation: _jump,
                builder: (_, child) => Transform.translate(
                  offset: Offset(0, -_jumpHeight * _rise.value),
                  child: Transform.scale(scaleY: _squash.value, alignment: Alignment.bottomCenter, child: child),
                ),
                child: const AppMascot(size: AskLaCaButton._width, motion: MascotMotion.lively),
              ),
            ),
            Positioned(
              top: 0,
              right: 0,
              child: Container(
                width: AskLaCaButton._bubble,
                height: AskLaCaButton._bubble,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.surface, width: 2),
                  boxShadow: AppShadows.card,
                ),
                child: Icon(AppIcons.chatCircle, size: 16, color: AppColors.onPrimary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Góc phải, hạ vào phần mờ phía trên thanh dưới để đứng sát thanh. Có snackbar thì theo vị trí chuẩn.
class _AboveBar extends StandardFabLocation with FabEndOffsetX, FabFloatOffsetY {
  const _AboveBar();

  static const double _drop = 40;

  @override
  double getOffsetY(ScaffoldPrelayoutGeometry scaffoldGeometry, double adjustment) {
    final y = super.getOffsetY(scaffoldGeometry, adjustment);
    // Giảm dần theo snackbar đang trượt lên để La Cà không nhảy giật.
    return y + (_drop - scaffoldGeometry.snackBarSize.height).clamp(0, _drop);
  }
}
