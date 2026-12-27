import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_icons.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/result/failure.dart';
import '../../../core/shared/community/presentation/community_widgets.dart';
import '../../../core/shared/community/state/community_providers.dart';
import '../../../core/theme/app_spacing.dart' show AppShadows;
import '../../../core/widgets/app_mascot.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/state_view.dart';
import '../domain/search_models.dart';
import '../state/search_controller.dart';
import 'widgets/search_hit_row.dart';

/// Lề hai bên của màn, theo export.
const double _gutter = AppSpace.s4 + AppSpace.s1;

/// Thứ tự nhóm ở thẻ "Tất cả" (page spec); hàng thẻ theo thứ tự của [SearchType].
const _groupOrder = [
  SearchType.place,
  SearchType.tripPost,
  SearchType.post,
  SearchType.person,
  SearchType.lodging,
  SearchType.tour,
  SearchType.event,
];

/// Tìm tổng hợp (RD-04). Prototype: `spikes/design/man-04.js` (`SCREEN.find`).
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _text = TextEditingController();
  final _focus = FocusNode();

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _fill(String q) {
    _text.value = TextEditingValue(text: q, selection: TextSelection.collapsed(offset: q.length));
    _focus.unfocus();
    ref.read(searchControllerProvider.notifier).searchNow(q);
  }

  void _clear() {
    _text.clear();
    ref.read(searchControllerProvider.notifier).setText('');
    _focus.requestFocus();
  }

  Future<void> _clearRecent() async {
    final failure = await ref.read(searchControllerProvider.notifier).clearRecent();
    if (failure != null && mounted) showCommunitySnack(context, communityFailureText(context, failure));
  }

  void _open(SearchHit hit) {
    _focus.unfocus();
    unawaited(ref.read(searchControllerProvider.notifier).saveRecent());
    final navigator = ref.read(communityNavigatorProvider);
    unawaited(switch (hit.type) {
      SearchType.person =>
        navigator.openPerson(context, hit.id, isMe: hit.id == ref.read(searchMyAccountIdProvider)),
      SearchType.post => navigator.openCheckin(context, hit.id),
      SearchType.tripPost => navigator.openSharedTrip(context, hit.id),
      SearchType.place || SearchType.lodging => navigator.openPlace(context, placeId: hit.id, name: hit.title),
      SearchType.tour => navigator.openTour(context, hit.id),
      SearchType.event => navigator.openEvent(context, hit.id),
    });
  }

  @override
  Widget build(BuildContext context) {
    // Hết phiên thì chữ tìm của người trước cũng bỏ.
    ref.listen(communitySessionProvider, (_, _) => _text.clear());
    final state = ref.watch(searchControllerProvider);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _SearchBar(
              text: _text,
              focus: _focus,
              onChanged: ref.read(searchControllerProvider.notifier).setText,
              onClear: _clear,
            ),
            Expanded(child: state.query == null ? _home(state) : _results(state, state.query!)),
          ],
        ),
      ),
    );
  }

  Widget _failure(Object error) {
    final retry = ref.read(searchControllerProvider.notifier).retry;
    // Lỗi do chữ tìm: gõ lại mới hết nên hiện câu của máy chủ, không có Thử lại.
    if (error case ApiFailure(code: 'SEARCH_QUERY_INVALID', :final displayMessage?)) {
      return StateView.empty(message: displayMessage);
    }
    return StateView.failure(error, onRetry: retry);
  }

  Widget _home(SearchState state) => switch (state.home) {
        AsyncData(:final value) => _HomeView(home: value, onPick: _fill, onClearRecent: _clearRecent),
        AsyncError(:final error) => _failure(error),
        _ => const StateView.loading(),
      };

  Widget _results(SearchState state, String query) {
    if (state.groups case AsyncError(:final error)) return _failure(error);
    final groups = state.groups.value;
    if (groups == null) return const StateView.loading(skeleton: _ResultSkeleton());
    if (groups.isEmpty) {
      return _NoResult(
        query: query,
        suggestions: state.home.value?.suggestions ?? const [],
        onPick: _fill,
        onContribute: () => ref.read(communityNavigatorProvider).openContribution(context),
      );
    }

    final byType = {for (final g in groups) g.type: g};
    final types = SearchType.values.where(byType.containsKey).toList();
    String label(SearchType type) =>
        context.l10n.searchTypeCount(context.l10n.searchType(type.name), _count(state, byType[type]!));
    final select = ref.read(searchControllerProvider.notifier).selectType;
    final type = state.type;
    return Column(
      children: [
        _TypeTabs(
          labels: [context.l10n.searchAll, for (final t in types) label(t)],
          index: type == null ? 0 : types.indexOf(type) + 1,
          onSelect: (i) => select(i == 0 ? null : types[i - 1]),
        ),
        Expanded(
          child: type == null
              ? ListView(
                  key: ValueKey(query),
                  keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom + AppSpace.s4),
                  children: [
                    for (final t in _groupOrder)
                      if (byType[t] case final group?) ...[
                        _GroupHeader(label: label(t), onPressed: () => select(t)),
                        for (final hit in group.hits) SearchHitRow(hit: hit, onOpen: () => _open(hit)),
                      ],
                  ],
                )
              : _list(state, query, type),
        ),
      ],
    );
  }

  Widget _list(SearchState state, String query, SearchType type) => switch (state.list) {
        AsyncData(value: final list) => ListView.builder(
            key: ValueKey((query, type)),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom + AppSpace.s4),
            itemCount: list.hits.length + 1,
            itemBuilder: (context, i) => i < list.hits.length
                ? SearchHitRow(hit: list.hits[i], onOpen: () => _open(list.hits[i]))
                : _Footer(list: list, onLoadMore: ref.read(searchControllerProvider.notifier).loadMore),
          ),
        AsyncError(:final error) => _failure(error),
        _ => const StateView.loading(skeleton: _ResultSkeleton()),
      };

  /// Đã vào thẻ thì có tổng số; chưa thì contract chỉ cho biết còn nữa hay không.
  static String _count(SearchState state, SearchGroup group) {
    final total = state.lists[group.type]?.value?.total;
    if (total == null && group.hasMore) return '${group.hits.length}+';
    final count = total ?? group.hits.length;
    return count > 99 ? '99+' : '$count';
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar({required this.text, required this.focus, required this.onChanged, required this.onClear});

  final TextEditingController text;
  final FocusNode focus;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final style = AppTypography.body.copyWith(color: AppColors.textPrimary);
    const iconBox = BoxConstraints(minWidth: AppSize.touchMin, minHeight: AppSize.touchMin);
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpace.s1, AppSpace.s2, AppSpace.s4, AppSpace.s2),
      child: Row(
        children: [
          AppIconButton(
            icon: AppIcons.arrowLeft,
            label: l10n.searchBack,
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          const SizedBox(width: AppSpace.s1),
          Expanded(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                boxShadow: AppShadows.card,
              ),
              child: ListenableBuilder(
                listenable: text,
                builder: (context, _) => TextField(
                  controller: text,
                  focusNode: focus,
                  autofocus: true,
                  onChanged: onChanged,
                  inputFormatters: [LengthLimitingTextInputFormatter(searchQueryMax)],
                  textInputAction: TextInputAction.search,
                  style: style,
                  decoration: InputDecoration(
                    hintText: l10n.searchHint,
                    hintStyle: style.copyWith(color: AppColors.textMuted),
                    hintMaxLines: 1,
                    border: InputBorder.none,
                    isDense: true,
                    constraints: const BoxConstraints(minHeight: AppSize.touchMin),
                    contentPadding: const EdgeInsets.symmetric(vertical: AppSpace.s3),
                    prefixIcon: Icon(AppIcons.magnifyingGlass, color: AppColors.textSecondary),
                    prefixIconConstraints: iconBox,
                    suffixIcon: text.text.isEmpty
                        ? null
                        : IconButton(
                            onPressed: onClear,
                            tooltip: l10n.searchClear,
                            icon: Icon(AppIcons.x, size: 20, color: AppColors.textPrimary),
                          ),
                    suffixIconConstraints: iconBox,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Phần chưa gõ: lời tìm cũ, gợi ý, và khối chào khi chưa có lời tìm cũ.
class _HomeView extends StatelessWidget {
  const _HomeView({required this.home, required this.onPick, required this.onClearRecent});

  final SearchHome home;
  final ValueChanged<String> onPick;
  final VoidCallback onClearRecent;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.fromLTRB(_gutter, AppSpace.s4, _gutter, MediaQuery.paddingOf(context).bottom + AppSpace.s5),
      children: [
        if (home.recent.isNotEmpty) ...[
          _BlockTitle(
            title: l10n.searchRecent,
            action: AppButton(
              label: l10n.searchRecentClear,
              variant: AppButtonVariant.text,
              onPressed: onClearRecent,
            ),
          ),
          Wrap(
            spacing: AppSpace.s2,
            runSpacing: AppSpace.s2,
            children: [
              for (final r in home.recent)
                AppChip(label: r.q, icon: AppIcons.clock, selected: false, onPressed: () => onPick(r.q)),
            ],
          ),
          const SizedBox(height: AppSpace.s3),
        ],
        _BlockTitle(title: l10n.searchSuggest),
        _SuggestionChips(suggestions: home.suggestions, onPick: onPick),
        if (home.recent.isEmpty) ...[
          const SizedBox(height: AppSpace.s6 * 2),
          _Message(mood: MascotMood.hi, title: l10n.searchWelcomeTitle, body: l10n.searchWelcomeBody),
        ],
      ],
    );
  }
}

class _BlockTitle extends StatelessWidget {
  const _BlockTitle({required this.title, this.action});

  final String title;
  final Widget? action;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSize.touchMin),
        child: Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(title, style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary)),
              ),
            ),
            ?action,
          ],
        ),
      );
}

