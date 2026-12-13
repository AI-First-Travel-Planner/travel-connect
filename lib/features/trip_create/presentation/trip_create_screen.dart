import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/formatting/money_input_formatter.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/date_range_sheet.dart';
import 'destination_order_screen.dart';
import 'destination_picker_screen.dart';
import 'trip_options_screen.dart';

const _chipSubtle = Color(0xFFF0FDFA);
const _chipBorder = Color(0xFF99D5CC);
const _hintColor = Color(0xFF94A3B8);

/// Screen 03 · Tạo chuyến đi (1/2) — frame Figma 13:234 (393x852).
///
/// Đợt này chỉ dựng giao diện + tương tác nhập/chọn dữ liệu (mock),
/// chưa nối REST API. Nội dung cuộn được khi màn thấp hoặc khi bàn phím mở;
/// bottom action bar cố định ở đáy (trên bàn phím).
///
/// Form bắt đầu trống; chỉ ghi nhận giá trị khi người dùng nhập hoặc chọn.
/// "Tiếp tục" kiểm tra trường bắt buộc và báo ngay dưới ô cần sửa.
/// Bước 2 là route riêng đẩy lên, nên quay lại vẫn giữ dữ liệu đã nhập.
class TripCreateScreen extends StatefulWidget {
  const TripCreateScreen({super.key});

  @override
  State<TripCreateScreen> createState() => _TripCreateScreenState();
}

class _TripCreateScreenState extends State<TripCreateScreen> {
  final _budgetController = TextEditingController();
  final _departController = TextEditingController();
  final _returnController = TextEditingController();
  final _destinations = <String>[];

  /// Lựa chọn ở bước 2 giữ tại màn 03 để sửa bước 1 rồi Tiếp tục
  /// không làm mất lựa chọn đã nhập.
  final _optionsDraft = TripOptionsDraft();

  DateTime? _departDate;
  DateTime? _returnDate;

  String? _destinationError;
  String? _departError;
  String? _returnError;
  String? _budgetError;

  final _destinationKey = GlobalKey();
  final _dateRangeKey = GlobalKey();
  final _budgetKey = GlobalKey();

  @override
  void dispose() {
    _budgetController.dispose();
    _departController.dispose();
    _returnController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime d) {
    final dd = d.day.toString().padLeft(2, '0');
    final mm = d.month.toString().padLeft(2, '0');
    return '$dd/$mm/${d.year}';
  }

  Future<void> _pickDate({required bool isDepart}) async {
    final picked = await showDateRangeSheet(
      context,
      depart: _departDate,
      returnDate: _returnDate,
      focus: isDepart ? RangeField.depart : RangeField.returning,
    );
    if (picked == null) return;
    setState(() {
      _departDate = picked.depart;
      _returnDate = picked.returnDate;
      _departController.text = _formatDate(picked.depart);
      _returnController.text = _formatDate(picked.returnDate);
      _departError = null;
      _returnError = null;
    });
  }

  Future<void> _openDestinationPicker() async {
    final picked = await Navigator.of(context).push<List<String>>(
      MaterialPageRoute<List<String>>(
        builder: (_) => DestinationPickerScreen(initial: _destinations),
      ),
    );
    if (picked == null || !mounted) return;
    var result = picked;
    if (picked.length >= 2) {
      final ordered = await Navigator.of(context).push<List<String>>(
        MaterialPageRoute<List<String>>(
          builder: (_) => DestinationOrderScreen(initial: picked),
        ),
      );
      if (ordered == null) return;
      result = ordered;
    }
    if (!mounted) return;
    setState(() {
      _destinations
        ..clear()
        ..addAll(result);
      _destinationError = null;
    });
  }

  Future<void> _openDestinationOrder() async {
    final ordered = await Navigator.of(context).push<List<String>>(
      MaterialPageRoute<List<String>>(
        builder: (_) => DestinationOrderScreen(initial: _destinations),
      ),
    );
    if (ordered == null || !mounted) return;
    setState(() {
      _destinations
        ..clear()
        ..addAll(ordered);
      _destinationError = null;
    });
  }

  void _removeDestination(String name) {
    setState(() {
      _destinations.remove(name);
      if (_destinations.isNotEmpty) _destinationError = null;
    });
  }

