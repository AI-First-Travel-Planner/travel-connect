import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_icons.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/location/location_service.dart';
import '../../../core/shared/destinations/presentation/destination_photo_loader.dart';
import '../../../core/shared/photos/photo_info_sheet.dart';
import '../../../core/theme/app_spacing.dart' show AppShadows;
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/state_view.dart';
import '../domain/checkin_repository.dart';
import '../state/checkin_photos_controller.dart';
import '../state/checkin_places_controller.dart';
import 'widgets/checkin_here_map.dart';
import 'widgets/checkin_photo_strip.dart';
import 'widgets/checkin_place_thumb.dart';

const _queryMax = 100;

/// Máy chủ chỉ đưa vào "Gần bạn" những nơi trong chừng này mét.
const _nearbyMeters = 2000;

/// Chọn nơi check-in (RD-50 bước 2, TASK-191). [onPick] nhận nơi đã chọn và toạ độ vừa đọc, `null` khi không có.
class CheckinPlaceScreen extends ConsumerStatefulWidget {
  const CheckinPlaceScreen({super.key, required this.session, required this.onPick});

  final CheckinPhotoSession session;
  final void Function(CheckinPlace place, GeoPoint? location) onPick;

  @override
  ConsumerState<CheckinPlaceScreen> createState() => _CheckinPlaceScreenState();
}

class _CheckinPlaceScreenState extends ConsumerState<CheckinPlaceScreen> {
  final _text = TextEditingController();
  late final AppLifecycleListener _lifecycle;

