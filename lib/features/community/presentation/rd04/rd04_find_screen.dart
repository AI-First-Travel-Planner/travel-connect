import 'package:flutter/material.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_overlay.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_mascot.dart';
import '../../../../core/widgets/place_image.dart';
import '../../data/rd04_data.dart';
import '../../data/rd08_data.dart';
import '../../data/rd09_data.dart';
import '../../data/rd10_data.dart';
import '../rd08_profile_screen.dart';
import '../rd09_comments_sheet.dart';
import '../rd09_style.dart';
import '../rd10_shared_trip_screen.dart';
import '../rd06/rd06_screen.dart';
import '../rd42/rd42_give_screen.dart';
import 'rd04_event_screen.dart';

class Rd04FindScreen extends StatefulWidget {
  const Rd04FindScreen({super.key, this.state});

  final Rd04State? state;

  @override
  State<Rd04FindScreen> createState() => _Rd04FindScreenState();
}

class _Rd04FindScreenState extends State<Rd04FindScreen> {
  late final Rd04State _state = widget.state ?? Rd04State();
  final _query = TextEditingController();
  final _tabs = ScrollController();
  final _focus = FocusNode();
  final _tabKeys = List.generate(8, (_) => GlobalKey());

  @override
  void initState() {
    super.initState();
    _query.text = _state.query;
    _focus.addListener(_refresh);
  }

