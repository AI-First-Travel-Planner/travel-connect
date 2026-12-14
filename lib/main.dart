import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'features/auth/presentation/login_screen.dart';
import 'features/home/presentation/home_screen.dart';
import 'features/map/domain/map_day.dart';
import 'features/map/presentation/trip_map_screen.dart';
import 'features/trip_create/domain/saved_trip.dart';
import 'features/trip_create/domain/saved_trip_store.dart';
import 'features/trip_create/domain/alternative_plan.dart';
import 'features/trip_create/domain/itinerary_option.dart';
import 'features/trip_create/domain/trip_request.dart';
import 'features/trip_create/presentation/alternative_result_screen.dart';
import 'features/trip_create/presentation/itinerary_detail_screen.dart';
import 'features/trip_create/presentation/trip_create_error_screen.dart';
import 'features/trip_create/presentation/trip_create_screen.dart';
import 'features/trip_create/presentation/trip_loading_screen.dart';
import 'features/trip_create/presentation/trip_options_screen.dart';
import 'features/trip_create/presentation/trip_options_result_screen.dart';
import 'features/trip_create/presentation/trip_saved_screen.dart';

void main() {
  runApp(const TravelConnectApp());
}

class TravelConnectApp extends StatelessWidget {
  const TravelConnectApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Preview trực tiếp: ?screen=home|create|options|error (mock, chưa nối API).
    // Chấp nhận thêm dạng fragment #home/#create/#options/#error trong bản
    // debug web. Chỉ bật khi debug + web; bản release/profile luôn vào luồng
    // đăng nhập.
    final previewEnabled = kDebugMode && kIsWeb;
    final preview = previewEnabled
        ? Uri.base.queryParameters['screen'] ??
              Uri.base.fragment.replaceAll('#', '')
        : '';

    return MaterialApp(
      title: 'AI Travel Planner',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: SavedTripsPreview(
        screen: SavedTripsPreviewScreen.values.firstWhere(
          (value) => value.name == preview,
          orElse: () => SavedTripsPreviewScreen.login,
        ),
      ),
    );
  }
}

enum SavedTripsPreviewScreen {
  login,
  home,
  create,
  options,
  loading,
  itinerary,
  saved,
  error,
  alternative,
  limited1,
  limited2,
  map,
}

class SavedTripsPreview extends StatelessWidget {
  const SavedTripsPreview({super.key, required this.screen});

  final SavedTripsPreviewScreen screen;

  @override
  Widget build(BuildContext context) {
    switch (screen) {
      case SavedTripsPreviewScreen.loading:
        return const TripLoadingScreen(
          destinations: ['Đà Nẵng'],
          departDate: '20/12/2026',
          returnDate: '23/12/2026',
          budget: 8000000,
        );
      case SavedTripsPreviewScreen.error:
        return const TripCreateErrorScreen(
          destinations: ['Đà Nẵng'],
          departDate: '20/12/2026',
          returnDate: '23/12/2026',
          budget: 8000000,
        );
      case SavedTripsPreviewScreen.alternative:
        return AlternativeResultScreen(
          travelers: 2,
          plan: sampleAlternativePlan(
            request: const TripRequest(
              destinations: ['Đà Nẵng', 'Hội An'],
              departDate: '20/12/2026',
              returnDate: '23/12/2026',
              budget: 8000000,
            ),
            travelers: 2,
            dailyWindow: '08:00–20:00',
            interests: const {'Ẩm thực', 'Mua sắm'},
            tripTypes: const {'Gia đình'},
            vehicles: const {'Xe máy'},
          ),
        );
      case SavedTripsPreviewScreen.options:
        return TripOptionsScreen(
          draft: TripOptionsDraft(),
          destinations: const ['Đà Nẵng'],
          departDate: '20/12/2026',
          returnDate: '23/12/2026',
          budget: 8000000,
        );
      case SavedTripsPreviewScreen.limited1:
        const limited1Trip = TripRequest(
          destinations: ['Đà Nẵng', 'Hội An'],
          departDate: '20/12/2026',
          returnDate: '23/12/2026',
          budget: 8000000,
        );
        return TripOptionsResultScreen(
          trip: limited1Trip,
          travelers: 2,
          options: sampleItineraryOptionsFor(limited1Trip).take(1).toList(),
        );
      case SavedTripsPreviewScreen.limited2:
        const limited2Trip = TripRequest(
          destinations: ['Đà Nẵng', 'Hội An'],
          departDate: '20/12/2026',
          returnDate: '23/12/2026',
          budget: 8000000,
        );
        return TripOptionsResultScreen(
          trip: limited2Trip,
          travelers: 2,
          options: sampleItineraryOptionsFor(limited2Trip).take(2).toList(),
        );
      case SavedTripsPreviewScreen.map:
        final mapTrip = SavedTripStore.instance.trips.firstOrNull;
        if (mapTrip == null) return const TripMapScreen();
        return TripMapScreen(
          title: mapTrip.optionName,
          destinationNames: mapTrip.destinations,
          dateRange: mapTrip.dateRangeLabel,
          initialDayIndex: 0,
          days: [
            for (var i = 0; i < mapTrip.days.length; i++)
              MapDay(
                date: mapTrip.trip.depart?.add(Duration(days: i)),
                activities: mapTrip.days[i].activities,
              ),
          ],
        );
      case SavedTripsPreviewScreen.create:
        return const TripCreateScreen();
      case SavedTripsPreviewScreen.home:
        return const HomeScreen();
      case SavedTripsPreviewScreen.itinerary:
        final trip = SavedTripStore.instance.trips.firstOrNull;
        return trip == null
            ? const HomeScreen()
            : ItineraryDetailScreen(
                trip: trip.trip,
                optionName: trip.optionName,
                travelers: trip.travelers,
                estimate: trip.estimate,
              );
      case SavedTripsPreviewScreen.saved:
        final SavedTrip? trip = SavedTripStore.instance.trips.firstOrNull;
        return trip == null
            ? const HomeScreen()
            : TripSavedScreen(savedTrip: trip);
      case SavedTripsPreviewScreen.login:
        return Builder(
          builder: (context) => LoginScreen(
            onLoginSuccess: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  settings: const RouteSettings(name: HomeScreen.routeName),
                  builder: (_) => const HomeScreen(),
                ),
              );
            },
          ),
        );
    }
  }
}
