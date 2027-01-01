import 'package:flutter/material.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/widgets/app_widgets.dart';
import '../domain/video_export.dart';

/// Phạm vi phim người dùng chọn; [dayNumber] là `null` khi xem cả chuyến.
typedef FilmScope = ({int? dayNumber});

String filmScopeLabel(AppLocalizations l, int? dayNumber) =>
    dayNumber == null ? l.recapWholeTrip : l.recapDay(dayNumber);

/// RD-15e · Tuỳ chọn phim. Đổi tốc độ báo ngay qua [onSpeed], tấm còn mở; chọn phạm vi thì đóng tấm và trả về.
Future<FilmScope?> showFilmOptionsSheet(
  BuildContext context, {
  required FilmSpeed speed,
  required ValueChanged<FilmSpeed> onSpeed,
  required int? dayNumber,
  required List<int> days,
}) => showAppSheet<FilmScope>(
  context: context,
  child: _FilmOptions(speed: speed, onSpeed: onSpeed, dayNumber: dayNumber, days: days),
);

class _FilmOptions extends StatefulWidget {
  const _FilmOptions({required this.speed, required this.onSpeed, required this.dayNumber, required this.days});

  final FilmSpeed speed;
  final ValueChanged<FilmSpeed> onSpeed;
  final int? dayNumber;
  final List<int> days;

  @override
  State<_FilmOptions> createState() => _FilmOptionsState();
}

class _FilmOptionsState extends State<_FilmOptions> {
  late FilmSpeed _speed = widget.speed;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return FilmSheetBody(
      title: l.recapOptions,
      children: [
        FilmChoices<FilmSpeed>(
          title: l.recapSpeed,
          options: {
            FilmSpeed.slow: l.recapSpeedSlow,
            FilmSpeed.normal: l.recapSpeedNormal,
            FilmSpeed.fast: l.recapSpeedFast,
          },
          selected: _speed,
          onSelected: (speed) {
            setState(() => _speed = speed);
            widget.onSpeed(speed);
          },
        ),
        const SizedBox(height: AppSpace.s4),
        FilmChoices<int?>(
          title: l.recapScope,
          options: {for (final day in <int?>[null, ...widget.days]) day: filmScopeLabel(l, day)},
          selected: widget.dayNumber,
          onSelected: (day) => Navigator.of(context).pop((dayNumber: day)),
        ),
      ],
    );
  }
}

/// Phần chung của các tấm ở RD-15: tiêu đề, dòng phụ, nút đóng.
class FilmSheetBody extends StatelessWidget {
  const FilmSheetBody({super.key, required this.title, this.subtitle, this.closable = true, required this.children});

  final String title;
  final String? subtitle;
  final bool closable;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s2, AppSpace.s4, AppSpace.s5),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSize.touchMin),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(title, style: AppTypography.titleSm.copyWith(color: AppColors.textPrimary)),
                    ),
                    if (subtitle != null)
                      Text(subtitle!, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
                  ],
                ),
              ),
              if (closable) const CloseButton(),
            ],
          ),
        ),
        const SizedBox(height: AppSpace.s3),
        ...children,
      ],
    ),
  );
}

/// Một nhóm chip, chọn đúng một.
class FilmChoices<T> extends StatelessWidget {
  const FilmChoices({
    super.key,
    required this.title,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final String title;
  final Map<T, String> options;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(title, style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary)),
      const SizedBox(height: AppSpace.s2),
      Wrap(
        spacing: AppSpace.s2,
        runSpacing: AppSpace.s2,
        children: [
          for (final MapEntry(key: value, value: label) in options.entries)
            AppChip(label: label, selected: value == selected, onPressed: () => onSelected(value)),
        ],
      ),
    ],
  );
}
