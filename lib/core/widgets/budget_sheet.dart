import 'package:flutter/material.dart';

import '../design_system/tokens/app_dimens.dart';
import '../design_system/tokens/app_typography.dart';
import '../l10n/strings.dart';
import 'app_widgets.dart';

Future<int?> showBudgetSheet(BuildContext context, {int? initial}) {
  return showModalBottomSheet<int>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => BudgetSheet(initial: initial),
  );
}

class BudgetSheet extends StatefulWidget {
  const BudgetSheet({super.key, this.initial});

  final int? initial;

  @override
  State<BudgetSheet> createState() => _BudgetSheetState();
}

class _BudgetSheetState extends State<BudgetSheet> {
  late final _controller = TextEditingController(text: widget.initial == null ? '' : '${widget.initial}');

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final insets = MediaQuery.viewInsetsOf(context).bottom;
    final height = MediaQuery.sizeOf(context).height;
    return Padding(
      padding: EdgeInsets.only(bottom: insets),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: (height - insets) * 0.85),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s2, AppSpace.s4, 0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: Text(L10n.budgetWholeTrip, style: AppTypography.titleMd)),
                  IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
                ],
              ),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextField(
                        controller: _controller,
                        keyboardType: TextInputType.number,
                        autofocus: true,
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.payments_outlined),
                          suffixText: L10n.currencySuffix,
                          hintText: L10n.enterAmount,
                        ),
                      ),
                      const SizedBox(height: AppSpace.s3),
                      Wrap(
                        spacing: AppSpace.s2,
                        runSpacing: AppSpace.s2,
                        children: [
                          for (final m in [1, 3, 5, 10, 20])
                            ActionChip(
                              label: Text(L10n.millionShortcut(m)),
                              onPressed: () => _controller.text = '${m * 1000000}',
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpace.s3),
                  child: AppButton(
                    label: L10n.done,
                    block: true,
                    onPressed: () {
                      final n = int.tryParse(_controller.text.replaceAll(RegExp(r'\D'), ''));
                      if (n != null && n > 0) Navigator.pop(context, n);
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
