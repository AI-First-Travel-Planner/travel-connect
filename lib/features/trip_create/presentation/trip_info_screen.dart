import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app_state.dart';
import '../../../core/data/destination_catalog.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/models/models.dart';
import '../../../core/models/travel_profile.dart';
import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_icons.dart';
import '../../../core/design_system/tokens/app_overlay.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/utils/format.dart';
import '../../../core/shared/destinations/presentation/destination_photo_loader.dart';
import '../../../core/shared/destinations/state/destination_catalog_provider.dart';
import '../../../core/shared/destinations/state/destination_photos_provider.dart';
import '../../../core/shared/photos/photo_info_sheet.dart';
import '../../../core/widgets/app_mascot.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/async_state_view.dart';
import '../../../core/widgets/place_image.dart';
import '../../itinerary/presentation/itinerary_screen.dart';
import '../../itinerary_options/presentation/planning_screen.dart';
// Mở RD-11 sau khi lưu (§11 A2). `trips` đã import `trip_create` từ bản giao diện cũ; gỡ phụ thuộc chéo là việc
// router chung, ngoài chain này (§11 Q3).
import '../../trips/presentation/trips_screen.dart';
import '../domain/destination_order.dart';
import '../domain/trip_detail.dart';
import '../domain/trip_draft_mapper.dart';
import '../domain/trip_patch_builder.dart';
import '../state/destination_order_controller.dart';
import '../state/trip_edit_controller.dart';
import '../state/trip_submit_controller.dart';
import 'trip_date_sheet.dart';
import 'trip_people_sheet.dart';
import 'trip_sheet_frame.dart';
import 'trip_time_sheet.dart';
import 'widgets/la_ca_prefilled_hint.dart';

/// Thời gian di chuyển (tổng hoặc một chặng) để hiện: bội 15 phút gần nhất, số lớn hơn 0 thì ít nhất 15 phút.
/// `null` là chưa biết, không hiện 0 (BR-01).
String travelTimeText(int? minutes) {
  if (minutes == null) return L10n.notDetermined;
  if (minutes <= 0) return L10n.zeroMinutes;
  return long(max(15, (minutes / 15).round() * 15));
}

/// Thông tin chuyến (RD-31): điểm đến theo thứ tự, ngày đi và về, ngân sách;
/// phần không bắt buộc để riêng. Dùng cho cả chuyến mới và chuyến đã có.
class TripInfoScreen extends StatefulWidget {
  const TripInfoScreen({super.key, this.existingTrip, this.initialDraft, this.fromLaCa = false}) : tripId = null;

  /// Sửa chuyến trên máy chủ (TASK-026): đọc theo [tripId], "Lưu thay đổi" gửi `PATCH`.
  const TripInfoScreen.server({super.key, required String this.tripId})
    : existingTrip = null,
      initialDraft = null,
      fromLaCa = false;

  final String? tripId;

  /// Sửa chuyến đã có trong phiên (chỉ trong bộ nhớ): nạp lại thông tin cũ vào nháp.
  final Trip? existingTrip;

  /// Nháp mở sẵn cho chuyến mới, vd nơi nhận ra từ câu kể ở RD-01 (chưa có `id` của danh mục).
  final TripDraft? initialDraft;

  /// [initialDraft] do La Cà gom qua chat: hiện La Cà nhắc xem lại (TASK-210).
  final bool fromLaCa;

  @override
  State<TripInfoScreen> createState() => _TripInfoScreenState();
}

/// Dòng của RD-31 nhận lỗi theo trường từ `422` (TASK-025 §6).
enum _Field { destinations, dates, budget, people, times, interests, transport }

/// Nút của chuyến mới vừa chạm, để biết hiện vòng chờ ở đâu và mở màn nào khi tạo xong.
enum _Action { plan, save }

class _TripInfoScreenState extends State<TripInfoScreen> {
  late TripDraft _draft = _fromTrip();
  late TripDraft _was = _fromTrip();

  // Sửa chuyến trên máy chủ (TASK-026).
  ProviderContainer? _container;
  ProviderSubscription<AsyncValue<TripDetail>>? _detail;
  AsyncValue<TripDetail> _load = const AsyncLoading();
  TripDetail? _loaded;
  bool _saving = false;

  /// Patch đã được đồng ý "Lưu và bỏ phương án": "Thử lại" gửi đúng patch đó thì không hỏi lần nữa.
  TripPatch? _confirmed;

  /// Đã tạo lượt AI từ màn này: quay lại từ màn so sánh thì chuyến đang có phương án, dù bản đã tải chưa ghi.
  bool _planStarted = false;

  /// Đã bấm "Bỏ qua" ở tấm hỏi số người: không hỏi nữa tới khi rời màn (FR-T100-5).
  bool _peopleSkipped = false;
  bool _askingPeople = false;
  bool _closed = false;

  // Gửi chuyến mới (TASK-025). Container lấy lúc chạm nút, không lúc dựng màn: màn vẫn dựng được ở nơi chưa có
  // ProviderScope (test hồ sơ cũ), và controller autoDispose sống đúng bằng màn nhờ subscription này.
  ProviderSubscription<TripSubmitState>? _submission;
  bool _submitting = false;
  _Action? _action;
  final Map<_Field, String> _errors = {};
  List<String>? _unsupported;

  /// Lỗi `422` không khớp dòng nào: banner trên hộp bắt buộc (§4).
  String? _fieldBanner;

  /// Mất mạng, quá giờ, lỗi máy chủ: banner trên chân màn, có "Thử lại".
  String? _banner;
  bool _canRetry = false;

  TripDraft _fromTrip() {
    final trip = widget.existingTrip;
    if (trip == null) return widget.initialDraft?.copy() ?? TripDraft();
    return TripDraft(
      destinations: trip.destinations,
      start: trip.start,
      end: trip.end,
      budget: trip.budget,
      people: trip.people,
    );
  }

  static const _like = ['Ẩm thực', 'Thiên nhiên', 'Biển', 'Văn hoá – lịch sử', 'Mua sắm', 'Vui chơi giải trí', 'Chụp ảnh', 'Nghỉ dưỡng'];

  bool get _isServer => widget.tripId != null;
  bool get _isNew => widget.existingTrip == null && !_isServer;
  bool get _busy => _submitting || _saving;

  /// Merge patch so với bản đã tải; `null` khi chưa đổi gì hoặc chưa tải xong.
  TripPatch? get _patch => _loaded == null ? null : tripPatchFrom(_loaded!, _draft);

  /// Có thay đổi chưa lưu: quay lại thì hỏi (FR-T026-6).
  bool get _dirty => _isServer ? _patch != null : _changed;

  bool get _hasOptions => _loaded?.planning != null || _planStarted;

  /// Chuyến mới chưa chọn riêng thì gợi ý lấy từ hồ sơ du lịch (RD-73).
  String _fromProfile(String kind) {
    final p = AppScope.read(context).profile;
    final String text;
    if (kind == 'like') {
      final names = p.likes.map((i) => _like[i]).toList();
      text = names.isEmpty ? '' : names.take(2).join(', ') + (names.length > 2 ? ' và ${names.length - 2} mục khác' : '');
    } else {
      final names = TravelOptions.moveNames(p.far, p.near);
      text = names.isEmpty ? '' : names.take(2).join(', ') + (names.length > 2 ? ' và ${names.length - 2} mục khác' : '');
    }
    return text.isEmpty ? L10n.notChosen : L10n.fromProfile(text);
  }

