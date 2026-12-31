import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/l10n_context.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../../../core/shared/community/state/community_providers.dart';
import '../../../core/shared/community/state/shared_post_revision.dart';
import '../../../core/shared/trip_list/domain/trip_manage.dart';
import '../../../core/widgets/state_view.dart';
import '../domain/trip_share.dart';
import '../state/my_post_provider.dart';
import '../state/trip_share_controller.dart';
import 'publish_post_screen.dart';
import 'share_trip_sheet.dart';

const _tripGone = ApiFailure(code: 'TRIP_NOT_FOUND');

bool _isTripGone(Object? error) => error is ApiFailure && error.code == _tripGone.code;

/// "Ai xem được" trên bài của mình ở Khám phá (TASK-179): tra ra chuyến rồi hiện tấm Chia sẻ chuyến đi (RD-14).
Future<void> showMyPostAudience(
  BuildContext context, {
  required LocalTripSource source,
  required String sharedTripId,
}) async {
  final feed = _Feed.of(context);
  final post = (source: source, sharedTripId: sharedTripId, opening: Object());
  final exit = await showFramedShareSheet<ShareSheetExit>(context, (_) => _AudienceFrame(post: post));
  if (exit == ShareSheetExit.tripGone) feed.reportFailure(_tripGone);
}

/// "Mở lịch trình" trên bài của mình ở RD-10 (TASK-236): tra ra chuyến trong một khung màn, xong thì hiện màn
/// [screenOf] ngay trong khung đó. Xong khi khung đã đóng.
Future<void> openMyPostTrip(
  BuildContext context, {
  required LocalTripSource source,
  required String sharedTripId,
  required Widget Function(TripSummary trip) screenOf,
}) async {
  final feed = _Feed.of(context);
  final post = (source: source, sharedTripId: sharedTripId, opening: Object());
  // Màn của chuyến tự đóng với giá trị của nó, nên không ràng kiểu ở đây.
  final exit = await Navigator.of(context).push(
    MaterialPageRoute<Object?>(builder: (_) => _TripFrame(post: post, screenOf: screenOf)),
  );
  if (exit == ShareSheetExit.tripGone) feed.reportFailure(_tripGone);
}

/// "Sửa bài đăng" trên bài của mình ở Khám phá (TASK-179): tra ra chuyến rồi hiện màn Sửa bài đăng, báo kết quả ở bảng
/// tin. Không có tấm Chia sẻ ở dưới, nên ở đây giữ trạng thái chia sẻ của chuyến tới khi hết Hoàn tác.
Future<void> openMyPostEditor(
  BuildContext context, {
  required LocalTripSource source,
  required String sharedTripId,
}) async {
  final feed = _Feed.of(context);
  final post = (source: source, sharedTripId: sharedTripId, opening: Object());
  TripShare? previous;
  ProviderSubscription<Object?>? hold;
  try {
    final result = await await Navigator.of(context).push(
      MaterialPageRoute<Future<Result<TripShare>?>>(
        fullscreenDialog: true,
        builder: (_) => _EditorFrame(
          post: post,
          onReady: (share) {
            previous = share;
            hold = feed.container.listen(tripShareControllerProvider(share.tripId), (_, _) {});
          },
        ),
      ),
    );
    switch (result) {
      case null:
        return;
      case Err(:final failure):
        feed.reportFailure(failure);
      case Ok():
        final before = previous!;
        Future<void>? undoing;
        await feed.snack(
          before.level == ShareLevel.public ? L10n.sharePostSaved : L10n.sharePosted,
          onUndo: () => undoing = _undo(feed, before),
        );
        await undoing;
    }
  } finally {
    hold?.close();
  }
}

Future<void> _undo(_Feed feed, TripShare before) async {
  final controller = feed.container.read(tripShareControllerProvider(before.tripId).notifier);
  if (await controller.restorePost(before) case Err(:final failure)) feed.reportFailure(failure);
}

/// Chỗ đã mở, để báo kết quả khi thẻ bài có thể đã rời cây. Hết phiên thì không báo gì.
class _Feed {
  _Feed.of(BuildContext context)
    : _host = Navigator.of(context).context,
      container = ProviderScope.containerOf(context, listen: false) {
    _session = container.read(communitySessionProvider);
  }

  final BuildContext _host;
  final ProviderContainer container;
  late final Object _session;

  bool get _active => _host.mounted && identical(container.read(communitySessionProvider), _session);

  /// Xong khi snackbar đóng.
  Future<void> snack(String message, {VoidCallback? onUndo}) async {
    if (!_active) return;
    final messenger = ScaffoldMessenger.of(_host)..hideCurrentSnackBar();
    await messenger
        .showSnackBar(
          SnackBar(
            content: Text(message),
            persist: false,
            action: onUndo == null ? null : SnackBarAction(label: L10n.undo, onPressed: onUndo),
          ),
        )
        .closed;
  }

  void reportFailure(Failure failure) {
    if (!_active) return;
    // Bài đang hiện là bài cũ: bảng tin đọc lại để bỏ bài đó.
    if (_isTripGone(failure)) container.read(sharedPostRevisionProvider.notifier).bump();
    snack(switch (failure) {
      ApiFailure(code: 'TRIP_NOT_FOUND') => _host.l10n.tripNotFound,
      ApiFailure(code: 'COMMUNITY_TRIP_NOT_SHAREABLE') => L10n.shareNoSchedule,
      _ => shareFailureText(_host, failure),
    });
  }
}

/// Tra xong mà không còn chuyến ứng với bài.
bool _isMissing(AsyncValue<TripSummary?> trip) =>
    !trip.isLoading && (_isTripGone(trip.error) || (trip.hasValue && !trip.hasError && trip.value == null));

