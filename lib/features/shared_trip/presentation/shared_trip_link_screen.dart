import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_icons.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/async_state_view.dart';
import '../../../core/widgets/state_view.dart';
import '../state/shared_trip_controller.dart';
import 'shared_trip_screen.dart';

/// Mở chuyến từ link chia sẻ (RD-10, trạng thái "Mở từ link"): đổi link thành chuyến rồi hiện RD-10 ngay trong màn này.
class SharedTripLinkScreen extends ConsumerWidget {
  const SharedTripLinkScreen({super.key, required this.link});

  final SharedTripLink link;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(sharedTripLinkProvider(link));
    if (value.value case final sharedTripId?) return SharedTripScreen(sharedTripId: sharedTripId);

    final l10n = context.l10n;
    void close() => Navigator.of(context).maybePop();
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpace.s2),
              child: Align(
                alignment: Alignment.centerLeft,
                child: AppIconButton(icon: AppIcons.arrowLeft, label: l10n.sharedTripBack, onPressed: close),
              ),
            ),
            Expanded(
              child: isSharedTripGone(value.error)
                  // Một câu cho mọi lý do, để không lộ chuyến còn hay đã bị chặn (FR-T195-5).
                  ? StateView.empty(
                      message: L10n.shareLinkGone,
                      detail: l10n.sharedTripLinkGoneDetail,
                      actionLabel: l10n.sharedTripClose,
                      onAction: close,
                    )
                  : AsyncStateView<String>(
                      value: value,
                      data: (_) => const SizedBox.shrink(),
                      isEmpty: (_) => false,
                      onRetry: () => ref.invalidate(sharedTripLinkProvider(link)),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