  bool get _ok {
    final n = _draft.dayCount;
    final tooMany = _draft.hasDates && _draft.destinations.length > n;
    if (hasReversedTimes(_draft)) return false;
    // Chuyến mới phải chọn ngày đi và về, không đoán từ `hintDays` (AC-AI-17.2, 17.5).
    if (_isNew) {
      return _draft.destinations.isNotEmpty && _draft.hasDates && _draft.budget != null && !tooMany && !_submitting;
    }
    if (_isServer) {
      return _loaded != null && !_saving && _draft.destinations.isNotEmpty && !tooMany;
    }
    return _draft.destinations.isNotEmpty &&
        (n > 0) &&
        !tooMany &&
        (_draft.budget != null || widget.existingTrip != null);
  }

  /// Đã đổi gì so với lúc mở: nút Lưu của chuyến đã có chỉ bật khi có thay đổi
  /// (như `dirty31` của prototype).
  bool get _changed {
    final a = _draft, b = _was;
    return a.start != b.start ||
        a.end != b.end ||
        a.budget != b.budget ||
        a.people != b.people ||
        a.goTime != b.goTime ||
        a.backTime != b.backTime ||
        _sameSet(a.likes, b.likes) == false ||
        _sameSet(a.far, b.far) == false ||
        _sameSet(a.near, b.near) == false ||
        a.destinations.map((d) => d.name).join('|') != b.destinations.map((d) => d.name).join('|');
  }

  static bool _sameSet(Set<int> a, Set<int> b) => a.length == b.length && a.containsAll(b);

