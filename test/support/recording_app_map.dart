// Bản ghi lời gọi thay SDK bản đồ trong test (TASK-031). Chỉ dùng ở test/, không vào lib/.

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:travel_connect/core/map/app_map.dart';
import 'package:travel_connect/core/map/map_probe.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';

class RecordingMapController implements AppMapController {
  final List<List<MapLatLng>> fitAllCalls = [];
  final List<MapInsets> fitAllInsets = [];

  /// Vùng không bị che đã truyền cho từng lần hỏi `isVisible`, `ensureVisible` (TASK-143 TC-10).
  final List<MapInsets> isVisibleInsets = [];
  final List<MapInsets> ensureInsets = [];

  /// Kết quả trả về cho `isVisible`.
  bool visible = true;

  @override
  Future<void> fitAll(List<MapLatLng> points, MapInsets insets) async {
    fitAllCalls.add(points);
    fitAllInsets.add(insets);
  }

  @override
  Future<bool> isVisible(MapLatLng point, MapInsets insets) async {
    isVisibleInsets.add(insets);
    return visible;
  }

  @override
  Future<void> ensureVisible(MapLatLng point, MapInsets insets) async =>
      ensureInsets.add(insets);

  /// Tâm và mức phóng của từng lần `moveTo` (TASK-043).
  final List<(MapLatLng, double)> moves = [];

  @override
  Future<void> moveTo(MapLatLng center, double zoom) async => moves.add((center, zoom));

  /// Chụp nền cho video (TASK-044). Mặc định báo lỗi; test cần ảnh thì ghi đè.
  @override
  Future<Result<MapSnapshot>> capture(MapLatLng center, double zoom) async => const Err(UnsupportedFailure());
}

/// Thay `appMapBuilderProvider` và `mapKeyProbeProvider`. `mounts` đếm số lần dựng mới,
/// không đếm lần dựng lại widget.
class RecordingAppMap {
  RecordingAppMap({this.key = 'khoa-thu', MapKeyProber? prober})
    : prober = prober ?? ((_) async => MapKeyStatus.ok);

  final String key;
  final MapKeyProber prober;
  final RecordingMapController controller = RecordingMapController();
  final List<String> probedKeys = [];
  int mounts = 0;
  AppMapPlatformArgs? _args;

  List<Override> get overrides => [
    mapKeyProvider.overrideWithValue(key),
    mapKeyProbeProvider.overrideWithValue((k) {
      probedKeys.add(k);
      return prober(k);
    }),
    appMapBuilderProvider.overrideWithValue(_build),
  ];

  /// Tham số của mọi bản đồ đang dựng, theo thứ tự xuất hiện: màn xuất video dựng thêm một bản đồ (TASK-044).
  final List<AppMapPlatformArgs> mounted = [];

  /// Giả lập SDK báo nạp xong kiểu bản đồ.
  void styleLoaded() => _args!.onStyleLoaded(controller);

  AppMapPlatformArgs? get args => _args;

  Widget _build(BuildContext context, AppMapPlatformArgs args) {
    _args = args;
    return _RecordingView(
      onMount: () {
        mounts++;
        mounted.add(args);
      },
      args: args,
      onArgs: (a) => _args = a,
    );
  }
}

class _RecordingView extends StatefulWidget {
  const _RecordingView({
    required this.onMount,
    required this.args,
    required this.onArgs,
  });

  final VoidCallback onMount;
  final AppMapPlatformArgs args;
  final ValueChanged<AppMapPlatformArgs> onArgs;

  @override
  State<_RecordingView> createState() => _RecordingViewState();
}

class _RecordingViewState extends State<_RecordingView> {
  @override
  void initState() {
    super.initState();
    widget.onMount();
  }

  @override
  void didUpdateWidget(_RecordingView old) {
    super.didUpdateWidget(old);
    widget.onArgs(widget.args);
  }

  @override
  Widget build(BuildContext context) =>
      const SizedBox.expand(key: ValueKey('recording-map'));
}

/// Cho test điều khiển lúc kiểm khoá trả lời.
class PendingProbe {
  final List<Completer<MapKeyStatus>> _calls = [];

  int get calls => _calls.length;

  Future<MapKeyStatus> call(String key) {
    final c = Completer<MapKeyStatus>();
    _calls.add(c);
    return c.future;
  }

  void complete(MapKeyStatus status, {int index = -1}) {
    final i = index < 0 ? _calls.length - 1 : index;
    _calls[i].complete(status);
  }
}
