import 'package:flutter/material.dart';

import '../../core/design_system/tokens/app_colors.dart';
import '../../core/design_system/tokens/app_icons.dart';
import '../../core/l10n/strings.dart';
import '../../core/theme/app_spacing.dart';
import '../../features/assistant/presentation/assistant_screen.dart';

/// La Cà nổi ở góc phải các tab cấp đầu, chạm mở Trợ lý RD-28 hỏi chung.
/// Đặt vào `floatingActionButton` cùng [location].
class AskLaCaButton extends StatelessWidget {
  const AskLaCaButton({super.key});

  static const FloatingActionButtonLocation location = _AboveBar();

  /// Phần La Cà nhô trên khối thanh dưới; màn cuộn chừa thêm đáy để không che nút của mục cuối.
  static const double clearance = 80;

  static const double _width = 72;

  /// Tỉ lệ ảnh gốc 204×233, đặt sẵn để nút không đổi cỡ khi ảnh tải xong.
  static const double _height = _width * 233 / 204;
  static const double _bubble = 28;

  @override
  Widget build(BuildContext context) {
    // Bàn phím mở thì nhường chỗ cho ô đang gõ.
    if (MediaQuery.viewInsetsOf(context).bottom > 0) return const SizedBox.shrink();
    void open() => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const AssistantScreen()));
    return Semantics(
      button: true,
      label: L10n.homeAskAi,
      onTap: open,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: open,
        behavior: HitTestBehavior.opaque,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: _bubble / 2),
              child: Image.asset('assets/mascot/la_ca_hi.png', width: _width, height: _height),
            ),
            Positioned(
              top: 0,
              right: 0,
              child: Container(
                width: _bubble,
                height: _bubble,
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
