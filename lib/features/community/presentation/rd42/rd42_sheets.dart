import 'package:flutter/material.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_overlay.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/strings.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../../core/widgets/place_image.dart';
import '../../data/rd06_data.dart';
import '../../data/rd42_data.dart';
import '../rd06/rd06_screen.dart';
import '../rd06/rd06_widgets.dart';
import '../rd09_style.dart';
import 'rd42_give_screen.dart';

const _photoPool = <String>[
  'banhkhot',
  'sontra',
  'danang',
  'hoianst',
  'hoian',
  'hue',
  'vungtau',
  'dalat',
  'nhatrang',
  'palms',
];

Future<List<String>?> showRd42RollSheet(BuildContext context, {required int remain}) {
  return showAppSheet<List<String>>(
    context: context,
    child: Rd42RollSheet(remain: remain),
  );
}

class Rd42RollSheet extends StatefulWidget {
  const Rd42RollSheet({super.key, required this.remain});

  final int remain;

  @override
  State<Rd42RollSheet> createState() => _Rd42RollSheetState();
}

class _Rd42RollSheetState extends State<Rd42RollSheet> {
  final Set<String> _picked = {};

  @override
  Widget build(BuildContext context) {
    final left = widget.remain - _picked.length;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s2, AppSpace.s5, AppSpace.s6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Rd09Style.sheetHeader(
              L10n.rd42ChoosePhoto,
              subtitle: L10n.rd42MorePhotos(left < 0 ? 0 : left),
              onClose: () => Navigator.of(context).pop(),
            ),
            const SizedBox(height: AppSpace.s3),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: AppSpace.s2,
                crossAxisSpacing: AppSpace.s2,
                childAspectRatio: 1,
              ),
              itemCount: _photoPool.length,
              itemBuilder: (_, i) {
                final key = _photoPool[i];
                final on = _picked.contains(key);
                return Material(
                  color: AppOverlay.transparent,
                  child: InkWell(
                    onTap: () => _toggle(key),
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(AppRadius.lg),
                          child: PlacePhoto(name: key),
                        ),
                        if (on)
                          Positioned(
                            right: AppSpace.s1,
                            top: AppSpace.s1,
                            child: Container(
                              constraints: const BoxConstraints(minHeight: 32, minWidth: 32),
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(Icons.check, size: 20, color: AppColors.onPrimary),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: AppSpace.s4),
            AppButton(
              label: L10n.done,
              block: true,
              onPressed: _picked.isEmpty ? null : () => Navigator.of(context).pop(_picked.toList()),
            ),
          ],
        ),
      ),
    );
  }

  void _toggle(String key) {
    setState(() {
      if (_picked.contains(key)) {
        _picked.remove(key);
      } else if (_picked.length < widget.remain) {
        _picked.add(key);
      }
    });
  }
}

String rd42StatusLabel(Rd42Entry entry) {
  return switch (entry.status) {
    'ok' => entry.what != null ? L10n.rd42Updated : L10n.rd42Accepted,
    'no' => L10n.rd42Rejected,
    _ => L10n.rd42Wait,
  };
}

Future<void> showRd42OneSheet(
  BuildContext context, {
  required Rd42Entry entry,
  required VoidCallback onChanged,
}) {
  return showAppSheet<void>(
    context: context,
    child: Rd42OneSheet(entry: entry, onChanged: onChanged),
  );
}

class Rd42OneSheet extends StatefulWidget {
  const Rd42OneSheet({super.key, required this.entry, required this.onChanged});

  final Rd42Entry entry;
  final VoidCallback onChanged;

  @override
  State<Rd42OneSheet> createState() => _Rd42OneSheetState();
}

class _Rd42OneSheetState extends State<Rd42OneSheet> {
  @override
  Widget build(BuildContext context) {
    final entry = widget.entry;
    final isNew = Rd42Store.newEntries.contains(entry);
    final pending = entry.status == 'wait';
    final photos = entry.photos.isNotEmpty
        ? entry.photos
        : Rd06Data.photosOf(entry.name);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s2, AppSpace.s5, AppSpace.s6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Rd09Style.sheetHeader(
              entry.name,
              subtitle: '${rd42StatusLabel(entry)} · ${L10n.rd42SentOn(entry.at)}',
              onClose: () => Navigator.of(context).pop(),
            ),
            if (photos.isNotEmpty) ...[
              const SizedBox(height: AppSpace.s3),
              SizedBox(
                height: 160,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.card),
                  child: PlacePhoto(name: photos.first),
                ),
              ),
            ],
            const SizedBox(height: AppSpace.s4),
            if (entry.what != null && entry.what!.isNotEmpty) _row(Icons.edit_outlined, entry.what!),
            if (entry.address != null && entry.address!.isNotEmpty)
              _row(Icons.location_on_outlined, entry.address!),
            if (entry.kind != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpace.s2),
                child: Rd06KindChip(kind: entry.kind!),
              ),
            if (entry.text.isNotEmpty) ...[
              const SizedBox(height: AppSpace.s2),
              Text(
                entry.text,
                style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary),
              ),
            ],
            if (entry.why != null && entry.why!.isNotEmpty) ...[
              const SizedBox(height: AppSpace.s3),
              _row(Icons.info_outline, entry.why!),
            ],
            if (entry.link.isNotEmpty) ...[
              const SizedBox(height: AppSpace.s2),
              _row(Icons.link, entry.link),
            ],
            const SizedBox(height: AppSpace.s5),
            if (pending && isNew) ...[
              AppButton(
                label: L10n.rd42Edit,
                icon: Icons.edit_outlined,
                variant: AppButtonVariant.secondary,
                block: true,
                onPressed: _edit,
              ),
              const SizedBox(height: AppSpace.s3),
            ],
            if (pending)
              AppButton(
                label: L10n.rd42Withdraw,
                icon: Icons.undo,
                variant: AppButtonVariant.destructive,
                block: true,
                onPressed: _withdraw,
              ),
            if (entry.status == 'ok') ...[
              AppButton(
                label: L10n.rd42OpenPlace,
                icon: Icons.place_outlined,
                block: true,
                onPressed: () {
                  Navigator.of(context).pop();
                  rd06OpenPlace(context, entry.name);
                },
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _row(IconData icon, String text) => Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpace.s2),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 22, color: AppColors.primary),
            const SizedBox(width: AppSpace.s3),
            Expanded(
              child: Text(
                text,
                style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary),
              ),
            ),
          ],
        ),
      );

  Future<void> _edit() async {
    final draft = Rd42Store.draftFromEntry(widget.entry);
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => Rd42GiveScreen(initialDraft: draft)),
    );
    if (!mounted) return;
    widget.onChanged();
    setState(() {});
  }

  void _withdraw() {
    final entry = widget.entry;
    final list = Rd42Store.newEntries.contains(entry) ? Rd42Store.newEntries : Rd42Store.fixes;
    final index = list.indexOf(entry);
    if (index < 0) return;
    final wasBad = entry.bad;
    final reportedBefore = Rd06Data.reported[entry.name];
    list.removeAt(index);
    if (wasBad) Rd06Data.reported.remove(entry.name);
    final changed = widget.onChanged;
    final messenger = ScaffoldMessenger.of(context);
    changed();
    Navigator.of(context).pop();
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(L10n.rd42WithdrawnToast),
        action: SnackBarAction(
          label: L10n.undo,
          onPressed: () {
            list.insert(index.clamp(0, list.length), entry);
            if (wasBad && reportedBefore != null) {
              Rd06Data.reported[entry.name] = reportedBefore;
            }
            changed();
          },
        ),
      ),
    );
  }
}
