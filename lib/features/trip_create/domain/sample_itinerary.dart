import 'package:latlong2/latlong.dart';

import 'place_category.dart';
import 'trip_request.dart';

class ItineraryTravel {
  const ItineraryTravel({required this.label, this.minutes});

  final String label;
  final int? minutes;

  bool get known => minutes != null;
}

class ItineraryActivity {
  const ItineraryActivity({
    required this.id,
    required this.title,
    required this.place,
    this.start,
    this.durationMinutes,
    this.travelToNext,
    this.location,
    this.category,
    this.imageUrl,
  });

  final String id;
  final String title;
  final String place;
  final String? start;
  final int? durationMinutes;
  final ItineraryTravel? travelToNext;
  final LatLng? location;
  final PlaceCategory? category;
  final String? imageUrl;

  PlaceCategory get resolvedCategory => category ?? PlaceCategory.sightseeing;

  bool get hasSchedule => start != null && durationMinutes != null;

  ItineraryActivity copyWith({
    String? title,
    String? place,
    String? start,
    bool clearStart = false,
    int? durationMinutes,
    bool clearDuration = false,
    ItineraryTravel? travelToNext,
    bool clearTravel = false,
    LatLng? location,
    PlaceCategory? category,
    String? imageUrl,
  }) {
    return ItineraryActivity(
      id: id,
      title: title ?? this.title,
      place: place ?? this.place,
      start: clearStart ? null : (start ?? this.start),
      durationMinutes:
          clearDuration ? null : (durationMinutes ?? this.durationMinutes),
      travelToNext:
          clearTravel ? null : (travelToNext ?? this.travelToNext),
      location: location ?? this.location,
      category: category ?? this.category,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }
}

class ItineraryDayPlan {
  ItineraryDayPlan({required List<ItineraryActivity> activities})
      : activities = List.of(activities);

  final List<ItineraryActivity> activities;
}

class ItineraryOptionPlan {
  ItineraryOptionPlan({
    required this.name,
    required List<ItineraryDayPlan> days,
  }) : days = [
          for (final d in days)
            ItineraryDayPlan(activities: d.activities),
        ];

