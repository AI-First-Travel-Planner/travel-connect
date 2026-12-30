import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/location/location_service.dart';
import '../../../core/result/result.dart';
import '../domain/checkin_repository.dart';

final checkinRepositoryProvider = Provider<CheckinRepository>(
  (ref) => throw UnimplementedError('Gắn CheckinRepository ở data_overrides.dart'),
);

/// [unreadable]: có quyền mà không đọc được toạ độ.
enum CheckinLocationStatus { checking, off, unreadable, approximate, precise }

class CheckinPlacesState {
  const CheckinPlacesState({
    this.query = '',
    this.locationStatus = CheckinLocationStatus.checking,
    this.location,
    this.needsSettings = false,
    this.suggestions = const AsyncLoading(),
    this.results,
  });

  /// Chữ trong ô, đã bỏ khoảng trắng hai đầu.
  final String query;
  final CheckinLocationStatus locationStatus;

  /// Toạ độ vừa đọc, chỉ ở bộ nhớ (AC-T191-6).
  final GeoPoint? location;

  /// Đã xin nâng mức mà vẫn gần đúng: Android có thể không hỏi nữa, phải vào Cài đặt.
  final bool needsSettings;
  final AsyncValue<CheckinSuggestions> suggestions;

  /// `null`: chưa đủ chữ để tìm, hiện gợi ý. Đang tải gồm cả lúc chờ dừng gõ.
  final AsyncValue<List<CheckinPlace>>? results;

  CheckinPlacesState _with({
    CheckinLocationStatus? locationStatus,
    GeoPoint? Function()? location,
    bool? needsSettings,
    AsyncValue<CheckinSuggestions>? suggestions,
    AsyncValue<List<CheckinPlace>>? results,
  }) => CheckinPlacesState(
    query: query,
    locationStatus: locationStatus ?? this.locationStatus,
    location: location == null ? this.location : location(),
    needsSettings: needsSettings ?? this.needsSettings,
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

  late CheckinRepository _repository;
  late LocationService _location;
  Timer? _debounce;

  /// Tăng mỗi lần tải lại gợi ý, mỗi lần đổi chữ hoặc tìm, để kết quả cũ về muộn bị bỏ.
  int _load = 0;
  int _search = 0;

  /// Mức vị trí mà gợi ý đang theo; `null` khi chưa đọc lần nào.
  CheckinLocationStatus? _level;
  bool _requesting = false;

  @override
  CheckinPlacesState build() {
    _repository = ref.watch(checkinRepositoryProvider);
    _location = ref.watch(locationServiceProvider);
    ref.onDispose(() => _debounce?.cancel());
    _load++;
    _search++;
    _level = null;
    Future.microtask(_syncLocation);
    return const CheckinPlacesState();
  }

  /// App vừa hiện lại: người dùng có thể đã đổi quyền trong Cài đặt.
  void appResumed() {
    // Hộp quyền bị huỷ giữa chừng thì plugin không trả lời lời xin đang chờ.
    _requesting = false;
    unawaited(_syncLocation());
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
    final access = await requestLocation();
    if (!ref.mounted || _level != CheckinLocationStatus.approximate) return access;
    state = state._with(needsSettings: true);
    return null;
  }

  /// Đọc lại vị trí khi lần trước không đọc được.
  void readLocationAgain() => unawaited(_syncLocation(force: true));

  Future<bool> openSettings() => _location.openAppSettings();

  void retrySuggestions() => unawaited(_loadSuggestions(++_load));

  void retrySearch() => unawaited(_runSearch());

  /// Chữ trong ô vừa đổi: dừng gõ 300 ms mới tìm.
  void setText(String text) {
    final query = text.trim();
    if (query == state.query) return;
    _debounce?.cancel();
    _search++;
    final canSearch = query.length >= _minQueryLength;
    state = CheckinPlacesState(
      query: query,
      locationStatus: state.locationStatus,
      location: state.location,
      needsSettings: state.needsSettings,
      suggestions: state.suggestions,
      results: canSearch ? const AsyncLoading() : null,
    );
    if (canSearch) _debounce = Timer(_typingPause, retrySearch);
  }

  /// Đọc quyền và mức, chỉ tải lại khi có gì đổi: hộp quyền đóng và app hiện lại thường đến cùng lúc.
  Future<void> _syncLocation({bool force = false}) async {
    if (!ref.mounted) return;
    final location = _location;
    final level = await location.check() != LocationAccess.granted
        ? CheckinLocationStatus.off
        : await location.isPrecise()
        ? CheckinLocationStatus.precise
        : CheckinLocationStatus.approximate;
    if (!ref.mounted || (level == _level && !force)) return;
    _level = level;
    unawaited(_reload(level));
  }

  Future<void> _reload(CheckinLocationStatus level) async {
    final load = ++_load;
    final before = state.location;
    final isOff = level == CheckinLocationStatus.off;
    state = state._with(
      locationStatus: isOff ? level : CheckinLocationStatus.checking,
      needsSettings: false,
      suggestions: const AsyncLoading(),
    );
    final point = isOff ? null : await _location.current(precision: LocationPrecision.high);
    if (!ref.mounted || load != _load) return;
    state = state._with(
      locationStatus: point == null && !isOff ? CheckinLocationStatus.unreadable : level,
      location: () => point,
    );
    // Kết quả đang có tính theo vị trí cũ. Chữ còn đang gõ thì lượt tìm sắp tới tự dùng vị trí mới.
    final hasMoved = (point?.lat, point?.lng) != (before?.lat, before?.lng);
    if (hasMoved && state.results != null && !(_debounce?.isActive ?? false)) unawaited(_runSearch(quiet: true));
    await _loadSuggestions(load);
  }

  Future<void> _loadSuggestions(int load) async {
    state = state._with(suggestions: const AsyncLoading());
    final result = await _repository.suggestPlaces(near: state.location);
    if (!ref.mounted || load != _load) return;
    state = state._with(
      suggestions: switch (result) {
        Ok(:final value) => AsyncData(_withoutRepeats(value)),
        Err(:final failure) => AsyncError(failure, StackTrace.current),
      },
    );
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
