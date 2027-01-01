import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_icons.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/shared/community/domain/community_models.dart';
import '../../../core/shared/community/presentation/community_widgets.dart';
import '../../../core/shared/community/state/community_interactions.dart';
import '../../../core/shared/community/state/community_providers.dart';
import '../../../core/theme/app_spacing.dart' show AppShadows;
import '../../../core/widgets/app_mascot.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/state_view.dart';
import '../state/find_person_controller.dart';

const double _gutter = 20;
const double _avatarSize = 56;

/// Tìm bạn bè theo tên hoặc tên người dùng (RD-03o). Mockup: `spikes/design/rd-03-tim-ban-be.html`.
class FindPersonScreen extends ConsumerStatefulWidget {
  const FindPersonScreen({super.key});

  @override
  ConsumerState<FindPersonScreen> createState() => _FindPersonScreenState();
}

class _FindPersonScreenState extends ConsumerState<FindPersonScreen> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _clear() {
    _text.clear();
    ref.read(findPersonControllerProvider.notifier).setText('');
  }

  void _open(AuthorRef person) {
    // Quay lại từ trang người đó thì không tự bật bàn phím.
    FocusManager.instance.primaryFocus?.unfocus();
    ref.read(communityNavigatorProvider).openPerson(context, person.accountId);
  }

  @override
  Widget build(BuildContext context) {
    // Hết phiên thì chữ tìm của người trước cũng bỏ.
    ref.listen(communitySessionProvider, (_, _) => _text.clear());
    final state = ref.watch(findPersonControllerProvider);
    final controller = ref.read(findPersonControllerProvider.notifier);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _SearchBar(
              text: _text,
              hasProblem: state.isTooShort,
              onChanged: controller.setText,
              onSubmitted: controller.submit,
              onClear: _clear,
            ),
            if (state.isTooShort) const _ProblemLine(),
            Expanded(child: _content(state)),
          ],
        ),
      ),
    );
  }

  Widget _content(FindPersonState state) {
    final l10n = context.l10n;
    final controller = ref.read(findPersonControllerProvider.notifier);
    switch (state.result) {
      case null:
        return _Notice(mood: MascotMood.hi, title: l10n.findPersonTitle, body: l10n.findPersonGuide);
      case AsyncError(:final error):
        return StateView.failure(error, onRetry: controller.retry);
      case AsyncData(value: final found):
        final session = ref.watch(communityInteractionsProvider);
        final people = [for (final p in found.people) if (!session.isBlocked(p.accountId)) p];
        // Mình đã chặn và người không có thật hiện như nhau (FR-T187-5).
        if (people.isEmpty && !found.hasMore) {
          return _Notice(mood: MascotMood.oops, title: l10n.personNotFound, body: l10n.findPersonNotFoundBody);
        }
        return ListView.builder(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
          itemCount: people.length + (found.hasMore ? 1 : 0),
          itemBuilder: (context, i) {
            if (i == people.length) return _MoreFooter(found: found, onLoadMore: controller.loadMore);
            final person = people[i];
            return _PersonRow(
              person: person,
              isFollowing: session.isFollowing(person.accountId, fallback: person.isFollowing),
              onTap: () => _open(person),
            );
          },
        );
      default:
        return const StateView.loading(skeleton: _RowSkeleton());
    }
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar({
    required this.text,
    required this.hasProblem,
    required this.onChanged,
    required this.onSubmitted,
    required this.onClear,
  });

  final TextEditingController text;
  final bool hasProblem;
  final ValueChanged<String> onChanged;
  final VoidCallback onSubmitted;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final style = AppTypography.body.copyWith(color: AppColors.textPrimary);
    final muted = style.copyWith(color: AppColors.textMuted);
    const iconBox = BoxConstraints(minWidth: AppSize.touchMin, minHeight: AppSize.touchMin);
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpace.s1, AppSpace.s2, AppSpace.s4, AppSpace.s2),
      child: Row(
        children: [
          AppIconButton(
            icon: AppIcons.arrowLeft,
            label: context.l10n.personBack,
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
              // Viền nằm trên nền để ô không nhích khi báo lỗi.
              child: DecoratedBox(
                position: DecorationPosition.foreground,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  border: hasProblem ? Border.all(color: AppColors.error, width: 1.5) : null,
                ),
                child: ListenableBuilder(
                  listenable: text,
                  builder: (context, _) => Semantics(
                    label: context.l10n.findPersonField,
                    child: TextField(
                      controller: text,
                      autofocus: true,
                      // Không tắt gợi ý: vài bàn phím Android khi đó không gõ được Telex.
                      autocorrect: false,
                      onChanged: onChanged,
                      // Giữ bàn phím để sửa tên khi tìm không thấy.
                      onEditingComplete: onSubmitted,
                      inputFormatters: [
                        FilteringTextInputFormatter.deny(RegExp(r'^[@\s]+')),
                        LengthLimitingTextInputFormatter(FindPersonController.maxQuery),
                      ],
                      textInputAction: TextInputAction.search,
                      style: style,
                      decoration: InputDecoration(
                        // Tên ô đọc từ [Semantics] ở trên, vì chữ mờ mất khi đã gõ.
                        hint: ExcludeSemantics(
                          child: Text(
                            context.l10n.findPersonField,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: muted,
                          ),
                        ),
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
                                tooltip: context.l10n.searchClear,
                                icon: Icon(AppIcons.x, size: 20, color: AppColors.textPrimary),
                              ),
                        suffixIconConstraints: iconBox,
                      ),
                    ),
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

class _ProblemLine extends StatelessWidget {
  const _ProblemLine();

  @override
  Widget build(BuildContext context) => Padding(
        // Thẳng mép trái của ô tìm.
        padding: const EdgeInsets.fromLTRB(AppSpace.s1 + AppSize.touchMin + AppSpace.s1, 0, AppSpace.s4, AppSpace.s2),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ExcludeSemantics(child: Icon(AppIcons.warning, size: 18, color: AppColors.error)),
            const SizedBox(width: AppSpace.s1),
            Expanded(
              child: Semantics(
                liveRegion: true,
                child: Text(
                  context.l10n.findPersonTooShort,
                  style: AppTypography.caption.copyWith(color: AppColors.error),
                ),
              ),
            ),
          ],
        ),
      );
}

/// Một dòng: ảnh, tên, tên người dùng, quan hệ. Chạm cả dòng mở trang người đó.
class _PersonRow extends StatelessWidget {
  const _PersonRow({required this.person, required this.isFollowing, required this.onTap});

  final AuthorRef person;
  final bool isFollowing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final handle = person.username == null ? null : '@${person.username}';
    final relation = isFollowing ? context.l10n.communityFollowing : null;
    final caption = AppTypography.bodyMd.copyWith(color: AppColors.textSecondary);
    Widget line(String text, TextStyle style) => Text(text, maxLines: 1, overflow: TextOverflow.ellipsis, style: style);
    return Semantics(
      button: true,
      label: [person.displayName, ?handle, ?relation].join(', '),
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: _gutter, vertical: AppSpace.s3),
          child: Row(
            children: [
              CommunityAvatar(name: person.displayName, photo: person.avatar, size: _avatarSize),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    line(
                      person.displayName,
                      AppTypography.bodyLg.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w700),
                    ),
                    if (handle != null) line(handle, caption),
                    if (relation != null) line(relation, caption),
                  ],
                ),
              ),
              const SizedBox(width: AppSpace.s2),
              Icon(AppIcons.caretRight, size: 20, color: AppColors.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}

/// Cuối danh sách khi còn người: hiện ra là tải trang tiếp; lỗi thì chờ bấm Thử lại.
class _MoreFooter extends StatelessWidget {
  const _MoreFooter({required this.found, required this.onLoadMore});

  final FoundPeople found;
  final VoidCallback onLoadMore;

  @override
  Widget build(BuildContext context) {
    final failure = found.moreFailure;
    if (failure == null && !found.loadingMore) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) onLoadMore();
      });
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: _gutter, vertical: AppSpace.s4),
      child: failure == null
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Text(
                  communityFailureText(context, failure),
                  textAlign: TextAlign.center,
                  style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                ),
                AppButton(label: context.l10n.stateRetry, variant: AppButtonVariant.text, onPressed: onLoadMore),
              ],
            ),
    );
  }
}

/// La Cà, câu chính, câu phụ.
class _Notice extends StatelessWidget {
  const _Notice({required this.mood, required this.title, required this.body});

  final MascotMood mood;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) => Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpace.s6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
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
          ),
        ),
      );
}

class _RowSkeleton extends StatelessWidget {
  const _RowSkeleton();

  static Widget _block(double width, double height, [double radius = AppRadius.sm]) => Container(
        width: width,
        height: height,
        decoration: BoxDecoration(color: AppColors.surfaceVariant, borderRadius: BorderRadius.circular(radius)),
      );

  @override
  Widget build(BuildContext context) => Semantics(
        key: const ValueKey('findPersonSkeleton'),
        label: context.l10n.stateLoading,
        liveRegion: true,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: _gutter, vertical: AppSpace.s3),
          child: Row(
            children: [
              _block(_avatarSize, _avatarSize, _avatarSize / 2),
              const SizedBox(width: 14),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [_block(144, 16), const SizedBox(height: AppSpace.s2), _block(96, 12)],
              ),
            ],
          ),
        ),
      );
}
