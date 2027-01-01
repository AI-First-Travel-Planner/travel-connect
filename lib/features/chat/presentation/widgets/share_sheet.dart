import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_icons.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/result/failure.dart';
import '../../../../core/result/result.dart';
import '../../../../core/shared/community/domain/community_models.dart';
import '../../../../core/shared/community/presentation/community_widgets.dart';
import '../../../../core/shared/community/presentation/post_sheet_frame.dart';
import '../../../../core/shared/saved/domain/saved_models.dart';
import '../../../../core/shared/saved/state/saved_controller.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../../core/widgets/state_view.dart';
import '../../domain/chat_repository.dart';
import '../../state/chat_contacts_controller.dart';
import '../../state/chat_share_controller.dart';
import 'conversation_row.dart';

/// Tấm "Gửi cho ai?" (RD-09f). [place] đi kèm khi gửi một nơi: máy chủ chỉ nhận nơi đã lưu, nên nơi chưa lưu thì nút
/// thành "Lưu và gửi".
Future<void> showShareSheet(BuildContext context, ShareItem item, {SavedPlace? place}) async {
  final messenger = ScaffoldMessenger.of(context);
  final sent = await showPostSheet<String>(
    context,
    builder: (_) => _ShareSheet(item: item, place: place, caller: messenger),
  );
  if (sent != null && context.mounted) showCommunitySnack(context, sent);
}

class _ShareSheet extends ConsumerStatefulWidget {
  const _ShareSheet({required this.item, required this.place, required this.caller});

  final ShareItem item;
  final SavedPlace? place;

  /// Messenger của màn mở tấm, dùng khi tấm đã đóng trước lúc gửi xong.
  final ScaffoldMessengerState caller;

  @override
  ConsumerState<_ShareSheet> createState() => _ShareSheetState();
}

class _ShareSheetState extends ConsumerState<_ShareSheet> {
  final _note = TextEditingController();
  final _picked = <String, AuthorRef>{};
  final _sent = <String>{};
  final _notSent = <String>{};
  bool _sending = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _toggle(BuildContext context, AuthorRef person) {
    final id = person.accountId;
    if (!_picked.containsKey(id) && _picked.length == shareMaxPeople) {
      return showCommunitySnack(context, context.l10n.postSendLimit(shareMaxPeople));
    }
    setState(() {
      if (_picked.remove(id) == null) _picked[id] = person;
      _notSent.remove(id);
    });
  }

  /// Lưu nơi nếu chưa lưu; người dùng đã thấy chữ "Lưu và gửi".
  Future<Failure?> _ensureSaved() async {
    final place = widget.place;
    if (place == null) return null;
    final notifier = ref.read(savedPlacesProvider.notifier);
    if (ref.read(savedPlacesProvider).hasError) ref.invalidate(savedPlacesProvider);
    try {
      final saved = await ref.read(savedPlacesProvider.future);
      return saved.of(place.id) == null ? await notifier.save(place) : null;
    } on Failure catch (failure) {
      return failure;
    }
  }

  /// [context] nằm dưới messenger của tấm.
  Future<void> _send(BuildContext context) async {
    final l10n = context.l10n;
    final route = ModalRoute.of(context);
    final caller = widget.caller;
    final share = ref.read(chatShareProvider);
    final picked = {..._picked};
    final note = _note.text;
    setState(() => _sending = true);

    final unsaved = await _ensureSaved();
    final result =
        unsaved == null ? await share.send(widget.item, picked.keys.toSet(), note) : Err<Set<String>>(unsaved);

    final sent = switch (result) { Ok(:final value) => value, Err() => const <String>{} };
    final missed = [for (final p in picked.values) if (!sent.contains(p.accountId)) p];
    final got = picked.length - missed.length;
    String text(BuildContext context) => switch (result) {
          Err(:final failure) => communityFailureText(context, failure),
          Ok() when missed.isEmpty =>
            got == 1 ? l10n.postSentOne(picked.values.single.displayName) : l10n.postSentCount(got),
          Ok() => switch (missed.map((p) => p.displayName).join(', ')) {
              final names when got == 0 => l10n.postNotSent(names),
              final names => l10n.postSentSome(got, names),
            },
        };
    // Tấm đã đóng thì không pop nữa (sẽ đóng nhầm màn dưới), báo ở màn đó.
    if (!context.mounted || !(route?.isCurrent ?? false)) {
      if (caller.mounted) caller.showSnackBar(SnackBar(content: Text(text(caller.context))));
      return;
    }
    if (result is Ok && missed.isEmpty) return Navigator.of(context).pop(text(context));
    setState(() {
      _sending = false;
      if (result is Err) return;
      _picked.clear();
      _sent.addAll(sent);
      _notSent
        ..clear()
        ..addAll(missed.map((p) => p.accountId));
    });
    showCommunitySnack(context, text(context));
  }