  Future<void> _openWhere() async {
    final container = ProviderScope.containerOf(context, listen: false);
    dropFailedCatalog(container);
    dropFailedDestinationPhotos(container);
    final picked = await Navigator.of(context).push<List<Destination>>(
      MaterialPageRoute(builder: (_) => WhereScreen(initial: _draft.destinations)),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _draft.destinations
        ..clear()
        ..addAll(picked);
      // Nhóm giữa các thành phố chỉ có nghĩa khi từ 2 nơi (FR-T025-6).
      if (_draft.destinations.length < 2) _draft.far.clear();
      _errors.remove(_Field.destinations);
      _unsupported = null;
    });
  }

  Future<void> _openOrder() async {
    dropFailedDestinationPhotos(ProviderScope.containerOf(context, listen: false));
    final ordered = await Navigator.of(context).push<List<Destination>>(
      MaterialPageRoute(
        builder: (_) => DestinationOrderScreen(
          initial: _draft.destinations,
          intercityTransport: orderTransport(_draft.far),
        ),
      ),
    );
    if (ordered == null || !mounted) return;
    setState(() {
      _draft.destinations
        ..clear()
        ..addAll(ordered);
      _errors.remove(_Field.destinations);
    });
  }

  Future<void> _openDates() async {
    final range = await showTripDateSheet(
      context,
      initial: _draft.hasDates ? DateTimeRange(start: _draft.start!, end: _draft.end!) : null,
      today: DateTime.now(),
    );
    if (range == null || !mounted) return;
    setState(() {
      _draft.start = range.start;
      _draft.end = range.end;
      _errors.remove(_Field.dates);
    });
  }

  Future<void> _openBudget() async {
    final value = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => _BudgetSheet(initial: _draft.budget),
    );
    if (value == null || !mounted) return;
    setState(() {
      _draft.budget = value;
      _errors.remove(_Field.budget);
    });
  }

  Future<void> _openPeople() async {
    final answer = await showTripPeopleSheet(context, initial: _draft.people);
    if (answer == null || !mounted) return;
    _setPeople(answer.count);
  }

  void _setPeople(int? count) => setState(() {
    _draft.people = count;
    _errors.remove(_Field.people);
  });

  Future<void> _openTimes() async {
    final times = await showTripTimeSheet(
      context,
      go: _draft.goTime,
      back: _draft.backTime,
      sameDay: isSameDayTrip(_draft),
    );
    if (times == null || !mounted) return;
    setState(() {
      _draft.goTime = times.go;
      _draft.backTime = times.back;
      _errors.remove(_Field.times);
    });
  }

  Future<void> _openChips({required String title, required List<String> values, required Set<int> set, void Function(Set<int> picked)? onDone}) async {
    final result = await showModalBottomSheet<Set<int>>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (ctx) {
        final local = Set<int>.of(set);
        return StatefulBuilder(
          builder: (ctx, setSheet) => TripSheetFrame(
            title: title,
            onDone: () => Navigator.pop(ctx, local),
            child: Wrap(
              spacing: AppSpace.s2,
              runSpacing: AppSpace.s2,
              children: [
                for (var i = 0; i < values.length; i++)
                  AppChip(
                    label: values[i],
                    selected: local.contains(i),
                    onPressed: () => setSheet(() => local.contains(i) ? local.remove(i) : local.add(i)),
                  ),
              ],
            ),
          ),
        );
      },
    );
    if (result == null || !mounted) return;
    setState(() {
      if (onDone != null) {
        onDone(result);
      } else {
        set
          ..clear()
          ..addAll(result);
      }
    });
  }

  Future<void> _openMove() async {
    final d = _draft;
    final picked = await showModalBottomSheet<(Set<int>, Set<int>)>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (ctx) {
        final far = Set<int>.of(d.far);
        final near = Set<int>.of(d.near);
        return StatefulBuilder(
          builder: (ctx, setSheet) => TripSheetFrame(
            title: L10n.transport,
            onDone: () => Navigator.pop(ctx, (Set.of(far), Set.of(near))),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Mỗi nhóm một giá trị như contract; nhóm giữa các thành phố chỉ khi từ 2 nơi (FR-T025-6).
                if (d.destinations.length > 1)
                  _MoveGroup(
                    title: TravelOptions.moveFarTitle,
                    values: TravelOptions.moveFar,
                    picked: far,
                    onToggle: (i) => setSheet(() => _pickOne(far, i)),
                  ),
                _MoveGroup(
                  title: TravelOptions.moveNearTitle,
                  values: TravelOptions.moveNear,
                  picked: near,
                  onToggle: (i) => setSheet(() => _pickOne(near, i)),
                ),
              ],
            ),
          ),
        );
      },
    );
    if (picked == null || !mounted) return;
    setState(() {
      _draft.far
        ..clear()
        ..addAll(picked.$1);
      _draft.near
        ..clear()
        ..addAll(picked.$2);
      _errors.remove(_Field.transport);
    });
  }

  /// Chọn một trong nhóm: chạm mục khác thì thay, chạm lại mục đang chọn thì bỏ.
  static void _pickOne(Set<int> group, int i) {
    if (group.contains(i)) {
      group.remove(i);
    } else {
      group
        ..clear()
        ..add(i);
    }
  }

  Future<void> _startPlanning() async {
    // Nút lưu chạm cùng lúc đã gửi rồi: không mở tấm hỏi trên một lần gửi đang chạy.
    if (_busy) return;
    final existing = widget.existingTrip;
    if (existing != null) {
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => ItineraryScreen(trip: existing)));
      return;
    }
    // Chặn trước khi hỏi số người và trước khi gửi, để không có chuyến "mồ côi" chưa lên lịch (AC-AI-16.5, 17.7).
    if (AppScope.read(context).isPlanning) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(L10n.planningOtherTrip)));
      return;
    }
    if (_draft.people == null && !_peopleSkipped && !await _askPeople()) return;
    if (_isServer) {
      await _submitEdit(_Action.plan);
    } else {
      _submit(_Action.plan);
    }
  }

  /// Hỏi số người trước khi lên lịch (RD-31m). `false` khi tấm đóng mà không chọn nút nào, hoặc đang hỏi rồi.
  Future<bool> _askPeople() async {
    if (_askingPeople) return false;
    _askingPeople = true;
    final answer = await showTripPeopleSheet(context, ask: true);
    _askingPeople = false;
    if (answer == null || !mounted) return false;
    if (answer.count == null) {
      _peopleSkipped = true;
    } else {
      _setPeople(answer.count);
    }
    return true;
  }

  void _saveOnly() {
    if (_isServer) {
      unawaited(_submitEdit(_Action.save));
      return;
    }
    final existing = widget.existingTrip;
    if (existing != null) {
      // Chuyến chỉ có trong phiên (mở từ Lịch trình cục bộ, Trang chủ): sửa trong bộ nhớ.
      AppScope.read(context).updateTrip(existing, _draft.copy());
      Navigator.of(context).pop();
      return;
    }
    _submit(_Action.save);
  }

  /// Gửi `POST /trip/trips` cho chuyến mới; "Thử lại" gọi lại với cùng nút, controller tự giữ key khi form không đổi.
  void _submit(_Action action) {
    final container = ProviderScope.containerOf(context, listen: false);
    _submission ??= container.listen<TripSubmitState>(tripSubmitControllerProvider, (_, next) => _onSubmit(next));
    setState(() {
      _action = action;
      _banner = null;
      _fieldBanner = null;
      _canRetry = false;
      _unsupported = null;
      // Lỗi theo dòng là của lần gửi trước: lần này máy chủ báo lại nếu còn sai.
      _errors.clear();
    });
    dropFailedCatalog(container);
    container.read(tripSubmitControllerProvider.notifier).submit(_draft.copy());
  }

  void _onSubmit(TripSubmitState next) {
    if (!mounted) return;
    switch (next) {
      case TripSubmitIdle():
        setState(() => _submitting = false);
      case TripSubmitting():
        setState(() => _submitting = true);
      case TripSubmitUnsupported(:final names):
        setState(() {
          _submitting = false;
          _unsupported = names;
        });
      case TripSubmitFailed(:final failure):
        setState(() {
          _submitting = false;
          _showFailure(failure);
        });
      case TripSubmitCreated(:final trip):
        setState(() {
          _submitting = false;
          // Đã lên máy chủ: quay lại màn này thì không còn gì để mất.
          _was = _draft.copy();
        });
        if (_action == _Action.plan) {
          // RD-61 thay đúng RD-31, không phải route đang trên cùng: tấm hay màn mở từ đây đóng trước. Còn sót RD-31
          // thì quay lại gửi được chuyến thứ hai.
          final route = ModalRoute.of(context);
          // Màn đang đóng thì thôi: `popUntil` tới route không còn trong ngăn sẽ đóng hết các màn.
          if (route == null || !route.isActive) return;
          Navigator.of(context)
            ..popUntil((r) => r == route)
            ..pushReplacement(MaterialPageRoute(
              builder: (_) => PlanningScreen(draft: _draft.copy(), serverTripId: trip.id),
            ));
        } else {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(L10n.tripSaved)));
          // RD-11 mở mới nên đọc lại GET /trip/trips, có chuyến vừa tạo (§11 A2).
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const TripsScreen()),
            (route) => route.isFirst,
          );
        }
    }
  }

  /// Bảng §7: `422` hiện dưới đúng dòng; mất mạng, quá giờ và lỗi khác hiện banner có "Thử lại". Dữ liệu giữ nguyên.
  void _showFailure(Failure failure) {
    final l10n = context.l10n;
    if (failure is ApiFailure && failure.code == 'TRIP_VALIDATION_FAILED' && failure.fieldErrors.isNotEmpty) {
      final rest = <String>[];
      for (final e in failure.fieldErrors) {
        final field = _fieldOf(e.field);
        if (field == null) {
          rest.add(e.messageVi);
        } else {
          _errors[field] = _errors[field] == null ? e.messageVi : '${_errors[field]}\n${e.messageVi}';
        }
      }
      _fieldBanner = rest.isEmpty ? null : rest.join('\n');
      _canRetry = false;
      return;
    }
    final offline = failure is OfflineFailure || failure is NetworkFailure;
    _banner = offline ? l10n.stateOfflineMessage : l10n.stateErrorMessage;
    _canRetry = true;
  }

  /// "Thử lại" đi đúng đường của nút đã chạm: qua điều kiện bật nút (AC-1) và kiểm lượt AI đang chạy (AC-4).
  void _retry() => _action == _Action.plan ? unawaited(_startPlanning()) : _saveOnly();

  /// `field` của `fieldErrors` (vd `destinationIds[1]`) → dòng; không khớp dòng nào thì `null` (gộp vào banner).
  static _Field? _fieldOf(String field) => switch (field.split(RegExp(r'[\[.]')).first) {
    'destinationIds' => _Field.destinations,
    'startDate' || 'endDate' => _Field.dates,
    'budgetVnd' => _Field.budget,
    'travelerCount' => _Field.people,
    'departureTime' || 'returnTime' => _Field.times,
    'interests' => _Field.interests,
    'preferredTransport' || 'intercityTransport' => _Field.transport,
    _ => null,
  };

  @override
  void initState() {
    super.initState();
    // Màn nằm dưới (RD-63) có thể đang giữ lượt đọc ảnh lỗi: mở màn này thì đọc lại một lần (TASK-180 FR-T180-2).
    // Chuyến mới chưa có nơi nào thì chưa hiện ảnh; `_openWhere` lo phần đó.
    if (_isServer || _draft.destinations.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) dropFailedDestinationPhotos(ProviderScope.containerOf(context, listen: false));
      });
    }
    final tripId = widget.tripId;
    if (tripId == null) return;
    _container = ProviderScope.containerOf(context, listen: false);
    _detail = _container!.listen(tripEditControllerProvider(tripId), (_, next) => _onDetail(next), fireImmediately: true);
  }

  void _onDetail(AsyncValue<TripDetail> next) {
    if (!mounted) return;
    setState(() {
      _load = next;
      if (!next.isLoading && !next.hasError && next.hasValue) _adopt(next.requireValue);
    });
    if (!next.isLoading && _isGone(next.error)) _closeNotFound();
  }

  /// Nhận bản mới từ máy chủ (lần tải đầu, "Tải lại", sau khi lưu): nháp dựng lại từ đó.
  void _adopt(TripDetail trip) {
    if (identical(trip, _loaded)) return;
    _loaded = trip;
    _draft = draftFromTrip(trip);
    _confirmed = null;
    _errors.clear();
    _banner = null;
    _fieldBanner = null;
    _canRetry = false;
  }

  static bool _isGone(Object? error) => error is ApiFailure && error.code == 'TRIP_NOT_FOUND';

  void _closeNotFound() {
    if (_closed || !mounted) return;
    _closed = true;
    final route = ModalRoute.of(context);
    // Người dùng đã rời màn (đang chạy hiệu ứng đóng): pop nữa là đóng nhầm màn bên dưới.
    if (route == null || !route.isActive) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.tripNotFound)));
    final navigator = Navigator.of(context);
    // Hộp hay tấm trượt đang mở trên màn này đóng cùng, không thì `pop` chỉ đóng hộp và để lại màn trống.
    navigator.popUntil((r) => r == route || r is! PopupRoute);
    route.isCurrent ? navigator.pop() : navigator.removeRoute(route);
  }

  /// "Lưu thay đổi" và "Lên lịch với AI" của chuyến trên máy chủ (FR-T026-3, FR-T026-5).
  Future<void> _submitEdit(_Action action) async {
    final loaded = _loaded;
    if (loaded == null || _saving) return;
    final patch = tripPatchFrom(loaded, _draft);
    if (patch == null) {
      if (action == _Action.plan) _openPlanning();
      return;
    }
    if (_hasOptions && patch.changesPlanInputs && !patch.sameAs(_confirmed)) {
      final agreed = await showAppDialog(
        context: context,
        title: L10n.discardOptionsTitle,
        message: L10n.discardOptionsBody,
        cancel: L10n.discardOptionsCancel,
        confirm: L10n.discardOptionsConfirm,
        destructive: true,
      );
      if (agreed != true || !mounted) return;
      _confirmed = patch;
    }
    setState(() {
      _saving = true;
      _action = action;
      _banner = null;
      _fieldBanner = null;
      _canRetry = false;
      _errors.clear();
    });
    final result = await _container!.read(tripEditControllerProvider(widget.tripId!).notifier).save(patch);
    if (!mounted) return;
    setState(() => _saving = false);
    switch (result) {
      case Ok(:final value):
        setState(() => _adopt(value));
        if (action == _Action.plan) {
          _openPlanning();
          return;
        }
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(L10n.saved)));
        Navigator.of(context).pop();
      case Err(failure: ApiFailure(code: 'TRIP_VERSION_CONFLICT') && final conflict):
        await _showConflict(conflict);
      case Err(:final failure) when _isGone(failure):
        _closeNotFound();
      case Err(:final failure):
        setState(() => _showFailure(failure));
    }
  }

  void _openPlanning() {
    setState(() => _planStarted = true);
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => PlanningScreen(draft: _draft.copy(), serverTripId: widget.tripId),
    ));
  }

  /// Sửa ở thiết bị khác (FR-T026-4): chỉ có đường tải lại, không gộp, không ghi đè.
  Future<void> _showConflict(Failure failure) async {
    final reload = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      // Chạm ngoài đã chặn; `PopScope` chặn nốt nút back của Android.
      builder: (ctx) => PopScope(
        canPop: false,
        child: AlertDialog(
          content: Text(failure.displayMessage ?? ctx.l10n.stateErrorMessage, style: AppTypography.bodySm),
          actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          actions: [AppButton(label: L10n.reload, onPressed: () => Navigator.pop(ctx, true))],
        ),
      ),
    );
    if (reload != true || !mounted) return;
    // Bỏ thay đổi chưa lưu ngay, kể cả khi lần tải lại này lỗi (§11 A1).
    setState(() {
      _draft = draftFromTrip(_loaded!);
      _confirmed = null;
      _planStarted = false;
    });
    _reload();
  }

  void _reload() => _container!.invalidate(tripEditControllerProvider(widget.tripId!));

  Future<void> _confirmLeave() async {
    final leave = await showAppDialog(
      context: context,
      title: L10n.discardDraftTitle,
      cancel: L10n.discardDraftCancel,
      confirm: L10n.discardDraftConfirm,
    );
    if (leave == true && mounted) Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _submission?.close();
    _detail?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appBar = _appBar(_isNew ? L10n.infoNewTrip : L10n.infoTripInfo);
    // Chuyến trên máy chủ đang đọc hoặc chưa đọc được: chỉ có trạng thái tải, lỗi, mất mạng (§4).
    if (_isServer && (_loaded == null || _load.isLoading || _load.hasError)) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: appBar,
        body: _isGone(_load.error)
            ? const SizedBox.shrink()
            : AsyncStateView<TripDetail>(
                // Đọc lại thì Riverpod còn giữ bản và lỗi cũ; `AsyncStateView` sẽ vẽ bản cũ, không hiện đang tải.
                value: _load.isLoading ? const AsyncLoading() : _load,
                isEmpty: (_) => false,
                onRetry: _reload,
                data: (_) => const SizedBox.shrink(),
              ),
      );
    }

    final d = _draft;
    final n = d.dayCount;
    final tooMany = d.hasDates && d.destinations.length > n;
    final timesError = [if (hasReversedTimes(d)) L10n.timesReversed, ?_errors[_Field.times]].join('\n');
    final patch = _patch;
    // Đã có lịch hoặc đang có phương án: chân màn chỉ có "Lưu thay đổi" (page spec "Bố cục").
    final onlySave = _isServer && (_loaded!.hasItinerary || _hasOptions);
    final canSave = _isServer ? _ok && patch != null : (_isNew ? _ok : _changed);
    final showSave = !onlySave && (canSave || _busy);
    final canRetry = _ok && (!_isServer || _action == _Action.plan || patch != null);

    final scaffold = Scaffold(
      backgroundColor: AppColors.background,
      appBar: appBar,
      floatingActionButton: widget.fromLaCa ? const LaCaPrefilledHint() : null,
      floatingActionButtonAnimator: FloatingActionButtonAnimator.noAnimation,
      body: ListView(
        padding: EdgeInsets.only(bottom: AppSpace.s5 + (widget.fromLaCa ? LaCaPrefilledHint.clearance : 0)),
        children: [
          _DestinationRail(destinations: d.destinations, onTap: _openWhere),
          if (_isServer && _loaded!.hasItinerary && (patch?.changesSchedule ?? false))
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 0, 16, 0),
              child: AppBanner(tone: AppBannerTone.warning, text: L10n.itineraryWillMismatch),
            ),
          if (_errors[_Field.destinations] != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
              child: _FieldError(_errors[_Field.destinations]!),
            ),
          if (_unsupported != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: AppBanner(
                tone: AppBannerTone.error,
                text: _unsupported!.map(L10n.destinationNotSupported).join('\n'),
                action: TextButton(onPressed: _openWhere, child: const Text(L10n.chooseDestination)),
              ),
            ),
          if (_fieldBanner != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: AppBanner(tone: AppBannerTone.error, text: _fieldBanner!),
            ),
          if (tooMany)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: AppBanner(
                tone: AppBannerTone.warning,
                text: '${L10n.tooManyDestinations} ($n ngày).',
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: _InfoGroup(
                children: [
                  // Một nơi thì không có thứ tự để tính, không gọi máy chủ.
                  if (d.destinations.length > 1)
                    _OrderRow(
                      request: DestinationOrderRequest(d.destinations, orderTransport(d.far)),
                      onTap: _openOrder,
                    ),
                  _InfoRow(
                    icon: AppIcons.calendar,
                    title: L10n.dates,
                    value: d.hasDates ? dateRange(d.start!, d.end!) : '',
                    trailing: d.hasDates ? '$n ngày' : null,
                    placeholder: L10n.chooseDates,
                    error: _errors[_Field.dates],
                    onTap: _openDates,
                  ),
                  _InfoRow(
                    icon: AppIcons.coins,
                    title: L10n.budgetWholeTrip,
                    value: d.budget == null ? '' : money(d.budget!),
                    placeholder: L10n.enterAmount,
                    error: _errors[_Field.budget],
                    onTap: _openBudget,
                  ),
                ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
            child: Text(L10n.optional, style: AppTypography.label.copyWith(color: AppColors.textSecondary)),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _InfoGroup(
                children: [
                  _InfoRow(
                    icon: AppIcons.users,
                    secondary: true,
                    title: L10n.people,
                    value: d.people == null ? '' : '${d.people} người',
                    placeholder: L10n.notChosen,
                    error: _errors[_Field.people],
                    onTap: _openPeople,
                  ),
                  // Chuyến chỉ có trong phiên không có chỗ giữ giờ (TASK-099 §11 A4).
                  if (widget.existingTrip == null)
                    _InfoRow(
                      icon: AppIcons.clock,
                      secondary: true,
                      title: L10n.goBackTime,
                      value: [
                        if (d.goTime != null) L10n.goAt(clock(d.goTime!)),
                        if (d.backTime != null) L10n.backAt(clock(d.backTime!)),
                      ].join(', '),
                      placeholder: L10n.notChosen,
                      error: timesError.isEmpty ? null : timesError,
                      announceError: true,
                      onTap: _openTimes,
                    ),
                  _InfoRow(
                    icon: AppIcons.heart,
                    secondary: true,
                    title: L10n.interests,
                    value: d.likes.isEmpty ? '' : d.likes.take(2).map((i) => _like[i]).join(', ') + (d.likes.length > 2 ? ' và ${d.likes.length - 2} mục khác' : ''),
                    placeholder: _isNew ? _fromProfile('like') : L10n.notChosen,
                    error: _errors[_Field.interests],
                    onTap: () => _openChips(
                      title: 'Bạn thích gì?',
                      values: _like,
                      set: d.likes,
                      onDone: (picked) {
                        d.likes
                          ..clear()
                          ..addAll(picked);
                        _errors.remove(_Field.interests);
                      },
                    ),
                  ),
                  _InfoRow(
                    icon: AppIcons.bus,
                    secondary: true,
                    title: L10n.transport,
                    value: TravelOptions.moveNames(d.far, d.near).take(2).join(', '),
                    placeholder: _isNew ? _fromProfile('move') : L10n.notChosen,
                    error: _errors[_Field.transport],
                    onTap: _openMove,
                  ),
                ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: _Footer(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_banner != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: AppBanner(
                    tone: AppBannerTone.error,
                    text: _banner!,
                    action: _canRetry
                        ? TextButton(onPressed: canRetry ? _retry : null, child: const Text(L10n.retry))
                        : null,
                  ),
                ),
              if (onlySave)
                TripMainAction(
                  child: AppButton(
                    label: L10n.saveChanges,
                    block: true,
                    busy: _saving,
                    onPressed: _ok && patch != null ? _saveOnly : null,
                  ),
                )
              else
                TripMainAction(
                  child: AppButton(
                    label: L10n.homePlan,
                    icon: AppIcons.sparkleFill,
                    block: true,
                    busy: _busy && _action == _Action.plan,
                    onPressed: _ok ? _startPlanning : null,
                  ),
                ),
              // Nút lưu phụ chỉ hiện khi bấm được, và giữ nguyên chỗ trong lúc gửi (page spec "Chân màn cố định").
              if (!showSave)
                const SizedBox.shrink()
              else if (_isNew)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: AppButton(
                    label: L10n.saveForLater,
                    variant: AppButtonVariant.text,
                    block: true,
                    busy: _submitting && _action == _Action.save,
                    onPressed: canSave ? _saveOnly : null,
                  ),
                )
              else
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: AppButton(
                    label: L10n.saveChanges,
                    variant: AppButtonVariant.text,
                    block: true,
                    busy: _saving && _action == _Action.save,
                    onPressed: canSave ? _saveOnly : null,
                  ),
                ),
            ],
          ),
      ),
    );

    return PopScope(
      canPop: !_busy && !_dirty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_busy) unawaited(_confirmLeave());
      },
      // Đang gửi thì không sửa được: bản trả về sẽ thay nháp, tấm mở thêm thì nằm đè lên form lúc đã gửi.
      // `AbsorbPointer` chặn chạm và trình đọc màn hình, không chặn bàn phím nên cần thêm `ExcludeFocus`.
      child: ExcludeFocus(
        excluding: _busy,
        child: AbsorbPointer(absorbing: _busy, child: scaffold),
      ),
    );
  }
}