  @override
  void dispose() {
    _focus.dispose();
    _query.dispose();
    _tabs.dispose();
    super.dispose();
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  void _setQuery(String value) {
    if (_query.text != value) {
      _query.value = TextEditingValue(
        text: value,
        selection: TextSelection.collapsed(offset: value.length),
      );
    }
    _state.setQuery(value);
    if (_tabs.hasClients && _tabs.offset != 0) _tabs.jumpTo(0);
    _refresh();
  }

  void _selectTab(int tab) {
    _state.keepQuery();
    setState(() => _state.tab = tab);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _state.tab != tab) return;
      final target = _tabKeys[tab].currentContext;
      if (target == null) return;
      Scrollable.ensureVisible(
        target,
        alignment: 0.5,
        duration: AppMotion.base,
        curve: AppMotion.easeStandard,
      );
    });
  }

  void _openResult(int kind, Object value) {
    _state.keepQuery();
    if (kind == 6 && value is Rd04Event) {
      Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => Rd04EventScreen(
            event: value,
            state: _state,
            onChanged: _refresh,
          ),
        ),
      );
      return;
    }
    if (value is String && kind == 0) {
      Rd08Flow.open(context: context, name: value, onChanged: _refresh);
      return;
    }
    if (value is Rd09Post && kind == 1) {
      Rd09Flow.openPost(context: context, postId: value.id, onChanged: _refresh);
      return;
    }
    if (value is Rd04Trip && kind == 2) {
      Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => Rd10SharedTripScreen(tripId: value.id, onChanged: _refresh),
        ),
      );
      return;
    }
    if (kind == 5 && value is Rd04Tour) {
      rd06OpenPlace(context, value.name);
      return;
    }
    if (kind == 3 && value is Rd04Place) {
      rd06OpenPlace(context, value.name);
      return;
    }
    if (kind == 4 && value is Rd04Stay) {
      rd06OpenPlace(context, value.name);
    }
  }

  Future<void> _openContribute() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => const Rd42GiveScreen()),
    );
    if (mounted) setState(() {});
  }

  void _toggleFollow(String name) {
    Rd08Data.setFollowing(name, !Rd08Data.isFollowing(name));
    _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final results = Rd04Data.resultsFor(_state.query);
    final tabIndices = [0, for (var i = 1; i <= 7; i++) if (results[i - 1].isNotEmpty) i];
    final active = tabIndices.contains(_state.tab) ? _state.tab : 0;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpace.s1, AppSpace.s2, AppSpace.s4, AppSpace.s2),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    tooltip: L10n.back,
                    icon: Icon(Icons.arrow_back, color: AppColors.textPrimary),
                  ),
                  Expanded(
                    child: Container(
                      height: AppSize.touchMin,
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        boxShadow: AppShadows.card,
                        border: Border.all(
                          width: 2,
                          color: _focus.hasFocus ? AppColors.primary : AppOverlay.transparent,
                        ),
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                      child: Row(
                        children: [
                          const SizedBox(width: AppSpace.s4),
                          Icon(Icons.search, size: 20, color: AppColors.textSecondary),
                          const SizedBox(width: AppSpace.s2),
                          Expanded(
                            child: TextField(
                              focusNode: _focus,
                              controller: _query,
                              autofocus: _state.query.isEmpty,
                              onSubmitted: (_) => _state.keepQuery(),
                              textInputAction: TextInputAction.search,
                              maxLength: 60,
                              style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary),
                              decoration: InputDecoration(
                                counterText: '',
                                isCollapsed: true,
                                contentPadding: EdgeInsets.zero,
                                border: InputBorder.none,
                                hintText: L10n.rd04SearchHint,
                                hintStyle: AppTypography.bodyMd.copyWith(color: AppColors.textMuted),
                              ),
                              onChanged: _setQuery,
                            ),
                          ),
                          if (_state.query.isNotEmpty)
                            IconButton(
                              onPressed: () {
                                _query.clear();
                                _setQuery('');
                                _focus.requestFocus();
                              },
                              tooltip: L10n.rd04ClearQuery,
                              icon: Icon(Icons.close, size: 18, color: AppColors.textSecondary),
                            )
                          else
                            const SizedBox(width: AppSpace.s2),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: _state.query.trim().isEmpty
                  ? _buildEmptyQuery()
                  : tabIndices.length < 2
                      ? _buildNoResult()
                      : Column(
                          children: [
                            SizedBox(
                              height: AppSize.touchMin,
                              child: SingleChildScrollView(
                                controller: _tabs,
                                scrollDirection: Axis.horizontal,
                                padding: const EdgeInsets.symmetric(horizontal: 20),
                                child: Row(
                                  spacing: 22,
                                  children: [
                                    for (final tab in tabIndices)
                                      _resultTab(tab, active, results),
                                  ],
                                ),
                              ),
                            ),
                            Divider(height: 1, color: AppColors.border),
                            Expanded(
                              child: active == 0
                                  ? _buildAllGroups(results)
                                  : ListView.builder(
                                      key: ValueKey((active, _state.query)),
                                      padding: const EdgeInsets.only(bottom: AppSpace.s6),
                                      itemCount: results[active - 1].length + 1,
                                      itemBuilder: (_, i) {
                                        if (i == results[active - 1].length) {
                                          return Padding(
                                            padding: const EdgeInsets.symmetric(vertical: AppSpace.s4),
                                            child: Text(
                                              L10n.rd04End,
                                              textAlign: TextAlign.center,
                                              style: AppTypography.caption.copyWith(color: AppColors.textMuted),
                                            ),
                                          );
                                        }
                                        return _row(active - 1, results[active - 1][i]);
                                      },
                                    ),
                            ),
                          ],
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _resultTab(int tab, int active, List<List<Object>> results) {
    final selected = tab == active;
    final label = tab == 0
        ? L10n.rd04All
        : '${Rd04Data.tabLabels[tab - 1]} · ${Rd04Data.badge(results[tab - 1].length)}';
    return Semantics(
      key: _tabKeys[tab],
      button: true,
      selected: selected,
      child: InkWell(
        onTap: () => _selectTab(tab),
        child: Container(
          alignment: Alignment.center,
          constraints: const BoxConstraints(minWidth: AppSize.touchMin),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: selected ? AppColors.textPrimary : AppOverlay.transparent,
                width: 3,
              ),
            ),
          ),
          child: Text(
            label,
            style: AppTypography.bodyMd.copyWith(
              fontWeight: FontWeight.w700,
              color: selected ? AppColors.textPrimary : AppColors.textMuted,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyQuery() {
    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpace.s5),
      children: [
        if (_state.recent.isNotEmpty) ...[
          _sectionHeader(L10n.rd04Recent, action: L10n.rd50ClearAll, onAction: () {
            _state.clearAllRecent();
            _refresh();
          }),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Wrap(
              spacing: AppSpace.s2,
              runSpacing: AppSpace.s2,
              children: [
                for (final item in _state.recent)
                  _chip(item, icon: Icons.schedule, onPressed: () => _setQuery(item),
                    onDelete: () => setState(() => _state.recent.remove(item)),
                  ),
              ],
            ),
          ),
        ],
        const SizedBox(height: AppSpace.s2),
        _sectionHeader(L10n.rd04Hints),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Wrap(
            spacing: AppSpace.s2,
            runSpacing: AppSpace.s2,
            children: [
              for (final hint in Rd04Data.hints)
                _chip(hint, onPressed: () => _setQuery(hint)),
            ],
          ),
        ),
        if (_state.recent.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpace.s6, 56, AppSpace.s6, AppSpace.s6),
            child: Column(
              children: [
                const AppMascot(size: 132, mood: MascotMood.hi),
                const SizedBox(height: AppSpace.s3),
                Text(
                  L10n.rd04MascotTitle,
                  textAlign: TextAlign.center,
                  style: AppTypography.subtitle.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: AppSpace.s2),
                Text(
                  L10n.rd04MascotBody,
                  textAlign: TextAlign.center,
                  style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildNoResult() {
    return ListView(
      key: const ValueKey('emptyResults'),
      padding: const EdgeInsets.fromLTRB(AppSpace.s6, 60, AppSpace.s6, AppSpace.s6),
      children: [
        const Center(child: AppMascot(size: 132, mood: MascotMood.oops)),
        const SizedBox(height: AppSpace.s3),
        Text(
          L10n.rd04NoResult(_state.query.trim()),
          textAlign: TextAlign.center,
          style: AppTypography.subtitle.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: AppSpace.s3),
        Text(
          L10n.rd04NoResultBody,
          textAlign: TextAlign.center,
          style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: 28),
        Wrap(
          spacing: AppSpace.s2,
          runSpacing: AppSpace.s2,
          alignment: WrapAlignment.center,
          children: [
            for (final hint in Rd04Data.hints.take(3))
              _chip(hint, onPressed: () => _setQuery(hint)),
          ],
        ),
        const SizedBox(height: AppSpace.s2),
        Center(
          child: AppButton(
            label: L10n.rd04ContributePlace,
            variant: AppButtonVariant.text,
            icon: Icons.add_location_alt_outlined,
            onPressed: _openContribute,
          ),
        ),
      ],
    );
  }

  Widget _buildAllGroups(List<List<Object>> results) {
    const order = [3, 2, 1, 0, 4, 5, 6];
    return ListView.builder(
      key: ValueKey(_state.query),
      padding: const EdgeInsets.only(top: AppSpace.s2, bottom: AppSpace.s5),
      itemCount: order.where((k) => results[k].isNotEmpty).length,
      itemBuilder: (_, i) {
        final active = order.where((k) => results[k].isNotEmpty).toList()[i];
        final list = results[active];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              button: true,
              child: InkWell(
                onTap: () => _selectTab(active + 1),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, AppSpace.s4, 14),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${Rd04Data.tabLabels[active]} · ${Rd04Data.badge(list.length)}',
                          style: AppTypography.titleMd.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Icon(Icons.arrow_forward, size: 22, color: AppColors.textSecondary),
                    ],
                  ),
                ),
              ),
            ),
            for (final item in list.take(3)) _row(active, item),
          ],
        );
      },
    );
  }

  Widget _sectionHeader(String title, {String? action, VoidCallback? onAction}) => Padding(
        padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s2, AppSpace.s2, AppSpace.s1),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: AppTypography.titleMd.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (action != null)
              AppButton(label: action, variant: AppButtonVariant.text, onPressed: onAction),
          ],
        ),
      );

  Widget _chip(String label, {IconData? icon, required VoidCallback onPressed, VoidCallback? onDelete}) => Semantics(
        button: true,
        child: Material(
          color: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
            side: BorderSide(color: AppColors.border),
          ),
          child: InkWell(
            onTap: onPressed,
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AppSize.touchMin),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icon != null) ...[
                      Icon(icon, size: 16, color: AppColors.textSecondary),
                      const SizedBox(width: AppSpace.s2),
                    ],
                    Flexible(child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodySm.copyWith(color: AppColors.textPrimary),
                    )),
                    if (onDelete != null)
                      IconButton(
                        icon: const Icon(Icons.close, size: 16),
                        tooltip: L10n.delete,
                        onPressed: onDelete,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

  Widget _star(double? rating, String reviews) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.star_rounded, size: 15, color: AppColors.warning),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              Rd04Data.starText(rating, reviews),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.bodySm.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      );

  Widget _rowThumb(String? photo, IconData icon) => ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: SizedBox(
          width: 76,
          height: 76,
          child: photo != null && photo.isNotEmpty
              ? PlacePhoto(name: photo)
              : ColoredBox(
                  color: AppColors.primaryContainer,
                  child: Center(child: Icon(icon, size: 28, color: AppColors.primary)),
                ),
        ),
      );

  Widget _resultRow({
    required String title,
    required String? photo,
    required IconData icon,
    required List<Widget> lines,
    required VoidCallback onTap,
  }) =>
      Semantics(
        button: true,
        label: title,
        child: Material(
          color: AppOverlay.transparent,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s3, AppSpace.s4, AppSpace.s3),
              child: Row(
                children: [
                  _rowThumb(photo, icon),
                  const SizedBox(width: AppSpace.s4),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.body.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        for (final line in lines) ...[
                          const SizedBox(height: 2),
                          line,
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpace.s2),
                  Icon(Icons.chevron_right, size: 20, color: AppColors.textMuted),
                ],
              ),
            ),
          ),
        ),
      );

  Widget _line(String text, {Color? color, FontWeight? weight}) => Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTypography.caption.copyWith(
          color: color ?? AppColors.textSecondary,
          fontWeight: weight,
        ),
      );

  Widget _priceLine(int value, String unit, {Color? color}) => RichText(
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        text: TextSpan(
          style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
          children: [
            TextSpan(
              text: Rd60Data.moneyOf(value),
              style: AppTypography.bodySm.copyWith(
                color: color ?? AppColors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
            TextSpan(text: ' $unit'),
          ],
        ),
      );

  Widget _row(int kind, Object value) {
    switch (kind) {
      case 0:
        final name = value as String;
        final following = Rd09Data.following.contains(name) || Rd10Data.following.contains(name);
        final bio = Rd04Data.bioOf(name);
        final followers = Rd04Data.followersOf(name);
        final sub = bio.isEmpty
            ? '@${Rd04Data.handleOf(name)}'
            : '@${Rd04Data.handleOf(name)} · $followers ${L10n.rd60People}';
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, AppSpace.s4, 14),
          child: Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => _openResult(kind, name),
                  behavior: HitTestBehavior.opaque,
                  child: Row(
                    children: [
                      Rd09Style.avatar(
                        Rd08Data.authorOf(name) ?? Rd09Author('', 'c', name),
                        size: 52,
                      ),
                      const SizedBox(width: AppSpace.s4),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.body.copyWith(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              sub,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: AppSpace.s2),
              AppButton(
                label: following ? L10n.rd04Following : L10n.rd04Follow,
                variant: following ? AppButtonVariant.tonal : AppButtonVariant.primary,
                onPressed: () => _toggleFollow(name),
              ),
            ],
          ),
        );
      case 1:
        final post = value as Rd09Post;
        return _resultRow(
          title: post.place,
          photo: post.photo,
          icon: Icons.photo_camera_outlined,
          onTap: () => _openResult(kind, post),
          lines: [
            _line('${post.author.name} · ${post.when}'),
            _star(double.tryParse(post.rating), post.reviews),
          ],
        );
      case 2:
        final trip = value as Rd04Trip;
        return _resultRow(
          title: trip.title,
          photo: trip.photo,
          icon: Icons.map_outlined,
          onTap: () => _openResult(kind, trip),
          lines: [
            _line('${trip.days} ${L10n.rd60Days} · ${trip.author}'),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.favorite_rounded, size: 14, color: AppColors.error),
                const SizedBox(width: 4),
                Text(
                  '${trip.likes} · ${L10n.rd04Uses} ${trip.uses} ${L10n.rd04Times}',
                  style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                ),
              ],
            ),
          ],
        );
      case 3:
        final place = value as Rd04Place;
        return _resultRow(
          title: place.name,
          photo: place.photo,
          icon: Icons.location_on_outlined,
          onTap: () => _openResult(kind, place),
          lines: [
            _star(place.rating, place.reviews),
            _line(place.address ?? L10n.rd04AddressUnknown),
          ],
        );
      case 4:
        final stay = value as Rd04Stay;
        return _resultRow(
          title: stay.name,
          photo: null,
          icon: Icons.bed_outlined,
          onTap: () => _openResult(kind, stay),
          lines: [
            _priceLine(stay.price, L10n.rd04PerNight),
            _line(stay.address ?? L10n.rd04PlaceUnknown),
          ],
        );
      case 5:
        final tour = value as Rd04Tour;
        return _resultRow(
          title: tour.name,
          photo: tour.photo,
          icon: Icons.confirmation_number_outlined,
          onTap: () => _openResult(kind, tour),
          lines: [
            _star(tour.rating, tour.reviews),
            _priceLine(tour.price, L10n.rd04PerPerson),
          ],
        );
      default:
        final event = value as Rd04Event;
        return _resultRow(
          title: event.name,
          photo: event.photo,
          icon: Icons.event_outlined,
          onTap: () => _openResult(kind, event),
          lines: [
            _line(event.whenLabel),
            _line('${event.place}, ${event.city}'),
          ],
        );
    }
  }
}
