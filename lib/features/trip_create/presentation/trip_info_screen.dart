import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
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
import '../../../core/design_system/tokens/app_overlay.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/format.dart';
import '../../../core/shared/destinations/state/destination_catalog_provider.dart';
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
import '../domain/trip_patch_builder.dart';
import '../state/destination_order_controller.dart';
import '../state/trip_edit_controller.dart';
import '../state/trip_submit_controller.dart';

/// Tổng thời gian di chuyển để hiện: bội 15 phút gần nhất, số lớn hơn 0 thì ít nhất 15 phút.
/// `null` là chưa biết, không hiện 0 (BR-01).
String travelTimeText(int? minutes) {
  if (minutes == null) return L10n.notDetermined;
  if (minutes <= 0) return L10n.zeroMinutes;
  return long(max(15, (minutes / 15).round() * 15));
}

/// Thông tin chuyến (RD-31): điểm đến theo thứ tự, ngày đi và về, ngân sách;
/// phần không bắt buộc để riêng. Dùng cho cả chuyến mới và chuyến đã có.
class TripInfoScreen extends StatefulWidget {
  const TripInfoScreen({super.key, this.existingTrip, this.initialDraft}) : tripId = null;

  /// Sửa chuyến trên máy chủ (TASK-026): đọc theo [tripId], "Lưu thay đổi" gửi `PATCH`.
  const TripInfoScreen.server({super.key, required String this.tripId}) : existingTrip = null, initialDraft = null;

  final String? tripId;

  /// Sửa chuyến đã có trong phiên (chỉ trong bộ nhớ): nạp lại thông tin cũ vào nháp.
  final Trip? existingTrip;

  /// Nháp mở sẵn cho chuyến mới, vd nơi nhận ra từ câu kể ở RD-01 (chưa có `id` của danh mục).
  final TripDraft? initialDraft;

  @override
  State<TripInfoScreen> createState() => _TripInfoScreenState();
}

