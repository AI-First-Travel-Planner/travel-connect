import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_icons.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/location/location_service.dart';
import '../../../core/result/failure.dart';
import '../../../core/shared/community/domain/community_models.dart' show PostVisibility;
import '../../../core/shared/community/presentation/story_text.dart' show parseStory;
import '../../../core/shared/community/state/community_providers.dart';
import '../../../core/shared/destinations/presentation/destination_photo_loader.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_widgets.dart';
import '../domain/checkin_photo.dart';
import '../domain/checkin_repository.dart';
import '../state/checkin_form_controller.dart';
import '../state/checkin_photos_controller.dart';
import '../state/checkin_places_controller.dart';
import 'widgets/checkin_photo_strip.dart';
import 'widgets/checkin_place_thumb.dart';

const _verifiedMeters = 1000;
const _storyMax = 2000;
const _costMax = 10000000000;

/// Số ngày chọn được, gồm hôm nay.
const _dayCount = 7;

/// RD-50 bước 3: viết lời kể, chấm điểm, chọn ngày, chi phí, ai xem được rồi đăng (TASK-192). [session] là
/// [CheckinEditSession] thì là màn sửa bài: nơi, ngày chỉ để xem (TASK-193).
class CheckinFormScreen extends ConsumerStatefulWidget {
  const CheckinFormScreen({
    super.key,
    required this.session,
    required this.story,
    required this.canPostPublicly,
    this.onChangePlace,
    required this.onEditPhotos,
    required this.onClose,
    required this.onPosted,
    this.onReload,
    this.onGone,
  });

  final CheckinPhotoSession session;

  /// Nơi mở màn giữ, để quay lại bước trước không mất chữ.
  final StoryEditingController story;
  final bool canPostPublicly;

  /// `null` khi không đổi nơi được.
  final VoidCallback? onChangePlace;
  final VoidCallback onEditPhotos;

  /// Người dùng đồng ý bỏ bài đang viết.
  final VoidCallback onClose;
  final ValueChanged<CheckinPosted> onPosted;

  /// Bài đang sửa đã đổi ở nơi khác, người dùng muốn đọc lại.
  final VoidCallback? onReload;

  /// Bài đang sửa không còn.
  final ValueChanged<Failure>? onGone;

  @override
  ConsumerState<CheckinFormScreen> createState() => _CheckinFormScreenState();
}

class _CheckinFormScreenState extends ConsumerState<CheckinFormScreen> {
  CheckinFormController get _controller => ref.read(checkinFormControllerProvider(widget.session).notifier);
  CheckinFormState get _state => ref.read(checkinFormControllerProvider(widget.session));
  bool get _isEditing => widget.session is CheckinEditSession;
  DateTime get _today => vietnamToday(ref.read(checkinClockProvider)());

  Future<void> _submit() async {
    FocusManager.instance.primaryFocus?.unfocus();
    ScaffoldMessenger.of(context).removeCurrentSnackBar();
    final result = await _controller.submit();
    if (!mounted) return;
    switch (result) {
      case null:
        break;
      case CheckinPosted():
        widget.onPosted(result);
      case CheckinNotPosted(:final issue, :final message):
        _explain(issue, message);
    }
  }

