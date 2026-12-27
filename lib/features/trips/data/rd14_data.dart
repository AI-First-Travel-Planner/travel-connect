import 'package:flutter/material.dart';

import '../../../core/l10n/strings.dart';
import '../../../core/models/models.dart';
import '../../../core/utils/format.dart';
import '../../../features/itinerary/presentation/rd64/rd64_data.dart';
import 'rd11_data.dart';

class Rd14Show {
  Rd14Show({this.at = false, this.cost = false, this.pic = false});

  bool at;
  bool cost;
  bool pic;

  Rd14Show copy() => Rd14Show(at: at, cost: cost, pic: pic);
}

class Rd14State {
  Rd14State({
    required this.see,
    required this.show,
    required this.linkVersion,
    required this.story,
  });

  TripPrivacy see;
  Rd14Show show;
  int linkVersion;
  String story;
}

abstract final class Rd14Data {
  static final Map<int, Rd14State> _states = {};
  static const List<String> linkSuffix = ['7K2M', '4Q9T', '8HX3'];

  static const Map<String, String> photoKeys = {
    'Phố cổ': 'hoianst',
    'Biển Mỹ Khê': 'mykhe',
    'Mì Quảng': 'miquang',
    'Mì Quảng Chú Năm': 'miquang',
    'Bãi Sau': 'baisau',
    'Hải đăng': 'haidang',
    'Tượng Chúa Kitô': 'tuongchua',
    'Hòn Bà': 'honba',
    'Bánh khọt': 'banhkhot',
    'Bánh khọt Dì Tư': 'banhkhot',
    'Bảo tàng Chăm': 'cham',
    'Cầu Rồng': 'danang',
    'Bán đảo Sơn Trà': 'sontra',
    'Cà phê Góc Phố': 'hoian',
  };

  static Rd14State stateOf(Trip trip) => _states.putIfAbsent(
        trip.id,
        () => Rd14State(
          see: trip.see,
          show: Rd14Show(),
          linkVersion: 0,
          story: trip.desc,
        ),
      );

  static String cityOf(Trip trip) => trip.destinations.isEmpty
      ? L10n.rd14Schedule
      : trip.destinations.first.name;

  static String whenOf(Trip trip) => dateRange(trip.start, trip.end);

  static int estimatedCost(Trip trip) {
    if (!trip.hasPlan) return 0;
    final city = trip.destinations.isEmpty ? '' : trip.destinations.first.name;
    return Rd64Data.estimate(
      days: trip.days,
      people: trip.people ?? 1,
      city: city,
      stayIndex: trip.stayIndex,
    ).total;
  }

  static String costOf(Trip trip) {
    final value = trip.budget ?? estimatedCost(trip);
    return value > 0 ? '${L10n.rd14Estimated} ${money(value)}' : L10n.notIncluded;
  }

  static bool isGone(Trip trip) => trip.end.isBefore(DateTime.now());

  static String privacyLabel(TripPrivacy value) => switch (value) {
        TripPrivacy.me => L10n.rd14Private,
        TripPrivacy.link => L10n.rd14Link,
        TripPrivacy.all => L10n.rd14Public,
      };

  static String privacyHint(TripPrivacy value) => switch (value) {
        TripPrivacy.me => L10n.rd14PrivateHint,
        TripPrivacy.link => L10n.rd14LinkHint,
        TripPrivacy.all => L10n.rd14PublicHint,
      };

  static IconData privacyIcon(TripPrivacy value) => switch (value) {
        TripPrivacy.me => Icons.lock_outline,
        TripPrivacy.link => Icons.link,
        TripPrivacy.all => Icons.public,
      };

  static String whatOf(Rd14Show show) => [
        L10n.rd14Schedule,
        if (show.at) L10n.rd14WhenItem,
        if (show.cost) L10n.rd14CostItem,
        if (show.pic) L10n.rd14PicItem,
      ].join(', ');

  static String linkOf(Trip trip) {
    final state = stateOf(trip);
    final city = bare(cityOf(trip)).replaceAll(RegExp(r'[^a-z]'), '');
    final prefix = city.isEmpty ? 'TR' : city.substring(0, city.length > 2 ? 2 : city.length).toUpperCase();
    return '$prefix${linkSuffix[state.linkVersion % linkSuffix.length]}';
  }

  static List<String> picsOf(Trip trip, Rd14Show show) {
    final photos = <String>[];
    void add(String? key) {
      if (key == null || key.isEmpty) return;
      if (!photos.contains(key)) photos.add(key);
    }

    add(Rd11Data.coverOf(trip));
    if (show.pic) {
      for (final memory in Rd11Data.memoriesOf(trip.id)) {
        add(memory.photo);
      }
    }
    for (final day in trip.days) {
      for (final stop in day.stops) {
        add(photoKeys[stop.name]);
      }
    }
    return photos.take(5).toList();
  }

  static String lineOf(Trip trip, Rd14Show show) {
    final stops = trip.days.fold<int>(0, (sum, d) => sum + d.stops.length);
    final parts = <String>[
      '${trip.days.length} ${L10n.rd14Days}',
      '$stops ${L10n.rd14Stops}',
      if ((trip.people ?? 0) > 0) '${trip.people} ${L10n.rd14People}',
    ];
    final lines = <String>[parts.join(' · ')];
    if (show.at) lines.add(whenOf(trip));
    if (show.cost) lines.add(costOf(trip));
    return lines.join('\n');
  }
}
