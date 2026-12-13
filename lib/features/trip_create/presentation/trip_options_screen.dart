import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/time_sheet.dart';
import 'trip_loading_screen.dart';

/// Màu bổ sung bám Figma Screen 04 (13:310).
const _subtleBackground = Color(0xFFF1F5F9);
const _chipSelectedBackground = Color(0xFFF0FDFA);

/// Draft lựa chọn bước 2, giữ ở màn 03 để mở lại màn 04 vẫn còn.
class TripOptionsDraft {
  int travelers = 2;
  TimeOfDay? startTime;
  TimeOfDay? endTime;
  final interests = <String>{'Ẩm thực', 'Mua sắm'};
  final tripTypes = <String>{'Gia đình'};
  final vehicles = <String>{'Xe máy'};
}

/// Screen 04 · Tạo chuyến đi (2/2) — frame Figma 13:310 (393x852).
///
/// "Tuỳ chọn thêm": toàn bộ mục đều tuỳ chọn, dùng trạng thái cục bộ,
/// chưa gọi REST API. Dữ liệu bước 1 được truyền nguyên sang và chỉ
/// hiển thị; quay lại (pop) không làm mất dữ liệu ở màn 03.
class TripOptionsScreen extends StatefulWidget {
  const TripOptionsScreen({
    super.key,
    required this.draft,
    required this.destinations,
    required this.departDate,
    required this.returnDate,
    required this.budget,
  });

  final TripOptionsDraft draft;
  final List<String> destinations;
  final String departDate;
  final String returnDate;
  final int budget;

  @override
  State<TripOptionsScreen> createState() => _TripOptionsScreenState();
}

class _TripOptionsScreenState extends State<TripOptionsScreen> {
  TripOptionsDraft get _draft => widget.draft;
  int get _travelers => _draft.travelers;
  TimeOfDay? get _startTime => _draft.startTime;
  TimeOfDay? get _endTime => _draft.endTime;
  Set<String> get _selectedInterests => _draft.interests;
  Set<String> get _selectedTripTypes => _draft.tripTypes;
  Set<String> get _selectedVehicles => _draft.vehicles;

  static const _interests = [
    'Ẩm thực',
    'Thiên nhiên',
    'Văn hoá',
    'Mua sắm',
    'Nghỉ dưỡng',
  ];
  static const _tripTypes = ['Một mình', 'Cặp đôi', 'Gia đình', 'Bạn bè'];
  static const _vehicles = ['Xe máy', 'Ô tô', 'Máy bay', 'Tàu', 'Xe khách'];

