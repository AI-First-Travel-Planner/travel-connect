import 'package:flutter/material.dart';

import '../../../app/app_state.dart';
import '../../../core/l10n/strings.dart';
import '../../itinerary/presentation/itinerary_screen.dart';
import '../data/rd10_data.dart';
import '../data/rd10_logic.dart';
import 'rd10_ai_adjust_screen.dart';
import 'rd10_sheets.dart';

abstract final class Rd10UseFlow {
  static void open({
    required BuildContext context,
    required Rd10SharedTrip source,
    required VoidCallback onChanged,
  }) {
    final app = AppScope.read(context);
    final copiedId = Rd10Data.copyOf(source.id);
    Rd10Sheets.openUse(
      context: context,
      trip: source,
      copied: copiedId != null,
      onCopy: () {
        final clone = Rd10Logic.copyOf(source, app.nextTripId(), app.nextStopId + 500);
        app.trips.add(clone);
        app.nextStopId = clone.days.expand((d) => d.stops).fold(0, (n, s) => n < s.id ? s.id : n) + 1;
        Rd10Data.copiedOf.removeWhere((k, v) => v == source.id);
        Rd10Data.copiedOf[clone.id.toString()] = source.id;
        Rd10Data.extraUse[source.id] = (Rd10Data.extraUse[source.id] ?? 0) + 1;
        app.refresh();
        final nav = Navigator.of(context);
        nav.push<void>(MaterialPageRoute<void>(builder: (_) => ItineraryScreen(trip: clone)));
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(L10n.rd10CopiedToast),
            action: SnackBarAction(
              label: L10n.undo,
              onPressed: () {
                app.trips.remove(clone);
                Rd10Data.copiedOf.remove(clone.id.toString());
                Rd10Data.extraUse[source.id] = (Rd10Data.extraUse[source.id] ?? 1) - 1;
                app.refresh();
                onChanged();
              },
            ),
          ),
        );
        onChanged();
      },
      onOpenCopied: () {
        if (copiedId == null) return;
        final cloned = app.trips.where((t) => t.id.toString() == copiedId).firstOrNull;
        if (cloned == null) return;
        Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => ItineraryScreen(trip: cloned)));
        onChanged();
      },
      onAskAi: () {
        Navigator.of(context).push<void>(
          MaterialPageRoute<void>(
            builder: (_) => Rd10TuneScreen(
              sourceId: source.id,
              initialDays: source.day.length,
              initialBudget: 0,
            ),
          ),
        );
      },
    );
  }
}