  @override
  Widget build(BuildContext context) => PostSheetFrame(
        footer: Material(color: AppColors.surface, child: Builder(builder: _footer)),
        builder: (context, maxHeight) => ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxHeight),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              PostSheetHeader(title: context.l10n.postSendTitle, subtitle: widget.place?.name),
              Flexible(child: _people(context)),
              _message(context),
            ],
          ),
        ),
      );

  Widget _people(BuildContext context) {
    final contacts = ref.watch(chatContactsProvider);
    // Đổi phiên thì không hiện người của phiên trước trong lúc đọc lại.
    if (contacts.value case final list? when !contacts.isReloading) {
      final people = list.items;
      if (people.isEmpty && !list.hasMore) return StateView.empty(message: context.l10n.postSendEmpty);
      return ListView.builder(
        shrinkWrap: true,
        padding: EdgeInsets.zero,
        itemCount: people.length + (list.hasMore ? 1 : 0),
        itemBuilder: (context, i) => i < people.length
            ? _row(context, people[i])
            : ChatMoreFooter(list: list, onLoadMore: ref.read(chatContactsProvider.notifier).loadMore),
      );
    }
    if (contacts.error case final error? when !contacts.isLoading) {
      return StateView.failure(error, onRetry: () => ref.invalidate(chatContactsProvider));
    }
    return const StateView.loading();
  }

  Widget _row(BuildContext context, AuthorRef person) {
    final l10n = context.l10n;
    final sent = _sent.contains(person.accountId);
    final notSent = _notSent.contains(person.accountId);
    final checked = _picked.containsKey(person.accountId);
    final username = person.username;
    final note = sent ? l10n.postSentRow : notSent ? l10n.postNotSentRow : username == null ? null : '@$username';
    return MergeSemantics(
      child: Semantics(
        checked: checked || sent,
        enabled: !sent && !_sending,
        child: InkWell(
          // Người đã nhận thì khoá, để không gửi trùng.
          onTap: sent || _sending ? null : () => _toggle(context, person),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: chatGutter, vertical: AppSpace.s2),
            child: Row(
              children: [
                CommunityAvatar(name: person.displayName, photo: person.avatar, size: AppSize.touchMin),
                const SizedBox(width: AppSpace.s3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(person.displayName, style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary)),
                      if (note != null)
                        Text(
                          note,
                          style: AppTypography.bodySm.copyWith(
                            color: notSent ? AppColors.error : AppColors.textSecondary,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpace.s3),
                Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: checked ? AppColors.primary : null,
                    border: sent
                        ? null
                        : Border.all(color: checked ? AppColors.primary : AppColors.border, width: 2),
                  ),
                  child: checked || sent
                      ? Icon(AppIcons.check, size: 16, color: sent ? AppColors.primary : AppColors.onPrimary)
                      : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Bấm gửi thì nơi này sẽ được lưu. Chưa biết đã lưu hay chưa thì cũng nói trước.
  bool get _saves {
    final place = widget.place;
    return place != null && ref.watch(savedPlacesProvider).value?.of(place.id) == null;
  }

  /// Nằm ở thân tấm chứ không ở chân: snackbar hiện trên chân nên che ô này, không che dòng của từng người.
  Widget _message(BuildContext context) {
    final l10n = context.l10n;
    final style = AppTypography.body;
    return Padding(
      padding: const EdgeInsets.fromLTRB(chatGutter, AppSpace.s2, chatGutter, 0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _note,
            enabled: !_sending,
            minLines: 1,
            maxLines: 3,
            keyboardType: TextInputType.multiline,
            textCapitalization: TextCapitalization.sentences,
            inputFormatters: [LengthLimitingTextInputFormatter(shareMaxText)],
            style: style.copyWith(color: AppColors.textPrimary),
            decoration: InputDecoration(
              hintText: l10n.postSendMessage,
              hintStyle: style.copyWith(color: AppColors.textMuted),
              filled: true,
              fillColor: AppColors.background,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: AppSpace.s4, vertical: AppSpace.s3),
            ),
          ),
          if (_saves)
            Padding(
              padding: const EdgeInsets.only(top: AppSpace.s3),
              child: Text(
                l10n.postSendSaveNote,
                style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
              ),
            ),
        ],
      ),
    );
  }

  Widget _footer(BuildContext context) {
    final l10n = context.l10n;
    final saves = _saves;
    final count = _picked.length;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(chatGutter, AppSpace.s3, chatGutter, AppSpace.s4),
        child: AppButton(
          label: switch (count) {
            < 2 => saves ? l10n.postSendSave : l10n.postSend,
            _ => saves ? l10n.postSendSaveCount(count) : l10n.postSendCount(count),
          },
          icon: AppIcons.paperPlaneTilt,
          block: true,
          busy: _sending,
          onPressed: count == 0 ? null : () => _send(context),
        ),
      ),
    );
  }
}
