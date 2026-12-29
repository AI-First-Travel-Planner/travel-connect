import 'package:flutter/material.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/strings.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../expenses/data/expense_models.dart';
import '../../data/rd50_filters.dart';
import '../../data/rd50_models.dart';
import 'rd50_widgets.dart';

class Rd50FrameSheet extends StatelessWidget {
  const Rd50FrameSheet({super.key, required this.shot, required this.placeName, required this.date, required this.onPick});

  final Rd50Photo shot;
  final String placeName;
  final String date;
  final ValueChanged<int> onPick;

  @override
  Widget build(BuildContext context) => Rd50Sheet(
        title: L10n.rd50FrameTitle,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpace.s2, AppSpace.s2, AppSpace.s2, AppSpace.s5),
          child: SizedBox(
            height: 260,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.s2),
              itemCount: Rd50Data.frames.length,
              separatorBuilder: (_, _) => const SizedBox(width: AppSpace.s3),
              itemBuilder: (_, k) {
                final selected = k == shot.frame;
                return Semantics(
                  button: true,
                  selected: selected,
                  label: Rd50Data.frames[k],
                  child: Material(
                    color: AppColors.surface.withValues(alpha: 0),
                    child: InkWell(
                      onTap: () => onPick(k),
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      child: SizedBox(
                        width: 128,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 128,
                              height: 184,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(20),
                                border: selected
                                    ? Border.all(color: AppColors.primary, width: 3)
                                    : null,
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: Rd50PhotoView(
                                shot: Rd50Photo(
                                  photo: shot.photo,
                                  filter: shot.filter,
                                  frame: k,
                                  ratio: shot.ratio,
                                  mirror: shot.mirror,
                                ),
                                placeName: placeName,
                                date: date,
                                compact: true,
                                constrainFrame: false,
                              ),
                            ),
                            const SizedBox(height: AppSpace.s3),
                            Text(
                              Rd50Data.frames[k],
                              textAlign: TextAlign.center,
                              style: AppTypography.bodyMd.copyWith(
                                color: selected ? AppColors.primary : AppColors.textPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      );
}

class Rd50RollSheet extends StatefulWidget {
  const Rd50RollSheet({super.key, required this.taken, required this.onConfirm});

  final int taken;
  final ValueChanged<List<String>> onConfirm;

  @override
  State<Rd50RollSheet> createState() => _Rd50RollSheetState();
}

class _Rd50RollSheetState extends State<Rd50RollSheet> {
  final List<String> _picked = [];

  void _toggle(String photo) {
    final index = _picked.indexOf(photo);
    if (index >= 0) {
      setState(() => _picked.removeAt(index));
      return;
    }
    if (widget.taken + _picked.length >= Rd50Data.maxPhotos) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(L10n.rd50MaxToast(Rd50Data.maxPhotos))),
      );
      return;
    }
    setState(() => _picked.add(photo));
  }

  @override
  Widget build(BuildContext context) {
    final remaining = Rd50Data.maxPhotos - widget.taken - _picked.length;
    return Rd50Sheet(
      title: L10n.rd50AlbumTitle,
      subtitle: L10n.rd50CanSelect(remaining),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s2, AppSpace.s4, AppSpace.s5),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: GridView.builder(
                shrinkWrap: true,
                padding: const EdgeInsets.only(right: AppSpace.s3),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 6,
                  crossAxisSpacing: 6,
                ),
                itemCount: Rd50Data.roll.length,
                itemBuilder: (_, i) {
                  final name = Rd50Data.roll[i];
                  final order = _picked.indexOf(name);
                  final selected = order >= 0;
                  return Semantics(
                    button: true,
                    selected: selected,
                    label: L10n.rd50ViewPhoto(i + 1),
                    child: Material(
                      color: AppColors.surfaceVariant,
                      clipBehavior: Clip.antiAlias,
                      borderRadius: BorderRadius.circular(16),
                      child: InkWell(
                        onTap: () => _toggle(name),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            ColorFiltered(
                              colorFilter: selected
                                  ? ColorFilter.mode(
                                      AppColors.textPrimary.withValues(alpha: 0.25),
                                      BlendMode.darken,
                                    )
                                  : ColorFilter.matrix(Rd50Filters.identity),
                              child: Image.asset('assets/photos/$name.jpg', fit: BoxFit.cover),
                            ),
                            if (selected)
                              Positioned(
                                right: 8,
                                top: 8,
                                child: Container(
                                  width: 26,
                                  height: 26,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: AppColors.primary,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Text(
                                    '${order + 1}',
                                    style: AppTypography.caption.copyWith(
                                      color: AppColors.onPrimary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: AppSpace.s4),
            AppButton(
              label: _picked.isEmpty
                  ? L10n.rd50AddPhotos
                  : L10n.rd50AddCount(_picked.length),
              block: true,
              onPressed: _picked.isEmpty ? null : () => widget.onConfirm(List.of(_picked)),
            ),
          ],
        ),
      ),
    );
  }
}

class Rd50CostSheet extends StatefulWidget {
  const Rd50CostSheet({
    super.key,
    required this.cost,
    required this.hasTrip,
    required this.tripTitle,
    required this.memberCount,
    required this.onSave,
    required this.onRemove,
  });

  final Rd50Cost? cost;
  final bool hasTrip;
  final String tripTitle;
  final int memberCount;
  final ValueChanged<Rd50Cost> onSave;
  final VoidCallback onRemove;

  @override
  State<Rd50CostSheet> createState() => _Rd50CostSheetState();
}

class _Rd50CostSheetState extends State<Rd50CostSheet> {
  late final TextEditingController _amount;
  late bool _toExpenses;
  late bool _showInPost;
  late final FocusNode _focus;

  @override
  void initState() {
    super.initState();
    _amount = TextEditingController(
      text: widget.cost == null ? '' : Rd22Format.digits(widget.cost!.amount),
    );
    _toExpenses = widget.cost?.toExpenses ?? widget.hasTrip;
    _showInPost = widget.cost?.showInPost ?? false;
    _focus = FocusNode();
    _amount.addListener(_onAmount);
  }

  void _onAmount() {
    final formatted = Rd22Format.formatDigits(_amount.text);
    if (formatted != _amount.text) {
      _amount.value = _amount.value.copyWith(
        text: formatted,
        selection: TextSelection.collapsed(offset: formatted.length),
      );
    }
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _amount.removeListener(_onAmount);
    _amount.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final value = Rd22Format.parseDigits(_amount.text);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Rd50Sheet(
        title: L10n.rd50CostTitle,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s2, AppSpace.s5, AppSpace.s5),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _amount,
                focusNode: _focus,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                style: AppTypography.numeralLg.copyWith(color: AppColors.textPrimary),
                decoration: InputDecoration(
                  hintText: '0 ₫',
                  hintStyle: AppTypography.numeralLg.copyWith(color: AppColors.textMuted),
                  filled: true,
                  fillColor: AppColors.surfaceVariant,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: AppSpace.s4),
                ),
              ),
              const SizedBox(height: AppSpace.s3),
              if (widget.hasTrip)
                _SwitchRow(
                  label: L10n.rd50CostToExpenses,
                  subtitle: L10n.rd50CostTripSub(widget.tripTitle, widget.memberCount),
                  value: _toExpenses,
                  onChanged: (v) => setState(() => _toExpenses = v),
                ),
              _SwitchRow(
                label: L10n.rd50CostShowInPost,
                subtitle: L10n.rd50CostShowSub,
                value: _showInPost,
                onChanged: (v) => setState(() => _showInPost = v),
              ),
              const SizedBox(height: AppSpace.s4),
              AppButton(
                label: L10n.rd50Save,
                block: true,
                onPressed: value <= 0
                    ? null
                    : () => widget.onSave(
                          Rd50Cost(
                            amount: value,
                            toExpenses: widget.hasTrip && _toExpenses,
                            showInPost: _showInPost,
                          ),
                        ),
              ),
              if (widget.cost != null) ...[
                const SizedBox(height: AppSpace.s2),
                AppButton(
                  label: L10n.rd50CostRemove,
                  variant: AppButtonVariant.text,
                  block: true,
                  onPressed: widget.onRemove,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.label,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => Semantics(
        label: label,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpace.s1),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      label,
                      style: AppTypography.body.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Switch(value: value, onChanged: onChanged),
            ],
          ),
        ),
      );
}
