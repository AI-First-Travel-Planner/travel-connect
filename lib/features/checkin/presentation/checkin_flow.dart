import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
  final _session = CheckinPhotoSession();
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