  CheckinPlacesController get _controller => ref.read(checkinPlacesControllerProvider.notifier);

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: () => _controller.appResumed());
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _text.dispose();
    super.dispose();
  }

  void _clear() {
    _text.clear();
    _controller.setText('');
  }

  Future<void> _pick(CheckinPlace place) async {
    // Quay lại từ bước 3 thì không tự bật bàn phím.
    FocusManager.instance.primaryFocus?.unfocus();
    final picked = await _controller.pick(place);
    if (picked != null && mounted) widget.onPick(picked.place, picked.location);
  }

  Future<void> _useLocation() async {
    if (ref.read(checkinPlacesControllerProvider).locationStatus == CheckinLocationStatus.unreadable) {
      return _explain(_controller.readLocationAgain());
    }
    // Đóng tấm rồi mới xin, để hộp của Android không nằm đè lên tấm.
    final isAgreed = await showAppSheet<bool>(context: context, child: const _LocationSheet());
    if (isAgreed == true && mounted) await _explain(_controller.requestLocation());
  }

  Future<void> _explain(Future<LocationAccess?> request) async {
    final access = await request;
    if (!mounted) return;
    switch (access) {
      case null || LocationAccess.granted:
        break;
      case LocationAccess.denied:
        _notice(L10n.privacyLocationNotAllowed);
      case LocationAccess.serviceDisabled:
        _notice(L10n.privacyLocationServiceOff);
      case LocationAccess.deniedForever:
        _notice(
          L10n.privacyLocationNotAllowed,
          action: SnackBarAction(label: L10n.privacyLocationOpenSettings, onPressed: _openSettings),
        );
    }
  }

  Future<void> _openSettings() async {
    final isOpened = await _controller.openSettings();
    if (!isOpened && mounted) _notice(L10n.privacyLocationNotAllowed);
  }

  void _notice(String text, {SnackBarAction? action}) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text), persist: false, action: action));

  @override
  Widget build(BuildContext context) {
    // Hết phiên thì chữ tìm của người trước cũng bỏ.
    ref.listen(checkinRepositoryProvider, (_, _) => _text.clear());
    final state = ref.watch(checkinPlacesControllerProvider);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpace.s1, AppSpace.s2, AppSpace.s4, AppSpace.s2),
              child: Row(
                children: [
                  AppIconButton(
                    icon: AppIcons.arrowLeft,
                    label: context.l10n.personBack,
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                  const SizedBox(width: AppSpace.s1),
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(context.l10n.checkinPlaceTitle, style: AppTypography.titleMd),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSize.layoutGutter),
              child: CheckinPhotoStrip(photos: ref.watch(checkinPhotosControllerProvider(widget.session))),
            ),
            _SearchField(text: _text, onChanged: _controller.setText, onClear: _clear),
            Expanded(
              // Mỗi chế độ một vị trí cuộn riêng. Đang tìm thì chỉ ẩn gợi ý: gỡ ra là phải tải lại bản đồ.
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Visibility(
                    visible: state.results == null,
                    maintainState: true,
                    child: _list([_here(state), _locationLine(state), _suggestions(state)]),
                  ),
                  if (state.results case final results?) _list([_results(results, state)]),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _list(List<Widget> children) => ListView(
    keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
    padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom + AppSpace.s5),
    children: children,
  );

  /// Bản đồ nhỏ khi đã có toạ độ, khung chờ khi đang đọc lần đầu.
  Widget _here(CheckinPlacesState state) {
    if (state.location case final point?) {
      return CheckinHereMap(
        key: const ValueKey('checkin-here-map'),
        point: point,
        isApproximate: state.locationStatus == CheckinLocationStatus.approximate,
        isSettled: state.locationStatus != CheckinLocationStatus.checking,
        isRefreshing: state.isRefreshing,
        onRefresh: () => _explain(_controller.refreshLocation()),
      );
    }
    if (state.locationStatus != CheckinLocationStatus.checking) return const SizedBox.shrink();
    return CheckinMapFrame(
      child: Center(
        child: Text(
          context.l10n.checkinLocating,
          style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
        ),
      ),
    );
  }

  /// "Vị trí của bạn, sai số khoảng 12 m".
  Widget _accuracyLine(GeoPoint point) {
    final l10n = context.l10n;
    return _HereCaption(
      TextSpan(
        children: [
          TextSpan(
            text: l10n.checkinYourLocation,
            style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600),
          ),
          if (point.accuracyMeters case final meters?)
            TextSpan(text: l10n.checkinLocationAccuracy(formatCheckinDistance(meters.ceil()))),
        ],
      ),
    );
  }

  Widget _locationLine(CheckinPlacesState state) {
    final l10n = context.l10n;
    final chip = AppChip(label: l10n.checkinUseLocation, icon: AppIcons.navigationArrow, selected: false, onPressed: _useLocation);
    return switch (state.locationStatus) {
      CheckinLocationStatus.unknown => const SizedBox.shrink(),
      // Lần đầu thì câu này đã nằm trong khung chờ; ở đây chỉ giữ chỗ cho dòng sai số.
      CheckinLocationStatus.checking => _HereCaption(TextSpan(text: state.location == null ? '' : l10n.checkinLocating)),
      CheckinLocationStatus.precise => switch (state.location) {
        final point? => _accuracyLine(point),
        null => const SizedBox.shrink(),
      },
      CheckinLocationStatus.off => _LocationLine(action: chip),
      CheckinLocationStatus.unreadable => _LocationLine(message: l10n.checkinLocationUnreadable, action: chip),
      CheckinLocationStatus.approximate => _LocationLine(
        message: l10n.checkinApproximate,
        action: TextButton(
          style: TextButton.styleFrom(
            minimumSize: const Size(AppSize.touchMin, AppSize.touchMin),
            padding: EdgeInsets.zero,
            foregroundColor: AppColors.primary,
            textStyle: AppTypography.label,
          ),
          onPressed: state.needsSettings ? _openSettings : () => _explain(_controller.requestPrecise()),
          child: Text(state.needsSettings ? l10n.permissionOpenSettings : l10n.checkinUsePrecise),
        ),
      ),
    };
  }

  Widget _row(CheckinPlace place, CheckinPlacesState state) =>
      _PlaceRow(place: place, isWaiting: place.id == state.pickingId, onTap: () => _pick(place));

  Widget _sectionTitle(String title) => Padding(
    padding: const EdgeInsets.fromLTRB(AppSize.layoutGutter, AppSpace.s4, AppSize.layoutGutter, AppSpace.s1),
    child: Semantics(header: true, child: Text(title, style: AppTypography.titleSm)),
  );

  /// Nơi gần đã có ở lịch hôm nay thì không lặp ở "Gần bạn", nên mục đó rỗng chưa chắc là quanh đây không có nơi nào.
  static bool _isFar(CheckinPlace place) => place.isDistanceKnown && (place.distanceMeters ?? _nearbyMeters + 1) > _nearbyMeters;

  Widget _suggestions(CheckinPlacesState state) {
    final l10n = context.l10n;
    return switch (state.suggestions) {
      AsyncData(:final value) when value.today.isEmpty && value.nearby.isEmpty => StateView.empty(
        message: state.location == null ? l10n.checkinNoSuggestions : l10n.checkinNothingNearby,
      ),
      AsyncData(:final value) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (value.today.isNotEmpty) ...[
            _sectionTitle(l10n.checkinToday),
            for (final place in value.today) _row(place, state),
          ],
          if (value.nearby.isNotEmpty) ...[
            _sectionTitle(l10n.checkinNearby),
            for (final place in value.nearby) _row(place, state),
          ] else if (state.location != null && value.today.every(_isFar)) ...[
            _sectionTitle(l10n.checkinNearby),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSize.layoutGutter),
              child: Text(
                l10n.checkinNothingNearby,
                style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
              ),
            ),
          ],
        ],
      ),
      AsyncError(:final error) => StateView.failure(error, onRetry: _controller.retrySuggestions),
      _ => const StateView.loading(),
    };
  }

  Widget _results(AsyncValue<List<CheckinPlace>> results, CheckinPlacesState state) {
    final l10n = context.l10n;
    return switch (results) {
      AsyncData(value: []) => StateView.empty(
        message: l10n.checkinNoResults(state.query),
        detail: l10n.checkinNoResultsHint,
      ),
      AsyncData(:final value) => Semantics(
        container: true,
        explicitChildNodes: true,
        liveRegion: true,
        label: l10n.checkinResultCount(value.length),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [for (final place in value) _row(place, state)],
        ),
      ),
      AsyncError(:final error) => StateView.failure(error, onRetry: _controller.retrySearch),
      _ => const StateView.loading(),
    };
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.text, required this.onChanged, required this.onClear});

  final TextEditingController text;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final style = AppTypography.body.copyWith(color: AppColors.textPrimary);
    const iconBox = BoxConstraints(minWidth: AppSize.touchMin, minHeight: AppSize.touchMin);
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSize.layoutGutter, AppSpace.s3, AppSize.layoutGutter, AppSpace.s2),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          boxShadow: AppShadows.card,
        ),
        child: ListenableBuilder(
          listenable: text,
          builder: (context, _) => TextField(
            controller: text,
            onChanged: onChanged,
            inputFormatters: [LengthLimitingTextInputFormatter(_queryMax)],
            textInputAction: TextInputAction.search,
            style: style,
            decoration: InputDecoration(
              hintText: l10n.checkinPlaceSearchHint,
              hintStyle: style.copyWith(color: AppColors.textMuted),
              hintMaxLines: 1,
              border: InputBorder.none,
              isDense: true,
              constraints: const BoxConstraints(minHeight: AppSize.touchMin),
              contentPadding: const EdgeInsets.symmetric(vertical: AppSpace.s3),
              prefixIcon: Icon(AppIcons.magnifyingGlass, color: AppColors.textSecondary),
              prefixIconConstraints: iconBox,
              suffixIcon: text.text.isEmpty
                  ? null
                  : IconButton(
                      onPressed: onClear,
                      tooltip: l10n.searchClear,
                      icon: Icon(AppIcons.x, size: 20, color: AppColors.textPrimary),
                    ),
              suffixIconConstraints: iconBox,
            ),
          ),
        ),
      ),
    );
  }
}

