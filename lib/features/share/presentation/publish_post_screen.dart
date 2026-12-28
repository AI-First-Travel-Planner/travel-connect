import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_overlay.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/format/date_time_format.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../../../core/shared/trip_list/domain/trip_manage.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/place_image.dart';
import '../domain/trip_share.dart';
import '../state/trip_share_controller.dart';

/// Giới hạn lời kể theo code point, như `codePointCount` của backend (`community-api.md` §2.5).
const _captionMax = 300;

/// Câu cho lỗi ghi (TASK-049, TASK-050 §7): mất mạng, câu của máy chủ cho mã có hướng dẫn riêng, còn lại câu chung.
String shareFailureText(BuildContext context, Failure failure) => switch (failure) {
  OfflineFailure() || NetworkFailure() => context.l10n.stateOfflineMessage,
  ApiFailure(
    code: 'COMMON_IDEMPOTENCY_IN_PROGRESS' || 'COMMON_RATE_LIMITED' || 'COMMUNITY_SHARE_PRIVATE',
    :final displayMessage?,
  ) =>
    displayMessage,
  _ => context.l10n.stateErrorMessage,
};

/// Khoảng ngày của chuyến; `null` khi thiếu ngày hoặc ngày sai dạng.
String? _dateRange(TripSummary trip) {
  final start = trip.startDate;
  final end = trip.endDate;
  if (start == null || end == null) return null;
  try {
    return '${formatCalendarDate(start)} – ${formatCalendarDate(end)}';
  } on FormatException {
    return null;
  }
}

/// Dòng phụ của công tắc Ngày đi: khoảng ngày khi chuyến đã qua, còn lại lời nhắc nên tắt (AC-CD-48.4).
/// [today] dạng `YYYY-MM-DD`, mặc định là hôm nay theo giờ Việt Nam.
String shareDatesHint(TripSummary trip, {String? today}) {
  final now = today ?? vietnamTime().toIso8601String().substring(0, 10);
  final end = trip.endDate;
  if (end == null || end.compareTo(now) >= 0) return L10n.shareDatesUpcomingHint;
  return _dateRange(trip) ?? L10n.shareDatesUpcomingHint;
}

/// Màn "Đăng lên Khám phá" (RD-14d); chuyến đang Công khai thì là "Sửa bài đăng" (TASK-050).
/// Lời kể và hai công tắc là bản nháp của màn, chỉ gửi khi bấm Đăng hoặc Lưu.
///
/// Đóng lại thì trả lượt ghi cho tấm Chia sẻ báo kết quả: đã xong, hoặc còn đang chờ khi người dùng đóng giữa chừng.
/// Đóng mà không gửi gì thì trả `null`.
class PublishPostScreen extends ConsumerStatefulWidget {
  const PublishPostScreen({super.key, required this.trip, required this.share, this.today});

  final TripSummary trip;

  /// Trạng thái chia sẻ lúc mở màn, để điền sẵn.
  final TripShare share;
  final String? today;

  @override
  ConsumerState<PublishPostScreen> createState() => _PublishPostScreenState();
}

class _PublishPostScreenState extends ConsumerState<PublishPostScreen> {
  /// Snackbar chỉ ở màn này, không hiện lại ở màn bên dưới sau khi đóng.
  final _messenger = GlobalKey<ScaffoldMessengerState>();
  late final _caption = TextEditingController(text: widget.share.caption);
  late bool _showDates = widget.share.showDates;
  late bool _showCost = widget.share.showCost;

  /// Lượt ghi đang chờ máy chủ.
  Future<Result<TripShare>?>? _pending;
  String? _captionError;

  @override
  void dispose() {
    _caption.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    _messenger.currentState?.hideCurrentSnackBar();
    final pending = ref
        .read(tripShareControllerProvider(widget.trip.id).notifier)
        .publish(caption: _caption.text, showDates: _showDates, showCost: _showCost);
    setState(() {
      _pending = pending;
      _captionError = null;
    });
    final result = await pending;
    if (!mounted) return;
    setState(() => _pending = null);
    // Đã đóng màn trong lúc chờ: tấm bên dưới báo kết quả, đóng thêm lần nữa là đóng nhầm tấm.
    if (result == null || ModalRoute.of(context)?.isCurrent != true) return;
    switch (result) {
      // Hai lỗi thử lại cũng không được thì đóng màn như khi xong (AC-11).
      case Ok() || Err(failure: ApiFailure(code: 'TRIP_NOT_FOUND' || 'COMMUNITY_TRIP_NOT_SHAREABLE')):
        Navigator.of(context).pop(pending);
      case Err(:final failure):
        _showFailure(failure);
    }
  }