  void _explain(CheckinPostIssue issue, String? message) {
    if (issue == CheckinPostIssue.gone) {
      widget.onGone?.call(ApiFailure(code: 'COMMUNITY_POST_NOT_FOUND', messageVi: message ?? context.l10n.postGone));
      return;
    }
    final l10n = context.l10n;
    final editPhotos = (l10n.checkinEditPhotos, widget.onEditPhotos);
    final (text, action) = switch (issue) {
      CheckinPostIssue.photosUnusable => (l10n.checkinPhotosUnusable, editPhotos),
      CheckinPostIssue.photoRefused => (message ?? l10n.checkinPhotosUnusable, editPhotos),
      CheckinPostIssue.photosReloading => (l10n.checkinPhotosReloading, null),
      CheckinPostIssue.photoInOtherPost => (l10n.checkinPhotoInOtherPost, editPhotos),
      CheckinPostIssue.maybePosted => (l10n.checkinMaybePosted, (l10n.checkinSeeProfile, _openMyProfile)),
      CheckinPostIssue.placeGone => (message ?? l10n.stateErrorMessage, (l10n.checkinOtherPlace, widget.onChangePlace)),
      CheckinPostIssue.changedElsewhere => (message ?? l10n.stateErrorMessage, (l10n.checkinReload, widget.onReload)),
      CheckinPostIssue.offline => (_isEditing ? l10n.checkinEditOffline : l10n.checkinPostOffline, null),
      CheckinPostIssue.gone || CheckinPostIssue.other => (message ?? l10n.stateErrorMessage, null),
    };
    ScaffoldMessenger.of(context)
      ..removeCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(text),
          persist: false,
          action: switch (action) {
            (final label, final onPressed?) => SnackBarAction(
              label: label,
              // Snackbar còn nổi khi người dùng đã sang bước khác.
              onPressed: () {
                if (mounted && (ModalRoute.of(context)?.isCurrent ?? false)) onPressed();
              },
            ),
            _ => null,
          },
        ),
      );
  }

  void _openMyProfile() => ref.read(communityNavigatorProvider).openPerson(context, '', isMe: true);

  Future<void> _close() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final isSending = _state.isSending;
    if (_isEditing && !isSending && !_controller.hasChanges) return widget.onClose();
    final l10n = context.l10n;
    final isLeaving = await showAppDialog(
      context: context,
      title: _isEditing ? l10n.checkinEditDiscardTitle : l10n.checkinDiscardTitle,
      message: switch ((isSending, _isEditing)) {
        (true, true) => l10n.checkinEditSendingBody,
        (true, false) => l10n.checkinSendingBody,
        (false, _) => l10n.checkinDiscardBody,
      },
      cancel: l10n.checkinDiscardStay,
      confirm: l10n.checkinDiscardLeave,
      destructive: true,
    );
    if (isLeaving == true && mounted) widget.onClose();
  }

  Future<void> _chooseDay() async {
    final l10n = context.l10n;
    final today = _today;
    final day = await _openSheet<DateTime>(
      context,
      _OptionSheet(
        title: l10n.checkinDayTitle,
        selected: _state.visitedOn,
        options: [
          for (var i = 0; i < _dayCount; i++)
            if (today.subtract(Duration(days: i)) case final day) (day, _dayLabel(l10n, day, today), null),
        ],
      ),
    );
    if (day != null && mounted) _controller.setVisitedOn(day);
  }

  Future<void> _chooseCost() async {
    final chosen = await _openSheet<({int? costVnd})>(context, _CostSheet(costVnd: _state.costVnd));
    if (chosen != null && mounted) _controller.setCost(chosen.costVnd);
  }

  Future<void> _chooseAudience() async {
    final visibility = await showCheckinAudienceSheet(
      context,
      selected: _state.visibility,
      canPostPublicly: widget.canPostPublicly,
    );
    if (visibility != null && mounted) _controller.setVisibility(visibility);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = ref.watch(checkinFormControllerProvider(widget.session));
    final photos = ref.watch(checkinPhotosControllerProvider(widget.session));
    final place = state.place;
    // Hết phiên thì nội dung đã bỏ, luồng đang đóng.
    if (place == null) return Scaffold(backgroundColor: AppColors.background);
    final isSending = state.isSending;
    final hasChanges = _controller.hasChanges;
    final today = _today;
    VoidCallback? unlessSending(VoidCallback? action) => isSending ? null : action;
    return PopScope(
      canPop: !isSending && !hasChanges,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _close();
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              _Header(title: _isEditing ? l10n.checkinEditTitle : l10n.quickCheckIn, onClose: _close),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSize.layoutGutter,
                    AppSpace.s2,
                    AppSize.layoutGutter,
                    AppSpace.s5,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _PlaceCard(
                        place: place,
                        canChange: widget.onChangePlace != null,
                        onTap: unlessSending(widget.onChangePlace),
                      ),
                      if (!_isEditing) ...[
                        const SizedBox(height: AppSpace.s3),
                        _LocationLine(
                          checkinLocationNote(
                            l10n,
                            place: place,
                            location: state.location,
                            visitedOn: state.visitedOn,
                            today: today,
                          ),
                        ),
                      ],
                      const SizedBox(height: AppSpace.s4),
                      Row(
                        children: [
                          Expanded(child: CheckinPhotoStrip(photos: photos)),
                          AppButton(
                            label: l10n.checkinEditPhotos,
                            icon: AppIcons.notePencil,
                            variant: AppButtonVariant.text,
                            onPressed: unlessSending(widget.onEditPhotos),
                          ),
                        ],
                      ),
                      if (photos.any((photo) => photo.status == CheckinPhotoStatus.failed)) const _BadPhotoLine(),
                      const SizedBox(height: AppSpace.s2),
                      Semantics(
                        header: true,
                        child: Text(l10n.checkinRateTitle, style: AppTypography.titleSm),
                      ),
                      const SizedBox(height: AppSpace.s2),
                      _StoryField(controller: widget.story, isLocked: isSending),
                      const SizedBox(height: AppSpace.s2),
                      for (final aspect in CheckinAspect.values)
                        if (aspect != CheckinAspect.food || place.type == CheckinPlaceType.dining)
                          _RatingRow(
                            label: switch (aspect) {
                              CheckinAspect.food => l10n.postMarkFood,
                              CheckinAspect.price => l10n.postMarkPrice,
                              CheckinAspect.space => l10n.postMarkSpace,
                              CheckinAspect.service => l10n.postMarkService,
                            },
                            value: state.ratings[aspect],
                            onChanged: isSending ? null : (value) => _controller.rate(aspect, value),
                          ),
                      const SizedBox(height: AppSpace.s3),
                      Wrap(
                        spacing: AppSpace.s2,
                        runSpacing: AppSpace.s2,
                        children: [
                          AppChip(
                            icon: AppIcons.calendar,
                            label: _dayLabel(l10n, state.visitedOn, today),
                            selected: false,
                            onPressed: _isEditing ? null : unlessSending(_chooseDay),
                          ),
                          AppChip(
                            icon: AppIcons.coins,
                            label: switch (state.costVnd) {
                              final cost? => money(cost),
                              null => l10n.checkinAddCost,
                            },
                            selected: false,
                            onPressed: unlessSending(_chooseCost),
                          ),
                          AppChip(
                            icon: AppIcons.eye,
                            label: _audienceLabel(l10n, state.visibility),
                            selected: false,
                            onPressed: unlessSending(_chooseAudience),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        // Đặt ở đây để bàn phím che đi, nhường chỗ cho ô lời kể.
        bottomNavigationBar: SafeArea(
          minimum: EdgeInsets.fromLTRB(
            _isEditing ? AppSize.layoutGutter : AppSpace.s2,
            AppSpace.s2,
            AppSize.layoutGutter,
            AppSpace.s4,
          ),
          child: Row(
            children: [
              if (!_isEditing) ...[
                AppIconButton(
                  icon: AppIcons.arrowLeft,
                  label: l10n.personBack,
                  onPressed: unlessSending(widget.onChangePlace),
                ),
                const SizedBox(width: AppSpace.s2),
              ],
              Expanded(
                child: AppButton(
                  label: switch (state.phase) {
                    CheckinPostPhase.idle when _isEditing => l10n.checkinEditSave,
                    CheckinPostPhase.idle =>
                      state.visibility == PostVisibility.private ? l10n.checkinSave : l10n.checkinPost,
                    CheckinPostPhase.waitingPhotos => l10n.checkinSendingPhotos(
                      min(photos.where((p) => p.status == CheckinPhotoStatus.ready).length + 1, photos.length),
                      photos.length,
                    ),
                    CheckinPostPhase.posting => _isEditing ? l10n.checkinEditSaving : l10n.checkinSending,
                  },
                  block: true,
                  busy: isSending,
                  onPressed: _isEditing && !hasChanges ? null : _submit,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<T?> _openSheet<T>(BuildContext context, Widget sheet) {
  FocusManager.instance.primaryFocus?.unfocus();
  // Không dùng `showAppSheet`: tấm đó không nhích lên khi bàn phím bật sau lúc mở.
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheetContext) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(sheetContext).bottom),
      child: sheet,
    ),
  );
}

/// Tấm "Ai xem được bài này?" (RD-50l); đóng tấm thì `null`.
Future<PostVisibility?> showCheckinAudienceSheet(
  BuildContext context, {
  required PostVisibility selected,
  required bool canPostPublicly,
}) {
  final l10n = context.l10n;
  return _openSheet<PostVisibility>(
    context,
    _OptionSheet(
      title: l10n.checkinAudienceTitle,
      selected: selected,
      options: [
        for (final level in PostVisibility.values)
          if (level != PostVisibility.public || canPostPublicly)
            (
              level,
              _audienceLabel(l10n, level),
              switch (level) {
                PostVisibility.public => l10n.checkinAudiencePublic,
                PostVisibility.followers => l10n.checkinAudienceFollowers,
                PostVisibility.private => l10n.checkinAudiencePrivate,
              },
            ),
      ],
    ),
  );
}

String _dayLabel(AppLocalizations l10n, DateTime day, DateTime today) => switch (today.difference(day).inDays) {
  0 => l10n.checkinThisDay,
  1 => l10n.checkinYesterday,
  _ => dayMonth(day),
};

String _audienceLabel(AppLocalizations l10n, PostVisibility level) => switch (level) {
  PostVisibility.public => l10n.postAudiencePublic,
  PostVisibility.followers => l10n.postAudienceFollowers,
  PostVisibility.private => l10n.postAudiencePrivate,
};

/// Báo trước bài có được xác thực vị trí không (TASK-192 §6.3). Máy chủ vẫn là nơi quyết định.
({String text, bool isHere}) checkinLocationNote(
  AppLocalizations l10n, {
  required CheckinPlace place,
  required GeoPoint? location,
  required DateTime visitedOn,
  required DateTime today,
}) {
  final meters = place.distanceMeters;
  if (visitedOn != today) return (text: l10n.checkinPastDay, isHere: false);
  if (location == null) return (text: l10n.checkinLocationOff, isHere: false);
  if (!place.isDistanceKnown) return (text: l10n.checkinDistanceUnknown, isHere: false);
  if (meters == null) return (text: l10n.checkinPlaceUnmapped, isHere: false);
  if (meters > _verifiedMeters) return (text: l10n.checkinFar(formatCheckinDistance(meters)), isHere: false);
  return (text: l10n.checkinHere, isHere: true);
}

class _Header extends StatelessWidget {
  const _Header({required this.title, required this.onClose});

  final String title;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(AppSpace.s1, AppSpace.s1, AppSpace.s4, AppSpace.s1),
    child: Row(
      children: [
        IconButton(
          onPressed: onClose,
          tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
          icon: const Icon(AppIcons.x),
        ),
        const SizedBox(width: AppSpace.s1),
        Expanded(
          child: Semantics(header: true, child: Text(title, style: AppTypography.titleMd)),
        ),
      ],
    ),
  );
}

class _PlaceCard extends StatelessWidget {
  const _PlaceCard({required this.place, required this.canChange, required this.onTap});

  final CheckinPlace place;

  /// `false` khi nơi chỉ để xem.
  final bool canChange;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return MergeSemantics(
      child: Semantics(
        button: canChange,
        child: Material(
          color: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
            side: BorderSide(color: AppColors.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(AppSpace.s3),
              child: Row(
                children: [
                  ServerPhotoLoader(
                    photo: place.photo,
                    frame: CheckinPlaceThumb.frame,
                    builder: (_, loaded) => CheckinPlaceThumb(type: place.type, loaded: loaded),
                  ),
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
                        Text(
                          place.address ?? l10n.checkinAddressUnknown,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  if (canChange) ...[
                    const SizedBox(width: AppSpace.s2),
                    Icon(
                      AppIcons.notePencil,
                      size: 20,
                      color: AppColors.textSecondary,
                      semanticLabel: l10n.checkinChangePlace,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LocationLine extends StatelessWidget {
  const _LocationLine(this.note);

  final ({String text, bool isHere}) note;

  @override
  Widget build(BuildContext context) {
    final color = note.isHere ? AppColors.success : AppColors.textSecondary;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(child: Icon(note.isHere ? AppIcons.checkCircle : AppIcons.mapPin, size: 20, color: color)),
        const SizedBox(width: AppSpace.s2),
        Expanded(
          child: Text(note.text, style: AppTypography.bodySm.copyWith(color: color)),
        ),
      ],
    );
  }
}

class _BadPhotoLine extends StatelessWidget {
  const _BadPhotoLine();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AppSpace.s2),
    child: Row(
      children: [
        ExcludeSemantics(child: Icon(AppIcons.warning, size: 20, color: AppColors.error)),
        const SizedBox(width: AppSpace.s2),
        Expanded(
          child: Semantics(
            liveRegion: true,
            child: Text(
              context.l10n.checkinPhotosUnusable,
              style: AppTypography.bodySm.copyWith(color: AppColors.error, fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ],
    ),
  );
}

/// Năm sao của một mặt. Trình đọc màn hình coi cả hàng là một nút tăng giảm.
class _RatingRow extends StatelessWidget {
  const _RatingRow({required this.label, required this.value, required this.onChanged});

  final String label;
  final int? value;

  /// `null` khi đang khoá. Nhận `null` khi bỏ chấm.
  final ValueChanged<int?>? onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final current = value ?? 0;
    final onChanged = this.onChanged;
    return Semantics(
      container: true,
      label: value == null ? l10n.checkinMarkNone(label) : l10n.checkinMark(label, current),
      onIncrease: onChanged == null || current == 5 ? null : () => onChanged(current + 1),
      onDecrease: onChanged == null || current == 0 ? null : () => onChanged(current == 1 ? null : current - 1),
      excludeSemantics: true,
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(label, style: AppTypography.body.copyWith(color: AppColors.textPrimary)),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var star = 1; star <= 5; star++)
                InkResponse(
                  onTap: onChanged == null ? null : () => onChanged(star == value ? null : star),
                  radius: AppSize.touchMin / 2,
                  child: SizedBox.square(
                    dimension: AppSize.touchMin,
                    child: Icon(
                      star <= current ? AppIcons.starFill : AppIcons.star,
                      color: star <= current ? AppColors.ai : AppColors.textMuted,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Ô lời kể kèm thanh định dạng ở dưới.
class _StoryField extends StatefulWidget {
  const _StoryField({required this.controller, required this.isLocked});

  final StoryEditingController controller;
  final bool isLocked;

  @override
  State<_StoryField> createState() => _StoryFieldState();
}

class _StoryFieldState extends State<_StoryField> {
  final _focus = FocusNode();

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final controller = widget.controller;
    final style = AppTypography.body.copyWith(color: AppColors.textPrimary);
    // Đủ để thanh định dạng còn thấy khi con trỏ ở dòng đầu của ô cao năm dòng.
    final toolbarRoom = AppSize.touchMin + MediaQuery.textScalerOf(context).scale(24) * 4;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          TextField(
            controller: controller,
            focusNode: _focus,
            readOnly: widget.isLocked,
            minLines: 3,
            maxLines: 5,
            keyboardType: TextInputType.multiline,
            textCapitalization: TextCapitalization.sentences,
            scrollPadding: EdgeInsets.fromLTRB(0, AppSpace.s5, 0, toolbarRoom + AppSpace.s5),
            style: style,
            decoration: InputDecoration(
              hintText: l10n.checkinStoryHint,
              hintMaxLines: 3,
              hintStyle: style.copyWith(color: AppColors.textMuted),
              filled: false,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              contentPadding: const EdgeInsets.fromLTRB(AppSpace.s3, AppSpace.s3, AppSpace.s3, 0),
            ),
          ),
          ListenableBuilder(
            listenable: controller,
            builder: (context, _) {
              Widget button(IconData icon, String label, bool isOn, VoidCallback apply) => IconButton(
                icon: Icon(icon),
                tooltip: label,
                isSelected: isOn,
                color: AppColors.textSecondary,
                style: IconButton.styleFrom(
                  minimumSize: const Size.square(AppSize.touchMin),
                  backgroundColor: isOn ? AppColors.primaryContainer : null,
                ),
                onPressed: widget.isLocked
                    ? null
                    : () {
                        _focus.requestFocus();
                        apply();
                      },
              );
              return Row(
                children: [
                  button(
                    Icons.format_bold,
                    l10n.checkinBold,
                    controller.has(StoryStyle.bold),
                    () => controller.toggle(StoryStyle.bold),
                  ),
                  button(
                    Icons.format_italic,
                    l10n.checkinItalic,
                    controller.has(StoryStyle.italic),
                    () => controller.toggle(StoryStyle.italic),
                  ),
                  button(Icons.format_list_bulleted, l10n.checkinList, controller.isList, controller.toggleList),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(right: AppSpace.s3),
                      child: Text(
                        '${controller.length}/$_storyMax',
                        textAlign: TextAlign.end,
                        style: AppTypography.captionSm.copyWith(color: AppColors.textMuted),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

/// Tấm chọn một trong vài mục; trả giá trị đã chọn. Mỗi mục: giá trị, nhãn, câu giải thích.
class _OptionSheet<T> extends StatelessWidget {
  const _OptionSheet({required this.title, required this.selected, required this.options});

  final String title;
  final T selected;
  final List<(T, String, String?)> options;

  @override
  Widget build(BuildContext context) => _Sheet(
    title: title,
    children: [
      for (final (value, label, body) in options)
        MergeSemantics(
          child: Semantics(
            button: true,
            selected: value == selected,
            child: InkWell(
              onTap: () => Navigator.pop(context, value),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: AppSize.touchMin),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpace.s2),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(label, style: AppTypography.body.copyWith(color: AppColors.textPrimary)),
                            if (body != null)
                              Text(body, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
                          ],
                        ),
                      ),
                      if (value == selected) Icon(AppIcons.check, color: AppColors.primary),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
    ],
  );
}

/// Ô tiền. Trả số đã lưu, `costVnd: null` khi bỏ; đóng tấm thì `null`.
class _CostSheet extends StatefulWidget {
  const _CostSheet({required this.costVnd});

  final int? costVnd;

  @override
  State<_CostSheet> createState() => _CostSheetState();
}

class _CostSheetState extends State<_CostSheet> {
  late final _text = TextEditingController(
    text: switch (widget.costVnd) {
      final cost? => _grouped(cost),
      null => '',
    },
  );

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cost = _digits(_text.text);
    return _Sheet(
      title: l10n.checkinCostTitle,
      children: [
        const SizedBox(height: AppSpace.s2),
        Semantics(
          label: l10n.checkinCostTitle,
          child: TextField(
            controller: _text,
            autofocus: true,
            keyboardType: TextInputType.number,
            inputFormatters: const [_CostFormatter()],
            style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary),
            decoration: InputDecoration(suffixText: money(0).split(' ').last),
            onChanged: (_) => setState(() {}),
          ),
        ),
        const SizedBox(height: AppSpace.s2),
        Text(l10n.checkinCostNote, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
        const SizedBox(height: AppSpace.s4),
        AppButton(
          label: l10n.communitySave,
          block: true,
          onPressed: cost == null ? null : () => Navigator.pop(context, (costVnd: cost)),
        ),
        if (widget.costVnd != null) ...[
          const SizedBox(height: AppSpace.s2),
          AppButton(
            label: l10n.checkinCostRemove,
            variant: AppButtonVariant.text,
            block: true,
            onPressed: () => Navigator.pop(context, (costVnd: null)),
          ),
        ],
      ],
    );
  }
}

String _grouped(int cost) => money(cost).split(' ').first;

/// Số trong ô tiền; trống hoặc 0 là `null`.
int? _digits(String text) {
  final cost = int.tryParse(text.replaceAll(RegExp('[^0-9]'), ''));
  return cost == 0 ? null : cost;
}

/// Chấm nghìn khi gõ, con trỏ giữ nguyên số chữ số ở bên phải; quá mức tối đa thì giữ số cũ.
class _CostFormatter extends TextInputFormatter {
  const _CostFormatter();

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final cost = _digits(newValue.text);
    if (cost == null) return TextEditingValue.empty;
    if (cost > _costMax) return oldValue;
    final text = _grouped(cost);
    final cursor = newValue.selection.isValid ? newValue.selection.end : newValue.text.length;
    var digitsAfter = newValue.text.substring(cursor).replaceAll(RegExp('[^0-9]'), '').length;
    var offset = text.length;
    while (digitsAfter > 0 && offset > 0) {
      if (text[--offset] != '.') digitsAfter--;
    }
    // Đứng sau dấu chấm thì phím xoá lùi chỉ xoá dấu chấm rồi hiện lại.
    if (offset > 0 && text[offset - 1] == '.') offset--;
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: offset),
    );
  }
}

class _Sheet extends StatelessWidget {
  const _Sheet({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s2, AppSpace.s5, AppSpace.s5),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(title, style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary)),
              ),
            ),
            IconButton(
              onPressed: () => Navigator.pop(context),
              tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
              icon: const Icon(AppIcons.x),
            ),
          ],
        ),
        ...children,
      ],
    ),
  );
}

/// Kiểu chữ trong lời kể; [bit] để gộp nhiều kiểu trên một chữ.
enum StoryStyle {
  bold(1, '**'),
  italic(2, '*');

  const StoryStyle(this.bit, this.mark);

  final int bit;
  final String mark;
}

/// Lời kể đang viết: ô hiện chữ đậm, nghiêng và dấu "•", [markdown] là chuỗi gửi đi (`community-api.md` §2.12).
/// Dán chữ thì chỉ nhận chữ. Quá 2.000 ký tự tính trên chuỗi gửi đi thì không nhận thêm.
class StoryEditingController extends TextEditingController {
  StoryEditingController();

  /// Mở lời kể đã có để sửa tiếp.
  StoryEditingController.fromMarkdown(String story) {
    final text = StringBuffer();
    final styles = <int>[];
    void add(String part, [int style = 0]) {
      text.write(part);
      styles.addAll(List.filled(part.length, style));
    }

    for (final (i, line) in parseStory(story).indexed) {
      if (i > 0) add('\n');
      if (line.isBullet) add(_bullet);
      for (final run in line.runs) {
        add(run.text, (run.bold ? StoryStyle.bold.bit : 0) | (run.italic ? StoryStyle.italic.bit : 0));
      }
    }
    _styles = styles;
    super.value = TextEditingValue(text: '$text');
  }

  static const _bullet = '• ';

  /// Kiểu của từng đơn vị chữ, dài bằng [text].
  List<int> _styles = const [];

  /// Kiểu cho chữ gõ tiếp, khi bấm nút định dạng mà không chọn đoạn nào.
  int? _nextStyle;

  String get markdown => _markdownOf(text, _styles);
  int get length => _lengthOf(text, _styles);

  @override
  set value(TextEditingValue next) {
    final old = value;
    if (next.text == old.text) {
      // Bấm nút khi chưa chạm ô: ô nhận focus mới đặt con trỏ, kiểu vừa bật phải còn.
      if (next.selection != old.selection && old.selection.isValid) _nextStyle = null;
      super.value = next;
      return;
    }
    // Phần giống nhau ở hai đầu giữ kiểu cũ. Chặn ở con trỏ để gõ "a" sau "a" không bị coi là chèn chỗ khác.
    var start = min(old.text.length, next.text.length);
    for (final at in [old.selection, next.selection]) {
      if (at.isValid) start = min(start, at.start);
    }
    start = _sameUnits(start, (i) => old.text.codeUnitAt(i) == next.text.codeUnitAt(i));
    final tail = _sameUnits(
      min(old.text.length, next.text.length) - start,
      (i) => old.text.codeUnitAt(old.text.length - 1 - i) == next.text.codeUnitAt(next.text.length - 1 - i),
    );
    final oldEnd = old.text.length - tail;
    // Bộ gõ tiếng Việt thay "d" bằng "đ": chữ thay lấy kiểu của chữ bị thay.
    final style = _nextStyle ?? (oldEnd > start ? _styles[start] : _styleBefore(start));
    final inserted = next.text.substring(start, next.text.length - tail);

    var kept = inserted.length;
    String textOf() => next.text.substring(0, start) + inserted.substring(0, kept) + old.text.substring(oldEnd);
    List<int> stylesOf() => [..._styles.take(start), ...List.filled(kept, style), ..._styles.skip(oldEnd)];
    var over = _lengthOf(textOf(), stylesOf()) - _storyMax;
    while (over > 0 && kept > 0) {
      kept = max(0, kept - over);
      // Không cắt đôi một emoji.
      if (kept > 0 && inserted.codeUnitAt(kept - 1) & 0xFC00 == 0xD800) kept--;
      over = _lengthOf(textOf(), stylesOf()) - _storyMax;
    }
    _styles = stylesOf();
    _nextStyle = null;
    super.value = kept == inserted.length
        ? next
        : TextEditingValue(
            text: textOf(),
            selection: TextSelection.collapsed(offset: start + kept),
          );
  }

  /// Đoạn đang chọn đều có [style]; không chọn thì là kiểu của chữ sắp gõ.
  bool has(StoryStyle style) {
    final at = _cursor;
    if (at.isCollapsed) return (_nextStyle ?? _styleBefore(at.start)) & style.bit != 0;
    final chosen = [
      for (var i = at.start; i < at.end; i++)
        if (text[i].trim().isNotEmpty) _styles[i],
    ];
    return chosen.isNotEmpty && chosen.every((s) => s & style.bit != 0);
  }

  void toggle(StoryStyle style) {
    final at = _cursor;
    if (at.isCollapsed) {
      _nextStyle = (_nextStyle ?? _styleBefore(at.start)) ^ style.bit;
      notifyListeners();
      return;
    }
    final isOn = has(style);
    final styles = [
      for (final (i, s) in _styles.indexed)
        if (i < at.start || i >= at.end) s else if (isOn) s & ~style.bit else s | style.bit,
    ];
    if (!_fits(text, styles)) return;
    _styles = styles;
    notifyListeners();
  }

  /// Mọi dòng có con trỏ hoặc đoạn chọn đều là danh sách.
  bool get isList => _lineStarts.every((start) => text.startsWith(_bullet, start));

  void toggleList() {
    final isOn = isList;
    var nextText = text;
    final styles = [..._styles];
    var TextSelection(:baseOffset, :extentOffset) = _cursor;
    // Từ dòng cuối lên để vị trí các dòng trên không đổi.
    for (final start in _lineStarts.reversed) {
      if (!isOn && nextText.startsWith(_bullet, start)) continue;
      if (isOn) {
        int shifted(int offset) => offset <= start ? offset : max(start, offset - _bullet.length);
        nextText = nextText.replaceRange(start, start + _bullet.length, '');
        styles.removeRange(start, start + _bullet.length);
        baseOffset = shifted(baseOffset);
        extentOffset = shifted(extentOffset);
      } else {
        nextText = nextText.replaceRange(start, start, _bullet);
        styles.insertAll(start, List.filled(_bullet.length, 0));
        if (baseOffset >= start) baseOffset += _bullet.length;
        if (extentOffset >= start) extentOffset += _bullet.length;
      }
    }
    if (!_fits(nextText, styles)) return;
    _styles = styles;
    _nextStyle = null;
    super.value = TextEditingValue(
      text: nextText,
      selection: TextSelection(baseOffset: baseOffset, extentOffset: extentOffset),
    );
  }

  @override
  TextSpan buildTextSpan({required BuildContext context, TextStyle? style, required bool withComposing}) {
    final composing = withComposing && value.isComposingRangeValid ? value.composing : TextRange.empty;
    bool isComposing(int i) => i >= composing.start && i < composing.end;
    final spans = <TextSpan>[];
    var from = 0;
    for (var i = 1; i <= text.length; i++) {
      if (i < text.length && _styles[i] == _styles[from] && isComposing(i) == isComposing(from)) continue;
      spans.add(
        TextSpan(
          text: text.substring(from, i),
          style: TextStyle(
            fontWeight: _styles[from] & StoryStyle.bold.bit != 0 ? FontWeight.w700 : null,
            fontStyle: _styles[from] & StoryStyle.italic.bit != 0 ? FontStyle.italic : null,
            decoration: isComposing(from) ? TextDecoration.underline : null,
          ),
        ),
      );
      from = i;
    }
    return TextSpan(style: style, children: spans);
  }

  /// Chưa chạm vào ô thì coi như con trỏ ở cuối.
  TextSelection get _cursor => selection.isValid ? selection : TextSelection.collapsed(offset: text.length);

  int _styleBefore(int offset) => offset > 0 ? _styles[offset - 1] : 0;

  /// Đổi định dạng được khi bài còn trong giới hạn, hoặc không dài thêm.
  bool _fits(String text, List<int> styles) => _lengthOf(text, styles) <= max(_storyMax, length);

  List<int> get _lineStarts {
    final at = _cursor;
    final first = at.start == 0 ? 0 : text.lastIndexOf('\n', at.start - 1) + 1;
    return [
      first,
      for (var i = first; i < at.end; i++)
        if (text[i] == '\n') i + 1,
    ];
  }

  static int _sameUnits(int limit, bool Function(int i) isSame) {
    var count = 0;
    while (count < limit && isSame(count)) {
      count++;
    }
    return count;
  }

  /// Khoảng trắng hai đầu bị bỏ lúc gửi nên không tính.
  static int _lengthOf(String text, List<int> styles) => _markdownOf(text, styles).trim().length;

  static String _markdownOf(String text, List<int> styles) {
    final lines = <String>[];
    var start = 0;
    for (final line in text.split('\n')) {
      final from = line.startsWith(_bullet) ? _bullet.length : 0;
      final content = line.substring(from);
      final marked = _markLine(content, styles.sublist(start + from, start + line.length));
      // Dòng danh sách chưa có chữ thì không gửi dấu "-" trơ.
      lines.add(from == 0 ? marked : (content.trim().isEmpty ? '' : '- $marked'));
      start += line.length + 1;
    }
    return lines.join('\n');
  }

  /// Dấu mở, đóng phải sát chữ mới có hiệu lực, nên khoảng trắng ở chỗ đổi kiểu nằm ngoài dấu.
  static String _markLine(String line, List<int> styles) {
    final out = StringBuffer();
    final open = <StoryStyle>[];
    void goTo(int wanted) {
      // Đóng từ trong ra tới dấu ngoài cùng không còn dùng, rồi mở lại phần vẫn cần.
      final closing = open.indexWhere((style) => wanted & style.bit == 0);
      while (closing >= 0 && open.length > closing) {
        out.write(open.removeLast().mark);
      }
      for (final style in StoryStyle.values) {
        if (wanted & style.bit == 0 || open.contains(style)) continue;
        out.write(style.mark);
        open.add(style);
      }
    }

    for (final match in RegExp(r'\s+|\S').allMatches(line)) {
      if (match[0]!.trim().isNotEmpty) {
        goTo(styles[match.start]);
      } else {
        final after = match.end == line.length ? 0 : styles[match.end];
        final kept = open.takeWhile((style) => after & style.bit != 0);
        goTo(kept.fold(0, (bits, style) => bits | style.bit));
      }
      out.write(match[0]);
    }
    goTo(0);
    return out.toString();
  }
}
