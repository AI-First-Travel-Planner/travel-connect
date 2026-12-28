import 'package:flutter/material.dart';

import '../../features/trip_create/presentation/trip_info_screen.dart';
import 'app_bottom_nav.dart';
import 'quick_action_menu.dart';

/// Thanh dưới của các tab cấp đầu: [AppBottomNav] kèm menu làm nhanh ở nút giữa.
class AppTabBar extends StatefulWidget {
  const AppTabBar({super.key, required this.index, required this.onSelect});

  final int index;
  final ValueChanged<int> onSelect;

  @override
  State<AppTabBar> createState() => _AppTabBarState();
}

class _AppTabBarState extends State<AppTabBar> {
  final _discKey = GlobalKey();

  Future<void> _openMenu() async {
    // Ô nhập còn giữ focus thì đóng menu sẽ bật lại bàn phím.
    FocusManager.instance.primaryFocus?.unfocus();
    // Đo chỗ thật của nút vì thanh cao lên theo cỡ chữ và vùng cử chỉ hệ thống.
    final disc = _discKey.currentContext!.findRenderObject()! as RenderBox;
    final bottom = disc.localToGlobal(Offset(0, disc.size.height)).dy;
    final action = await showQuickActionMenu(
      context,
      discBottom: MediaQuery.sizeOf(context).height - bottom,
      discSize: disc.size.height,
    );
    if (!mounted) return;
    switch (action) {
      case QuickAction.createTrip:
        Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const TripInfoScreen()));
      // Chưa có màn, menu không cho chọn.
      case QuickAction.checkIn || QuickAction.addExpense || QuickAction.joinTrip || null:
        break;
    }
  }

  @override
  Widget build(BuildContext context) =>
      AppBottomNav(index: widget.index, onSelect: widget.onSelect, onCreate: _openMenu, discKey: _discKey);
}