/// Dòng lỗi đỏ dưới một ô nhập.
class _FieldError extends StatelessWidget {
  const _FieldError(this.text);

  final String text;

  @override
  Widget build(BuildContext context) =>
      Text(text, style: AppTypography.captionSm.copyWith(color: AppColors.error));
}

/// Thanh trên hoà vào nền, tiêu đề cỡ 20sp.
AppBar _appBar(String title) => AppBar(
  backgroundColor: AppColors.background,
  titleSpacing: AppSpace.s1,
  title: Text(title, style: AppTypography.titleSm.copyWith(color: AppColors.textPrimary)),
);

/// Chân màn cố định, cùng màu nền màn.
class _Footer extends StatelessWidget {
  const _Footer({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: AppColors.background,
    child: SafeArea(
      top: false,
      child: Padding(padding: const EdgeInsets.fromLTRB(16, 10, 16, 16), child: child),
    ),
  );
}

/// Ảnh vuông của một nơi trong danh sách: ảnh máy chủ [loaded], chưa có thì ảnh đóng gói, không có nữa thì icon ghim.
class _PlaceThumb extends StatelessWidget {
  const _PlaceThumb(this.name, this.loaded);

  static const double size = 56;

  final String name;
  final LoadedDestinationPhoto? loaded;

  @override
  Widget build(BuildContext context) {
    final photo = DestinationCatalog.coverFor(name);
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: SizedBox.square(
          dimension: size,
          child: loaded?.image ??
              (photo != null
                  ? PlacePhoto(name: photo)
                  : ColoredBox(
                      color: AppColors.primaryContainer,
                      child: Icon(AppIcons.mapPin, color: AppColors.primary),
                    )),
        ),
      ),
    );
  }
}

