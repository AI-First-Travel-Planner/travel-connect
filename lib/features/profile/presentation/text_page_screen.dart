import 'package:flutter/material.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/widgets/app_widgets.dart';

enum TextPageKind { policy, terms }

/// Chính sách quyền riêng tư / Điều khoản sử dụng mở trong ứng dụng (RD-47 g, h).
/// Prototype: `web47` của `man-47.js` (`SCREEN.policy`, `SCREEN.terms`).
class TextPageScreen extends StatefulWidget {
  const TextPageScreen({super.key, required this.kind});

  final TextPageKind kind;

  @override
  State<TextPageScreen> createState() => _TextPageScreenState();
}

class _TextPageScreenState extends State<TextPageScreen> {
  final Set<int> _open = {};

  @override
  Widget build(BuildContext context) {
    final policy = widget.kind == TextPageKind.policy;
    final title = policy ? L10n.privacyPolicy : L10n.privacyTerms;
    final slug = policy ? 'quyen-rieng-tu' : 'dieu-khoan';
    final sections = policy ? L10n.policySections : L10n.termsSections;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 8, 8, 8),
              child: Row(
                children: [
                  AppIconButton(
                    icon: Icons.close,
                    label: L10n.close,
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(title, style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary)),
                        Text(
                          'example.com/$slug',
                          style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  AppIconButton(
                    icon: Icons.open_in_new,
                    label: L10n.privacyOpenBrowser,
                    onPressed: () {
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(const SnackBar(content: Text(L10n.privacyBrowserSample)));
                    },
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(AppSize.layoutGutter, 0, AppSize.layoutGutter, AppSpace.s6),
                children: [
                  Text(title, style: AppTypography.headlineSm.copyWith(color: AppColors.textPrimary)),
                  const SizedBox(height: AppSpace.s2),
                  Text(L10n.privacyVersion, style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
                  for (var i = 0; i < sections.length; i++) ...[
                    InkWell(
                      onTap: () => setState(() => _open.contains(i) ? _open.remove(i) : _open.add(i)),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: AppSize.touchMin),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                sections[i].$1,
                                style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary),
                              ),
                            ),
                            Icon(
                              _open.contains(i) ? Icons.expand_less : Icons.expand_more,
                              size: 22,
                              color: AppColors.textMuted,
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (_open.contains(i))
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpace.s2),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            for (final paragraph in sections[i].$2)
                              Padding(
                                padding: const EdgeInsets.only(bottom: AppSpace.s2),
                                child: Text(
                                  paragraph,
                                  style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary, height: 1.5),
                                ),
                              ),
                          ],
                        ),
                      ),
                  ],
                  const SizedBox(height: AppSpace.s4),
                  Text(L10n.privacyContact, style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
