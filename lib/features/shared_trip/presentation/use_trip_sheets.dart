import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_icons.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/format/date_time_format.dart';
import '../../../core/format/money_format.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../../../core/shared/community/domain/community_models.dart';
import '../../../core/shared/community/presentation/community_widgets.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_widgets.dart';
import '../state/shared_trip_controller.dart';

enum UseTripChoice { copy, openCopy, adjust }

/// Tấm "Dùng lịch này" (RD-10f). Đã chép thì dòng đầu mở lại bản đã chép, không tạo trùng.
Future<UseTripChoice?> showUseTripSheet(BuildContext context, SharedTripSummary trip, {required bool copied}) =>
    showAppSheet<UseTripChoice>(context: context, child: _UseTripSheet(trip: trip, copied: copied));

/// Tấm hỏi ngày đi, ngân sách, số người; trả mã chuyến và `isNew`, `null` là chưa chép.
Future<({String tripId, bool isNew})?> showCopyTripSheet(BuildContext context, SharedTripSummary trip) =>
    showModalBottomSheet<({String tripId, bool isNew})>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      // Vuốt đóng bỏ qua PopScope, lại dễ mất những gì đã nhập.
      enableDrag: false,
      builder: (sheet) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(sheet).bottom),
        child: _CopyTripSheet(trip: trip),
      ),
    );

/// Ô số: chỉ giữ chữ số, bỏ số 0 đầu; [grouped] thì chấm phân nghìn.
class DigitsFormatter extends TextInputFormatter {
  const DigitsFormatter({required this.maxDigits, this.grouped = false});

  final int maxDigits;
  final bool grouped;

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '').replaceFirst(RegExp(r'^0+'), '');
    if (digits.length > maxDigits) return oldValue;
    final text = grouped && digits.isNotEmpty ? formatVnd(int.parse(digits)).split(' ').first : digits;
    return TextEditingValue(text: text, selection: TextSelection.collapsed(offset: text.length));
  }
}

/// Số đang nhập; trống là `null`.
int? digitsValue(String text) => int.tryParse(text.replaceAll('.', ''));

/// Ô tiền hoặc ô số dùng chung cho tấm chép và màn Nhờ AI chỉnh.
class NumberInput extends StatelessWidget {
  const NumberInput({
    super.key,
    required this.label,
    required this.fieldKey,
    required this.controller,
    this.hint,
    this.money = false,
    this.error,
    this.onChanged,
  });

  final String label;
  final Key fieldKey;
  final TextEditingController controller;
  final String? hint;
  final bool money;
  final String? error;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) => AppField(
        label: label,
        error: error,
        child: Row(
          children: [
            Expanded(
              child: Semantics(
                label: label,
                child: TextField(
                  key: fieldKey,
                  controller: controller,
                  keyboardType: TextInputType.number,
                  inputFormatters: [DigitsFormatter(maxDigits: money ? 12 : 2, grouped: money)],
                  style: AppTypography.money.copyWith(color: AppColors.textPrimary),
                  decoration: InputDecoration.collapsed(
                    hintText: hint,
                    hintStyle: AppTypography.body.copyWith(color: AppColors.textMuted, fontWeight: FontWeight.w400),
                  ),
                  onChanged: onChanged,
                ),
              ),
            ),
            if (money) Text(formatVnd(0).split(' ').last, style: AppTypography.money),
          ],
        ),
      );
}

class _SheetHeader extends StatelessWidget {
  const _SheetHeader({required this.title, required this.subtitle, this.onClose});

  final String title;
  final String subtitle;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(header: true, child: Text(title, style: AppTypography.titleSm)),
                Text(subtitle, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
              ],
            ),
          ),
          AppIconButton(icon: AppIcons.x, label: context.l10n.sharedTripClose, onPressed: onClose),
        ],
      );
}

class _UseTripSheet extends StatelessWidget {
  const _UseTripSheet({required this.trip, required this.copied});

