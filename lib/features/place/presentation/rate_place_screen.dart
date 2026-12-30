import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_icons.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/di/account_display_name.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/result/failure.dart';
import '../../../core/shared/community/presentation/community_widgets.dart';
import '../../../core/widgets/app_widgets.dart';
import '../domain/place_review.dart';
import '../state/place_review_controller.dart';
import 'widgets/place_review_section.dart';

/// Lời đánh giá tối đa theo page spec RD-06k; contract cho tới 1000 (TASK-184 §11 A2).
const int reviewContentMaxLength = 500;

enum _Sending { submit, remove }

/// RD-06k viết, sửa, xoá đánh giá của mình (TASK-184, FR-T184-4 đến 6).
/// Đóng lúc đang gửi thì lệnh vẫn chạy tới cùng, kết quả vẫn vào RD-06 (§6 luật 5).
class RatePlaceScreen extends ConsumerStatefulWidget {
  const RatePlaceScreen({super.key, required this.placeId, required this.placeName, required this.stars, this.current});

  final String placeId;
  final String placeName;

  /// Số sao chọn sẵn.
  final int stars;

  /// Đánh giá đang sửa; `null` là chấm lần đầu.
  final PlaceReview? current;

  @override
  ConsumerState<RatePlaceScreen> createState() => _RatePlaceScreenState();
}

class _RatePlaceScreenState extends ConsumerState<RatePlaceScreen> {
  late final _content = TextEditingController(text: widget.current?.content);
  late int _stars = widget.stars;
  _Sending? _sending;
  String? _contentError;

  /// Lời cũ dài hơn giới hạn thì giữ đủ, không cắt chữ của người dùng (§6 luật 12).
  late final int _maxLength = math.max(reviewContentMaxLength, _content.text.characters.length);

  @override
  void dispose() {
    _content.dispose();
    super.dispose();
  }

  void _submit() => _run(
    _Sending.submit,
    (actions) => actions.submit(widget.placeId, stars: _stars, content: _content.text),
    done: widget.current == null ? context.l10n.placeReviewSent : context.l10n.placeReviewUpdated,
  );

  void _remove(PlaceReview current) => _run(
    _Sending.remove,
    (actions) => actions.remove(widget.placeId, current),
    done: context.l10n.placeReviewRemoved,
  );

  /// Màn này và cả RD-06 có thể đã đóng khi có kết quả, nên mọi thứ cần sau đó phải lấy trước.
  Future<void> _run(
    _Sending kind,
    Future<ReviewResult> Function(PlaceReviewActions actions) send, {
    required String done,
  }) async {
    if (_sending != null) return;
    final root = rootMessengerOf(context);
    final navigator = Navigator.of(context);
    final route = ModalRoute.of(context)!;
    setState(() {
      _sending = kind;
      _contentError = null;
    });
    final result = await send(ref.read(placeReviewActionsProvider));
    // Đang trượt ra cũng là đã đóng: đóng thêm lần nữa sẽ đóng nhầm RD-06.
    final isOpen = mounted && route.isActive;
    switch (result) {
      case ReviewDone(:final undo):
        if (isOpen) route.isCurrent ? navigator.pop() : navigator.removeRoute(route);
        // Đã đóng màn thì gửi xong không báo gì; xoá xong vẫn báo để còn Hoàn tác.
        if (isOpen || kind == _Sending.remove) _report(root, done, undo);
        return;
      case ReviewFailed(:final failure):
        final contentError = isOpen ? _contentErrorOf(failure) : null;
        if (contentError == null) showCommunityFailure(root, failure);
        if (mounted) {
          setState(() {
            _sending = null;
            _contentError = contentError;
          });
        }
      case ReviewDropped():
        if (mounted) setState(() => _sending = null);
    }
  }

  static String? _contentErrorOf(Failure failure) => failure is ApiFailure
      ? failure.fieldErrors.where((e) => e.field == 'content').firstOrNull?.messageVi
      : null;

  static void _report(ScaffoldMessengerState root, String text, Future<ReviewResult> Function()? undo) {
    if (!root.mounted) return;
    final screen = _visibleScaffold(root);
    if (screen == null) return;
    showCommunitySnack(
      screen,
      text,
      onUndo: undo == null
          ? null
          : () async {
              if (await undo() case ReviewFailed(:final failure)) showCommunityFailure(root, failure);
            },
    );
  }

