import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../domain/destination.dart';

const _border = Color(0xFFE2E8F0);
const _muted = Color(0xFF64748B);
const _hint = Color(0xFF94A3B8);
const _chipSubtle = Color(0xFFF0FDFA);

class DestinationPickerScreen extends StatefulWidget {
  const DestinationPickerScreen({super.key, this.initial = const []});

  final List<String> initial;

  @override
  State<DestinationPickerScreen> createState() =>
      _DestinationPickerScreenState();
}

class _DestinationPickerScreenState extends State<DestinationPickerScreen> {
  final _searchController = TextEditingController();
  late final List<Destination> _selected = [
    for (final name in widget.initial)
      destinationByName(name) ??
          Destination(id: name, name: name, region: ''),
  ];

  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool _isSelected(Destination destination) =>
      _selected.any((item) => item.id == destination.id);

  void _toggle(Destination destination) {
    setState(() {
      final index = _selected.indexWhere((item) => item.id == destination.id);
      if (index >= 0) {
        _selected.removeAt(index);
      } else {
        _selected.add(destination);
      }
    });
  }

  void _remove(Destination destination) {
    setState(() {
      _selected.removeWhere((item) => item.id == destination.id);
    });
  }

  void _confirm() {
    Navigator.of(context).pop(
      [for (final destination in _selected) destination.name],
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final results = searchDestinations(_query);
    final searching = _query.trim().isNotEmpty;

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
          'Chọn điểm đến',
          style: (textTheme.bodyMedium ?? const TextStyle()).copyWith(
            color: AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                children: [
                  SizedBox(
                    height: 52,
                    child: TextField(
                      controller: _searchController,
                      onChanged: (value) => setState(() => _query = value),
                      textInputAction: TextInputAction.search,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textPrimary,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Tìm tỉnh, thành phố hoặc địa điểm',
                        hintStyle: const TextStyle(
                          fontSize: 14,
                          color: _hint,
                        ),
                        prefixIcon: const Icon(
                          Icons.search,
                          size: 20,
                          color: AppColors.textSecondary,
                        ),
                        suffixIcon: _query.isEmpty
                            ? null
                            : IconButton(
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() => _query = '');
                                },
                                icon: const Icon(Icons.close, size: 20),
                                tooltip: 'Xoá nội dung',
                              ),
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 14,
                        ),
                      ),
                    ),
                  ),
                  if (_selected.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    Text(
                      'Đã chọn (${_selected.length})',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final destination in _selected)
                          _SelectedChip(
                            label: destination.name,
                            onRemove: () => _remove(destination),
                          ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 20),
                  Text(
                    searching ? 'Kết quả' : 'Điểm đến phổ biến',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (results.isEmpty)
                    const _EmptyState()
                  else
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: _border),
                      ),
                      child: Column(
                        children: [
                          for (var i = 0; i < results.length; i++) ...[
                            if (i > 0)
                              const Divider(
                                height: 1,
                                color: Color(0xFFF1F5F9),
                              ),
                            _DestinationRow(
                              destination: results[i],
                              selected: _isSelected(results[i]),
                              onTap: () => _toggle(results[i]),
                            ),
                          ],
                        ],
                      ),
                    ),
                ],
              ),
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(top: BorderSide(color: Color(0xFFF1F5F9))),
              ),
              child: SafeArea(
                top: false,
                child: SizedBox(
                  height: 48,
                  child: FilledButton(
                    onPressed: _selected.isEmpty ? null : _confirm,
                    child: Text(
                      _selected.isEmpty
                          ? 'Xác nhận'
                          : 'Xác nhận (${_selected.length} điểm đến)',
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SelectedChip extends StatelessWidget {
  const _SelectedChip({required this.label, required this.onRemove});

  final String label;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(left: 12, right: 4, top: 4, bottom: 4),
      decoration: BoxDecoration(
        color: _chipSubtle,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0xFF99D5CC)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.primary,
              ),
            ),
          ),
          InkWell(
            onTap: onRemove,
            borderRadius: BorderRadius.circular(999),
            child: const Padding(
              padding: EdgeInsets.all(6),
              child: Icon(
                Icons.close,
                size: 16,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DestinationRow extends StatelessWidget {
  const _DestinationRow({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final Destination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            const Icon(
              Icons.place_outlined,
              size: 20,
              color: AppColors.textSecondary,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    destination.name,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  if (destination.region.isNotEmpty)
                    Text(
                      destination.region,
                      style: const TextStyle(
                        fontSize: 12,
                        color: _muted,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Checkbox(
              value: selected,
              onChanged: (_) => onTap(),
              activeColor: AppColors.primary,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 32),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border),
      ),
      child: const Column(
        children: [
          Icon(Icons.search_off, size: 32, color: AppColors.textSecondary),
          SizedBox(height: 8),
          Text(
            'Không tìm thấy điểm đến phù hợp',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'Thử từ khoá khác như tên tỉnh, thành phố hoặc khu vực.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: _muted),
          ),
        ],
      ),
    );
  }
}
