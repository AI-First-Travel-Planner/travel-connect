import 'package:flutter/material.dart';

import '../../../core/formatting/money_input_formatter.dart';
import '../../../core/theme/app_theme.dart';

const _travelPreferences = [
  'Ẩm thực',
  'Thiên nhiên',
  'Văn hoá',
  'Mua sắm',
  'Nghỉ dưỡng',
];
const _travelStyles = ['Tiết kiệm', 'Cân bằng', 'Thoải mái'];
const _transportOptions = ['Xe máy', 'Ô tô', 'Máy bay', 'Tàu', 'Xe khách'];
const _ageOptions = [
  'Dưới 18',
  '18 – 24',
  '25 – 34',
  '35 – 44',
  '45 – 54',
  '55 – 64',
  'Trên 64',
];

class TravelProfile {
  const TravelProfile({
    this.age,
    this.interests = const {},
    this.style,
    this.budget,
    this.transport,
  });

  final String? age;
  final Set<String> interests;
  final String? style;
  final int? budget;
  final String? transport;
}

TravelProfile? _savedProfile;

class TravelProfileScreen extends StatefulWidget {
  const TravelProfileScreen({super.key});

  @override
  State<TravelProfileScreen> createState() => _TravelProfileScreenState();
}

class _TravelProfileScreenState extends State<TravelProfileScreen> {
  late String? _age = _savedProfile?.age;
  late final Set<String> _interests = {...?_savedProfile?.interests};
  late String? _style = _savedProfile?.style;
  late String? _transport = _savedProfile?.transport;
  late final _budgetController = TextEditingController(
    text: _savedProfile?.budget == null
        ? ''
        : formatThousands(_savedProfile!.budget!),
  );

  @override
  void dispose() {
    _budgetController.dispose();
    super.dispose();
  }

  void _save() {
    _savedProfile = TravelProfile(
      age: _age,
      interests: {..._interests},
      style: _style,
      budget: parseThousands(_budgetController.text),
      transport: _transport,
    );
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    messenger.showSnackBar(
      const SnackBar(content: Text('Đã lưu hồ sơ du lịch (mock).')),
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
    final mutedStyle = labelStyle.copyWith(
      color: const Color(0xFF64748B),
      fontWeight: FontWeight.w400,
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        leading: IconButton(
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Quay lại',
        ),
        title: Text(
          'Hồ sơ du lịch',
          style: (textTheme.bodyMedium ?? const TextStyle()).copyWith(
            color: AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.info_outline,
                            size: 16,
                            color: Color(0xFF1D4ED8),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Tất cả thông tin đều tuỳ chọn. Nếu để trống, '
                              'hệ thống không giả định sở thích của bạn.',
                              style: (textTheme.bodySmall ??
                                      const TextStyle())
                                  .copyWith(
                                    color: const Color(0xFF1D4ED8),
                                    fontSize: 13,
                                    height: 18 / 13,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text('Độ tuổi', style: labelStyle),
                    const SizedBox(height: 4),
                    DropdownButtonFormField<String>(
                      initialValue: _age,
                      decoration: const InputDecoration(
                        hintText: 'Chọn độ tuổi',
                        prefixIcon: Icon(Icons.person_outline, size: 20),
                      ),
                      items: [
                        for (final age in _ageOptions)
                          DropdownMenuItem(value: age, child: Text(age)),
                      ],
                      onChanged: (value) => setState(() => _age = value),
                    ),
                    const SizedBox(height: 12),
                    Text('Sở thích', style: labelStyle),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final item in _travelPreferences)
                          _Chip(
                            label: item,
                            selected: _interests.contains(item),
                            onTap: () => setState(() {
                              if (!_interests.remove(item)) {
                                _interests.add(item);
                              }
                            }),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text('Phong cách du lịch', style: labelStyle),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final item in _travelStyles)
                          _Chip(
                            label: item,
                            selected: _style == item,
                            onTap: () => setState(
                              () => _style = _style == item ? null : item,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text('Ngân sách thường dùng (VND)', style: labelStyle),
                    const SizedBox(height: 4),
                    TextField(
                      controller: _budgetController,
                      keyboardType: TextInputType.number,
                      inputFormatters: const [ThousandsSeparatorFormatter()],
                      style: labelStyle.copyWith(fontWeight: FontWeight.w400),
                      decoration: InputDecoration(
                        hintText: 'Nhập số tiền',
                        hintStyle: mutedStyle,
                        prefixIcon: const Icon(
                          Icons.account_balance_wallet_outlined,
                          size: 20,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text('Phương tiện yêu thích', style: labelStyle),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final item in _transportOptions)
                          _Chip(
                            label: item,
                            selected: _transport == item,
                            onTap: () => setState(
                              () => _transport = _transport == item
                                  ? null
                                  : item,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(
                  top: BorderSide(color: Color(0xFFF1F5F9)),
                ),
              ),
              child: SizedBox(
                height: 48,
                child: FilledButton(
                  onPressed: _save,
                  child: const Text('Lưu hồ sơ'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFF0FDFA) : AppColors.surface,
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
                color: selected ? AppColors.primary : AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
