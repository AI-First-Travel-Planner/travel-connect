import 'package:flutter/material.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_overlay.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/place_image.dart';
import '../data/rd11_data.dart';

class Rd11MemoryTab extends StatefulWidget {
  const Rd11MemoryTab({super.key, required this.trip});

  final dynamic trip;

  @override
  State<Rd11MemoryTab> createState() => _Rd11MemoryTabState();
}

class _Rd11MemoryTabState extends State<Rd11MemoryTab> {
  final _title = TextEditingController();
  final _story = TextEditingController();
  String _photo = '';
  bool _addMenu = false;

  @override
  void initState() {
    super.initState();
    Rd11Data.seed(widget.trip);
  }

  @override
  void dispose() {
    _title.dispose();
    _story.dispose();
    super.dispose();
  }

  List<Rd11Memory> get _items => Rd11Data.memoriesOf(widget.trip.id);

  Future<void> _openRoll(bool forCover) async {
    String? picked;
    await showAppSheet<void>(
      context: context,
      child: Rd11CoverRoll(
        photo: forCover ? Rd11Data.coverOf(widget.trip) : '',
        title: forCover ? L10n.rd11CoverTitle : L10n.rd11ChoosePhoto,
        onPick: (p) {
          picked = p;
          Navigator.pop(context);
        },
      ),
    );
    if (picked != null && mounted) {
      if (forCover) {
        setState(() => Rd11Data.covers[widget.trip.id] = picked!);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(L10n.rd11CoverDone)));
      } else {
        _openMemoryEditor(null, picked!);
      }
    }
  }

  void _openMemoryEditor(int? index, [String? photo]) {
    setState(() => _addMenu = false);
    final existing = index == null ? null : _items[index];
    _photo = existing?.photo ?? photo ?? Rd11Data.roll.first;
    _title.text = existing?.title ?? '';
    _story.text = existing?.story ?? '';
    showAppSheet<void>(
      context: context,
      child: _MemoryEditor(
        photo: _photo,
        titleController: _title,
        storyController: _story,
        isNew: index == null,
        onSave: () {
          final item = Rd11Memory(photo: _photo, title: _title.text.trim(), story: _story.text.trim());
          final list = List<Rd11Memory>.from(_items);
          if (index == null) {
            list.insert(0, item);
          } else if (index < list.length) {
            list[index] = item;
          }
          Rd11Data.setMemories(widget.trip.id, list);
          Navigator.pop(context);
          setState(() {});
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(L10n.rd11MemorySaved)));
        },
        onRemove: index == null
            ? null
            : () {
                final list = List<Rd11Memory>.from(_items);
                if (index < list.length) list.removeAt(index);
                Rd11Data.setMemories(widget.trip.id, list);
                Navigator.pop(context);
                setState(() {});
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(L10n.rd11MemoryRemoved)));
              },
        onClose: () => Navigator.pop(context),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = _items;
    return Stack(
      children: [
        ListView(
          padding: items.isEmpty ? EdgeInsets.zero : const EdgeInsets.only(bottom: 110),
          children: [
            _Cover(
              photo: Rd11Data.photoOf(widget.trip),
              title: widget.trip.title,
              subtitle: '${widget.trip.dayCount} ${L10n.dayN}',
              people: widget.trip.people ?? 1,
              activities: widget.trip.days.fold(0, (t, d) => t + d.stops.length),
              onBack: () => Navigator.of(context).maybePop(),
              onChangeCover: () => _openRoll(true),
            ),
            if (items.isEmpty)
              _EmptyMemory(
                onPick: () => _openRoll(false),
                onSnap: () => _openMemoryEditor(null, Rd11Data.roll.first),
              )
            else
              _MemoryGrid(items: items, onTap: (i) => _openMemoryEditor(i)),
          ],
        ),
        if (items.isNotEmpty)
          Positioned(
            right: AppSpace.s4,
            bottom: AppSpace.s5,
            child: _AddMenu(
              open: _addMenu,
              onToggle: () => setState(() => _addMenu = !_addMenu),
              onPick: () => _openRoll(false),
              onSnap: () => _openMemoryEditor(null, Rd11Data.roll.first),
              onClose: () => setState(() => _addMenu = false),
            ),
          ),
      ],
    );
  }
}

class Rd11CoverRoll extends StatelessWidget {
  const Rd11CoverRoll({super.key, required this.photo, required this.title, required this.onPick});

