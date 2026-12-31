import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_icons.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/export/file_export_service.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/l10n/strings.dart';
import '../../../../core/result/failure.dart';
import '../../../../core/result/result.dart';
import '../../../../core/shared/community/presentation/community_sheets.dart';
import '../../../../core/shared/community/presentation/community_widgets.dart';
import '../../../../core/shared/trip_members/domain/trip_members.dart';
import '../../../../core/shared/trip_members/state/trip_members_providers.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../../core/widgets/state_view.dart';
import '../../state/trip_members_controller.dart';

/// Tấm "Mời bằng mã" (RD-13d).
Future<void> showJoinCodeSheet(BuildContext context, String tripId) =>
    showAppSheet<void>(context: context, child: _JoinCodeSheet(tripId: tripId));

class _JoinCodeSheet extends ConsumerStatefulWidget {
  const _JoinCodeSheet({required this.tripId});

  final String tripId;

  @override
  ConsumerState<_JoinCodeSheet> createState() => _JoinCodeSheetState();
}

class _JoinCodeSheetState extends ConsumerState<_JoinCodeSheet> {
  TripJoinCode? _code;

  /// Lỗi lấy mã lần đầu; đổi mã lỗi thì báo ở [_note], giữ mã cũ.
  Failure? _failure;
  bool _busy = false;

  /// Câu báo trong tấm: snackbar nằm dưới tấm nên không thấy.
  String? _note;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool renew = false}) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _failure = null;
      _note = null;
    });
    final result = await ref.read(tripMembersRepositoryProvider).joinCode(widget.tripId, renew: renew);
    if (!mounted) return;
    // Không còn là Trưởng nhóm, không còn trong chuyến: thử lại cũng vậy, để màn dưới đọc lại.
    if (result case Err(:final failure) when isStaleMembersFailure(failure)) {
      final root = rootMessengerOf(context);
      ref.invalidate(tripMembersControllerProvider(widget.tripId));
      if (ModalRoute.of(context)?.isCurrent ?? false) Navigator.pop(context);
      return showCommunityFailure(root, failure);
    }
    final l = context.l10n;
    setState(() {
      _busy = false;
      switch (result) {
        case Ok(:final value):
          _code = value;
          if (renew) _note = l.collabCodeRenewed;
        case Err(:final failure) when _code == null:
          _failure = failure;
        case Err(:final failure):
          _note = communityFailureText(context, failure);
      }
    });
  }

  Future<void> _copy(String code) async {
    await Clipboard.setData(ClipboardData(text: code));
    if (mounted) setState(() => _note = context.l10n.collabCodeCopied);
  }

  Future<void> _send(TripJoinCode code) async {
    final l = context.l10n;
    final result = await ref.read(textShareServiceProvider).shareText(l.collabCodeMessage(code.code, code.joinUrl));
    if (!mounted) return;
    if (result case Err(:final failure)) setState(() => _note = communityFailureText(context, failure));
  }

  /// Bỏ phần lẻ dưới một giờ để đồng hồ máy lệch vài phút không thành 8 ngày.
  static int _daysLeft(DateTime expiresAt) => max(1, (expiresAt.difference(DateTime.now()).inHours / 24).ceil());

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return CommunitySheet(
      title: l.collabInviteByCode,
      subtitle: l.collabCodeBody,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.s5, vertical: AppSpace.s2),
        child: switch ((_code, _failure)) {
          (final code?, _) => _content(code),
          (_, final failure?) => StateView.failure(failure, onRetry: _load),
          _ => Semantics(
              label: l.stateLoading,
              child: const SizedBox(height: 160, child: Center(child: CircularProgressIndicator())),
            ),
        },
      ),
    );
  }

  Widget _content(TripJoinCode code) {
    final l = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          // Đọc từng ký tự.
          label: '${L10n.noticeCodeLabel} ${code.code.split('').join(' ')}',
          excludeSemantics: true,
          child: Container(
            padding: const EdgeInsets.all(AppSpace.s4),
            decoration: BoxDecoration(
              color: AppColors.surfaceVariant,
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                code.code,
                style: AppTypography.display.copyWith(color: AppColors.textPrimary, letterSpacing: 6),
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpace.s2),
        Text(
          l.collabCodeDays(_daysLeft(code.expiresAt)),
          textAlign: TextAlign.center,
          style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
        ),
        if (_note case final note?)
          Padding(
            padding: const EdgeInsets.only(top: AppSpace.s2),
            child: Semantics(
              liveRegion: true,
              child: Text(
                note,
                textAlign: TextAlign.center,
                style: AppTypography.bodySm.copyWith(color: AppColors.textPrimary),
              ),
            ),
          ),
        const SizedBox(height: AppSpace.s4),
        Row(
          children: [
            Expanded(
              child: AppButton(
                label: l.collabCodeCopy,
                icon: AppIcons.copy,
                variant: AppButtonVariant.tonal,
                block: true,
                onPressed: _busy ? null : () => _copy(code.code),
              ),
            ),
            const SizedBox(width: AppSpace.s3),
            Expanded(
              child: AppButton(
                label: l.collabCodeSend,
                icon: AppIcons.shareNetwork,
                block: true,
                onPressed: _busy ? null : () => _send(code),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpace.s2),
        AppButton(
          label: l.collabCodeRenew,
          variant: AppButtonVariant.text,
          block: true,
          busy: _busy,
          onPressed: () => _load(renew: true),
        ),
      ],
    );
  }
}
