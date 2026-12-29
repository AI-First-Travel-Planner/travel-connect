// TASK-113 · TC-T113-9: `openMyTrip` mở lịch của đúng chuyến vừa chép, không mở danh sách chuyến.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app_itinerary_source.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/app/community_navigator.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/trip_expense/data/trip_expense_repository_provider.dart';
import 'package:travel_connect/features/itinerary/data/itinerary_repository_provider.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary.dart';
import 'package:travel_connect/features/itinerary/domain/itinerary_repository.dart';
import 'package:travel_connect/features/itinerary/presentation/itinerary_screen.dart';
import 'package:travel_connect/features/trips/presentation/trips_screen.dart';

import '../support/fake_trip_expense_repository.dart';

/// Chỉ cần biết màn lịch xin chuyến nào; mất mạng là đủ để màn dựng xong.
class _LoadsOffline implements ItineraryRepository {
  final loaded = <String>[];

  @override
  Future<Result<Itinerary>> load(String tripId) async {
    loaded.add(tripId);
    return const Err(OfflineFailure());
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets('TC-T113-9: openMyTrip(context, "trip-9") đẩy ItineraryScreen có serverTripId == "trip-9"', (tester) async {
    final repo = _LoadsOffline();
    final appState = AppState();
    await tester.pumpWidget(ProviderScope(
      retry: (_, _) => null,
      overrides: [
        itineraryRepositoryProvider.overrideWithValue(repo),
        tripExpenseRepositoryProvider.overrideWithValue(FakeTripExpenseRepository()),
        localItinerarySourceProvider.overrideWithValue(AppItinerarySource.of(appState)),
      ],
      child: AppScope(
        state: appState,
        child: MaterialApp(
          theme: AppTheme.light(),
          locale: const Locale('vi'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => const AppCommunityNavigator().openMyTrip(context, 'trip-9'),
              child: const Text('mở'),
            ),
          ),
        ),
      ),
    ));

    await tester.tap(find.text('mở'));
    await tester.pumpAndSettle();

    expect(tester.widget<ItineraryScreen>(find.byType(ItineraryScreen)).serverTripId, 'trip-9');
    expect(find.byType(TripsScreen), findsNothing);
    expect(repo.loaded, ['trip-9']);
  });
}
