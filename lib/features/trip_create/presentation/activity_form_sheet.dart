import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../domain/itinerary_ops.dart';
import '../domain/sample_itinerary.dart';

class ActivityDraft {
  const ActivityDraft({
    required this.title,
    required this.place,
    this.start,
    this.durationMinutes,
  });

  final String title;
  final String place;
  final String? start;
  final int? durationMinutes;
}

Future<ActivityDraft?> showActivityFormSheet(
  BuildContext context, {
  ItineraryActivity? activity,
}) {
  return showModalBottomSheet<ActivityDraft>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: const Color(0x800F172A),
    builder: (_) => _ActivityFormSheet(activity: activity),
  );
}

class _ActivityFormSheet extends StatefulWidget {
  const _ActivityFormSheet({this.activity});

  final ItineraryActivity? activity;

  @override
  State<_ActivityFormSheet> createState() => _ActivityFormSheetState();
}

class _ActivityFormSheetState extends State<_ActivityFormSheet> {
  static const _fieldBorder = Color(0xFFE2E8F0);
  static const _muted = Color(0xFF64748B);
  static const _errorColor = Color(0xFFDC2626);
  static const _hint = Color(0xFF94A3B8);
  static const _endSubtle = Color(0xFFF0FDFA);

  late final TextEditingController _title = TextEditingController(
    text: widget.activity?.title ?? '',
  );
  late final TextEditingController _place = TextEditingController(
    text: widget.activity?.place ?? '',
  );
  late final TextEditingController _duration = TextEditingController(
    text: widget.activity?.durationMinutes?.toString() ?? '',
  );
  late final TextEditingController _start = TextEditingController(
    text: widget.activity?.start ?? '',
  );

  TimeOfDay? _startTime;

  String? _titleError;
  String? _startError;
  String? _durationError;

  bool get _isEdit => widget.activity != null;

  @override
  void initState() {
    super.initState();
    final minutes = parseClock(widget.activity?.start);
    if (minutes != null) {
      _startTime = TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60);
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _place.dispose();
    _duration.dispose();
    _start.dispose();
    super.dispose();
  }

  int? get _startMinutes =>
      _startTime == null ? null : _startTime!.hour * 60 + _startTime!.minute;

  int? get _durationMinutes => int.tryParse(_duration.text.trim());

  String? get _endLabel {
    final start = _startMinutes;
    final duration = _durationMinutes;
    if (start == null || duration == null || duration <= 0) return null;
    return formatClock(start + duration);
  }