/// Dòng của RD-31 nhận lỗi theo trường từ `422` (TASK-025 §6).
enum _Field { destinations, dates, budget, people, interests, transport }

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
        _sameSet(a.likes, b.likes) == false ||
        _sameSet(a.far, b.far) == false ||
        _sameSet(a.near, b.near) == false ||
        a.destinations.map((d) => d.name).join('|') != b.destinations.map((d) => d.name).join('|');
  }

  static bool _sameSet(Set<int> a, Set<int> b) => a.length == b.length && a.containsAll(b);

  Future<void> _openWhere() async {
    dropFailedCatalog(ProviderScope.containerOf(context, listen: false));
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
    // Chuyến đang đi hoặc đã qua có ngày ngoài khoảng mặc định: nới khoảng, không thì lịch chọn ngày ném lỗi.
    final today = DateTime.now();
    final yearAhead = today.add(const Duration(days: 365));
    final range = await showDateRangePicker(
      context: context,
      firstDate: _draft.hasDates && _draft.start!.isBefore(today) ? _draft.start! : today,
      lastDate: _draft.hasDates && _draft.end!.isAfter(yearAhead) ? _draft.end! : yearAhead,
      initialDateRange: _draft.hasDates ? DateTimeRange(start: _draft.start!, end: _draft.end!) : null,
      helpText: L10n.dates,
      saveText: L10n.done,
      errorFormatText: 'Ngày không hợp lệ',
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: Theme.of(ctx).colorScheme.copyWith(primary: AppColors.primary),
        ),
        child: child!,
      ),
    );
    if (range == null || !mounted) return;
    final days = range.duration.inDays + 1;
    if (days > 14) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(L10n.max14Days)));
      return;
    }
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
    var n = _draft.people ?? 2;
    final value = await showModalBottomSheet<int>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(ctx).height * 0.85),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(L10n.people, style: AppTypography.titleMd)),
                    IconButton(onPressed: () => Navigator.pop(ctx), icon: const Icon(Icons.close)),
                  ],
                ),
                Flexible(
                  child: SingleChildScrollView(
                    child: Row(
                      children: [
                        const Expanded(child: Text('Số người')),
                        IconButton(
                          onPressed: n < 2 ? null : () => setSheet(() => n--),
                          icon: const Icon(Icons.remove_circle_outline),
                        ),
                        Text('$n', style: AppTypography.titleLg),
                        IconButton(
                          onPressed: n > 19 ? null : () => setSheet(() => n++),
                          icon: const Icon(Icons.add_circle_outline),
                        ),
                      ],
                    ),
                  ),
                ),
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: AppSpace.s3),
                    child: AppButton(label: L10n.done, block: true, onPressed: () => Navigator.pop(ctx, n)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (value == null || !mounted) return;
    setState(() {
      _draft.people = value;
      _errors.remove(_Field.people);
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
          builder: (ctx, setSheet) => ConstrainedBox(
            constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(ctx).height * 0.85),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text(title, style: AppTypography.titleMd)),
                      IconButton(onPressed: () => Navigator.pop(ctx), icon: const Icon(Icons.close)),
                    ],
                  ),
                  Flexible(
                    child: SingleChildScrollView(
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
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
                  ),
                  SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: AppSpace.s3),
                      child: AppButton(label: L10n.done, block: true, onPressed: () => Navigator.pop(ctx, local)),
                    ),
                  ),
                ],
              ),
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
          builder: (ctx, setSheet) => ConstrainedBox(
            constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(ctx).height * 0.85),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text(L10n.transport, style: AppTypography.titleMd)),
                      IconButton(onPressed: () => Navigator.pop(ctx), icon: const Icon(Icons.close)),
                    ],
                  ),
                  Flexible(
                    child: SingleChildScrollView(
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
                  ),
                  SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: AppSpace.s3),
                      child: AppButton(
                        label: L10n.done,
                        block: true,
                        onPressed: () => Navigator.pop(ctx, (Set.of(far), Set.of(near))),
                      ),
                    ),
                  ),
                ],
              ),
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

  void _startPlanning() {
    if (_isServer) {
      unawaited(_submitEdit(_Action.plan));
      return;
    }
    final existing = widget.existingTrip;
    if (existing != null) {
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => ItineraryScreen(trip: existing)));
      return;
    }
    // Chặn trước khi gửi POST để không có chuyến "mồ côi" chưa lên lịch (AC-AI-16.5, 17.7).
    if (AppScope.read(context).isPlanning) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(L10n.planningOtherTrip)));
      return;
    }
    _submit(_Action.plan);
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
  void _retry() => _action == _Action.plan ? _startPlanning() : _saveOnly();

  /// `field` của `fieldErrors` (vd `destinationIds[1]`) → dòng; không khớp dòng nào thì `null` (gộp vào banner).
  static _Field? _fieldOf(String field) => switch (field.split(RegExp(r'[\[.]')).first) {
    'destinationIds' => _Field.destinations,
    'startDate' || 'endDate' => _Field.dates,
    'budgetVnd' => _Field.budget,
    'travelerCount' => _Field.people,
    'interests' => _Field.interests,
    'preferredTransport' || 'intercityTransport' => _Field.transport,
    _ => null,
  };

  @override
  void initState() {
    super.initState();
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
    if (action == _Action.plan && AppScope.read(context).isPlanning) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(L10n.planningOtherTrip)));
      return;
    }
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
    final appBar = AppBar(title: Text(_isNew ? L10n.infoNewTrip : L10n.infoTripInfo));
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
    final patch = _patch;
    // Đã có lịch hoặc đang có phương án: chân màn chỉ có "Lưu thay đổi" (page spec "Bố cục").
    final onlySave = _isServer && (_loaded!.hasItinerary || _hasOptions);
    final canRetry = _ok && (!_isServer || _action == _Action.plan || patch != null);

    final scaffold = Scaffold(
      backgroundColor: AppColors.background,
      appBar: appBar,
      body: ListView(
        padding: const EdgeInsets.only(bottom: 120),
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
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  // Chỉ đọc provider khi từ 2 nơi: dưới đó màn dựng được cả khi không có ProviderScope (§6 luật 11).
                  if (d.destinations.length > 1)
                    _OrderRow(
                      request: DestinationOrderRequest(d.destinations, orderTransport(d.far)),
                      onTap: _openOrder,
                    ),
                  _InfoRow(
                    icon: Icons.calendar_today_outlined,
                    title: L10n.dates,
                    value: d.hasDates ? dateRange(d.start!, d.end!) : '',
                    trailing: d.hasDates ? '$n ngày' : null,
                    placeholder: L10n.chooseDates,
                    error: _errors[_Field.dates],
                    onTap: _openDates,
                  ),
                  _InfoRow(
                    icon: Icons.payments_outlined,
                    title: L10n.budgetWholeTrip,
                    value: d.budget == null ? '' : money(d.budget!),
                    placeholder: L10n.enterAmount,
                    error: _errors[_Field.budget],
                    onTap: _openBudget,
                    last: true,
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
            child: Text(L10n.optional, style: AppTypography.titleSm.copyWith(color: AppColors.textSecondary)),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  _InfoRow(
                    icon: Icons.group_outlined,
                    title: L10n.people,
                    value: d.people == null ? '' : '${d.people} người',
                    placeholder: L10n.notChosen,
                    error: _errors[_Field.people],
                    onTap: _openPeople,
                  ),
                  _InfoRow(
                    icon: Icons.favorite_border,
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
                    icon: Icons.directions_bus_outlined,
                    title: L10n.transport,
                    value: TravelOptions.moveNames(d.far, d.near).take(2).join(', '),
                    placeholder: _isNew ? _fromProfile('move') : L10n.notChosen,
                    error: _errors[_Field.transport],
                    last: true,
                    onTap: _openMove,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          boxShadow: AppShadows.sheet,
        ),
        child: SafeArea(
          top: false,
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
                AppButton(
                  label: L10n.saveChanges,
                  block: true,
                  busy: _saving,
                  onPressed: _ok && patch != null ? _saveOnly : null,
                )
              else
                AppButton(
                  label: L10n.homePlan,
                  icon: Icons.auto_awesome,
                  block: true,
                  busy: _busy && _action == _Action.plan,
                  onPressed: _ok ? _startPlanning : null,
                ),
              if (onlySave)
                const SizedBox.shrink()
              else if (_isNew)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: AppButton(
                    label: L10n.saveForLater,
                    variant: AppButtonVariant.text,
                    block: true,
                    busy: _submitting && _action == _Action.save,
                    onPressed: _ok ? _saveOnly : null,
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
                    onPressed: (_isServer ? _ok && patch != null : _changed) ? _saveOnly : null,
                  ),
                ),
            ],
          ),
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

class _DestinationRail extends StatelessWidget {
  const _DestinationRail({required this.destinations, required this.onTap});

  final List<Destination> destinations;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final one = destinations.length < 2;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: SizedBox(
        height: one ? 128 : 148,
        child: ListView(
          scrollDirection: Axis.horizontal,
          children: [
            for (var i = 0; i < destinations.length; i++)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: _DestinationCard(destination: destinations[i], index: i, showIndex: !one, onTap: onTap),
              ),
            if (destinations.length < 5)
              _AddDestination(onTap: onTap, hasAny: destinations.isNotEmpty),
          ],
        ),
      ),
    );
  }
}

