import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_illustration.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/format/date_time_format.dart';
import '../../../../core/l10n/strings.dart';
import '../../../../core/models/models.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../domain/plan_step.dart';
import 'planning_backdrop.dart';
import 'planning_route.dart';

/// Tờ trắng bo góc trên ở đáy màn chờ. Cao theo nội dung, hết chỗ thì cuộn.
class PlanningSheet extends StatelessWidget {
  const PlanningSheet({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final content = Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.paddingOf(context).bottom),
      child: child,
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
        boxShadow: AppShadows.sheet,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: SingleChildScrollView(
          child: MediaQuery.disableAnimationsOf(context)
              ? content
              : AnimatedSize(
                  duration: AppMotion.base,
                  curve: AppMotion.easeStandard,
                  alignment: Alignment.topCenter,
                  child: content,
                ),
        ),
      ),
    );
  }
}

Widget _title(String text, {bool announce = false}) => Semantics(
  header: true,
  liveRegion: announce,
  child: Text(
    text,
    style: AppTypography.titleLg.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w700),
  ),
);

Widget _hint(String text) => Padding(
  padding: const EdgeInsets.only(top: AppSpace.s1),
  child: Text(text, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
);

/// Đang lên lịch: cung đường bốn trạm; mở chi tiết thì thành danh sách bốn bước và thông tin đã nhập.
class PlanningRunningContent extends StatelessWidget {
  const PlanningRunningContent({
    super.key,
    required this.step,
    required this.draft,
    required this.open,
    required this.onToggle,
    this.banner,
  });

  final int step;
  final TripDraft draft;
  final bool open;
  final VoidCallback onToggle;

  /// Băng báo khi lần hỏi gần nhất lỗi.
  final Widget? banner;

  @override
  Widget build(BuildContext context) {
    final toggleLabel = open ? L10n.planningHideDetails : L10n.planningShowDetails;
    final toggle = IconButton(
      tooltip: toggleLabel,
      onPressed: onToggle,
      constraints: const BoxConstraints.tightFor(width: AppSize.touchMin, height: AppSize.touchMin),
      color: AppColors.textSecondary,
      icon: Icon(open ? Icons.keyboard_arrow_down : Icons.keyboard_arrow_up),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          button: true,
          label: toggleLabel,
          child: InkWell(
            key: const ValueKey('planning-handle'),
            onTap: onToggle,
            child: SizedBox(
              height: AppSize.touchMin,
              child: Align(
                alignment: const Alignment(0, -0.4),
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                ),
              ),
            ),
          ),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [_title(L10n.planning), _hint(L10n.planningQuick)],
              ),
            ),
            if (open) toggle,
          ],
        ),
        if (banner != null) ...[const SizedBox(height: AppSpace.s4), banner!],
        if (open) ...[
          const SizedBox(height: AppSpace.s4),
          _StepList(step: step),
          _TripInputs(draft),
        ] else ...[
          const SizedBox(height: 14),
          PlanningRoute(key: const ValueKey('planning-route'), step: step),
          const SizedBox(height: AppSpace.s2),
          Row(
            children: [
              Expanded(child: _CurrentStep(step: step)),
              const SizedBox(width: AppSpace.s2),
              toggle,
            ],
          ),
        ],
      ],
    );
  }
}

String _stepLabel(int step) => '${L10n.planningStep(step, planStepCount)}, ${L10n.planningSteps[step - 1]}';

class _CurrentStep extends StatelessWidget {
  const _CurrentStep({required this.step});

  final int step;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    liveRegion: true,
    label: _stepLabel(step),
    excludeSemantics: true,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          L10n.planningStep(step, planStepCount),
          style: AppTypography.captionSm.copyWith(color: AppColors.textSecondary),
        ),
        Text(
          L10n.planningSteps[step - 1],
          style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary),
        ),
      ],
    ),
  );
}

/// Bốn bước xếp dọc khi mở chi tiết.
class _StepList extends StatelessWidget {
  const _StepList({required this.step});

