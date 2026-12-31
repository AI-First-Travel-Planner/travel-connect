import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app_state.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/models/models.dart';
import '../../../core/shared/destinations/presentation/destination_photo_loader.dart';
import '../../../core/shared/destinations/state/destination_photos_provider.dart';
import '../../../core/shared/photos/photo_info_sheet.dart';
import '../../../core/shared/push_device/state/push_banner_controller.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_illustration.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/place_image.dart';
import '../domain/plan_step.dart';
import '../state/plan_job_controller.dart';
import 'options_screen.dart';
import 'widgets/planning_backdrop.dart';
import 'widgets/planning_hero.dart';
import 'widgets/planning_sheet.dart';

/// AI đang lên lịch trình (RD-61): chờ, rời màn vẫn chạy, báo khi xong.
/// Mỗi lúc chỉ chạy một lượt, như prototype.
class PlanningScreen extends StatefulWidget {
  /// Chỉ chạy lượt thật nên bắt buộc có chuyến trên máy chủ. Không `const` được vì phép kiểm đọc thuộc tính của job.
  PlanningScreen({super.key, required this.draft, this.existingJob, this.serverTripId})
    : assert(serverTripId != null || existingJob?.serverTripId != null);

  final TripDraft draft;

  /// Mở lại lượt đang chạy từ Trang chủ.
  final PlanningJob? existingJob;

  /// Chuyến đã tạo trên máy chủ từ RD-31, dùng để tạo lượt AI. `null` khi mở lại lượt bằng [existingJob].
  final String? serverTripId;

  @override
  State<PlanningScreen> createState() => _PlanningScreenState();
}

class _PlanningScreenState extends State<PlanningScreen> {
  Timer? _timer;
  late PlanningJob _job;

  late final ProviderContainer _container;
  late final PlanningPresence _presence;
  late final Object _presenceToken;
  ProviderSubscription<PlanJobState>? _subscription;
  ScaffoldMessengerState? _messenger;

  /// Chưa nhận lượt thì giữ "đang gửi": bộ điều khiển có thể còn giữ trạng thái của lượt trước.
  PlanJobState _real = const PlanStarting();

  /// Bước đang hiện (1 đến 4), chỉ tiến trong một lượt.
  int _step = 1;

  /// Tờ trắng đang mở chi tiết.
  bool _open = false;

  /// Đã mở RD-62: bấm nhanh hai lần cũng chỉ thay màn một lần.
  bool _opened = false;

  /// Ảnh máy chủ đang hiện ở phần ảnh, cho nút ⓘ và thẻ xoè.
  final _shown = ValueNotifier<PlanningShownPhoto?>(null);

  /// Khung tính cỡ giải mã, chốt một lần khi vào màn: phần ảnh đổi chiều cao theo tờ trắng, tính theo nó thì mỗi lần mở
  /// chi tiết lại tải ảnh qua mạng.
  late final Size _photoFrame = switch (MediaQuery.sizeOf(context)) {
    Size(:final width, :final height) => Size(width, height * PlanningBackdrop.zoom),
  };

  @override
  void initState() {
    super.initState();
    // Chuyến chỉ có trên máy chủ: bản xem trước để dựng màn, không thêm vào `AppState.trips`.
    _job =
        widget.existingJob ??
        PlanningJob(
          draft: widget.draft,
          trip: AppScope.read(context).previewTrip(widget.draft),
          serverTripId: widget.serverTripId,
        );
    _container = ProviderScope.containerOf(context, listen: false);
    // Màn này tự báo lúc xong nên app bỏ thông báo đẩy cùng loại khi nó ở trên cùng (TASK-152).
    _presence = _container.read(planningPresenceProvider);
    _presenceToken = _presence.enter(() => _announcesResult);
    // Mở lại đúng lượt đang chạy: hiện ngay bước gần nhất, không nháy qua bước 1.
    final current = _container.read(planJobControllerProvider);
    if (current is PlanRunning && current.jobId == widget.existingJob?.jobId) _apply(current);
    // Sau khung đầu: bộ điều khiển đổi trạng thái và AppState phát thông báo, không làm trong lúc dựng cây.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) dropFailedDestinationPhotos(_container);
      _claimRealJob();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // `ScaffoldMessenger.of` không gọi được trong `initState`. Đây là messenger của `MaterialApp`, sống lâu hơn route,
    // nên bộ điều khiển báo được cả khi màn chờ đã đóng (FR-T021-5).
    final messenger = ScaffoldMessenger.of(context);
    _messenger = messenger;
    _container
        .read(planJobControllerProvider.notifier)
        .bind(
          app: AppScope.read(context),
          notify: (message) => messenger.showSnackBar(SnackBar(content: Text(message))),
        );
  }

  void _claimRealJob() {
    if (!mounted) return;
    final container = _container;
    final controller = container.read(planJobControllerProvider.notifier);
    final existing = widget.existingJob;
    if (existing != null) {
      controller.attach(existing);
    } else {
      unawaited(controller.start(tripId: widget.serverTripId!, appJob: _job));
    }
    _subscription = container.listen<PlanJobState>(planJobControllerProvider, (_, next) => _onReal(next));
    _onReal(container.read(planJobControllerProvider));
  }

