import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/strings.dart';
import '../../../../core/widgets/app_button.dart';
import 'rd54_widgets.dart';

class Rd54ReadScreen extends StatefulWidget {
  const Rd54ReadScreen({
    super.key,
    required this.image,
    required this.onDone,
    required this.onCancel,
  });

  final int image;
  final VoidCallback onDone;
  final VoidCallback onCancel;

  @override
  State<Rd54ReadScreen> createState() => _Rd54ReadScreenState();
}

class _Rd54ReadScreenState extends State<Rd54ReadScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _scan;
  Timer? _timer;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _scan = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500))
      ..repeat(reverse: true);
    _timer = Timer(const Duration(milliseconds: 2200), () {
      if (!mounted || _finished || ModalRoute.of(context)?.isCurrent != true) return;
      _finished = true;
      widget.onDone();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _scan.dispose();
    super.dispose();
  }

  void _cancel() {
    if (_finished) return;
    _finished = true;
    _timer?.cancel();
    widget.onCancel();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.textPrimary,
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: IconButton(
                onPressed: _cancel,
                icon: Icon(Icons.close, color: AppColors.onPrimary),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(AppSpace.s6, AppSpace.s2, AppSpace.s6, AppSpace.s3),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Rd54Widgets.receiptThumb(widget.image, height: double.infinity, large: true),
                    AnimatedBuilder(
                      animation: _scan,
                      builder: (_, _) => Positioned(
                        left: 0,
                        right: 0,
                        top: _scan.value * 340,
                        child: Container(
                          height: 4,
                          decoration: BoxDecoration(
                            color: AppColors.warning,
                            boxShadow: [BoxShadow(color: AppColors.warning.withValues(alpha: 0.5), blurRadius: 20)],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s2, AppSpace.s5, AppSpace.s6),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    L10n.rd54Reading,
                    textAlign: TextAlign.center,
                    style: AppTypography.titleMd.copyWith(color: AppColors.onPrimary),
                  ),
                  const SizedBox(height: AppSpace.s3),
                  AppButton(
                    label: L10n.rd54Cancel,
                    variant: AppButtonVariant.text,
                    block: true,
                    onPressed: _cancel,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class Rd54NoBillView extends StatelessWidget {
  const Rd54NoBillView({super.key, required this.onPickOther, required this.onManual});

  final VoidCallback onPickOther;
  final VoidCallback onManual;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.textPrimary,
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: IconButton(
                onPressed: onManual,
                icon: Icon(Icons.close, color: AppColors.onPrimary),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(AppSpace.s6, AppSpace.s2, AppSpace.s6, AppSpace.s3),
                child: Rd54Widgets.receiptThumb(4, height: double.infinity, large: true),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s2, AppSpace.s5, AppSpace.s6),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    L10n.rd54NoBill,
                    textAlign: TextAlign.center,
                    style: AppTypography.titleMd.copyWith(color: AppColors.onPrimary),
                  ),
                  const SizedBox(height: AppSpace.s3),
                  AppButton(
                    label: L10n.rd54ChooseOther,
                    block: true,
                    onPressed: onPickOther,
                  ),
                  const SizedBox(height: AppSpace.s2),
                  AppButton(
                    label: L10n.rd54EnterManually,
                    variant: AppButtonVariant.text,
                    block: true,
                    onPressed: onManual,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
