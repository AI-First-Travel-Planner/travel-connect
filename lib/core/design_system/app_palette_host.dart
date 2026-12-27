import 'package:flutter/widgets.dart';

import 'tokens/app_colors.dart';

/// Áp bảng màu sáng/tối cho `AppColors`.
///
/// `AppColors` là bảng tĩnh, widget con không tự dựng lại khi nó đổi; nên khi
/// đổi bảng, host đánh dấu mọi phần tử bên dưới cần dựng lại, kể cả màn nằm
/// dưới ngăn xếp và widget `const` (BUG-030).
class AppPaletteHost extends StatefulWidget {
  const AppPaletteHost({super.key, required this.brightness, required this.child});

  final Brightness brightness;
  final Widget child;

  @override
  State<AppPaletteHost> createState() => _AppPaletteHostState();
}

class _AppPaletteHostState extends State<AppPaletteHost> {
  @override
  void initState() {
    super.initState();
    AppColors.apply(widget.brightness);
  }

  @override
  void didUpdateWidget(AppPaletteHost oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.brightness == widget.brightness) return;
    AppColors.apply(widget.brightness);
    (context as Element).visitChildren(_rebuild);
  }

  static void _rebuild(Element element) {
    element.markNeedsBuild();
    element.visitChildren(_rebuild);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
