import 'package:flutter/material.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_overlay.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_mascot.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/place_image.dart';
import '../data/rd11_data.dart';
import 'rd11_memory_tab.dart';

class Rd11NotesTab extends StatefulWidget {
  const Rd11NotesTab({super.key, required this.trip});

  final dynamic trip;

  @override
  State<Rd11NotesTab> createState() => _Rd11NotesTabState();
}

class _Rd11NotesTabState extends State<Rd11NotesTab> {
  final _input = TextEditingController();
  final _edit = TextEditingController();
  bool _task = false;

  @override
  void initState() {
    super.initState();
    Rd11Data.seed(widget.trip);
  }

  @override
  void dispose() {
    _input.dispose();
    _edit.dispose();
    super.dispose();
  }

  List<Rd11Note> get _items => Rd11Data.notesOf(widget.trip.id);

  void _setItems(List<Rd11Note> next) {
    Rd11Data.setNotes(widget.trip.id, next);
    setState(() {});
  }

  void _send() {
    final text = _input.text.trim();
    if (text.isEmpty) return;
    _setItems([..._items, Rd11Note(text: text, task: _task)]);
    _input.clear();
  }

  void _toggle(int index) {
    final old = _items[index];
    final next = List<Rd11Note>.from(_items);
    next[index] = Rd11Note(text: old.text, task: old.task, done: !old.done);
    _setItems(next);
  }

