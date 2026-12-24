import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/result/failure.dart';
import '../../../core/shared/destinations/state/destination_catalog_provider.dart';
import '../../../core/shared/schedule/schedule_sheet.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/state_view.dart';
import '../domain/itinerary.dart';
import '../domain/itinerary_save.dart';
import '../state/add_to_itinerary_controller.dart';
import '../state/saved_itinerary_controller.dart';

const _searchDelay = Duration(milliseconds: 300);
const _queryMin = 2;
const _queryMax = 100;

/// Menu RD-63l của nút cộng; trả loại nơi được chọn.
Future<ActivityKind?> showAddMenu(BuildContext context) =>
    showDialog<ActivityKind>(context: context, builder: (_) => const _AddMenu());

/// Tấm RD-18 cho ngày [date]. Trả [AddDone] khi đã thêm được một nơi.
Future<AddOutcome?> showAddPlaceSheet(
  BuildContext context, {
  required String tripId,
  required String tripName,
  required DateTime date,
  required ActivityKind type,
}) {
  return showModalBottomSheet<AddOutcome>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    enableDrag: false,
    clipBehavior: Clip.antiAlias,
    builder: (context) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: FractionallySizedBox(
        heightFactor: .92,
        child: _AddPlaceSheet(tripId: tripId, tripName: tripName, date: date, type: type),
      ),
    ),
  );
}