  void _showFailure(Failure failure) {
    if (failure case ApiFailure(:final fieldErrors)) {
      final message = fieldErrors.where((e) => e.field == 'caption' && e.messageVi.isNotEmpty).firstOrNull?.messageVi;
      if (message != null) {
        setState(() => _captionError = message);
        return;
      }
    }
    _messenger.currentState?.showSnackBar(SnackBar(content: Text(shareFailureText(context, failure))));
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.share.level == ShareLevel.public;
    final saving = _pending != null;
    return PopScope<Future<Result<TripShare>?>>(
      canPop: !saving,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) Navigator.of(context).pop(_pending);
      },
      child: _scaffold(editing: editing, saving: saving),
    );
  }

  Widget _scaffold({required bool editing, required bool saving}) {
    return ScaffoldMessenger(
      key: _messenger,
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: L10n.close,
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.close),
          ),
          title: Text(editing ? L10n.sharePostEditTitle : L10n.sharePostTitle),
        ),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(AppSize.layoutGutter),
                  children: [
                    _Cover(trip: widget.trip, showDates: _showDates),
                    const SizedBox(height: AppSpace.s3),
                    _captionField(enabled: !saving),
                    const SizedBox(height: AppSpace.s4),
                    Text(L10n.shareViewerTitle, style: AppTypography.titleSm),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(L10n.shareDates),
                      subtitle: Text(shareDatesHint(widget.trip, today: widget.today)),
                      value: _showDates,
                      onChanged: saving ? null : (v) => setState(() => _showDates = v),
                    ),
                    const Divider(height: 1),
                    // Dòng phụ chi phí để trống như tấm Người xem thấy gì: chưa có số tiền của chuyến, không hiện 0.
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(L10n.shareCost),
                      value: _showCost,
                      onChanged: saving ? null : (v) => setState(() => _showCost = v),
                    ),
                    const SizedBox(height: AppSpace.s2),
                    Text(
                      L10n.shareNeverShown,
                      style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSize.layoutGutter,
                  AppSpace.s2,
                  AppSize.layoutGutter,
                  AppSpace.s4,
                ),
                child: AppButton(
                  label: editing ? L10n.save : L10n.sharePostSubmit,
                  block: true,
                  busy: saving,
                  onPressed: _submit,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _captionField({required bool enabled}) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.md),
      borderSide: BorderSide(color: AppColors.border),
    );
    return Semantics(
      label: L10n.sharePostCaptionLabel,
      child: TextField(
        controller: _caption,
        enabled: enabled,
        minLines: 2,
        maxLines: 6,
        textCapitalization: TextCapitalization.sentences,
        inputFormatters: const [_CodePointLimit(_captionMax)],
        onChanged: (_) => setState(() => _captionError = null),
        decoration: InputDecoration(
          hintText: L10n.sharePostCaptionHint,
          errorText: _captionError,
          errorMaxLines: 3,
          counterText: '${_caption.text.runes.length}/$_captionMax',
          filled: true,
          fillColor: AppColors.surface,
          border: border,
          enabledBorder: border,
        ),
      ),
    );
  }
}

/// Ảnh điểm đến đầu tiên, chữ đè: tên chuyến, số ngày, khoảng ngày khi bật. Phần không biết thì bỏ (rule 04).
class _Cover extends StatelessWidget {
  const _Cover({required this.trip, required this.showDates});

  final TripSummary trip;
  final bool showDates;

  @override
  Widget build(BuildContext context) {
    final place = trip.destinations?.firstOrNull?.name;
    final days = trip.calendarDays;
    final range = showDates ? _dateRange(trip) : null;
    final sub = AppTypography.label.copyWith(color: AppOverlay.photoWhite);
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: Stack(
        children: [
          Positioned.fill(child: PlaceImage(name: PlaceImage.keyFor(place ?? ''))),
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: AppOverlay.scrim,
                  stops: [0.4, 0.75, 1],
                ),
              ),
            ),
          ),
          // Chữ dài hoặc cỡ chữ lớn thì khung cao thêm, chữ không tràn.
          Container(
            width: double.infinity,
            constraints: const BoxConstraints(minHeight: 300),
            alignment: Alignment.bottomLeft,
            padding: const EdgeInsets.all(AppSpace.s4),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  trip.title ?? place ?? context.l10n.notDetermined,
                  style: AppTypography.titleXl.copyWith(color: AppOverlay.photoWhite),
                ),
                if (days != null && days > 0) Text(formatDayCount(days), style: sub),
                if (range != null) Text(range, style: sub),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Chặn quá [max] code point: chỉ cắt phần vừa chèn (gõ, dán) trước con trỏ, giữ chữ sau con trỏ, không cắt đôi
/// emoji ghép. `LengthLimitingTextInputFormatter` đếm theo ký tự hiển thị
/// nên 300 emoji ghép vẫn lọt và máy chủ trả 422.
class _CodePointLimit extends TextInputFormatter {
  const _CodePointLimit(this.max);

  final int max;

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final text = newValue.text;
    if (text.runes.length <= max) return newValue;
    final cursor = newValue.selection.isValid ? newValue.selection.end : text.length;
    final after = text.substring(cursor);
    var room = max - after.runes.length;
    if (room < 0) return oldValue;
    final before = StringBuffer();
    for (final character in text.substring(0, cursor).characters) {
      room -= character.runes.length;
      if (room < 0) break;
      before.write(character);
    }
    return TextEditingValue(
      text: '$before$after',
      selection: TextSelection.collapsed(offset: before.length),
    );
  }
}