class _SuggestionChips extends StatelessWidget {
  const _SuggestionChips({required this.suggestions, required this.onPick, this.alignment = WrapAlignment.start});

  final List<SearchSuggestion> suggestions;
  final ValueChanged<String> onPick;
  final WrapAlignment alignment;

  @override
  Widget build(BuildContext context) => Wrap(
        alignment: alignment,
        spacing: AppSpace.s2,
        runSpacing: AppSpace.s2,
        children: [
          for (final s in suggestions) AppChip(label: s.label, selected: false, onPressed: () => onPick(s.label)),
        ],
      );
}

/// Nhân vật, câu chính và câu phụ, căn giữa.
class _Message extends StatelessWidget {
  const _Message({required this.mood, required this.title, required this.body});

  final MascotMood mood;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) => Column(
        children: [
          ExcludeSemantics(child: AppMascot(size: 132, mood: mood)),
          const SizedBox(height: AppSpace.s4),
          Semantics(
            liveRegion: true,
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary),
            ),
          ),
          const SizedBox(height: AppSpace.s2),
          Text(
            body,
            textAlign: TextAlign.center,
            style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
          ),
        ],
      );
}

class _NoResult extends StatelessWidget {
  const _NoResult({
    required this.query,
    required this.suggestions,
    required this.onPick,
    required this.onContribute,
  });

