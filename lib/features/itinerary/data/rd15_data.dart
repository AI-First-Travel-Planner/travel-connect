import 'dart:math';

import 'package:flutter/material.dart';

import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/utils/format.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/features/itinerary/presentation/rd56/rd56_data.dart';

enum Rd15SegmentKind { stay, go, day }

class Rd15StopPoint {
  const Rd15StopPoint({
    required this.stop,
    required this.dayIndex,
    required this.orderInDay,
    required this.point,
  });

  final Stop stop;
  final int dayIndex;
  final int orderInDay;
  final Rd56PointSpec point;
}

class Rd15Segment {
  const Rd15Segment({
    required this.kind,
    required this.from,
    required this.to,
    required this.start,
    required this.duration,
    this.points = const [],
    this.length = 0,
    this.mode,
    this.distanceKm,
  });

  final Rd15SegmentKind kind;
  final Rd15StopPoint from;
  final Rd15StopPoint? to;
  final double start;
  final double duration;
  final List<Offset> points;
  final double length;
  final LegMode? mode;
  final String? distanceKm;

  double get end => start + duration;
}

class Rd15Timeline {
  const Rd15Timeline({
    required this.points,
    required this.segments,
    required this.total,
  });

  final List<Rd15StopPoint> points;
  final List<Rd15Segment> segments;
  final double total;

  bool get isEmpty => points.isEmpty;
}

abstract final class Rd15Data {
  static const speeds = <(String, double)>[
    (L10n.rd15Slow, 0.6),
    (L10n.rd15Normal, 1.0),
    (L10n.rd15Fast, 1.6),
  ];

  static const formats = [L10n.rd15Vertical, L10n.rd15Square];

  static double ease(double f) =>
      f < 0.5 ? 2 * f * f : 1 - pow(-2 * f + 2, 2) / 2;

  static String mmss(double seconds) =>
      '${(seconds / 60).floor()}:${(seconds % 60).floor().toString().padLeft(2, '0')}';

  static Rd15Timeline build(Trip trip, int dayFilter) {
    final base = Rd56MapBase.ofTrip(trip);
    final located = <Rd15StopPoint>[];
    for (var d = 0; d < trip.days.length; d++) {
      if (dayFilter >= 0 && dayFilter != d) continue;
      final stops = trip.days[d].stops;
      for (var i = 0; i < stops.length; i++) {
        final stop = stops[i];
        if (Rd56Data.lostStops.contains(stop.name)) continue;
        final point = stop.mine ? null : base.positions[stop.name];
        if (point == null) continue;
        located.add(Rd15StopPoint(stop: stop, dayIndex: d, orderInDay: i, point: point));
      }
    }
    final segments = <Rd15Segment>[];
    var at = 0.0;
    for (var i = 0; i < located.length; i++) {
      final cur = located[i];
      segments.add(Rd15Segment(
        kind: Rd15SegmentKind.stay,
        from: cur,
        to: cur,
        start: at,
        duration: 1.4,
        points: [base.spin(cur.point)],
      ));
      at += 1.4;
      final next = i + 1 < located.length ? located[i + 1] : null;
      if (next == null) continue;
      if (next.dayIndex != cur.dayIndex) {
        segments.add(Rd15Segment(
          kind: Rd15SegmentKind.day,
          from: cur,
          to: next,
          start: at,
          duration: 1.2,
          points: [base.spin(cur.point), base.spin(next.point)],
        ));
        at += 1.2;
        continue;
      }
      final pts = base.waypoints(cur.point, next.point);
      var length = 0.0;
      for (var k = 1; k < pts.length; k++) {
        length += (pts[k] - pts[k - 1]).distance;
      }
      final duration = min(3.2, max(1.6, length / 260));
      final linked = next.orderInDay == cur.orderInDay + 1 ? cur.stop.leg : null;
      segments.add(Rd15Segment(
        kind: Rd15SegmentKind.go,
        from: cur,
        to: next,
        start: at,
        duration: duration,
        points: pts,
        length: length,
        mode: linked,
        distanceKm: linked == null ? null : Rd56Data.kmBetween(cur.stop, next.stop),
      ));
      at += duration;
    }
    return Rd15Timeline(points: located, segments: segments, total: at);
  }

  static Offset along(List<Offset> pts, double length, double f) {
    if (pts.isEmpty) return Offset.zero;
    if (pts.length == 1) return pts.first;
    var remaining = f * length;
    for (var i = 1; i < pts.length; i++) {
      final d = (pts[i] - pts[i - 1]).distance;
      if (remaining <= d || i == pts.length - 1) {
        final k = d > 0 ? min(1.0, remaining / d) : 1.0;
        return Offset.lerp(pts[i - 1], pts[i], k)!;
      }
      remaining -= d;
    }
    return pts.last;
  }

  static Offset partialPoint(List<Offset> pts, double f) {
    if (pts.isEmpty) return Offset.zero;
    if (pts.length == 1) return pts.first;
    var length = 0.0;
    for (var i = 1; i < pts.length; i++) {
      length += (pts[i] - pts[i - 1]).distance;
    }
    return along(pts, length, f);
  }

  static String fileName(String city) =>
      'Nhin-lai-${bare(city).replaceAll(RegExp(r'[^\w]+'), '-')}.mp4';
}
