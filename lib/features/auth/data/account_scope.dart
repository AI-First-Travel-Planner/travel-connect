import 'package:flutter/widgets.dart';

import 'account_service.dart';

class AccountScope extends InheritedWidget {
  const AccountScope({super.key, required this.service, required super.child});

  final LocalAccountService service;

  static AccountScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AccountScope>();

  @override
  bool updateShouldNotify(AccountScope oldWidget) => oldWidget.service != service;
}
