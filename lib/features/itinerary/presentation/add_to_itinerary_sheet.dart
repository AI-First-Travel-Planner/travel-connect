import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_icons.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/result/failure.dart';
import '../../../core/shared/destinations/state/destination_catalog_provider.dart';
import '../../../core/shared/schedule/schedule_sheet.dart';
import '../../../core/shared/stay_choices/domain/stay_choices.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/state_view.dart';
import '../../tour/presentation/widgets/tour_matches.dart';
import '../domain/itinerary.dart';
import '../domain/itinerary_save.dart';
import '../domain/place_suggestions.dart';
import '../state/add_to_itinerary_controller.dart';
import '../state/saved_itinerary_controller.dart';
import 'manual_entry_sheet.dart';
import 'unscheduled_section.dart';

const _searchDelay = Duration(milliseconds: 300);
const _queryMin = 2;
const _queryMax = 100;

/// Mục của menu RD-63l: thêm một nơi theo loại, hoặc ghi khoản chi ([kind] là `null`).
enum AddMenuPick {
  attraction(ActivityKind.attraction),
  tour(ActivityKind.tour),
  lodging(ActivityKind.lodging),
  dining(ActivityKind.dining),
  expense(null);

  const AddMenuPick(this.kind);

  final ActivityKind? kind;
}

/// Menu RD-63l của nút cộng; [withExpense] thêm mục "Chi tiêu" (TASK-229).
Future<AddMenuPick?> showAddMenu(BuildContext context, {bool withExpense = false}) =>
    showDialog<AddMenuPick>(context: context, builder: (_) => _AddMenu(withExpense: withExpense));

/// Tấm RD-18 cho ngày [date]. Trả [AddDone] khi đã thêm được một nơi, [AddLodging] khi chọn một chỗ ở khác.
///
/// Có [suggestion] (nút "Đưa vào lịch" của mục "Chưa xếp giờ" ở RD-63, TASK-088): mở thẳng tấm chọn ngày giờ RD-63m
/// cho nơi đó, không hiện RD-18; đóng tấm chọn mà chưa thêm thì tự đóng luôn.
Future<AddOutcome?> showAddPlaceSheet(
  BuildContext context, {
  required String tripId,
  required String tripName,
  required DateTime date,
  required ActivityKind type,
  UnscheduledSuggestion? suggestion,
}) {
  final direct = suggestion != null;
  final clear = AppColors.surface.withValues(alpha: 0);
  return showModalBottomSheet<AddOutcome>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    enableDrag: false,
    clipBehavior: Clip.antiAlias,
    // Tấm ở đây chỉ giữ chỗ cho câu báo: không vẽ nền, bóng, màn mờ thứ hai chồng lên tấm RD-63m.
    backgroundColor: direct ? clear : null,
    elevation: direct ? 0 : null,
    barrierColor: direct ? clear : null,
    builder: (context) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: FractionallySizedBox(
        heightFactor: .92,
        child: _AddPlaceSheet(tripId: tripId, tripName: tripName, date: date, type: type, suggestion: suggestion),
      ),
    ),
  );
}

class _AddMenu extends StatelessWidget {
  const _AddMenu({required this.withExpense});

