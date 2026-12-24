import 'package:flutter/material.dart';

import '../../../app/shell/placeholder_screen.dart';
import '../../../core/l10n/l10n_context.dart';

/// Trang người khác (RD-08). Khung chờ: TASK-092 dựng nội dung.
class PersonScreen extends StatelessWidget {
  const PersonScreen({super.key, required this.accountId});

  final String accountId;

  @override
  Widget build(BuildContext context) => PlaceholderScreen(code: 'RD-08', title: context.l10n.personTitle);
}
