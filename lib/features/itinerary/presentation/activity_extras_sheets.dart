import 'package:flutter/material.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../../../core/shared/trip_expense/domain/trip_expense.dart';
import '../../../core/shared/trip_expense/presentation/expense_inputs.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/code_point_limit.dart';
import '../domain/itinerary.dart';

/// Ngân sách tối đa của một hoạt động (`itinerary-api.md` v0.21 §2.9).
const activityBudgetMax = 10000000000;

/// Nhóm chọn sẵn theo loại nơi, như quy tắc check-in (`checkin.md` §2, TASK-029 §11 A3).
ExpenseCategory? expenseCategoryFor(ActivityKind kind) => switch (kind) {
      ActivityKind.dining => ExpenseCategory.food,
      ActivityKind.lodging => ExpenseCategory.lodging,
      ActivityKind.attraction || ActivityKind.tour => ExpenseCategory.tickets,
      ActivityKind.unknown => null,
    };

String _failureText(BuildContext context, Failure failure) => switch (failure) {
      OfflineFailure() => context.l10n.stateOfflineMessage,
      ApiFailure() => failure.displayMessage ?? context.l10n.stateErrorMessage,
      _ => context.l10n.stateErrorMessage,
    };

class _SheetFrame extends StatelessWidget {
  const _SheetFrame({required this.title, this.sub, required this.children});

  final String title;
  final String? sub;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(title, style: AppTypography.titleMd),
          if (sub != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(sub!, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
            ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }
}

/// Tấm "Thêm dự phòng" (RD-57f). [load] trả tối đa bốn nơi; `null` khi hoạt động không còn.
Future<ActivityPlace?> showBackupSheet(
  BuildContext context, {
  required Future<Result<List<ActivityPlace>>?> Function() load,
}) =>
    showAppSheet<ActivityPlace>(context: context, child: _BackupSheet(load: load));

class _BackupSheet extends StatefulWidget {
  const _BackupSheet({required this.load});

  final Future<Result<List<ActivityPlace>>?> Function() load;

  @override
  State<_BackupSheet> createState() => _BackupSheetState();
}

class _BackupSheetState extends State<_BackupSheet> {
  late Future<Result<List<ActivityPlace>>?> _future = widget.load();

  @override
  Widget build(BuildContext context) {
    return _SheetFrame(
      title: L10n.activityBackupAdd,
      sub: L10n.activityBackupHint,
      children: [
        FutureBuilder<Result<List<ActivityPlace>>?>(
          future: _future,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(child: CircularProgressIndicator()),
              );
            }
            return switch (snap.data) {
              null || Ok(value: []) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Text(L10n.activityBackupNone, style: AppTypography.body.copyWith(color: AppColors.textSecondary)),
                ),
              Ok(:final value) => Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final place in value)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        minTileHeight: 56,
                        title: Text(place.name, style: AppTypography.body.copyWith(fontWeight: FontWeight.w600)),
                        subtitle: place.rating == null
                            ? null
                            : Text(
                                L10n.activityRatingPoints(place.rating!.toStringAsFixed(1)),
                                style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                              ),
                        trailing: Icon(Icons.add_circle_outline, color: AppColors.primary),
                        onTap: () => Navigator.of(context).pop(place),
                      ),
                  ],
                ),
              Err(:final failure) => AppBanner(
                  text: _failureText(context, failure),
                  tone: AppBannerTone.error,
                  action: TextButton(
                    // Khối lệnh, không dùng `=>`: setState không được nhận closure trả Future.
                    onPressed: () => setState(() {
                      _future = widget.load();
                    }),
                    style: TextButton.styleFrom(foregroundColor: AppColors.onPrimary),
                    child: Text(L10n.retry),
                  ),
                ),
            };
          },
        ),
      ],
    );
  }
}

/// Tấm "Thêm ghi chú": trả nội dung đã cắt khoảng trắng; huỷ là `null`. Ghi chú là PII, không log.
Future<String?> showNoteSheet(BuildContext context, {String? initial}) =>
    showAppSheet<String>(context: context, child: _NoteSheet(initial: initial));

class _NoteSheet extends StatefulWidget {
  const _NoteSheet({this.initial});

  final String? initial;

  @override
  State<_NoteSheet> createState() => _NoteSheetState();
}

class _NoteSheetState extends State<_NoteSheet> {
  late final _controller = TextEditingController(text: widget.initial ?? '');

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = _controller.text.trim();
    return _SheetFrame(
      title: L10n.activityNoteAdd,
      children: [
        AppField(
          label: L10n.activityNote,
          child: TextField(
            key: const Key('activity-note-field'),
            controller: _controller,
            autofocus: true,
            minLines: 2,
            maxLines: 5,
            // Máy chủ đếm 500 theo mã ký tự, không theo ký tự hiển thị (itinerary-api §2.9).
            inputFormatters: const [CodePointLimit(500)],
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              border: InputBorder.none,
              hintText: L10n.activityNoteHint,
            ),
          ),
        ),
        const SizedBox(height: 16),
        AppButton(
          label: L10n.activityNoteSave,
          block: true,
          onPressed: text.isEmpty ? null : () => Navigator.of(context).pop(text),
        ),
      ],
    );
  }
}

/// Tấm "Ngân sách cho nơi này": trả số > 0; huỷ là `null`.
Future<int?> showBudgetSheet(BuildContext context, {int? initial}) =>
    showAppSheet<int>(context: context, child: _BudgetSheet(initial: initial));

class _BudgetSheet extends StatefulWidget {
  const _BudgetSheet({this.initial});

  final int? initial;

  @override
  State<_BudgetSheet> createState() => _BudgetSheetState();
}

class _BudgetSheetState extends State<_BudgetSheet> {
  late final _controller = TextEditingController(
    text: widget.initial == null ? '' : money(widget.initial!).split(' ').first,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final value = parseMoney(_controller.text);
    return _SheetFrame(
      title: L10n.activityBudgetTitle,
      children: [
        AppField(
          label: L10n.expenseAmount,
          child: TextField(
            key: const Key('activity-budget-field'),
            controller: _controller,
            autofocus: true,
            keyboardType: TextInputType.number,
            inputFormatters: const [ThousandsFormatter(maxValue: activityBudgetMax)],
            onChanged: (_) => setState(() {}),
            style: AppTypography.titleMd,
            decoration: InputDecoration(border: InputBorder.none, suffixText: moneySuffix),
          ),
        ),
        const SizedBox(height: 16),
        AppButton(
          label: L10n.activityBudgetSave,
          block: true,
          onPressed: value == null || value <= 0 ? null : () => Navigator.of(context).pop(value),
        ),
      ],
    );
  }
}
