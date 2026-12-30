import 'package:flutter/material.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_icons.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/models/models.dart';
import '../../../core/utils/format.dart';
import '../domain/trip_map.dart';
import 'trip_map_sheet.dart';

/// Tên giấy phép trong tên nguồn chặng: có thì phải ghi công OSM (ADR-E05 S8). Contract không có field riêng.
const _osmName = 'openstreetmap';

/// Danh sách chặng của RD-56 (56c, 56d, 56e): nơi, chặng giữa hai nơi liền nhau, nơi không định vị được, nguồn.
/// Cũng là danh sách thay bản đồ cho trình đọc màn hình (MASTER §9).
class TripMapLegList extends StatelessWidget {
  const TripMapLegList({
    super.key,
    required this.days,
    required this.allDays,
    required this.selectedId,
    required this.onStop,
    required this.onOpenActivity,
    this.header,
  });

  final List<TripMapDay> days;

  /// Đang xem "Tất cả": có tiêu đề từng ngày, số ghi "{ngày}·{thứ tự}".
  final bool allDays;
  final String? selectedId;
  final ValueChanged<String> onStop;

  /// Chạm dòng trong mục "Không định vị được": mở RD-57 của nơi đó.
  final ValueChanged<String> onOpenActivity;

  /// Phần đứng đầu, cuộn cùng danh sách.
  final Widget? header;

  @override
  Widget build(BuildContext context) {
    final rows = _rows(context.l10n);
    return ListView.builder(
      key: const ValueKey('trip-map-leg-list'),
      primary: false,
      padding: const EdgeInsets.fromLTRB(AppSpace.s4, 0, AppSpace.s4, AppSpace.s4),
      itemCount: rows.length,
      itemBuilder: (_, i) => rows[i],
    );
  }

  List<Widget> _rows(AppLocalizations l10n) {
    final unlocatable = [
      for (final day in days)
        for (final stop in day.stops)
          if (!stop.hasPosition) TripMapEntry(day: day, stop: stop),
    ];
    return [
      ?header,
      for (final day in days) ...[
        if (allDays) _Heading(tripMapDayLabel(l10n, day)),
        if (day.stops.isEmpty) _Note(l10n.mapDayEmpty),
        for (var i = 0; i < day.stops.length; i++) ...[
          if (i > 0) _LegRow(segment: _between(day, day.stops[i - 1], day.stops[i])),
          _StopRow(
            key: ValueKey('trip-map-row-${day.stops[i].activityId}'),
            entry: TripMapEntry(day: day, stop: day.stops[i]),
            allDays: allDays,
            selected: day.stops[i].activityId == selectedId,
            onTap: () => onStop(day.stops[i].activityId),
          ),
        ],
      ],
      if (unlocatable.isNotEmpty) ...[
        _Heading(l10n.mapUnlocatableCount(unlocatable.length)),
        for (final e in unlocatable)
          _StopRow(
            key: ValueKey('trip-map-unlocatable-${e.stop.activityId}'),
            entry: e,
            allDays: allDays,
            meta: l10n.mapUnlocatablePlace(e.stop.order, e.day.dayNumber),
            onTap: () => onOpenActivity(e.stop.activityId),
          ),
      ],
      ?_sources(l10n),
    ];
  }

  /// Chặng giữa hai nơi liền nhau trong cùng ngày; `null` khi máy chủ không có.
  static TripMapSegment? _between(TripMapDay day, TripMapStop from, TripMapStop to) =>
      day.segments.where((s) => s.fromActivityId == from.activityId && s.toActivityId == to.activityId).firstOrNull;

  /// Câu ước tính, tên nguồn, ghi công OSM. Chỉ xét chặng đang hiện có phút hoặc mét; không có thì ẩn cả khối.
  Widget? _sources(AppLocalizations l10n) {
    final known = [
      for (final day in days)
        for (final s in day.segments)
          if (s.minutes != null || s.meters != null) s,
    ];
    final names = {
      for (final s in known)
        if (s.sourceName case final name? when name.trim().isNotEmpty) name,
    };
    final lines = [
      if (known.any((s) => s.isEstimate)) l10n.mapLegsEstimate,
      if (names.isNotEmpty) l10n.mapLegsSource(names.join(', ')),
      if (names.any((n) => n.toLowerCase().contains(_osmName))) l10n.mapOsmCredit,
    ];
    return lines.isEmpty ? null : _Sources(lines);
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AppSpace.s4, bottom: AppSpace.s1),
    child: Semantics(
      header: true,
      child: Text(text, style: AppTypography.titleSm.copyWith(color: AppColors.textPrimary)),
    ),
  );
}

class _Note extends StatelessWidget {
  const _Note(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpace.s2),
    child: Text(text, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
  );
}

/// Bề ngang cột số: dòng chặng thụt vào bằng cột này để chữ thẳng hàng với tên nơi.
const double _numberColumn = 48;