class _AddMenu extends StatelessWidget {
  const _AddMenu();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final items = [
      (Icons.place_outlined, l10n.addMenuAttraction, ActivityKind.attraction),
      (Icons.theater_comedy_outlined, l10n.addMenuTour, ActivityKind.tour),
      (Icons.hotel_outlined, l10n.addMenuLodging, ActivityKind.lodging),
      (Icons.restaurant, l10n.addMenuDining, ActivityKind.dining),
    ];
    return SafeArea(
      child: Align(
        alignment: Alignment.bottomRight,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpace.s4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final (icon, label, type) in items)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpace.s2),
                  child: Material(
                    color: AppColors.surface,
                    shape: const StadiumBorder(),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => Navigator.of(context).pop(type),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: AppSize.touchMin),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4, vertical: AppSpace.s2),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(icon, size: 20, color: AppColors.primary),
                              const SizedBox(width: AppSpace.s3),
                              Flexible(child: Text(label, style: AppTypography.label)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              IconButton.filled(
                onPressed: () => Navigator.of(context).pop(),
                tooltip: l10n.placeSheetClose,
                icon: const Icon(Icons.close),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddPlaceSheet extends ConsumerStatefulWidget {
  const _AddPlaceSheet({required this.tripId, required this.tripName, required this.date, required this.type});

  final String tripId;
  final String tripName;
  final DateTime date;
  final ActivityKind type;

  @override
  ConsumerState<_AddPlaceSheet> createState() => _AddPlaceSheetState();
}

class _AddPlaceSheetState extends ConsumerState<_AddPlaceSheet> {
  // Messenger riêng để câu báo nằm trên tấm, không bị tấm che.
  final _messenger = GlobalKey<ScaffoldMessengerState>();
  final _text = TextEditingController();
  Timer? _debounce;
  late ActivityKind _type = widget.type;

  /// Chữ đã gửi đi tìm (sau khi ngừng gõ).
  var _query = '';

  /// Chữ đang tìm lúc mở tấm của mỗi nơi: chỉ nhớ chữ đã dẫn tới nơi được thêm.
  final _queries = <String, String>{};

  Itinerary? _held;
  AddOutcome? _result;
  var _opened = 0;
  var _closed = false;

  @override
  void dispose() {
    _debounce?.cancel();
    _text.dispose();
    super.dispose();
  }

  void _search(String text) {
    _debounce?.cancel();
    final query = text.trim();
    setState(() {
      if (query.length < _queryMin) _query = '';
    });
    if (query.length < _queryMin) return;
    _debounce = Timer(_searchDelay, () => setState(() => _query = query));
  }

  void _setText(String text) {
    _text.text = text;
    _search(text);
  }

  void _note(String message, {SnackBarAction? action}) => _messenger.currentState
    ?..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message), action: action));

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final itinerary = _held = ref.watch(savedItineraryProvider(widget.tripId)).value ?? _held;
    if (itinerary == null || itinerary.days.isEmpty) return const SizedBox.shrink();
    // Ngày đang xem không còn sau khi đọc lại (chuyến đổi ngày ở máy khác): dùng ngày đầu, tấm không được trống.
    final found = itinerary.days.indexWhere((d) => isSameDate(d.date, widget.date));
    final index = found < 0 ? 0 : found;
    final day = itinerary.days[index];
    final destination = ref
        .watch(destinationCatalogProvider)
        .value
        ?.where((d) => d.id == day.destinationId)
        .firstOrNull
        ?.name;
    final category = switch (_type) {
      ActivityKind.dining => l10n.placeCategoryDining,
      ActivityKind.lodging => l10n.placeCategoryLodging,
      ActivityKind.tour => l10n.placeCategoryTour,
      _ => l10n.placeCategoryAttraction,
    };

    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) _closed = true;
      },
      child: ScaffoldMessenger(
        key: _messenger,
        child: Scaffold(
          backgroundColor: AppColors.surface,
          resizeToAvoidBottomInset: false,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s3, AppSpace.s1, AppSpace.s1),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            destination == null ? category : l10n.placeSheetTitle(category, destination),
                            style: AppTypography.titleMd,
                          ),
                          Text(
                            l10n.itineraryAddToDay(index + 1),
                            style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).maybePop(),
                      tooltip: l10n.placeSheetClose,
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpace.s4, 0, AppSpace.s4, AppSpace.s2),
                child: TextField(
                  controller: _text,
                  onChanged: _search,
                  inputFormatters: [LengthLimitingTextInputFormatter(_queryMax)],
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: l10n.placeSearchHint,
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _text.text.isEmpty
                        ? null
                        : IconButton(
                            onPressed: () => _setText(''),
                            tooltip: l10n.placeSearchClear,
                            icon: const Icon(Icons.close),
                          ),
                  ),
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.only(bottom: AppSpace.s4),
                  children: _body(itinerary, index, destination ?? l10n.placeThisDestination),
                ),
              ),
            ],
          ),
          bottomNavigationBar: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s2, AppSpace.s4, AppSpace.s3),
              child: Row(
                children: [
                  Expanded(
                    child: AppButton(
                      label: l10n.placePin,
                      icon: Icons.add_location_alt_outlined,
                      variant: AppButtonVariant.secondary,
                      block: true,
                      onPressed: () => _note(l10n.placePinUnsupported),
                    ),
                  ),
                  const SizedBox(width: AppSpace.s2),
                  Expanded(
                    child: AppButton(
                      label: l10n.placeManual,
                      icon: Icons.edit_note,
                      variant: AppButtonVariant.secondary,
                      block: true,
                      onPressed: () => _note(l10n.placeManualUnsupported),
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

  List<Widget> _body(Itinerary itinerary, int index, String destination) {
    final l10n = context.l10n;
    final destinationId = itinerary.days[index].destinationId;
    final typed = _text.text.trim();

    if (typed.isNotEmpty) {
      if (typed.length < _queryMin) return [_paragraph(l10n.placeSearchTooShort)];
      // Chưa ngừng gõ đủ lâu ở lần đầu: chưa có gì để hiện.
      if (_query.isEmpty) return const [StateView.loading()];
      return _results(
        (destinationId: destinationId, type: null, q: _query),
        itinerary,
        index,
        empty: StateView.empty(message: l10n.placeNotFound(destination)),
      );
    }

    final recent = ref.watch(recentPlaceSearchesProvider(widget.tripId));
    final chips = [
      (ActivityKind.attraction, l10n.placeChipAttraction, l10n.placeSuggestedAttraction),
      (ActivityKind.dining, l10n.placeChipDining, l10n.placeSuggestedDining),
      (ActivityKind.lodging, l10n.placeChipLodging, l10n.placeSuggestedLodging),
      (ActivityKind.tour, l10n.placeChipTour, l10n.placeSuggestedTour),
    ];
    final empty = _paragraph(l10n.placeNoData(destination));
    return [
      _wrap([
        for (final (type, label, _) in chips)
          AppChip(label: label, selected: type == _type, onPressed: () => setState(() => _type = type)),
      ]),
      if (recent.isNotEmpty) ...[
        Row(
          children: [
            Expanded(child: _heading(l10n.placeRecent)),
            AppButton(
              label: l10n.placeRecentClear,
              variant: AppButtonVariant.text,
              onPressed: () => ref.read(recentPlaceSearchesProvider(widget.tripId).notifier).clear(),
            ),
          ],
        ),
        _wrap([
          for (final query in recent)
            AppChip(label: query, selected: false, icon: Icons.schedule, onPressed: () => _setText(query)),
        ]),
      ],
      _heading(chips.firstWhere((c) => c.$1 == _type).$3),
      // Máy chủ chưa có dữ liệu tour: không gọi mạng.
      if (_type == ActivityKind.tour)
        empty
      else
        ..._results((destinationId: destinationId, type: _type, q: null), itinerary, index, empty: empty),
    ];
  }

  List<Widget> _results(PlaceQuery query, Itinerary itinerary, int index, {required Widget empty}) {
    final value = ref.watch(placeSearchProvider(query));
    if (value.isLoading) return const [StateView.loading()];
    final error = value.error;
    if (error != null) {
      return [StateView.failure(error, onRetry: () => ref.invalidate(placeSearchProvider(query)))];
    }
    final places = value.value ?? const [];
    if (places.isEmpty) return [empty];
    return [for (final place in places) _row(place, itinerary, index)];
  }

  Widget _heading(String text) => Padding(
    padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s3, AppSpace.s4, AppSpace.s2),
    child: Text(text, style: AppTypography.label),
  );

  Widget _paragraph(String text) => Padding(
    padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s2, AppSpace.s4, AppSpace.s2),
    child: Text(text, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
  );

  Widget _wrap(List<Widget> children) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4),
    child: Wrap(spacing: AppSpace.s2, runSpacing: AppSpace.s2, children: children),
  );

  Widget _row(ActivityPlace place, Itinerary itinerary, int index) {
    final l10n = context.l10n;
    final lodging = place.type == ActivityKind.lodging;
    final secondary = AppTypography.caption.copyWith(color: AppColors.textSecondary);
    final rating = place.rating;
    final count = place.ratingCount;

    bool has(int i) => itinerary.days[i].activities.any((a) => a.place.id == place.id);
    final usedOn = has(index) ? index : List.generate(itinerary.days.length, (i) => i).where(has).firstOrNull;

    final String detail;
    if (lodging) {
      final price = place.price.status == DataStatus.known ? place.price.amountVnd : null;
      detail = price == null ? l10n.notDetermined : l10n.placePerNight(money(price));
    } else {
      final periods = place.openingHours.periodsOn(itinerary.days[index].date);
      detail = switch (periods) {
        null => l10n.placeNoOpeningHours,
        [] => l10n.placeClosedOnDay(index + 1),
        _ => l10n.placeOpens(periods.map((p) => '${clock(p.open)}–${clock(p.close)}').join(', ')),
      };
    }

    return InkWell(
      onTap: () => lodging ? _note(l10n.placeLodgingUnsupported) : _openSchedule(place),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSize.touchMin),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4, vertical: AppSpace.s2),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(_icon(place.type), color: AppColors.primary),
              const SizedBox(width: AppSpace.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(place.name, style: AppTypography.label),
                    if (rating != null)
                      Row(
                        children: [
                          Icon(Icons.star, size: 14, color: AppColors.warning),
                          const SizedBox(width: AppSpace.s1),
                          Flexible(
                            child: Text(
                              // Số lượt viết có dấu chấm nghìn như tiền, bỏ hậu tố.
                              count == null
                                  ? rating.toStringAsFixed(1)
                                  : '${rating.toStringAsFixed(1)} (${money(count).split(' ').first})',
                              style: secondary,
                            ),
                          ),
                        ],
                      ),
                    Text(detail, style: secondary),
                    if (!lodging && place.visitMinutes == null) Text(l10n.placeNoDuration, style: secondary),
                    if (usedOn != null)
                      Text(
                        l10n.placeAlreadyInDay(usedOn + 1),
                        style: AppTypography.caption.copyWith(color: AppColors.success),
                      ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: AppColors.textMuted),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openSchedule(ActivityPlace place) async {
    FocusScope.of(context).unfocus();
    _messenger.currentState?.removeCurrentSnackBar();
    _opened++;
    _result = null;
    _queries[place.id] = _text.text.trim();
    ScheduleChoice? chosen;

    final closedByItself = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      enableDrag: false,
      builder: (context) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: Consumer(
          builder: (context, ref, _) {
            final itinerary = ref.watch(savedItineraryProvider(widget.tripId)).value ?? _held!;
            return ScheduleSheet(
              tripName: widget.tripName,
              placeName: place.name,
              durationMinutes: place.visitMinutes,
              hasOpeningHours: place.openingHours.status == DataStatus.known,
              days: [
                for (final day in itinerary.days)
                  ScheduleDay(
                    date: day.date,
                    latestEnd: day.activities.fold<int?>(
                      null,
                      (end, a) => end == null || a.endTime > end ? a.endTime : end,
                    ),
                  ),
              ],
              initialDate: widget.date,
              onSubmit: (choice, session) => _submit(place, choice, session),
              onChanged: (choice) => chosen = choice,
            );
          },
        ),
      ),
    );
    if (closedByItself == true) {
      _finish(_result);
      return;
    }
    final choice = chosen;
    await _afterClose(place.id, choice == null ? null : _choice(place, choice));
  }

  AddChoice _choice(ActivityPlace place, ScheduleChoice choice) => AddChoice(
    placeId: place.id,
    placeName: place.name,
    date: choice.date,
    startTime: choice.startTime,
    endTime: choice.endTime,
  );

  Future<ScheduleStep> _submit(ActivityPlace place, ScheduleChoice choice, ScheduleSession session) async {
    final l10n = context.l10n;
    final outcome = await ref
        .read(addToItineraryProvider(widget.tripId))
        .add(_choice(place, choice), isOpen: () => session.isOpen, onSending: session.sending);
    // Đóng tấm giữa chừng: đường đóng tấm tự đối chiếu và báo.
    if (!session.isOpen) return const ScheduleStep.stay();
    return _stepFor(outcome, place, l10n);
  }

  ScheduleStep _stepFor(AddOutcome outcome, ActivityPlace place, AppLocalizations l10n) {
    if (outcome is! AddStay) {
      _result = outcome;
      return const ScheduleStep.close();
    }
    final failure = outcome.failure;
    final action = outcome.action;
    final pending = outcome.pending;
    return ScheduleStep.stay(
      message: failure == null ? null : _message(failure, l10n),
      actionLabel: switch (action) {
        AddAction.retry => l10n.stateRetry,
        AddAction.reload => L10n.reload,
        null => null,
      },
      action: action == null
          ? null
          : (choice, session) async {
              final adder = ref.read(addToItineraryProvider(widget.tripId));
              final next = pending == null
                  ? await adder.reload(_choice(place, choice))
                  : await adder.retry(pending, _choice(place, choice), onSending: session.sending);
              if (!session.isOpen) return const ScheduleStep.stay();
              return _stepFor(next, place, l10n);
            },
    );
  }

  String _message(Failure failure, AppLocalizations l10n) {
    if (failure is OfflineFailure || failure is NetworkFailure) return l10n.stateOfflineMessage;
    final field = failure is ApiFailure && failure.code == 'ITINERARY_VALIDATION_FAILED'
        ? failure.fieldErrors.firstOrNull?.messageVi
        : null;
    if (field != null && field.isNotEmpty) return field;
    return failure.displayMessage ?? l10n.stateErrorMessage;
  }

  /// Tấm "Thêm vào chuyến đi" bị đóng: còn lần lưu chưa rõ thì đối chiếu, không gửi gì.
  Future<void> _afterClose(String placeId, AddChoice? choice) async {
    // Cả tấm RD-18 đã bị gỡ (hết phiên): lần mở RD-63 sau tự đối chiếu.
    if (!mounted) return;
    final opened = _opened;
    final l10n = context.l10n;
    final notice = ref.read(itineraryNoticeProvider(widget.tripId).notifier);
    final outcome = await ref.read(addToItineraryProvider(widget.tripId)).sheetClosed(placeId, choice);
    // Đã mở tấm của nơi khác: tấm đó tự đối chiếu, không đóng nó.
    if (opened != _opened) return;
    final live = mounted && !_closed;
    switch (outcome) {
      // Tấm đã đóng thì lần lưu vẫn nằm trong câu chờ báo, RD-63 nói khi người dùng thấy được.
      case AddDone() || AddGone():
        if (live) _finish(outcome);
      case AddStay(:final record?):
        if (!live) return notice.stillUnclear(record);
        _note(
          l10n.itineraryAddUnclear(record.placeName),
          action: SnackBarAction(label: L10n.reload, onPressed: () => _afterClose(placeId, choice)),
        );
      case AddStay() || null:
        break;
    }
  }

  /// Đóng tấm RD-18, trả kết quả cho RD-63; nhớ chữ tìm của nơi vừa thêm được.
  void _finish(AddOutcome? outcome) {
    if (!mounted || _closed) return;
    if (outcome case AddDone(:final record)) {
      final query = _queries[record.placeId] ?? '';
      if (query.length >= _queryMin) {
        ref.read(recentPlaceSearchesProvider(widget.tripId).notifier).remember(query);
      }
    }
    Navigator.of(context).pop(outcome);
  }
}

IconData _icon(ActivityKind type) => switch (type) {
  ActivityKind.dining => Icons.restaurant,
  ActivityKind.lodging => Icons.hotel_outlined,
  ActivityKind.tour => Icons.theater_comedy_outlined,
  _ => Icons.place_outlined,
};
