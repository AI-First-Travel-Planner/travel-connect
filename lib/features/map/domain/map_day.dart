import 'package:flutter/material.dart';

import '../../trip_create/domain/sample_itinerary.dart';

class MapDay {
  const MapDay({this.date, required this.activities});

  final DateTime? date;
  final List<ItineraryActivity> activities;
}

class MapActivityEntry {
  const MapActivityEntry({
    required this.activity,
    required this.dayIndex,
    required this.order,
    this.isLastOfDay = false,
  });

  final ItineraryActivity activity;
  final int dayIndex;
  final int order;
  final bool isLastOfDay;

  String get routeLabel {
    final leg = activity.travelToNext;
    if (leg == null || !leg.known) return 'Chưa có dữ liệu tuyến đường';
    return 'Đường nối minh họa · ${leg.label}';
  }
}

const mapDayPalette = [
  Color(0xFF0F766E),
  Color(0xFFEA580C),
  Color(0xFF7C3AED),
  Color(0xFFDB2777),
  Color(0xFF2563EB),
  Color(0xFF92400E),
];

Color mapDayColor(int index) => mapDayPalette[index % mapDayPalette.length];

const _diacritics = {
  'à': 'a', 'á': 'a', 'ạ': 'a', 'ả': 'a', 'ã': 'a',
  'â': 'a', 'ầ': 'a', 'ấ': 'a', 'ậ': 'a', 'ẩ': 'a', 'ẫ': 'a',
  'ă': 'a', 'ằ': 'a', 'ắ': 'a', 'ặ': 'a', 'ẳ': 'a', 'ẵ': 'a',
  'è': 'e', 'é': 'e', 'ẹ': 'e', 'ẻ': 'e', 'ẽ': 'e',
  'ê': 'e', 'ề': 'e', 'ế': 'e', 'ệ': 'e', 'ể': 'e', 'ễ': 'e',
  'ì': 'i', 'í': 'i', 'ị': 'i', 'ỉ': 'i', 'ĩ': 'i',
  'ò': 'o', 'ó': 'o', 'ọ': 'o', 'ỏ': 'o', 'õ': 'o',
  'ô': 'o', 'ồ': 'o', 'ố': 'o', 'ộ': 'o', 'ổ': 'o', 'ỗ': 'o',
  'ơ': 'o', 'ờ': 'o', 'ớ': 'o', 'ợ': 'o', 'ở': 'o', 'ỡ': 'o',
  'ù': 'u', 'ú': 'u', 'ụ': 'u', 'ủ': 'u', 'ũ': 'u',
  'ư': 'u', 'ừ': 'u', 'ứ': 'u', 'ự': 'u', 'ử': 'u', 'ữ': 'u',
  'ỳ': 'y', 'ý': 'y', 'ỵ': 'y', 'ỷ': 'y', 'ỹ': 'y',
  'đ': 'd',
};

String mapSearchNormalize(String value) {
  final buffer = StringBuffer();
  for (final rune in value.toLowerCase().runes) {
    final char = String.fromCharCode(rune);
    buffer.write(_diacritics[char] ?? char);
  }
  return buffer.toString();
}

String mapDateLabel(DateTime? date) {
  if (date == null) return 'Chưa xác định ngày';
  final d = date.day.toString().padLeft(2, '0');
  final m = date.month.toString().padLeft(2, '0');
  return '$d/$m/${date.year}';
}
