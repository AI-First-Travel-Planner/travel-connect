import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/data/destination_catalog.dart';
import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_icons.dart';
import '../../../../core/design_system/tokens/app_overlay.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/models/models.dart';
import '../../../../core/result/failure.dart';
import '../../../../core/shared/destinations/state/destination_catalog_provider.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../../core/widgets/state_view.dart';
import '../../state/explore_city_controller.dart';

const _queryMaxLength = 40;
const double _frameSize = 56;

/// Tấm "Đổi thành phố" (RD-02j). Trả thành phố vừa chọn, `null` khi đóng mà không chọn. [onRetry] chạy thêm khi bấm
/// Thử lại.
Future<Destination?> showExploreCitySheet(BuildContext context, {required Destination current, VoidCallback? onRetry}) =>
    showModalBottomSheet<Destination>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => ExploreCitySheet(current: current, onRetry: onRetry),
    );

class ExploreCitySheet extends ConsumerStatefulWidget {
  const ExploreCitySheet({super.key, required this.current, this.onRetry});

  final Destination current;
  final VoidCallback? onRetry;

  @override
  ConsumerState<ExploreCitySheet> createState() => _ExploreCitySheetState();
}

class _ExploreCitySheetState extends ConsumerState<ExploreCitySheet> {
  String _query = '';

  void _retry() {
    ref.invalidate(destinationCatalogProvider);
    widget.onRetry?.call();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final catalog = ref.watch(destinationCatalogProvider);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s3, AppSpace.s2, AppSpace.s2),
            child: Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(l10n.exploreMapChangeCity, style: AppTypography.titleSm.copyWith(color: AppColors.textPrimary)),
                  ),
                ),
                AppIconButton(icon: AppIcons.x, label: l10n.communityClose, onPressed: () => Navigator.pop(context)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSize.layoutGutter, 0, AppSize.layoutGutter, AppSpace.s2),
            child: TextField(
              onChanged: (value) => setState(() => _query = value.trim()),
              inputFormatters: [LengthLimitingTextInputFormatter(_queryMaxLength)],
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: l10n.exploreMapCitySearch,
                prefixIcon: const Icon(AppIcons.search),
                filled: true,
                fillColor: AppColors.surfaceVariant,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(child: _content(catalog)),
        ],
      ),
    );
  }

  Widget _content(AsyncValue<List<Destination>> catalog) {
    if (catalog.isLoading) return const StateView.loading();
    if (catalog.hasError) return StateView.failure(catalog.error!, onRetry: _retry);
    final cities = exploreCities(catalog.requireValue);
    // Danh mục rỗng: coi như lỗi để có Thử lại, như ở màn bản đồ.
    if (cities.isEmpty) return StateView.failure(const ServerFailure(), onRetry: _retry);
    return _query.isEmpty ? _all(cities) : _results(cities);
  }

  Widget _all(List<Destination> cities) {
    final l10n = context.l10n;
    final ids = {for (final c in cities) c.id};
    final recents = [
      for (final c in ref.watch(recentCitiesProvider))
        if (c.id != widget.current.id && ids.contains(c.id)) c,
    ];
    return _list([
      if (recents.isNotEmpty) ...[
        Padding(
          padding: const EdgeInsets.only(left: AppSize.layoutGutter, right: AppSpace.s2),
          child: Row(
            children: [
              Expanded(child: _Heading(l10n.exploreMapCityRecent)),
              AppButton(
                label: l10n.exploreMapCityRecentClear,
                variant: AppButtonVariant.text,
                onPressed: () => ref.read(recentCitiesProvider.notifier).clear(),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSize.layoutGutter, 0, AppSize.layoutGutter, AppSpace.s3),
          child: Wrap(
            spacing: AppSpace.s2,
            runSpacing: AppSpace.s2,
            children: [
              for (final city in recents)
                AppChip(
                  label: city.name,
                  icon: AppIcons.clock,
                  selected: false,
                  onPressed: () => Navigator.pop(context, city),
                ),
            ],
          ),
        ),
      ],
      Padding(
        padding: const EdgeInsets.fromLTRB(AppSize.layoutGutter, AppSpace.s2, AppSize.layoutGutter, AppSpace.s1),
        child: _Heading(l10n.exploreMapCitySuggested),
      ),
      for (final city in cities) _row(city),
    ]);
  }

  Widget _results(List<Destination> cities) {
    final found = DestinationCatalog.searchIn(cities, _query);
    if (found.isNotEmpty) return _list([for (final city in found) _row(city)]);
    return _list([
      Padding(
        padding: const EdgeInsets.all(AppSize.layoutGutter),
        child: Semantics(
          liveRegion: true,
          child: Text(
            context.l10n.exploreMapCityNotFound(_query, cities.length),
            style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
          ),
        ),
      ),
    ]);
  }

  Widget _list(List<Widget> children) => ListView(
    keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
    padding: EdgeInsets.only(bottom: AppSpace.s4 + MediaQuery.paddingOf(context).bottom),
    children: children,
  );

  Widget _row(Destination city) => _CityRow(
    key: ValueKey('explore-city-${city.id}'),
    city: city,
    current: city.id == widget.current.id,
    onTap: () => Navigator.pop(context, city),
  );
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(text, style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary)),
  );
}

/// Một thành phố. Contract không có ảnh thành phố nên dùng khung có biểu tượng (TASK-134 §11 A1).
class _CityRow extends StatelessWidget {
  const _CityRow({super.key, required this.city, required this.current, required this.onTap});

  final Destination city;
  final bool current;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: current,
        value: current ? l10n.exploreMapCityCurrent : null,
        child: Material(
          color: current ? AppColors.primaryContainer : AppOverlay.transparent,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSize.layoutGutter, vertical: AppSpace.s2),
              child: Row(
                children: [
                  Container(
                    width: _frameSize,
                    height: _frameSize,
                    decoration: BoxDecoration(
                      color: current ? AppColors.surface : AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: Icon(AppIcons.mapPin, size: 24, color: AppColors.primary),
                  ),
                  const SizedBox(width: AppSpace.s3),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(city.name, style: AppTypography.label.copyWith(color: AppColors.textPrimary)),
                        Text(
                          l10n.exploreMapCityCountry,
                          style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
