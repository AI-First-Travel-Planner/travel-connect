import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/l10n_context.dart';
import '../../core/shared/community/domain/community_models.dart' show PostVisibility;
import '../../features/checkin/presentation/checkin_flow.dart';
import '../../features/checkin/state/checkin_form_controller.dart' show CheckinPosted;
import '../../features/post/presentation/post_screen.dart';
import '../../features/share/state/trip_share_controller.dart' show shareLevelsEnabledProvider;
import '../../features/trip_collab/presentation/join_trip_screen.dart';
import '../../features/trip_create/presentation/trip_info_screen.dart';
import 'app_bottom_nav.dart';
import 'quick_action_menu.dart';

/// Mở luồng check-in RD-50; đăng xong thì mở bài vừa đăng ở RD-09 kèm câu báo (TASK-192).
Future<void> openCheckinFlow(BuildContext context) async {
  final canPostPublicly = ProviderScope.containerOf(context, listen: false).read(shareLevelsEnabledProvider);
  final posted = await Navigator.of(context).push<CheckinPosted>(
    MaterialPageRoute(builder: (_) => CheckinFlow(canPostPublicly: canPostPublicly)),
  );
  if (posted == null || !context.mounted) return;
  final l10n = context.l10n;
  await Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => PostScreen(
        postId: posted.postId,
        notice: posted.visibility == PostVisibility.private ? l10n.checkinSaved : l10n.checkinPosted,
      ),
    ),
  );
}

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
      case QuickAction.checkIn:
        await openCheckinFlow(context);
      case QuickAction.joinTrip:
        Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const JoinTripScreen()));
      // Chưa có màn, menu không cho chọn.
      case QuickAction.addExpense || null:
        break;
    }
  }

  @override
  Widget build(BuildContext context) =>
      AppBottomNav(index: widget.index, onSelect: widget.onSelect, onCreate: _openMenu, discKey: _discKey);
}
