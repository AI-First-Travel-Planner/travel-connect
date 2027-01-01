import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/result/failure.dart';
import '../../../../core/result/result.dart';
import '../../../../core/shared/community/presentation/community_sheets.dart';
import '../../../../core/shared/community/presentation/community_widgets.dart';
import '../../../../core/shared/trip_members/domain/trip_members.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../state/trip_members_controller.dart';

const _nameMax = 30;

/// Thêm người chưa có tài khoản. Trả người vừa thêm; lỗi thì ở lại tấm, giữ chữ đã gõ.
Future<TripMember?> showAddNamedSheet(BuildContext context, String tripId) => showModalBottomSheet<TripMember>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheet) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(sheet).bottom),
        child: _AddNamedSheet(tripId: tripId),
      ),
    );

class _AddNamedSheet extends ConsumerStatefulWidget {
  const _AddNamedSheet({required this.tripId});

  final String tripId;

  @override
  ConsumerState<_AddNamedSheet> createState() => _AddNamedSheetState();
}

class _AddNamedSheetState extends ConsumerState<_AddNamedSheet> {
  final _name = TextEditingController();
  bool _busy = false;
  Failure? _failure;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final name = _name.text.trim();
    if (_busy || name.isEmpty) return;
    setState(() {
      _busy = true;
      _failure = null;
    });
    final result = await ref.read(tripMembersControllerProvider(widget.tripId).notifier).addNamed(name);
    if (!mounted) return;
    switch (result) {
      case Ok(:final value):
        Navigator.pop(context, value);
      case Err(:final failure):
        setState(() {
          _busy = false;
          _failure = failure;
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final failure = _failure;
    return CommunitySheet(
      title: l.collabAddNamedTitle,
      subtitle: l.collabAddNamedBody,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.s5, vertical: AppSpace.s2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppField(
              label: l.collabNameLabel,
              error: failure == null ? null : communityFailureText(context, failure),
              child: Semantics(
                label: l.collabNameLabel,
                child: TextField(
                  controller: _name,
                  autofocus: true,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.done,
                  inputFormatters: [LengthLimitingTextInputFormatter(_nameMax)],
                  decoration: const InputDecoration(border: InputBorder.none),
                  onChanged: (_) => setState(() => _failure = null),
                  onSubmitted: (_) => _add(),
                ),
              ),
            ),
            const SizedBox(height: AppSpace.s4),
            AppButton(
              label: l.collabAddConfirm,
              block: true,
              busy: _busy,
              onPressed: _name.text.trim().isEmpty ? null : _add,
            ),
          ],
        ),
      ),
    );
  }
}
