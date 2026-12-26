import 'package:flutter/material.dart';

import '../../../core/data/destination_catalog.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/models/models.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/place_image.dart';

class Rd11Memory {
  const Rd11Memory({required this.photo, required this.title, this.story = ''});

  final String photo;
  final String title;
  final String story;
}

class Rd11Note {
  const Rd11Note({required this.text, this.task = false, this.done = false});

  final String text;
  final bool task;
  final bool done;
}

abstract final class Rd11Data {
  static const roll = [
    'danang',
    'hoianst',
    'mykhe',
    'hue',
    'vungtau',
    'dalat',
    'sontra',
    'baisau',
    'haidang',
    'miquang',
    'cham',
    'hoian',
  ];

  static const defaultCover = 'palms';

  static final Map<int, String> covers = {};
  static final Map<int, List<Rd11Memory>> memories = {};
  static final Map<int, List<Rd11Note>> notes = {};

  static String coverOf(Trip trip) {
    final chosen = covers[trip.id];
    if (chosen != null) return chosen;
    for (final d in trip.destinations) {
      final key = DestinationCatalog.coverFor(d.name);
      if (key != null) return key;
    }
    return defaultCover;
  }

  static String coverTitle(String photo) => photo;

  static List<Rd11Memory> memoriesOf(int tripId) => memories[tripId] ?? const [];

  static List<Rd11Note> notesOf(int tripId) => notes[tripId] ?? const [];

  static void setNotes(int tripId, List<Rd11Note> items) => notes[tripId] = items;

  static void setMemories(int tripId, List<Rd11Memory> items) => memories[tripId] = items;

  static void seed(Trip trip) {
    if (covers.containsKey(trip.id)) return;
    final city = trip.destinations.isEmpty ? '' : trip.destinations.first.name;
    if (city == 'Vũng Tàu') {
      memories[trip.id] = const [
        Rd11Memory(photo: 'baisau', title: 'Bãi Sau lúc sáu giờ', story: 'Cả nhà dậy sớm, nước rất êm.'),
        Rd11Memory(photo: 'haidang', title: 'Lên hải đăng'),
        Rd11Memory(photo: 'banhkhot', title: 'Bánh khọt nóng'),
      ];
      notes[trip.id] = const [
        Rd11Note(text: 'Đặt phòng sớm để có giá tốt', task: true, done: true),
        Rd11Note(text: 'Mang đồ bơi và khăn tắm', task: true),
      ];
    } else if (city == 'Đà Nẵng') {
      notes[trip.id] = const [
        Rd11Note(text: 'Mang áo khoác mỏng, tối ở Sơn Trà khá lạnh'),
        Rd11Note(text: 'Thuê xe máy', task: true, done: true),
        Rd11Note(text: 'Mua quà ở chợ Hàn', task: true),
      ];
    }
  }

  static String cityOf(Trip trip) => trip.title;

  static String whenOf(Trip trip) {
    final end = trip.start.add(Duration(days: trip.dayCount - 1));
    return '${dayMonth(trip.start)} – ${dayMonthYear(end)}';
  }

  static String statusOf(Trip trip, {bool offline = false, bool fresh = false}) {
    if (offline) return 'Chưa tải về máy';
    if (!trip.hasPlan) return 'Chưa có lịch trình';
    if (fresh) return 'Có phương án mới';
    if (trip.planMismatch) return 'Lịch trình chưa khớp';
    return whenOf(trip);
  }

  static Color? statusColor(Trip trip, {bool offline = false, bool fresh = false}) {
    if (offline || !trip.hasPlan || fresh) return AppColors.primary;
    if (trip.planMismatch) return AppColors.warning;
    return AppColors.textSecondary;
  }

  static String photoOf(Trip trip) {
    if (trip.destinations.isEmpty) return PlaceImage.keyFor('');
    return coverOf(trip);
  }
}
