import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_theme.dart';
import 'trip_options_screen.dart';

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
  final _destinationController = TextEditingController();
  final _budgetController = TextEditingController();
  final _departController = TextEditingController();
  final _returnController = TextEditingController();
  final _extraDestinations = <TextEditingController>[];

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
    _destinationController.dispose();
    _budgetController.dispose();
    _departController.dispose();
    _returnController.dispose();
    for (final c in _extraDestinations) {
      c.dispose();
    }
    super.dispose();
  }

  String _formatDate(DateTime d) {
    final dd = d.day.toString().padLeft(2, '0');
    final mm = d.month.toString().padLeft(2, '0');
    return '$dd/$mm/${d.year}';
  }

  Future<void> _pickDate({required bool isDepart}) async {
    final now = DateTime.now();
    final firstDate = DateTime(now.year, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: isDepart
          ? (_departDate ?? firstDate)
          : (_returnDate ?? _departDate ?? firstDate),
      firstDate: isDepart ? firstDate : (_departDate ?? firstDate),
      lastDate: DateTime(firstDate.year + 5),
    );
    if (picked == null) return;
    setState(() {
      if (isDepart) {
        _departDate = picked;
        _departController.text = _formatDate(picked);
        _departError = null;
        if (_returnDate != null && _returnDate!.isBefore(picked)) {
          _returnDate = null;
          _returnController.clear();
        }
      } else {
        _returnDate = picked;
        _returnController.text = _formatDate(picked);
        _returnError = null;
      }
    });
  }

  void _addDestination() {
    setState(() {
      _extraDestinations.add(TextEditingController());
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      FocusScope.of(context).requestFocus(FocusNode());
    });
  }

  void _onContinue() {
    final destination = _destinationController.text.trim();
    final budgetText = _budgetController.text.trim();
    final budget = double.tryParse(budgetText.replaceAll('.', ''));

    setState(() {
      _destinationError =
          destination.isEmpty ? 'Vui lòng nhập điểm đến' : null;
      _departError = _departDate == null ? 'Vui lòng chọn ngày đi' : null;
      _returnError = _returnDate == null
          ? 'Vui lòng chọn ngày về'
          : (_departDate != null && _returnDate!.isBefore(_departDate!)
                ? 'Ngày về phải từ ngày đi trở đi'
                : null);
      _budgetError = budgetText.isEmpty
          ? 'Vui lòng nhập ngân sách'
          : (budget == null || budget <= 0 ? 'Ngân sách không hợp lệ' : null);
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
          destinations: [
            destination,
            for (final extra in _extraDestinations)
              if (extra.text.trim().isNotEmpty) extra.text.trim(),
          ],
          departDate: _formatDate(_departDate!),
          returnDate: _formatDate(_returnDate!),
          budget: budgetText,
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
    final errorStyle = helperStyle.copyWith(color: const Color(0xFFDC2626));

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
                        _InputField(
                          controller: _destinationController,
                          icon: Icons.place_outlined,
                          style: valueStyle,
                          hint: 'Nhập điểm đến',
                          onChanged: (_) {
                            if (_destinationError != null) {
                              setState(() => _destinationError = null);
                            }
                          },
                        ),
                        const SizedBox(height: 4),
                        if (_destinationError != null)
                          Text(_destinationError!, style: errorStyle)
                        else
                          Text(
                            'Có thể thêm nhiều thành phố hoặc khu vực tại '
                            'Việt Nam',
                            style: helperStyle,
                          ),
                      ],
                    ),
                    for (final extra in _extraDestinations) ...[
                      const SizedBox(height: 8),
                      _InputField(
                        controller: extra,
                        icon: Icons.place_outlined,
                        style: valueStyle,
                        hint: 'Nhập điểm đến',
                      ),
                    ],
                    const SizedBox(height: 4),
                    TextButton(
                      onPressed: _addDestination,
                      child: const Text('Thêm điểm đến khác'),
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
                              ),
                              if (_departError != null) ...[
                                const SizedBox(height: 4),
                                Text(_departError!, style: errorStyle),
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
                              ),
                              if (_returnError != null) ...[
                                const SizedBox(height: 4),
                                Text(_returnError!, style: errorStyle),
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
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r'[0-9.]'),
                            ),
                          ],
                          onChanged: (_) {
                            if (_budgetError != null) {
                              setState(() => _budgetError = null);
                            }
                          },
                        ),
                        const SizedBox(height: 4),
                        if (_budgetError != null)
                          Text(_budgetError!, style: errorStyle)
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
          prefixIcon: Icon(icon, size: 20, color: AppColors.textSecondary),
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
        ),
      ),
    );
  }
}