/// Ảnh nhỏ ở Thứ tự điểm đến. Cuối dòng đã có hai nút lên, xuống nên chính ảnh máy chủ là nút "Thông tin ảnh".
class _OrderThumb extends StatelessWidget {
  const _OrderThumb(this.destination);

  final Destination destination;

  @override
  Widget build(BuildContext context) => DestinationPhotoLoader(
    destinationId: destination.id,
    name: destination.name,
    kind: DestinationPhotoKind.cover,
    frame: const Size.square(_PlaceThumb.size),
    builder: (_, loaded) {
      final thumb = _PlaceThumb(destination.name, loaded);
      return loaded == null
          ? thumb
          : PhotoInfoButton.thumb(photo: loaded.photo, placeName: destination.name, child: thumb);
    },
  );
}

/// Số thứ tự của điểm đến.
class _OrderBadge extends StatelessWidget {
  const _OrderBadge(this.number, {this.size = 28});

  final int number;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
    // Vòng tròn cỡ cố định nên số không phóng theo cỡ chữ hệ thống.
    child: Text(
      '$number',
      textScaler: TextScaler.noScaling,
      style: (size < 28 ? AppTypography.captionSm : AppTypography.label).copyWith(
        fontWeight: FontWeight.w700,
        color: AppColors.onPrimary,
      ),
    ),
  );
}

class _DestinationRail extends StatefulWidget {
  const _DestinationRail({required this.destinations, required this.onTap});

  final List<Destination> destinations;
  final VoidCallback onTap;

  @override
  State<_DestinationRail> createState() => _DestinationRailState();
}

class _DestinationRailState extends State<_DestinationRail> with AutomaticKeepAliveClientMixin {
  static const double _height = _DestinationCard.height;

  // Chỉ các thẻ nghe ảnh điểm đến: để dải thẻ bị huỷ khi cuộn khỏi khung thì lượt đọc lỗi bị gọi lại mỗi lần cuộn về.
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final destinations = widget.destinations;
    final onTap = widget.onTap;
    if (destinations.isEmpty) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: SizedBox(height: _height, child: _AddDestination(onTap: onTap, hasAny: false)),
      );
    }
    final one = destinations.length < 2;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: SizedBox(
        height: _height,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: destinations.length + (destinations.length < 5 ? 1 : 0),
          separatorBuilder: (_, _) => const SizedBox(width: 12),
          itemBuilder: (_, i) => i < destinations.length
              ? _DestinationCard(destination: destinations[i], index: i, showIndex: !one, onTap: onTap)
              : SizedBox(width: 84, child: _AddDestination(onTap: onTap, hasAny: true)),
        ),
      ),
    );
  }
}

