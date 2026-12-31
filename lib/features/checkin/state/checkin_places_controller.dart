import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/location/location_consent.dart';
import '../../../core/location/location_service.dart';
import '../../../core/result/result.dart';
import '../domain/checkin_repository.dart';

final checkinRepositoryProvider = Provider<CheckinRepository>(
  (ref) => throw UnimplementedError('Gắn CheckinRepository ở data_overrides.dart'),
);

/// Giờ hiện tại; test ghi đè.
final checkinClockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// [unknown]: chưa biết app có được dùng vị trí không. [checking]: được dùng, đang đọc. [unreadable]: có quyền mà không
/// đọc được toạ độ.
enum CheckinLocationStatus { unknown, checking, off, unreadable, approximate, precise }

class CheckinPlacesState {
  const CheckinPlacesState({
    this.query = '',
    this.locationStatus = CheckinLocationStatus.unknown,
    this.location,
    this.isRefreshing = false,
    this.needsSettings = false,
    this.pickingId,
    this.suggestions = const AsyncLoading(),
    this.results,
  });

  /// Chữ trong ô, đã bỏ khoảng trắng hai đầu.
  final String query;
  final CheckinLocationStatus locationStatus;

  /// Toạ độ vừa đọc, chỉ ở bộ nhớ (AC-T191-6).
  final GeoPoint? location;

  /// Người dùng đã bấm "Đọc lại vị trí" và đang đợi. App tự đọc lại thì không bật.
  final bool isRefreshing;

  /// Đã xin nâng mức mà vẫn gần đúng: Android có thể không hỏi nữa, phải vào Cài đặt.
  final bool needsSettings;

  /// Nơi đã bấm trong lúc còn đọc vị trí, đang đợi để sang bước 3.
  final String? pickingId;
  final AsyncValue<CheckinSuggestions> suggestions;

  /// `null`: chưa đủ chữ để tìm, hiện gợi ý. Đang tải gồm cả lúc chờ dừng gõ.
  final AsyncValue<List<CheckinPlace>>? results;

  CheckinPlacesState _with({
    CheckinLocationStatus? locationStatus,
    GeoPoint? Function()? location,
    bool? isRefreshing,
    bool? needsSettings,
    String? Function()? pickingId,
    AsyncValue<CheckinSuggestions>? suggestions,
    AsyncValue<List<CheckinPlace>>? results,
  }) => CheckinPlacesState(
    query: query,
    locationStatus: locationStatus ?? this.locationStatus,
    location: location == null ? this.location : location(),
    isRefreshing: isRefreshing ?? this.isRefreshing,
    needsSettings: needsSettings ?? this.needsSettings,
    pickingId: pickingId == null ? this.pickingId : pickingId(),
    suggestions: suggestions ?? this.suggestions,
    results: results ?? this.results,
  );
}

/// Lỗi hiện kèm nút Thử lại nên không để Riverpod tự thử lại.
final checkinPlacesControllerProvider = NotifierProvider.autoDispose<CheckinPlacesController, CheckinPlacesState>(
  CheckinPlacesController.new,
  retry: (_, _) => null,
);

/// Nơi để check-in (RD-50 bước 2): vị trí, gợi ý, tìm theo tên.
class CheckinPlacesController extends Notifier<CheckinPlacesState> {
  static const _typingPause = Duration(milliseconds: 300);
  static const _minQueryLength = 2;

  /// Toạ độ cũ hơn mức này thì đọc lại khi app hiện lại: người dùng có thể đã sang nơi khác.
  static const _locationMaxAge = Duration(minutes: 2);

  /// Có toạ độ rồi thì đợi danh sách tối đa chừng này; quá thì vẫn cho chọn nơi, chưa biết khoảng cách.
  static const _reloadWait = Duration(seconds: 5);

  late CheckinRepository _repository;
  late LocationService _location;
  DateTime Function() get _now => ref.read(checkinClockProvider);
  Timer? _debounce;

  /// Tăng mỗi lần đọc vị trí, tải gợi ý, đổi chữ hoặc tìm, chọn nơi, để kết quả cũ về muộn bị bỏ. Hết phiên cũng tăng:
  /// Riverpod giữ nguyên đối tượng này qua các lần dựng lại nên `ref.mounted` không chặn được việc của phiên trước.
  int _read = 0;
  int _load = 0;
  int _search = 0;
  int _pick = 0;

  /// Có giá trị khi còn đang đọc vị trí ([_isLocating]) hoặc tải lại danh sách theo vị trí mới.
  Completer<void>? _reading;
  bool _isLocating = false;
  Timer? _reloadLimit;
  late DateTime _readAt;

  /// Mức vị trí mà gợi ý đang theo; `null` khi chưa đọc lần nào.
  CheckinLocationStatus? _level;
  bool _requesting = false;

