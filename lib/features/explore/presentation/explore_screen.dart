import 'package:flutter/material.dart';

import '../../../app/shell/placeholder_screen.dart';
import '../../../core/l10n/l10n_context.dart';

/// Khám phá (RD-60). Khung chờ: TASK-090 dựng nội dung.
class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context) => PlaceholderScreen(code: 'RD-60', title: context.l10n.exploreTitle);
}
