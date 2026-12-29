import 'package:flutter/material.dart';

import '../../../app/app_state.dart';
import '../../../app/shell/app_bottom_nav.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_overlay.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/strings.dart';
import '../data/rd09_data.dart';
import '../data/rd10_data.dart';
import 'rd02/rd02_map_screen.dart';
import 'rd04/rd04_find_screen.dart';
import 'rd03_list_screen.dart';
import 'rd08_profile_screen.dart';
import 'rd09_comments_sheet.dart';
import 'rd09_post_card.dart';
import 'rd10_shared_trip_screen.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/place_image.dart';
import 'rd50/rd50_flow.dart';

class Rd09FeedScreen extends StatefulWidget {
  const Rd09FeedScreen({super.key});

  @override
  State<Rd09FeedScreen> createState() => _Rd09FeedScreenState();
}

class _Rd09FeedScreenState extends State<Rd09FeedScreen> {
  int _tab = 1;
  @override
  void initState() {
    super.initState();
    _tab = context.getInheritedWidgetOfExactType<AppScope>()?.notifier?.feedTab ?? 1;
  }
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _openAuthor(String name) {
    if (name == Rd09Data.me.name) return;
    Rd08Flow.open(context: context, name: name, onChanged: _refresh);
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  void _openSharedTrip(String id, BuildContext context) {
    final offset = _scroll.hasClients ? _scroll.offset.floor() : 0;
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => Rd10SharedTripScreen(tripId: id, onChanged: _refresh),
      ),
    ).then((_) {
      if (!mounted) return;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scroll.hasClients) {
          _scroll.jumpTo(offset.clamp(0.0, _scroll.position.maxScrollExtent).toDouble());
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final tabs = [L10n.rd09Near, L10n.rd09ForYou, L10n.rd09Friends];
    final tabKey = switch (_tab) {
      0 => 'near',
      2 => 'friends',
      _ => 'forYou',
    };
    final list = Rd09Data.feedFor(tabKey);
    return Scaffold(
      bottomNavigationBar: AppBottomNav(
        index: 1,
        onSelect: (i) {
          if (i == 3) {
            Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const Rd03ListScreen()));
          } else if (i != 1) {
            Navigator.of(context).pop();
          }
        },
        onCreate: () {
          Rd50Flow.open(context, onPublished: () {
            if (mounted) setState(() => _tab = 1);
          });
        },
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpace.s1, AppSpace.s4, AppSpace.s1, AppSpace.s1),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () {
                      Navigator.of(context).push<void>(
                        MaterialPageRoute<void>(builder: (_) => const Rd02MapScreen()),
                    ).then((_) => _refresh());
                    },
                    tooltip: L10n.rd09Map,
                    icon: Icon(Icons.map_outlined, color: AppColors.textPrimary),
                  ),
                  Expanded(
                    child: Center(child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (var i = 0; i < tabs.length; i++) ...[
                            Semantics(
                              button: true,
                              selected: _tab == i,
                              child: Material(
                                color: AppOverlay.transparent,
                                child: InkWell(
                                  onTap: () {
                                    final app = context.getInheritedWidgetOfExactType<AppScope>()?.notifier;
                                    if (app != null) app.feedTab = i;
                                    setState(() => _tab = i);
                                  },
                                  borderRadius: BorderRadius.circular(AppRadius.pill),
                                  child: ConstrainedBox(
                                    constraints: const BoxConstraints(minHeight: AppSize.touchMin),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 5),
                                      child: Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const SizedBox(height: 7), Text(
                                            tabs[i],
                                            style: AppTypography.bodyMd.copyWith(
                                              fontWeight: FontWeight.w700,
                                              color: _tab == i ? AppColors.textPrimary : AppColors.textMuted,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const SizedBox(height: 4),
                                          Container(
                                            width: 28,
                                            height: 3,
                                            decoration: BoxDecoration(
                                              color: _tab == i ? AppColors.textPrimary : AppOverlay.transparent,
                                              borderRadius: BorderRadius.circular(2),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),),
                  IconButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => Rd04FindScreen(),
                      ),
                    ),
                    tooltip: L10n.rd09Search,
                    icon: Icon(Icons.search, color: AppColors.textPrimary),
                  ),

                ],
              ),
            ),
            Expanded(
              child: list.isEmpty
                  ? _EmptyFeed(tabKey: tabKey)
                  : ListView.builder(
                      controller: _scroll,
                      padding: const EdgeInsets.only(top: AppSpace.s2),
                      itemCount: list.length + 2,
                      itemBuilder: (context, index) {
                        if (index == 0) {
                          return SizedBox(
                            height: 156,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              padding: const EdgeInsets.fromLTRB(AppSpace.s4, 0, AppSpace.s4, AppSpace.s3),
                              itemCount: Rd10Data.feedIds.length,
                              separatorBuilder: (_, _) => const SizedBox(width: AppSpace.s3),
                              itemBuilder: (_, i) {
                                final id = Rd10Data.feedIds[i];
                                final plan = Rd10Data.list[id]!;
                                return GestureDetector(
                                  onTap: () => _openSharedTrip(id, context),
                                  child: Container(
                                    width: 132,
                                    padding: const EdgeInsets.all(AppSpace.s1),
                                    decoration: BoxDecoration(
                                      color: AppColors.surface,
                                      borderRadius: BorderRadius.circular(AppRadius.card),
                                      boxShadow: AppShadows.card,
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        PlaceImage(name: plan.pics.first, height: 84, width: double.infinity, borderRadius: AppRadius.md),
                                        const SizedBox(height: AppSpace.s1),
                                        Text(
                                          plan.title,
                                          style: AppTypography.caption.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w700),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          );
                        }
                        if (index == list.length + 1) {
                          return Padding(
                            padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s2, AppSpace.s4, AppSpace.s5),
                            child: Text(
                              L10n.rd09End,
                              textAlign: TextAlign.center,
                              style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                            ),
                          );
                        }
                        final post = list[index - 1];
                        return Rd09PostCard(
                          post: post,
                          commentCount: Rd09Data.commentCount(post.id),
                          liked: Rd09Data.postLiked.contains(post.id),
                          saved: Rd09Data.saved.contains(post.id),
                          onOpen: () => Rd09Flow.openPost(context: context, postId: post.id, onChanged: _refresh),
                          onLike: () {
                            setState(() {
                              if (!Rd09Data.postLiked.remove(post.id)) Rd09Data.postLiked.add(post.id);
                            });
                          },
                          onComment: () => Rd09Flow.openComments(context: context, postId: post.id, onChanged: _refresh),
                          onSend: () => Rd09FlowExtra.openSend(context: context, postId: post.id),
                          onSave: () {
                            setState(() {
                              if (!Rd09Data.saved.remove(post.id)) Rd09Data.saved.add(post.id);
                            });
                          },
                          onPlace: () => Rd09Flow.openPost(context: context, postId: post.id, onChanged: _refresh),
                          onMore: () => Rd09Flow.openPostMenu(context: context, post: post, onChanged: _refresh),
                          onAuthor: () => _openAuthor(post.author.name),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyFeed extends StatelessWidget {
  const _EmptyFeed({required this.tabKey});

  final String tabKey;

  @override
  Widget build(BuildContext context) {
    final title = tabKey == 'friends' ? L10n.rd09EmptyFriendsTitle : L10n.rd09EmptyNearTitle;
    final body = tabKey == 'friends'
        ? L10n.rd09EmptyFriendsBody
        : tabKey == 'near'
            ? L10n.rd09EmptyNearBody(L10n.rd09Near)
            : L10n.rd09EmptyForYouBody;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.s5),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              textAlign: TextAlign.center,
              style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: AppSpace.s2),
            Text(
              body,
              textAlign: TextAlign.center,
              style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