/// Khung đang đóng (người dùng đóng, hoặc hết phiên) thì đứng yên ở nội dung cuối: kết quả về lúc này bị bỏ, không
/// hiện nội dung mới, không đóng nhầm màn dưới (TASK-179 §6 luật 9).
mixin _FrozenWhenClosing<W extends ConsumerStatefulWidget> on ConsumerState<W> {
  Widget? _last;

  bool get closing => !(ModalRoute.of(context)?.isActive ?? false);

  Widget content();

  @override
  Widget build(BuildContext context) => _last = (closing ? _last : null) ?? content();
}

/// Tra ra chuyến trong khung tấm, xong thì thành tấm Chia sẻ.
class _AudienceFrame extends ConsumerStatefulWidget {
  const _AudienceFrame({required this.post});

  final MyPostKey post;

  @override
  ConsumerState<_AudienceFrame> createState() => _AudienceFrameState();
}

class _AudienceFrameState extends ConsumerState<_AudienceFrame> with _FrozenWhenClosing {
  @override
  Widget content() {
    final provider = myPostTripProvider(widget.post);
    ref.listen(provider, (_, next) {
      if (_isMissing(next) && !closing) Navigator.of(context).pop(ShareSheetExit.tripGone);
    });
    final trip = ref.watch(provider);
    if (trip.isLoading || _isMissing(trip)) return const ShareSheetPlaceholder(child: StateView.loading());
    if (trip.hasError) {
      return ShareSheetPlaceholder(
        child: StateView.failure(trip.error!, onRetry: () => ref.invalidate(provider)),
      );
    }
    return ShareTripSheet(trip: trip.requireValue!);
  }
}

/// Tra ra chuyến trong khung màn, xong thì thành màn của chuyến đó.
class _TripFrame extends ConsumerStatefulWidget {
  const _TripFrame({required this.post, required this.screenOf});

  final MyPostKey post;
  final Widget Function(TripSummary trip) screenOf;

  @override
  ConsumerState<_TripFrame> createState() => _TripFrameState();
}

class _TripFrameState extends ConsumerState<_TripFrame> with _FrozenWhenClosing {
  /// Có rồi thì giữ nguyên, màn này tự đọc và tự cập nhật.
  Widget? _screen;

  @override
  Widget content() {
    if (_screen case final screen?) return screen;

    final provider = myPostTripProvider(widget.post);
    ref.listen(provider, (_, next) {
      if (_isMissing(next) && !closing) Navigator.of(context).pop(ShareSheetExit.tripGone);
    });
    final trip = ref.watch(provider);
    if (trip.isLoading || _isMissing(trip)) return _frame(const StateView.loading());
    if (trip.hasError) return _frame(StateView.failure(trip.error!, onRetry: () => ref.invalidate(provider)));
    return _screen = widget.screenOf(trip.requireValue!);
  }

  Widget _frame(Widget body) => Scaffold(
    appBar: AppBar(title: const Text(L10n.tabsItinerary)),
    body: SafeArea(child: body),
  );
}

/// Tra ra chuyến và mức xem trong khung màn, xong thì thành màn Sửa bài đăng.
class _EditorFrame extends ConsumerStatefulWidget {
  const _EditorFrame({required this.post, required this.onReady});

  final MyPostKey post;

  /// Gọi một lần với trạng thái chia sẻ trước khi sửa, ngay trước khi màn sửa hiện ra.
  final ValueChanged<TripShare> onReady;

  @override
  ConsumerState<_EditorFrame> createState() => _EditorFrameState();
}

class _EditorFrameState extends ConsumerState<_EditorFrame> with _FrozenWhenClosing {
  /// Có rồi thì giữ nguyên: lưu xong mức đổi, màn sửa không được đổi theo.
  PublishPostScreen? _editor;

  void _closeAsGone() {
    if (!closing) Navigator.of(context).pop(Future<Result<TripShare>?>.value(const Err(_tripGone)));
  }

  @override
  Widget content() {
    if (_editor case final editor?) return editor;

    final tripProvider = myPostTripProvider(widget.post);
    ref.listen(tripProvider, (_, next) {
      if (_isMissing(next)) _closeAsGone();
    });
    final found = ref.watch(tripProvider);
    if (found.isLoading || _isMissing(found)) return _frame(const StateView.loading());
    if (found.hasError) {
      return _frame(StateView.failure(found.error!, onRetry: () => ref.invalidate(tripProvider)));
    }

    final trip = found.requireValue!;
    final shareProvider = tripShareControllerProvider(trip.id);
    ref.listen(shareProvider, (_, next) {
      if (!next.isLoading && _isTripGone(next.error)) _closeAsGone();
    });
    final state = ref.watch(shareProvider);
    // Lượt Hoàn tác của lần sửa trước còn đang ghi thì chờ, để điền sẵn đúng bản mới nhất.
    if (state.isLoading || _isTripGone(state.error) || (state.value?.writing ?? false)) {
      return _frame(const StateView.loading());
    }
    // Mức app chưa biết: bấm Đăng sẽ ghi đè mức đó nên không mở màn sửa (TASK-179 §6 luật 12).
    if (state.hasError || !state.requireValue.share.levelKnown) {
      return _frame(
        StateView.failure(state.error ?? const ServerFailure(), onRetry: () => ref.invalidate(shareProvider)),
      );
    }
    final share = state.requireValue.share;
    widget.onReady(share);
    return _editor = PublishPostScreen(trip: trip, share: share);
  }

  Widget _frame(Widget body) => Scaffold(
    appBar: AppBar(
      leading: IconButton(
        tooltip: L10n.close,
        onPressed: () => Navigator.of(context).maybePop(),
        icon: const Icon(Icons.close),
      ),
      title: const Text(L10n.sharePostEditTitle),
    ),
    body: SafeArea(child: body),
  );
}
