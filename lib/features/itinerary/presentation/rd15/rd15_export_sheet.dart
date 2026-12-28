import 'dart:async';

import 'package:flutter/material.dart';

import 'package:travel_connect/core/design_system/tokens/app_colors.dart';
import 'package:travel_connect/core/design_system/tokens/app_dimens.dart';
import 'package:travel_connect/core/design_system/tokens/app_typography.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart';
import 'package:travel_connect/features/itinerary/data/rd15_data.dart';

enum Rd15ExportStep { choose, running, done }

class Rd15ExportController extends ChangeNotifier {
  Rd15ExportController({
    required this.city,
    required this.duration,
    required this.dayLabel,
  });

  final String city;
  double duration;
  String dayLabel;

  Rd15ExportStep step = Rd15ExportStep.choose;
  int format = 0;
  int percent = 0;
  Timer? _timer;
  int _generation = 0;

  String get fileName => Rd15Data.fileName(city);

  void start() {
    _generation++;
    final mine = _generation;
    step = Rd15ExportStep.running;
    percent = 0;
    notifyListeners();
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 450), (timer) {
      if (mine != _generation) {
        timer.cancel();
        return;
      }
      percent = (percent + 20).clamp(0, 100);
      if (percent >= 100) {
        timer.cancel();
        step = Rd15ExportStep.done;
      }
      notifyListeners();
    });
  }

  void cancel() {
    _generation++;
    _timer?.cancel();
    percent = 0;
    step = Rd15ExportStep.choose;
    notifyListeners();
  }

  void selectFormat(int index) {
    format = index;
    notifyListeners();
  }

  @override
  void dispose() {
    _generation++;
    _timer?.cancel();
    super.dispose();
  }
}

abstract final class Rd15ExportSheets {
  static Future<void> show(
    BuildContext context, {
    required Rd15ExportController controller,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.surface.withValues(alpha: 0),
      builder: (_) => ListenableBuilder(
        listenable: controller,
        builder: (ctx, _) => SingleChildScrollView(child: _ExportSheet(controller: controller)),
      ),
    );
  }
}

class _ExportSheet extends StatelessWidget {
  const _ExportSheet({required this.controller});

  final Rd15ExportController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s3, AppSpace.s4, AppSpace.s5),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.sheet)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  switch (controller.step) {
                    Rd15ExportStep.choose => L10n.rd15Export,
                    Rd15ExportStep.running => L10n.rd15Creating,
                    Rd15ExportStep.done => L10n.rd15Created,
                  },
                  style: AppTypography.titleXl.copyWith(color: AppColors.textPrimary),
                ),
              ),
              AppIconButton(
                icon: Icons.close,
                label: L10n.close,
                onPressed: () {
                  if (controller.step == Rd15ExportStep.running) return;
                  Navigator.pop(context);
                },
              ),
            ],
          ),
          if (controller.step == Rd15ExportStep.choose) ...[
            Text(
              '${Rd15Data.mmss(controller.duration)} · ${controller.dayLabel}',
              style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: AppSpace.s5),
            Text(L10n.rd15Frame, style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary)),
            const SizedBox(height: AppSpace.s2),
            Wrap(
              spacing: AppSpace.s2,
              children: [
                for (var i = 0; i < Rd15Data.formats.length; i++)
                  AppChip(
                    label: Rd15Data.formats[i],
                    selected: controller.format == i,
                    onPressed: () {
                      controller.selectFormat(i);
                    },
                  ),
              ],
            ),
            const SizedBox(height: AppSpace.s3),
            Text(L10n.rd15ExportNote, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
            const SizedBox(height: AppSpace.s4),
            AppButton(
              label: L10n.rd15CreateVideo,
              icon: Icons.video_file_outlined,
              block: true,
              onPressed: () => controller.start(),
            ),
          ],
          if (controller.step == Rd15ExportStep.running) ...[
            const SizedBox(height: AppSpace.s5),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.sm),
              child: LinearProgressIndicator(
                value: controller.percent / 100,
                minHeight: AppSpace.s2,
                backgroundColor: AppColors.surfaceVariant,
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
              ),
            ),
            const SizedBox(height: AppSpace.s3),
            Text(
              '${controller.percent}%',
              style: AppTypography.headlineXs.copyWith(color: AppColors.textPrimary),
            ),
            Text(
              L10n.rd15CreatingNote(Rd15Data.mmss(controller.duration)),
              style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: AppSpace.s2),
            AppButton(
              label: L10n.rd15Stop,
              variant: AppButtonVariant.text,
              block: true,
              onPressed: () => controller.cancel(),
            ),
          ],
          if (controller.step == Rd15ExportStep.done) ...[
            const SizedBox(height: AppSpace.s4),
            Column(
              children: [
                Icon(Icons.check_circle, size: 56, color: AppColors.success),
                const SizedBox(height: AppSpace.s2),
                Text(
                  L10n.rd15SavedFile(controller.fileName),
                  textAlign: TextAlign.center,
                  style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
                ),
              ],
            ),
            const SizedBox(height: AppSpace.s5),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: L10n.rd15Share,
                    icon: Icons.share_outlined,
                    variant: AppButtonVariant.tonal,
                    onPressed: () {
                      Navigator.pop(context);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text(L10n.rd15ToastShared)),
                        );
                      }
                    },
                  ),
                ),
                const SizedBox(width: AppSpace.s3),
                Expanded(
                  child: AppButton(
                    label: L10n.done,
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
