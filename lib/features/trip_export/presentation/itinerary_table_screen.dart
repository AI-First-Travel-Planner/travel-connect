import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_icons.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/export/file_export_service.dart';
import '../../../core/export/pdf_document_builder.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/shared/trip_export/domain/itinerary_sheet.dart';
import '../../../core/widgets/app_widgets.dart';
import '../state/itinerary_table_controller.dart';
import 'a4_preview.dart';
import 'export_sheet.dart';

ItinerarySheetLabels itinerarySheetLabels(AppLocalizations l10n) => ItinerarySheetLabels(
  title: l10n.exportDocumentTitle,
  people: l10n.exportPeople,
  time: l10n.exportColumnTime,
  stop: l10n.exportColumnStop,
  cost: l10n.exportColumnCost,
  day: l10n.exportDay,
  free: l10n.exportFree,
  notIncluded: l10n.costNotIncluded,
  undetermined: l10n.notDetermined,
  total: l10n.exportTotal,
  costUndetermined: l10n.costUndetermined,
  incomplete: l10n.costIncomplete,
  somePricesMissing: l10n.exportSomePricesMissing,
  contingency: l10n.exportContingency,
  noIntercity: l10n.costNoIntercity,
  assumedOneTraveler: l10n.costAssumedOneTraveler,
);

/// RD-16b "Bảng lịch trình". Xem trước, lưu và chia sẻ đều dựng từ [sheet], bản chụp lúc mở; không đọc máy chủ.
class ItineraryTableScreen extends ConsumerStatefulWidget {
  const ItineraryTableScreen({super.key, required this.sheet});

  final ItinerarySheet sheet;

  @override
  ConsumerState<ItineraryTableScreen> createState() => _ItineraryTableScreenState();
}

class _ItineraryTableScreenState extends ConsumerState<ItineraryTableScreen> {
  PdfPageSpec _spec(bool includeCost) =>
      widget.sheet.toPdfSpec(includeCost: includeCost, labels: itinerarySheetLabels(context.l10n));

  Future<void> _download() async {
    final l10n = context.l10n;
    final spec = _spec(ref.read(itineraryTableProvider).includeCost);
    final outcome = await ref.read(itineraryTableProvider.notifier).save(spec, widget.sheet.fileName);
    switch (outcome) {
      case Saved(:final fileName):
        _notify(l10n.exportSaved(fileName));
      case SaveFailed():
        _notify(l10n.stateErrorMessage);
      case SaveCancelled() || null:
        break;
    }
  }

  Future<void> _send() async {
    final l10n = context.l10n;
    final picked = await showSendTableSheet(context, widget.sheet.fileName);
    if (!picked || !mounted) return;
    final spec = _spec(ref.read(itineraryTableProvider).includeCost);
    final opened = await ref.read(itineraryTableProvider.notifier).share(spec, widget.sheet.fileName);
    if (opened != null) _notify(opened ? l10n.exportShareOpened : l10n.stateErrorMessage);
  }

  void _notify(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (:includeCost, :busy) = ref.watch(itineraryTableProvider);
    final setIncludeCost = busy ? null : ref.read(itineraryTableProvider.notifier).setIncludeCost;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(l10n.exportTableTitle)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSize.layoutGutter),
        child: Column(
          children: [
            Material(
              color: AppColors.surface,
              elevation: AppElevation.card,
              borderRadius: BorderRadius.circular(AppRadius.md),
              clipBehavior: Clip.antiAlias,
              child: MergeSemantics(
                child: AppRowLayout(
                  icon: AppIcons.coins,
                  iconColor: AppColors.primary,
                  onTap: setIncludeCost == null ? null : () => setIncludeCost(!includeCost),
                  title: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.exportIncludeCost, style: AppTypography.body.copyWith(color: AppColors.textPrimary)),
                      Text(
                        l10n.exportIncludeCostHint,
                        style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                  trailing: [Switch(value: includeCost, onChanged: setIncludeCost)],
                ),
              ),
            ),
            const SizedBox(height: AppSpace.s4),
            A4Preview(spec: _spec(includeCost), semanticLabel: l10n.exportPreviewLabel),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSize.layoutGutter, AppSpace.s2, AppSize.layoutGutter, AppSpace.s4),
          child: Row(
            children: [
              Expanded(
                flex: 2,
                child: AppButton(
                  label: l10n.exportSend,
                  icon: AppIcons.shareNetwork,
                  variant: AppButtonVariant.tonal,
                  block: true,
                  onPressed: busy ? null : _send,
                ),
              ),
              const SizedBox(width: AppSpace.s2),
              Expanded(
                flex: 3,
                child: AppButton(
                  label: busy ? l10n.exportCreatingPdf : l10n.exportDownloadPdf,
                  icon: Icons.picture_as_pdf_outlined,
                  block: true,
                  busy: busy,
                  onPressed: _download,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