class _DestinationCard extends StatelessWidget {
  const _DestinationCard({required this.destination, required this.index, required this.showIndex, required this.onTap});

  final Destination destination;
  final int index;
  final bool showIndex;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final photo = DestinationCatalog.coverFor(destination.name);
    return Semantics(
      button: true,
      label: 'Điểm đến ${index + 1}: ${destination.name}',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: SizedBox(
          width: 124,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (photo != null)
                  PlacePhoto(name: photo)
                else
                  ColoredBox(color: AppColors.surfaceVariant, child: Center(child: Icon(Icons.place_outlined, color: AppColors.primary))),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(10, 24, 10, 10),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [AppOverlay.transparent, AppColors.textPrimary.withValues(alpha: 0.72)],
                      ),
                    ),
                    child: Text(
                      destination.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.label.copyWith(color: AppColors.onPrimary, fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
                if (showIndex)
                  Positioned(
                    left: 8,
                    top: 8,
                    child: Container(
                      width: 22,
                      height: 22,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                      child: Text('${index + 1}', style: AppTypography.captionSm.copyWith(fontWeight: FontWeight.w700, color: AppColors.onPrimary)),
                    ),
                  ),
              ],
            ),
          ),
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
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Container(
        width: 124,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add, color: AppColors.primary),
            const SizedBox(height: 4),
            Text(hasAny ? L10n.addDestination : L10n.chooseDestination, textAlign: TextAlign.center, style: AppTypography.bodySm.copyWith(fontWeight: FontWeight.w600)),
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
      padding: const EdgeInsets.only(top: AppSpace.s2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTypography.bodySm.copyWith(fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
          const SizedBox(height: AppSpace.s1),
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

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.title,
    required this.value,
    required this.onTap,
    this.placeholder,
    this.trailing,
    this.error,
    this.last = false,
  });

  final IconData icon;
  final String title;
  final String value;
  final String? placeholder;
  final String? trailing;

  /// Lỗi theo trường từ máy chủ, hiện ngay dưới giá trị của dòng (TASK-025 §6).
  final String? error;
  final VoidCallback onTap;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final has = value.isNotEmpty;
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 60),
        padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
        decoration: BoxDecoration(
          border: last ? null : Border(bottom: BorderSide(color: AppColors.border)),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.textSecondary, size: 22),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(title, style: AppTypography.captionSm.copyWith(color: AppColors.textSecondary)),
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          has ? value : (placeholder ?? ''),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.body.copyWith(
                            fontWeight: has ? FontWeight.w600 : FontWeight.w400,
                            color: has ? AppColors.textPrimary : AppColors.textMuted,
                          ),
                        ),
                      ),
                      if (trailing != null)
                        Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: Text(trailing!, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
                        ),
                    ],
                  ),
                  if (error != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: _FieldError(error!),
                    ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }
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
    return _InfoRow(icon: Icons.route, title: L10n.destinationOrder, value: '${L10n.travelTime} $total', onTap: onTap);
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
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text(L10n.whereTitle)),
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
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: AppColors.surface,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  borderSide: BorderSide(color: AppColors.border),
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
                    leading: Container(
                      width: 20,
                      height: 20,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                      child: Text('${i + 1}', style: AppTypography.micro.copyWith(color: AppColors.onPrimary, fontWeight: FontWeight.w700)),
                    ),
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
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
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
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.search_off, size: 48, color: AppColors.textSecondary),
              const SizedBox(height: 12),
              Text(L10n.noPlace, style: AppTypography.titleMd),
              const SizedBox(height: 4),
              Text(L10n.noPlaceHint, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
            ],
          ),
        )
      : ListView.separated(
          itemCount: results.length,
          separatorBuilder: (_, _) => const Divider(indent: 72, endIndent: 16),
          itemBuilder: (_, i) {
            final d = results[i];
            final at = _picked.indexOf(d);
            return ListTile(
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
              leading: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(color: AppColors.surfaceVariant, borderRadius: BorderRadius.circular(AppRadius.md)),
                child: Icon(Icons.place_outlined, color: AppColors.primary),
              ),
              title: Text(d.name, style: AppTypography.titleMd),
              // Danh mục máy chủ không có tỉnh thành (contract §3.1): ẩn dòng phụ, không bịa chữ (A1).
              subtitle: d.province.isEmpty
                  ? null
                  : Text(d.province == d.name ? 'Việt Nam' : d.province, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
              trailing: at < 0
                  ? null
                  : Container(
                      width: 24,
                      height: 24,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                      child: Text('${at + 1}', style: AppTypography.captionSm.copyWith(color: AppColors.onPrimary, fontWeight: FontWeight.w700)),
                    ),
              selected: at >= 0,
              selectedTileColor: AppColors.surfaceVariant.withValues(alpha: 0.4),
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
    String total(int? value) => order.loading ? L10n.orderCalculating : travelTimeText(value);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text(L10n.orderTitle)),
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
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(color: AppColors.surfaceVariant, borderRadius: BorderRadius.circular(AppRadius.md)),
              child: Row(
                children: [
                  _seg(L10n.orderCurrent, total(order.inputMinutes), 0),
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
                          // Contract chỉ trả tổng nên không ghi thời gian từng chặng (§13).
                          Padding(
                            padding: const EdgeInsets.only(left: 44),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: ExcludeSemantics(
                                child: Icon(Icons.arrow_downward, size: 16, color: AppColors.textSecondary),
                              ),
                            ),
                          ),
                        Container(
                          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(AppRadius.md)),
                          child: Row(
                            children: [
                              Container(
                                width: 24,
                                height: 24,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(color: AppColors.surfaceVariant, shape: BoxShape.circle),
                                child: Text('${i + 1}', style: AppTypography.captionSm.copyWith(fontWeight: FontWeight.w700, color: AppColors.primary)),
                              ),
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
                      if (minutes != null)
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Text(_estimate, style: AppTypography.captionSm.copyWith(color: AppColors.textSecondary)),
                        ),
                    ],
                  ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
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
            Icon(Icons.route, size: 48, color: AppColors.textSecondary),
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
      child: Material(
        color: on ? AppColors.surface : AppOverlay.transparent,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: InkWell(
          onTap: () => setState(() => _ai = i == 1),
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Column(
              children: [
                Text(label, style: AppTypography.captionSm.copyWith(fontWeight: on ? FontWeight.w700 : FontWeight.w500, color: on ? AppColors.primary : AppColors.textSecondary)),
                Text(sub, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
              ],
            ),
          ),
        ),
      ),
    );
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
  late final _controller = TextEditingController(text: widget.initial == null ? '' : '${widget.initial}');

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final insets = MediaQuery.viewInsetsOf(context).bottom;
    final height = MediaQuery.sizeOf(context).height;
    return Padding(
      padding: EdgeInsets.only(bottom: insets),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: (height - insets) * 0.85),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s2, AppSpace.s4, 0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: Text(L10n.budgetWholeTrip, style: AppTypography.titleMd)),
                  IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
                ],
              ),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextField(
                        controller: _controller,
                        keyboardType: TextInputType.number,
                        autofocus: true,
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.payments_outlined),
                          suffixText: L10n.currencySuffix,
                          hintText: L10n.enterAmount,
                        ),
                      ),
                      const SizedBox(height: AppSpace.s3),
                      Wrap(
                        spacing: AppSpace.s2,
                        runSpacing: AppSpace.s2,
                        children: [
                          for (final m in [1, 3, 5, 10, 20])
                            ActionChip(
                              label: Text(L10n.millionShortcut(m)),
                              onPressed: () => _controller.text = '${m * 1000000}',
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpace.s3),
                  child: AppButton(
                    label: L10n.done,
                    block: true,
                    onPressed: () {
                      final n = int.tryParse(_controller.text.replaceAll(RegExp(r'\D'), ''));
                      if (n != null && n > 0) Navigator.pop(context, n);
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
