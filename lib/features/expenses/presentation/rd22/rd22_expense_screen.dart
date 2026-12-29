import 'package:flutter/material.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/strings.dart';
import '../../../../core/models/models.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../data/expense_models.dart';
import '../rd54/rd54_flow.dart';
import '../rd54/rd54_widgets.dart';
import 'rd22_sheets.dart';
import 'rd22_split_sheet.dart';
import 'rd22_widgets.dart';

class Rd22ExpenseArgs {
  const Rd22ExpenseArgs({
    required this.trip,
    this.draft,
    this.expenseIndex,
    this.originalExpense,
    this.day = -1,
    this.stopId,
    this.placeName = '',
    this.category,
    this.onSaved,
    this.onDeleted,
  });

  final Trip trip;
  final Rd22Draft? draft;
  final int? expenseIndex;
  final TripExpense? originalExpense;
  final int day;
  final int? stopId;
  final String placeName;
  final int? category;
  final VoidCallback? onSaved;
  final VoidCallback? onDeleted;
}

class Rd22ExpenseScreen extends StatefulWidget {
  const Rd22ExpenseScreen({super.key, required this.args});

  final Rd22ExpenseArgs args;

  static Future<void> open(BuildContext context, Rd22ExpenseArgs args) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => Rd22ExpenseScreen(args: args)),
    );
  }

  @override
  State<Rd22ExpenseScreen> createState() => _Rd22ExpenseScreenState();
}

class _Rd22ExpenseScreenState extends State<Rd22ExpenseScreen> {
  late final Rd22Draft _draft;
  late final String _original;
  late final TextEditingController _amount;
  late final TextEditingController _note;
  late final FocusNode _amountFocus;
  late final List<Rd22Member> _members;
  final DateTime _today = DateTime.now();

