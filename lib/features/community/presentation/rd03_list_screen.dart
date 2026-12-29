import 'package:flutter/material.dart';

import '../../../app/app_state.dart';
import '../../../app/shell/app_bottom_nav.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_mascot.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/place_image.dart';
import '../../assistant/presentation/assistant_screen.dart';
import '../data/rd03_data.dart';
import '../data/rd09_data.dart';
import '../../trips/data/rd13_data.dart';
import 'rd03_chat_screen.dart';
import 'rd09_style.dart';
import 'rd50/rd50_flow.dart';

class Rd03ListScreen extends StatefulWidget {
  const Rd03ListScreen({super.key});

  @override
  State<Rd03ListScreen> createState() => _Rd03ListScreenState();
}

class _Rd03ListScreenState extends State<Rd03ListScreen> {
  int _tab = 0;
  bool _searching = false;
  final TextEditingController _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  AppState get _app => AppScope.read(context);

  void _refresh() {
    if (mounted) setState(() {});
  }

  void _openChat(Rd03Chat chat, {Rd03Message? target}) {
    Rd03Data.markRead(chat);
    _refresh();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => Rd03ChatScreen(
          chatKey: chat.key,
          onChanged: _refresh,
          highlightIndex: target == null ? null : chat.messages.indexOf(target),
        ),
      ),
    );
  }

  void _openNewChat() {
    final people = Rd03Data.peopleFor(_app);
    showAppSheet<void>(
      context: context,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s2, AppSpace.s4, AppSpace.s3),
            child: Row(
              children: [
                Expanded(
                  child: Text(L10n.rd03WhoToChat, style: AppTypography.titleLg.copyWith(color: AppColors.textPrimary)),
                ),
                AppIconButton(
                  icon: Icons.close,
                  label: L10n.close,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.6),
            child: ListView.separated(
              shrinkWrap: true,
              padding: const EdgeInsets.fromLTRB(AppSpace.s4, 0, AppSpace.s4, AppSpace.s5),
              itemCount: people.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpace.s1),
              itemBuilder: (ctx, i) {
                final name = people[i];
                final author = Rd03Data.people[name] ?? Rd09Author(Rd03Data.initialsOf(name), Rd03Data.toneOf(name), name);
                return Material(
                  color: AppColors.surface.withValues(alpha: 0),
                  borderRadius: BorderRadius.circular(AppRadius.card),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(AppRadius.card),
                    onTap: () {
                      Navigator.of(context).pop();
                      _openChat(Rd03Data.openDirect(name, _app));
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s2, vertical: AppSpace.s2),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: AppSize.touchMin),
                        child: Row(
                          children: [
                            Rd03Avatar(name: name, author: author, size: 44),
                            const SizedBox(width: AppSpace.s3),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    name,
                                    style: AppTypography.body.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w600),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    '@${Rd03Data.usernames[name] ?? ''}',
                                    style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            Icon(Icons.chevron_right, color: AppColors.textMuted),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyState(int tab) {
    final (title, hint, mood) = switch (tab) {
      0 => (L10n.rd03EmptyAllTitle, L10n.rd03EmptyAllHint, MascotMood.hi),
      1 => (L10n.rd03EmptyUnreadTitle, '', MascotMood.happy),
      2 => (L10n.rd03EmptyGroupsTitle, L10n.rd03EmptyGroupsHint, MascotMood.hi),
      4 => (L10n.rd03SearchEmptyTitle, L10n.rd03SearchEmptyHint, MascotMood.oops),
      _ => (L10n.rd03EmptyDirectTitle, L10n.rd03EmptyDirectHint, MascotMood.hi),
    };
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s6, AppSpace.s5, AppSpace.s6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppMascot(size: 96, mood: mood),
            const SizedBox(height: AppSpace.s4),
            Text(
              title,
              textAlign: TextAlign.center,
              style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w700),
            ),
            if (hint.isNotEmpty) ...[
              const SizedBox(height: AppSpace.s2),
              Text(
                hint,
                textAlign: TextAlign.center,
                style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _chatRow(Rd03Chat chat) {
    final unread = chat.unread > 0;
    final titleStyle = AppTypography.bodyLg
        .copyWith(color: AppColors.textPrimary, fontWeight: unread ? FontWeight.w700 : FontWeight.w600);
    final subStyle = AppTypography.bodyMd
        .copyWith(color: unread ? AppColors.textPrimary : AppColors.textSecondary, fontWeight: unread ? FontWeight.w600 : FontWeight.w400);
    return Material(
      color: AppColors.surface.withValues(alpha: 0),
      child: InkWell(
        onTap: () => _openChat(chat),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4 + AppSpace.s1, vertical: AppSpace.s2 + AppSpace.s1 / 2),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSize.touchMin + AppSpace.s3),
            child: Row(
              children: [
                Rd03Avatar(
                  name: chat.name,
                  size: 56,
                  photo: chat.avatarPhoto,
                  author: Rd03Data.people[chat.name],
                  initials: chat.avatarInitials,
                  tone: chat.avatarTone,
                ),
                const SizedBox(width: AppSpace.s3 + 2),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(chat.name, style: titleStyle, maxLines: 1, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 2),
                      Text(
                        Rd03Data.listRowSubtitle(chat),
                        style: subStyle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpace.s2),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      Rd03Data.listRowTime(chat),
                      style: AppTypography.caption.copyWith(color: AppColors.textMuted),
                      maxLines: 1,
                    ),
                    const SizedBox(height: AppSpace.s1),
                    if (unread)
                      Container(
                        constraints: const BoxConstraints(minWidth: 22, minHeight: 22),
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: Text(
                          '${chat.unread}',
                          style: AppTypography.caption.copyWith(
                            color: AppColors.onPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      )
                    else if (Rd03Data.isMuted(chat, _app))
                      Icon(Icons.dark_mode_outlined, size: 17, color: AppColors.textMuted),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _assistantRow() {
    return Material(
      color: AppColors.surface.withValues(alpha: 0),
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const AssistantScreen()),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4 + AppSpace.s1, vertical: AppSpace.s2 + AppSpace.s1 / 2),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSize.touchMin + AppSpace.s3),
            child: Row(
              children: [
                Rd03Avatar.bot(size: 56),
                const SizedBox(width: AppSpace.s3 + 2),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        L10n.rd03AssistantName,
                        style: AppTypography.bodyLg.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        L10n.rd03AssistantSub,
                        style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _searchBody(List<Rd03Chat> all) {
    final q = Rd13Data.bare(_query.text);
    if (q.isEmpty) return const SizedBox.shrink();
    final names = all.where((c) => Rd13Data.bare(c.name).contains(q)).toList();
    final hits = Rd03Data.searchAll(all, _query.text);
    if (names.isEmpty && hits.isEmpty) {
      return _emptyState(4);
    }
    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpace.s5),
      children: [
        if (names.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s3, AppSpace.s4, AppSpace.s1),
            child: Text(L10n.rd03Conversations, style: AppTypography.titleSm.copyWith(color: AppColors.textMuted)),
          ),
          for (final chat in names) _chatRow(chat),
        ],
        if (hits.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s3, AppSpace.s4, AppSpace.s1),
            child: Text(L10n.rd03Messages, style: AppTypography.titleSm.copyWith(color: AppColors.textMuted)),
          ),
          for (final (chat, message) in hits)
            _searchHitRow(chat, message),
        ],
      ],
    );
  }

  Widget _searchHitRow(Rd03Chat chat, Rd03Message message) {
    final author = chat.isGroup || message.author != null
        ? (message.isBot
            ? Rd09Author('', '', L10n.rd03AssistantName)
            : Rd03Data.people[message.author ?? ''])
        : null;
    return Material(
      color: AppColors.surface.withValues(alpha: 0),
      child: InkWell(
        onTap: () => _openChat(chat, target: message),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4 + AppSpace.s1, vertical: AppSpace.s2 + AppSpace.s1 / 2),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 72),
            child: Row(
              children: [
                Rd03Avatar(
                  name: chat.name,
                  size: 48,
                  photo: message.isBot ? null : chat.avatarPhoto,
                  author: author,
                  initials: chat.avatarInitials,
                  tone: chat.avatarTone,
                  bot: message.isBot,
                ),
                const SizedBox(width: AppSpace.s3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(chat.name, style: AppTypography.body.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w600), maxLines: 1, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 2),
                      Text(
                        '${Rd03Data.senderName(message)}: ${Rd03Data.preview(message)}',
                        style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpace.s2),
                Text(message.hour ?? message.day ?? '', style: AppTypography.caption.copyWith(color: AppColors.textMuted)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _tabBar() {
    const labels = [
      L10n.rd03TabAll, L10n.rd03TabUnread,
      L10n.rd03TabGroups, L10n.rd03TabDirect,
    ];
    return SizedBox(
      height: AppSize.touchMin,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4 + AppSpace.s1),
        itemCount: labels.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpace.s5 - AppSpace.s1 / 2),
        itemBuilder: (ctx, i) {
          final selected = i == _tab;
          return Semantics(
            selected: selected,
            button: true,
            child: InkWell(
              onTap: () {
                setState(() => _tab = i);
                Scrollable.ensureVisible(ctx, alignment: 0.5, duration: AppMotion.fast);
              },
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Text(
                    labels[i],
                    style: AppTypography.bodyLg.copyWith(
                      color: selected ? AppColors.textPrimary : AppColors.textMuted,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (selected)
                    Positioned(
                      left: 0, right: 0, bottom: AppSpace.s1,
                      child: Container(
                        height: AppSpace.s1 * 0.75,
                        decoration: BoxDecoration(
                          color: AppColors.textPrimary,
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final all = Rd03Data.visibleChats(_app);
    final filtered = switch (_tab) {
      1 => all.where((c) => c.unread > 0).toList(),
      2 => all.where((c) => c.isGroup).toList(),
      3 => all.where((c) => !c.isGroup).toList(),
      _ => all,
    };
    return Scaffold(
      backgroundColor: AppColors.background,
      bottomNavigationBar: _searching ? null : AppBottomNav(
        index: 3,
        onSelect: (i) {
          if (i == 3) return;
          Navigator.of(context).pop();
        },
        onCreate: () {
          Rd50Flow.open(context);
        },
      ),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpace.s1, AppSpace.s4, AppSpace.s2, AppSpace.s2),
              child: Row(
                children: [
                  if (_searching) ...[
                    AppIconButton(
                      icon: Icons.arrow_back,
                      label: L10n.rd03StopSearch,
                      onPressed: () {
                        _query.clear();
                        setState(() => _searching = false);
                      },
                    ),
                    Expanded(
                      child: TextField(
                        controller: _query,
                        maxLength: 40,
                        autofocus: true,
                        decoration: InputDecoration(
                          prefixIcon: Icon(Icons.search, size: 20, color: AppColors.textMuted),
                          hintText: L10n.rd03SearchHint,
                          border: OutlineInputBorder(
                            borderSide: BorderSide.none,
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                          filled: true,
                          fillColor: AppColors.surface,
                          counterText: '',
                        ),
                        style: AppTypography.body.copyWith(color: AppColors.textPrimary),
                        onChanged: (_) => _refresh(),
                      ),
                    ),
                  ] else ...[
                    const SizedBox(width: AppSpace.s5 - AppSpace.s1),
                    Expanded(
                      child: Text(
                        L10n.rd03Title,
                        style: AppTypography.titleXl.copyWith(color: AppColors.textPrimary),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    AppIconButton(icon: Icons.search, label: L10n.rd03Search,
                        onPressed: () => setState(() => _searching = true)),
                    AppIconButton(icon: Icons.edit_outlined, label: L10n.rd03NewChat,
                        onPressed: _openNewChat),
                  ],
                ],
              ),
            ),
            if (!_searching)
              Padding(padding: const EdgeInsets.only(top: AppSpace.s2), child: _tabBar()),
            const SizedBox(height: AppSpace.s1),
            Expanded(
              child: _searching
                  ? _searchBody(all)
                  : filtered.isEmpty && _tab != 0
                      ? _emptyState(_tab)
                      : ListView(
                          padding: const EdgeInsets.only(bottom: AppSpace.s5),
                          children: [
                            if (_tab == 0) _assistantRow(),
                            if (filtered.isEmpty) _emptyState(_tab),
                            for (final chat in filtered) _chatRow(chat),
                          ],
                        ),
            ),
          ],
        ),
      ),
    );
  }
}

class Rd03Avatar extends StatelessWidget {
  const Rd03Avatar({
    super.key,
    required this.name,
    this.size = 44,
    this.photo,
    this.author,
    this.initials = '',
    this.tone = 'a',
    this.bot = false,
  });

  final String name;
  final double size;
  final String? photo;
  final Rd09Author? author;
  final String initials;
  final String tone;
  final bool bot;

  factory Rd03Avatar.bot({double size = 44}) => Rd03Avatar(
        name: L10n.rd03AssistantName,
        size: size,
        bot: true,
      );

  @override
  Widget build(BuildContext context) {
    if (bot) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: AppColors.primaryContainer, shape: BoxShape.circle),
        alignment: Alignment.center,
        child: AppMascot(size: size * 0.9, mood: MascotMood.hi),
      );
    }
    if (photo != null && photo!.isNotEmpty) {
      return ClipOval(
        child: SizedBox(
          width: size,
          height: size,
          child: PlacePhoto(name: photo!),
        ),
      );
    }
    return Rd09Style.avatar(
      author ?? Rd09Author(initials, tone, name),
      size: size,
      isMe: name == L10n.rd03You,
    );
  }
}