  final String photo;
  final String title;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) => Container(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.8),
        decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
        padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s2, AppSpace.s4, AppSpace.s5),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: Text(title, style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary))),
                AppIconButton(icon: Icons.close, label: L10n.rd11Close, onPressed: () => Navigator.pop(context)),
              ],
            ),
            const SizedBox(height: AppSpace.s3),
            SingleChildScrollView(
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 6,
                  crossAxisSpacing: 6,
                  childAspectRatio: 1,
                ),
                itemCount: Rd11Data.roll.length,
                itemBuilder: (_, i) {
                  final p = Rd11Data.roll[i];
                  final selected = p == photo;
                  return Semantics(
                    button: true,
                    selected: selected,
                    label: '${L10n.rd11PhotoLabel} ${i + 1}',
                    child: Material(
                      color: AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(16),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () => onPick(p),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            PlaceImage(name: p),
                            if (selected)
                              Positioned(
                                right: AppSpace.s2,
                                top: AppSpace.s2,
                                child: Container(
                                  decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.surface),
                                  child: Icon(Icons.check_circle, size: 24, color: AppColors.primary),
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
          ],
        ),
      );
}

class _MemoryGrid extends StatelessWidget {
  const _MemoryGrid({required this.items, required this.onTap});

  final List<Rd11Memory> items;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.all(AppSpace.s4),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: InkWell(
              onTap: () => onTap(0),
              child: SizedBox(
                height: 236,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    PlaceImage(name: items[0].photo),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: AppOverlay.scrimShort,
                        ),
                      ),
                    ),
                    if (items[0].title.isNotEmpty)
                      Align(
                        alignment: Alignment.bottomLeft,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(AppSpace.s3 + 2, 32, AppSpace.s3 + 2, AppSpace.s3),
                          child: Text(
                            items[0].title,
                            style: AppTypography.bodyMd.copyWith(color: AppColors.onPrimary),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (items.length > 1)
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpace.s4, 0, AppSpace.s4, AppSpace.s4),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 1,
              ),
              itemCount: items.length - 1,
              itemBuilder: (_, j) {
                final index = j + 1;
                final item = items[index];
                return ClipRRect(
                  borderRadius: BorderRadius.circular(22),
                  child: InkWell(
                    onTap: () => onTap(index),
                    child: SizedBox(
                      height: 172,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          PlaceImage(name: item.photo),
                          const DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: AppOverlay.scrimShort,
                              ),
                            ),
                          ),
                          if (item.title.isNotEmpty)
                            Align(
                              alignment: Alignment.bottomLeft,
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(AppSpace.s3 + 2, 32, AppSpace.s3 + 2, AppSpace.s3),
                                child: Text(
                                  item.title,
                                  style: AppTypography.bodySm.copyWith(color: AppColors.onPrimary),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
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
      ],
    );
  }
}

class _Cover extends StatelessWidget {
  const _Cover({
    required this.photo,
    required this.title,
    required this.subtitle,
    required this.people,
    required this.activities,
    required this.onBack,
    required this.onChangeCover,
  });

  final String photo;
  final String title;
  final String subtitle;
  final int people;
  final int activities;
  final VoidCallback onBack;
  final VoidCallback onChangeCover;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 248,
        child: Stack(
          fit: StackFit.expand,
          children: [
            PlaceImage(name: photo),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: AppOverlay.scrim,
                  stops: [0, 0.6, 1],
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(AppSpace.s3 + 2, 56, AppSpace.s3 + 2, AppSpace.s2),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(title, style: AppTypography.titleXl.copyWith(color: AppColors.onPrimary), maxLines: 2, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 2),
                    Text(
                      '$subtitle  •  $people ${L10n.rd11PeopleCount}  •  $activities hoạt động',
                      style: AppTypography.bodySm.copyWith(color: AppColors.onPrimary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              top: MediaQuery.paddingOf(context).top + AppSpace.s1,
              left: AppSpace.s1,
              right: AppSpace.s1,
              child: Row(
                children: [
                  _CircleIcon(icon: Icons.arrow_back, label: L10n.back, onTap: onBack),
                  const Spacer(),
                  _CircleIcon(icon: Icons.image_outlined, label: L10n.rd11ChangeCover, onTap: onChangeCover),
                ],
              ),
            ),
          ],
        ),
      );
}

class _CircleIcon extends StatelessWidget {
  const _CircleIcon({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: label,
        child: Material(
          color: AppOverlay.bar,
          shape: const CircleBorder(),
          child: InkWell(
            onTap: onTap,
            customBorder: const CircleBorder(),
            child: SizedBox(
              width: AppSize.touchMin,
              height: AppSize.touchMin,
              child: Icon(icon, color: AppColors.onPrimary),
            ),
          ),
        ),
      );
}

class _EmptyMemory extends StatelessWidget {
  const _EmptyMemory({required this.onPick, required this.onSnap});