  final bool withExpense;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final items = [
      (Icons.place_outlined, l10n.addMenuAttraction, AddMenuPick.attraction),
      (Icons.theater_comedy_outlined, l10n.addMenuTour, AddMenuPick.tour),
      (Icons.hotel_outlined, l10n.addMenuLodging, AddMenuPick.lodging),
      (Icons.restaurant, l10n.addMenuDining, AddMenuPick.dining),
      if (withExpense) (AppIcons.coins, l10n.addMenuExpense, AddMenuPick.expense),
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
              for (final (icon, label, pick) in items)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpace.s2),
                  child: Material(
                    color: AppColors.surface,
                    shape: const StadiumBorder(),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => Navigator.of(context).pop(pick),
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
  const _AddPlaceSheet({
    required this.tripId,
    required this.tripName,
    required this.date,
    required this.type,
    this.suggestion,
  });

  final String tripId;
  final String tripName;
  final DateTime date;
  final ActivityKind type;

  /// Có thì tấm chạy ở chế độ mở thẳng RD-63m cho nơi này (xem [showAddPlaceSheet]).
  final UnscheduledSuggestion? suggestion;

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

  /// Chữ đang tìm lúc mở tấm của mỗi nơi: chỉ nhớ chữ đã dẫn tới nơi được thêm. Nơi tự nhập không có mục ở đây:
  /// chữ tìm không dẫn tới nơi có sẵn nào (AC-LT-30.7).
  final _queries = <PlaceKey, String>{};

  /// Nội dung "Nhập thủ công" thay chỗ nội dung tìm trong cùng tấm (TASK-033 FR-T033-1).
  var _manual = false;
  final _name = TextEditingController();
  String? _nameError;
  var _manualKind = ActivityKind.attraction;

  Itinerary? _held;
  AddOutcome? _result;
  var _opened = 0;
  var _closed = false;

  /// Chế độ mở thẳng RD-63m từ mục "Chưa xếp giờ" của RD-63.
  bool get _direct => widget.suggestion != null;

  @override
  void initState() {
    super.initState();
    final suggestion = widget.suggestion;
    if (suggestion != null) WidgetsBinding.instance.addPostFrameCallback((_) => _openDirect(suggestion));
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _text.dispose();
    _name.dispose();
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
      // "Nhập thủ công": nút quay lại của máy về nội dung tìm, lần nữa mới đóng tấm (TC-38).
      canPop: !_manual,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) {
          _closed = true;
        } else if (_manual) {
          _leaveManual();
        }
      },
      child: ScaffoldMessenger(
        key: _messenger,
        child: Scaffold(
          backgroundColor: _direct ? AppColors.surface.withValues(alpha: 0) : AppColors.surface,
          resizeToAvoidBottomInset: false,
          body: _direct ? const SizedBox.shrink() : Column(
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
                            _manual
                                ? l10n.placeManual
                                : destination == null
                                ? category
                                : l10n.placeSheetTitle(category, destination),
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
                      onPressed: _manual ? _closeSheet : () => Navigator.of(context).maybePop(),
                      tooltip: l10n.placeSheetClose,
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ),
              if (!_manual)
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
                // Giữ cả danh sách tìm khi ở "Nhập thủ công": về lại không phải tìm lần nữa, chữ tìm và chip còn nguyên.
                child: IndexedStack(
                  index: _manual ? 1 : 0,
                  children: [
                    ListView(
                      padding: const EdgeInsets.only(bottom: AppSpace.s4),
                      children: _body(itinerary, index, destination ?? l10n.placeThisDestination),
                    ),
                    ManualEntryBody(
                      controller: _name,
                      error: _nameError,
                      onChanged: (_) => setState(() => _nameError = null),
                      onBack: _leaveManual,
                    ),
                  ],
                ),
              ),
            ],
          ),
          bottomNavigationBar: _direct
              ? null
              : _manual
              ? ManualEntryFooter(enabled: collapseSpaces(_name.text).isNotEmpty, onPressed: _openManualSchedule)
              : SafeArea(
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
                            key: const ValueKey('manual-footer'),
                            label: l10n.placeManual,
                            icon: Icons.edit_note,
                            variant: AppButtonVariant.secondary,
                            block: true,
                            onPressed: _openManual,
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
        empty: StateView.empty(
          message: l10n.placeNotFound(destination),
          actionLabel: l10n.placeManual,
          onAction: _openManual,
        ),
      );
    }

    final recent = ref.watch(recentPlaceSearchesProvider(widget.tripId));
    final chips = [
      (ActivityKind.attraction, l10n.placeChipAttraction, l10n.placeSuggestedAttraction),
      (ActivityKind.dining, l10n.placeChipDining, l10n.placeSuggestedDining),
      (ActivityKind.lodging, l10n.placeChipLodging, l10n.placeSuggestedLodging),
      (ActivityKind.tour, l10n.placeChipTour, l10n.placeSuggestedTour),
    ];
    final empty = Column(
      children: [
        _paragraph(l10n.placeNoData(destination)),
        AppButton(label: l10n.placeManual, variant: AppButtonVariant.secondary, onPressed: _openManual),
      ],
    );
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
      // Chỉ ở Tham quan và Ăn uống, và chỉ khi chưa gõ (TASK-088 FR-T088-2).
      if (_type == ActivityKind.attraction || _type == ActivityKind.dining)
        UnscheduledSection(
          suggestions: itinerary.unscheduledSuggestions,
          variant: UnscheduledVariant.sheet,
          onPick: _openSuggestion,
        ),
      _heading(chips.firstWhere((c) => c.$1 == _type).$3),
      if (_type == ActivityKind.tour)
        TourMatches(destinationId: destinationId, empty: empty)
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
    // Gõ để tìm thì có cả tour khớp tên, xếp sau các nơi.
    final q = query.q;
    if (places.isEmpty) {
      return [q == null ? empty : TourMatches(destinationId: query.destinationId, q: q, empty: empty)];
    }
    return [
      for (final place in places) _row(place, itinerary, index),
      if (q != null) TourMatches(destinationId: query.destinationId, q: q),
    ];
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

    bool has(int i) => dayPlaceIds(itinerary.days[i]).contains(place.id);
    // Chỗ ở là lựa chọn của cả điểm đến, không phải một hoạt động trong ngày (TASK-166). Không có mục thì máy chủ
    // không nhận.
    final destinationId = itinerary.days[index].destinationId;
    final rooms = itinerary.lodgingOptions[destinationId];
    final current = lodging && rooms?.shown.firstOrNull?.id == place.id;
    void choose() {
      if (rooms == null) return _note(l10n.placeLodgingNotChangeable);
      _finish(AddLodging(destinationId: destinationId, id: place.id, name: place.name));
    }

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
      onTap: current
          ? null
          : lodging
          ? choose
          : () => _openSchedule(place, query: _text.text.trim()),
      child: Container(
        constraints: const BoxConstraints(minHeight: AppSize.touchMin),
        color: current ? AppColors.primaryContainer : null,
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
                    if (current)
                      Row(
                        children: [
                          Icon(Icons.check, size: 16, color: AppColors.primary),
                          const SizedBox(width: AppSpace.s1),
                          Flexible(
                            child: Text(
                              l10n.mealCurrent,
                              style: AppTypography.caption.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
              if (!current) Icon(Icons.chevron_right, color: AppColors.textMuted),
            ],
          ),
        ),
      ),
    );
  }

  /// Kind của nơi tự nhập theo chip đang chọn; contract không nhận `tour` ở đây (TASK-033 §11 A1).
  ActivityKind get _kindOfChip => switch (_type) {
    ActivityKind.dining => ActivityKind.dining,
    ActivityKind.lodging => ActivityKind.lodging,
    _ => ActivityKind.attraction,
  };

  /// Chữ tìm đã tìm xong mà không ra nơi nào thì điền sẵn làm tên (đã cắt, 60 ký tự đầu); còn lại để trống.
  String _prefill() {
    final typed = _text.text.trim();
    final itinerary = _held;
    if (typed.length < _queryMin || _query != typed || itinerary == null || itinerary.days.isEmpty) return '';
    final found = itinerary.days.indexWhere((d) => isSameDate(d.date, widget.date));
    final day = itinerary.days[found < 0 ? 0 : found];
    final places = ref.read(placeSearchProvider((destinationId: day.destinationId, type: null, q: _query))).value;
    return places != null && places.isEmpty ? typed.characters.take(manualNameMax).toString() : '';
  }

  void _openManual() {
    FocusScope.of(context).unfocus();
    _messenger.currentState?.removeCurrentSnackBar();
    setState(() {
      _manual = true;
      _manualKind = _kindOfChip;
      _name.text = _prefill();
      _nameError = null;
    });
  }

  /// "Quay lại tìm kiếm" và nút quay lại của máy: về nội dung tìm, còn chữ tìm và chip.
  void _leaveManual() {
    FocusScope.of(context).unfocus();
    setState(() => _manual = false);
  }

  /// Nút đóng ở "Nhập thủ công": đóng cả tấm về RD-63, không đổi lịch.
  void _closeSheet() {
    _closed = true;
    Navigator.of(context).pop();
  }

  /// [query] là chữ tìm dẫn tới nơi này, để nhớ vào "Tìm gần đây" khi thêm xong; `null` là không đi qua ô tìm
  /// (nơi lấy từ "Chưa xếp giờ", FR-T088-3).
  Future<void> _openSchedule(ActivityPlace place, {required String? query, DateTime? initialDate}) => _schedule(
    key: PlaceKey.catalog(place.id),
    name: place.name,
    durationMinutes: place.visitMinutes,
    hasOpeningHours: place.openingHours.status == DataStatus.known,
    query: query,
    initialDate: initialDate,
    choice: (c) => AddChoice.catalog(
      placeId: place.id,
      placeName: place.name,
      date: c.date,
      startTime: c.startTime,
      endTime: c.endTime,
    ),
  );

  /// "Chọn ngày và giờ" ở "Nhập thủ công": không có thời lượng điền sẵn, và không có khái niệm giờ mở cửa nên
  /// không hiện cảnh báo thiếu giờ mở cửa.
  Future<void> _openManualSchedule() {
    final name = collapseSpaces(_name.text);
    final kind = _manualKind;
    return _schedule(
      key: PlaceKey.custom(name),
      name: name,
      durationMinutes: null,
      hasOpeningHours: true,
      query: null,
      choice: (c) => AddChoice.custom(name: name, kind: kind, date: c.date, startTime: c.startTime, endTime: c.endTime),
    );
  }

  /// "Đưa vào lịch" của một gợi ý chưa xếp giờ: ngày chọn sẵn theo gợi ý nếu còn trong lịch (AC-27).
  Future<void> _openSuggestion(UnscheduledSuggestion suggestion) {
    final itinerary = _held;
    if (itinerary == null) return Future.value();
    return _openSchedule(
      suggestion.place,
      query: null,
      initialDate: suggestionStartDate(suggestion, itinerary, widget.date),
    );
  }

  /// Chế độ mở thẳng: mở tấm chọn giờ, rồi đóng tấm giữ chỗ. Câu "chưa rõ" (nếu có) đã giao cho RD-63 báo.
  Future<void> _openDirect(UnscheduledSuggestion suggestion) async {
    if (!mounted) return;
    await _openSuggestion(suggestion);
    if (mounted && !_closed) _closeSheet();
  }

  Future<void> _schedule({
    required PlaceKey key,
    required String name,
    required int? durationMinutes,
    required bool hasOpeningHours,
    required String? query,
    DateTime? initialDate,
    required AddChoice Function(ScheduleChoice) choice,
  }) async {
    FocusScope.of(context).unfocus();
    _messenger.currentState?.removeCurrentSnackBar();
    _opened++;
    _result = null;
    _nameError = null;
    if (query != null) _queries[key] = query;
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
              placeName: name,
              durationMinutes: durationMinutes,
              hasOpeningHours: hasOpeningHours,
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
              initialDate: initialDate ?? widget.date,
              onSubmit: (picked, session) => _submit(key, choice(picked), picked, session),
              onChanged: (picked) => chosen = picked,
            );
          },
        ),
      ),
    );
    if (closedByItself == true) {
      // Không có kết quả mà tấm tự đóng: máy chủ từ chối tên, ở lại "Nhập thủ công" để sửa.
      if (_result == null) {
        if (mounted) setState(() {});
        return;
      }
      _finish(_result);
      return;
    }
    final picked = chosen;
    await _afterClose(key, picked == null ? null : choice(picked));
  }

  Future<ScheduleStep> _submit(PlaceKey key, AddChoice choice, ScheduleChoice picked, ScheduleSession session) async {
    final l10n = context.l10n;
    final outcome = await ref
        .read(addToItineraryProvider(widget.tripId))
        .add(choice, isOpen: () => session.isOpen, onSending: session.sending);
    // Đóng tấm giữa chừng: đường đóng tấm tự đối chiếu và báo.
    if (!session.isOpen) return const ScheduleStep.stay();
    return _stepFor(outcome, key, choice, l10n);
  }

  ScheduleStep _stepFor(AddOutcome outcome, PlaceKey key, AddChoice choice, AppLocalizations l10n) {
    if (outcome is! AddStay) {
      _result = outcome;
      return const ScheduleStep.close();
    }
    final failure = outcome.failure;
    final action = outcome.action;
    final pending = outcome.pending;
    final invalid = key.isCustom ? _customInvalid(failure, l10n) : null;
    if (invalid != null) {
      _nameError = invalid;
      return const ScheduleStep.close();
    }
    return ScheduleStep.stay(
      message: failure == null ? null : _message(failure, l10n),
      actionLabel: switch (action) {
        AddAction.retry => l10n.stateRetry,
        AddAction.reload => L10n.reload,
        null => null,
      },
      action: action == null
          ? null
          : (picked, session) async {
              final adder = ref.read(addToItineraryProvider(widget.tripId));
              // Tải lại rồi thêm lại là lựa chọn mới theo giờ người dùng đang chọn; "Thử lại" giữ thân cũ.
              final next = pending == null
                  ? await adder.reload(_rebuilt(choice, picked))
                  : await adder.retry(pending, _rebuilt(choice, picked), onSending: session.sending);
              if (!session.isOpen) return const ScheduleStep.stay();
              return _stepFor(next, key, _rebuilt(choice, picked), l10n);
            },
    );
  }

  /// Cùng nơi, theo ngày và giờ người dùng đang chọn.
  AddChoice _rebuilt(AddChoice old, ScheduleChoice picked) => old.customName == null
      ? AddChoice.catalog(
          placeId: old.placeId!,
          placeName: old.placeName,
          date: picked.date,
          startTime: picked.startTime,
          endTime: picked.endTime,
        )
      : AddChoice.custom(
          name: old.customName!,
          kind: old.customKind!,
          date: picked.date,
          startTime: picked.startTime,
          endTime: picked.endTime,
        );

  /// Câu của máy chủ khi từ chối tên nơi tự nhập; `null` là lỗi khác.
  String? _customInvalid(Failure? failure, AppLocalizations l10n) {
    if (failure is! ApiFailure) return null;
    final field = failure.fieldErrors.where((e) => e.code == 'ITINERARY_CUSTOM_PLACE_INVALID').firstOrNull;
    if (field == null) return null;
    return field.messageVi.isNotEmpty ? field.messageVi : failure.displayMessage ?? l10n.stateErrorMessage;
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
  Future<void> _afterClose(PlaceKey key, AddChoice? choice) async {
    // Cả tấm RD-18 đã bị gỡ (hết phiên): lần mở RD-63 sau tự đối chiếu.
    if (!mounted) return;
    final opened = _opened;
    final l10n = context.l10n;
    final notice = ref.read(itineraryNoticeProvider(widget.tripId).notifier);
    final outcome = await ref.read(addToItineraryProvider(widget.tripId)).sheetClosed(key, choice);
    // Đã mở tấm của nơi khác: tấm đó tự đối chiếu, không đóng nó.
    if (opened != _opened) return;
    final live = mounted && !_closed;
    switch (outcome) {
      // Tấm đã đóng thì lần lưu vẫn nằm trong câu chờ báo, RD-63 nói khi người dùng thấy được.
      case AddDone() || AddGone():
        if (live) _finish(outcome);
      case AddStay(:final record?):
        if (!live) return notice.stillUnclear(record);
        // Tấm giữ chỗ trong suốt không có chỗ cho câu báo và che cả RD-63: giao cho RD-63, rồi đóng tấm.
        if (_direct) {
          notice.stillUnclear(record);
          return _closeSheet();
        }
        _note(
          l10n.itineraryAddUnclear(record.placeName),
          action: SnackBarAction(label: L10n.reload, onPressed: () => _afterClose(key, choice)),
        );
      case AddStay() || AddLodging() || null:
        break;
    }
  }

  /// Đóng tấm RD-18, trả kết quả cho RD-63; nhớ chữ tìm của nơi vừa thêm được.
  void _finish(AddOutcome? outcome) {
    if (!mounted || _closed) return;
    if (outcome case AddDone(:final record)) {
      final query = _queries[record.key] ?? '';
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
