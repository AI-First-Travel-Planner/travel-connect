import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/l10n_context.dart';
import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../../../core/shared/community/domain/community_models.dart';
import '../../../core/shared/community/presentation/community_widgets.dart';
import '../../../core/shared/community/state/community_providers.dart';
import '../../../core/shared/community/state/shared_post_revision.dart';
import '../../../core/widgets/app_widgets.dart';
import '../state/checkin_form_controller.dart';
import '../state/checkin_photos_controller.dart';
import '../state/checkin_places_controller.dart';
import 'checkin_form_screen.dart';
import 'checkin_photos_screen.dart';
import 'checkin_place_screen.dart';

/// Luồng check-in RD-50: ảnh, nơi, viết bài (TASK-192). Màn này là bước ảnh, hai bước sau đẩy lên trên; đăng xong thì
/// đóng cả luồng và trả [CheckinPosted].
class CheckinFlow extends ConsumerStatefulWidget {
  const CheckinFlow({super.key, required this.canPostPublicly});

  /// Bản này có mức "Công khai" không (`community-api.md` §1.3).
  final bool canPostPublicly;

  @override
  ConsumerState<CheckinFlow> createState() => _CheckinFlowState();
}

class _CheckinFlowState extends ConsumerState<CheckinFlow> {
  late final _session = CheckinPhotoSession(
    caption: (place: null, day: vietnamToday(ref.read(checkinClockProvider)())),
  );
  final _story = StoryEditingController();
  late final _form = checkinFormControllerProvider(_session);
  late final _navigator = Navigator.of(context);
  late final _route = ModalRoute.of(context)!;
  final _subscriptions = <ProviderSubscription<Object?>>[];

  @override
  void initState() {
    super.initState();
    _story.addListener(() => ref.read(_form.notifier).setStory(_story.markdown));
    // Nghe qua container: `ref` của màn bị che thì tạm dừng.
    final container = ProviderScope.containerOf(context, listen: false);
    _subscriptions.addAll([
      // Giữ nội dung đã nhập khi quay lại bước trước.
      container.listen(_form, (_, _) {}),
      // Hết phiên thì bài của người trước cũng bỏ.
      container.listen(checkinRepositoryProvider, (_, _) => _finish()),
    ]);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Lấy sẵn khi còn trong cây.
    _navigator;
    _route;
  }

  @override
  void dispose() {
    for (final subscription in _subscriptions) {
      subscription.close();
    }
    _story.dispose();
    super.dispose();
  }

  void _finish([CheckinPosted? posted]) {
    if (!mounted || !_route.isActive) return;
    ScaffoldMessenger.of(context).removeCurrentSnackBar();
    _backToPhotos();
    _navigator.pop(posted);
  }

  void _backToPhotos() => _navigator.popUntil((route) => route == _route);

  void _next() {
    if (!_route.isCurrent) return;
    _openPlace();
    if (ref.read(_form).place != null) _openForm();
  }

  void _openPlace() {
    late final MaterialPageRoute<void> route;
    route = MaterialPageRoute<void>(
      builder: (_) => CheckinPlaceScreen(
        session: _session,
        onPick: (place, location) {
          if (!route.isCurrent) return;
          ref.read(_form.notifier).setPlace(place, location);
          _openForm();
        },
      ),
    );
    _navigator.push(route);
  }

