import 'package:flutter/material.dart';

import '../../../app/shell/placeholder_screen.dart';
import '../../../core/l10n/l10n_context.dart';

/// Chuyến được chia sẻ (RD-10). Khung chờ: TASK-093 dựng nội dung.
class SharedTripScreen extends StatelessWidget {
  const SharedTripScreen({super.key, required this.sharedTripId});

  final String sharedTripId;

  @override
  Widget build(BuildContext context) => PlaceholderScreen(code: 'RD-10', title: context.l10n.sharedTripTitle);
}
