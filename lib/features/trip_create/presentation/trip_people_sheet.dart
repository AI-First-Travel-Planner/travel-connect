import 'package:flutter/material.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/widgets/app_button.dart';
import 'trip_sheet_frame.dart';

/// Trả lời của tấm số người; `count` là `null` khi bấm "Bỏ qua".
typedef PeopleAnswer = ({int? count});

const _min = 1;
const _max = 20;
const _first = 2;

/// Tấm "Số người" của RD-31, hoặc tấm hỏi RD-31m trước khi lên lịch khi [ask]. Đóng mà không bấm nút nào thì trả `null`.
Future<PeopleAnswer?> showTripPeopleSheet(BuildContext context, {int? initial, bool ask = false}) =>
    showModalBottomSheet<PeopleAnswer>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (_) => _TripPeopleSheet(initial: initial ?? _first, ask: ask),
    );

class _TripPeopleSheet extends StatefulWidget {
  const _TripPeopleSheet({required this.initial, required this.ask});

  final int initial;
  final bool ask;

  @override
  State<_TripPeopleSheet> createState() => _TripPeopleSheetState();
}

class _TripPeopleSheetState extends State<_TripPeopleSheet> {
  late int _n = widget.initial;

  void _close(int? count) => Navigator.pop(context, (count: count));

  @override
  Widget build(BuildContext context) => TripSheetFrame(
    title: widget.ask ? L10n.askPeopleTitle : L10n.people,
    subtitle: widget.ask ? L10n.askPeopleHint : null,
    doneLabel: widget.ask ? L10n.askPeoplePlan : L10n.done,
    onDone: () => _close(_n),
    secondary: widget.ask
        ? AppButton(
            label: L10n.introSkip,
            variant: AppButtonVariant.text,
            block: true,
            onPressed: () => _close(null),
          )
        : null,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpace.s3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            onPressed: _n <= _min ? null : () => setState(() => _n--),
            tooltip: L10n.removePerson,
            iconSize: 40,
            color: AppColors.primary,
            icon: const Icon(Icons.remove_circle_outline),
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 96),
            child: Semantics(
              liveRegion: true,
              child: Text('$_n', textAlign: TextAlign.center, style: AppTypography.display),
            ),
          ),
          IconButton(
            onPressed: _n >= _max ? null : () => setState(() => _n++),
            tooltip: L10n.addPerson,
            iconSize: 40,
            color: AppColors.primary,
            icon: const Icon(Icons.add_circle_outline),
          ),
        ],
      ),
    ),
  );
}