/// Đường nối dọc giữa hai số, nằm giữa huy hiệu số rộng 32dp.
const double _connectorWidth = 2;
const double _connectorInset = 15;

/// Dòng một nơi: số màu theo ngày, tên, giờ (thiếu thì bỏ). [meta] là dòng phụ ở mục "Không định vị được".
class _StopRow extends StatelessWidget {
  const _StopRow({
    super.key,
    required this.entry,
    required this.allDays,
    required this.onTap,
    this.selected = false,
    this.meta,
  });

  final TripMapEntry entry;
  final bool allDays;
  final bool selected;
  final String? meta;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final stop = entry.stop;
    final time = stop.startTime;
    return Semantics(
      container: true,
      button: true,
      selected: selected,
      label: l10n.mapStopSemantics(stop.order, entry.day.dayNumber, stop.name),
      value: time,
      onTap: onTap,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSize.touchMin),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpace.s1),
            child: Row(
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: _numberColumn),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    widthFactor: 1,
                    child: TripMapNumberBadge(entry: entry, allDays: allDays),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        stop.name,
                        style: AppTypography.label.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w700),
                      ),
                      if (meta != null) Text(meta!, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
                    ],
                  ),
                ),
                if (time != null) ...[
                  const SizedBox(width: AppSpace.s3),
                  Text(time, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Chặng giữa hai nơi: phương tiện, thời gian, quãng đường; đoạn không có tuyến thêm câu báo (Sang chốt Q6).
class _LegRow extends StatelessWidget {
  const _LegRow({required this.segment});

  final TripMapSegment? segment;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final leg = segment;
    final style = AppTypography.bodySm.copyWith(color: AppColors.textSecondary);
    return Container(
      margin: const EdgeInsets.only(left: _connectorInset),
      padding: const EdgeInsets.fromLTRB(
        _numberColumn - _connectorInset - _connectorWidth,
        AppSpace.s1,
        0,
        AppSpace.s1,
      ),
      decoration: BoxDecoration(
        border: Border(
          left: BorderSide(color: AppColors.border.withValues(alpha: 0.4), width: _connectorWidth),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (leg != null && _showsLeg(leg))
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(_modeIcon(leg.mode), size: 20, color: AppColors.primary),
                const SizedBox(width: AppSpace.s2),
                Expanded(child: Text(_legLine(l10n, leg), style: style)),
              ],
            ),
          if (leg?.routePoints == null) Text(l10n.mapLegNoRoute, style: style),
        ],
      ),
    );
  }

  /// Biết ít nhất một phần của chặng, hoặc bản đồ đang vẽ tuyến này: phần thiếu ghi "chưa xác định". Còn lại chỉ ghi
  /// "Không có dữ liệu tuyến đường", nên dòng này không bao giờ trống.
  static bool _showsLeg(TripMapSegment s) =>
      s.routePoints != null || s.mode != null || s.minutes != null || s.meters != null || s.sourceName != null;

  /// "{phương tiện} · {n} phút · {quãng đường}"; phần thiếu ghi nhãn, không hiện 0 (BR-01).
  static String _legLine(AppLocalizations l10n, TripMapSegment s) => [
    _modeLabel(s.mode) ?? l10n.notDetermined,
    switch (s.minutes) {
      null => l10n.mapLegDurationUnknown,
      // 0 phút là giá trị đã biết; `long(0)` trả chuỗi rỗng.
      0 => l10n.mapLegZeroMinutes,
      final minutes => long(minutes),
    },
    s.meters == null ? l10n.notDetermined : km(s.meters!),
  ].join(' · ');
}

String? _modeLabel(StopTravel? mode) => switch (mode) {
  StopTravel.walking => L10n.transportWalking,
  StopTravel.motorbike => L10n.transportMotorbike,
  StopTravel.taxi => L10n.transportTaxi,
  StopTravel.car => L10n.transportCar,
  StopTravel.coach => L10n.transportCoach,
  StopTravel.train => L10n.transportTrain,
  StopTravel.ferry => L10n.transportFerry,
  StopTravel.plane => L10n.transportPlane,
  null => null,
};

IconData _modeIcon(StopTravel? mode) => switch (mode) {
  StopTravel.walking => AppIcons.travelWalking,
  StopTravel.motorbike => AppIcons.travelMotorbike,
  StopTravel.taxi => AppIcons.travelTaxi,
  StopTravel.car => AppIcons.travelCar,
  StopTravel.coach => AppIcons.travelCoach,
  StopTravel.train => AppIcons.travelTrain,
  StopTravel.ferry => AppIcons.travelFerry,
  StopTravel.plane => AppIcons.travelPlane,
  // Chưa biết phương tiện: biểu tượng đường đi, không gợi ý một phương tiện cụ thể.
  null => AppIcons.path,
};

class _Sources extends StatelessWidget {
  const _Sources(this.lines);

  final List<String> lines;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AppSpace.s4),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final line in lines) Text(line, style: AppTypography.caption.copyWith(color: AppColors.textMuted)),
      ],
    ),
  );
}
