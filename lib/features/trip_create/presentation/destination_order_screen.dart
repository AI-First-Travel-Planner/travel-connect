import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../domain/destination.dart';
import 'destination_picker_screen.dart';

const _border = Color(0xFFE2E8F0);
const _muted = Color(0xFF64748B);
const _infoBackground = Color(0xFFF0FDFA);
const _infoBorder = Color(0xFFCDEDE7);
const _line = Color(0xFFCCE8E3);

class DestinationOrderScreen extends StatefulWidget {
  const DestinationOrderScreen({super.key, required this.initial});

  final List<String> initial;

  @override
  State<DestinationOrderScreen> createState() => _DestinationOrderScreenState();
}

class _DestinationOrderScreenState extends State<DestinationOrderScreen> {
  late final List<String> _items = List.of(widget.initial);

  bool get _desktopDrag => switch (defaultTargetPlatform) {
    TargetPlatform.windows ||
    TargetPlatform.linux ||
    TargetPlatform.macOS => true,
    _ => false,
  };

  Future<void> _addDestination() async {
    final picked = await Navigator.of(context).push<List<String>>(
      MaterialPageRoute<List<String>>(
        builder: (_) => DestinationPickerScreen(initial: _items),
      ),
    );
    if (picked == null || !mounted) return;
    setState(() {
      final kept = _items.where(picked.contains).toList();
      final added = picked.where((name) => !kept.contains(name)).toList();
      _items
        ..clear()
        ..addAll([...kept, ...added]);
    });
  }

  void _remove(String name) {
    setState(() => _items.remove(name));
  }

  void _reorder(int oldIndex, int newIndex) {
    setState(() {
      final item = _items.removeAt(oldIndex);
      _items.insert(newIndex, item);
    });
  }

  void _confirm() {
    Navigator.of(context).pop(List.of(_items));
  }

  String _regionOf(String name) => destinationByName(name)?.region ?? '';

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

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
          'Thứ tự điểm đến',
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
              child: _items.isEmpty
                  ? ListView(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                      children: [
                        const _EmptyOrder(),
                        const SizedBox(height: 12),
                        _AddDestinationButton(onTap: _addDestination),
                      ],
                    )
                  : ReorderableListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                      buildDefaultDragHandles: false,
                      itemCount: _items.length,
                      onReorderItem: _reorder,
                      proxyDecorator: (child, index, animation) {
                        return AnimatedBuilder(
                          animation: animation,
                          builder: (context, child) {
                            final t = Curves.easeOutCubic.transform(
                              animation.value,
                            );
                            return Transform.scale(
                              scale: 1 + 0.02 * t,
                              child: Material(
                                color: Colors.transparent,
                                elevation: 10 * t,
                                shadowColor: const Color(0x400F172A),
                                borderRadius: BorderRadius.circular(12),
                                child: child,
                              ),
                            );
                          },
                          child: child,
                        );
                      },
                      header: const _OrderInfo(),
                      footer: _AddDestinationButton(onTap: _addDestination),
                      itemBuilder: (context, index) {
                        final name = _items[index];
                        final isFirst = index == 0 && _items.length > 1;
                        final isLast =
                            index == _items.length - 1 && _items.length > 1;
                        final card = _DestinationOrderCard(
                          name: name,
                          region: _regionOf(name),
                          label: isFirst
                              ? 'Điểm đầu'
                              : isLast
                              ? 'Điểm cuối'
                              : null,
                          onRemove: () => _remove(name),
                        );
                        return Padding(
                          key: ValueKey(name),
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              if (!isLast)
                                Positioned(
                                  left: 13,
                                  top: 42,
                                  bottom: -12,
                                  child: Container(width: 2, color: _line),
                                ),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(top: 10),
                                    child: Container(
                                      width: 28,
                                      height: 28,
                                      alignment: Alignment.center,
                                      decoration: const BoxDecoration(
                                        color: AppColors.primary,
                                        shape: BoxShape.circle,
                                      ),
                                      child: Text(
                                        '${index + 1}',
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.onPrimary,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: _desktopDrag
                                        ? ReorderableDragStartListener(
                                            index: index,
                                            child: card,
                                          )
                                        : ReorderableDelayedDragStartListener(
                                            index: index,
                                            child: card,
                                          ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(top: BorderSide(color: Color(0xFFF1F5F9))),
              ),
              child: SafeArea(
                top: false,
                child: SizedBox(
                  height: 48,
                  child: FilledButton(
                    onPressed: _items.isEmpty ? null : _confirm,
                    child: const Text('Xác nhận thứ tự'),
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

class _OrderInfo extends StatelessWidget {
  const _OrderInfo();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _infoBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _infoBorder),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, size: 20, color: AppColors.primary),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'Nhấn giữ và kéo để thay đổi thứ tự điểm đến. '
              'Lịch trình sẽ được đề xuất theo thứ tự này.',
              style: TextStyle(
                fontSize: 13,
                height: 18 / 13,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DestinationOrderCard extends StatelessWidget {
  const _DestinationOrderCard({
    required this.name,
    required this.region,
    required this.label,
    required this.onRemove,
  });

  final String name;
  final String region;
  final String? label;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 16,
                    height: 22 / 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                if (region.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    region,
                    style: const TextStyle(fontSize: 12, color: _muted),
                  ),
                ],
                if (label != null) ...[
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: _infoBackground,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: _infoBorder),
                    ),
                    child: Text(
                      label!,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 4),
          const Icon(Icons.drag_indicator, size: 20, color: _muted),
          IconButton(
            onPressed: onRemove,
            icon: const Icon(Icons.delete_outline),
            iconSize: 20,
            color: _muted,
            tooltip: 'Xóa điểm đến',
            constraints: const BoxConstraints.tightFor(width: 44, height: 44),
            padding: EdgeInsets.zero,
          ),
        ],
      ),
    );
  }
}

class _AddDestinationButton extends StatelessWidget {
  const _AddDestinationButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: CustomPaint(
            painter: const _DashedBorderPainter(
              color: Color(0xFF99D5CC),
              radius: 12,
            ),
            child: const SizedBox(
              height: 48,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add, size: 20, color: AppColors.primary),
                  SizedBox(width: 8),
                  Text(
                    'Thêm điểm đến',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyOrder extends StatelessWidget {
  const _EmptyOrder();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 32),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _border),
        ),
        child: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.route_outlined, size: 32, color: AppColors.textSecondary),
            SizedBox(height: 8),
            Text(
              'Chưa có điểm đến',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: 4),
            Text(
              'Thêm điểm đến để sắp xếp thứ tự hành trình.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: _muted),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter({required this.color, required this.radius});

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Offset.zero & size,
          Radius.circular(radius),
        ),
      );
    const dash = 6.0;
    const gap = 4.0;
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        canvas.drawPath(
          metric.extractPath(distance, distance + dash),
          paint,
        );
        distance += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorderPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.radius != radius;
}