  final int step;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (var i = 1; i <= planStepCount; i++)
        Semantics(
          container: true,
          liveRegion: i == step,
          label: i == step
              ? _stepLabel(i)
              : i < step
              ? L10n.planningStepDone(L10n.planningSteps[i - 1])
              : L10n.planningSteps[i - 1],
          excludeSemantics: true,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSize.touchMin),
            child: Row(
              children: [
                PlanningStop(step: i, current: step),
                const SizedBox(width: AppSpace.s3),
                Expanded(
                  child: Text(
                    L10n.planningSteps[i - 1],
                    style: (i == step ? AppTypography.titleMd : AppTypography.body).copyWith(
                      color: i <= step ? AppColors.textPrimary : AppColors.textMuted,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
    ],
  );
}

/// "Theo thông tin bạn nhập": trường chưa nhập thì không có dòng, không trường nào thì bỏ cả mục.
class _TripInputs extends StatelessWidget {
  const _TripInputs(this.draft);

  final TripDraft draft;

  static String _date(DateTime d) => formatCalendarDate(d.toIso8601String().substring(0, 10));

  @override
  Widget build(BuildContext context) {
    final rows = [
      if (draft.hasDates)
        (Icons.calendar_today_outlined, L10n.planningDates(_date(draft.start!), _date(draft.end!))),
      if (draft.people != null) (Icons.people_outline, L10n.planningPeople(draft.people!)),
      if (draft.budget != null) (Icons.account_balance_wallet_outlined, money(draft.budget!)),
    ];
    if (rows.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Divider(height: AppSpace.s6, thickness: 1, color: AppColors.surfaceVariant),
        Text(
          L10n.planningInputs,
          style: AppTypography.label.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: AppSpace.s2),
        Wrap(
          spacing: AppSpace.s4,
          runSpacing: AppSpace.s2,
          children: [
            for (final (icon, text) in rows)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 18, color: AppColors.primary),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(text, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
                  ),
                ],
              ),
          ],
        ),
      ],
    );
  }
}

/// Lượt đã xong: thẻ phương án xoè ra và nút mở RD-62.
class PlanningDoneContent extends StatelessWidget {
  const PlanningDoneContent({super.key, required this.count, required this.photos, this.image, required this.onOpen});

  /// 1 đến 3; `null` khi máy chủ không trả số hợp lệ.
  final int? count;

  /// Khoá ảnh đóng gói.
  final List<String> photos;

  /// Ảnh máy chủ đang hiện ở trên: mọi thẻ dùng chính ảnh này thay [photos], để nút ⓘ ghi công đúng cho cả cụm.
  final ImageProvider? image;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final count = this.count;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpace.s5),
        _title(count == null ? L10n.planningOptionsNoCount : L10n.planningOptionsCount(count), announce: true),
        if (count != null) ...[
          _hint(count == 1 ? L10n.planningOptionsHintOne : L10n.planningOptionsHintMany),
          const SizedBox(height: 20),
          // Trùng nút bên dưới nên trình đọc màn hình bỏ qua.
          ExcludeSemantics(
            child: GestureDetector(
              key: const ValueKey('planning-fan'),
              behavior: HitTestBehavior.opaque,
              onTap: onOpen,
              child: _Fan(count: count, photos: photos, image: image),
            ),
          ),
        ],
        const SizedBox(height: AppSpace.s5),
        AppButton(
          label: count == null ? L10n.planningChoicesNoCount : L10n.planningChoicesCount(count),
          block: true,
          onPressed: onOpen,
        ),
      ],
    );
  }
}

/// Cụm thẻ đánh số, bật lên lần lượt cách nhau 90 ms.
class _Fan extends StatefulWidget {
  const _Fan({required this.count, required this.photos, required this.image});

  final int count;
  final List<String> photos;
  final ImageProvider? image;

  @override
  State<_Fan> createState() => _FanState();
}

class _FanState extends State<_Fan> with SingleTickerProviderStateMixin {
  static const _cardMs = 600;
  static const _gapMs = 90;

  /// (lệch ngang, lệch dọc, góc nghiêng theo độ) của từng thẻ, theo số thẻ.
  static const _places = [
    [(0.0, 0.0, 0.0)],
    [(-60.0, 2.0, -7.0), (60.0, 2.0, 7.0)],
    [(-92.0, 6.0, -10.0), (0.0, -6.0, 0.0), (92.0, 6.0, 10.0)],
  ];

