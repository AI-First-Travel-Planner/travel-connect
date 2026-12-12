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
  });

  final String id;
  final String title;
  final String place;
  final String? start;
  final int? durationMinutes;
  final ItineraryTravel? travelToNext;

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
  ),
  ItineraryActivity(
    id: 'hue1-a2',
    title: 'Ăn trưa tại Huế',
    place: 'Quán bún bò gần Đại Nội',
    start: '12:00',
    durationMinutes: 60,
    travelToNext: _legUnknown,
  ),
  ItineraryActivity(
    id: 'hue1-a3',
    title: 'Tham quan chùa Thiên Mụ',
    place: 'Chùa Thiên Mụ, đường Kim Long',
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
  ),
  ItineraryActivity(
    id: 'hue1b-a2',
    title: 'Ăn trưa tại Huế',
    place: 'Nhà hàng hải sản trên đường Nguyễn Huệ',
    start: '11:30',
    durationMinutes: 45,
    travelToNext: _legCar20,
  ),
  ItineraryActivity(
    id: 'hue1b-a3',
    title: 'Tham quan chùa Thiên Mụ',
    place: 'Chùa Thiên Mụ, đường Kim Long',
    start: '13:30',
    durationMinutes: 60,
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
  ),
  ItineraryActivity(
    id: 'hue2-a2',
    title: 'Ăn trưa tại Huế',
    place: 'Bún bò Huế đường Lê Lợi',
    start: '11:00',
    durationMinutes: 60,
    travelToNext: _legShort,
  ),
  ItineraryActivity(
    id: 'hue2-a3',
    title: 'Tham quan lăng Tự Đức',
    place: 'Lăng Tự Đức, phường Thuỷ Xuân',
    start: '14:00',
    durationMinutes: 90,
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
  ),
  ItineraryActivity(
    id: 'hue2b-a2',
    title: 'Ăn trưa tại Huế',
    place: 'Cơm hến trên đường Nguyễn Du',
    start: '12:00',
    durationMinutes: 45,
    travelToNext: _leg15Car,
  ),
  ItineraryActivity(
    id: 'hue2b-a3',
    title: 'Tham quan lăng Tự Đức',
    place: 'Lăng Tự Đức, phường Thuỷ Xuân',
    start: '14:00',
    durationMinutes: 120,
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
  ),
  ItineraryActivity(
    id: 'hoian1-a2',
    title: 'Ăn trưa tại Hội An',
    place: 'Cao lầu bà Bảy',
    start: '11:00',
    durationMinutes: 60,
    travelToNext: _legCity,
  ),
  ItineraryActivity(
    id: 'hoian1-a3',
    title: 'Tham quan chùa Cầu',
    place: 'Chùa Cầu, phố cổ',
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
  ),
  ItineraryActivity(
    id: 'hoian2-a2',
    title: 'Ăn trưa tại Hội An',
    place: 'Nhà hàng ven sông Hoài',
    start: '11:30',
    durationMinutes: 60,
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
  ),
  ItineraryActivity(
    id: 'danang1-a2',
    title: 'Ăn trưa tại Đà Nẵng',
    place: 'Mì Quảng bà Mua',
    start: '12:30',
    durationMinutes: 60,
    travelToNext: _legUnknown,
  ),
  ItineraryActivity(
    id: 'danang1-a3',
    title: 'Tham quan cầu Rồng',
    place: 'Đường Nguyễn Văn Linh',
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
  ),
  ItineraryActivity(
    id: 'danang2-a2',
    title: 'Ăn trưa tại Đà Nẵng',
    place: 'Bánh xèo bà Dưỡng',
    start: '11:30',
    durationMinutes: 45,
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
  ),
  ItineraryActivity(
    id: 'dalat1-a2',
    title: 'Ăn trưa tại Đà Lạt',
    place: 'Bánh căn đường Hoàng Diệu',
    start: '11:00',
    durationMinutes: 45,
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
  ),
  ItineraryActivity(
    id: 'dalat2-a2',
    title: 'Ăn trưa tại Đà Lạt',
    place: 'Quán nem nướng bà Hùng',
    start: '12:00',
    durationMinutes: 60,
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
