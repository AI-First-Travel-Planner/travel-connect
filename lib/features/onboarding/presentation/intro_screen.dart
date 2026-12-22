import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/l10n/strings.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_overlay.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../data/intro_pages.dart';
import 'widgets/intro_route.dart';

const _photoOrigin = [Offset(36, 138), Offset(180, 122), Offset(324, 106)];

class IntroScreen extends StatefulWidget {
  const IntroScreen({super.key, this.onFinish, this.onSkip});

  final VoidCallback? onFinish;
  final VoidCallback? onSkip;

  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen> with SingleTickerProviderStateMixin {
  static const _pages = IntroPage.all;

  final _pager = PageController();
  late final AnimationController _reveal = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600))
    ..forward();
  int _index = 0;

  @override
  void dispose() {
    _pager.dispose();
    _reveal.dispose();
    super.dispose();
  }

  void _goTo(int index) {
    if (index >= _pages.length) {
      widget.onFinish?.call();
      return;
    }
    _pager.animateToPage(index, duration: const Duration(milliseconds: 420), curve: AppMotion.easeStandard);
  }

  void _onPageChanged(int index) {
    setState(() => _index = index);
    _reveal.forward(from: 0);
  }

  void _skip() => widget.onSkip?.call();

  @override
  Widget build(BuildContext context) {
    final last = _index == _pages.length - 1;
    final media = MediaQuery.of(context);
    final routeWidth = math.min(media.size.width - 48, 312.0);

    return Scaffold(
      backgroundColor: AppColors.textPrimary,
      body: Stack(
        children: [
          for (var k = 0; k < _pages.length; k++)
            Positioned.fill(
              child: _PhotoLayer(
                photo: _pages[k].photo,
                shown: k <= _index,
                current: k == _index,
                origin: _photoOrigin[k],
              ),
            ),
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppColors.textPrimary.withValues(alpha: 0.6),
                      AppOverlay.transparent,
                      AppOverlay.transparent,
                      AppColors.textPrimary.withValues(alpha: 0.82),
                      AppColors.textPrimary,
                    ],
                    stops: const [0, 0.3, 0.42, 0.68, 1],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: AppSpace.s5,
            top: media.padding.top + 92,
            child: IgnorePointer(
              child: IntroRoute(width: routeWidth, index: _index, labels: [for (final p in _pages) p.where]),
            ),
          ),
          Positioned.fill(
            child: PageView.builder(
              controller: _pager,
              itemCount: _pages.length,
              onPageChanged: _onPageChanged,
              itemBuilder: (context, i) => _PageContent(page: _pages[i], reveal: _reveal, active: i == _index),
            ),
          ),
          Positioned(
            top: media.padding.top + 44,
            right: AppSpace.s4,
            child: Semantics(
              button: true,
              label: L10n.introSkip,
              // Nhãn đã nằm trong Semantics; không loại chữ con ra thì đọc "Bỏ qua" hai lần.
              excludeSemantics: true,
              child: Material(
                color: AppColors.textPrimary.withValues(alpha: 0.3),
                shape: const StadiumBorder(),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: _skip,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                    child: Text(
                      L10n.introSkip,
                      style: AppTypography.bodyMd.copyWith(fontWeight: FontWeight.w600, color: AppColors.onPrimary),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(AppSpace.s5, AppSpace.s4, AppSpace.s5, 30),
                child: Row(
                  children: [
                    Semantics(
                      label: 'Trang ${_index + 1} ${L10n.introPageOf} ${_pages.length}',
                      excludeSemantics: true,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            '0${_index + 1}',
                            style: AppTypography.titleLg.copyWith(fontWeight: FontWeight.w800, color: AppColors.onPrimary),
                          ),
                          Text(
                            ' / 0${_pages.length}',
                            style: AppTypography.bodyMd.copyWith(
                              fontWeight: FontWeight.w600,
                              color: AppColors.onPrimary.withValues(alpha: 0.6),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    _NextButton(last: last, onTap: () => _goTo(_index + 1)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NextButton extends StatelessWidget {
  const _NextButton({required this.last, required this.onTap});

  final bool last;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: last ? L10n.introStart : L10n.introContinue,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: AppMotion.spring,
          curve: AppMotion.easeStandard,
          height: 60,
          width: last ? 150 : 60,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(AppMetrics.pill),
            boxShadow: [BoxShadow(color: AppColors.primary.withValues(alpha: 0.5), offset: const Offset(0, 10), blurRadius: 28)],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedSize(
                duration: AppMotion.spring,
                curve: AppMotion.easeStandard,
                child: last
                    ? Padding(
                        padding: const EdgeInsets.only(right: AppSpace.s2),
                        child: Text(
                          L10n.introStart,
                          style: AppTypography.body.copyWith(fontWeight: FontWeight.w600, color: AppColors.onPrimary),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
              Icon(Icons.arrow_forward, size: 22, color: AppColors.onPrimary),
            ],
          ),
        ),
      ),
    );
  }
}

class _PageContent extends StatelessWidget {
  const _PageContent({required this.page, required this.reveal, required this.active});

  final IntroPage page;
  final AnimationController reveal;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final words = [...page.title.split(' '), ...page.titleHighlight.split(' ')];

    // Trình đọc màn hình đọc một khối cố định, không phụ thuộc hiệu ứng: Opacity bằng 0 gỡ chữ con
    // khỏi cây trợ năng, và tiêu đề tách từng chữ sẽ bị đọc rời rạc.
    return Semantics(
      container: true,
      label: '${page.tag}\n${page.title} ${page.titleHighlight}\n${page.body}',
      child: ExcludeSemantics(child: _pageBody(page, words)),
    );
  }

  Widget _pageBody(IntroPage page, List<String> words) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpace.s5, 0, AppSpace.s5, 120),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Fade(
            reveal: reveal,
            active: active,
            interval: const Interval(0, 0.25, curve: AppMotion.easeStandard),
            child: Text(
              page.tag.toUpperCase(),
              style: AppTypography.caption.copyWith(
                fontWeight: FontWeight.w700,
                letterSpacing: 1.82,
                color: AppColors.warning,
              ),
            ),
          ),
          const SizedBox(height: AppSpace.s3),
          Wrap(
            spacing: 8,
            runSpacing: 0,
            children: [
              for (var i = 0; i < words.length; i++)
                _RevealWord(
                  text: words[i],
                  highlight: i >= page.title.split(' ').length,
                  delay: i * 55,
                  reveal: reveal,
                  active: active,
                ),
            ],
          ),
          const SizedBox(height: 14),
          _Fade(
            reveal: reveal,
            active: active,
            interval: const Interval(0.4, 0.75, curve: AppMotion.easeStandard),
            child: Text(
              page.body,
              style: AppTypography.body.copyWith(height: 1.5, color: AppColors.onPrimary.withValues(alpha: 0.84)),
            ),
          ),
        ],
      ),
    );
  }
}

class _RevealWord extends StatelessWidget {
  const _RevealWord({
    required this.text,
    required this.highlight,
    required this.delay,
    required this.reveal,
    required this.active,
  });

  final String text;
  final bool highlight;
  final int delay;
  final AnimationController reveal;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final begin = delay / 1600;
    final end = (delay + 720) / 1600;
    final animation = CurvedAnimation(
      parent: reveal,
      curve: Interval(math.min(begin, 1), math.min(end, 1), curve: AppMotion.easeStandard),
    );

    return ClipRect(
      child: AnimatedBuilder(
        animation: animation,
        builder: (context, child) {
          final v = active ? animation.value : 1.0;
          return Transform.translate(offset: Offset(0, (1 - v) * 52), child: child);
        },
        child: Text(
          text,
          style: AppTypography.numeral.copyWith(
            height: 46 / 40,
            fontWeight: FontWeight.w800,
            letterSpacing: -1,
            color: highlight ? AppColors.warning : AppColors.onPrimary,
          ),
        ),
      ),
    );
  }
}

class _Fade extends StatelessWidget {
  const _Fade({
    required this.reveal,
    required this.active,
    required this.interval,
    required this.child,
  });

  final AnimationController reveal;
  final bool active;
  final Interval interval;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final animation = CurvedAnimation(parent: reveal, curve: interval);
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) => Opacity(opacity: active ? animation.value : 1, child: child),
      child: child,
    );
  }
}

