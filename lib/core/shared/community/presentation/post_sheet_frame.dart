import 'package:flutter/material.dart';

import '../../../design_system/tokens/app_colors.dart';
import '../../../design_system/tokens/app_dimens.dart';
import '../../../design_system/tokens/app_icons.dart';
import '../../../design_system/tokens/app_overlay.dart';
import '../../../design_system/tokens/app_typography.dart';
import '../../../l10n/l10n_context.dart';
import '../../../widgets/app_widgets.dart';

/// Mở một tấm có khung [PostSheetFrame]. Không dùng `showAppSheet`: nó đọc bàn phím theo context nơi gọi.
Future<T?> showPostSheet<T>(BuildContext context, {required WidgetBuilder builder}) => showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppOverlay.transparent,
      elevation: 0,
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(sheetContext).bottom),
        // Đã chừa chỗ cho bàn phím ở đây, bên trong không chừa thêm.
        child: MediaQuery.removeViewInsets(context: sheetContext, removeBottom: true, child: Builder(builder: builder)),
      ),
    );

/// Tấm có `ScaffoldMessenger` riêng, nếu không snackbar nằm ở màn dưới, sau lớp mờ, không bấm được.
/// [footer] dính đáy và snackbar hiện phía trên nó.
class PostSheetFrame extends StatelessWidget {
  const PostSheetFrame({super.key, required this.builder, this.footer});

  final Widget Function(BuildContext context, double maxHeight) builder;
  final Widget? footer;

  @override
  Widget build(BuildContext context) => ScaffoldMessenger(
        child: Scaffold(
          backgroundColor: AppOverlay.transparent,
          resizeToAvoidBottomInset: false,
          bottomNavigationBar: footer,
          body: LayoutBuilder(
            builder: (context, constraints) => Stack(
              children: [
                // Khung phủ cả màn nên tự đóng khi chạm ra ngoài.
                Positioned.fill(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    excludeFromSemantics: true,
                    onTap: () => Navigator.of(context).maybePop(),
                  ),
                ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Material(
                    color: AppColors.surface,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
                    clipBehavior: Clip.antiAlias,
                    child: builder(context, constraints.maxHeight),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}

/// Hàng tiêu đề của tấm chọn: tên, dòng phụ, nút đóng.
class PostSheetHeader extends StatelessWidget {
  const PostSheetHeader({super.key, required this.title, this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(AppSpace.s4 + AppSpace.s1, AppSpace.s3, AppSpace.s2, AppSpace.s1),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(title, style: AppTypography.titleSm.copyWith(color: AppColors.textPrimary)),
                  if (subtitle != null)
                    Text(subtitle!, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
                ],
              ),
            ),
            AppIconButton(icon: AppIcons.x, label: context.l10n.postClose, onPressed: () => Navigator.of(context).pop()),
          ],
        ),
      );
}
