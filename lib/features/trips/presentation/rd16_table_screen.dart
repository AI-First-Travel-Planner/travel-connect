import 'package:flutter/material.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_overlay.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/strings.dart';
import '../../../app/app_state.dart';
import '../../../core/models/models.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../community/data/rd03_data.dart';
import '../data/rd16_data.dart';
import 'rd16_style.dart';
import 'rd16_visa_screen.dart';

abstract final class Rd16Flow {
  static void openChoice({
    required BuildContext context,
    required Trip trip,
  }) {
    Rd16Data.stateOf(trip.id);
    Rd16Style.sheet<void>(
      context: context,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Rd16Style.sheetHeader(L10n.rd16ExportTitle, onClose: () => Navigator.pop(context)),
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s3, AppSpace.s4, AppSpace.s5),
            child: Column(
              children: [
                Rd16Style.choiceRow(
                  icon: Icons.table_chart_outlined,
                  title: L10n.rd16TableTitle,
                  subtitle: L10n.rd16TableHint,
                  onTap: () {
                    final nav = Navigator.of(context);
                    Navigator.pop(context);
                    nav.push<void>(MaterialPageRoute<void>(
                      builder: (_) => Rd16TableScreen(trip: trip),
                    ));
                  },
                ),
                Divider(height: 1, color: AppColors.surfaceVariant),
                Rd16Style.choiceRow(
                  icon: Icons.badge_outlined,
                  title: L10n.rd16VisaTitle,
                  subtitle: L10n.rd16VisaHint,
                  onTap: () {
                    final nav = Navigator.of(context);
                    Navigator.pop(context);
                    nav.push<void>(MaterialPageRoute<void>(
                      builder: (_) => Rd16VisaScreen(trip: trip),
                    ));
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static Future<void> openSendSheet({
    required BuildContext context,
    required Trip trip,
    required VoidCallback onChat,
  }) =>
      Rd16Style.sheet<void>(
        context: context,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Rd16Style.sheetHeader(
              L10n.rd16SendSheetTitle,
              subtitle: Rd16Data.fileName(trip),
              onClose: () => Navigator.pop(context),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s3, AppSpace.s4, AppSpace.s5),
              child: Column(
                children: [
                  Rd16Style.choiceRow(
                    icon: Icons.chat_bubble_outline,
                    title: L10n.rd16SendChat,
                    subtitle: L10n.rd16SendChatHint(Rd16Data.companionCount(trip.id)),
                    onTap: () {
                      final nav = Navigator.of(context);
                      Navigator.pop(context);
                      onChat();
                      final rd03 = Rd03Data.openGroup(trip, AppScope.read(nav.context));
                      Rd03Data.sendSharedTrip(rd03, trip.id.toString());
                      ScaffoldMessenger.of(nav.context).showSnackBar(
                        const SnackBar(content: Text(L10n.rd16SentChat)),
                      );
                    },
                  ),
                  Divider(height: 1, color: AppColors.surfaceVariant),
                  Rd16Style.choiceRow(
                    icon: Icons.share_outlined,
                    title: L10n.rd16SendOther,
                    subtitle: L10n.rd16SendOtherHint,
                    onTap: () {
                      final nav = Navigator.of(context);
                      Navigator.pop(context);
                      ScaffoldMessenger.of(nav.context).showSnackBar(
                        const SnackBar(content: Text(L10n.rd16SentOther)),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      );

  static void toast(BuildContext context, String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }
}

class Rd16TableScreen extends StatefulWidget {
  const Rd16TableScreen({super.key, required this.trip});

  final Trip trip;

  @override
  State<Rd16TableScreen> createState() => _Rd16TableScreenState();
}

class _Rd16TableScreenState extends State<Rd16TableScreen> {
  @override
  Widget build(BuildContext context) {
    final trip = widget.trip;
    final state = Rd16Data.stateOf(trip.id);
    final estimate = Rd16Data.paperSummary(trip);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: AppIconButton(
          icon: Icons.arrow_back,
          label: L10n.back,
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Text(L10n.rd16TableTitle, style: AppTypography.titleLg, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s2, AppSpace.s4, AppSpace.s4),
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppRadius.card),
                    boxShadow: AppShadows.card,
                  ),
                  child: Semantics(
                    button: true,
                    selected: state.fee,
                    label: L10n.rd16FeeToggle,
                    child: Material(
                      color: AppOverlay.transparent,
                      borderRadius: BorderRadius.circular(AppRadius.card),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(AppRadius.card),
                        onTap: () => setState(() => state.fee = !state.fee),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s3, AppSpace.s3, AppSpace.s3),
                          child: Row(
                            children: [
                              Icon(Icons.monetization_on_outlined, color: AppColors.primary),
                              const SizedBox(width: AppSpace.s3),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      L10n.rd16FeeToggle,
                                      style: AppTypography.body.copyWith(color: AppColors.textPrimary),
                                    ),
                                    Text(
                                      L10n.rd16FeeToggleHint,
                                      style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                              Switch(value: state.fee, onChanged: (_) => setState(() => state.fee = !state.fee)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpace.s4),
                _Paper(trip: trip, fee: state.fee, estimate: estimate),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s2, AppSpace.s4, AppSpace.s4),
            color: AppColors.background,
            child: Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: L10n.rd16SendShort,
                    icon: Icons.share_outlined,
                    variant: AppButtonVariant.tonal,
                    onPressed: () => Rd16Flow.openSendSheet(
                      context: context,
                      trip: trip,
                      onChat: () => Navigator.of(context).pop(),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: AppButton(
                    label: state.busy == 'pdf' ? L10n.rd16CreatingPdf : L10n.rd16DownloadPdf,
                    icon: state.busy == 'pdf' ? null : Icons.picture_as_pdf_outlined,
                    onPressed: state.busy.isNotEmpty
                        ? null
                        : () async {
                            final messenger = ScaffoldMessenger.of(context);
                            setState(() => state.busy = 'pdf');
                            await Future<void>.delayed(AppMotion.fast);
                            if (!mounted) return;
                            setState(() => state.busy = '');
                            messenger.showSnackBar(
                              SnackBar(content: Text('${L10n.rd16Saved} "${Rd16Data.fileName(trip)}" ${L10n.rd16IntoDownloads}')),
                            );
                          },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Paper extends StatelessWidget {
  const _Paper({required this.trip, required this.fee, required this.estimate});

  final Trip trip;
  final bool fee;
  final ({int total, int spare, bool incomplete}) estimate;

  @override
  Widget build(BuildContext context) {
    final ink = AppColors.textPrimary;
    final ink600 = AppColors.textSecondary;
    final ink100 = AppColors.surfaceVariant;
    final blue700 = AppColors.primary;
    final warningBg = AppColors.warningContainer;
    final warningFg = AppColors.onWarningContainer;
    return Container(
      padding: const EdgeInsets.fromLTRB(AppSpace.s4 + 2, AppSpace.s5 - 2, AppSpace.s4 + 2, AppSpace.s4 + 2),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        boxShadow: AppShadows.card,
      ),
      child: DefaultTextStyle(
        style: AppTypography.paper.copyWith(color: ink),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(L10n.rd16PaperTrip, style: AppTypography.paperTitle.copyWith(color: ink)),
            const SizedBox(height: AppSpace.s1),
            Text(
              '${Rd16Data.whenOf(trip)} · ${Rd16Data.peopleOf(trip)} ${L10n.rd14People}',
              style: AppTypography.paper.copyWith(color: ink600),
            ),
            const SizedBox(height: AppSpace.s3),
            Table(
              columnWidths: {
                0: const FixedColumnWidth(44),
                1: const FlexColumnWidth(),
                if (fee) 2: const IntrinsicColumnWidth(),
              },
              defaultVerticalAlignment: TableCellVerticalAlignment.top,
              children: [
                TableRow(
                  decoration: BoxDecoration(
                    border: Border(bottom: BorderSide(color: ink, width: 2)),
                  ),
                  children: [
                    _paperHead(L10n.rd16PaperTime, ink600),
                    _paperHead(L10n.rd16PaperStop, ink600),
                    if (fee) _paperHead(L10n.rd16PaperCost, ink600, right: true),
                  ],
                ),
                for (var d = 0; d < trip.days.length; d++) ...[
                  TableRow(
                    children: [
                      TableCell(
                        verticalAlignment: TableCellVerticalAlignment.top,
                        child: Padding(
                          padding: const EdgeInsets.only(top: AppSpace.s3),
                          child: Text(
                            '${L10n.rd16PaperDay} ${d + 1} · ${dm(Rd16Data.dayAt(trip, d))}',
                            style: AppTypography.paperDay.copyWith(color: blue700), softWrap: false, overflow: TextOverflow.visible,
                          ),
                        ),
                      ),
                      const SizedBox.shrink(),
                      if (fee) const SizedBox.shrink(),
                    ],
                  ),
                  for (final stop in trip.days[d].stops)
                    TableRow(
                      decoration: BoxDecoration(
                        border: Border(bottom: BorderSide(color: ink100)),
                      ),
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                          child: Text(clock(stop.time), style: AppTypography.paper.copyWith(color: ink600)),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                          child: Text(stop.name, style: AppTypography.paper.copyWith(color: ink)),
                        ),
                        if (fee)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                            child: Text(
                              Rd16Data.feeText(stop, Rd16Data.peopleOf(trip)),
                              textAlign: TextAlign.right,
                              style: AppTypography.paper.copyWith(
                                color: Rd16Data.stopFee(stop, Rd16Data.peopleOf(trip)) == null ? ink600 : ink,
                              ),
                            ),
                          ),
                      ],
                    ),
                ],
              ],
            ),
            if (fee) ...[
              const SizedBox(height: AppSpace.s3),
              Row(
                children: [
                  Text(L10n.rd16EstimatedTotal, style: AppTypography.paperSummary.copyWith(color: ink)),
                  const Spacer(),
                  Text(
                    estimate.total > 0 ? money(estimate.total) : L10n.notIncluded,
                    style: AppTypography.paperSummary.copyWith(color: ink),
                  ),
                ],
              ),
              if (estimate.incomplete) ...[
                const SizedBox(height: AppSpace.s1),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpace.s2, vertical: AppSpace.s1),
                  decoration: BoxDecoration(
                    color: warningBg,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  child: Text(
                    L10n.rd64EstimatedNotEnough,
                    style: AppTypography.paperHead.copyWith(color: warningFg),
                  ),
                ),
                Text(L10n.rd16MissingLine, style: AppTypography.paper.copyWith(color: ink600)),
              ],
              Text(
                '${L10n.rd16ReserveLine} ${money(estimate.spare)} ${L10n.rd16ReserveSuffix}',
                style: AppTypography.paper.copyWith(color: ink600),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _paperHead(String text, Color color, {bool right = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
        child: Text(
          text,
          textAlign: right ? TextAlign.right : TextAlign.left,
          style: AppTypography.paperHead.copyWith(color: color),
        ),
      );
}