  void _onReal(PlanJobState next) {
    if (!mounted) return;
    final wasDone = _real is PlanSucceeded;
    setState(() => _apply(next));
    if (next is PlanSucceeded && !wasDone) {
      // Đủ để thấy thẻ xoè ra rồi tự mở màn chọn phương án.
      _timer?.cancel();
      _timer = Timer(const Duration(milliseconds: 2600), () {
        if (mounted && ModalRoute.of(context)?.isCurrent == true) _openOptions();
      });
    }
  }

  void _apply(PlanJobState next) {
    _real = next;
    if (next is PlanStarting) {
      _step = 1;
      _open = false;
    } else if (next is PlanRunning) {
      _step = nextPlanStep(_step, next.job?.stage);
    }
  }

  void _openOptions() {
    if (_opened) return;
    _opened = true;
    _timer?.cancel();
    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => OptionsScreen(job: _job)));
  }

  /// Còn tự báo khi có phương án. Hết giờ chờ, lỗi hoặc bị màn khác che thì không.
  bool get _announcesResult =>
      mounted && ModalRoute.of(context)?.isCurrent == true && (_inProgress || _real is PlanSucceeded);

  bool get _inProgress => switch (_real) {
    PlanStarting() || PlanIdle() => true,
    PlanRunning(:final timedOut) => !timedOut,
    _ => false,
  };

  /// Thu nhỏ: về màn gốc, AI vẫn chạy. RD-31 rời khỏi ngăn nên không tạo chuyến thứ hai (§11 Q4).
  void _minimize() {
    Navigator.of(context).popUntil((route) => route.isFirst);
    _messenger?.showSnackBar(const SnackBar(content: Text(L10n.planningMinimizedToast)));
  }

  void _goHome() => Navigator.of(context).popUntil((route) => route.isFirst);

  void _onBack() {
    if (_inProgress) {
      _minimize();
    } else {
      _goHome();
    }
  }

  PlanJobController get _controller => _container.read(planJobControllerProvider.notifier);

  @override
  void dispose() {
    _timer?.cancel();
    _subscription?.close();
    _presence.leave(_presenceToken);
    _container.read(planJobControllerProvider.notifier).detach();
    _shown.dispose();
    super.dispose();
  }

  /// Chỉ đổi icon thanh trạng thái. `SystemUiOverlayStyle.light` còn tô đen thanh điều hướng của máy, và màn sau
  /// không đặt lại nên giữ luôn màu đó.
  static const _lightStatusBar = SystemUiOverlayStyle(
    statusBarIconBrightness: Brightness.light,
    statusBarBrightness: Brightness.dark,
  );

  /// Ảnh máy chủ theo tên nơi. Phần ảnh tự lo tải và lỗi.
  Map<String, List<PlanningServerPhoto>> _serverPhotos(List<Destination> all) {
    final ratio = MediaQuery.devicePixelRatioOf(context);
    return {
      for (final place in _job.trip.destinations)
        place.name: [
          for (final photo in destinationWithPhotos(all, id: place.id, name: place.name)?.photos ?? const <DestinationPhoto>[])
            (photo: photo, image: destinationPhotoProvider(photo, frame: _photoFrame, devicePixelRatio: ratio)),
        ],
    };
  }

  @override
  Widget build(BuildContext context) {
    final trip = _job.trip;
    final draft = _job.draft;
    final names = trip.destinations.map((place) => place.name).toList();
    final view = _view(context, names);
    final state = _real;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _onBack();
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: _lightStatusBar,
        child: Scaffold(
          backgroundColor: AppIllustration.shadow,
          body: CustomMultiChildLayout(
            delegate: _FrameLayout(
              minHero: PlanningHero.minHeight(context),
              infoTop: MediaQuery.paddingOf(context).top + AppSpace.s2,
            ),
            children: [
              LayoutId(
                id: _Slot.photo,
                child: Consumer(
                  builder: (_, ref, _) => PlanningBackdrop(
                    names: names,
                    step: _step,
                    running: _inProgress && !(state is PlanRunning && state.offline),
                    faded: view.faded,
                    serverPhotos: _serverPhotos(ref.watch(destinationPhotosProvider).value ?? const []),
                    shown: _shown,
                  ),
                ),
              ),
              LayoutId(
                id: _Slot.sheet,
                child: PlanningSheet(child: view.content),
              ),
              LayoutId(
                id: _Slot.hero,
                child: PlanningHero(
                  title: trip.title,
                  manyPlaces: trip.destinations.length > 1,
                  subtitle: [
                    if (draft.hasDates) L10n.planningDays(draft.dayCount),
                    if (draft.people != null) L10n.planningPeople(draft.people!),
                  ].join(', '),
                  pose: view.pose,
                  onMinimize: _inProgress ? _minimize : null,
                ),
              ),
              LayoutId(
                id: _Slot.info,
                child: ValueListenableBuilder(
                  valueListenable: _shown,
                  builder: (_, shown, _) => shown == null
                      ? const SizedBox.shrink()
                      : PhotoInfoButton(photo: shown.server.photo, placeName: shown.place),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Tư thế La Cà và nội dung tờ trắng theo trạng thái lượt (TASK-082 §4).
  _View _view(BuildContext context, List<String> names) {
    final l10n = context.l10n;
    return switch (_real) {
      PlanSucceeded(:final optionCount) => _View(
        PlanningPose.happy,
        ValueListenableBuilder(
          valueListenable: _shown,
          builder: (_, shown, _) => PlanningDoneContent(
            count: optionCount != null && optionCount >= 1 && optionCount <= 3 ? optionCount : null,
            photos: names.map(PlaceImage.photosOf).firstWhere((keys) => keys.isNotEmpty, orElse: () => const []),
            image: shown?.server.image,
            onOpen: _openOptions,
          ),
        ),
      ),
      PlanFailed(:final message) => _failed(
        message ?? l10n.stateErrorMessage,
        onRetry: _controller.retryAfterFailure,
      ),
      PlanStartFailed(isOffline: true) => _View(
        PlanningPose.sleep,
        PlanningProblemContent(
          title: L10n.planningOffline,
          banner: AppBanner(text: l10n.stateOfflineMessage, tone: AppBannerTone.error),
          onRetry: _controller.retryStart,
          onHome: _goHome,
        ),
      ),
      PlanStartFailed(:final retryable, :final serverMessage) => _failed(
        serverMessage ?? l10n.stateErrorMessage,
        onRetry: retryable ? _controller.retryStart : null,
      ),
      PlanCancelled() => _failed(L10n.planningCancelled),
      PlanLost() => _failed(l10n.stateErrorMessage),
      PlanRunning(timedOut: true) => _failed(l10n.stateErrorMessage, onRetry: _controller.pollNow),
      PlanRunning(offline: true) => _View(
        PlanningPose.sleep,
        PlanningProblemContent(title: L10n.planningOffline, banner: _pollBanner(l10n.stateOfflineMessage)),
      ),
      PlanRunning(:final pollError) => _running(
        banner: pollError == null ? null : _pollBanner(l10n.stateErrorMessage),
      ),
      PlanIdle() || PlanStarting() => _running(),
    };
  }

  static const _stepPoses = [PlanningPose.hi, PlanningPose.bando, PlanningPose.vali, PlanningPose.think];

  _View _running({Widget? banner}) => _View(
    _stepPoses[_step - 1],
    PlanningRunningContent(
      step: _step,
      draft: _job.draft,
      open: _open,
      onToggle: () => setState(() => _open = !_open),
      banner: banner,
    ),
  );

  _View _failed(String message, {VoidCallback? onRetry}) => _View(
    PlanningPose.oops,
    PlanningProblemContent(
      title: L10n.planningFailedTitle,
      message: message,
      onRetry: onRetry,
      onHome: _goHome,
    ),
    faded: true,
  );

  Widget _pollBanner(String text) => AppBanner(
    text: text,
    tone: AppBannerTone.error,
    action: TextButton(
      onPressed: _controller.pollNow,
      // Chữ xanh mặc định không đọc được trên nền đỏ của băng.
      style: TextButton.styleFrom(foregroundColor: AppColors.onPrimary),
      child: const Text(L10n.retry),
    ),
  );
}

class _View {
  const _View(this.pose, this.content, {this.faded = false});

  final PlanningPose pose;
  final Widget content;
  final bool faded;
}

enum _Slot { photo, sheet, hero, info }

/// Tờ trắng ở đáy cao theo nội dung, ảnh nhận phần còn lại nhưng không thấp hơn [minHero].
/// Ảnh kéo thêm xuống dưới góc bo của tờ trắng; lớp hero vẽ sau tờ trắng để La Cà đứng trên mép. Nút ⓘ vẽ sau cùng:
/// phần ảnh thấp thì nón La Cà lên tới chỗ nút.
class _FrameLayout extends MultiChildLayoutDelegate {
  _FrameLayout({required this.minHero, required this.infoTop});

  final double minHero;

  /// Mép trên của nút ⓘ, ngang nút thu nhỏ.
  final double infoTop;

  @override
  void performLayout(Size size) {
    final maxSheet = (size.height - minHero).clamp(0.0, size.height);
    final sheet = layoutChild(
      _Slot.sheet,
      BoxConstraints(minWidth: size.width, maxWidth: size.width, maxHeight: maxSheet),
    );
    final top = size.height - sheet.height;
    positionChild(_Slot.sheet, Offset(0, top));
    layoutChild(_Slot.photo, BoxConstraints.tight(Size(size.width, top + AppRadius.lg)));
    positionChild(_Slot.photo, Offset.zero);
    layoutChild(_Slot.hero, BoxConstraints.tight(Size(size.width, top)));
    positionChild(_Slot.hero, Offset.zero);
    final info = layoutChild(_Slot.info, BoxConstraints.loose(size));
    positionChild(_Slot.info, Offset(size.width - info.width - AppSpace.s3, infoTop));
  }

  @override
  bool shouldRelayout(_FrameLayout old) => old.minHero != minHero || old.infoTop != infoTop;
}