  final String query;
  final List<SearchSuggestion> suggestions;
  final ValueChanged<String> onPick;
  final VoidCallback onContribute;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          AppSpace.s6,
          AppSpace.s5,
          AppSpace.s6,
          AppSpace.s5 + MediaQuery.paddingOf(context).bottom,
        ),
        child: Column(
          children: [
            _Message(mood: MascotMood.oops, title: l10n.searchEmptyTitle(query), body: l10n.searchEmptyBody),
            const SizedBox(height: AppSpace.s5),
            _SuggestionChips(
              suggestions: suggestions.take(3).toList(),
              onPick: onPick,
              alignment: WrapAlignment.center,
            ),
            const SizedBox(height: AppSpace.s4),
            AppButton(
              label: l10n.searchContribute,
              icon: AppIcons.mapPinPlus,
              variant: AppButtonVariant.text,
              onPressed: onContribute,
            ),
          ],
        ),
      ),
    );
  }
}

/// Hàng thẻ vuốt ngang; `TabBar` tự cuộn thẻ đang chọn vào giữa.
class _TypeTabs extends StatefulWidget {
  const _TypeTabs({required this.labels, required this.index, required this.onSelect});

  final List<String> labels;
  final int index;
  final ValueChanged<int> onSelect;

  @override
  State<_TypeTabs> createState() => _TypeTabsState();
}