class _PhotoLayer extends StatelessWidget {
  const _PhotoLayer({
    required this.photo,
    required this.shown,
    required this.current,
    required this.origin,
  });

  final String photo;
  final bool shown;
  final bool current;
  final Offset origin;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(end: shown ? 1 : 0),
      duration: const Duration(milliseconds: 1100),
      curve: AppMotion.easeStandard,
      builder: (context, value, child) => LayoutBuilder(
        builder: (context, constraints) {
          final maxRadius = math.sqrt(
            math.pow(math.max(origin.dx, constraints.maxWidth - origin.dx), 2) +
                math.pow(math.max(origin.dy, constraints.maxHeight - origin.dy), 2),
          );
          return ClipPath(
            clipper: _CircleClipper(center: origin, radius: 1.5 * maxRadius * value),
            child: child,
          );
        },
      ),
      child: AnimatedScale(
        scale: current ? 1 : 1.12,
        duration: const Duration(milliseconds: 8000),
        curve: AppMotion.easeStandard,
        child: Image.asset(
          'assets/photos/$photo.jpg',
          fit: BoxFit.cover,
          width: double.infinity,
          height: double.infinity,
          errorBuilder: (context, _, _) => ColoredBox(color: AppColors.textSecondary),
        ),
      ),
    );
  }
}

class _CircleClipper extends CustomClipper<Path> {
  const _CircleClipper({required this.center, required this.radius});

  final Offset center;
  final double radius;

  @override
  Path getClip(Size size) => Path()..addOval(Rect.fromCircle(center: center, radius: radius));

  @override
  bool shouldReclip(covariant _CircleClipper oldClipper) =>
      oldClipper.center != center || oldClipper.radius != radius;
}