class _DestinationCard extends StatelessWidget {
  const _DestinationCard({required this.destination, required this.index, required this.showIndex, required this.onTap});

  static const double height = 184;

  final Destination destination;
  final int index;
  final bool showIndex;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bundled = DestinationCatalog.coverFor(destination.name);
    final width = showIndex ? 148.0 : 236.0;
    return SizedBox(
      width: width,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: DestinationPhotoLoader(
          destinationId: destination.id,
          name: destination.name,
          kind: DestinationPhotoKind.large,
          frame: Size(width, height),
          builder: (_, loaded) {
            final photo = loaded?.image ?? (bundled == null ? null : PlacePhoto(name: bundled));
            return Stack(
              fit: StackFit.expand,
              children: [
                Semantics(
                  button: true,
                  label: 'Điểm đến ${index + 1}: ${destination.name}',
                  child: InkWell(
                    onTap: onTap,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        photo ??
                            ColoredBox(
                              color: AppColors.primaryContainer,
                              child: Align(
                                alignment: const Alignment(0, -0.2),
                                child: Icon(AppIcons.mapPin, size: 40, color: AppColors.primary),
                              ),
                            ),
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          child: Container(
                            padding: const EdgeInsets.fromLTRB(14, 40, 14, 14),
                            decoration: photo == null
                                ? null
                                : const BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: AppOverlay.scrimShort,
                                    ),
                                  ),
                            child: Text(
                              destination.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.subtitle.copyWith(
                                color: photo == null ? AppColors.onPrimaryContainer : AppOverlay.photoWhite,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                        if (showIndex) Positioned(left: 12, top: 12, child: _OrderBadge(index + 1)),
                      ],
                    ),
                  ),
                ),
                if (loaded != null)
                  Positioned(
                    top: AppSpace.s1,
                    right: AppSpace.s1,
                    child: PhotoInfoButton(photo: loaded.photo, placeName: destination.name),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _AddDestination extends StatelessWidget {
  const _AddDestination({required this.onTap, required this.hasAny});

  final VoidCallback onTap;
  final bool hasAny;

  @override
  Widget build(BuildContext context) {
    final color = AppColors.onPrimaryContainer;
    return Material(
      color: AppColors.primaryContainer,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(Icons.add, color: color),
            const SizedBox(height: 6),
            Text(
              hasAny ? L10n.addDestination : L10n.chooseDestination,
              textAlign: TextAlign.center,
              style: (hasAny ? AppTypography.bodyMd : AppTypography.bodyLg).copyWith(
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MoveGroup extends StatelessWidget {
  const _MoveGroup({
    required this.title,
    required this.values,
    required this.picked,
    required this.onToggle,
  });

  final String title;
  final List<String> values;
  final Set<int> picked;
  final ValueChanged<int> onToggle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.s2, bottom: AppSpace.s3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTypography.bodyMd.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: AppSpace.s2),
          Wrap(
            spacing: AppSpace.s2,
            runSpacing: AppSpace.s2,
            children: [
              for (var i = 0; i < values.length; i++)
                AppChip(label: values[i], selected: picked.contains(i), onPressed: () => onToggle(i)),
            ],
          ),
        ],
      ),
    );
  }
}

/// Hộp trắng phẳng, bo 24dp, gom các dòng thông tin.
class _InfoGroup extends StatelessWidget {
  const _InfoGroup({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.surface,
    borderRadius: BorderRadius.circular(AppRadius.lg),
    clipBehavior: Clip.antiAlias,
    child: Column(
      children: [
        for (var i = 0; i < children.length; i++) ...[
          // Kẻ thẳng mép chữ, không cắt ngang cả hộp.
          if (i > 0) Divider(height: 1, thickness: 1, indent: 54, endIndent: 16, color: AppColors.surfaceVariant),
          children[i],
        ],
      ],
    ),
  );
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.title,
    required this.value,
    required this.onTap,
    this.placeholder,
    this.trailing,
    this.error,
    this.announceError = false,
    this.secondary = false,
  });

  /// Mục không bắt buộc: nhãn và giá trị cùng hàng, icon màu phụ, để nhường chỗ nhìn cho mục cần điền.
  final bool secondary;

  final IconData icon;
  final String title;
  final String value;
  final String? placeholder;
  final String? trailing;

  /// Lỗi theo trường từ máy chủ (TASK-025 §6) hoặc câu báo app tự kiểm, hiện ngay dưới giá trị của dòng.
  final String? error;

  /// Câu lỗi hiện ra khi người dùng đang ở mục khác: trình đọc màn hình tự đọc.
  final bool announceError;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final has = value.isNotEmpty;
    final text = Text(
      has ? value : (placeholder ?? ''),
      maxLines: secondary ? null : 2,
      overflow: secondary ? null : TextOverflow.ellipsis,
      style: secondary
          ? AppTypography.bodyMd.copyWith(
              fontWeight: has ? FontWeight.w600 : FontWeight.w400,
              color: has ? AppColors.textPrimary : AppColors.textMuted,
            )
          : AppTypography.bodyLg.copyWith(
              height: 1.4,
              fontWeight: FontWeight.w600,
              // Mục cần điền mà còn thiếu: màu primary để thấy ngay việc phải làm.
              color: has ? AppColors.textPrimary : AppColors.primary,
            ),
    );
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: BoxConstraints(minHeight: secondary ? 56 : 72),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            Icon(icon, color: secondary ? AppColors.textSecondary : AppColors.primary, size: 24),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (secondary)
                    // Giá trị dài ("… và 2 mục khác", "Theo hồ sơ: …") tự xuống dưới nhãn, không bị cắt.
                    SizedBox(
                      width: double.infinity,
                      child: Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: AppSpace.s3,
                        children: [
                          Text(title, style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary)),
                          text,
                        ],
                      ),
                    )
                  else ...[
                    Text(title, style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
                    Row(
                      children: [
                        Expanded(child: text),
                        if (trailing != null) ...[const SizedBox(width: AppSpace.s2), _CountPill(trailing!)],
                      ],
                    ),
                  ],
                  if (error != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: announceError
                          ? Semantics(container: true, liveRegion: true, child: _FieldError(error!))
                          : _FieldError(error!),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(AppIcons.caretRight, size: 16, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }
}

/// Nhãn nhỏ kèm giá trị, vd "6 ngày".
class _CountPill extends StatelessWidget {
  const _CountPill(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
    decoration: BoxDecoration(
      color: AppColors.primaryContainer,
      borderRadius: BorderRadius.circular(AppRadius.sm),
    ),
    child: Text(
      text,
      style: AppTypography.caption.copyWith(fontWeight: FontWeight.w600, color: AppColors.onPrimaryContainer),
    ),
  );
}

/// Dòng "Thứ tự điểm đến": tổng thời gian của thứ tự đang có, tính ở máy chủ. Không chặn nút nào của RD-31.
class _OrderRow extends ConsumerWidget {
  const _OrderRow({required this.request, required this.onTap});

  final DestinationOrderRequest request;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final order = ref.watch(destinationOrderViewProvider(request));
    final total = order.loading ? L10n.orderCalculating : travelTimeText(order.inputMinutes);
    return _InfoRow(icon: AppIcons.path, title: L10n.destinationOrder, value: '${L10n.travelTime} $total', onTap: onTap);
  }
}

/// Chọn điểm đến (RD-31c): tìm và chọn theo thứ tự sẽ đi; danh mục đọc từ `GET /trip/destinations` (TASK-020),
/// đủ 4 trạng thái.
class WhereScreen extends ConsumerStatefulWidget {
  const WhereScreen({super.key, required this.initial});

  final List<Destination> initial;

  @override
  ConsumerState<WhereScreen> createState() => _WhereScreenState();
}

class _WhereScreenState extends ConsumerState<WhereScreen> {
  late final List<Destination> _picked = List.of(widget.initial);
  String _query = '';

  @override
  Widget build(BuildContext context) {
    // Giữ lượt đọc ảnh suốt lúc mở màn: tìm không ra nơi nào thì không còn dòng nào nghe, lượt lỗi sẽ bị gọi lại.
    ref.listen(destinationPhotosProvider, (_, _) {});
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _appBar(L10n.whereTitle),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: TextField(
              onChanged: (v) => setState(() => _query = v),
              maxLength: 60,
              decoration: InputDecoration(
                counterText: '',
                hintText: L10n.whereHint,
                prefixIcon: const Icon(AppIcons.search),
                filled: true,
                fillColor: AppColors.surfaceVariant,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          if (_picked.isNotEmpty)
            SizedBox(
              height: 56,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _picked.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (_, i) {
                  final d = _picked[i];
                  return AppChip(
                    label: d.name,
                    selected: true,
                    leading: _OrderBadge(i + 1, size: 22),
                    trailing: Icon(AppIcons.close, size: 16, color: AppColors.primary),
                    onPressed: () => setState(() => _picked.remove(d)),
                  );
                },
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(L10n.whereRule, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
              ),
            ),
          Expanded(
            // Lỗi tải danh mục không đụng tới các nơi đã chọn: dải chip ở trên vẫn hiện, bỏ chọn được.
            child: AsyncStateView<List<Destination>>(
              value: ref.watch(destinationCatalogProvider),
              isEmpty: (list) => list.isEmpty,
              emptyMessage: L10n.noPlace,
              onRetry: () => ref.invalidate(destinationCatalogProvider),
              data: _results,
            ),
          ),
        ],
      ),
      bottomNavigationBar: _Footer(
        child: TripMainAction(
          child: AppButton(
            label: _picked.length > 1 ? 'Chọn ${_picked.length} nơi' : L10n.done,
            block: true,
            onPressed: _picked.isEmpty ? null : () => Navigator.pop(context, _picked),
          ),
        ),
      ),
    );
  }

  Widget _results(List<Destination> catalog) {
    final results = DestinationCatalog.searchIn(catalog, _query);
    return results.isEmpty
      ? Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpace.s5),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const ExcludeSemantics(child: AppMascot(mood: MascotMood.think)),
                const SizedBox(height: AppSpace.s3),
                Text(L10n.noPlace, textAlign: TextAlign.center, style: AppTypography.titleMd),
                const SizedBox(height: AppSpace.s1),
                Text(
                  L10n.noPlaceHint,
                  textAlign: TextAlign.center,
                  style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
        )
      : ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: AppSpace.s1),
          itemCount: results.length,
          itemBuilder: (_, i) {
            final d = results[i];
            final at = _picked.indexOf(d);
            return DestinationPhotoLoader(
              destinationId: d.id,
              name: d.name,
              kind: DestinationPhotoKind.cover,
              frame: const Size.square(_PlaceThumb.size),
              builder: (_, loaded) => ListTile(
                onTap: () {
                  setState(() {
                    if (at >= 0) {
                      _picked.remove(d);
                    } else if (_picked.length < 5) {
                      _picked.add(d);
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(L10n.maxDestinations)));
                    }
                  });
                },
                minTileHeight: 76,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                leading: _PlaceThumb(d.name, loaded),
                title: Text(d.name, style: AppTypography.titleMd),
                // Danh mục máy chủ không có tỉnh thành (contract §3.1): ẩn dòng phụ, không bịa chữ (A1).
                subtitle: d.province.isEmpty
                    ? null
                    : Text(d.province == d.name ? 'Việt Nam' : d.province, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
                trailing: at < 0 && loaded == null
                    ? null
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (loaded != null) PhotoInfoButton.plain(photo: loaded.photo, placeName: d.name),
                          if (at >= 0) _OrderBadge(at + 1),
                        ],
                      ),
                selected: at >= 0,
                selectedColor: AppColors.textPrimary,
              ),
            );
          },
        );
  }
}

