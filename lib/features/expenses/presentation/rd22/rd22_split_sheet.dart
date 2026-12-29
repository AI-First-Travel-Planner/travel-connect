import 'dart:math';

import 'package:flutter/material.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/strings.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../data/expense_models.dart';
import 'rd22_widgets.dart';

class Rd22SplitSheet extends StatefulWidget {
  const Rd22SplitSheet({
    super.key,
    required this.draft,
    required this.members,
  });

  final Rd22Draft draft;
  final List<Rd22Member> members;

  static Future<Rd22Draft?> open(
    BuildContext context, {
    required Rd22Draft draft,
    required List<Rd22Member> members,
  }) {
    return showAppSheet<Rd22Draft>(
      context: context,
      child: Rd22SplitSheet(draft: draft, members: members),
    );
  }

  @override
  State<Rd22SplitSheet> createState() => _Rd22SplitSheetState();
}

class _Rd22SplitSheetState extends State<Rd22SplitSheet> {
  late final Rd22Draft _draft;
  final Map<int, TextEditingController> _controllers = {};

  @override
  void initState() {
    super.initState();
    _draft = widget.draft.copy();
    for (final i in _draft.shared) {
      _controllers[i] = TextEditingController(
        text: _draft.how == 2 ? Rd22Format.digits(_draft.weights[i] ?? 0) : '',
      );
    }
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  int get _missing {
    if (_draft.how != 2 || _draft.amount <= 0) return 0;
    return _draft.amount - Rd22Split.sumWeights(_draft.weights, _draft.shared);
  }

  bool get _valid => _draft.how != 2 || (_draft.amount > 0 && _missing == 0);

  void _setMode(int mode) {
    if (mode == _draft.how) return;
    final previous = Rd22Split.cut(_draft);
    setState(() {
      _draft.how = mode;
      if (mode == 2) {
        _draft.weights = Map<int, int>.from(previous);
        for (final i in _draft.shared) {
          _controllers[i]?.text = Rd22Format.digits(previous[i] ?? 0);
        }
      } else {
        _draft.weights = {for (final i in _draft.shared) i: max(1, _draft.weights[i] ?? 1)};
      }
    });
  }

  void _step(int member, int delta) {
    setState(() {
      final current = max(1, _draft.weights[member] ?? 1);
      _draft.weights[member] = (current + delta).clamp(1, 8);
    });
  }

  @override
  Widget build(BuildContext context) {
    final cut = Rd22Split.cut(_draft);
    return Rd22Widgets.sheet(
      context: context,
      title: L10n.rd22SplitTitle,
      subtitle: _draft.amount > 0 ? money(_draft.amount) : null,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: AppSpace.s2,
            runSpacing: AppSpace.s2,
            children: [
              for (var k = 0; k < rd22CutLabels.length; k++)
                AppChip(
                  label: rd22CutLabels[k],
                  selected: _draft.how == k,
                  onPressed: () => _setMode(k),
                ),
            ],
          ),
          const SizedBox(height: AppSpace.s3),
          for (final i in _draft.shared) ...[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpace.s2),
              child: Row(
                children: [
                  Rd22Widgets.avatar(widget.members[i]),
                  const SizedBox(width: AppSpace.s3),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.members[i].name,
                          style: AppTypography.body.copyWith(color: AppColors.textPrimary),
                        ),
                        if (_draft.how == 1)
                          Text(money(cut[i] ?? 0), style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                  if (_draft.how == 1)
                    Row(
                      children: [
                        AppIconButton(
                          icon: Icons.remove,
                          label: '${L10n.rd22LessPart} ${widget.members[i].name}',
                          onPressed: (_draft.weights[i] ?? 1) <= 1 ? null : () => _step(i, -1),
                          filled: true,
                        ),
                        SizedBox(
                          width: 32,
                          child: Text(
                            '${max(1, _draft.weights[i] ?? 1)}',
                            textAlign: TextAlign.center,
                            style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary),
                          ),
                        ),
                        AppIconButton(
                          icon: Icons.add,
                          label: '${L10n.rd22MorePart} ${widget.members[i].name}',
                          onPressed: (_draft.weights[i] ?? 1) >= 8 ? null : () => _step(i, 1),
                          filled: true,
                        ),
                      ],
                    )
                  else if (_draft.how == 2)
                    Row(
                      children: [
                        SizedBox(
                          width: 120,
                          child: TextField(
                            controller: _controllers[i],
                            keyboardType: TextInputType.number,
                            textAlign: TextAlign.right,
                            style: AppTypography.body.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                            onChanged: (v) {
                              final value = Rd22Format.parseDigits(v);
                              _draft.weights[i] = value;
                              setState(() {});
                            },
                            decoration: InputDecoration(
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(horizontal: AppSpace.s3, vertical: AppSpace.s3),
                              suffixText: L10n.rd22Currency,
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
                            ),
                          ),
                        ),
                      ],
                    )
                  else
                    Text(
                      money(cut[i] ?? 0),
                      style: AppTypography.body.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                ],
              ),
            ),
            Divider(height: 1, color: AppColors.surfaceVariant),
          ],
          const SizedBox(height: AppSpace.s3),
          if (_draft.how == 2)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpace.s2),
              child: Text(
                !_valid && _draft.amount <= 0
                    ? L10n.rd22NeedExpenseAmount
                    : _missing > 0
                        ? L10n.rd22Lack(money(_missing))
                        : _missing < 0
                            ? L10n.rd22Excess(money(-_missing))
                            : L10n.rd22SplitEnough,
                textAlign: TextAlign.center,
                style: AppTypography.bodyMd.copyWith(
                  color: _valid ? AppColors.success : AppColors.warning,
                ),
              ),
            ),
          AppButton(
            label: L10n.done,
            block: true,
            onPressed: _valid ? () => Navigator.pop(context, _draft) : null,
          ),
        ],
      ),
    );
  }
}