/// Một dòng dưới bản đồ nhỏ.
class _HereCaption extends StatelessWidget {
  const _HereCaption(this.text);

  final TextSpan text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(AppSize.layoutGutter, AppSpace.s2, AppSize.layoutGutter, 0),
    child: Text.rich(text, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
  );
}

/// Câu về vị trí và nút đi kèm, nằm trên phần gợi ý.
class _LocationLine extends StatelessWidget {
  const _LocationLine({this.message, required this.action});

  final String? message;
  final Widget action;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(AppSize.layoutGutter, AppSpace.s2, AppSize.layoutGutter, 0),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (message case final message?)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpace.s1),
            child: Semantics(
              liveRegion: true,
              child: Text(message, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
            ),
          ),
        action,
      ],
    ),
  );
}

/// Một nơi: ảnh hoặc icon loại, tên, địa chỉ, khoảng cách. Thiếu địa chỉ thì ghi tên thành phố.
class _PlaceRow extends StatelessWidget {
  const _PlaceRow({required this.place, required this.isWaiting, required this.onTap});

  final CheckinPlace place;

  /// Đã bấm, đang đợi đọc xong vị trí.
  final bool isWaiting;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ServerPhotoLoader(
    photo: place.photo,
    frame: CheckinPlaceThumb.frame,
    // Nút ghi công đứng ngoài phần chạm của dòng để bấm vào không chọn nơi.
    builder: (context, loaded) => Row(
      children: [
        Expanded(child: _tile(context, loaded)),
        // Chừa sẵn chỗ từ lúc ảnh chưa về, để dòng không nhảy khi đang bấm.
        if (place.photo != null) ...[
          loaded == null
              ? const SizedBox.square(dimension: AppSize.touchMin)
              : PhotoInfoButton.plain(photo: loaded.photo, placeName: place.name),
          const SizedBox(width: AppSpace.s2),
        ],
      ],
    ),
  );