  @override
  CheckinPlacesState build() {
    _repository = ref.watch(checkinRepositoryProvider);
    _location = ref.watch(locationServiceProvider);
    ref.onDispose(() {
      _debounce?.cancel();
      _reloadLimit?.cancel();
    });
    // "Ngừng dùng vị trí" ở Quyền riêng tư có hiệu lực ngay (§6.2).
    ref.listen(locationConsentProvider, (_, _) => unawaited(_syncLocation()));
    _read++;
    _load++;
    _search++;
    _pick++;
    _level = null;
    _requesting = false;
    _startReading();
    Future.microtask(() {
      if (ref.mounted) unawaited(_syncLocation());
    });
    return const CheckinPlacesState();
  }

  /// App vừa hiện lại: người dùng có thể đã đổi quyền trong Cài đặt.
  void appResumed() {
    // Hộp quyền bị huỷ giữa chừng thì plugin không trả lời lời xin đang chờ.
    _requesting = false;
    // Đánh dấu ngay, để nơi bấm trong lúc còn hỏi quyền cũng đợi toạ độ mới; lượt đọc dở từ trước thì bỏ.
    if (_level != null && _level != CheckinLocationStatus.off && _isOutdated) {
      _read++;
      _startReading();
    }
    unawaited(_syncLocation());
  }

  bool get _isOutdated => _now().difference(_readAt) >= _locationMaxAge;

  void _startReading() {
    _isLocating = true;
    _reloadLimit?.cancel();
    _reading ??= Completer<void>();
  }

  void _finishReading() {
    _reloadLimit?.cancel();
    _reading?.complete();
    _reading = null;
  }

  /// Mở hộp quyền của Android. Trả lý do chưa dùng được vị trí, `null` khi không có gì để báo.
  Future<LocationAccess?> requestLocation() async {
    if (_requesting) return null;
    _requesting = true;
    final access = await _location.request();
    if (!ref.mounted) return null;
    _requesting = false;
    await _syncLocation();
    return access == LocationAccess.granted ? null : access;
  }

  /// Xin nâng từ gần đúng lên chính xác. Người dùng từ chối nâng thì vẫn dùng mức gần đúng.
  Future<LocationAccess?> requestPrecise() async {
    if (_requesting) return null;
    final access = await requestLocation();
    if (!ref.mounted || _level != CheckinLocationStatus.approximate) return access;
    state = state._with(needsSettings: true);
    return null;
  }

  /// Đọc lại vị trí khi lần trước không đọc được. Trả như [requestLocation], không mở hộp quyền.
  Future<LocationAccess?> readLocationAgain() async {
    final access = await _syncLocation(force: true);
    return access == LocationAccess.granted ? null : access;
  }

  /// Nút "Đọc lại vị trí" trên bản đồ: đọc một lần, giữ những gì đang hiện tới khi có kết quả. Trả như [requestLocation].
  Future<LocationAccess?> refreshLocation() async {
    if (state.isRefreshing) return null;
    state = state._with(isRefreshing: true);
    final access = await _syncLocation(refresh: true);
    return access == LocationAccess.granted ? null : access;
  }

  /// Nơi vừa bấm, kèm khoảng cách và toạ độ mới nhất: còn đang đọc vị trí thì đợi, kẻo bài mất phần xác thực vị trí.
  /// `null` khi trong lúc đợi người dùng đã bấm nơi khác hoặc sửa chữ.
  Future<({CheckinPlace place, GeoPoint? location})?> pick(CheckinPlace place) async {
    final pick = ++_pick;
    var picked = place;
    if (_reading case final reading?) {
      state = state._with(pickingId: () => place.id);
      await reading.future;
      if (!ref.mounted || pick != _pick) return null;
      state = state._with(pickingId: () => null);
      final places = switch (state.results) {
        null => [...?state.suggestions.value?.today, ...?state.suggestions.value?.nearby],
        final results => results.value ?? const <CheckinPlace>[],
      };
      picked = places.firstWhere(
        (candidate) => candidate.id == place.id,
        // Nơi rời danh sách theo vị trí mới: khoảng cách cũ không còn đúng.
        orElse: place.withoutDistance,
      );
    }
    return (place: picked, location: state.location);
  }

  Future<bool> openSettings() => _location.openAppSettings();

  void retrySuggestions() => unawaited(_loadSuggestions());

  void retrySearch() => unawaited(_runSearch());

  /// Chữ trong ô vừa đổi: dừng gõ 300 ms mới tìm.
  void setText(String text) {
    final query = text.trim();
    if (query == state.query) return;
    _debounce?.cancel();
    _search++;
    _pick++;
    final canSearch = query.length >= _minQueryLength;
    // Đã có toạ độ thì lượt tìm sắp tới tự dùng, không cần đợi lượt tải của chữ cũ. Về lại gợi ý thì vẫn đợi.
    if (!_isLocating && canSearch) _finishReading();
    state = CheckinPlacesState(
      query: query,
      locationStatus: state.locationStatus,
      location: state.location,
      isRefreshing: state.isRefreshing,
      needsSettings: state.needsSettings,
      suggestions: state.suggestions,
      results: canSearch ? const AsyncLoading() : null,
    );
    if (canSearch) _debounce = Timer(_typingPause, retrySearch);
  }