class _TypeTabsState extends State<_TypeTabs> with TickerProviderStateMixin {
  late TabController _tabs = _create();

  TabController _create() => TabController(length: widget.labels.length, initialIndex: widget.index, vsync: this);

  @override
  void didUpdateWidget(_TypeTabs old) {
    super.didUpdateWidget(old);
    if (widget.labels.length != _tabs.length) {
      _tabs.dispose();
      _tabs = _create();
    } else if (widget.index != _tabs.index) {
      _tabs.animateTo(widget.index);
    }
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final style = AppTypography.bodyMd.copyWith(fontWeight: FontWeight.w700);
    return TabBar(
      key: ValueKey(widget.labels.length),
      controller: _tabs,
      onTap: widget.onSelect,
      isScrollable: true,
      tabAlignment: TabAlignment.start,
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s2),
      labelPadding: const EdgeInsets.symmetric(horizontal: AppSpace.s3),
      labelColor: AppColors.textPrimary,
      unselectedLabelColor: AppColors.textMuted,
      labelStyle: style,
      unselectedLabelStyle: style,
      dividerColor: AppColors.surfaceVariant,
      indicatorSize: TabBarIndicatorSize.label,
      indicatorColor: AppColors.textPrimary,
      indicatorWeight: 3,
      tabs: [for (final label in widget.labels) Tab(height: AppSize.touchMin, child: Text(label))],
    );
  }
}

class _GroupHeader extends StatelessWidget {
  const _GroupHeader({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Semantics(
        header: true,
        button: true,
        child: InkWell(
          onTap: onPressed,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(_gutter, AppSpace.s4, _gutter, AppSpace.s1),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AppSize.touchMin),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      label,
                      style: AppTypography.subtitle
                          .copyWith(fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                    ),
                  ),
                  Icon(AppIcons.arrowRight, color: AppColors.textPrimary),
                ],
              ),
            ),
          ),
        ),
      );
}

/// Cuối danh sách một loại. Được dựng tức là đã cuộn gần tới đáy, lúc đó tải trang tiếp.
class _Footer extends StatelessWidget {
  const _Footer({required this.list, required this.onLoadMore});

  final SearchList list;
  final VoidCallback onLoadMore;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final style = AppTypography.caption.copyWith(color: AppColors.textSecondary);
    final Widget child;
    if (list.moreFailure != null) {
      child = Column(
        children: [
          Text(l10n.searchMoreFailed, textAlign: TextAlign.center, style: style),
          AppButton(label: l10n.stateRetry, variant: AppButtonVariant.text, onPressed: onLoadMore),
        ],
      );
    } else if (list.hasMore) {
      if (!list.loadingMore) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (context.mounted) onLoadMore();
        });
      }
      child = const Center(child: CircularProgressIndicator());
    } else {
      child = Text(l10n.searchEnd, textAlign: TextAlign.center, style: style);
    }
    return Padding(padding: const EdgeInsets.all(AppSpace.s4), child: child);
  }
}

/// Khung xương dạng dòng kết quả.
class _ResultSkeleton extends StatelessWidget {
  const _ResultSkeleton();

  static Widget _block(double width, double height, [double radius = AppRadius.sm]) => Container(
        width: width,
        height: height,
        decoration: BoxDecoration(color: AppColors.surfaceVariant, borderRadius: BorderRadius.circular(radius)),
      );

  @override
  Widget build(BuildContext context) => Semantics(
        key: const ValueKey('searchSkeleton'),
        label: context.l10n.stateLoading,
        liveRegion: true,
        child: Column(
          children: [
            const SizedBox(height: AppSpace.s4),
            for (var i = 0; i < 5; i++)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: _gutter, vertical: AppSpace.s3),
                child: Row(
                  children: [
                    _block(searchThumbSize, searchThumbSize, AppRadius.md),
                    const SizedBox(width: AppSpace.s3),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [_block(160, 16), const SizedBox(height: AppSpace.s2), _block(104, 12)],
                    ),
                  ],
                ),
              ),
          ],
        ),
      );
}
