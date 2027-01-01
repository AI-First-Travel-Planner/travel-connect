import 'dart:async';
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/l10n_context.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../../../core/shared/trip_list/domain/trip_manage.dart';
import '../../../core/models/models.dart';
import '../../../app/shell/placeholder_screen.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_icons.dart';
import '../../../core/design_system/tokens/app_overlay.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/map/map_types.dart';
import '../../../core/shared/assistant_proposal/domain/change_proposal.dart';
import '../../../core/shared/community/state/community_providers.dart';
import '../../../core/shared/destinations/presentation/destination_photo_loader.dart';
import '../../../core/shared/destinations/state/destination_photos_provider.dart';
import '../../../core/shared/photos/photo_info_sheet.dart';
import '../../../core/shared/stay_choices/domain/stay_choices.dart';
import '../../../core/shared/trip_members/domain/trip_access.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/format.dart';
import '../../../core/utils/geo.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/place_image.dart';
import '../../assistant/presentation/assistant_screen.dart';
import '../../map/presentation/trip_map_screen.dart';
import '../../share/presentation/share_trip_sheet.dart';
import '../../trip_export/presentation/export_sheet.dart';
import '../domain/itinerary.dart' show ActivityKind, Itinerary, ItineraryDay, PlaceOrigin, UnscheduledSuggestion;
import '../domain/itinerary_save.dart';
import '../domain/itinerary_sheet_mapper.dart';
import '../domain/place_suggestions.dart';
import '../state/activity_detail_controller.dart';
import '../state/add_to_itinerary_controller.dart';
import '../state/itinerary_optimize_controller.dart';
import '../state/saved_itinerary_controller.dart';
import 'activity_detail_screen.dart';
import 'add_to_itinerary_sheet.dart';
import 'cost_estimate_screen.dart';
import 'day_suggestions_section.dart';
import 'stay_choices_section.dart';
import 'swap_place_sheets.dart';
import 'timeline_row.dart';
import 'unscheduled_section.dart';

/// Khung chung của màn lịch từng ngày (RD-63), dùng cho hai lúc:
/// [saved] = false là phương án đang xem/sửa (detail), true là lịch trình đã lưu (itinerary).
class DayPlanView extends StatefulWidget {
  const DayPlanView({
    super.key,
    required this.days,
    required this.city,
    required this.planName,
    required this.start,
    required this.people,
    required this.saved,
    this.onTabs,
    this.tab = 'itinerary',
    this.tabBody,
    this.cityNames = const {},
    this.coverKey,
    this.onChoose,
    this.choosing = false,
    this.tripId,
    this.serverBacked = false,
    this.role,
    this.title,
    this.onManageTrip,
    this.onMembers,
    this.onCostEstimate,
    this.onOptimize,
    this.onOpenLeg,
    this.onAddExpense,
  });

  final List<PlanDay> days;
  final String city;
  final String planName;
  final DateTime start;
  final int people;
  final bool saved;

  /// Bấm tab Lịch trình / Chi tiêu / Kỷ niệm / Ghi chú (chỉ lịch đã lưu).
  final ValueChanged<String>? onTabs;

  /// Tab đang chọn.
  final String tab;

  /// Thân của tab khác Lịch trình: hiện dưới ảnh bìa và thanh tab, thay cho lịch. `null` thì hiện lịch.
  final Widget? tabBody;

  /// Tên các điểm đến theo `destinationId`, cho ngày ở thành phố khác [city].
  final Map<String, String> cityNames;
  final String? coverKey;

  /// Chọn lịch này từ màn đang xem phương án.
  final VoidCallback? onChoose;

  /// Đang gửi lựa chọn: khoá nút "Chọn lịch này", có vòng chờ.
  final bool choosing;

  /// Có khi là lịch đã lưu: bấm một nơi mở RD-57 (TASK-028).
  final String? tripId;

  /// Lịch đọc từ máy chủ, đã lưu (TASK-051) hoặc phương án đang xem (BUG-024): sửa thẳng trên
  /// màn này chỉ báo "chưa hỗ trợ" và giữ nguyên lịch; RD-57 ẩn các hàng chưa có dữ liệu. Lịch đã lưu thì thêm nơi
  /// (TASK-032) và sửa trong RD-57 (TASK-120) ghi được.
  final bool serverBacked;

  /// Vai trò trong chuyến: Người xem không thấy nút sửa, chỉ Trưởng nhóm thấy "Chia sẻ" (`collab-api.md` §1.2).
  final TripRole? role;

  /// Tên chuyến hiện trên thanh trên khi đã cuộn qua ảnh bìa; vắng thì dùng [city].
  final String? title;

  /// Mục cuối của menu chuyến: "Quản lý chuyến đi" (RD-11d) với lịch trên máy chủ, "Thông tin chuyến" (RD-31) với
  /// chuyến chỉ có trong phiên (TASK-163). `null` thì ẩn mục.
  final VoidCallback? onManageTrip;

  /// Mục "Thành viên" của menu chuyến mở RD-13; `null` (chuyến chỉ có trong phiên) thì mở màn chờ.
  final VoidCallback? onMembers;

  /// Nút "Chi phí ước tính" trên thanh trên của phương án đang xem (RD-63e, TASK-097); `null` thì ẩn nút.
  final VoidCallback? onCostEstimate;

  /// Nút "Tối ưu" ở chân lịch đã lưu (RD-65, TASK-123): mở RD-65, trả kết quả khi đã áp dụng. `null` thì ẩn nút.
  final Future<OptimizeApplied?> Function()? onOptimize;

  /// Chạm chặng tới một nơi (`Activity.id`) mở RD-58 (TASK-030): chỉ lịch đã lưu trên máy chủ; `null` thì chỉ xem.
  final ValueChanged<String>? onOpenLeg;

  /// Ghi khoản chi cho ngày đang xem, mục "Chi tiêu" ở menu nút cộng (TASK-229). `null` thì không có mục này.
  final ValueChanged<DateTime>? onAddExpense;

  @override
  State<DayPlanView> createState() => DayPlanViewState();
}

/// Dòng chen trước nơi thứ [index] của ngày: bữa ăn, nhận phòng.
typedef _Insert = ({int index, MapLatLng? position, Widget Function(TimelineLeg? leg) row});

class DayPlanViewState extends State<DayPlanView> {
  int _day = 0;

  ProviderSubscription<PendingNotices>? _notices;

  /// Đóng snackbar RD-65h đúng lúc bản hoàn tác hết hạn (TASK-123 FR-T123-6).
  Timer? _undoExpiry;

  /// Lịch đã lưu trên máy chủ.
  bool get _onServer => widget.saved && widget.serverBacked && widget.tripId != null;

  /// Thêm nơi ghi thật: lịch đã lưu trên máy chủ và vai trò sửa được.
  bool get _canAdd => _onServer && widget.role.canEditItinerary;