  void _openEdit(int index) {
    _edit.text = _items[index].text;
    showAppSheet<void>(
      context: context,
      child: _NoteEditor(
        isTask: _items[index].task,
        controller: _edit,
        onSave: () {
          final text = _edit.text.trim();
          if (text.isEmpty) return;
          final old = _items[index];
          final next = List<Rd11Note>.from(_items);
          next[index] = Rd11Note(text: text, task: old.task, done: old.done);
          _setItems(next);
          Navigator.pop(context);
        },
        onRemove: () {
          final next = List<Rd11Note>.from(_items);
          next.removeAt(index);
          _setItems(next);
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(L10n.rd11NoteRemoved)));
        },
        onClose: () => Navigator.pop(context),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = _items;
    final todo = <(Rd11Note, int)>[];
    final notes = <(Rd11Note, int)>[];
    for (var i = 0; i < items.length; i++) {
      (items[i].task ? todo : notes).add((items[i], i));
    }
    final done = todo.where((x) => x.$1.done).length;
    return Stack(
      children: [
        ListView(
          padding: const EdgeInsets.only(bottom: 16),
          children: [
            _Cover(
              photo: Rd11Data.photoOf(widget.trip),
              title: widget.trip.title,
              subtitle: '${widget.trip.dayCount} ${L10n.dayN}',
              people: widget.trip.people ?? 1,
              activities: widget.trip.days.fold(0, (t, d) => t + d.stops.length),
              onBack: () => Navigator.of(context).maybePop(),
              onChangeCover: () => showAppSheet<void>(
                context: context,
                child: Rd11CoverRoll(
                  photo: Rd11Data.coverOf(widget.trip),
                  title: L10n.rd11CoverTitle,
                  onPick: (p) {
                    Rd11Data.covers[widget.trip.id] = p;
                    Navigator.pop(context);
                    setState(() {});
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(L10n.rd11CoverDone)));
                  },
                ),
              ),
            ),
            if (items.isEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpace.s5, 72, AppSpace.s5, AppSpace.s6),
                child: Column(
                  children: [
                    const AppMascot(size: 132, mood: MascotMood.hi),
                    const SizedBox(height: AppSpace.s3),
                    Text(L10n.rd11NotesEmpty, style: AppTypography.titleSm.copyWith(color: AppColors.textPrimary)),
                    const SizedBox(height: AppSpace.s1),
                    Text(
                      L10n.rd11NotesEmptyHint,
                      textAlign: TextAlign.center,
                      style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            if (todo.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpace.s4, 26, AppSpace.s4, 6),
                child: Row(
                  children: [
                    Text(L10n.rd11Todo, style: AppTypography.titleLg.copyWith(color: AppColors.textPrimary)),
                    const Spacer(),
                    Text('${L10n.rd11TodoDone} $done/${todo.length}', style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4),
                child: _Box(children: [
                  for (final (item, index) in todo)
                    _TodoRow(
                      item: item,
                      onCheck: () => _toggle(index),
                      onOpen: () => _openEdit(index),
                    ),
                ]),
              ),
            ],
            if (notes.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpace.s4, 26, AppSpace.s4, 8),
                child: Text(L10n.rd11Note, style: AppTypography.titleLg.copyWith(color: AppColors.textPrimary)),
              ),
              for (final (item, index) in notes)
                Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpace.s4, 0, AppSpace.s4, 10),
                  child: Material(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(22),
                    child: InkWell(
                      onTap: () => _openEdit(index),
                      borderRadius: BorderRadius.circular(22),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                        child: Text(
                          item.text,
                          style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary),
                          softWrap: true,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ],
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(8, 10, 8, 18),
              color: AppColors.background,
              child: Row(
                children: [
                  Semantics(
                    button: true,
                    selected: _task,
                    label: L10n.rd11TodoHint,
                    child: Material(
                      color: _task ? AppColors.primaryContainer : AppOverlay.transparent,
                      shape: const CircleBorder(),
                      child: InkWell(
                        onTap: () => setState(() => _task = !_task),
                        customBorder: const CircleBorder(),
                        child: SizedBox(
                          width: AppSize.touchMin,
                          height: AppSize.touchMin,
                          child: Icon(Icons.checklist, color: _task ? AppColors.primary : AppColors.textPrimary),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: SizedBox(
                      height: AppSize.touchMin,
                      child: TextField(
                        controller: _input,
                        onChanged: (_) => setState(() {}),
                        onSubmitted: (_) => _send(),
                        style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary),
                        decoration: InputDecoration(
                          hintText: _task ? L10n.rd11TodoHint : L10n.rd11NoteHint,
                          hintStyle: AppTypography.bodyMd.copyWith(color: AppColors.textMuted),
                          filled: true,
                          fillColor: AppColors.surfaceVariant,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 18),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Semantics(
                    button: true,
                    label: L10n.rd11Send,
                    child: Material(
                      color: AppOverlay.transparent,
                      shape: const CircleBorder(),
                      child: InkWell(
                        onTap: _input.text.trim().isEmpty ? null : _send,
                        customBorder: const CircleBorder(),
                        child: SizedBox(
                          width: AppSize.touchMin,
                          height: AppSize.touchMin,
                          child: Icon(
                            Icons.send,
                            color: _input.text.trim().isEmpty ? AppColors.textMuted.withValues(alpha: 0.4) : AppColors.primary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Box extends StatelessWidget {
  const _Box({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(24),
          boxShadow: AppShadows.card,
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(children: children),
      );
}

class _TodoRow extends StatelessWidget {
  const _TodoRow({required this.item, required this.onCheck, required this.onOpen});

  final Rd11Note item;
  final VoidCallback onCheck;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) => Column(
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSize.touchMin + 4),
            child: Row(
              children: [
                Semantics(
                  button: true,
                  label: item.text,
                  child: Material(
                    color: AppOverlay.transparent,
                    child: InkWell(
                      onTap: onCheck,
                      customBorder: const CircleBorder(),
                      child: SizedBox(
                        width: AppSize.touchMin,
                        height: AppSize.touchMin,
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              color: item.done ? AppColors.primary : AppOverlay.transparent,
                              borderRadius: BorderRadius.circular(8),
                              border: item.done ? null : Border.all(color: AppColors.border, width: 2),
                            ),
                            child: item.done ? Icon(Icons.check, size: 16, color: AppColors.onPrimary) : null,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Material(
                    color: AppOverlay.transparent,
                    child: InkWell(
                      onTap: onCheck,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Text(
                          item.text,
                          style: AppTypography.bodyMd.copyWith(
                            color: item.done ? AppColors.textMuted : AppColors.textPrimary,
                            decoration: item.done ? TextDecoration.lineThrough : null,
                          ),
                          softWrap: true,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: AppColors.surfaceVariant),
        ],
      );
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

class _NoteEditor extends StatelessWidget {
  const _NoteEditor({
    required this.isTask,
    required this.controller,
    required this.onSave,
    required this.onRemove,
    required this.onClose,
  });

  final bool isTask;
  final TextEditingController controller;
  final VoidCallback onSave;
  final VoidCallback onRemove;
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
                      isTask ? L10n.rd11Todo : L10n.rd11Note,
                      style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary),
                    ),
                  ),
                  AppIconButton(icon: Icons.close, label: L10n.rd11Close, onPressed: onClose),
                ],
              ),
              const SizedBox(height: AppSpace.s3),
              TextField(
                controller: controller,
                maxLines: 3,
                minLines: 2,
                style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary),
                decoration: InputDecoration(
                  hintText: L10n.rd11Content,
                  hintStyle: AppTypography.bodyMd.copyWith(color: AppColors.textMuted),
                  filled: true,
                  fillColor: AppColors.surfaceVariant,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: AppSpace.s4),
              Row(
                children: [
                  Expanded(child: AppButton(label: L10n.rd11Remove, variant: AppButtonVariant.text, onPressed: onRemove)),
                  const SizedBox(width: AppSpace.s2),
                  Expanded(child: AppButton(label: L10n.rd11Save, onPressed: onSave)),
                ],
              ),
            ],
          ),
        ),
      );
}