  final String name;
  final List<ItineraryDayPlan> days;
}

String _cityKey(TripRequest trip) {
  final first = trip.destinations.isEmpty ? '' : trip.destinations.first;
  return first.split(',').first.trim().toLowerCase();
}

ItineraryOptionPlan sampleOptionPlan({
  required TripRequest trip,
  required String optionName,
  required int dayNumber,
}) {
  final city = _cityKey(trip);
  final isHue = city.contains('huế') || city.contains('hue');
  final isHoiAn = city.contains('hội an') || city.contains('hoi an');
  final isDaNang = city.contains('đà nẵng') || city.contains('da nang');
  final isDaLat = city.contains('đà lạt') || city.contains('da lat');
  final day = dayNumber.clamp(1, 99);
  final second = optionName.endsWith('2');

  List<ItineraryActivity> activities;
  if (isHue) {
    activities = day == 1
        ? (second ? _hueDay1Alt : _hueDay1)
        : (second ? _hueDay2Alt : _hueDay2);
  } else if (isHoiAn) {
    activities = day == 1 ? _hoiAnDay1 : _hoiAnDay2;
  } else if (isDaNang) {
    activities = day == 1 ? _daNangDay1 : _daNangDay2;
  } else if (isDaLat) {
    activities = day == 1 ? _daLatDay1 : _daLatDay2;
  } else {
    activities = day == 1 ? _genericDay1 : _genericDay2;
  }
  return ItineraryOptionPlan(
    name: optionName,
    days: [ItineraryDayPlan(activities: activities)],
  );
}

const _legCity = ItineraryTravel(label: '≈ 15 phút · Xe máy', minutes: 15);
const _legShort = ItineraryTravel(label: '≈ 10 phút · Xe máy', minutes: 10);
const _legCar = ItineraryTravel(label: '≈ 10 phút · Ô tô', minutes: 10);
const _legCar20 = ItineraryTravel(label: '≈ 20 phút · Ô tô', minutes: 20);
const _leg25 = ItineraryTravel(label: '≈ 25 phút · Xe máy', minutes: 25);
const _leg15Car = ItineraryTravel(label: '≈ 15 phút · Ô tô', minutes: 15);
const _leg20 = ItineraryTravel(label: '≈ 20 phút · Xe máy', minutes: 20);
const _legUnknown =
    ItineraryTravel(label: 'Chưa xác định thời gian di chuyển');

const _hueDay1 = [
  ItineraryActivity(
    id: 'hue1-a1',
    title: 'Tham quan Đại Nội Huế',
    place: 'Đại Nội, phường Phú Hậu',
    start: '08:00',
    durationMinutes: 90,
    travelToNext: _legCity,
    location: LatLng(16.4698, 107.5787),
    category: PlaceCategory.sightseeing,
  ),
  ItineraryActivity(
    id: 'hue1-a2',
    title: 'Ăn trưa tại Huế',
    place: 'Quán bún bò gần Đại Nội',
    start: '12:00',
    durationMinutes: 60,
    travelToNext: _legUnknown,
    location: LatLng(16.4672, 107.5795),
    category: PlaceCategory.food,
  ),
  ItineraryActivity(
    id: 'hue1-a3',
    title: 'Tham quan chùa Thiên Mụ',
    place: 'Chùa Thiên Mụ, đường Kim Long',
    location: LatLng(16.4537, 107.5448),
    category: PlaceCategory.sightseeing,
  ),
];

const _hueDay1Alt = [
  ItineraryActivity(
    id: 'hue1b-a1',
    title: 'Tham quan Đại Nội Huế',
    place: 'Đại Nội, phường Phú Hậu',
    start: '07:30',
    durationMinutes: 120,
    travelToNext: _legCar,
    location: LatLng(16.4698, 107.5787),
    category: PlaceCategory.sightseeing,
  ),
  ItineraryActivity(
    id: 'hue1b-a2',
    title: 'Ăn trưa tại Huế',
    place: 'Nhà hàng hải sản trên đường Nguyễn Huệ',
    start: '11:30',
    durationMinutes: 45,
    travelToNext: _legCar20,
    location: LatLng(16.4600, 107.5850),
    category: PlaceCategory.food,
  ),
  ItineraryActivity(
    id: 'hue1b-a3',
    title: 'Tham quan chùa Thiên Mụ',
    place: 'Chùa Thiên Mụ, đường Kim Long',
    start: '13:30',
    durationMinutes: 60,
    location: LatLng(16.4537, 107.5448),
    category: PlaceCategory.sightseeing,
  ),
];

const _hueDay2 = [
  ItineraryActivity(
    id: 'hue2-a1',
    title: 'Tham quan Hoàng thành',
    place: 'Cửa Ngăn, Hoàng thành Huế',
    start: '08:30',
    durationMinutes: 120,
    travelToNext: _leg25,
    location: LatLng(16.4683, 107.5794),
    category: PlaceCategory.sightseeing,
  ),
  ItineraryActivity(
    id: 'hue2-a2',
    title: 'Ăn trưa tại Huế',
    place: 'Bún bò Huế đường Lê Lợi',
    start: '11:00',
    durationMinutes: 60,
    travelToNext: _legShort,
    location: LatLng(16.4637, 107.5905),
    category: PlaceCategory.food,
  ),
  ItineraryActivity(
    id: 'hue2-a3',
    title: 'Tham quan lăng Tự Đức',
    place: 'Lăng Tự Đức, phường Thuỷ Xuân',
    start: '14:00',
    durationMinutes: 90,
    location: LatLng(16.4300, 107.5638),
    category: PlaceCategory.sightseeing,
  ),
];

const _hueDay2Alt = [
  ItineraryActivity(
    id: 'hue2b-a1',
    title: 'Tham quan Hoàng thành',
    place: 'Cửa Ngăn, Hoàng thành Huế',
    start: '09:00',
    durationMinutes: 90,
    travelToNext: _legUnknown,
    location: LatLng(16.4683, 107.5794),
    category: PlaceCategory.sightseeing,
  ),
  ItineraryActivity(
    id: 'hue2b-a2',
    title: 'Ăn trưa tại Huế',
    place: 'Cơm hến trên đường Nguyễn Du',
    start: '12:00',
    durationMinutes: 45,
    travelToNext: _leg15Car,
    location: LatLng(16.4590, 107.5853),
    category: PlaceCategory.food,
  ),
  ItineraryActivity(
    id: 'hue2b-a3',
    title: 'Tham quan lăng Tự Đức',
    place: 'Lăng Tự Đức, phường Thuỷ Xuân',
    start: '14:00',
    durationMinutes: 120,
    location: LatLng(16.4300, 107.5638),
    category: PlaceCategory.sightseeing,
  ),
];

const _hoiAnDay1 = [
  ItineraryActivity(
    id: 'hoian1-a1',
    title: 'Tham quan Phố cổ Hội An',
    place: 'Phố cổ Hội An',
    start: '08:00',
    durationMinutes: 120,
    travelToNext: _legShort,
    location: LatLng(15.8801, 108.3380),
    category: PlaceCategory.sightseeing,
  ),
  ItineraryActivity(
    id: 'hoian1-a2',
    title: 'Ăn trưa tại Hội An',
    place: 'Cao lầu bà Bảy',
    start: '11:00',
    durationMinutes: 60,
    travelToNext: _legCity,
    location: LatLng(15.8778, 108.3276),
    category: PlaceCategory.food,
  ),
  ItineraryActivity(
    id: 'hoian1-a3',
    title: 'Tham quan chùa Cầu',
    place: 'Chùa Cầu, phố cổ',
    location: LatLng(15.8773, 108.3262),
    category: PlaceCategory.sightseeing,
  ),
];

const _hoiAnDay2 = [
  ItineraryActivity(
    id: 'hoian2-a1',
    title: 'Tham quan rừng dừa Bảy Mẫu',
    place: 'Cẩm Thanh',
    start: '08:00',
    durationMinutes: 90,
    travelToNext: _leg20,
    location: LatLng(15.8936, 108.3751),
    category: PlaceCategory.entertainment,
  ),
  ItineraryActivity(
    id: 'hoian2-a2',
    title: 'Ăn trưa tại Hội An',
    place: 'Nhà hàng ven sông Hoài',
    start: '11:30',
    durationMinutes: 60,
    location: LatLng(15.8770, 108.3298),
    category: PlaceCategory.food,
  ),
];

const _daNangDay1 = [
  ItineraryActivity(
    id: 'danang1-a1',
    title: 'Tham quan Bà Nà Hills',
    place: 'Hoà Ninh, Hoà Vang',
    start: '08:00',
    durationMinutes: 180,
    travelToNext: _leg25,
    location: LatLng(15.9977, 107.9888),
    category: PlaceCategory.entertainment,
  ),
  ItineraryActivity(
    id: 'danang1-a2',
    title: 'Ăn trưa tại Đà Nẵng',
    place: 'Mì Quảng bà Mua',
    start: '12:30',
    durationMinutes: 60,
    travelToNext: _legUnknown,
    location: LatLng(16.0600, 108.2200),
    category: PlaceCategory.food,
  ),
  ItineraryActivity(
    id: 'danang1-a3',
    title: 'Tham quan cầu Rồng',
    place: 'Đường Nguyễn Văn Linh',
    location: LatLng(16.0614, 108.2274),
    category: PlaceCategory.sightseeing,
  ),
];

const _daNangDay2 = [
  ItineraryActivity(
    id: 'danang2-a1',
    title: 'Tham quan Bán đảo Sơn Trà',
    place: 'Sơn Trà',
    start: '08:00',
    durationMinutes: 120,
    travelToNext: _leg20,
    location: LatLng(16.1150, 108.2700),
    category: PlaceCategory.sightseeing,
  ),
  ItineraryActivity(
    id: 'danang2-a2',
    title: 'Ăn trưa tại Đà Nẵng',
    place: 'Bánh xèo bà Dưỡng',
    start: '11:30',
    durationMinutes: 45,
    location: LatLng(16.0640, 108.2169),
    category: PlaceCategory.food,
  ),
];

const _daLatDay1 = [
  ItineraryActivity(
    id: 'dalat1-a1',
    title: 'Tham quan hồ Xuân Hương',
    place: 'Trung tâm Đà Lạt',
    start: '08:00',
    durationMinutes: 60,
    travelToNext: _legShort,
    location: LatLng(11.9419, 108.4382),
    category: PlaceCategory.sightseeing,
  ),
  ItineraryActivity(
    id: 'dalat1-a2',
    title: 'Ăn trưa tại Đà Lạt',
    place: 'Bánh căn đường Hoàng Diệu',
    start: '11:00',
    durationMinutes: 45,
    location: LatLng(11.9386, 108.4405),
    category: PlaceCategory.food,
  ),
];

const _daLatDay2 = [
  ItineraryActivity(
    id: 'dalat2-a1',
    title: 'Tham quan thác Datanla',
    place: 'Đèo Prenn',
    start: '08:30',
    durationMinutes: 120,
    travelToNext: _legCity,
    location: LatLng(11.9036, 108.4461),
    category: PlaceCategory.entertainment,
  ),
  ItineraryActivity(
    id: 'dalat2-a2',
    title: 'Ăn trưa tại Đà Lạt',
    place: 'Quán nem nướng bà Hùng',
    start: '12:00',
    durationMinutes: 60,
    location: LatLng(11.9420, 108.4320),
    category: PlaceCategory.food,
  ),
];

const _genericDay1 = [
  ItineraryActivity(
    id: 'gen1-a1',
    title: 'Tham quan điểm nổi bật',
    place: 'Trung tâm thành phố',
    start: '08:00',
    durationMinutes: 90,
    travelToNext: _legCity,
  ),
  ItineraryActivity(
    id: 'gen1-a2',
    title: 'Ăn trưa tại địa phương',
    place: 'Quán ăn gợi ý',
    start: '11:30',
    durationMinutes: 60,
  ),
];

const _genericDay2 = [
  ItineraryActivity(
    id: 'gen2-a1',
    title: 'Tham quan bảo tàng địa phương',
    place: 'Khu trung tâm',
    start: '09:00',
    durationMinutes: 90,
    travelToNext: _legUnknown,
  ),
  ItineraryActivity(
    id: 'gen2-a2',
    title: 'Ăn trưa tại địa phương',
    place: 'Quán ăn gợi ý',
  ),
];