  /// RD-63e: phương án của máy chủ chỉ để xem, chọn rồi mới chỉnh (BUG-051). Lịch đã lưu thì Người xem chỉ xem.
  bool get _viewOnly => widget.serverBacked && (!widget.saved || !widget.role.canEditItinerary);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) dropFailedDestinationPhotos(ProviderScope.containerOf(context, listen: false));
    });
    if (!_onServer) return;
    // Sau khung hình đầu mới có ScaffoldMessenger để báo.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _notices = ProviderScope.containerOf(
        context,
        listen: false,
      ).listen(itineraryNoticeProvider(widget.tripId!), (_, _) => _showNotice(), fireImmediately: true);
    });
  }

  @override
  void didUpdateWidget(DayPlanView oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Lịch đọc lại có thể ít ngày hơn.
    if (_days.isNotEmpty) _day = _day.clamp(0, _days.length - 1);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Tấm hay màn che phía trên vừa đóng: nói nốt những gì đang chờ.
    if (_onServer && (ModalRoute.of(context)?.isCurrent ?? true)) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _showNotice());
    }
  }

  @override
  void dispose() {
    _notices?.close();
    _undoExpiry?.cancel();
    super.dispose();
  }

  var _takingNotices = false;

  /// Lần lưu chưa rõ được giải quyết khi không còn tấm nào để báo (TASK-032 §6 luật 6). Đang bị tấm hay màn
  /// khác che thì người dùng không thấy câu báo: giữ lại, chưa lấy.
  void _showNotice() {
    if (!mounted || _takingNotices || !(ModalRoute.of(context)?.isCurrent ?? true)) return;
    final tripId = widget.tripId!;
    final container = ProviderScope.containerOf(context, listen: false);
    final queue = container.read(itineraryNoticeProvider(tripId).notifier);
    // Lấy ra cũng làm provider báo đổi, gọi lại hàm này.
    _takingNotices = true;
    final notices = <SaveNotice>[];
    for (var notice = queue.take(); notice != null; notice = queue.take()) {
      notices.add(notice);
    }
    _takingNotices = false;

    final l10n = context.l10n;
    final bars = [
      for (final notice in notices)
        ?switch (notice) {
          SaveConfirmed(:final record) => SnackBar(
            content: Text(l10n.itineraryAddedEarlier(record.placeName, dayMonth(record.date), clock(record.startTime))),
          ),
          // Đã đối chiếu xong trong lúc câu còn chờ thì bỏ.
          SaveStillUnclear(:final record) when container.read(unclearSavesProvider(tripId)).contains(record) =>
            SnackBar(
              content: Text(l10n.itineraryAddUnclear(record.placeName)),
              action: SnackBarAction(label: L10n.reload, onPressed: () => _recheck(container, tripId, record)),
            ),
          SaveStillUnclear() => null,
        },
    ];
    if (bars.isEmpty) return;
    // Câu mới thay câu "Chưa rõ" cũ còn đang hiện.
    final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
    bars.forEach(messenger.showSnackBar);
  }

  /// "Tải lại" trên câu "Chưa rõ": lần đọc thấy đã vào lịch thì câu chờ báo tự hiện.
  Future<void> _recheck(ProviderContainer container, String tripId, UnclearSave record) async {
    final outcome = await container.read(addToItineraryProvider(tripId)).sheetClosed(record.key, null);
    if (outcome case AddStay(record: final unclear?)) {
      container.read(itineraryNoticeProvider(tripId).notifier).stillUnclear(unclear);
    }
  }

  /// Nút cộng và nút của ngày trống: lịch máy chủ đi RD-63l → RD-18, còn lại giữ tấm cũ.
  Future<void> _addActivity() async {
    if (!_canAdd) return _addActivitySheet();
    final onAddExpense = widget.onAddExpense;
    final pick = await showAddMenu(context, withExpense: onAddExpense != null);
    if (pick == null || !mounted) return;
    if (pick.kind case final type?) return _openAddSheet(type);
    onAddExpense?.call(_current.date);
  }

  /// RD-18 cho ngày đang xem, mở sẵn loại [type].
  Future<void> _openAddSheet(ActivityKind type) async {
    final outcome = await showAddPlaceSheet(
      context,
      tripId: widget.tripId!,
      tripName: widget.title ?? widget.city,
      date: _current.date,
      type: type,
    );
    _afterAdd(outcome);
  }

  /// "Đưa vào lịch" ở mục "Chưa xếp giờ": mở thẳng tấm chọn ngày giờ RD-63m cho nơi đó (TASK-088 FR-T088-3).
  Future<void> _addSuggestion(UnscheduledSuggestion suggestion) async {
    if (!_canAdd) return;
    final outcome = await showAddPlaceSheet(
      context,
      tripId: widget.tripId!,
      tripName: widget.title ?? widget.city,
      date: _current.date,
      type: ActivityKind.attraction,
      suggestion: suggestion,
    );
    _afterAdd(outcome);
  }

  /// Vuốt một dòng "Chưa xếp giờ": hỏi rồi xoá trên máy chủ (TASK-241). Không có Hoàn tác vì không route nào đưa gợi ý
  /// về đúng như cũ.
  Future<void> _removeSuggestion(UnscheduledSuggestion suggestion) async {
    final id = suggestion.id;
    if (!_canAdd || id == null) return;
    final l10n = context.l10n;
    final ok = await showAppDialog(
      context: context,
      title: l10n.unscheduledRemoveTitle(suggestion.place.name),
      cancel: L10n.cancel,
      confirm: L10n.delete,
      destructive: true,
    );
    if (ok != true || !mounted) return;
    final container = ProviderScope.containerOf(context, listen: false);
    final provider = savedItineraryProvider(widget.tripId!);
    // Lịch có thể đã đọc lại trong lúc hộp hỏi còn mở.
    final itinerary = container.read(provider).value;
    if (itinerary == null || !itinerary.unscheduledSuggestions.any((s) => s.id == id)) return _say(l10n.suggestStale);

    final messenger = ScaffoldMessenger.of(context);
    // Giữ lịch sống suốt thao tác, kể cả khi RD-63 đã đóng.
    final keep = container.listen(provider, (_, _) {});
    try {
      _say(l10n.suggestSaving, duration: const Duration(minutes: 1));
      final result = await container.read(provider.notifier).removeSuggestion(id, itinerary.version);
      if (!messenger.mounted) return;
      messenger.clearSnackBars();
      switch (result) {
        case null:
          messenger.showSnackBar(SnackBar(content: Text(l10n.assistantProposalBusy)));
        case Ok():
          messenger.showSnackBar(const SnackBar(content: Text(L10n.activityDeleted)));
        case Err(:final failure):
          showUndoFailure(messenger, l10n, failure, reload: () => container.read(provider.notifier).reload());
      }
    } finally {
      keep.close();
    }
  }

  /// Lịch đang giữ và ngày đang xem trong đó; `null` khi lịch vừa đọc lại không còn ngày này.
  (Itinerary, ItineraryDay)? _savedDay() {
    final itinerary = ProviderScope.containerOf(context, listen: false).read(savedItineraryProvider(widget.tripId!)).value;
    final day = itinerary?.days.where((d) => isSameDate(d.date, _current.date)).firstOrNull;
    return itinerary == null || day == null ? null : (itinerary, day);
  }

  /// Chọn một nơi ở dải gợi ý: thêm vào lịch (cùng đường với "Đưa vào lịch") hoặc thay một nơi trong ngày.
  Future<void> _pickSuggestion(SuggestedPlace suggestion) async {
    final day = _savedDay()?.$2;
    if (day == null) return;
    final place = suggestion.place;
    final dining = place.type == ActivityKind.dining;
    final l10n = context.l10n;
    final pick = await showSuggestionSheet(
      context,
      suggestion: suggestion,
      address: place.address == null ? null : _addressOf(_current)(place.address),
      dayNumber: _day + 1,
      targets: [
        if (dining)
          for (final meal in mealWindows.keys)
            if ([for (final c in day.diningOptions) if (c.meal == meal) c].shown.firstOrNull case final c?)
              (activityId: null, meal: meal, placeId: c.id, name: c.name, when: mealLabel(l10n, meal)),
        for (final a in day.activities)
          if ((a.place.type == ActivityKind.dining) == dining)
            (activityId: a.id, meal: null, placeId: a.place.id, name: a.place.name, when: clock(a.startTime)),
      ],
    );
    if (pick == null || !mounted) return;
    if (pick.replace case final target?) {
      await _replace(target, to: (id: place.id, name: place.name));
    } else {
      await _addSuggestion(UnscheduledSuggestion(place: place));
    }
  }

  /// Quán của [meal] đang ghi trên dòng thời gian.
  StayChoice? _mealOf(ItineraryDay? day, DiningMeal? meal) =>
      [for (final c in day?.diningOptions ?? const <StayChoice>[]) if (c.meal == meal) c].shown.firstOrNull;

  /// Chạm thẻ quán: đổi sang quán khác của bữa hoặc quán gần đó, hoặc xoá quán của bữa.
  Future<void> _changeMeal(DiningMeal meal) async {
    final (itinerary, day) = _savedDay() ?? (null, null);
    final current = _mealOf(day, meal);
    if (itinerary == null || day == null || current == null) return;
    final pick = await showChangeMealSheet(
      context,
      day: day,
      meal: meal,
      taken: plannedPlaceIds(itinerary),
      addressOf: _addressOf(_current),
    );
    if (pick == null || !mounted) return;
    if (pick.to case final to?) {
      await _replace((activityId: null, meal: meal, placeId: current.id, name: current.name, when: ''), to: to);
    } else {
      await _removeMeal(meal, current);
    }
  }

  /// Nút đổi quán trên thẻ quán có giờ: đổi sang quán gần đó (journal 2026-12-31-rd-63-doi-quan).
  Future<void> _changeEatery(String activityId) async {
    final (itinerary, day) = _savedDay() ?? (null, null);
    final place = itinerary?.find(activityId)?.activity.place;
    if (itinerary == null || day == null || place == null) return;
    final pick = await showChangeMealSheet(
      context,
      day: day,
      eatery: place,
      taken: plannedPlaceIds(itinerary),
      addressOf: _addressOf(_current),
    );
    if (pick?.to case final to? when mounted) {
      await _replace((activityId: activityId, meal: null, placeId: place.id, name: place.name, when: ''), to: to);
    }
  }

  /// Hỏi rồi xoá mọi quán của [meal] trong ngày: gửi hai danh sách rỗng (`itinerary-api.md` §2.8). Chừa quán dự phòng
  /// lại thì quán đó hiện thay chỗ [current].
  Future<void> _removeMeal(DiningMeal meal, StayChoice current) async {
    final l10n = context.l10n;
    final ok = await showAppDialog(
      context: context,
      title: l10n.mealRemoveTitle(current.name),
      message: switch (meal) {
        DiningMeal.lunch => l10n.mealRemoveLunch,
        DiningMeal.dinner => l10n.mealRemoveDinner,
        DiningMeal.cafe => l10n.mealRemoveCafe,
      },
      cancel: L10n.cancel,
      confirm: L10n.delete,
      destructive: true,
    );
    if (ok != true || !mounted) return;
    // Lịch có thể đã đọc lại trong lúc tấm, hộp hỏi còn mở.
    final (itinerary, day) = _savedDay() ?? (null, null);
    if (itinerary == null || day == null || _mealOf(day, meal)?.id != current.id) return _say(l10n.suggestStale);

    final kind = ProposalMealKind.values.byName(meal.name);
    final draft = ItinerarySaveDraft.from(itinerary);
    await _saveSwap(
      draft.withMeals(day.date, [ProposalMeal(meal: kind)]),
      before: draft.withMeals(day.date, [mealLists(day, kind)]),
      message: L10n.activityDeleted,
    );
  }

  /// Lưu lần thay rồi báo kèm Hoàn tác. Dựng thân trên lịch đang giữ lúc lưu, không phải lúc mở tấm.
  Future<void> _replace(SwapTarget target, {required ({String id, String name}) to}) async {
    final l10n = context.l10n;
    final (itinerary, day) = _savedDay() ?? (null, null);
    final activity = target.activityId == null ? null : itinerary?.find(target.activityId!)?.activity;
    // Lịch có thể đã đọc lại trong lúc tấm còn mở.
    final now = target.activityId != null
        ? activity?.place.id
        : _mealOf(day, target.meal)?.id;
    if (itinerary == null || day == null || now != target.placeId) return _say(l10n.suggestStale);

    var draft = ItinerarySaveDraft.from(itinerary);
    ItinerarySaveDraft? before = draft;
    if (target.meal case final meal?) {
      final meals = swapMeal(day, meal, from: target.placeId, to: to.id);
      draft = draft.withMeals(day.date, meals);
      before = before.withMeals(day.date, [for (final m in meals) mealLists(day, m.meal)]);
    } else {
      draft = draft.replacePlace(target.activityId!, to.id);
      // Nơi tự nhập có thể không được máy chủ nhận lại qua `placeId`: không Hoàn tác, như khi xoá.
      final origin = activity!.place.origin;
      if (origin == PlaceOrigin.userManual || origin == PlaceOrigin.userPinned) before = null;
    }
    await _saveSwap(
      draft,
      before: before,
      activityId: target.activityId,
      message: l10n.suggestReplaced(target.name, to.name),
    );
  }

  /// Đổi chỗ ở của cả điểm đến (TASK-166 FR-T166-5): một danh sách dùng chung cho mọi đêm ở đó. [from] là chỗ đang
  /// dùng lúc mở tấm "Chỗ ở gợi ý"; `null` khi chọn từ RD-18, vì tấm đó vẽ theo lịch đang giữ.
  Future<void> _swapLodging(String destinationId, {String? from, required ({String id, String name}) to}) async {
    if (!mounted) return;
    final container = ProviderScope.containerOf(context, listen: false);
    final itinerary = container.read(savedItineraryProvider(widget.tripId!)).value;
    final current = itinerary?.lodgingOptions[destinationId];
    if (itinerary == null || current == null || (from != null && current.shown.firstOrNull?.id != from)) {
      return _say(context.l10n.suggestStale);
    }
    final draft = ItinerarySaveDraft.from(itinerary);
    await _saveSwap(
      draft.withLodging(destinationId, swapLodging(current, to.id)),
      before: draft.withLodging(destinationId, [for (final c in current) c.id]),
      message: context.l10n.stayLodgingSwapped(to.name),
    );
  }

  /// Bỏ cả câu đang xếp hàng: "Đang lưu" còn chờ mà hiện sau kết quả thì sai.
  void _say(String message, {Duration duration = const Duration(seconds: 4)}) => ScaffoldMessenger.of(context)
    ..clearSnackBars()
    ..showSnackBar(SnackBar(content: Text(message), duration: duration));

  /// Gửi [draft], xong thì báo [message]; có [before] thì kèm Hoàn tác về bản đó.
  Future<void> _saveSwap(
    ItinerarySaveDraft draft, {
    required ItinerarySaveDraft? before,
    String? activityId,
    required String message,
  }) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final tripId = widget.tripId!;
    final container = ProviderScope.containerOf(context, listen: false);
    final editor = container.read(itineraryEditorProvider(tripId).notifier);
    void failed(Failure failure) => showUndoFailure(
      messenger,
      l10n,
      failure,
      reload: () => container.read(savedItineraryProvider(tripId).notifier).reload(),
    );
    // Giữ tới khi có kết quả; hạn chờ của lần gửi ngắn hơn một phút.
    _say(l10n.suggestSaving, duration: const Duration(minutes: 1));
    final result = await editor.replace(draft, before: before, activityId: activityId);
    if (messenger.mounted) messenger.clearSnackBars();
    switch (result) {
      case null when messenger.mounted:
        messenger.showSnackBar(SnackBar(content: Text(l10n.assistantProposalBusy)));
      case Ok(value: final token) when messenger.mounted:
        showUndoSnack(
          messenger,
          editor,
          message: message,
          token: token,
          serverBacked: true,
          onUndone: (undone) {
            if (undone case Err(:final failure)) failed(failure);
          },
        );
      case Err(:final failure):
        failed(failure);
      case _:
        break;
    }
  }

  /// Đã thêm được một nơi: sang ngày của nơi đó và báo. Chọn chỗ ở thì lưu ở đây.
  void _afterAdd(AddOutcome? outcome) {
    if (!mounted) return;
    if (outcome case AddLodging(:final destinationId, :final id, :final name)) {
      unawaited(_swapLodging(destinationId, to: (id: id, name: name)));
      return;
    }
    if (outcome is! AddDone) return;
    final record = outcome.record;
    ProviderScope.containerOf(context, listen: false).read(itineraryNoticeProvider(widget.tripId!).notifier).clear();
    final index = _days.indexWhere((d) => isSameDate(d.date, record.date));
    if (index >= 0) setState(() => _day = index);
    final day = dayMonth(record.date);
    _snack(
      outcome.asChosen
          ? context.l10n.itineraryAdded(day)
          : context.l10n.itineraryAddedEarlier(record.placeName, day, clock(record.startTime)),
    );
  }

  List<PlanDay> get _days => widget.days;
  PlanDay get _current => _days[_day.clamp(0, _days.length - 1)];

  DateTime _dateOf(int i) => widget.start.add(Duration(days: i));
  String _dayName(int i) =>
      widget.saved ? '${_dateOf(i).day} ${monthName(_dateOf(i))}' : '${L10n.dayN} ${i + 1}';

  static const _legMinutes = 15;

  /// Lịch trên máy chủ chưa sửa được (TASK-051 FR-T051-5): báo rồi trả `true` để bỏ thao tác.
  bool _blockedEdit() {
    if (!widget.serverBacked) return false;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(context.l10n.itineraryEditUnsupported)));
    return true;
  }

  /// RD-57: sửa đi qua repository, lịch máy chủ thì qua [savedItineraryProvider]; khi quay lại vẽ lại từ dữ liệu đã đổi, kết quả xoá hiện kèm Hoàn tác.
  Future<void> _openDetail(Stop s) async {
    final tripId = widget.tripId!;
    final result = await Navigator.of(context).push<ActivityDetailResult>(
      MaterialPageRoute(
        builder: (_) => ActivityDetailScreen(
          tripId: tripId,
          activityId: s.activityId ?? '${s.id}',
          city: widget.city,
          serverBacked: widget.serverBacked,
          canEdit: !_viewOnly,
        ),
      ),
    );
    if (!mounted) return;
    setState(() {});
    if (result == null) return;
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final container = ProviderScope.containerOf(context, listen: false);
    showUndoSnack(
      messenger,
      container.read(itineraryEditorProvider(tripId).notifier),
      message: result.message,
      token: result.undoToken,
      serverBacked: widget.serverBacked,
      onUndone: (undone) {
        if (mounted) setState(() {});
        if (undone case Err(:final failure)) {
          showUndoFailure(
            messenger,
            l10n,
            failure,
            reload: () => container.read(savedItineraryProvider(tripId).notifier).reload(),
          );
        }
      },
    );
  }

  List<String> _warnings(Stop s, List<Stop> day) {
    final clash = day.where((x) => x.id != s.id && s.time < x.time + x.length && x.time < s.time + s.length).map((x) => x.name);
    return [
      for (final c in clash) '${L10n.clash} $c',
      if (s.time + s.length > 22 * 60) 'Hoạt động kết thúc sau 22:00',
    ];
  }

  /// RD-63e chạm một nơi mở RD-06; nơi tự thêm không có trang địa điểm nên chỉ xem (BUG-051).
  VoidCallback? _openPlace(Stop s) {
    final placeId = s.placeId;
    if (placeId == null) return null;
    return () => ProviderScope.containerOf(
      context,
      listen: false,
    ).read(communityNavigatorProvider).openPlace(context, placeId: placeId, name: s.name);
  }

  void _editStop(Stop s) {
    if (widget.saved && widget.tripId != null) {
      _openDetail(s);
      return;
    }
    if (_blockedEdit()) return;
    setState(() {
      final day = _current.stops;
      final index = day.indexOf(s);
      showAppSheet<void>(
        context: context,
        child: _EditStopSheet(
          stop: s,
          dayName: _dayName(_day),
          canUp: index > 0,
          canDown: index < day.length - 1,
          warnings: () => _warnings(s, day),
          onOpenHours: () => ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Giờ mở cửa lấy từ dữ liệu địa điểm: sẽ nối backend.')),
          ),
          onChanged: () => setState(() {}),
          onPin: () => setState(() => s.pinned = !s.pinned),
          onMove: (by) => setState(() {
            final x = day.removeAt(index);
            day.insert((index + by).clamp(0, day.length), x);
          }),
          onDelete: () {
            setState(() => day.remove(s));
            Navigator.of(context).pop();
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã xoá')));
          },
        ),
      );
    });
  }

  /// Tấm quán mẫu của chuyến cục bộ; lịch máy chủ đi [_changeEatery].
  void _swapStop(Stop s) {
    final alternatives = ['Cao lầu Cô Sáu', 'Cơm gà Bà Lành', 'Mì Quảng Chú Năm', 'Bánh khọt Dì Tư']
        .where((n) => n != s.name)
        .toList();
    showAppSheet<void>(
      context: context,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(L10n.whereEat, style: AppTypography.titleMd)),
                IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
              ],
            ),
            for (final a in alternatives)
              ListTile(
                leading: Icon(Icons.restaurant, color: AppColors.primary),
                title: Text(a),
                onTap: () {
                  setState(() => s
                    ..name = a
                    ..mine = true);
                  Navigator.pop(context);
                },
              ),
          ],
        ),
      ),
    );
  }

  void _addDay() {
    if (_blockedEdit()) return;
    setState(() {
      _days.add(PlanDay(date: _dateOf(_days.length), stops: []));
      _day = _days.length - 1;
    });
  }

  void _removeDay() {
    if (_blockedEdit()) return;
    setState(() {
      _days.removeAt(_day);
      if (_days.isEmpty) _days.add(PlanDay(date: _dateOf(0), stops: []));
      _day = (_day - 1).clamp(0, _days.length - 1);
    });
  }

  void _dayMenu() {
    if (_blockedEdit()) return;
    final one = _days.length < 2;
    showAppSheet<void>(
      context: context,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.arrow_upward),
              title: const Text(L10n.addDayBefore),
              onTap: () {
                setState(() {
                  _days.insert(_day, PlanDay(date: _dateOf(_day), stops: []));
                });
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.arrow_downward),
              title: const Text(L10n.addDayAfter),
              onTap: () {
                setState(() {
                  _days.insert(_day + 1, PlanDay(date: _dateOf(_day + 1), stops: []));
                  _day += 1;
                });
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.swap_vert),
              title: const Text(L10n.moveDayTo),
              enabled: !one,
              onTap: () {
                Navigator.pop(context);
                _moveDaySheet();
              },
            ),
            ListTile(
              leading: const Icon(Icons.sort),
              title: const Text(L10n.sortDays),
              enabled: !one,
              onTap: () {
                Navigator.pop(context);
                _sortDaysSheet();
              },
            ),
            ListTile(
              leading: Icon(Icons.delete_outline, color: AppColors.error),
              title: Text(L10n.deleteDay, style: TextStyle(color: AppColors.error)),
              enabled: !one,
              onTap: () async {
                Navigator.pop(context);
                final ok = await showAppDialog(
                  context: context,
                  title: '${L10n.deleteDayTitle} (${_dayName(_day)})',
                  message: L10n.deleteDayBody,
                  confirm: L10n.delete,
                  destructive: true,
                );
                if (ok == true && mounted) _removeDay();
              },
            ),
          ],
        ),
      ),
    );
  }

  void _moveDaySheet() {
    showAppSheet<void>(
      context: context,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < _days.length; i++)
              if (i != _day)
                ListTile(
                  title: Text('${L10n.dayN} ${i + 1}'),
                  subtitle: Text('${_days[i].stops.length} ${L10n.activities}'),
                  onTap: () {
                    setState(() {
                      final x = _days.removeAt(_day);
                      _days.insert(i, x);
                      _day = i;
                    });
                    Navigator.pop(context);
                  },
                ),
          ],
        ),
      ),
    );
  }

  void _sortDaysSheet() {
    showAppSheet<void>(
      context: context,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Các ngày của chuyến đi', style: AppTypography.titleMd),
            const SizedBox(height: 8),
            for (var i = 0; i < _days.length; i++)
              Row(
                children: [
                  Expanded(
                    child: Text('${L10n.dayN} ${i + 1} · ${_days[i].stops.length} ${L10n.activities}'),
                  ),
                  IconButton(
                    onPressed: i == 0 ? null : () => setState(() {
                      final x = _days.removeAt(i);
                      _days.insert(i - 1, x);
                      if (_day == i) _day = i - 1;
                    }),
                    icon: const Icon(Icons.keyboard_arrow_up),
                    tooltip: 'Đưa ngày ${i + 1} lên',
                  ),
                  IconButton(
                    onPressed: i == _days.length - 1 ? null : () => setState(() {
                      final x = _days.removeAt(i);
                      _days.insert(i + 1, x);
                      if (_day == i) _day = i + 1;
                    }),
                    icon: const Icon(Icons.keyboard_arrow_down),
                    tooltip: 'Đưa ngày ${i + 1} xuống',
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  void _addActivitySheet() {
    if (_blockedEdit()) return;
    final ideas = ['Cà phê ven sông', 'Chợ đêm', 'Bảo tàng địa phương', 'Bãi biển'];
    showAppSheet<void>(
      context: context,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${L10n.addActivity} ${_day + 1}', style: AppTypography.titleMd),
            const SizedBox(height: 8),
            for (final t in ideas)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.add_circle_outline, color: AppColors.primary),
                title: Text(t),
                onTap: () {
                  setState(() {
                    final last = _current.stops.isEmpty ? null : _current.stops.last;
                    _current.stops.add(Stop(
                      id: DateTime.now().microsecondsSinceEpoch,
                      name: t,
                      time: last == null ? 540 : (last.time + last.length + _legMinutes).clamp(0, 1320),
                      length: 60,
                      kind: StopKind.spot,
                      address: 'Trung tâm, Việt Nam',
                    ));
                  });
                  Navigator.pop(context);
                },
              ),
          ],
        ),
      ),
    );
  }

  /// RD-63 → RD-56 (FR-T086-5). Chỉ lịch đã lưu trên máy chủ có bản đồ; chuyến chỉ có trong máy báo "chưa có bản đồ";
  /// phương án đang xem giữ câu báo cũ vì staging chưa có endpoint bản đồ cho phương án.
  void _openMap() {
    final tripId = widget.tripId;
    if (!widget.saved) {
      _snack(context.l10n.mapPlanOptionNoMap);
      return;
    }
    if (!widget.serverBacked || tripId == null) {
      _snack(context.l10n.mapNoMapForTrip);
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TripMapScreen(
          tripId: tripId,
          title: widget.city,
          initialDate: _dateOf(_day),
          onOpenActivity: (activityId) => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => ActivityDetailScreen(
                tripId: tripId,
                activityId: activityId,
                city: widget.city,
                serverBacked: widget.serverBacked,
                canEdit: !_viewOnly,
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _snack(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  void _openPlaceholder(String code, String title) => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => PlaceholderScreen(code: code, title: title)),
      );

  /// RD-28 theo chuyến khi lịch đã lưu trên máy chủ; chưa có `tripId` thì hỏi chung (TASK-121 FR-T121-6, §11 A4).
  /// Cuộc theo chuyến được áp đề xuất vào lịch này; RD-28 đóng bằng "Xem lịch trình" thì chuyển sang ngày có thay đổi
  /// đầu tiên, `null` thì giữ tab (TASK-122 FR-T122-6).
  Future<void> _openAskLaCa() async {
    final tripId = widget.tripId;
    final container = ProviderScope.containerOf(context, listen: false);
    final result = await Navigator.of(context).push<Object?>(
      MaterialPageRoute<Object?>(
        builder: (_) => _onServer
            ? AssistantScreen(
                tripId: tripId,
                destinationName: widget.city,
                applier: _canAdd
                    ? ItineraryProposalApplier(() => container.read(savedItineraryProvider(tripId!).notifier))
                    : null,
              )
            : const AssistantScreen(),
      ),
    );
    if (!mounted || result is! DateTime) return;
    final index = _days.indexWhere((d) => isSameDate(d.date, result));
    if (index >= 0) setState(() => _day = index);
  }

  /// Xuất lịch đang xem (TASK-041): chụp một lần từ lịch đã đọc, không gọi thêm API.
  Future<void> _openExport() async {
    final l10n = context.l10n;
    final container = ProviderScope.containerOf(context, listen: false);
    final itinerary = container.read(savedItineraryProvider(widget.tripId!)).value;
    if (itinerary == null || itinerary.days.isEmpty) {
      _snack(l10n.stateErrorMessage);
      return;
    }
    // RD-63 truyền nhãn "chưa xác định" khi thiếu nơi đến.
    final city = widget.city == l10n.notDetermined ? null : widget.city;
    await showExportSheet(context, itinerarySheetFrom(itinerary, title: widget.title, city: city));
  }

  /// Tấm Chia sẻ chuyến đi (RD-14) của lịch đang xem.
  Future<void> _openShare(String tripId) async {
    final l10n = context.l10n;
    final container = ProviderScope.containerOf(context, listen: false);
    // Lịch lệch với chuyến thì ngày của lịch không phải ngày của chuyến: để trống, không hiện sai.
    final mismatched = container.read(savedItineraryProvider(tripId)).value?.isMismatched ?? false;
    String isoDate(DateTime date) => date.toIso8601String().substring(0, 10);
    final exit = await showShareTripSheet(
      context,
      TripSummary(
        id: tripId,
        title: widget.title,
        // RD-63 truyền nhãn "chưa xác định" khi thiếu nơi đến.
        destinations: widget.city == l10n.notDetermined
            ? null
            : [TripDestinationRef(destinationId: '', name: widget.city, order: 1)],
        startDate: mismatched ? null : isoDate(_days.first.date),
        endDate: mismatched ? null : isoDate(_days.last.date),
        calendarDays: mismatched ? null : _days.length,
        membership: const TripMembership(status: MembershipStatus.active),
      ),
    );
    if (!mounted || exit != ShareSheetExit.tripGone) return;
    _snack(l10n.tripNotFound);
    container.invalidate(savedItineraryProvider(tripId));
  }

  /// Menu ba chấm của chuyến (TASK-052 §11 Q1): mục chưa có màn mở màn chờ; mục quản lý chỉ có khi có
  /// [DayPlanView.onManageTrip].
  Future<void> _openTripMenu(BuildContext anchor) async {
    final l10n = context.l10n;
    final box = anchor.findRenderObject()! as RenderBox;
    final overlay = Overlay.of(context).context.findRenderObject()! as RenderBox;
    final position = RelativeRect.fromRect(
      Rect.fromPoints(
        box.localToGlobal(box.size.bottomLeft(Offset.zero), ancestor: overlay),
        box.localToGlobal(box.size.bottomRight(Offset.zero), ancestor: overlay),
      ),
      Offset.zero & overlay.size,
    );
    final manage = widget.onManageTrip;
    final picked = await showMenu<String>(
      context: context,
      position: position,
      items: [
        PopupMenuItem(value: 'RD-64', child: Text(l10n.itineraryMenuEstimate)),
        if (widget.role.canManageTrip) PopupMenuItem(value: 'RD-14', child: Text(l10n.itineraryMenuShare)),
        PopupMenuItem(value: 'RD-13', child: Text(l10n.itineraryMenuMembers)),
        if (manage != null)
          PopupMenuItem(
            value: 'manage',
            child: Text(widget.serverBacked ? l10n.itineraryMenuManage : L10n.infoTripInfo),
          ),
        if (_onServer && _days.isNotEmpty) PopupMenuItem(value: 'RD-16', child: Text(l10n.itineraryMenuExport)),
      ],
    );
    if (!mounted) return;
    switch (picked) {
      case 'RD-64':
        final tripId = widget.tripId;
        // Chi phí tính ở máy chủ, chuyến cục bộ chưa có.
        if (widget.serverBacked && tripId != null) {
          await Navigator.of(
            context,
          ).push(
            MaterialPageRoute<void>(
              builder: (_) => CostEstimateScreen(tripId: tripId, canEditTrip: widget.role.canManageTrip),
            ),
          );
        } else {
          _openPlaceholder('RD-64', l10n.itineraryMenuEstimate);
        }
      case 'RD-14':
        final tripId = widget.tripId;
        // Mức chia sẻ nằm ở máy chủ, chuyến cục bộ chưa có.
        if (widget.serverBacked && tripId != null) {
          await _openShare(tripId);
        } else {
          _openPlaceholder('RD-14', l10n.itineraryMenuShare);
        }
      case 'RD-13':
        final onMembers = widget.onMembers;
        onMembers == null ? _openPlaceholder('RD-13', l10n.itineraryMenuMembers) : onMembers();
      case 'manage':
        manage?.call();
      case 'RD-16':
        await _openExport();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final day = _current;
    final (rows, nightLeg) = _timeline(day);
    final cover = widget.coverKey ?? PlaceImage.keyFor(widget.city);
    final end = widget.start.add(Duration(days: _days.length - 1));
    final tabs = widget.saved ? widget.onTabs : null;
    final tabBody = widget.tabBody;
    final topInset = MediaQuery.paddingOf(context).top;

    return Column(
      children: [
        Expanded(
          child: Stack(
            children: [
              CustomScrollView(
                slivers: [
                  // Bộ tải nằm ngoài ảnh bìa ghim: ảnh bìa dựng lại ở mỗi khung cuộn, cỡ giải mã theo khung chưa cuộn.
                  DestinationPhotoLoader(
                    destinationId: widget.cityNames.entries.where((e) => e.value == widget.city).firstOrNull?.key,
                    name: widget.city,
                    kind: DestinationPhotoKind.large,
                    frame: Size(MediaQuery.sizeOf(context).width, _CoverHeader.fullHeight(topInset, tabs: tabs != null)),
                    builder: (context, loaded) => SliverPersistentHeader(
                      pinned: true,
                      delegate: _CoverHeader(
                        topInset: topInset,
                        title: widget.title ?? widget.city,
                        city: widget.city,
                        planName: widget.planName,
                        cover: cover,
                        loaded: loaded,
                        range: widget.saved ? dateRange(widget.start, end) : '${_days.length} ngày',
                        people: widget.people,
                        activities: _days.fold(0, (t, d) => t + d.stops.length),
                        onBack: () => Navigator.of(context).maybePop(),
                        onMap: _openMap,
                        onAskLaCa: widget.saved ? _openAskLaCa : null,
                        onTripMenu: widget.saved ? _openTripMenu : null,
                        onCostEstimate: widget.saved ? null : widget.onCostEstimate,
                        tab: widget.tab,
                        onTab: tabs,
                      ),
                    ),
                  ),
                  if (tabBody != null)
                    SliverFillRemaining(hasScrollBody: false, child: tabBody)
                  else ...[
                    if (widget.saved && !_viewOnly)
                      SliverToBoxAdapter(
                        child: InkWell(
                          onTap: () => _snack(l10n.itineraryDescriptionUnsupported),
                          child: ConstrainedBox(
                            // Vùng chạm ≥ 48dp (rule 04).
                            constraints: const BoxConstraints(minHeight: AppSize.touchMin),
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s3, AppSpace.s4, AppSpace.s1),
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  l10n.itineraryAddDescription,
                                  style: AppTypography.body.copyWith(color: AppColors.textMuted),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    SliverToBoxAdapter(child: _dayRow()),
                    if (_canAdd) SliverToBoxAdapter(child: _dayActions()),
                    if (day.stops.isEmpty) SliverToBoxAdapter(child: _emptyDay()),
                    SliverList.list(children: rows),
                    // Chuyến cục bộ không có lựa chọn của máy chủ (TASK-096 AC-07).
                    if (widget.serverBacked)
                      SliverToBoxAdapter(
                        child: StayChoicesSection(
                          dining: [
                            for (final c in day.dining)
                              if (!mealWindows.containsKey(c.meal)) c,
                          ],
                          lodging: day.lodging,
                          addressOf: _addressOf(day),
                          nightLeg: nightLeg,
                          onLodgingChanged: switch (day.destinationId) {
                            final destinationId? when _canAdd => (from, to) => _swapLodging(
                              destinationId,
                              from: from.id,
                              to: (id: to.id, name: to.name),
                            ),
                            _ => null,
                          },
                        ),
                      ),
                    // Chỉ lịch đã lưu trên máy chủ (TASK-088 §1); mục đọc thẳng lịch đã lưu, rỗng thì ẩn.
                    if (_canAdd)
                      SliverToBoxAdapter(
                        child: Consumer(
                          builder: (context, ref, _) => UnscheduledSection(
                            suggestions:
                                ref.watch(savedItineraryProvider(widget.tripId!)).value?.unscheduledSuggestions ??
                                const [],
                            variant: UnscheduledVariant.page,
                            onPick: _addSuggestion,
                            onRemove: _removeSuggestion,
                          ),
                        ),
                      ),
                    if (_onServer) SliverList.list(children: [_suggestions(day)]),
                    // Chừa chỗ cho nút cộng nổi để không che dòng cuối.
                    const SliverToBoxAdapter(child: SizedBox(height: 96)),
                  ],
                ],
              ),
              if (tabBody == null && !_viewOnly)
                Positioned(
                  right: AppSpace.s4,
                  bottom: AppSpace.s4,
                  child: FloatingActionButton(
                    heroTag: null,
                    onPressed: _addActivity,
                    tooltip: l10n.itineraryAddToDay(_day + 1),
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.onPrimary,
                    shape: const CircleBorder(),
                    child: const Icon(AppIcons.plus, size: 28),
                  ),
                ),
            ],
          ),
        ),
        if (!widget.saved)
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              decoration: BoxDecoration(
                color: AppColors.surface,
                boxShadow: AppShadows.sheet,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_viewOnly) ...[
                    Text(
                      L10n.choosePlanToEdit,
                      textAlign: TextAlign.center,
                      style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: AppSpace.s2),
                  ],
                  AppButton(
                    label: L10n.chooseThisPlan,
                    busy: widget.choosing,
                    onPressed: widget.onChoose ?? () => Navigator.of(context).pop('choose'),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  /// Hàng ngày trượt ngang: ba chấm ngay sau chip đang chọn, "Thêm ngày" ở cuối (TASK-052 FR-T052-3).
  Widget _dayRow() {
    Widget chip(int i) {
      final selected = i == _day;
      return ChoiceChip(
        label: Text(_dayName(i)),
        selected: selected,
        showCheckmark: false,
        onSelected: (_) => setState(() => _day = i),
        selectedColor: AppColors.primary,
        backgroundColor: AppColors.surfaceVariant,
        labelStyle: AppTypography.bodySm.copyWith(
          fontWeight: FontWeight.w600,
          color: selected ? AppColors.onPrimary : AppColors.textSecondary,
        ),
        side: BorderSide.none,
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.s3),
      );
    }

    return SizedBox(
      height: 64,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4, vertical: AppSpace.s2),
        children: [
          for (var i = 0; i < _days.length; i++) ...[
            Center(child: chip(i)),
            if (i == _day && !_viewOnly)
              IconButton(
                onPressed: _dayMenu,
                tooltip: context.l10n.itineraryDayOptions(_dayName(i)),
                icon: Icon(Icons.more_vert, color: AppColors.textSecondary),
              )
            else
              const SizedBox(width: AppSpace.s2),
          ],
          if (!_viewOnly)
            Center(
              child: ActionChip(
                avatar: Icon(Icons.add, size: 18, color: AppColors.textSecondary),
                label: const Text(L10n.addDay),
                labelStyle: AppTypography.bodySm.copyWith(fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                onPressed: _addDay,
                backgroundColor: AppColors.surfaceVariant,
                side: BorderSide.none,
                shape: const StadiumBorder(),
              ),
            ),
        ],
      ),
    );
  }

  /// Thành phố của [day]. Không có trong `cityNames` thì chỉ biết `city`, tên điểm đến đầu tiên: đúng cho ngày thêm
  /// trong app và các ngày cùng điểm đến với ngày đầu.
  String _cityOf(PlanDay day) {
    final id = day.destinationId;
    return widget.cityNames[id] ??
        (id == null || id == _days.map((d) => d.destinationId).nonNulls.first
            ? widget.city
            : context.l10n.notDetermined);
  }

  /// Các điểm đến của chuyến theo thứ tự ngày, mỗi nơi một lần.
  List<({String id, String? name})> _destinations() {
    final seen = <String>{};
    return [
      for (final day in _days)
        if (day.destinationId case final id? when seen.add(id))
          (id: id, name: switch (_cityOf(day)) {
            final city when city == context.l10n.notDetermined => null,
            final city => city,
          }),
    ];
  }

  String Function(String?) _addressOf(PlanDay day) =>
      (address) => cardAddress(address, coverCity: widget.city, dayCity: _cityOf(day));

  /// Dòng thời gian của ngày: các nơi, quán trưa, nhận phòng, cà phê và quán tối chen giữa; kèm chặng về chỗ ở, `null` khi
  /// ngày chưa có dòng nào hoặc đang ở đó. Chuyến cục bộ không có quán, chỗ ở (TASK-096 AC-07).
  (List<Widget>, TimelineLeg?) _timeline(PlanDay day) {
    final stops = day.stops;
    final lodging = day.lodging?.shown.firstOrNull;
    final firstNight = _day == 0 || _days[_day - 1].destinationId != day.destinationId;
    final checkIn = widget.serverBacked && lodging != null && firstNight ? checkInSpot(stops) : null;
    _Insert? meal(DiningMeal meal) {
      final choices = [for (final c in day.dining) if (c.meal == meal) c];
      if (!widget.serverBacked || choices.isEmpty) return null;
      final spot = mealSpot(
        stops,
        mealWindows[meal]!,
        firstDay: _day == 0,
        lastDay: _day == _days.length - 1,
        checkIn: meal == DiningMeal.cafe ? checkIn : null,
      );
      return (
        index: spot.index,
        position: choices.shown.first.position,
        row: (leg) => MealRow(
          meal: meal,
          choices: choices,
          addressOf: _addressOf(day),
          time: spot.time,
          leg: leg,
          onChange: _canAdd ? () => _changeMeal(meal) : null,
        ),
      );
    }

    // Đúng thứ tự trong ngày khi cùng một khoảng trống.
    final inserts = [
      ?meal(DiningMeal.lunch),
      if (checkIn != null)
        (
          index: checkIn.index,
          position: lodging!.position,
          row: (TimelineLeg? leg) => CheckInRow(lodging: lodging, time: checkIn.time, leg: leg),
        ),
      ?meal(DiningMeal.cafe),
      ?meal(DiningMeal.dinner),
    ];
    final rows = <Widget>[];
    MapLatLng? previous;
    // Chặng có đầu là quán hoặc chỗ ở: máy chủ không có, ước tính từ toạ độ.
    TimelineLeg? estimate(MapLatLng? to, {StopTravel? mode}) {
      if (rows.isEmpty) return null;
      final from = previous;
      return (meters: from == null || to == null ? null : estimatedRoadMeters(from, to), mode: mode, estimated: true);
    }

    for (var i = 0; i <= stops.length; i++) {
      final here = inserts.where((m) => m.index == i);
      final mode = i < stops.length ? stops[i].legMode : null;
      for (final m in here) {
        rows.add(m.row(estimate(m.position, mode: mode)));
        previous = m.position;
      }
      if (i == stops.length) break;
      final stop = stops[i];
      final onOpenLeg = widget.onOpenLeg;
      final activityId = stop.activityId;
      rows.add(
        _StopRow(
          key: ValueKey('rd63-stop-$i'),
          stop: stop,
          leg: here.isNotEmpty
              ? estimate(stop.position, mode: mode)
              : i == 0
              ? null
              : (meters: stop.legMeters, mode: mode, estimated: false),
          // Quán, chỗ ở chen trước nơi này thì chặng đang ghi là ước tính từ đó, máy chủ không có số cho RD-58.
          onLeg: here.isNotEmpty || i == 0 || onOpenLeg == null || activityId == null
              ? null
              : () => onOpenLeg(activityId),
          address: _addressOf(day)(stop.address),
          warnings: _warnings(stop, stops),
          onTap: _viewOnly && !_onServer ? _openPlace(stop) : () => _editStop(stop),
          onSwap: stop.kind != StopKind.eat
              ? null
              : !widget.serverBacked
              ? () => _swapStop(stop)
              : _canAdd && activityId != null
              ? () => _changeEatery(activityId)
              : null,
        ),
      );
      previous = stop.position;
    }
    return (rows, rows.lastOrNull is CheckInRow ? null : estimate(lodging?.position));
  }

  Widget _emptyDay() => Padding(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
        child: Column(
          children: [
            Icon(Icons.event_available_outlined, size: 48, color: AppColors.textSecondary),
            const SizedBox(height: 8),
            Text(L10n.emptyDay, style: AppTypography.titleMd),
            if (!_viewOnly) ...[
              const SizedBox(height: 12),
              AppButton(
                label: '${L10n.addActivity} ${_day + 1}',
                variant: AppButtonVariant.tonal,
                onPressed: _addActivity,
              ),
            ],
            if (widget.saved && !_viewOnly)
              TextButton(
                onPressed: _days.length < 2 ? null : _removeDay,
                child: const Text(L10n.removeDay),
              ),
          ],
        ),
      );

  /// Dưới hàng ngày của lịch đã lưu: "Tối ưu" mở RD-65 (TASK-123 FR-T123-3), "Nhờ La Cà xếp lại" mở RD-28.
  Widget _dayActions() => Padding(
        padding: const EdgeInsets.fromLTRB(AppSpace.s4, 0, AppSpace.s4, AppSpace.s2),
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          children: [
            if (widget.onOptimize != null)
              AppButton(
                label: L10n.optimize,
                icon: Icons.route,
                variant: AppButtonVariant.tonal,
                onPressed: _optimize,
              ),
            AppButton(
              label: context.l10n.itineraryAskRearrange,
              variant: AppButtonVariant.text,
              onPressed: _openAskLaCa,
            ),
          ],
        ),
      );

  /// Các dải gợi ý của ngày đang xem; lịch vừa đọc lại không còn ngày này thì không có.
  Widget _suggestions(PlanDay day) => Consumer(
        builder: (context, ref, _) {
          final itinerary = ref.watch(savedItineraryProvider(widget.tripId!)).value;
          final index = itinerary?.days.indexWhere((d) => isSameDate(d.date, day.date)) ?? -1;
          if (itinerary == null || index < 0) return const SizedBox.shrink();
          final city = _cityOf(day);
          return DaySuggestionsSection(
            itinerary: itinerary,
            dayIndex: index,
            city: city == context.l10n.notDetermined ? context.l10n.suggestThisPlace : city,
            destinations: _destinations(),
            canAdd: _canAdd,
            addressOf: _addressOf(day),
            onPick: _pickSuggestion,
            onSeeAll: _openAddSheet,
          );
        },
      );

  /// RD-65h: về ngày đầu được áp dụng, snackbar kèm Hoàn tác trong thời gian còn lại của bản hoàn tác.
  Future<void> _optimize() async {
    final applied = await widget.onOptimize!();
    if (!mounted || applied == null) return;
    final index = _days.indexWhere((d) => isSameDate(d.date, applied.firstAppliedDate));
    if (index >= 0) setState(() => _day = index);
    final tripId = widget.tripId!;
    final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
    final l10n = context.l10n;
    final container = ProviderScope.containerOf(context, listen: false);
    final editor = container.read(itineraryEditorProvider(tripId).notifier);
    final token = applied.undoToken;
    final left = token == null ? Duration.zero : editor.remaining(token);
    if (token == null || left == Duration.zero) {
      messenger.showSnackBar(const SnackBar(content: Text(L10n.optimizeApplied)));
      return;
    }
    final bar = messenger.showSnackBar(
      SnackBar(
        content: const Text(L10n.optimizeApplied),
        duration: left,
        persist: false,
        action: SnackBarAction(
          label: L10n.undo,
          onPressed: () async {
            final result = await undoOptimization(container, tripId, token);
            if (mounted) setState(() {});
            if (result case Err(:final failure) when messenger.mounted) {
              // FR-T123-6: báo một câu, không "Tải lại", không "Thử lại"; lịch đã được đọc lại.
              messenger
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(
                    content: Text(switch (failure) {
                      _ when isVersionConflict(failure) => failure.displayMessage ?? L10n.itineraryChangedElsewhere,
                      OfflineFailure() => l10n.stateOfflineMessage,
                      // `422`: câu của trường sai, vắng thì câu ngoài (TASK-123 bảng mã lỗi).
                      ApiFailure(:final fieldErrors, :final displayMessage) =>
                        switch (fieldErrors.firstOrNull?.messageVi.trim()) {
                          final String field when field.isNotEmpty => field,
                          _ => displayMessage ?? l10n.stateErrorMessage,
                        },
                      _ => l10n.stateErrorMessage,
                    }),
                  ),
                );
            }
          },
        ),
      ),
    );
    // `duration` chỉ bắt đầu đếm sau khi snackbar hiện xong: tự đóng đúng lúc bản hoàn tác hết hạn.
    _undoExpiry?.cancel();
    final expiry = _undoExpiry = Timer(left, bar.close);
    bar.closed.then((reason) {
      expiry.cancel();
      if (reason != SnackBarClosedReason.action) editor.discard(token);
    });
  }

  /// Thêm hoạt động từ gợi ý (dùng cho màn kết quả AI).
  void addSuggestion(String name) {
    if (_blockedEdit()) return;
    setState(() {
      final last = _current.stops.isEmpty ? null : _current.stops.last;
      _current.stops.add(Stop(
        id: DateTime.now().microsecondsSinceEpoch,
        name: name,
        time: last == null ? 540 : (last.time + last.length + _legMinutes).clamp(0, 1320),
        length: 60,
        kind: StopKind.spot,
        address: 'Trung tâm, Việt Nam',
      ));
    });
  }
}

/// Ảnh bìa ghim (TASK-052 FR-T052-1, 2): thanh trên đè ảnh; cuộn qua ảnh thì ảnh mờ đi dưới thanh và có tên chuyến;
/// bốn tab viên thuốc ở đáy và ở lại dưới thanh trên khi cuộn.
class _CoverHeader extends SliverPersistentHeaderDelegate {
  _CoverHeader({
    required this.topInset,
    required this.title,
    required this.city,
    required this.planName,
    required this.cover,
    required this.loaded,
    required this.range,
    required this.people,
    required this.activities,
    required this.onBack,
    required this.onMap,
    this.onAskLaCa,
    this.onTripMenu,
    this.onCostEstimate,
    required this.tab,
    this.onTab,
  });

  final double topInset;
  final String title;
  final String city;
  final String planName;
  final String cover;

  /// Ảnh máy chủ của [city], vẽ thay [cover] và có nút ⓘ ghi công; `null` khi chưa có.
  final LoadedDestinationPhoto? loaded;
  final String range;
  final int people;
  final int activities;
  final VoidCallback onBack;
  final VoidCallback onMap;
  final VoidCallback? onAskLaCa;
  final ValueChanged<BuildContext>? onTripMenu;
  final VoidCallback? onCostEstimate;
  final String tab;
  final ValueChanged<String>? onTab;

  static const _bar = 56.0;
  /// Thanh tab cao 56 trong khung 64: mỗi ô tab còn 48dp sau lề trong 4 (rule 04).
  static const _tabs = 64.0;

  double get _tabsHeight => onTab == null ? 0 : _tabs;

  /// Chiều cao lúc chưa cuộn.
  static double fullHeight(double topInset, {required bool tabs}) => topInset + 200 + (tabs ? _tabs : 0);

  @override
  double get maxExtent => fullHeight(topInset, tabs: onTab != null);

  @override
  double get minExtent => topInset + _bar + _tabsHeight;

  @override
  bool shouldRebuild(_CoverHeader old) => true;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    final span = maxExtent - minExtent;
    final t = span <= 0 ? 1.0 : (shrinkOffset / span).clamp(0.0, 1.0);
    final collapsed = t >= 0.98;
    final ink = AppOverlay.photoWhite;
    final circle = AppOverlay.photoInk.withValues(alpha: 0.35);
    final onTab = this.onTab;

    ButtonStyle round(Color background) => IconButton.styleFrom(
          backgroundColor: background,
          minimumSize: const Size.square(AppSize.touchMin),
        );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      // Giờ, pin của máy nằm trên ảnh tối.
      value: const SystemUiOverlayStyle(
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: ClipRect(
      child: Stack(
        fit: StackFit.expand,
        children: [
          ImageFiltered(
            key: const ValueKey('rd63-cover-photo'),
            enabled: t > 0,
            imageFilter: ImageFilter.blur(sigmaX: 12 * t, sigmaY: 12 * t, tileMode: TileMode.mirror),
            child: PlaceImage(name: cover, image: loaded?.provider, width: double.infinity, height: maxExtent),
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: AppOverlay.photoScrim,
              ),
            ),
          ),
          // Thanh trên nằm ở phần sáng của lớp tối: thu gọn thì tối thêm để chữ trắng đọc được trên mọi ảnh.
          ColoredBox(color: AppOverlay.photoInk.withValues(alpha: 0.45 * t)),
          // Tên điểm đến, dòng phụ và nút bản đồ: mờ dần khi cuộn, nằm ngay trên thanh tab.
          Positioned(
            left: AppSpace.s4,
            right: AppSpace.s4,
            bottom: _tabsHeight + AppSpace.s2,
            child: IgnorePointer(
              ignoring: t > 0.5,
              child: Opacity(
                opacity: (1 - t * 2).clamp(0.0, 1.0),
                child: Row(
                  key: const ValueKey('rd63-cover-info'),
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text.rich(
                            TextSpan(
                              text: city,
                              children: [
                                if (planName.isNotEmpty)
                                  TextSpan(
                                    text: '  $planName',
                                    style: AppTypography.bodySm.copyWith(fontWeight: FontWeight.w600),
                                  ),
                              ],
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.titleXl.copyWith(color: AppOverlay.photoWhite),
                          ),
                          const SizedBox(height: AppSpace.s1),
                          Wrap(
                            spacing: AppSpace.s2,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              _meta(Icons.calendar_today_outlined, range),
                              _meta(Icons.group_outlined, '$people'),
                              Text(
                                '· $activities ${L10n.activities}',
                                style: AppTypography.captionSm.copyWith(color: AppOverlay.photoWhite),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpace.s2),
                    IconButton(
                      onPressed: onMap,
                      tooltip: context.l10n.itineraryMapRoute,
                      style: round(AppOverlay.photoWhite),
                      icon: Icon(Icons.route, color: AppColors.primary),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Thanh trên.
          Positioned(
            left: AppSpace.s2,
            right: AppSpace.s2,
            top: topInset,
            height: _bar,
            child: Row(
              children: [
                IconButton(
                  onPressed: onBack,
                  tooltip: L10n.back,
                  style: round(circle),
                  icon: Icon(Icons.arrow_back, color: ink),
                ),
                const SizedBox(width: AppSpace.s2),
                Expanded(
                  child: collapsed
                      ? Text(
                          key: const ValueKey('rd63-bar-title'),
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: AppTypography.titleMd.copyWith(color: ink),
                        )
                      : const SizedBox.shrink(),
                ),
                if (onAskLaCa case final ask?)
                  IconButton(
                    onPressed: ask,
                    tooltip: context.l10n.itineraryAskLaCa,
                    padding: EdgeInsets.zero,
                    icon: ClipOval(
                      child: Image.asset('assets/mascot/la_ca_hi.png', width: 40, height: 40, fit: BoxFit.cover),
                    ),
                  ),
                if (onCostEstimate case final estimate?)
                  IconButton(
                    onPressed: estimate,
                    tooltip: context.l10n.itineraryMenuEstimate,
                    style: round(circle),
                    icon: Icon(Icons.receipt_long_outlined, color: ink),
                  ),
                if (onTripMenu case final menu?)
                  Builder(
                    builder: (anchor) => IconButton(
                      onPressed: () => menu(anchor),
                      tooltip: context.l10n.itineraryTripOptions,
                      style: round(circle),
                      icon: Icon(Icons.more_vert, color: ink),
                    ),
                  ),
              ],
            ),
          ),
          if (onTab != null)
            Positioned(
              left: AppSpace.s3,
              right: AppSpace.s3,
              bottom: AppSpace.s1,
              height: _tabs - AppSpace.s2,
              child: _PillTabs(selected: tab, onTab: onTab),
            ),
          // Ghi công ảnh, ngay dưới thanh trên. Mất hẳn từ một phần tư quãng cuộn (36dp): từ 40dp nút bản đồ đi lên
          // chạm vùng này. Đứng cuối danh sách để lúc hiện, lúc mất không dựng lại thanh tab.
          if (loaded case final loaded? when t < 0.25)
            Positioned(
              right: AppSpace.s2,
              top: topInset + _bar,
              child: Opacity(
                opacity: 1 - t * 4,
                child: PhotoInfoButton(photo: loaded.photo, placeName: city),
              ),
            ),
        ],
      ),
    ),
    );
  }

  Widget _meta(IconData icon, String text) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppOverlay.photoWhite),
          const SizedBox(width: AppSpace.s1),
          // Cỡ chữ 130% trên màn 360dp: chữ xuống dòng thay vì tràn (MASTER §9).
          Flexible(child: Text(text, style: AppTypography.captionSm.copyWith(color: AppOverlay.photoWhite))),
        ],
      );
}

/// Bốn tab viên thuốc của lịch đã lưu.
class _PillTabs extends StatelessWidget {
  const _PillTabs({required this.selected, required this.onTab});

  final String selected;
  final ValueChanged<String> onTab;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppOverlay.photoInk.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(AppMetrics.pill),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.s1),
        child: Row(
          children: [
            for (final (key, label) in [
              ('itinerary', L10n.tabsItinerary),
              ('spend', L10n.tabsSpend),
              ('memory', L10n.tabsMemory),
              ('notes', L10n.tabsNotes),
            ])
              Expanded(
                child: Semantics(
                  container: true,
                  button: true,
                  selected: key == selected,
                  child: Material(
                    color: key == selected ? AppColors.primary : AppOverlay.transparent,
                    shape: const StadiumBorder(),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: key == selected ? null : () => onTab(key),
                      child: Center(
                        child: Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.bodySm.copyWith(
                            fontWeight: FontWeight.w700,
                            color: key == selected ? AppColors.onPrimary : AppOverlay.photoWhite,
                          ),
                        ),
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

/// Một dòng hoạt động theo artboard (TASK-052 FR-T052-5): cột trái chặng tới nơi này rồi giờ; thẻ trắng bên phải.
class _StopRow extends StatelessWidget {
  const _StopRow({
    super.key,
    required this.stop,
    required this.leg,
    required this.address,
    required this.warnings,
    required this.onTap,
    this.onLeg,
    this.onSwap,
  });

  final Stop stop;

  /// `null` là nơi đầu ngày: không có chặng, chỉ có giờ (§6 luật 2).
  final TimelineLeg? leg;
  final String address;
  final List<String> warnings;
  final VoidCallback? onTap;
  final VoidCallback? onLeg;
  final VoidCallback? onSwap;

  @override
  Widget build(BuildContext context) => TimelineRow(
        leg: leg,
        onLeg: onLeg,
        label: clock(stop.time),
        child: TimelineCard(
          icon: switch (stop.kind) {
            StopKind.eat => AppIcons.forkKnife,
            StopKind.bed => AppIcons.bed,
            StopKind.spot || StopKind.move => AppIcons.mapPin,
          },
          name: stop.name,
          pinned: stop.pinned,
          address: address,
          price: switch (stop.entryFee) {
            // Nơi tham quan miễn phí hoặc chưa rõ giá không có nhãn; quán, chỗ ở ghi rõ như quán gợi ý (AC-8).
            null || 0 when stop.kind == StopKind.spot || stop.kind == StopKind.move => null,
            null => context.l10n.stayPriceUnknown,
            0 => context.l10n.stayPriceFree,
            final fee when stop.kind == StopKind.bed => context.l10n.stayPricePerRoomNight(money(fee)),
            final fee => context.l10n.stayPricePerPerson(money(fee)),
          },
          warnings: warnings,
          onTap: onTap,
          trailing: onSwap == null
              ? null
              : IconButton(
                  onPressed: onSwap,
                  tooltip: L10n.swapEatery,
                  icon: Icon(Icons.swap_horiz, size: 20, color: AppColors.textSecondary),
                ),
        ),
      );
}

class _EditStopSheet extends StatefulWidget {
  const _EditStopSheet({
    required this.stop,
    required this.dayName,
    required this.canUp,
    required this.canDown,
    required this.onChanged,
    required this.onPin,
    required this.onMove,
    required this.onDelete,
    required this.onOpenHours,
    required this.warnings,
  });

  final Stop stop;
  final String dayName;
  final bool canUp;
  final bool canDown;
  final VoidCallback onChanged;
  final VoidCallback onPin;
  final ValueChanged<int> onMove;
  final VoidCallback onDelete;
  final VoidCallback onOpenHours;
  final List<String> Function() warnings;

  @override
  State<_EditStopSheet> createState() => _EditStopSheetState();
}

class _EditStopSheetState extends State<_EditStopSheet> {
  @override
  Widget build(BuildContext context) {
    final s = widget.stop;
    final warn = widget.warnings();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(s.name, style: AppTypography.titleMd, maxLines: 1, overflow: TextOverflow.ellipsis)),
              IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close), tooltip: 'Đóng, không đổi'),
            ],
          ),
          _stepper('Ngày', widget.dayName, canMinus: false, canPlus: false, onMinus: () {}, onPlus: () {}),
          _stepper(
            L10n.startTime,
            clock(s.time),
            canMinus: s.time > 0,
            canPlus: s.time + s.length < 1425,
            onMinus: () => setState(() {
              s.time = (s.time - 15).clamp(0, 1425);
              s.mine = true;
              widget.onChanged();
            }),
            onPlus: () => setState(() {
              s.time = (s.time + 15).clamp(0, 1425);
              s.mine = true;
              widget.onChanged();
            }),
          ),
          _stepper(
            L10n.stayFor,
            long(s.length),
            canMinus: s.length > 15,
            canPlus: s.time + s.length < 1425,
            onMinus: () => setState(() {
              s.length = (s.length - 15).clamp(15, 1425);
              s.mine = true;
              widget.onChanged();
            }),
            onPlus: () => setState(() {
              s.length = (s.length + 15).clamp(15, 1425);
              s.mine = true;
              widget.onChanged();
            }),
          ),
          if (warn.isNotEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: AppColors.warningContainer, borderRadius: BorderRadius.circular(AppRadius.md)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final w in warn)
                    Text(w, style: AppTypography.captionSm.copyWith(color: AppColors.onWarningContainer, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          const SizedBox(height: 8),
          Row(
            children: [
              _tool(icon: Icons.push_pin, label: s.pinned ? L10n.unpin : L10n.pin, on: s.pinned, onTap: widget.onPin),
              _tool(icon: Icons.keyboard_arrow_up, label: L10n.up, on: null, enabled: widget.canUp, onTap: () => widget.onMove(-1)),
              _tool(icon: Icons.keyboard_arrow_down, label: L10n.down, on: null, enabled: widget.canDown, onTap: () => widget.onMove(1)),
              _tool(icon: Icons.delete_outline, label: L10n.delete, on: null, onTap: widget.onDelete),
            ],
          ),
          const SizedBox(height: 12),
          AppButton(
            label: L10n.done,
            block: true,
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  Widget _stepper(
    String label,
    String value, {
    required bool canMinus,
    required bool canPlus,
    required VoidCallback onMinus,
    required VoidCallback onPlus,
  }) {
    return SizedBox(
      height: 56,
      child: Row(
        children: [
          Expanded(child: Text(label)),
          IconButton.filledTonal(
            onPressed: canMinus ? onMinus : null,
            tooltip: 'Giảm $label',
            icon: const Icon(Icons.remove),
          ),
          SizedBox(
            width: 72,
            child: Text(value, textAlign: TextAlign.center, style: AppTypography.body.copyWith(fontWeight: FontWeight.w700)),
          ),
          IconButton.filledTonal(
            onPressed: canPlus ? onPlus : null,
            tooltip: 'Tăng $label',
            icon: const Icon(Icons.add),
          ),
        ],
      ),
    );
  }

  Widget _tool({required IconData icon, required String label, required bool? on, required VoidCallback onTap, bool enabled = true}) {
    final active = on == true;
    return Expanded(
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            children: [
              Icon(
                icon,
                size: 22,
                color: !enabled ? AppColors.textMuted : active ? AppColors.primary : AppColors.textSecondary,
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: AppTypography.captionSm.copyWith(
                  color: !enabled ? AppColors.textMuted : active ? AppColors.primary : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
