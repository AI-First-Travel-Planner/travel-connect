import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../design_system/tokens/app_colors.dart';
import '../../../design_system/tokens/app_dimens.dart';
import '../../../design_system/tokens/app_typography.dart';
import '../../../l10n/l10n_context.dart';

/// Đang xem lưới (`true`) hay xem khung ở RD-36, RD-08. Dùng chung hai màn, nhớ tới khi tắt app.
final profileGridProvider = NotifierProvider<ProfileGrid, bool>(ProfileGrid.new);

class ProfileGrid extends Notifier<bool> {
  @override
  bool build() => false;

  void show(bool grid) => state = grid;
}

/// Hàng thẻ Tất cả, Check-in, Chuyến đi; bên phải là hai nút xem lưới, xem khung.
class ProfileTabs extends ConsumerWidget {
  const ProfileTabs({super.key, required this.labels, required this.selected, required this.onSelected});

  final List<String> labels;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final grid = ref.watch(profileGridProvider);
    final show = ref.read(profileGridProvider.notifier).show;
    // Ghim đầu màn ở RD-08 nên cần nền đặc; chữ to thì vuốt ngang.
    final background = Theme.of(context).scaffoldBackgroundColor;
    return ColoredBox(
      color: background,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(0, AppSpace.s4, AppSpace.s1, AppSpace.s2),
        child: Row(
          children: [
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.only(left: AppSpace.s5, right: AppSpace.s2),
                child: Row(
                  spacing: AppSpace.s3,
                  children: [
                    for (final (i, label) in labels.indexed)
                      Semantics(
                        button: true,
                        selected: i == selected,
                        child: InkWell(
                          onTap: () => onSelected(i),
                          child: Container(
                            constraints: const BoxConstraints(minWidth: AppSize.touchMin, minHeight: AppSize.touchMin),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              border: Border(
                                bottom: BorderSide(width: 3, color: i == selected ? AppColors.textPrimary : background),
                              ),
                            ),
                            child: Text(
                              label,
                              style: AppTypography.label.copyWith(
                                fontWeight: FontWeight.w700,
                                color: i == selected ? AppColors.textPrimary : AppColors.textMuted,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            _ViewButton(
              icon: Icons.grid_view_outlined,
              label: l10n.profileViewGrid,
              selected: grid,
              onTap: () => show(true),
            ),
            _ViewButton(
              icon: Icons.view_agenda_outlined,
              label: l10n.profileViewList,
              selected: !grid,
              onTap: () => show(false),
            ),
          ],
        ),
      ),
    );
  }
}

class _ViewButton extends StatelessWidget {
  const _ViewButton({required this.icon, required this.label, required this.selected, required this.onTap});

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox.square(
          dimension: AppSize.touchMin,
          child: Center(
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: selected ? AppColors.primaryContainer : null,
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Icon(icon, size: 22, color: selected ? AppColors.onPrimaryContainer : AppColors.textMuted),
            ),
          ),
        ),
      ),
    );
  }
}
