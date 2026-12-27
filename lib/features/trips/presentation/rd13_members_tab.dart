import 'package:flutter/material.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/models/models.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_mascot.dart';
import '../../../core/widgets/app_widgets.dart';
import '../data/rd13_data.dart';
import 'rd13_shell.dart';
import 'rd13_style.dart';

class Rd13MembersTab extends StatefulWidget {
  const Rd13MembersTab({super.key, required this.trip, required this.onChanged, this.embedded = false});

  final Trip trip;
  final VoidCallback onChanged;
  final bool embedded;

  @override
  State<Rd13MembersTab> createState() => _Rd13MembersTabState();
}

class _Rd13MembersTabState extends State<Rd13MembersTab> {
  final TextEditingController _query = TextEditingController();
  final TextEditingController _guestName = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    _guestName.dispose();
    super.dispose();
  }

  Rd13State get _state => Rd13Data.stateOf(widget.trip.id);

  void _refresh() {
    setState(widget.onChanged);
  }

  void _toast(String text) => Rd13Style.toast(context, text);

  void _addAction(Offset anchor) {
    showDialog<void>(
      context: context,
      barrierColor: AppColors.textPrimary.withValues(alpha: 0.56),
      barrierDismissible: true,
      builder: (ctx) => Align(
        alignment: Alignment.bottomRight,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpace.s1, AppSpace.s1, AppSpace.s4, AppSpace.s4),
          child: Material(
            color: AppColors.surface.withValues(alpha: 0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final (icon, kind) in const [
                  (Icons.person_add_alt_1_outlined, 0),
                  (Icons.alternate_email, 1),
                  (Icons.tag, 2),
                ]) ...[
                  Semantics(
                    button: true,
                    label: switch (kind) {
                      0 => L10n.rd13AddGuest,
                      1 => L10n.rd13InviteByUsername,
                      _ => L10n.rd13InviteByCode,
                    },
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: AppSize.touchMin),
                      child: Material(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(AppSize.touchMin / 2),
                        elevation: AppElevation.dialog,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(AppSize.touchMin / 2),
                          onTap: () {
                            Navigator.pop(ctx);
                            switch (kind) {
                              case 0:
                                _openGuest();
                              case 1:
                                _openUserSearch();
                              case 2:
                                _openCode();
                            }
                          },
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(AppSpace.s1, AppSpace.s1, AppSpace.s4, AppSpace.s1),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                CircleAvatar(
                                  radius: 20,
                                  backgroundColor: AppColors.surfaceVariant,
                                  child: Icon(icon, color: AppColors.primary, size: 20),
                                ),
                                const SizedBox(width: AppSpace.s2),
                                Text(
                                  switch (kind) {
                                    0 => L10n.rd13AddGuest,
                                    1 => L10n.rd13InviteByUsername,
                                    _ => L10n.rd13InviteByCode,
                                  },
                                  style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpace.s2),
                ],
                GestureDetector(
                  onTap: () => Navigator.pop(ctx),
                  child: CircleAvatar(
                    radius: 28,
                    backgroundColor: AppColors.primary,
                    child: Icon(Icons.close, color: AppColors.onPrimary),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _openGuest() {
    _guestName.clear();
    showAppSheet<void>(
      context: context,
      child: StatefulBuilder(
        builder: (ctx, setSheet) => SingleChildScrollView(
          padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: AppSpace.s3),
              Rd13Style.sheetHeader(L10n.rd13AddGuestTitle, subtitle: L10n.rd13AddGuestHint, onClose: () => Navigator.pop(ctx)),
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s2, AppSpace.s5, AppSpace.s5),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: _guestName,
                      maxLength: 30,
                      buildCounter: (_, {required currentLength, required isFocused, required maxLength}) => null,
                      style: AppTypography.body.copyWith(color: AppColors.textPrimary),
                      decoration: InputDecoration(
                        labelText: L10n.rd13Name,
                        hintText: L10n.rd13Name,
                        filled: true,
                        fillColor: AppColors.surfaceVariant,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppSpace.s4 + 2),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      onChanged: (_) => setSheet(() {}),
                    ),
                    const SizedBox(height: AppSpace.s3),
                    AppButton(
                      label: L10n.rd13Add,
                      onPressed: _guestName.text.trim().isEmpty
                          ? null
                          : () {
                              final name = _guestName.text.trim();
                              final state = _state;
                              if (state.members.any((n) => n.toLowerCase() == name.toLowerCase())) {
                                _toast(L10n.rd13NameExists);
                                return;
                              }
                              state.members.add(name);
                              state.log.insert(
                                0,
                                Rd13Log(
                                  memberIndex: 0,
                                  text: '${L10n.rd13AddedGuest} $name',
                                  at: Rd13Data.nowDayLabel(),
                                  hour: Rd13Data.nowTime(),
                                ),
                              );
                              Navigator.pop(ctx);
                              _refresh();
                              _toast('${L10n.rd13AddedGuest} $name');
                            },
                      block: true,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openUserSearch() {
    _query.clear();
    showAppSheet<void>(
      context: context,
      child: StatefulBuilder(
        builder: (ctx, setSheet) => SizedBox(
          height: MediaQuery.sizeOf(ctx).height - AppSpace.s6 - MediaQuery.paddingOf(ctx).top,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: AppSpace.s3),
              Rd13Style.sheetHeader(L10n.rd13InviteSheetTitle, onClose: () => Navigator.pop(ctx)),
              Rd13Style.searchField(
                controller: _query,
                hint: L10n.rd13SearchUserHint,
                maxLength: 40,
                autofocus: true,
                onChanged: (_) => setSheet(() {}),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.only(bottom: AppSpace.s4),
                  children: _userResults(state: _state, setSheet: setSheet),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _userResults({required Rd13State state, required StateSetter setSheet}) {
    final results = Rd13Data.searchUsers(state, _query.text);
    if (results.isEmpty) {
      return [Rd13Style.emptyState(L10n.rd13UserNotFound, L10n.rd13UserNotFoundHint, mood: MascotMood.oops)];
    }
    return [
      for (var i = 0; i < results.length; i++) ...[
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: Rd13Style.rowMinHeight),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.s5, vertical: AppSpace.s2),
            child: Row(
              children: [
                Rd13Style.avatar(results[i].$1, index: i),
                const SizedBox(width: AppSpace.s3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        results[i].$1,
                        style: AppTypography.subtitle.copyWith(color: AppColors.textPrimary),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text('@${results[i].$2}', style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
                    ],
                  ),
                ),
                if (state.members.contains(results[i].$1))
                  Text(L10n.rd13AlreadyJoined, style: AppTypography.bodySm.copyWith(color: AppColors.textMuted))
                else if (state.invites.any((x) => x.name == results[i].$1 && x.status == 'sent'))
                  Text(L10n.rd13InviteSent, style: AppTypography.bodySm.copyWith(color: AppColors.primary))
                else
                  AppButton(
                    label: L10n.rd13InviteShort,
                    variant: AppButtonVariant.tonal,
                    onPressed: () {
                      state.invites.removeWhere((x) => x.name == results[i].$1);
                      state.invites.add(Rd13Invite(name: results[i].$1, status: 'sent'));
                      state.log.insert(
                        0,
                        Rd13Log(
                          memberIndex: 0,
                          text: '${L10n.rd13Invited} ${results[i].$1}',
                          at: Rd13Data.nowDayLabel(),
                          hour: Rd13Data.nowTime(),
                        ),
                      );
                      setSheet(() {});
                      _refresh();
                      _toast('${L10n.rd13Invited} ${results[i].$1}');
                    },
                  ),
              ],
            ),
          ),
        ),
      ],
    ];
  }

  void _openCode() {
    final state = _state;
    showAppSheet<void>(
      context: context,
      child: StatefulBuilder(
        builder: (ctx, setSheet) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: AppSpace.s3),
            Rd13Style.sheetHeader(L10n.rd13InviteByCode, onClose: () => Navigator.pop(ctx)),
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s2, AppSpace.s3, AppSpace.s5),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: AppSpace.s5, horizontal: AppSpace.s3),
            decoration: BoxDecoration(
              color: AppColors.primaryContainer,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    state.codeFor(widget.trip.title),
                    style: AppTypography.numeral.copyWith(
                      color: AppColors.onPrimaryContainer,
                      letterSpacing: 6,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpace.s1),
                Text(L10n.rd13CodeValid, style: AppTypography.bodySm.copyWith(color: AppColors.onPrimaryContainer)),
              ],
            ),
          ),
                  const SizedBox(height: AppSpace.s3),
                  Row(
                    children: [
                      Expanded(
                        child: AppButton(
                          label: L10n.rd13CopyCode,
                          variant: AppButtonVariant.tonal,
                          icon: Icons.copy_outlined,
                          onPressed: () => _toast(L10n.rd13CodeCopied),
                        ),
                      ),
                      const SizedBox(width: AppSpace.s2),
                      Expanded(
                        child: AppButton(
                          label: L10n.rd13ShareCode,
                          icon: Icons.share_outlined,
                          onPressed: () => _toast(L10n.rd13ShareHint),
                        ),
                      ),
                    ],
                  ),
                  AppButton(
                    label: L10n.rd13ChangeCode,
                    variant: AppButtonVariant.text,
                    onPressed: () {
                      state.codeIndex++;
                      setSheet(() {});
                      _refresh();
                      _toast(L10n.rd13OldCodeInvalid);
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openMember(int index) async {
    final state = _state;
    final name = state.memberName(index);
    if (index > 0 && !state.accounts.containsKey(name)) {
      _openUserSearch();
      return;
    }
    final out = await showAppSheet<bool>(
      context: context,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: AppSpace.s3),
          Rd13Style.sheetHeader(name, subtitle: index == 0 ? L10n.rd13Leader : '@${state.accounts[name] ?? ''}', onClose: () => Navigator.pop(context)),
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s2, AppSpace.s3, AppSpace.s5),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (index > 0)
                  AppButton(
                    label: L10n.rd13RemoveFromTrip,
                    variant: AppButtonVariant.text,
                    onPressed: () => Navigator.pop(context, true),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
    if (out == true && mounted) {
      final confirmed = await showAppDialog(
        context: context,
        title: '${L10n.rd13RemoveTitle} $name?',
        message: L10n.rd13RemoveBody,
        cancel: L10n.cancel,
        confirm: L10n.rd13RemoveConfirm,
        destructive: true,
      );
      if (confirmed == true && context.mounted) {
        state.removeMember(index);
        _refresh();
        _toast('${L10n.rd13Removed} $name');
      }
    }
  }

  Future<void> _openInvite(int index) async {
    final state = _state;
    if (index >= state.invites.length) return;
    final invite = state.invites[index];
    final action = await showAppSheet<String>(
      context: context,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: AppSpace.s3),
          Rd13Style.sheetHeader(invite.name, subtitle: _inviteStatus(invite.status), onClose: () => Navigator.pop(context)),
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s2, AppSpace.s3, AppSpace.s5),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppButton(
                  label: invite.status == 'sent' ? L10n.rd13Remind : L10n.rd13InviteAgain,
                  variant: AppButtonVariant.tonal,
                  onPressed: () => Navigator.pop(context, 'resend'),
                ),
                AppButton(
                  label: invite.status == 'sent' ? L10n.rd13Recall : L10n.rd13Delete,
                  variant: AppButtonVariant.text,
                  onPressed: () => Navigator.pop(context, 'recall'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
    if (action == null || !context.mounted) return;
    if (action == 'resend') {
      state.invites[index] = Rd13Invite(name: invite.name, status: 'sent');
      _refresh();
      _toast(invite.status == 'sent' ? '${L10n.rd13Reminded} ${invite.name}' : '${L10n.rd13Invited} ${invite.name}');
    } else {
      state.invites.removeAt(index);
      _refresh();
      _toast(invite.status == 'sent' ? L10n.rd13InviteRecalled : L10n.rd13Deleted);
    }
  }

  String _inviteStatus(String status) => switch (status) {
        'sent' => L10n.rd13InviteWaiting,
        'no' => L10n.rd13InviteDeclined,
        _ => L10n.rd13InviteExpired,
      };

  void _respondRequest(int index, bool approve) {
    final state = _state;
    if (index >= state.requests.length) return;
    final req = state.requests.removeAt(index);
    if (approve) {
      if (!state.members.contains(req.name)) state.members.add(req.name);
      state.accounts[req.name] = req.username;
      state.invites.removeWhere((x) => x.name == req.name);
      state.log.insert(
        0,
        Rd13Log(
          memberIndex: state.members.indexOf(req.name),
          text: L10n.rd13JoinedTrip,
          at: Rd13Data.nowDayLabel(),
          hour: Rd13Data.nowTime(),
        ),
      );
      _toast('${req.name} ${L10n.rd13JoinedTrip}');
    } else {
      _toast('${L10n.rd13Declined} ${req.name}');
    }
    _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final state = _state;
    final payerCount = state.payerCount ?? state.linkedCount;
    return Rd13ShellBody(
      embedded: widget.embedded,
      appBar: AppBar(
        leading: AppIconButton(icon: Icons.arrow_back, label: L10n.back, onPressed: () => Navigator.of(context).maybePop()),
        title: Text(widget.trip.title, style: AppTypography.titleLg, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      floatingActionButton: Builder(
        builder: (buttonContext) => FloatingActionButton(
          onPressed: () {
            final box = buttonContext.findRenderObject() as RenderBox;
            _addAction(box.localToGlobal(Offset.zero));
          },
          tooltip: L10n.rd13AddPerson,
          child: const Icon(Icons.person_add_alt_1),
        ),
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(AppSpace.s4, 0, AppSpace.s4, AppSpace.s6 + 48),
        children: [
          for (var i = 0; i < state.requests.length; i++) ...[
            _RequestCard(
              request: state.requests[i],
              index: i,
              onRespond: (ok) => _respondRequest(i, ok),
            ),
            const SizedBox(height: AppSpace.s3),
          ],
          Container(
            decoration: Rd13Style.card(shadows: AppShadows.card),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (var i = 0; i < state.members.length; i++) ...[
                  if (i > 0) const Divider(height: 1),
                  _MemberRow(
                    name: i == 0 ? L10n.rd13You : state.members[i],
                    subtitle: i == 0
                        ? L10n.rd13Leader
                        : (state.accounts.containsKey(state.members[i])
                            ? '@${state.accounts[state.members[i]]}'
                            : L10n.rd13NoAccount),
                    avatarIndex: i,
                    isSelf: i == 0,
                    onTap: i == 0 ? null : () => _openMember(i),
                  ),
                ],
              ],
            ),
          ),
          if (state.members.length > payerCount) ...[
            const SizedBox(height: AppSpace.s3),
            Container(
              padding: const EdgeInsets.all(AppSpace.s4),
              decoration: Rd13Style.card(shadows: AppShadows.card),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.groups_outlined, color: AppColors.primary),
                      const SizedBox(width: AppSpace.s2),
                      Expanded(
                        child: Text(
                          '${L10n.rd13CostFor} $payerCount ${L10n.rd13People}',
                          style: AppTypography.body.copyWith(color: AppColors.textPrimary),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpace.s2),
                  AppButton(
                    label: '${L10n.rd13CountFor} ${state.members.length} ${L10n.rd13People}',
                    variant: AppButtonVariant.tonal,
                    block: true,
                    onPressed: () {
                      state.payerCount = state.members.length;
                      _refresh();
                      _toast('${L10n.rd13CostFor} ${state.payerCount} ${L10n.rd13People}');
                    },
                  ),
                ],
              ),
            ),
          ],
          if (state.invites.isNotEmpty) ...[
            const SizedBox(height: AppSpace.s4),
            Text(L10n.rd13InvitedHeading, style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary)),
            const SizedBox(height: AppSpace.s1),
            Text(L10n.rd13InvitedHint, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
            const SizedBox(height: AppSpace.s2),
            Container(
              decoration: Rd13Style.card(shadows: AppShadows.card),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  for (var i = 0; i < state.invites.length; i++) ...[
                    if (i > 0) const Divider(height: 1),
                    _MemberRow(
                      name: state.invites[i].name,
                      subtitle: _inviteStatus(state.invites[i].status),
                      avatarIndex: i + 1,
                      highlight: state.invites[i].status == 'sent',
                      onTap: () => _openInvite(i),
                    ),
                  ],
                ],
              ),
            ),
          ],
          if (state.members.length < 2 && state.invites.isEmpty && state.requests.isEmpty)
            Rd13Style.emptyState(L10n.rd13InviteOthersTitle, L10n.rd13InviteOthersHint),
        ],
      ),
    );
  }
}

class _RequestCard extends StatelessWidget {
  const _RequestCard({required this.request, required this.index, required this.onRespond});

  final Rd13Request request;
  final int index;
  final ValueChanged<bool> onRespond;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpace.s4),
      decoration: BoxDecoration(
        color: AppColors.primaryContainer,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Rd13Style.avatar(request.name, index: index + 2),
              const SizedBox(width: AppSpace.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(request.name, style: AppTypography.titleMd.copyWith(color: AppColors.onPrimaryContainer)),
                    Text(L10n.rd13WantsToJoin, style: AppTypography.bodySm.copyWith(color: AppColors.onPrimaryContainer)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.s3),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: L10n.rd13DeclineShort,
                  variant: AppButtonVariant.secondary,
                  onPressed: () => onRespond(false),
                ),
              ),
              const SizedBox(width: AppSpace.s2),
              Expanded(
                child: AppButton(label: L10n.rd13Approve, onPressed: () => onRespond(true)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MemberRow extends StatelessWidget {
  const _MemberRow({
    required this.name,
    required this.subtitle,
    required this.avatarIndex,
    this.isSelf = false,
    this.highlight = false,
    this.onTap,
  });

  final String name;
  final String subtitle;
  final int avatarIndex;
  final bool isSelf;
  final bool highlight;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final title = Row(
      children: [
        Rd13Style.avatar(name, index: avatarIndex, isSelf: isSelf),
        const SizedBox(width: AppSpace.s3),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: AppTypography.subtitle.copyWith(color: AppColors.textPrimary), maxLines: 1, overflow: TextOverflow.ellipsis),
              Text(
                subtitle,
                style: AppTypography.bodySm.copyWith(color: highlight ? AppColors.primary : AppColors.textSecondary),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        if (onTap != null) Icon(Icons.chevron_right, color: AppColors.textMuted),
      ],
    );
    if (onTap == null) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s2, AppSpace.s4, AppSpace.s2),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: Rd13Style.rowMinHeight),
          child: title,
        ),
      );
    }
    return Semantics(
      button: true,
      label: name,
      child: Material(
        color: AppColors.surface.withValues(alpha: 0),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s2, AppSpace.s4, AppSpace.s2),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: Rd13Style.rowMinHeight),
              child: title,
            ),
          ),
        ),
      ),
    );
  }
}
