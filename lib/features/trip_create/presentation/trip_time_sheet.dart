import 'package:flutter/material.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_icons.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/time_wheel_dialog.dart';
import '../domain/trip_draft_mapper.dart';
import 'trip_sheet_frame.dart';

/// Giờ đi và giờ về, số phút từ 0 giờ; `null` là chưa chọn.
typedef TripTimes = ({int? go, int? back});

/// Bảng giờ mở ở đây khi chưa chọn (page spec RD-31).
const _firstGo = 8 * 60;
const _firstBack = 18 * 60;

/// Tấm "Giờ đi và về" của RD-31. Trả hai giờ khi bấm "Xong"; đóng cách khác trả `null`.
Future<TripTimes?> showTripTimeSheet(
  BuildContext context, {
  required int? go,
  required int? back,
  required bool sameDay,
}) => showModalBottomSheet<TripTimes>(
  context: context,
  useSafeArea: true,
  isScrollControlled: true,
  builder: (_) => _TripTimeSheet(go: go, back: back, sameDay: sameDay),
);

class _TripTimeSheet extends StatefulWidget {
  const _TripTimeSheet({required this.go, required this.back, required this.sameDay});

  final int? go;
  final int? back;
  final bool sameDay;

  @override
  State<_TripTimeSheet> createState() => _TripTimeSheetState();
}

class _TripTimeSheetState extends State<_TripTimeSheet> {
  late TripTimes _times = (go: widget.go, back: widget.back);

  /// Giờ vừa chọn bị từ chối: vẫn báo dù hai giờ đang giữ là hợp lệ.
  bool _rejected = false;

  bool _reversed(TripTimes times) => widget.sameDay && isBackNotAfterGo(times.go, times.back);

  Future<void> _pick(String title, int initial, TripTimes Function(int minutes) apply) async {
    final picked = await showTimeWheelDialog(context, title: title, initial: initial);
    if (picked == null || !mounted) return;
    final next = apply(picked);
    setState(() {
      _rejected = _reversed(next);
      if (!_rejected) _times = next;
    });
  }

  void _clear(TripTimes next) => setState(() {
    _times = next;
    _rejected = false;
  });

  @override
  Widget build(BuildContext context) {
    final (:go, :back) = _times;
    final reversed = _reversed(_times);
    return TripSheetFrame(
      title: L10n.goBackTime,
      error: reversed || _rejected ? L10n.timesReversed : null,
      onDone: reversed ? null : () => Navigator.pop(context, _times),
      child: Column(
        children: [
          _TimeRow(
            label: L10n.goTime,
            minutes: go,
            clearLabel: L10n.clearGoTime,
            onTap: () => _pick(L10n.goTime, go ?? _firstGo, (m) => (go: m, back: back)),
            onClear: () => _clear((go: null, back: back)),
          ),
          _TimeRow(
            label: L10n.backTime,
            minutes: back,
            clearLabel: L10n.clearBackTime,
            onTap: () => _pick(L10n.backTime, back ?? _firstBack, (m) => (go: go, back: m)),
            onClear: () => _clear((go: go, back: null)),
          ),
        ],
      ),
    );
  }
}

class _TimeRow extends StatelessWidget {
  const _TimeRow({
    required this.label,
    required this.minutes,
    required this.clearLabel,
    required this.onTap,
    required this.onClear,
  });

  final String label;
  final int? minutes;
  final String clearLabel;
  final VoidCallback onTap;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final value = minutes == null ? L10n.notChosen : clock(minutes!);
    return Row(
      children: [
        Expanded(
          child: Semantics(
            button: true,
            label: '$label, $value',
            onTap: onTap,
            excludeSemantics: true,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(AppRadius.md),
              child: Container(
                constraints: const BoxConstraints(minHeight: 56),
                padding: const EdgeInsets.symmetric(horizontal: AppSpace.s2),
                child: Row(
                  children: [
                    Expanded(child: Text(label, style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary))),
                    const SizedBox(width: AppSpace.s3),
                    Text(
                      value,
                      style: AppTypography.bodyMd.copyWith(
                        fontWeight: minutes == null ? FontWeight.w400 : FontWeight.w600,
                        color: minutes == null ? AppColors.textMuted : AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (minutes != null)
          IconButton(
            onPressed: onClear,
            tooltip: clearLabel,
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            icon: const Icon(AppIcons.close),
          ),
      ],
    );
  }
}