  final SharedTripSummary trip;
  final bool copied;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    void pick(UseTripChoice choice) => Navigator.pop(context, choice);
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpace.s4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _SheetHeader(title: l10n.sharedTripUse, subtitle: trip.title, onClose: () => Navigator.pop(context)),
            const SizedBox(height: AppSpace.s4),
            _Option(
              icon: copied ? AppIcons.checkCircle : AppIcons.copy,
              title: copied ? l10n.sharedTripOpenCopy : l10n.sharedTripCopy,
              subtitle: copied ? l10n.sharedTripOpenCopyHint : l10n.sharedTripCopyHint,
              onTap: () => pick(copied ? UseTripChoice.openCopy : UseTripChoice.copy),
            ),
            const SizedBox(height: AppSpace.s3),
            _Option(
              icon: AppIcons.sparkleFill,
              title: l10n.adjustTripTitle,
              subtitle: l10n.sharedTripAdjustHint,
              highlight: true,
              onTap: () => pick(UseTripChoice.adjust),
            ),
          ],
        ),
      ),
    );
  }
}

class _Option extends StatelessWidget {
  const _Option({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.highlight = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool highlight;

  @override
  Widget build(BuildContext context) => Material(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(AppSpace.s3, AppSpace.s4, AppSpace.s4, AppSpace.s4),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: highlight ? AppColors.primary : AppColors.surface,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Icon(icon, size: 26, color: highlight ? AppColors.onPrimary : AppColors.primary),
                ),
                const SizedBox(width: AppSpace.s3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: AppTypography.subtitle.copyWith(fontWeight: FontWeight.w700)),
                      Text(subtitle, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpace.s2),
                Icon(AppIcons.caretRight, size: 18, color: AppColors.textSecondary),
              ],
            ),
          ),
        ),
      );
}

class _CopyTripSheet extends ConsumerStatefulWidget {
  const _CopyTripSheet({required this.trip});

  final SharedTripSummary trip;

  @override
  ConsumerState<_CopyTripSheet> createState() => _CopyTripSheetState();
}

class _CopyTripSheetState extends ConsumerState<_CopyTripSheet> {
  final _budget = TextEditingController();
  final _travelers = TextEditingController();
  final _dateField = GlobalKey();
  final _budgetField = GlobalKey();
  final _travelersField = GlobalKey();
  DateTime? _start;
  String? _error;

  /// Ô trong biểu mẫu mà `fieldErrors` của máy chủ có thể gắn vào (TASK-113 FR-T113-5), theo thứ tự trên màn.
  late final _copyFields = {'startDate': _dateField, 'budgetVnd': _budgetField, 'travelerCount': _travelersField};

  /// Câu lỗi máy chủ trả cho từng ô, khoá là tên ô.
  Map<String, String> _fieldErrors = const {};

  /// Ô đầu tiên trên màn đang có lỗi máy chủ; `null` là không có.
  String? get _firstFieldError => _copyFields.keys.where(_fieldErrors.containsKey).firstOrNull;

  /// Đã bấm chép khi còn thiếu ô; từ đó báo lỗi dưới từng ô còn thiếu.
  bool _showMissing = false;

  @override
  void initState() {
    super.initState();
    // Ngày gốc đã qua thì để trống cho người dùng chọn.
    final original = DateTime.tryParse(widget.trip.startDate ?? '');
    final today = ref.read(sharedTripTodayProvider);
    if (original != null && !original.isBefore(today) && !original.isAfter(_lastDate(today))) _start = original;
  }

  @override
  void dispose() {
    _budget.dispose();
    _travelers.dispose();
    super.dispose();
  }

  static DateTime _lastDate(DateTime today) => DateTime(today.year + 2, today.month, today.day);