  /// Đọc quyền và mức, chỉ tải lại khi có gì đổi: hộp quyền đóng, cờ "cho dùng vị trí" bật và app hiện lại thường đến
  /// cùng lúc. [refresh]: đọc lại dù không có gì đổi, vẫn giữ những gì đang hiện.
  Future<LocationAccess> _syncLocation({bool force = false, bool refresh = false}) async {
    final access = await _location.check();
    final level = access != LocationAccess.granted
        ? CheckinLocationStatus.off
        : await _location.isPrecise()
        ? CheckinLocationStatus.precise
        : CheckinLocationStatus.approximate;
    if (!ref.mounted) return access;
    if (level != _level || force) {
      _level = level;
      unawaited(_readLocation(level));
    } else if (level != CheckinLocationStatus.off && (refresh || _isOutdated)) {
      unawaited(_readLocation(level, quiet: true));
    }
    return access;
  }

  /// Đọc vị trí rồi tải lại theo vị trí mới. [quiet]: giữ những gì đang hiện trong lúc đọc.
  Future<void> _readLocation(CheckinLocationStatus level, {bool quiet = false}) async {
    final read = ++_read;
    _startReading();
    final before = state.location;
    final isOff = level == CheckinLocationStatus.off;
    _readAt = _now();
    if (!quiet) {
      _load++;
      state = state._with(
        locationStatus: isOff ? level : CheckinLocationStatus.checking,
        needsSettings: false,
        suggestions: const AsyncLoading(),
      );
    }
    final point = isOff ? null : await _location.current(precision: LocationPrecision.high);
    if (!ref.mounted || read != _read) return;
    _isLocating = false;
    state = state._with(
      locationStatus: point == null && !isOff ? CheckinLocationStatus.unreadable : level,
      location: () => point,
      isRefreshing: false,
    );
    final hasMoved = (point?.lat, point?.lng) != (before?.lat, before?.lng);
    if (hasMoved) _dropDistances();
    // Kết quả đang có tính theo vị trí cũ. Chữ còn đang gõ thì lượt tìm sắp tới tự dùng vị trí mới.
    final searching = hasMoved && state.results != null && !(_debounce?.isActive ?? false)
        ? _runSearch(quiet: true)
        : null;
    final loading = _loadSuggestions(quiet: quiet);
    // Chỉ đợi danh sách đang hiện, và chỉ khi khoảng cách trong đó đã cũ.
    if (hasMoved) {
      _reloadLimit = Timer(_reloadWait, _finishReading);
      await _shownList(loading, searching);
    }
    if (ref.mounted && read == _read) _finishReading();
  }

  Future<void> _shownList(Future<void> loading, Future<void>? searching) async {
    await searching;
    // Người dùng có thể đã xoá chữ trong lúc đợi: danh sách đang hiện thành gợi ý.
    if (ref.mounted && state.results == null) await loading;
  }

  void _dropDistances() {
    final suggestions = state.suggestions;
    final results = state.results;
    state = state._with(
      suggestions: suggestions is AsyncData<CheckinSuggestions>
          ? AsyncData(suggestions.value.withoutDistances())
          : null,
      results: results is AsyncData<List<CheckinPlace>>
          ? AsyncData([for (final place in results.value) place.withoutDistance()])
          : null,
    );
  }

  /// [quiet]: giữ danh sách đang hiện trong lúc tải lại, và cả khi tải lại bị lỗi.
  Future<void> _loadSuggestions({bool quiet = false}) async {
    final load = ++_load;
    if (!quiet || state.suggestions is! AsyncData) state = state._with(suggestions: const AsyncLoading());
    final result = await _repository.suggestPlaces(near: state.location);
    if (!ref.mounted || load != _load) return;
    if (result case Ok(:final value)) {
      state = state._with(suggestions: AsyncData(_withoutRepeats(value)));
    } else if (result case Err(:final failure) when !quiet || state.suggestions is! AsyncData) {
      state = state._with(suggestions: AsyncError(failure, StackTrace.current));
    }
  }

  static CheckinSuggestions _withoutRepeats(CheckinSuggestions all) {
    final today = {for (final place in all.today) place.id};
    return CheckinSuggestions(
      today: all.today,
      nearby: [
        for (final place in all.nearby)
          if (!today.contains(place.id)) place,
      ],
    );
  }

  /// [quiet]: giữ kết quả đang hiện trong lúc tìm lại, và cả khi tìm lại bị lỗi.
  Future<void> _runSearch({bool quiet = false}) async {
    _debounce?.cancel();
    final search = ++_search;
    if (!quiet || state.results is! AsyncData) state = state._with(results: const AsyncLoading());
    final result = await _repository.searchPlaces(state.query, near: state.location);
    if (!ref.mounted || search != _search) return;
    if (result case Err(:final failure)) {
      if (quiet && state.results is AsyncData) return;
      state = state._with(results: AsyncError(failure, StackTrace.current));
    } else if (result case Ok(:final value)) {
      state = state._with(results: AsyncData(value));
    }
  }
}