  final VoidCallback onPick;
  final VoidCallback onSnap;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(AppSpace.s5, 64, AppSpace.s5, AppSpace.s6),
        child: Column(
          children: [
            SizedBox(
              width: 220,
              height: 104,
              child: Stack(
                children: [
                  Positioned(
                    right: 0,
                    top: AppSpace.s5,
                    child: Semantics(
                      button: true,
                      label: L10n.rd11MemoryPick,
                      tooltip: L10n.rd11MemoryPick,
                      child: Material(
                        color: AppColors.primaryContainer,
                        shape: const CircleBorder(),
                        child: InkWell(
                          onTap: onPick,
                          customBorder: const CircleBorder(),
                          child: SizedBox(
                            width: AppSize.touchMin,
                            height: AppSize.touchMin,
                            child: Icon(Icons.photo_library_outlined, color: AppColors.primary),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 68,
                    child: Semantics(
                      button: true,
                      label: L10n.rd11MemorySnap,
                      tooltip: L10n.rd11MemorySnap,
                      child: Tooltip(
                        message: L10n.rd11MemorySnap,
                        child: Material(
                          color: AppColors.primary,
                          shape: const CircleBorder(),
                          child: InkWell(
                            onTap: onSnap,
                            customBorder: const CircleBorder(),
                            child: SizedBox(
                              width: 84,
                              height: 84,
                              child: Icon(Icons.camera_alt, size: 34, color: AppColors.onPrimary),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpace.s5),
            Text(L10n.rd11MemoryEmptyTitle, style: AppTypography.titleSm.copyWith(color: AppColors.textPrimary)),
            const SizedBox(height: AppSpace.s1),
            Text(
              L10n.rd11MemoryEmptyHint,
              textAlign: TextAlign.center,
              style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
            ),
          ],
        ),
      );
}

class _AddMenu extends StatelessWidget {
  const _AddMenu({required this.open, required this.onToggle, required this.onPick, required this.onSnap, required this.onClose});

  final bool open;
  final VoidCallback onToggle;
  final VoidCallback onPick;
  final VoidCallback onSnap;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (open) ...[
          Material(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            elevation: AppElevation.dialog,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                InkWell(
                  onTap: onSnap,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: AppSize.touchMin),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.camera_alt_outlined, color: AppColors.primary),
                          const SizedBox(width: AppSpace.s3),
                          Text(L10n.rd11MemorySnap, style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary)),
                        ],
                      ),
                    ),
                  ),
                ),
                Divider(height: 1, color: AppColors.surfaceVariant),
                InkWell(
                  onTap: onPick,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: AppSize.touchMin),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.photo_library_outlined, color: AppColors.primary),
                          const SizedBox(width: AppSpace.s3),
                          Text(L10n.rd11MemoryPick, style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary)),
                        ],
                      ),
                    ),
                  ),
                ),
                Divider(height: 1, color: AppColors.surfaceVariant),
                InkWell(
                  onTap: onClose,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: AppSize.touchMin),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.close, color: AppColors.textSecondary),
                          const SizedBox(width: AppSpace.s3),
                          Text(L10n.rd11Close, style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary)),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.s2),
        ],
        FloatingActionButton(
          onPressed: onToggle,
          tooltip: L10n.rd11MemoryAdd,
          child: const Icon(Icons.add),
        ),
      ],
    );
  }
}

class _MemoryEditor extends StatelessWidget {
  const _MemoryEditor({
    required this.photo,
    required this.titleController,
    required this.storyController,
    required this.isNew,
    required this.onSave,
    this.onRemove,
    required this.onClose,
  });

  final String photo;
  final TextEditingController titleController;
  final TextEditingController storyController;
  final bool isNew;
  final VoidCallback onSave;
  final VoidCallback? onRemove;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
        padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s2, AppSpace.s4, AppSpace.s5),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      isNew ? L10n.rd11MemoryNew : L10n.rd11MemoryTitle,
                      style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary),
                    ),
                  ),
                  AppIconButton(icon: Icons.close, label: L10n.rd11Close, onPressed: onClose),
                ],
              ),
              const SizedBox(height: AppSpace.s3),
              ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: PlaceImage(name: photo, height: 220, width: double.infinity),
              ),
              const SizedBox(height: AppSpace.s4),
              TextField(
                controller: titleController,
                style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary),
                decoration: InputDecoration(
                  hintText: L10n.rd11MemoryCaption,
                  hintStyle: AppTypography.bodyMd.copyWith(color: AppColors.textMuted),
                  filled: true,
                  fillColor: AppColors.surfaceVariant,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: AppSpace.s3),
              TextField(
                controller: storyController,
                maxLines: 3,
                style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary),
                decoration: InputDecoration(
                  hintText: L10n.rd11MemoryStory,
                  hintStyle: AppTypography.bodyMd.copyWith(color: AppColors.textMuted),
                  filled: true,
                  fillColor: AppColors.surfaceVariant,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: AppSpace.s4),
              Row(
                children: [
                  if (onRemove != null) ...[
                    Expanded(
                      child: AppButton(label: L10n.rd11Remove, variant: AppButtonVariant.text, onPressed: onRemove),
                    ),
                    const SizedBox(width: AppSpace.s2),
                  ],
                  Expanded(child: AppButton(label: L10n.rd11Save, onPressed: onSave)),
                ],
              ),
            ],
          ),
        ),
      );
}