  void _onContinue() {
    final budget = parseThousands(_budgetController.text);
    final today = DateTime.now();
    final startOfToday = DateTime(today.year, today.month, today.day);

    setState(() {
      _destinationError = _destinations.isEmpty
          ? 'Vui lòng chọn ít nhất một điểm đến.'
          : null;
      _departError = _departDate == null
          ? 'Vui lòng chọn ngày đi.'
          : (_departDate!.isBefore(startOfToday)
                ? 'Ngày đi không được trước ngày hiện tại.'
                : null);
      _returnError = _returnDate == null
          ? 'Vui lòng chọn ngày về.'
          : (_departDate != null && _returnDate!.isBefore(_departDate!)
                ? 'Ngày về không được trước ngày đi.'
                : null);
      _budgetError = _budgetController.text.trim().isEmpty
          ? 'Vui lòng nhập ngân sách.'
          : (budget == null || budget <= 0
                ? 'Ngân sách phải lớn hơn 0.'
                : null);
    });

    final firstErrorKey = _destinationError != null
        ? _destinationKey
        : (_departError != null || _returnError != null)
        ? _dateRangeKey
        : _budgetError != null
        ? _budgetKey
        : null;

    if (firstErrorKey != null) {
      final ctx = firstErrorKey.currentContext;
      if (ctx != null) {
        Scrollable.ensureVisible(
          ctx,
          duration: const Duration(milliseconds: 250),
          alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        );
      }
      return;
    }

    // Bước 2 là route riêng: quay lại (pop) vẫn giữ nguyên dữ liệu đã nhập.
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TripOptionsScreen(
          draft: _optionsDraft,
          destinations: List.of(_destinations),
          departDate: _formatDate(_departDate!),
          returnDate: _formatDate(_returnDate!),
          budget: budget!,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final labelStyle = (textTheme.bodyMedium ?? const TextStyle()).copyWith(
      color: AppColors.textPrimary,
      fontSize: 14,
      fontWeight: FontWeight.w500,
    );
    final valueStyle = (textTheme.bodyMedium ?? const TextStyle()).copyWith(
      color: AppColors.textPrimary,
      fontSize: 14,
      fontWeight: FontWeight.w400,
    );
    final helperStyle = (textTheme.bodySmall ?? const TextStyle()).copyWith(
      color: const Color(0xFF64748B),
      fontSize: 12,
      height: 16 / 12,
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Top App Bar (Figma 393x56, nền trắng).
            Container(
              height: 56,
              color: AppColors.surface,
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(Icons.arrow_back),
                    tooltip: 'Quay lại',
                  ),
                  Expanded(
                    child: Text(
                      'Tạo chuyến đi',
                      style: (textTheme.bodyMedium ?? const TextStyle())
                          .copyWith(
                            color: AppColors.textPrimary,
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ),
                ],
              ),
            ),
            // Content cuộn được; bottom bar ở dưới cố định.
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Step indicator (Figma 361x32).
                    Text(
                      'Bước 1/2 · Thông tin bắt buộc',
                      style: labelStyle.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Expanded(child: _ProgressSegment(active: true)),
                        const SizedBox(width: 8),
                        const Expanded(child: _ProgressSegment(active: false)),
                      ],
                    ),
                    const SizedBox(height: 20),
                    // Điểm đến.
                    Column(
                      key: _destinationKey,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text('Điểm đến', style: labelStyle),
                        const SizedBox(height: 4),
                        _DestinationField(
                          destinations: _destinations,
                          style: valueStyle,
                          hintStyle: valueStyle.copyWith(color: _hintColor),
                          onTap: _openDestinationPicker,
                          onRemove: _removeDestination,
                          hasError: _destinationError != null,
                        ),
                        const SizedBox(height: 4),
                        if (_destinationError != null)
                          _FieldError(_destinationError!)
                        else
                          Text(
                            'Chạm để chọn một hoặc nhiều điểm đến tại Việt Nam',
                            style: helperStyle,
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (_destinations.length >= 2)
                      Wrap(
                        spacing: 16,
                        runSpacing: 4,
                        alignment: WrapAlignment.spaceBetween,
                        children: [
                          _DestinationAction(
                            icon: Icons.swap_vert,
                            label: 'Sắp xếp thứ tự',
                            onTap: _openDestinationOrder,
                          ),
                          _DestinationAction(
                            icon: Icons.add,
                            label: 'Thêm điểm đến khác',
                            onTap: _openDestinationPicker,
                          ),
                        ],
                      )
                    else
                      Align(
                        alignment: Alignment.centerRight,
                        child: _DestinationAction(
                          icon: Icons.add,
                          label: 'Thêm điểm đến khác',
                          onTap: _openDestinationPicker,
                        ),
                      ),
                    const SizedBox(height: 8),
                    // Ngày đi / Ngày về (Figma 361x96, hai ô cách 12).
                    Row(
                      key: _dateRangeKey,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Ngày đi', style: labelStyle),
                              const SizedBox(height: 4),
                              _InputField(
                                controller: _departController,
                                icon: Icons.calendar_month_outlined,
                                style: valueStyle,
                                hint: 'Chọn ngày đi',
                                readOnly: true,
                                onTap: () => _pickDate(isDepart: true),
                                hasError: _departError != null,
                              ),
                              if (_departError != null) ...[
                                const SizedBox(height: 4),
                                _FieldError(_departError!),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Ngày về', style: labelStyle),
                              const SizedBox(height: 4),
                              _InputField(
                                controller: _returnController,
                                icon: Icons.calendar_month_outlined,
                                style: valueStyle,
                                hint: 'Chọn ngày về',
                                readOnly: true,
                                onTap: () => _pickDate(isDepart: false),
                                hasError: _returnError != null,
                              ),
                              if (_returnError != null) ...[
                                const SizedBox(height: 4),
                                _FieldError(_returnError!),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    // Tổng ngân sách.
                    Column(
                      key: _budgetKey,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text('Tổng ngân sách (VND)', style: labelStyle),
                        const SizedBox(height: 4),
                        _InputField(
                          controller: _budgetController,
                          icon: Icons.account_balance_wallet_outlined,
                          style: valueStyle,
                          hint: 'Ví dụ: 8.000.000',
                          keyboardType: TextInputType.number,
                          inputFormatters: const [
                            ThousandsSeparatorFormatter(),
                          ],
                          hasError: _budgetError != null,
                          onChanged: (value) {
                            if (_budgetError == null) return;
                            final parsed = parseThousands(value);
                            final valid =
                                value.trim().isNotEmpty &&
                                parsed != null &&
                                parsed > 0;
                            if (valid) {
                              setState(() => _budgetError = null);
                            }
                          },
                        ),
                        const SizedBox(height: 4),
                        if (_budgetError != null)
                          _FieldError(_budgetError!)
                        else
                          Text(
                            'Chỉ để tham khảo. Lịch trình vẫn hiển thị nếu '
                            'vượt ngân sách và sẽ ghi rõ số tiền vượt.',
                            style: helperStyle,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            // Bottom action bar (Figma 393x73, nền trắng, viền trên nhạt).
            Container(
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(top: BorderSide(color: Color(0xFFF1F5F9))),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: FilledButton(
                onPressed: _onContinue,
                child: const Text('Tiếp tục'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DestinationAction extends StatelessWidget {
  const _DestinationAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 18),
      label: Text(label),
      style: TextButton.styleFrom(
        foregroundColor: AppColors.primary,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        minimumSize: const Size(0, 40),
        tapTargetSize: MaterialTapTargetSize.padded,
        textStyle: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

class _ProgressSegment extends StatelessWidget {
  const _ProgressSegment({required this.active});

  final bool active;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 4,
      decoration: BoxDecoration(
        color: active ? AppColors.primary : const Color(0xFFE2E8F0),
        borderRadius: BorderRadius.circular(999),
      ),
    );
  }
}

class _InputField extends StatelessWidget {
  const _InputField({
    required this.controller,
    required this.icon,
    required this.style,
    this.hint,
    this.readOnly = false,
    this.onTap,
    this.onChanged,
    this.keyboardType,
    this.inputFormatters,
    this.hasError = false,
  });

  final TextEditingController controller;
  final IconData icon;
  final TextStyle style;
  final String? hint;
  final bool readOnly;
  final VoidCallback? onTap;
  final ValueChanged<String>? onChanged;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final bool hasError;

  static const _errorColor = Color(0xFFDC2626);

  OutlineInputBorder _border(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide(color: color),
  );

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: TextField(
        controller: controller,
        readOnly: readOnly,
        onTap: onTap,
        onChanged: onChanged,
        keyboardType: keyboardType,
        inputFormatters: inputFormatters,
        style: style,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: style.copyWith(color: const Color(0xFF94A3B8)),
          prefixIcon: Icon(
            icon,
            size: 20,
            color: hasError ? _errorColor : AppColors.textSecondary,
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
          enabledBorder: hasError ? _border(_errorColor) : null,
          focusedBorder: hasError ? _border(_errorColor) : null,
          border: hasError ? _border(_errorColor) : null,
        ),
      ),
    );
  }
}

class _FieldError extends StatelessWidget {
  const _FieldError(this.message);

  final String message;

  static const _errorColor = Color(0xFFDC2626);

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 1),
          child: Icon(Icons.error_outline, size: 14, color: _errorColor),
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            message,
            style: const TextStyle(
              fontSize: 12,
              height: 1.4,
              color: _errorColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

class _DestinationField extends StatelessWidget {
  const _DestinationField({
    required this.destinations,
    required this.style,
    required this.hintStyle,
    required this.onTap,
    required this.onRemove,
    this.hasError = false,
  });

  final List<String> destinations;
  final TextStyle style;
  final TextStyle hintStyle;
  final VoidCallback onTap;
  final ValueChanged<String> onRemove;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: double.infinity,
        constraints: const BoxConstraints(minHeight: 52),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: hasError ? const Color(0xFFDC2626) : AppColors.outline,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Icon(
                Icons.place_outlined,
                size: 20,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: destinations.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text('Chọn điểm đến', style: hintStyle),
                    )
                  : Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final name in destinations)
                          Container(
                            padding: const EdgeInsets.only(
                              left: 12,
                              right: 4,
                              top: 4,
                              bottom: 4,
                            ),
                            decoration: BoxDecoration(
                              color: _chipSubtle,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(color: _chipBorder),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Flexible(
                                  child: Text(
                                    name,
                                    overflow: TextOverflow.ellipsis,
                                    style: style.copyWith(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ),
                                InkWell(
                                  onTap: () => onRemove(name),
                                  borderRadius: BorderRadius.circular(999),
                                  child: const Padding(
                                    padding: EdgeInsets.all(4),
                                    child: Icon(
                                      Icons.close,
                                      size: 16,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
            ),
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Icon(
                Icons.chevron_right,
                size: 20,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