  /// Khi lặp ảnh, mỗi thẻ giữ một góc khác nhau.
  static const _crops = [Alignment(-0.76, 0), Alignment(0.04, 0), Alignment(0.84, 0)];

  late final int _totalMs = _cardMs + _gapMs * (widget.count - 1);
  late final AnimationController _deal = AnimationController(vsync: this, duration: Duration(milliseconds: _totalMs));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _deal.value = 1;
    } else if (_deal.value == 0) {
      _deal.forward();
    }
  }

  @override
  void dispose() {
    _deal.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final places = _places[widget.count - 1];
    return SizedBox(
      height: 184,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: RepaintBoundary(
          child: SizedBox(
            width: 320,
            height: 184,
            child: Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                for (var i = 0; i < places.length; i++)
                  AnimatedBuilder(
                    animation: _deal,
                    builder: (_, child) {
                      final t = ((_deal.value * _totalMs - i * _gapMs) / _cardMs).clamp(0.0, 1.0);
                      final (x, y, degrees) = places[i];
                      final rise = Curves.easeOutBack.transform(t);
                      return Opacity(
                        opacity: math.min(1, t * 3),
                        child: Transform.translate(
                          offset: Offset(x * rise, y + 120 * (1 - rise)),
                          child: Transform.rotate(angle: degrees * rise * math.pi / 180, child: child),
                        ),
                      );
                    },
                    child: _card(i),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _card(int i) {
    final photos = widget.photos;
    final image = widget.image;
    final distinct = image == null ? photos.length : 1;
    return Container(
      width: 128,
      height: 164,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(AppRadius.md), boxShadow: AppShadows.card),
      // Viền vẽ đè lên ảnh nên góc trong tự đồng tâm với góc ngoài.
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.surface, width: 5),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (distinct == 0)
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: AppIllustration.planCards[i],
                  ),
                ),
              )
            else
              PlanningImage(
                photo: image == null ? photos[i % distinct] : null,
                image: image,
                step: i + 1,
                alignment: distinct < widget.count ? _crops[i] : Alignment.center,
              ),
            Positioned(
              left: AppSpace.s3,
              bottom: AppSpace.s3,
              child: Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: AppColors.surface, shape: BoxShape.circle),
                child: Text(
                  '${i + 1}',
                  textScaler: TextScaler.noScaling,
                  style: AppTypography.subtitle.copyWith(color: AppColors.primary, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Lỗi, bị huỷ, hết giờ hoặc mất mạng: tiêu đề, câu báo và các nút có thể bấm.
class PlanningProblemContent extends StatelessWidget {
  const PlanningProblemContent({
    super.key,
    required this.title,
    this.message,
    this.banner,
    this.onRetry,
    this.onHome,
  });

  final String title;
  final String? message;
  final Widget? banner;

  /// `null` thì không có nút tương ứng.
  final VoidCallback? onRetry;
  final VoidCallback? onHome;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const SizedBox(height: AppSpace.s5),
      // Vùng thông báo đổi: trình đọc màn hình đọc cả tiêu đề và câu báo.
      Semantics(
        container: true,
        liveRegion: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _title(title),
            if (message != null) ...[
              const SizedBox(height: AppSpace.s3),
              Text(message!, style: AppTypography.body.copyWith(color: AppColors.textPrimary)),
            ],
          ],
        ),
      ),
      if (banner != null) ...[const SizedBox(height: AppSpace.s4), banner!],
      if (onRetry != null || onHome != null) const SizedBox(height: AppSpace.s5),
      if (onRetry != null) AppButton(label: L10n.retry, icon: Icons.refresh, block: true, onPressed: onRetry),
      if (onRetry != null && onHome != null) const SizedBox(height: AppSpace.s2),
      if (onHome != null)
        AppButton(
          label: L10n.planningHome,
          variant: onRetry == null ? AppButtonVariant.primary : AppButtonVariant.text,
          block: true,
          onPressed: onHome,
        ),
    ],
  );
}
