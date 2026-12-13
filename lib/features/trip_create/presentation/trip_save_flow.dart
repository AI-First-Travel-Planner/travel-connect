import 'package:flutter/material.dart';

import '../../home/presentation/home_screen.dart';
import '../domain/saved_trip_store.dart';
import '../domain/trip_request.dart';
import 'trip_saved_screen.dart';

const String tripSavedMessage = 'Đã lưu lịch trình vào tài khoản';

void saveTripAndOpen(
  BuildContext context, {
  required TripRequest trip,
  required String optionName,
  int? estimate,
  int? travelers,
}) {
  final saved = SavedTripStore.instance.save(
    buildSavedTrip(
      trip: trip,
      optionName: optionName,
      estimate: estimate,
      travelers: travelers,
    ),
  );
  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute<void>(
      builder: (_) => TripSavedScreen(savedTrip: saved, justSaved: true),
    ),
    (route) =>
        route.settings.name == HomeScreen.routeName || route.isFirst,
  );
}
