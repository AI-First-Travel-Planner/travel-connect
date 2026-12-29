import 'rd02_widgets.dart';
import 'package:flutter/material.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_overlay.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/strings.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../../core/widgets/place_image.dart';
import '../../data/rd02_data.dart';

Future<String?> showRd02CitySheet(BuildContext context, Rd02State state) =>
    showAppSheet<String>(
      context: context,
      child: _Rd02CitySheet(state: state),
    );

class _Rd02CitySheet extends StatefulWidget {
  const _Rd02CitySheet({required this.state});

  final Rd02State state;

  @override
  State<_Rd02CitySheet> createState() => _Rd02CitySheetState();
}

class _Rd02CitySheetState extends State<_Rd02CitySheet> {
  final _query = TextEditingController();
  String _text = '';

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  void _pick(String city) {
    Navigator.pop(context, city);
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final q = _text.trim();
    final matches = Rd02Data.cities
        .where((c) => Rd02Data.cityMatches(_text, c.name))
        .toList();
    final maxHeight = MediaQuery.sizeOf(context).height * 0.78;

    return Container(
      constraints: BoxConstraints(maxHeight: maxHeight),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.sheet)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: AppSpace.s2),
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s3, AppSpace.s1, AppSpace.s2),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    L10n.rd02ChangeCity,
                    style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary),
                  ),
                ),
                AppIconButton(
                  icon: Icons.close,
                  label: L10n.close,
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s1, AppSpace.s5, AppSpace.s2),
            child: TextField(
              controller: _query,
              maxLength: 40,
              textInputAction: TextInputAction.search,
              onChanged: (v) => setState(() => _text = v),
              decoration: InputDecoration(
                hintText: L10n.rd02CitySearchLabel,
                prefixIcon: Icon(Icons.search, color: AppColors.textSecondary),
                filled: true,
                fillColor: AppColors.surfaceVariant,
                counterText: '',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  borderSide: BorderSide.none,
                ),
                hintStyle: AppTypography.body.copyWith(color: AppColors.textMuted),
              ),
              style: AppTypography.body.copyWith(color: AppColors.textPrimary),
            ),
          ),
          Flexible(
            child: ListView(
              padding: const EdgeInsets.only(bottom: AppSpace.s5),
              children: [
                if (q.isNotEmpty)
                  if (matches.isEmpty)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s3, AppSpace.s5, AppSpace.s5),
                      child: Text(
                        L10n.rd02NoCity(q, Rd02Data.cities.length),
                        style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
                      ),
                    )
                  else
                    for (final city in matches)
                      _cityRow(city, state.city)
                else ...[
                  if (state.recent.isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s2, AppSpace.s2, 0),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              L10n.rd02Recent,
                              style: AppTypography.bodyLg.copyWith(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          AppButton(
                            label: L10n.rd02ClearAll,
                            variant: AppButtonVariant.text,
                            onPressed: () => setState(() => state.clearRecent()),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      height: AppSize.touchMin + AppSpace.s2,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s2, AppSpace.s5, 0),
                        itemCount: state.recent.length,
                        separatorBuilder: (_, _) => const SizedBox(width: AppSpace.s2),
                        itemBuilder: (_, i) => Rd02Widgets.chip(
                          icon: Icons.schedule,
                          label: state.recent[i],
                          selected: state.recent[i] == state.city,
                          onTap: () => _pick(state.recent[i]),
                        ),
                      ),
                    ),
                  ],
                  _nearRow(state),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s4, AppSpace.s5, AppSpace.s1),
                    child: Text(
                      L10n.rd02Suggested,
                      style: AppTypography.bodyLg.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  for (final city in Rd02Data.cities) _cityRow(city, state.city),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _nearRow(Rd02State state) => Material(
        color: AppOverlay.transparent,
        child: InkWell(
          onTap: () async {
            if (state.location != true) {
              final ok = await showRd02LocationDialog(context, state);
              if (!mounted || ok != true) return;
              state.allowLocation();
            }
            Navigator.pop(context, Rd02Data.nearSignal);
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpace.s5,
              vertical: AppSpace.s3,
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.primaryContainer,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                  ),
                  child: Icon(Icons.navigation, color: AppColors.primary),
                ),
                const SizedBox(width: AppSpace.s3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        L10n.rd02NearYou,
                        style: AppTypography.body.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        state.location == true
                            ? L10n.rd02NearYouHint
                            : L10n.rd02NearYouNeedPermission,
                        style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: AppColors.textMuted),
              ],
            ),
          ),
        ),
      );

  Widget _cityRow(Rd02City city, String current) {
    final active = city.name == current;
    return Material(
      color: active ? AppColors.primaryContainer : AppOverlay.transparent,
      child: InkWell(
        onTap: active ? null : () => _pick(city.name),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpace.s5,
            vertical: AppSpace.s2,
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.lg),
                child: SizedBox(
                  width: 76,
                  height: 76,
                  child: PlaceImage(name: city.photo, width: 76, height: 76),
                ),
              ),
              const SizedBox(width: AppSpace.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      city.name,
                      style: AppTypography.body.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      L10n.rd02Vietnam,
                      style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
              if (active)
                Icon(Icons.check, color: AppColors.primary)
              else
                Icon(Icons.chevron_right, color: AppColors.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}

Future<bool?> showRd02LocationDialog(BuildContext context, Rd02State state) =>
    showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          L10n.rd02LocationTitle,
          style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary),
        ),
        content: Text(
          L10n.rd02LocationBody,
          style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
        ),
        actionsPadding: const EdgeInsets.fromLTRB(AppSpace.s4, 0, AppSpace.s4, AppSpace.s3),
        actions: [
          AppButton(
            label: L10n.rd02Later,
            variant: AppButtonVariant.text,
            onPressed: () => Navigator.pop(ctx, false),
          ),
          AppButton(
            label: L10n.rd02Allow,
            onPressed: () => Navigator.pop(ctx, true),
          ),
        ],
      ),
    );
