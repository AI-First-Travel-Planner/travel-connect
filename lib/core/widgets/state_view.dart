import 'dart:async';

import 'package:flutter/material.dart';

import '../design_system/tokens/app_colors.dart';
import '../design_system/tokens/app_dimens.dart';
import '../design_system/tokens/app_typography.dart';
import '../l10n/l10n_context.dart';
import '../result/failure.dart';
import 'app_button.dart';
import 'app_mascot.dart';
import 'skeleton.dart';

// ST-LOADING: dưới 300 ms không hiện khung xương để khỏi nháy; quá 10 giây thêm dòng chờ.
const Duration stateViewSkeletonDelay = Duration(milliseconds: 300);
const Duration stateViewLongWaitDelay = Duration(seconds: 10);

const double _mascotSize = 132;

enum _Kind { loading, empty, failure }

/// Khối 4 trạng thái dùng chung (SCR-EU-S02): đang tải, rỗng, lỗi, mất mạng.
/// Không tự gọi API; màn truyền `onRetry` và hành động.
class StateView extends StatelessWidget {
  const StateView.loading({super.key, this.skeleton})
      : _kind = _Kind.loading,
        message = null,
        detail = null,
        actionLabel = null,
        onAction = null,
        allDone = false,
        failure = null,
        onRetry = null;

  /// Chỉ nhận một cặp nhãn và hành động: trạng thái rỗng tối đa một nút chính (ST-EMPTY).
  const StateView.empty({super.key, this.message, this.detail, this.actionLabel, this.onAction, this.allDone = false})
      : _kind = _Kind.empty,
        skeleton = null,
        failure = null,
        onRetry = null;

  const StateView.failure(Object this.failure, {super.key, required VoidCallback this.onRetry})
      : _kind = _Kind.failure,
        skeleton = null,
        message = null,
        detail = null,
        actionLabel = null,
        onAction = null,
        allDone = false;

  final _Kind _kind;
  final Widget? skeleton;
  final String? message;

  /// Câu phụ dưới câu chính của trạng thái rỗng.
  final String? detail;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool allDone;
  final Object? failure;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return switch (_kind) {
      _Kind.loading => _LoadingView(skeleton: skeleton),
      _Kind.empty => _MessageView(
          mood: allDone ? MascotMood.happy : MascotMood.hi,
          message: message ?? context.l10n.stateEmptyDefault,
          detail: detail,
          actionLabel: onAction == null ? null : actionLabel,
          onAction: onAction,
        ),
      _Kind.failure => _failureView(context),
    };
  }

  Widget _failureView(BuildContext context) {
    final l10n = context.l10n;
    final error = failure;
    if (error is OfflineFailure) {
      return _MessageView(
        mood: MascotMood.sleep,
        message: l10n.stateOfflineMessage,
        actionLabel: l10n.stateRetry,
        onAction: onRetry,
      );
    }
    // Câu chính luôn là MSG-ERR, không hiện câu của máy chủ (DESIGN.md "States").
    final correlationId = switch (error) {
      ApiFailure(:final correlationId) => correlationId,
      ServerFailure(:final correlationId) => correlationId,
      UnauthenticatedFailure(:final correlationId) => correlationId,
      _ => null,
    };
    return _MessageView(
      mood: MascotMood.oops,
      message: l10n.stateErrorMessage,
      detail: (correlationId == null || correlationId.isEmpty) ? null : l10n.stateErrorReference(correlationId),
      actionLabel: l10n.stateRetry,
      onAction: onRetry,
    );
  }
}

class _MessageView extends StatelessWidget {
  const _MessageView({required this.mood, required this.message, this.detail, this.actionLabel, this.onAction});

  final MascotMood mood;
  final String message;
  final String? detail;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpace.s5),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ExcludeSemantics(child: AppMascot(size: _mascotSize, mood: mood)),
            const SizedBox(height: AppSpace.s4),
            // liveRegion: trạng thái đổi thì trình đọc màn hình đọc lại câu.
            Semantics(
              liveRegion: true,
              child: Text(
                message,
                textAlign: TextAlign.center,
                style: AppTypography.body.copyWith(color: AppColors.textPrimary),
              ),
            ),
            if (detail != null) ...[
              const SizedBox(height: AppSpace.s2),
              Text(
                detail!,
                textAlign: TextAlign.center,
                style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
              ),
            ],
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: AppSpace.s5),
              AppButton(label: actionLabel!, onPressed: onAction),
            ],
          ],
        ),
      ),
    );
  }
}

class _LoadingView extends StatefulWidget {
  const _LoadingView({this.skeleton});

  final Widget? skeleton;

  @override
  State<_LoadingView> createState() => _LoadingViewState();
}

class _LoadingViewState extends State<_LoadingView> {
  Timer? _skeletonTimer;
  Timer? _longWaitTimer;
  bool _showSkeleton = false;
  bool _showLongWait = false;

  @override
  void initState() {
    super.initState();
    _skeletonTimer = Timer(stateViewSkeletonDelay, () => setState(() => _showSkeleton = true));
    _longWaitTimer = Timer(stateViewLongWaitDelay, () => setState(() => _showLongWait = true));
  }

  @override
  void dispose() {
    _skeletonTimer?.cancel();
    _longWaitTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Không dùng SizedBox.expand: cha có chiều cao không giới hạn (Column, ListView) sẽ vỡ layout.
    if (!_showSkeleton) return const SizedBox.shrink();
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          widget.skeleton ?? const Skeleton(),
          if (_showLongWait)
            Padding(
              padding: const EdgeInsets.all(AppSpace.s4),
              child: Semantics(
                liveRegion: true,
                child: Text(
                  context.l10n.stateLoadingLong,
                  textAlign: TextAlign.center,
                  style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