/// Thứ tự điểm đến: so thứ tự đang có với đề xuất, người dùng chọn hoặc tự xếp.
class DestinationOrderScreen extends ConsumerStatefulWidget {
  const DestinationOrderScreen({super.key, required this.initial, this.intercityTransport});

  final List<Destination> initial;

  /// Mã phương tiện giữa các thành phố để tính; bỏ trống thì `private_car`.
  final String? intercityTransport;

  @override
  ConsumerState<DestinationOrderScreen> createState() => _DestinationOrderScreenState();
}

class _DestinationOrderScreenState extends ConsumerState<DestinationOrderScreen> {
  late final List<Destination> _list = List.of(widget.initial);
  bool _ai = false;

  /// So hai thứ tự theo từng điểm đến (Destination bằng nhau khi trùng tên).
  static bool _sameOrder(List<Destination> a, List<Destination> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  String get _transport => widget.intercityTransport ?? orderTransport(const {});

  String get _estimate => switch (_transport) {
    'plane' => L10n.orderEstimatePlane,
    'train' => L10n.orderEstimateTrain,
    _ => L10n.orderEstimate,
  };

  @override
  Widget build(BuildContext context) {
    // Dưới 2 nơi thì không có gì để đề xuất và không gọi máy chủ.
    final enough = _list.length > 1;
    final request = DestinationOrderRequest(_list, _transport);
    final order = enough ? ref.watch(destinationOrderViewProvider(request)) : const DestinationOrderView();
    final positions = order.suggestedPositions;
    // Đề xuất xếp lại chính các đối tượng đang có, giữ tên, `id` (§6 luật 6). `null` là chưa có đề xuất.
    final best = !enough
        ? _list
        : positions == null
        ? null
        : [for (final i in positions) _list[i]];
    final show = _ai ? best : _list;
    final minutes = _ai ? order.suggestedMinutes : order.inputMinutes;
    final legs = _ai ? order.suggestedLegMinutes : order.inputLegMinutes;
    String total(int? value) => order.loading ? L10n.orderCalculating : travelTimeText(value);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _appBar(L10n.orderTitle),
      body: Column(
        children: [
          if (order.failure != null) Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: AppBanner(
              tone: AppBannerTone.error,
              text: order.failure is OfflineFailure ? context.l10n.stateOfflineMessage : context.l10n.stateErrorMessage,
              action: TextButton(
                // Chữ trên nền đỏ của banner; mờ trong lúc đang thử lại.
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.onPrimary,
                  disabledForegroundColor: AppColors.onPrimary.withValues(alpha: 0.5),
                ),
                onPressed: order.loading ? null : () => retryDestinationOrder(ref, request),
                child: const Text(L10n.retry),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _seg(L10n.orderCurrent, total(order.inputMinutes), 0),
                  const SizedBox(width: AppSpace.s2),
                  _seg(L10n.orderAi, total(order.suggestedMinutes), 1),
                ],
              ),
            ),
          ),
          Expanded(
            child: show == null
                ? _noSuggestion(order)
                : ListView(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    children: [
                      if (_ai && _sameOrder(show, _list))
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                          child: Row(
                            children: [
                              Icon(Icons.check_circle, size: 18, color: AppColors.success),
                              const SizedBox(width: 6),
                              Expanded(child: Text(L10n.orderSame, style: AppTypography.bodySm)),
                            ],
                          ),
                        ),
                      for (var i = 0; i < show.length; i++) ...[
                        if (i > 0)
                          Padding(
                            padding: const EdgeInsets.only(left: 22, right: 16),
                            child: Row(
                              children: [
                                ExcludeSemantics(
                                  child: Icon(Icons.arrow_downward, size: 16, color: AppColors.textSecondary),
                                ),
                                if (legs != null) ...[
                                  const SizedBox(width: AppSpace.s2),
                                  Expanded(
                                    child: Text(
                                      travelTimeText(legs[i - 1]),
                                      semanticsLabel: L10n.orderLeg(
                                        show[i - 1].name,
                                        show[i].name,
                                        travelTimeText(legs[i - 1]),
                                      ),
                                      style: AppTypography.captionSm.copyWith(color: AppColors.textSecondary),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                          child: Row(
                            children: [
                              _OrderBadge(i + 1),
                              const SizedBox(width: 12),
                              _OrderThumb(show[i]),
                              const SizedBox(width: 12),
                              Expanded(child: Text(show[i].name, style: AppTypography.body.copyWith(fontWeight: FontWeight.w600))),
                              if (!_ai) ...[
                                IconButton(
                                  onPressed: i == 0 ? null : () => setState(() {
                                    final x = _list.removeAt(i);
                                    _list.insert(i - 1, x);
                                  }),
                                  icon: const Icon(Icons.keyboard_arrow_up),
                                  tooltip: 'Đưa ${show[i].name} lên',
                                ),
                                IconButton(
                                  onPressed: i == _list.length - 1 ? null : () => setState(() {
                                    final x = _list.removeAt(i);
                                    _list.insert(i + 1, x);
                                  }),
                                  icon: const Icon(Icons.keyboard_arrow_down),
                                  tooltip: 'Đưa ${show[i].name} xuống',
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                      if (minutes != null || (legs?.nonNulls.isNotEmpty ?? false))
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Text(_estimate, style: AppTypography.captionSm.copyWith(color: AppColors.textSecondary)),
                        ),
                    ],
                  ),
          ),
        ],
      ),
      bottomNavigationBar: _Footer(
        child: TripMainAction(
          child: AppButton(
            label: L10n.orderUse,
            block: true,
            onPressed: show == null || _sameOrder(show, widget.initial) ? null : () => Navigator.pop(context, show),
          ),
        ),
      ),
    );
  }

  /// Tab "AI đề xuất" khi chưa có đề xuất: đang tính, lỗi (banner ở trên đã nói) hoặc chưa đủ dữ liệu.
  Widget _noSuggestion(DestinationOrderView order) {
    if (order.loading) {
      return const Center(child: CircularProgressIndicator(semanticsLabel: L10n.orderCalculating));
    }
    if (order.failure != null) return const SizedBox.shrink();
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ExcludeSemantics(child: AppMascot(mood: MascotMood.think)),
            const SizedBox(height: 12),
            Text(L10n.orderNoData, textAlign: TextAlign.center, style: AppTypography.titleMd),
            const SizedBox(height: 4),
            Text(L10n.orderNoDataHint, textAlign: TextAlign.center, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }

  Widget _seg(String label, String sub, int i) {
    final on = (_ai ? 1 : 0) == i;
    return Expanded(
      child: Semantics(
        button: true,
        selected: on,
        child: Material(
          color: on ? AppColors.primaryContainer : AppColors.surfaceVariant,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
            side: on ? BorderSide(color: AppColors.primary, width: 2) : BorderSide.none,
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => setState(() => _ai = i == 1),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: AppTypography.caption.copyWith(color: on ? AppColors.onPrimaryContainer : AppColors.textSecondary),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    sub,
                    style: AppTypography.titleMd.copyWith(color: on ? AppColors.onPrimaryContainer : AppColors.textPrimary),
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

/// Chèn dấu chấm phân nghìn khi gõ, con trỏ giữ sau đúng chữ số vừa sửa.
class _ThousandsFormatter extends TextInputFormatter {
  const _ThousandsFormatter();

  static String group(String digits) => digits.replaceAllMapped(RegExp(r'\B(?=(\d{3})+$)'), (_) => '.');

  static String _digits(String text) => text.replaceAll(RegExp(r'\D'), '');

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    var typed = newValue;
    // Xoá trúng dấu chấm thì xoá luôn chữ số cạnh nó, không thì dấu chấm được chèn lại và phím xoá bị kẹt.
    // Đang bôi đen mà chữ đổi là dán đè, không phải xoá một dấu chấm.
    if (oldValue.selection.isCollapsed &&
        typed.text.length < oldValue.text.length &&
        _digits(typed.text) == _digits(oldValue.text)) {
      final at = typed.selection.end.clamp(0, typed.text.length);
      final forward = oldValue.selection.end == at;
      if (forward && at < typed.text.length) {
        typed = TextEditingValue(
          text: typed.text.replaceRange(at, at + 1, ''),
          selection: TextSelection.collapsed(offset: at),
        );
      } else if (!forward && at > 0) {
        typed = TextEditingValue(
          text: typed.text.replaceRange(at - 1, at, ''),
          selection: TextSelection.collapsed(offset: at - 1),
        );
      }
    }
    final digits = _digits(typed.text);
    final text = group(digits);
    final caret = typed.selection.end.clamp(0, typed.text.length);
    // Đếm số chữ số đứng sau con trỏ rồi đặt lại con trỏ theo số đó.
    final after = _digits(typed.text.substring(caret)).length;
    var offset = text.length;
    for (var left = after; left > 0 && offset > 0; offset--) {
      if (text[offset - 1] != '.') left--;
    }
    return TextEditingValue(text: text, selection: TextSelection.collapsed(offset: offset));
  }
}

/// Tấm nhập ngân sách cả chuyến, giữ ô nhập riêng để dùng tấm là giải phóng dùng lúc.
class _BudgetSheet extends StatefulWidget {
  const _BudgetSheet({this.initial});

  final int? initial;

  @override
  State<_BudgetSheet> createState() => _BudgetSheetState();
}

class _BudgetSheetState extends State<_BudgetSheet> {
  late final _controller = TextEditingController(
    text: widget.initial == null ? '' : _ThousandsFormatter.group('${widget.initial}'),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _done() {
    final n = int.tryParse(_controller.text.replaceAll(RegExp(r'\D'), ''));
    if (n != null && n > 0) Navigator.pop(context, n);
  }

  @override
  Widget build(BuildContext context) => TripSheetFrame(
    title: L10n.budgetWholeTrip,
    onDone: _done,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Ô rộng theo số đang nhập để chữ "đ" đứng sát số tiền.
        Center(
          child: IntrinsicWidth(
            child: TextField(
              controller: _controller,
              keyboardType: TextInputType.number,
              inputFormatters: const [_ThousandsFormatter()],
              autofocus: true,
              textAlign: TextAlign.center,
              style: AppTypography.headline.copyWith(color: AppColors.textPrimary),
              decoration: InputDecoration(
                border: InputBorder.none,
                suffixText: L10n.currencySuffix,
                suffixStyle: AppTypography.titleXl.copyWith(color: AppColors.textSecondary),
                hintText: L10n.enterAmount,
                hintStyle: AppTypography.titleXl.copyWith(color: AppColors.textMuted, fontWeight: FontWeight.w500),
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpace.s3),
        Wrap(
          spacing: AppSpace.s2,
          runSpacing: AppSpace.s2,
          children: [
            for (final m in [1, 3, 5, 10, 20])
              AppChip(
                label: L10n.millionShortcut(m),
                selected: false,
                onPressed: () => _controller.text = _ThousandsFormatter.group('${m * 1000000}'),
              ),
          ],
        ),
      ],
    ),
  );
}