  void _openForm() => _navigator.push(
    MaterialPageRoute<void>(
      builder: (_) => CheckinFormScreen(
        session: _session,
        story: _story,
        canPostPublicly: widget.canPostPublicly,
        onChangePlace: _navigator.pop,
        onEditPhotos: _backToPhotos,
        onClose: _finish,
        onPosted: _finish,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => CheckinPhotosScreen(
    session: _session,
    onNext: _next,
    hasOtherInput: () => ref.read(_form).place != null,
  );
}

/// Sửa bài check-in của mình (RD-50p, TASK-193): màn viết bài với nội dung đang có, "Sửa ảnh" đẩy màn ảnh lên trên.
/// Đóng thì trả `Ok` khi đã lưu, `Err` khi bài không còn, `null` khi bỏ dở.
class CheckinEditFlow extends ConsumerStatefulWidget {
  const CheckinEditFlow({super.key, required this.post, required this.canPostPublicly});

  final CheckinPost post;
  final bool canPostPublicly;

  @override
  ConsumerState<CheckinEditFlow> createState() => _CheckinEditFlowState();
}

class _CheckinEditFlowState extends ConsumerState<CheckinEditFlow> {
  late StoryEditingController _story;
  late CheckinEditSession _session;
  late final _navigator = Navigator.of(context);
  late final _route = ModalRoute.of(context)!;
  late final ProviderSubscription<Object?> _login;
  bool _isReloading = false;

  @override
  void initState() {
    super.initState();
    _load(widget.post);
    // Hết phiên thì bài của người trước cũng bỏ. Nghe qua container: `ref` của màn bị che thì tạm dừng.
    _login = ProviderScope.containerOf(context, listen: false).listen(checkinRepositoryProvider, (_, _) => _finish());
  }

  void _load(CheckinPost post) {
    final story = _story = StoryEditingController.fromMarkdown(post.caption ?? '');
    final session = _session = CheckinEditSession(post: post, story: story.markdown);
    story.addListener(() => ref.read(checkinFormControllerProvider(session).notifier).setStory(story.markdown));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Lấy sẵn khi còn trong cây.
    _navigator;
    _route;
  }

  @override
  void dispose() {
    _login.close();
    _story.dispose();
    super.dispose();
  }

  void _finish([Result<void>? result]) {
    if (!mounted || !_route.isActive) return;
    ScaffoldMessenger.of(context).removeCurrentSnackBar();
    _navigator
      ..popUntil((route) => route == _route)
      ..pop(result);
  }

  Future<void> _editPhotos() async {
    late final MaterialPageRoute<bool> route;
    route = MaterialPageRoute<bool>(
      builder: (_) => CheckinPhotosScreen(
        session: _session,
        discardTitle: context.l10n.checkinEditDiscardTitle,
        onNext: () {
          if (route.isCurrent) _navigator.pop(true);
        },
      ),
    );
    final isKept = await _navigator.push(route) ?? false;
    // Đóng màn ảnh khi ảnh đã đổi là đã đồng ý bỏ các thay đổi.
    if (!isKept && mounted && ref.read(checkinPhotosControllerProvider(_session).notifier).isChanged) _finish();
  }

  /// Thay nội dung đang sửa bằng bản mới nhất (§6.6). Đọc chưa được thì giữ nguyên.
  Future<void> _reload() async {
    final l10n = context.l10n;
    final isLeaving = await showAppDialog(
      context: context,
      title: l10n.checkinEditDiscardTitle,
      message: l10n.checkinDiscardBody,
      cancel: l10n.checkinDiscardStay,
      confirm: l10n.checkinDiscardLeave,
      destructive: true,
    );
    if (isLeaving != true || !mounted) return;
    setState(() => _isReloading = true);
    final latest = await ref.read(feedRepositoryProvider).fetchPost(widget.post.id);
    // Đã bỏ sửa thì màn còn `mounted` trong lúc trượt ra; `popUntil` khi đó đóng hết mọi màn.
    if (!mounted || !_route.isActive) return;
    // Bấm quay lại lúc đang chờ thì còn hộp thoại hỏi bỏ nội dung cũ, nay đã thay.
    if (latest is Ok<FeedPost>) _navigator.popUntil((route) => route == _route);
    final before = _story;
    setState(() {
      _isReloading = false;
      if (latest case Ok(value: final CheckinPost post)) _load(post);
    });
    if (!identical(before, _story)) WidgetsBinding.instance.addPostFrameCallback((_) => before.dispose());
    switch (latest) {
      case Ok():
        ref.read(sharedPostRevisionProvider.notifier).bump();
      case Err(failure: final ApiFailure failure) when failure.code == 'COMMUNITY_POST_NOT_FOUND':
        ref.read(sharedPostRevisionProvider.notifier).bump();
        _finish(Err(failure));
      case Err(:final failure):
        showCommunitySnack(
          context,
          failure is OfflineFailure ? l10n.checkinEditOffline : failure.displayMessage ?? l10n.stateErrorMessage,
        );
    }
  }

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      CheckinFormScreen(
        key: ObjectKey(_session),
        session: _session,
        story: _story,
        canPostPublicly: widget.canPostPublicly || _session.post.visibility == PostVisibility.public,
        onEditPhotos: _editPhotos,
        onClose: _finish,
        onPosted: (_) => _finish(const Ok(null)),
        onReload: _reload,
        onGone: (failure) => _finish(Err(failure)),
      ),
      if (_isReloading) ...[
        const ModalBarrier(dismissible: false),
        const Center(child: CircularProgressIndicator()),
      ],
    ],
  );
}
