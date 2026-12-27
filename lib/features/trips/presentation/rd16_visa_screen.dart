import 'package:flutter/material.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/models/models.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_widgets.dart';
import '../data/rd16_data.dart';
import 'rd16_style.dart';
import 'rd16_table_screen.dart';

class Rd16VisaScreen extends StatefulWidget {
  const Rd16VisaScreen({super.key, required this.trip});

  final Trip trip;

  @override
  State<Rd16VisaScreen> createState() => _Rd16VisaScreenState();
}

class _Rd16VisaScreenState extends State<Rd16VisaScreen> {
  final _name = TextEditingController();
  final _nationality = TextEditingController();
  final _passport = TextEditingController();
  final _contact = TextEditingController();
  final _nameFocus = FocusNode();
  final _nationalityFocus = FocusNode();
  final _passportFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    final state = Rd16Data.stateOf(widget.trip.id);
    _name.text = state.f['n'] ?? '';
    _nationality.text = state.f['c'] ?? '';
    _passport.text = state.f['p'] ?? '';
    _contact.text = state.f['m'] ?? '';
  }

  @override
  void dispose() {
    _name.dispose();
    _nationality.dispose();
    _passport.dispose();
    _contact.dispose();
    _nameFocus.dispose();
    _nationalityFocus.dispose();
    _passportFocus.dispose();
    super.dispose();
  }

  void _clear() {
    Rd16Data.clear(widget.trip.id);
    if (mounted) Navigator.of(context).maybePop();
  }

  void _setField(String key, String value) {
    final state = Rd16Data.stateOf(widget.trip.id);
    state.f[key] = value;
    if (state.er[key] != null) {
      setState(() => state.er[key] = null);
    }
  }

  Future<void> _save(String kind) async {
    final state = Rd16Data.stateOf(widget.trip.id);
    final errors = Rd16Data.validate(state);
    if (errors.isNotEmpty) {
      setState(() => state.er.addAll(errors));
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final first = errors.containsKey('n')
            ? _nameFocus
            : errors.containsKey('c')
                ? _nationalityFocus
                : _passportFocus;
        first.requestFocus();
      });
      return;
    }
    setState(() => state.busy = kind);
    await Future<void>.delayed(AppMotion.fast);
    if (!mounted) return;
    setState(() => state.busy = '');
    final nav = Navigator.of(context);
    nav.push<void>(MaterialPageRoute<void>(
      builder: (_) => Rd16DocScreen(trip: widget.trip),
    ));
    Rd16Flow.toast(context, '${L10n.rd16Saved} "${Rd16Data.createdName(kind)}" ${L10n.rd16IntoDownloads}');
  }

  Widget _downloadButton(String kind, String label, IconData icon, AppButtonVariant variant) {
    final state = Rd16Data.stateOf(widget.trip.id);
    return Expanded(
      child: AppButton(
        label: state.busy == kind ? L10n.rd16Busy : label,
        icon: state.busy == kind ? null : icon,
        variant: variant,
        onPressed: state.busy.isEmpty ? () => _save(kind) : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = Rd16Data.stateOf(widget.trip.id);
    return PopScope<void>(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _clear();
      },
      child: Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: AppIconButton(
          icon: Icons.arrow_back,
          label: L10n.back,
          onPressed: _clear,
        ),
        title: Text(L10n.rd16VisaTitle, style: AppTypography.titleLg, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s3, AppSpace.s4, AppSpace.s4),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpace.s1, 0, AppSpace.s1, AppSpace.s3),
                  child: Text(
                    L10n.rd16VisaIntro,
                    style: AppTypography.body.copyWith(color: AppColors.textSecondary),
                  ),
                ),
                Rd16Style.field(
                  label: L10n.rd16FullName,
                  controller: _name,
                  uppercase: true,
                  focusNode: _nameFocus,
                  error: state.er['n'],
                  onChanged: (v) => _setField('n', v),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s1, AppSpace.s5, 0),
                  child: Text(
                    L10n.rd16FullNameHint,
                    style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                  ),
                ),
                Rd16Style.field(
                  label: L10n.rd16Nationality,
                  controller: _nationality,
                  hint: L10n.rd16NationalityHint,
                  focusNode: _nationalityFocus,
                  error: state.er['c'],
                  onChanged: (v) => _setField('c', v),
                ),
                Rd16Style.field(
                  label: L10n.rd16PassportNo,
                  controller: _passport,
                  uppercase: true,
                  focusNode: _passportFocus,
                  error: state.er['p'],
                  onChanged: (v) => _setField('p', v),
                ),
                Rd16Style.field(
                  label: L10n.rd16Contact,
                  controller: _contact,
                  onChanged: (v) => _setField('m', v),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s5, AppSpace.s4, AppSpace.s1),
                  child: Text(
                    L10n.rd16Purpose,
                    style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s2, AppSpace.s4, AppSpace.s4),
                  child: Wrap(
                    spacing: AppSpace.s2,
                    runSpacing: AppSpace.s2,
                    children: [
                      for (var i = 0; i < Rd16Data.whyLabels.length; i++)
                        _PurposeChip(
                          label: Rd16Data.whyLabels[i],
                          selected: state.why == i,
                          onTap: () => setState(() => state.why = i),
                        ),
                    ],
                  ),
                ),
                Rd16Style.notice(
                  icon: Icons.shield_outlined,
                  text: L10n.rd16PrivacyNote,
                  background: AppColors.primaryContainer,
                  foreground: AppColors.onPrimaryContainer,
                ),
                Rd16Style.notice(
                  icon: Icons.info_outline,
                  text: L10n.rd16Disclaimer,
                  background: AppColors.warningContainer,
                  foreground: AppColors.onWarningContainer,
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s2, AppSpace.s4, AppSpace.s4),
            color: AppColors.background,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: AppSpace.s1, bottom: AppSpace.s2),
                  child: Text(
                    L10n.rd16Download,
                    style: AppTypography.bodySm.copyWith(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Row(
                  children: [
                    _downloadButton('pdf', L10n.rd16PdfShort, Icons.picture_as_pdf_outlined, AppButtonVariant.primary),
                    const SizedBox(width: AppSpace.s2),
                    _downloadButton('img', L10n.rd16ImageShort, Icons.image_outlined, AppButtonVariant.tonal),
                    const SizedBox(width: AppSpace.s2),
                    _downloadButton('doc', L10n.rd16WordShort, Icons.description_outlined, AppButtonVariant.tonal),
                  ],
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

class _PurposeChip extends StatelessWidget {
  const _PurposeChip({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        selected: selected,
        label: label,
        child: Material(
          color: selected ? AppColors.primaryContainer : AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(AppRadius.pill),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AppSize.touchMin),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4, vertical: AppSpace.s2),
                child: Center(
                  child: Text(
                    label,
                    style: AppTypography.bodyMd.copyWith(
                      color: selected ? AppColors.onPrimaryContainer : AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}

class Rd16DocScreen extends StatelessWidget {
  const Rd16DocScreen({super.key, required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    final state = Rd16Data.stateOf(trip.id);
    final bed = Rd16Data.accommodationOf(trip);
    final f = state.f;

    final fields = <(String, String)>[
      ('Full name', (f['n'] ?? '').toUpperCase()),
      ('Nationality', f['c'] ?? ''),
      ('Passport No.', (f['p'] ?? '').toUpperCase()),
      ('Purpose', Rd16Data.whyEn[state.why]),
      ('Contact', (f['m'] ?? '').trim().isEmpty ? '—' : f['m']!),
    ];
    final ink = AppExpenseColors.values[4];
    final ink600 = AppExpenseColors.values[2];
    final ink100 = AppColors.surfaceVariant;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: AppIconButton(
          icon: Icons.close,
          label: L10n.rd16CloseFile,
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Text(
          L10n.rd16DocumentTitle,
          style: AppTypography.titleMd,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          AppIconButton(
            icon: Icons.share_outlined,
            label: L10n.rd16SendFile,
            onPressed: () => Rd16Flow.toast(context, L10n.rd16SentOther),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s3, AppSpace.s4, AppSpace.s4),
        children: [
          Container(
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
                  Text(L10n.rd16DocumentTitle, style: AppTypography.paperTitle.copyWith(color: ink)),
                  const SizedBox(height: AppSpace.s1),
                  Text(
                    'Viet Nam · ${dm(Rd16Data.dayAt(trip, 0))} – ${dm(Rd16Data.dayAt(trip, trip.days.length - 1))}/${Rd16Data.dayAt(trip, 0).year}',
                    style: AppTypography.paper.copyWith(color: ink600),
                  ),
                  const SizedBox(height: AppSpace.s3),
                  for (final (label, value) in fields) ...[
                    Text(label, style: AppTypography.paperHead.copyWith(color: ink600)),
                    Text(value, style: AppTypography.paper.copyWith(color: ink)),
                    const SizedBox(height: AppSpace.s2),
                  ],
                  const SizedBox(height: AppSpace.s2),
                  Table(
                    columnWidths: const {
                      0: FixedColumnWidth(44),
                      1: FixedColumnWidth(64),
                      2: FlexColumnWidth(),
                      3: FlexColumnWidth(),
                    },
                    defaultVerticalAlignment: TableCellVerticalAlignment.top,
                    children: [
                      TableRow(
                        decoration: BoxDecoration(
                          border: Border(bottom: BorderSide(color: ink, width: 2)),
                        ),
                        children: [
                          _docHead('Date', ink600),
                          _docHead('City', ink600),
                          _docHead('Accommodation', ink600),
                          _docHead('Plan', ink600),
                        ],
                      ),
                      for (var d = 0; d < trip.days.length; d++)
                        TableRow(
                          decoration: BoxDecoration(
                            border: Border(bottom: BorderSide(color: ink100)),
                          ),
                          children: [
                            _docCell(dm(Rd16Data.dayAt(trip, d)), ink600),
                            _docCell(Rd16Data.cityOf(trip), ink),
                            _docCell(d < trip.days.length - 1 ? bed : '—', ink),
                            _docCell(
                            trip.days[d].stops
                                    .map((s) => s.name)
                                    .join(', ')
                                    .isEmpty
                                ? '—'
                                : trip.days[d].stops.map((s) => s.name).join(', '),
                            ink,
                          ),
                          ],
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpace.s4),
                  Text(L10n.rd16DocDisclaimer, style: AppTypography.paper.copyWith(color: ink600)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _docHead(String text, Color color) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
        child: Text(text, style: AppTypography.paperHead.copyWith(color: color)),
      );

  Widget _docCell(String text, Color color) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
        child: Text(text, style: AppTypography.paper.copyWith(color: color)),
      );
}