  Future<void> _pickStart() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _startTime ?? const TimeOfDay(hour: 8, minute: 0),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (picked == null) return;
    setState(() {
      _startTime = picked;
      _start.text = formatClock(picked.hour * 60 + picked.minute);
      _startError = null;
    });
  }

  void _save() {
    final title = _title.text.trim();
    final durationText = _duration.text.trim();
    final duration = int.tryParse(durationText);

    setState(() {
      _titleError = title.isEmpty ? 'Vui lòng nhập tên hoạt động' : null;
      _durationError = durationText.isEmpty
          ? null
          : (duration == null || duration <= 0
                ? 'Thời lượng phải là số phút lớn hơn 0'
                : null);
      _startError = durationText.isNotEmpty && _startTime == null
          ? 'Vui lòng chọn giờ bắt đầu'
          : null;
    });

    if (_titleError != null || _durationError != null || _startError != null) {
      return;
    }

    Navigator.of(context).pop(
      ActivityDraft(
        title: title,
        place: _place.text.trim(),
        start: _startTime == null ? null : _start.text,
        durationMinutes: duration,
      ),
    );
  }

  OutlineInputBorder _outline(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  InputDecoration _decoration({
    required String hint,
    required IconData icon,
    Widget? suffix,
  }) {
    return InputDecoration(
      isDense: true,
      filled: true,
      fillColor: AppColors.surface,
      hintText: hint,
      hintStyle: const TextStyle(fontSize: 15, height: 20 / 15, color: _hint),
      prefixIcon: Icon(icon, size: 20, color: _muted),
      prefixIconConstraints: const BoxConstraints(minWidth: 44, minHeight: 48),
      suffixIcon: suffix,
      constraints: const BoxConstraints(minHeight: 48),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
      border: _outline(_fieldBorder),
      enabledBorder: _outline(_fieldBorder),
      focusedBorder: _outline(AppColors.primary, width: 1.5),
    );
  }

  Widget _field({
    required String label,
    required Widget input,
    String? error,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            height: 18 / 13,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 6),
        input,
        if (error != null) ...[
          const SizedBox(height: 6),
          Text(
            error,
            style: const TextStyle(
              fontSize: 12,
              height: 16 / 12,
              color: _errorColor,
            ),
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final endLabel = _endLabel;
    final media = MediaQuery.of(context);
    final maxHeight = media.size.height * 0.92;

    return Padding(
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: Container(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFCBD5E1),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 8, 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          _isEdit ? 'Sửa hoạt động' : 'Thêm hoạt động',
                          style: const TextStyle(
                            fontSize: 20,
                            height: 26 / 20,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).maybePop(),
                        icon: const Icon(Icons.close),
                        iconSize: 22,
                        color: _muted,
                        tooltip: 'Đóng',
                      ),
                    ],
                  ),
                ),
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _field(
                          label: 'Tên hoạt động',
                          error: _titleError,
                          input: TextField(
                            controller: _title,
                            textInputAction: TextInputAction.next,
                            textCapitalization: TextCapitalization.sentences,
                            style: const TextStyle(
                              fontSize: 15,
                              height: 20 / 15,
                              color: AppColors.textPrimary,
                            ),
                            decoration: _decoration(
                              hint: 'Ví dụ: Tham quan Đại Nội',
                              icon: Icons.local_activity_outlined,
                            ),
                            onChanged: (_) {
                              if (_titleError != null) {
                                setState(() => _titleError = null);
                              }
                            },
                          ),
                        ),
                        const SizedBox(height: 16),
                        _field(
                          label: 'Địa điểm',
                          input: TextField(
                            controller: _place,
                            textInputAction: TextInputAction.next,
                            textCapitalization: TextCapitalization.sentences,
                            style: const TextStyle(
                              fontSize: 15,
                              height: 20 / 15,
                              color: AppColors.textPrimary,
                            ),
                            decoration: _decoration(
                              hint: 'Ví dụ: Đại Nội, phường Phú Hậu',
                              icon: Icons.place_outlined,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final wide = constraints.maxWidth >= 280;
                            final startField = _field(
                              label: 'Giờ bắt đầu',
                              error: _startError,
                              input: TextField(
                                controller: _start,
                                readOnly: true,
                                onTap: _pickStart,
                                style: const TextStyle(
                                  fontSize: 15,
                                  height: 20 / 15,
                                  color: AppColors.textPrimary,
                                ),
                                decoration: _decoration(
                                  hint: 'HH:mm',
                                  icon: Icons.schedule,
                                  suffix: IconButton(
                                    onPressed: _pickStart,
                                    icon: const Icon(Icons.expand_more),
                                    iconSize: 20,
                                    color: _muted,
                                    tooltip: 'Chọn giờ bắt đầu',
                                  ),
                                ),
                              ),
                            );
                            final durationField = _field(
                              label: 'Thời lượng (phút)',
                              error: _durationError,
                              input: TextField(
                                controller: _duration,
                                keyboardType: TextInputType.number,
                                textInputAction: TextInputAction.done,
                                style: const TextStyle(
                                  fontSize: 15,
                                  height: 20 / 15,
                                  color: AppColors.textPrimary,
                                ),
                                decoration: _decoration(
                                  hint: 'Ví dụ: 90',
                                  icon: Icons.timelapse,
                                ),
                                onChanged: (_) => setState(() {
                                  if (_durationError != null) {
                                    _durationError = null;
                                  }
                                }),
                                onSubmitted: (_) => _save(),
                              ),
                            );
                            if (!wide) {
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  startField,
                                  const SizedBox(height: 16),
                                  durationField,
                                ],
                              );
                            }
                            return Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(child: startField),
                                const SizedBox(width: 12),
                                Expanded(child: durationField),
                              ],
                            );
                          },
                        ),
                        if (endLabel != null) ...[
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: _endSubtle,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.event_available_outlined,
                                  size: 18,
                                  color: AppColors.primary,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Kết thúc dự kiến $endLabel',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      height: 18 / 13,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: 24),
                        Row(
                          children: [
                            Expanded(
                              child: SizedBox(
                                height: 48,
                                child: OutlinedButton(
                                  onPressed: () =>
                                      Navigator.of(context).maybePop(),
                                  style: OutlinedButton.styleFrom(
                                    backgroundColor: AppColors.surface,
                                    foregroundColor: AppColors.primary,
                                    side: const BorderSide(
                                      color: AppColors.primary,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    textStyle: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  child: const Text('Hủy'),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              flex: 2,
                              child: SizedBox(
                                height: 48,
                                child: FilledButton(
                                  onPressed: _save,
                                  child: Text(
                                    _isEdit ? 'Lưu thay đổi' : 'Thêm hoạt động',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
