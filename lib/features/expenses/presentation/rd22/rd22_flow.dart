import 'package:flutter/material.dart';

import '../../../../core/models/models.dart';
import 'rd22_expense_screen.dart';
import 'rd22_spend_tab.dart';
import 'rd22_wallet_screen.dart';

class Rd22Flow {
  static Future<void> openSpend(BuildContext context, {required Trip trip}) {
    return Rd22SpendTab.openStandalone(context, trip);
  }

  static Future<void> openWallet(BuildContext context) => Rd22WalletScreen.open(context);

  static Future<void> openForm(
    BuildContext context, {
    required Trip trip,
    int day = -1,
    int? stopId,
    String placeName = '',
    int? category,
  }) {
    return Rd22ExpenseScreen.open(
      context,
      Rd22ExpenseArgs(
        trip: trip,
        day: day,
        stopId: stopId,
        placeName: placeName,
        category: category,
      ),
    );
  }
}
