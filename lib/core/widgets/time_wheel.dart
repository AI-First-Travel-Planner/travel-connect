import 'package:flutter/material.dart';

import '../design_system/tokens/app_colors.dart';
import '../design_system/tokens/app_dimens.dart';
import '../design_system/tokens/app_typography.dart';
import '../l10n/strings.dart';
import '../theme/app_spacing.dart';
import 'app_widgets.dart';

/// Hai cột số cuộn (giờ, phút), dừng ở giữa là số được chọn; mỗi nấc 48dp
/// như `.wh63` của prototype. Trả số phút sau nửa đêm.
Future<int?> showTimeWheel(
  BuildContext context, {
  required int initial,
  List<String> extraActions = const [],
  int day = 0,
  int firstSelectableDay = 0,
  int dayCount = 1,
  Key? confirmKey,
  String dayKeyPrefix = 'rd58Day',
}) {
  return showAppSheet<int>(
    context: context,
    child: TimeWheelSheet(
      initial: initial,
      extraActions: extraActions,
      day: day,
      firstSelectableDay: firstSelectableDay,
      dayCount: dayCount,
      confirmKey: confirmKey,
      dayKeyPrefix: dayKeyPrefix,
    ),
  );
}

class TimeWheelSheet extends StatefulWidget {
  const TimeWheelSheet({
    super.key,
    required this.initial,
    this.extraActions = const [],
    this.day = 0,
    this.firstSelectableDay = 0,
    this.dayCount = 1,
    this.confirmKey,
    this.dayKeyPrefix = 'rd58Day',
  });

  final int initial;
  final List<String> extraActions;
  final int day;
  final int firstSelectableDay;
  final int dayCount;
  final Key? confirmKey;
  final String dayKeyPrefix;

  @override
  State<TimeWheelSheet> createState() => _TimeWheelSheetState();
}

class _TimeWheelSheetState extends State<TimeWheelSheet> {
  static const _minuteStep = 5;

  late int _hour = (widget.initial.clamp(0, 1439)) ~/ 60;
  late int _minuteIndex = ((widget.initial.clamp(0, 1439)) % 60) ~/ _minuteStep % 12;
  late int _selectedDay = widget.day.clamp(widget.firstSelectableDay, widget.dayCount - 1);

  int get _minutes => _hour * 60 + _minuteIndex * _minuteStep;
  int get _totalMinutes => _minutes + _selectedDay * 1440;

  Widget _dayButton(int d) {
    final selected = d == _selectedDay;
    return Semantics(
      button: true,
      selected: selected,
      label: '${L10n.dayN} ${d + 1}',
      child: InkWell(
        key: ValueKey('${widget.dayKeyPrefix}$d'),
        borderRadius: BorderRadius.circular(16),
        onTap: () => setState(() => _selectedDay = d),
        child: Container(
          constraints: const BoxConstraints(minWidth: 56, minHeight: 60),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : AppColors.surfaceVariant,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                L10n.dayN,
                softWrap: false,
                style: AppTypography.bodySm.copyWith(color: selected ? AppColors.onPrimary : AppColors.textSecondary),
              ),
              Text(
                '${d + 1}',
                style: AppTypography.titleSm.copyWith(color: selected ? AppColors.onPrimary : AppColors.textPrimary),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s2, AppSpace.s4, AppSpace.s3),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(L10n.chooseTime, style: AppTypography.titleMd)),
              IconButton(
                onPressed: () => Navigator.pop(context),
                tooltip: L10n.cancel,
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.s1),
          if (widget.dayCount > widget.firstSelectableDay + 1)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpace.s2),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: AppSpace.s2,
                  children: [
                    for (var d = widget.firstSelectableDay; d < widget.dayCount; d++)
                      _dayButton(d),
                  ],
                ),
              ),
            ),
          Center(
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned(
                  left: 0,
                  right: 0,
                  top: (AppMetrics.wheelHeight - AppMetrics.wheelRow) / 2,
                  height: AppMetrics.wheelRow,
                  child: IgnorePointer(
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.primaryContainer,
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                      ),
                    ),
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _Wheel(
                      key: const ValueKey('wheel-hour'),
                      label: L10n.hourShort,
                      count: 24,
                      step: 1,
                      initialIndex: _hour,
                      onChanged: (i) => setState(() => _hour = i),
                    ),
                    Text(':', style: AppTypography.titleLg.copyWith(fontWeight: FontWeight.w700)),
                    _Wheel(
                      key: const ValueKey('wheel-minute'),
                      label: L10n.minuteShort,
                      count: 12,
                      step: _minuteStep,
                      initialIndex: _minuteIndex,
                      onChanged: (i) => setState(() => _minuteIndex = i),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.s3),
          for (final label in widget.extraActions)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpace.s2),
              child: AppButton(
                label: label,
                variant: AppButtonVariant.text,
                block: true,
                onPressed: () => Navigator.pop(context, -1),
              ),
            ),
          AppButton(key: widget.confirmKey, label: L10n.done, block: true, onPressed: () => Navigator.pop(context, _totalMinutes)),
        ],
      ),
    );
  }
}

class _Wheel extends StatefulWidget {
  const _Wheel({
    super.key,
    required this.label,
    required this.count,
    required this.step,
    required this.initialIndex,
    required this.onChanged,
  });

  final String label;
  final int count;
  final int step;
  final int initialIndex;
  final ValueChanged<int> onChanged;

  @override
  State<_Wheel> createState() => _WheelState();
}

class _WheelState extends State<_Wheel> {
  late final _controller = FixedExtentScrollController(initialItem: widget.initialIndex);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fade = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        AppColors.surface,
        AppColors.surface.withValues(alpha: 0),
        AppColors.surface.withValues(alpha: 0),
        AppColors.surface,
      ],
      stops: const [0, 0.4, 0.6, 1],
    );
    return SizedBox(
      width: AppMetrics.wheelWidth,
      height: AppMetrics.wheelHeight,
      child: Semantics(
        label: widget.label,
        child: ShaderMask(
          shaderCallback: (r) => fade.createShader(r),
          blendMode: BlendMode.dstIn,
          child: ListWheelScrollView.useDelegate(
            itemExtent: AppMetrics.wheelRow,
            diameterRatio: 1.6,
            perspective: 0.004,
            useMagnifier: false,
            physics: const FixedExtentScrollPhysics(),
            controller: _controller,
            onSelectedItemChanged: widget.onChanged,
            childDelegate: ListWheelChildBuilderDelegate(
              childCount: widget.count,
              builder: (context, i) => Center(
                child: Text(
                  (i * widget.step).toString().padLeft(2, '0'),
                  style: AppTypography.titleLg.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
