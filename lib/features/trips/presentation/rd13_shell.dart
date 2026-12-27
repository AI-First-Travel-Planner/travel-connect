import 'package:flutter/material.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/models/models.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_widgets.dart';
import '../data/rd13_data.dart';
import 'rd13_log_tab.dart';
import 'rd13_members_tab.dart';
import 'rd13_polls_tab.dart';
import 'rd13_style.dart';

class Rd13Shell extends StatefulWidget {
  const Rd13Shell({super.key, required this.trip, this.initialTab = 'members', this.onChanged});

  final Trip trip;
  final String initialTab;
  final VoidCallback? onChanged;

  @override
  State<Rd13Shell> createState() => _Rd13ShellState();
}

class _Rd13ShellState extends State<Rd13Shell> {
  late int _index = _tabKeys(widget.trip).indexOf(widget.initialTab).clamp(0, 3);

  void _change() {
    widget.onChanged?.call();
    if (mounted) setState(() {});
  }

  void _openTab(String tab) {
    final index = _tabKeys(widget.trip).indexOf(tab);
    if (index < 0) return;
    setState(() => _index = index);
  }

  @override
  Widget build(BuildContext context) {
    final state = Rd13Data.stateOf(widget.trip.id);
    final keys = _tabKeys(widget.trip);
    final tab = keys[_index];
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: AppIconButton(icon: Icons.arrow_back, label: L10n.back, onPressed: () => Navigator.of(context).maybePop()),
        title: Text(widget.trip.title, style: AppTypography.titleLg, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      body: Column(
        children: [
          Rd13Style.subNav(
            [
              (L10n.rd13TabMembers, 'members', tab == 'members', false),
              if (widget.trip.hasPlan) (L10n.rd13TabPolls, 'polls', tab == 'polls', false),
              (L10n.rd13TabActivity, 'log', tab == 'log', state.clash != null),
              (L10n.rd13TabManage, 'manage', tab == 'manage', false),
            ],
            _openTab,
          ),
          Expanded(
            child: switch (tab) {
              'polls' => Rd13PollsTab(trip: widget.trip, onChanged: _change, embedded: true),
              'log' => Rd13LogTab(trip: widget.trip, onChanged: _change, onOpenTab: _openTab, embedded: true),
              'manage' => _ManageBody(trip: widget.trip, onOpenTab: _openTab),
              _ => Rd13MembersTab(trip: widget.trip, onChanged: _change, embedded: true),
            },
          ),
        ],
      ),
    );
  }
}

class Rd13ShellBody extends StatelessWidget {
  const Rd13ShellBody({
    super.key,
    required this.embedded,
    required this.appBar,
    required this.child,
    this.floatingActionButton,
  });

  final bool embedded;
  final PreferredSizeWidget appBar;
  final Widget child;
  final Widget? floatingActionButton;

  @override
  Widget build(BuildContext context) {
    if (embedded) {
      return Stack(
        children: [
          child,
          if (floatingActionButton != null)
            Positioned(
              right: AppSpace.s4,
              bottom: AppSpace.s4,
              child: floatingActionButton!,
            ),
        ],
      );
    }
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: appBar,
      floatingActionButton: floatingActionButton,
      body: child,
    );
  }
}

List<String> _tabKeys(Trip trip) => [
      'members',
      if (trip.hasPlan) 'polls',
      'log',
      'manage',
    ];

class _ManageBody extends StatelessWidget {
  const _ManageBody({required this.trip, required this.onOpenTab});

  final Trip trip;
  final ValueChanged<String> onOpenTab;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s3, AppSpace.s4, AppSpace.s5),
      children: [
        _ManageLink(
          icon: Icons.groups_outlined,
          label: L10n.rd13TabMembers,
          onTap: () => onOpenTab('members'),
        ),
        if (trip.hasPlan)
          _ManageLink(
            icon: Icons.poll_outlined,
            label: L10n.rd13TabPolls,
            onTap: () => onOpenTab('polls'),
          ),
        _ManageLink(
          icon: Icons.history_outlined,
          label: L10n.rd13TabActivity,
          onTap: () => onOpenTab('log'),
        ),
      ],
    );
  }
}

class _ManageLink extends StatelessWidget {
  const _ManageLink({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpace.s2),
      decoration: Rd13Style.card(shadows: AppShadows.card),
      child: Material(
        color: AppColors.surface.withValues(alpha: 0),
        borderRadius: BorderRadius.circular(Rd13Style.radiusCard),
        child: InkWell(
          borderRadius: BorderRadius.circular(Rd13Style.radiusCard),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s2, AppSpace.s4, AppSpace.s2),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AppSize.touchMin + AppSpace.s4),
              child: Row(
                children: [
                  Icon(icon, color: AppColors.primary),
                  const SizedBox(width: AppSpace.s3),
                  Expanded(child: Text(label, style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary))),
                  Icon(Icons.chevron_right, color: AppColors.textMuted),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