  /// `Scaffold` trên cùng còn mở, để báo ở màn đang xem như [showCommunityFailure]: RD-09 và vài tấm có messenger riêng,
  /// báo ở messenger ngoài cùng thì khuất sau chúng.
  static BuildContext? _visibleScaffold(ScaffoldMessengerState root) {
    BuildContext? top;
    void visit(Element element) {
      if (element is StatefulElement && element.state is ScaffoldState && (ModalRoute.of(element)?.isActive ?? true)) {
        top = element;
      }
      element.visitChildren(visit);
    }

    root.context.visitChildElements(visit);
    return top;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final current = widget.current;
    final busy = _sending != null;
    final name = ref.watch(accountDisplayNameProvider) ?? L10n.meUnnamed;
    return Scaffold(
      backgroundColor: AppColors.background,
      // `Scaffold` không đẩy thanh chân lên trên bàn phím nên tự chừa chỗ; nhờ là thanh chân mà snackbar nằm trên nút.
      bottomNavigationBar: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: _Footer(
          children: [
            AppButton(
              label: current == null ? l10n.placeReviewSubmit : l10n.placeReviewSave,
              block: true,
              busy: _sending == _Sending.submit,
              onPressed: busy ? null : _submit,
            ),
            if (current != null)
              TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.error,
                  minimumSize: const Size.fromHeight(AppSize.touchMin),
                ),
                onPressed: busy ? null : () => _remove(current),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (_sending == _Sending.remove) ...[
                      const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2)),
                      const SizedBox(width: AppSpace.s2),
                    ],
                    Flexible(
                      child: Text(l10n.placeReviewDelete, textAlign: TextAlign.center, style: AppTypography.label),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _TopBar(title: widget.placeName),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSize.layoutGutter),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        CommunityAvatar(name: name, photo: ref.watch(accountAvatarProvider)),
                        const SizedBox(width: AppSpace.s3),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(name, style: AppTypography.label.copyWith(color: AppColors.textPrimary)),
                              Text(
                                l10n.placeReviewVisibility,
                                style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpace.s4),
                    ReviewStarPicker(value: _stars, onChanged: busy ? null : (n) => setState(() => _stars = n)),
                    const SizedBox(height: AppSpace.s1),
                    Semantics(
                      container: true,
                      liveRegion: true,
                      child: Text(
                        l10n.placeReviewStarWord('$_stars'),
                        textAlign: TextAlign.center,
                        style: AppTypography.label.copyWith(color: AppColors.textPrimary),
                      ),
                    ),
                    const SizedBox(height: AppSpace.s4),
                    Semantics(
                      label: l10n.placeReviewContentHint,
                      textField: true,
                      child: TextField(
                        controller: _content,
                        enabled: !busy,
                        maxLength: _maxLength,
                        minLines: 4,
                        maxLines: 8,
                        textCapitalization: TextCapitalization.sentences,
                        onChanged: (_) {
                          if (_contentError != null) setState(() => _contentError = null);
                        },
                        decoration: InputDecoration(
                          hintText: l10n.placeReviewContentHint,
                          errorText: _contentError,
                          errorMaxLines: 3,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Nút đóng và tên nơi.
class _TopBar extends StatelessWidget {
  const _TopBar({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      border: Border(bottom: BorderSide(color: AppColors.border)),
    ),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(AppSpace.s1, AppSpace.s2, AppSpace.s2, AppSpace.s2),
      child: Row(
        children: [
          Semantics(
            container: true,
            child: AppIconButton(
              icon: AppIcons.x,
              label: context.l10n.communityClose,
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          ),
          const SizedBox(width: AppSpace.s1),
          Expanded(
            child: Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.titleSm.copyWith(color: AppColors.textPrimary),
            ),
          ),
        ],
      ),
    ),
  );
}

/// Chân màn: nút chính, dưới là nút xoá.
class _Footer extends StatelessWidget {
  const _Footer({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: AppColors.background,
      border: Border(top: BorderSide(color: AppColors.border)),
    ),
    child: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSize.layoutGutter, vertical: AppSpace.s3),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
      ),
    ),
  );
}
