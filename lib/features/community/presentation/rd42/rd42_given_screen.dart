import 'package:flutter/material.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/strings.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_mascot.dart';
import '../../../../core/widgets/place_image.dart';
import '../../data/rd06_data.dart';
import '../../data/rd42_data.dart';
import '../rd06/rd06_widgets.dart';
import 'rd42_give_screen.dart';
import 'rd42_sheets.dart';

class Rd42GivenScreen extends StatefulWidget {
  const Rd42GivenScreen({super.key});

  @override
  State<Rd42GivenScreen> createState() => _Rd42GivenScreenState();
}

class _Rd42GivenScreenState extends State<Rd42GivenScreen> {
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    _tab = Rd42Store.tab.clamp(0, 1);
  }

  List<Rd42Entry> get _items => Rd42Store.entriesOf(_tab);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: AppColors.surface.withValues(alpha: 0),
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          tooltip: L10n.back,
          icon: Icon(Icons.arrow_back, color: AppColors.textPrimary),
        ),
        titleSpacing: 0,
        actions: [
          IconButton(onPressed: _openGive, tooltip: L10n.rd42Title,
            icon: Icon(Icons.add, color: AppColors.textPrimary)),
        ],
        title: Text(
          L10n.rd42Mine,
          style: AppTypography.titleSm.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w700),
        ),
      ),
      body: Column(
        children: [
          _tabs(),
          Expanded(child: _items.isEmpty ? _empty() : _list()),
        ],
      ),
    );
  }

  Widget _tabs() {
    final labels = [L10n.rd42TabNew, L10n.rd42TabFix];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              child: Semantics(
                selected: i == _tab,
                button: true,
                child: InkWell(
                  onTap: () {
                    Rd42Store.tab = i;
                    setState(() => _tab = i);
                  },
                  child: Container(
                    constraints: const BoxConstraints(minHeight: AppSize.touchMin),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      border: i == _tab
                          ? Border(bottom: BorderSide(color: AppColors.textPrimary, width: 3))
                          : null,
                    ),
                    child: Text(
                      Rd42Store.entriesOf(i).isEmpty ? labels[i] : '${labels[i]} ${Rd42Store.entriesOf(i).length}',
                      style: AppTypography.bodySm.copyWith(
                        fontWeight: FontWeight.w700,
                        color: i == _tab ? AppColors.textPrimary : AppColors.textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _empty() {
    final isFix = _tab == 1;
    return ListView(
      padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s6, AppSpace.s5, AppSpace.s6),
      children: [
        Center(child: AppMascot(size: 132, mood: MascotMood.hi)),
        const SizedBox(height: AppSpace.s4),
        Text(
          isFix ? L10n.rd42EmptyFix : L10n.rd42EmptyNew,
          style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpace.s2),
        Text(
          isFix ? L10n.rd42EmptyFixHint : L10n.rd42EmptyNewHint,
          style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpace.s5),
        if (!isFix)
          Center(child: AppButton(label: L10n.rd42Title, onPressed: _openGive)),
      ],
    );
  }

  Widget _list() {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s3, AppSpace.s4, AppSpace.s6),
      itemCount: _items.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpace.s3),
      itemBuilder: (_, i) => _entryRow(_items[i]),
    );
  }

  Widget _entryRow(Rd42Entry entry) {
    final photos = entry.photos.isNotEmpty ? entry.photos : Rd06Data.photosOf(entry.name);
    final statusColor = switch (entry.status) {
      'ok' => AppColors.primary,
      'no' => AppColors.error,
      _ => AppColors.textSecondary,
    };
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.card),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _openOne(entry),
        child: Container(
          constraints: const BoxConstraints(minHeight: AppSize.touchMin),
          padding: const EdgeInsets.all(AppSpace.s3),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.surfaceVariant),
            borderRadius: BorderRadius.circular(AppRadius.card),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.lg),
                child: SizedBox(
                  width: 76,
                  height: 76,
                  child: photos.isEmpty
                      ? ColoredBox(
                          color: AppColors.surfaceVariant,
                          child: Icon(rd06KindIcon(entry.kind ?? 3), color: AppColors.primary),
                        )
                      : PlacePhoto(name: photos.first),
                ),
              ),
              const SizedBox(width: AppSpace.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.name,
                      style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (entry.what != null && entry.what!.isNotEmpty)
                      Text(
                        entry.what!,
                        style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      )
                    else if (entry.address != null && entry.address!.isNotEmpty)
                      Text(
                        entry.address!,
                        style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    if (entry.text.isNotEmpty)
                      Text(
                        entry.text,
                        style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    const SizedBox(height: AppSpace.s2),
                    Wrap(
                      spacing: AppSpace.s2,
                      runSpacing: AppSpace.s1,
                      children: [
                        _statusChip(rd42StatusLabel(entry), statusColor),
                        Text(
                          L10n.rd42SentOn(entry.at),
                          style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                    if (entry.why != null && entry.why!.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: AppSpace.s2),
                        child: Text(
                          entry.why!,
                          style: AppTypography.bodySm.copyWith(color: AppColors.error),
                        ),
                      ),
                  ],
                ),
              ),
              if (entry.kind != null) ...[
                const SizedBox(width: AppSpace.s2),
                Padding(
                  padding: const EdgeInsets.only(top: AppSpace.s1),
                  child: Rd06KindChip(kind: entry.kind!),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _statusChip(String label, Color color) => Container(
        constraints: const BoxConstraints(minHeight: 32),
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.s3),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        child: Text(
          label,
          style: AppTypography.caption.copyWith(color: color, fontWeight: FontWeight.w600),
        ),
      );

  Future<void> _openOne(Rd42Entry entry) async {
    await showRd42OneSheet(
      context,
      entry: entry,
      onChanged: () {
        if (mounted) setState(() {});
      },
    );
    if (mounted) setState(() {});
  }

  Future<void> _openGive() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => const Rd42GiveScreen(fromList: true)),
    );
    if (mounted) setState(() => _tab = Rd42Store.tab);
  }
}