  String _formatTime(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  Future<void> _pickTime({required bool isStart}) async {
    final picked = await showTimeSheet(
      context,
      initial: isStart ? _startTime : _endTime,
    );
    if (picked == null) return;
    setState(() {
      if (isStart) {
        _draft.startTime = picked;
      } else {
        _draft.endTime = picked;
      }
    });
  }

  void _toggle(Set<String> set, String value) {
    setState(() {
      if (!set.remove(value)) set.add(value);
    });
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final labelStyle = (textTheme.bodyMedium ?? const TextStyle()).copyWith(
      color: AppColors.textPrimary,
      fontSize: 14,
      fontWeight: FontWeight.w500,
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
                      'Tuỳ chọn thêm',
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
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Step indicator: Bước 2/2 + badge + 2 đoạn đã hoàn tất.
                    Row(
                      children: [
                        Text(
                          'Bước 2/2 · Tuỳ chọn',
                          style: labelStyle.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: _subtleBackground,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            'Có thể bỏ qua',
                            style: helperStyle.copyWith(
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF475569),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: const [
                        Expanded(child: _ProgressSegment(active: true)),
                        SizedBox(width: 8),
                        Expanded(child: _ProgressSegment(active: true)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Số người đi + stepper.
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Số người đi', style: labelStyle),
                                const SizedBox(height: 4),
                                Text(
                                  'Nếu bỏ trống, chi phí phụ thuộc số người '
                                  'sẽ chưa được tính',
                                  style: helperStyle,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Row(
                            children: [
                              _StepperButton(
                                icon: Icons.remove,
                                onTap: _travelers > 1
                                    ? () => setState(() => _draft.travelers--)
                                    : null,
                              ),
                              SizedBox(
                                width: 40,
                                child: Center(
                                  child: Text(
                                    '$_travelers',
                                    style: labelStyle.copyWith(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                              _StepperButton(
                                icon: Icons.add,
                                onTap: () => setState(() => _draft.travelers++),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Giờ khởi hành / Giờ kết thúc.
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _TimeField(
                            label: 'Giờ khởi hành',
                            value: _startTime == null
                                ? null
                                : _formatTime(_startTime!),
                            labelStyle: labelStyle,
                            helperStyle: helperStyle,
                            onTap: () => _pickTime(isStart: true),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _TimeField(
                            label: 'Giờ kết thúc',
                            value: _endTime == null
                                ? null
                                : _formatTime(_endTime!),
                            labelStyle: labelStyle,
                            helperStyle: helperStyle,
                            onTap: () => _pickTime(isStart: false),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _ChipGroup(
                      title: 'Sở thích',
                      options: _interests,
                      selected: _selectedInterests,
                      labelStyle: labelStyle,
                      onToggle: (v) => _toggle(_selectedInterests, v),
                    ),
                    const SizedBox(height: 16),
                    _ChipGroup(
                      title: 'Loại chuyến đi',
                      options: _tripTypes,
                      selected: _selectedTripTypes,
                      labelStyle: labelStyle,
                      onToggle: (v) => _toggle(_selectedTripTypes, v),
                    ),
                    const SizedBox(height: 16),
                    _ChipGroup(
                      title: 'Phương tiện mong muốn',
                      options: _vehicles,
                      selected: _selectedVehicles,
                      labelStyle: labelStyle,
                      onToggle: (v) => _toggle(_selectedVehicles, v),
                    ),
                  ],
                ),
              ),
            ),
            // Bottom action bar (Figma 393x73): Quay lại + nút chính.
            Container(
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(top: BorderSide(color: Color(0xFFF1F5F9))),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  OutlinedButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 48),
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(color: AppColors.primary),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Quay lại'),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => TripLoadingScreen(
                              destinations: widget.destinations,
                              departDate: widget.departDate,
                              returnDate: widget.returnDate,
                              budget: widget.budget,
                              travelers: widget.draft.travelers,
                            ),
                          ),
                        );
                      },
                      child: const Text('Tạo lịch trình'),
                    ),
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

class _StepperButton extends StatelessWidget {
  const _StepperButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xFFCBD5E1)),
        ),
        child: Icon(
          icon,
          size: 20,
          color: onTap == null ? AppColors.outline : AppColors.textPrimary,
        ),
      ),
    );
  }
}

class _TimeField extends StatelessWidget {
  const _TimeField({
    required this.label,
    required this.value,
    required this.labelStyle,
    required this.helperStyle,
    required this.onTap,
  });

  final String label;
  final String? value;
  final TextStyle labelStyle;
  final TextStyle helperStyle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: labelStyle),
        const SizedBox(height: 4),
        SizedBox(
          height: 52,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(12),
            child: InputDecorator(
              decoration: InputDecoration(
                prefixIcon: const Icon(
                  Icons.schedule,
                  size: 20,
                  color: AppColors.textSecondary,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: Text(
                value ?? '--:--',
                style: labelStyle.copyWith(
                  color: value == null
                      ? const Color(0xFF64748B)
                      : AppColors.textPrimary,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text('Tuỳ chọn', style: helperStyle),
      ],
    );
  }
}

class _ChipGroup extends StatelessWidget {
  const _ChipGroup({
    required this.title,
    required this.options,
    required this.selected,
    required this.labelStyle,
    required this.onToggle,
  });

  final String title;
  final List<String> options;
  final Set<String> selected;
  final TextStyle labelStyle;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: labelStyle),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final option in options)
              _SelectableChip(
                label: option,
                selected: selected.contains(option),
                onTap: () => onToggle(option),
              ),
          ],
        ),
      ],
    );
  }
}

class _SelectableChip extends StatelessWidget {
  const _SelectableChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: selected ? _chipSelectedBackground : AppColors.surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? AppColors.primary : const Color(0xFFE2E8F0),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (selected) ...[
              const Icon(Icons.check, size: 16, color: AppColors.primary),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: selected
                    ? AppColors.primary
                    : AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