  @override
  void initState() {
    super.initState();
    final trip = widget.args.trip;
    Rd22Repository.syncFromStops(trip);
    final state = Rd22Repository.stateOf(trip.id);
    _members = Rd22Repository.membersOf(trip.id);
    if (widget.args.draft != null) {
      _draft = widget.args.draft!.copy();
    } else {
      final day = widget.args.day >= 0
          ? widget.args.day
          : (trip.days.isEmpty ? -1 : 0);
      _draft = Rd22Draft(
        amount: 0,
        note: '',
        group: widget.args.category ?? (widget.args.stopId != null ? 3 : null),
        day: day,
        stopId: widget.args.stopId,
        placeName: widget.args.placeName,
        payer: 0,
        shared: List<int>.of(_members.asMap().keys),
        how: 0,
      );
    }
    _original = _draft.signature();
    _amount = TextEditingController(text: Rd22Format.digits(_draft.amount));
    _note = TextEditingController(text: _draft.note);
    _amountFocus = FocusNode();
    if (widget.args.draft == null && state.expenses.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _amountFocus.requestFocus();
      });
    }
  }

  @override
  void dispose() {
    _amountFocus.dispose();
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  Trip get _trip => widget.args.trip;

  List<String> get _missing {
    final list = <String>[];
    if (_draft.amount <= 0) list.add(L10n.rd22MissingAmount);
    if (_draft.group == null) list.add(L10n.rd22MissingCategory);
    if (_draft.how == 2 &&
        _draft.amount > 0 &&
        Rd22Split.sumWeights(_draft.weights, _draft.shared) != _draft.amount) {
      list.add(L10n.rd22MissingSplit);
    }
    return list;
  }

  Future<void> _close() async {
    if (_draft.signature() == _original) {
      if (mounted) Navigator.of(context).pop();
      return;
    }
    final discard = await Rd22Sheets.confirmLeave(context);
    if (!mounted || discard != true) return;
    Navigator.of(context).pop();
  }

  Future<void> _save() async {
    if (_missing.isNotEmpty) return;
    _draft.note = _note.text.trim();
    final before = Rd22Repository.spent(_trip.id);
    final budget = Rd22Repository.budgetOf(_trip);
    Rd22Repository.save(_trip.id, _draft);
    final after = Rd22Repository.spent(_trip.id);
    final previous = widget.args.draft;
    if (previous != null && previous.stopId != _draft.stopId) {
      Rd22Repository.unlinkStop(_trip, previous);
    }
    if (_draft.stopId != null) {
      Rd22Repository.updateStop(_trip, _draft,
          previous: previous?.stopId == _draft.stopId ? previous : null);
    }
    widget.args.onSaved?.call();
    if (!mounted) return;
    final ratio = budget == null || budget <= 0 ? 0.0 : after / budget;
    final text = ratio > 1
        ? L10n.rd22SavedOver(money(after - budget!))
        : ratio >= 0.8
            ? L10n.rd22SavedPercent((ratio * 100).floor())
            : L10n.rd22Saved;
    if (before != after) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
    }
    Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final index = widget.args.expenseIndex;
    if (index == null) return;
    final trip = _trip;
    final removed = Rd22Repository.removeAt(trip.id, index);
    if (removed == null) return;
    Rd22Repository.unlinkStop(trip, removed);
    final refresh = widget.args.onDeleted;
    refresh?.call();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: const Text(L10n.rd22Deleted),
      action: SnackBarAction(label: L10n.undo, onPressed: () {
        Rd22Repository.insertAt(trip.id, index, removed);
        Rd22Repository.updateStop(trip, removed);
        refresh?.call();
      }),
    ));
    Navigator.of(context).pop();
  }

  Future<void> _openScan(bool read) async {
    final result = read
        ? await Rd54Flow.pick(context, read: true)
        : await showAppSheet<Rd54PickResult>(
            context: context,
            child: const _AttachPicker(),
          );
    if (!mounted || result == null) return;
    final image = result.image;
    final shouldFill = read && result.scan != null;
    setState(() {
      _draft.image = image;
      if (shouldFill) {
        Rd54Fill.apply(draft: _draft, trip: _trip, image: image);
        _amount.text = Rd22Format.digits(_draft.amount);
        _note.text = _draft.note;
      } else {
        _draft.scan = null;
      }
    });
  }

  Future<void> _viewReceipt() async {
    final image = _draft.image;
    if (image == null) return;
    await Rd54Flow.showImagePreview(context, image, () {
      if (mounted) setState(() { _draft.image = null; _draft.scan = null; });
    });
  }

  void _toggleShared(int i) {
    setState(() {
      if (_draft.shared.contains(i)) {
        if (_draft.shared.length < 2) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(L10n.rd22NeedOnePerson)));
          return;
        }
        _draft.shared.remove(i);
      } else {
        _draft.shared.add(i);
      }
      _draft.shared.sort();
      if (_draft.how == 2 || _draft.shared.length < 2) {
        _draft.how = 0;
        _draft.weights.clear();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final missing = _missing;
    final place = Rd22Format.placeOf(_trip, _draft);
    final shouldShowPayer = _members.length > 1;
    final each = _draft.how == 0 && _draft.shared.isNotEmpty && _draft.amount > 0
        ? L10n.rd22Each(money(_draft.amount ~/ _draft.shared.length))
        : '';
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (!didPop) await _close();
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpace.s1, AppSpace.s2, AppSpace.s2, AppSpace.s1),
                child: Row(
                  children: [
                    AppIconButton(icon: Icons.close, label: L10n.rd22CloseForm, onPressed: _close),
                    Expanded(
                      child: Text(
                        widget.args.expenseIndex == null ? L10n.addExpense : L10n.rd22EditExpense,
                        textAlign: TextAlign.center,
                        style: AppTypography.titleLg.copyWith(color: AppColors.textPrimary),
                      ),
                    ),
                    if (widget.args.expenseIndex != null)
                      AppIconButton(
                        icon: Icons.delete_outline,
                        label: L10n.rd22DeleteExpense,
                        onPressed: _delete,
                      )
                    else
                      const SizedBox(width: AppSize.touchMin),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s2, AppSpace.s4, AppSpace.s5),
                  children: [
                    Rd54Widgets.noteBanner(draft: _draft, onUseAmount: () {
                      setState(() {
                        _draft.amount = _draft.scan?.amount ?? 0;
                        _amount.text = Rd22Format.digits(_draft.amount);
                      });
                    }),
                    Container(
                      padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s4, AppSpace.s5, AppSpace.s3),
                      decoration: Rd22Widgets.card(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(L10n.expenseAmountLabel, style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary)),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _amount,
                                  focusNode: _amountFocus,
                                  keyboardType: TextInputType.number,
                                  style: AppTypography.display.copyWith(color: AppColors.textPrimary),
                                  onChanged: (v) {
                                    final clamped = v.length > 13 ? v.substring(0, 13) : v;
                                    final cursor = _amount.selection.baseOffset;
                                    final digitsBefore = clamped.substring(0, cursor.clamp(0, clamped.length)).replaceAll(RegExp(r'\D'), '').length;
                                    final formatted = Rd22Format.formatDigits(clamped);
                                    if (formatted == v) {
                                      setState(() => _draft.amount = Rd22Format.parseDigits(formatted));
                                      return;
                                    }
                                    var pos = 0;
                                    var seen = 0;
                                    while (pos < formatted.length && seen < digitsBefore) {
                                      if (formatted[pos] != '.') seen++;
                                      pos++;
                                    }
                                    _amount.value = TextEditingValue(
                                      text: formatted,
                                      selection: TextSelection.collapsed(offset: pos),
                                    );
                                    setState(() => _draft.amount = Rd22Format.parseDigits(formatted));
                                  },
                                  decoration: InputDecoration(
                                    hintText: L10n.rd22AmountHint,
                                    border: InputBorder.none,
                                    isDense: true,
                                    contentPadding: EdgeInsets.zero,
                                  ),
                                ),
                              ),
                              Text(L10n.rd22Currency, style: AppTypography.titleXl.copyWith(color: AppColors.textPrimary)),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Rd22Widgets.sectionTitle(L10n.expenseCategoryLabel),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        mainAxisExtent: 90,
                        crossAxisSpacing: AppSpace.s2,
                        mainAxisSpacing: AppSpace.s2,
                      ),
                      itemCount: rd22GroupIcons.length,
                      itemBuilder: (_, k) {
                        final selected = _draft.group == k;
                        return Material(
                          color: selected ? AppColors.primaryContainer : AppColors.surface,
                          borderRadius: BorderRadius.circular(AppRadius.lg + 4),
                          elevation: AppElevation.card,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(AppRadius.lg + 4),
                            onTap: () => setState(() => _draft.group = k),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Rd22Widgets.groupIcon(k, size: 40),
                                const SizedBox(height: AppSpace.s2),
                                Text(
                                  L10n.expenseCategories[k],
                                  style: AppTypography.bodySm.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: selected ? AppColors.onPrimaryContainer : AppColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                    Rd22Widgets.sectionTitle(L10n.expenseNoteHint),
                    TextField(
                      controller: _note,
                      style: AppTypography.body.copyWith(color: AppColors.textPrimary),
                      onChanged: (v) => _draft.note = v,
                      decoration: InputDecoration(
                        hintText: L10n.expenseNoteHint,
                        filled: true,
                        fillColor: AppColors.surface,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
                      ),
                    ),
                    const SizedBox(height: AppSpace.s4),
                    Container(
                      decoration: Rd22Widgets.card(),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        children: [
                          Rd22Widgets.sheetRow(
                            leading: Icon(Icons.calendar_today_outlined, color: AppColors.primary),
                            title: L10n.expenseDateLabel,
                            subtitle: Rd22Format.when(_trip, _draft.day, today: _today),
                            trailing: Icon(Icons.chevron_right, color: AppColors.textMuted),
                            onTap: () async {
                              final d = await Rd22Sheets.pickDate(context, trip: _trip, current: _draft.day, today: _today);
                              if (!mounted || d == null) return;
                              setState(() => _draft.day = d);
                            },
                          ),
                          Divider(height: 1, color: AppColors.surfaceVariant),
                          Rd22Widgets.sheetRow(
                            leading: Icon(Icons.location_on_outlined, color: AppColors.primary),
                            title: L10n.expensePlaceLabel,
                            subtitle: place.isEmpty ? L10n.expenseChoosePlaceHint : place,
                            trailing: Icon(Icons.chevron_right, color: AppColors.textMuted),
                            onTap: () async {
                              final picked = await Rd22Sheets.pickPlace(
                                context,
                                trip: _trip,
                                currentId: _draft.stopId,
                                currentName: _draft.placeName,
                              );
                              if (!mounted || picked == null) return;
                              setState(() {
                                _draft.stopId = picked.$1;
                                _draft.placeName = picked.$2 ?? '';
                              });
                            },
                          ),
                        ],
                      ),
                    ),
                    if (shouldShowPayer) ...[
                      Rd22Widgets.sectionTitle(L10n.rd22Payer),
                      Wrap(
                        spacing: AppSpace.s2,
                        runSpacing: AppSpace.s2,
                        children: [
                          for (var i = 0; i < _members.length; i++)
                            AppChip(
                              label: _members[i].name,
                              selected: _draft.payer == i,
                              leading: Rd22Widgets.avatar(_members[i]),
                              onPressed: () => setState(() => _draft.payer = i),
                            ),
                        ],
                      ),
                    ],
                    Rd22Widgets.sectionTitle(L10n.rd22SharedWith),
                    Wrap(
                      spacing: AppSpace.s2,
                      runSpacing: AppSpace.s2,
                      children: [
                        for (var i = 0; i < _members.length; i++)
                          AppChip(
                            label: _members[i].name,
                            selected: _draft.shared.contains(i),
                            leading: Rd22Widgets.avatar(_members[i]),
                            onPressed: () => _toggleShared(i),
                          ),
                        AppChip(
                          label: L10n.rd22AddMember,
                          selected: false,
                          icon: Icons.person_add_alt_1_outlined,
                          onPressed: () async {
                            final name = await Rd22Sheets.addMember(context);
                            if (!context.mounted || name == null || name.isEmpty) return;
                            final existing = _members.indexWhere((m) => m.name.toLowerCase() == name.toLowerCase());
                            if (existing >= 0) {
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(L10n.rd22DuplicateName)));
                              return;
                            }
                            Rd22Repository.addExtraMember(_trip.id, name);
                            setState(() {
                              _members.add(Rd22Member(name: name));
                              _draft.shared.add(_members.length - 1);
                              _draft.how = 0;
                              _draft.weights.clear();
                            });
                          },
                        ),
                      ],
                    ),
                    if (_draft.shared.length > 1) ...[
                      const SizedBox(height: AppSpace.s3),
                      Material(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        elevation: AppElevation.card,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(AppRadius.lg),
                          onTap: () async {
                            final result = await Rd22SplitSheet.open(
                              context,
                              draft: _draft,
                              members: _members,
                            );
                            if (!mounted || result == null) return;
                            setState(() {
                              _draft.how = result.how;
                              _draft.weights = result.weights;
                            });
                          },
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(minHeight: 56),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4, vertical: AppSpace.s2),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          rd22CutLabels[_draft.how],
                                          style: AppTypography.body.copyWith(color: AppColors.textPrimary),
                                        ),
                                        if (each.isNotEmpty)
                                          Text(each, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
                                      ],
                                    ),
                                  ),
                                  Icon(Icons.chevron_right, color: AppColors.textMuted),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                    Rd22Widgets.sectionTitle(L10n.rd22Receipt),
                    if (_draft.image != null)
                      Container(
                        padding: const EdgeInsets.all(AppSpace.s3),
                        decoration: Rd22Widgets.card(),
                        child: Row(
                          children: [
                            Expanded(
                              child: InkWell(
                                onTap: _viewReceipt,
                                child: Rd54Widgets.receiptThumb(_draft.image!, height: 72),
                              ),
                            ),
                            const SizedBox(width: AppSpace.s2),
                            AppIconButton(
                              icon: Icons.close,
                              label: L10n.rd22RemoveImage,
                              onPressed: () => setState(() { _draft.image = null; _draft.scan = null; }),
                            ),
                          ],
                        ),
                      )
                    else
                      Container(
                        decoration: Rd22Widgets.card(),
                        child: Rd22Widgets.sheetRow(
                          leading: Container(
                            width: 48,
                            height: 48,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: AppColors.primaryContainer,
                              borderRadius: BorderRadius.circular(AppRadius.md),
                            ),
                            child: Icon(Icons.image_outlined, color: AppColors.primary),
                          ),
                          title: L10n.rd22AddImage,
                          onTap: () => _openScan(false),
                        ),
                      ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s2, AppSpace.s4, AppSpace.s4),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  boxShadow: AppShadows.sheet,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (missing.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpace.s2),
                        child: Text(
                          L10n.rd22Missing(missing),
                          textAlign: TextAlign.center,
                          style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                        ),
                      ),
                    Row(
                      children: [
                        if (widget.args.expenseIndex == null) ...[
                          Expanded(
                            child: AppButton(
                              label: L10n.rd22ScanReceipt,
                              variant: AppButtonVariant.tonal,
                              icon: Icons.document_scanner_outlined,
                              block: true,
                              onPressed: () => _openScan(true),
                            ),
                          ),
                          const SizedBox(width: AppSpace.s2),
                        ],
                        Expanded(
                          child: AppButton(
                            label: widget.args.expenseIndex == null ? L10n.rd22AddExpenseAction : L10n.rd22Save,
                            block: true,
                            onPressed: missing.isEmpty ? _save : null,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AttachPicker extends StatelessWidget {
  const _AttachPicker();

  @override
  Widget build(BuildContext context) {
    return Rd22Widgets.sheet(
      context: context,
      title: L10n.rd54PickTitle,
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisExtent: 132,
          crossAxisSpacing: AppSpace.s2,
          mainAxisSpacing: AppSpace.s2,
        ),
        itemCount: Rd22Catalog.shotCount + 1,
        itemBuilder: (_, index) {
          if (index == 0) {
            return Material(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              child: InkWell(
                borderRadius: BorderRadius.circular(AppRadius.lg),
                onTap: () async {
                  final result = await Rd54Flow.capture(context, read: false);
                  if (context.mounted && result != null) Navigator.pop(context, result);
                },
                child: Center(
                  child: Icon(Icons.camera_alt_outlined, size: 34, color: AppColors.onPrimary),
                ),
              ),
            );
          }
          return Material(
            color: AppColors.surfaceVariant,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => Navigator.pop(context, Rd54PickResult(index)),
              child: Rd54Widgets.receiptThumb(index),
            ),
          );
        },
      ),
    );
  }
}