  Widget _tile(BuildContext context, LoadedDestinationPhoto? loaded) {
    final address = place.address ?? place.destinationName;
    final distance = switch (place.distanceMeters) {
      final meters? => formatCheckinDistance(meters),
      null => null,
    };
    final secondary = AppTypography.bodySm.copyWith(color: AppColors.textSecondary);
    return Semantics(
      container: true,
      button: true,
      label: [place.name, address, if (distance != null) context.l10n.checkinDistanceAway(distance)].join(', '),
      value: isWaiting ? context.l10n.stateLoading : null,
      onTap: onTap,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSize.touchMin),
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              AppSize.layoutGutter,
              AppSpace.s3,
              place.photo == null ? AppSize.layoutGutter : 0,
              AppSpace.s3,
            ),
            child: Row(
              children: [
                CheckinPlaceThumb(type: place.type, loaded: loaded),
                const SizedBox(width: AppSpace.s3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        place.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.titleSm.copyWith(color: AppColors.textPrimary),
                      ),
                      Text(address, maxLines: 2, overflow: TextOverflow.ellipsis, style: secondary),
                    ],
                  ),
                ),
                if (isWaiting) ...[
                  const SizedBox(width: AppSpace.s2),
                  const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2)),
                ] else if (distance != null) ...[const SizedBox(width: AppSpace.s2), Text(distance, style: secondary)],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Lời giải thích trước hộp quyền của Android. Trả `true` khi bấm "Tiếp tục".
class _LocationSheet extends StatelessWidget {
  const _LocationSheet();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s3, AppSpace.s5, AppSpace.s5),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.checkinLocationTitle, style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary)),
          const SizedBox(height: AppSpace.s2),
          Text(l10n.checkinLocationBody, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
          const SizedBox(height: AppSpace.s3),
          AppButton(label: l10n.permissionContinue, block: true, onPressed: () => Navigator.pop(context, true)),
          const SizedBox(height: AppSpace.s2),
          AppButton(
            label: l10n.permissionLater,
            variant: AppButtonVariant.text,
            block: true,
            onPressed: () => Navigator.pop(context, false),
          ),
        ],
      ),
    );
  }
}