  static String _iso(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> _pickDate() async {
    final today = ref.read(sharedTripTodayProvider);
    final picked = await showDatePicker(
      context: context,
      initialDate: _start ?? today,
      currentDate: today,
      firstDate: today,
      lastDate: _lastDate(today),
      helpText: context.l10n.sharedTripStartDate,
    );
    if (picked == null || !mounted) return;
    setState(() => _start = picked);
    _clearFieldError('startDate');
  }

  /// Người dùng sửa ô nào thì câu lỗi máy chủ của ô đó hết đúng.
  void _clearFieldError(String field) => setState(() => _fieldErrors = {..._fieldErrors}..remove(field));

  /// Chờ câu lỗi dựng xong rồi mới cuộn.
  void _scrollTo(GlobalKey field) => WidgetsBinding.instance.addPostFrameCallback((_) {
        final target = field.currentContext;
        if (target != null) Scrollable.ensureVisible(target, duration: AppMotion.base);
      });

  Future<void> _submit() async {
    final start = _start;
    final budget = digitsValue(_budget.text);
    if (start == null || budget == null) {
      setState(() {
        _error = null;
        _fieldErrors = const {};
        _showMissing = true;
      });
      _scrollTo(start == null ? _dateField : _budgetField);
      return;
    }
    setState(() {
      _error = null;
      _fieldErrors = const {};
    });
    final result = await ref.read(copyTripControllerProvider(widget.trip.id).notifier).submit(
          startDate: _iso(start),
          budgetVnd: budget,
          travelerCount: digitsValue(_travelers.text),
        );
    if (!mounted || result == null) return;
    switch (result) {
      case Ok(:final value):
        Navigator.pop(context, value);
      case Err(:final failure):
        _showFailure(failure);
    }
  }

  /// `fieldErrors` về đúng ô; câu chung chỉ hiện khi không có `fieldErrors` hoặc còn lỗi không gắn được vào ô nào.
  void _showFailure(Failure failure) {
    final errors = failure is ApiFailure ? failure.fieldErrors : const <FieldError>[];
    final onFields = <String, String>{};
    for (final e in errors) {
      if (_copyFields.containsKey(e.field)) onFields.putIfAbsent(e.field, () => e.messageVi);
    }
    final allAttached = errors.isNotEmpty && errors.every((e) => _copyFields.containsKey(e.field));
    setState(() {
      _fieldErrors = onFields;
      _error = allAttached ? null : communityFailureText(context, failure);
    });
    final first = _copyFields[_firstFieldError];
    if (first != null) _scrollTo(first);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final busy = ref.watch(copyTripControllerProvider(widget.trip.id));
    final start = _start;
    final budget = digitsValue(_budget.text);
    final firstFieldError = _firstFieldError;
    // Đang chép thì giữ tấm lại để còn nhận kết quả.
    return PopScope(
      canPop: !busy,
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpace.s4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _SheetHeader(
                title: l10n.sharedTripCopy,
                subtitle: widget.trip.title,
                onClose: busy ? null : () => Navigator.pop(context),
              ),
              const SizedBox(height: AppSpace.s4),
              // Trình đọc màn hình tự đọc lỗi của ô thiếu, hoặc ô máy chủ báo lỗi, đầu tiên.
              Semantics(
                container: true,
                liveRegion: (_showMissing && start == null) || firstFieldError == 'startDate',
                child: AppField(
                  key: _dateField,
                  label: l10n.sharedTripStartDate,
                  error: _showMissing && start == null ? l10n.sharedTripDateRequired : _fieldErrors['startDate'],
                  child: InkWell(
                    key: const Key('sharedTripDateField'),
                    onTap: _pickDate,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: AppSize.touchMin),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          start == null ? l10n.sharedTripPickDate : formatCalendarDate(_iso(start)),
                          style: AppTypography.body.copyWith(
                            color: start == null ? AppColors.textMuted : AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpace.s3),
              Semantics(
                container: true,
                liveRegion: (_showMissing && start != null && budget == null) || firstFieldError == 'budgetVnd',
                child: NumberInput(
                  key: _budgetField,
                  label: l10n.sharedTripBudget,
                  error: _showMissing && budget == null ? l10n.sharedTripBudgetRequired : _fieldErrors['budgetVnd'],
                  fieldKey: const Key('sharedTripBudgetField'),
                  controller: _budget,
                  money: true,
                  onChanged: (_) => _clearFieldError('budgetVnd'),
                ),
              ),
              const SizedBox(height: AppSpace.s3),
              Semantics(
                container: true,
                liveRegion: firstFieldError == 'travelerCount',
                child: NumberInput(
                  key: _travelersField,
                  label: l10n.sharedTripTravelers,
                  fieldKey: const Key('sharedTripTravelersField'),
                  controller: _travelers,
                  hint: l10n.sharedTripOptional,
                  error: _fieldErrors['travelerCount'],
                  onChanged: (_) => _clearFieldError('travelerCount'),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: AppSpace.s3),
                Semantics(
                  liveRegion: true,
                  child: Text(_error!, style: AppTypography.bodySm.copyWith(color: AppColors.error)),
                ),
              ],
              const SizedBox(height: AppSpace.s4),
              AppButton(
                label: l10n.sharedTripCopySubmit,
                block: true,
                busy: busy,
                dimmed: start == null || budget == null,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
