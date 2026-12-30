// Dữ liệu mẫu của TASK-086 (§10): JSON của hai endpoint §5, là "trip_map.json" mà TC cũ nhắc tới.
// 3 ngày, ngày 2 trống, cả hai phiên bản đều là 7.
// Ngày 1: Bán đảo Sơn Trà, Bảo tàng Điêu khắc Chăm, "Quán D" (không có toạ độ, order 3), Cầu Rồng.
//   Đoạn 1→2 có tuyến, chặng taxi 25 phút, 11.800 m, nguồn "Vietmap". Đoạn 2→3 không có tuyến, không có chặng.
//   Đoạn 3→4 không có tuyến, chặng taxi thiếu thời gian.
// Ngày 3: hai nơi, một đoạn có tuyến.

import 'dart:convert';

import 'package:travel_connect/features/map/data/dto/trip_map_dto.dart';
import 'package:travel_connect/features/map/data/trip_map_mapper.dart';
import 'package:travel_connect/features/map/domain/trip_map.dart';

const sampleTripId = '01900000-0000-7000-8000-0000000b0001';

const sonTraId = '01900000-0000-7000-8000-0000000a1001';
const chamId = '01900000-0000-7000-8000-0000000a1002';
const quanDId = '01900000-0000-7000-8000-0000000a1003';
const cauRongId = '01900000-0000-7000-8000-0000000a1004';
const myKheId = '01900000-0000-7000-8000-0000000a3001';
const choHanId = '01900000-0000-7000-8000-0000000a3002';

const legSonTraCham = '01900000-0000-7000-8000-0000000a2001';
const legQuanDCauRong = '01900000-0000-7000-8000-0000000a2003';
const legMyKheChoHan = '01900000-0000-7000-8000-0000000a2301';

/// Địa chỉ mẫu (`Place.address`, TASK-147). Cầu Rồng và Chợ Hàn không có địa chỉ để có ca "Địa chỉ: chưa xác định".
/// Quán D không có toạ độ nhưng có địa chỉ: thẻ vẫn ghi "Không định vị được trên bản đồ".
const sonTraAddress = 'Hoàng Sa, Sơn Trà, Đà Nẵng';
const chamAddress = '02 Đường 2 Tháng 9, Hải Châu, Đà Nẵng';
const quanDAddress = '12 Trần Phú, Hải Châu, Đà Nẵng';
const myKheAddress = 'Võ Nguyên Giáp, Sơn Trà, Đà Nẵng';

/// Chuỗi polyline5 mẫu của contract: ba điểm.
const samplePolyline = '_p~iF~ps|U_ulLnnqC_mqNvxq`@';

Map<String, dynamic> _point(String id, int order, String name, String type, double lat, double lng) => {
  'order': order,
  'activityId': id,
  'placeId': 'p-$id',
  'name': name,
  'type': type,
  'coordinates': {'lat': lat, 'lng': lng},
};

Map<String, dynamic> _segment(String legId, String from, String to, String status, String? polyline) => {
  'legId': legId,
  'fromActivityId': from,
  'toActivityId': to,
  'status': status,
  'encodedPolyline': polyline,
};

Map<String, dynamic> _place(String id, String name, String type, {double? rating, int? count, String? address}) => {
  'id': 'p-$id',
  'type': type,
  'name': name,
  'address': address,
  'rating': rating,
  'ratingCount': count,
};

Map<String, dynamic> _activity(String id, String date, String start, Map<String, dynamic> place) => {
  'id': id,
  'date': date,
  'startTime': start,
  'place': place,
};

/// `GET …/itinerary/map` (route-api.md §2.1), không gửi `date`.
Map<String, dynamic> sampleMapJson() => {
  'tripId': sampleTripId,
  'itineraryVersion': 7,
  'polylineEncoding': 'polyline5',
  'days': [
    {
      'date': '2026-12-25',
      'points': [
        _point(sonTraId, 1, 'Bán đảo Sơn Trà', 'attraction', 16.1180, 108.2780),
        _point(chamId, 2, 'Bảo tàng Điêu khắc Chăm', 'attraction', 16.0610, 108.2230),
        _point(cauRongId, 4, 'Cầu Rồng', 'attraction', 16.0610, 108.2272),
      ],
      'unlocatable': <Map<String, dynamic>>[
        {'order': 3, 'activityId': quanDId, 'placeId': 'p-$quanDId', 'name': 'Quán D', 'type': 'dining'},
      ],
      'segments': [
        _segment(legSonTraCham, sonTraId, chamId, 'available', samplePolyline),
        _segment(legQuanDCauRong, quanDId, cauRongId, 'unavailable', null),
      ],
    },
    {'date': '2026-12-26', 'points': <Object>[], 'unlocatable': <Object>[], 'segments': <Object>[]},
    {
      'date': '2026-12-27',
      'points': [
        _point(myKheId, 1, 'Biển Mỹ Khê', 'attraction', 16.0480, 108.2470),
        _point(choHanId, 2, 'Chợ Hàn', 'dining', 16.0687, 108.2246),
      ],
      'unlocatable': <Object>[],
      'segments': [
        _segment(legMyKheChoHan, myKheId, choHanId, 'available', samplePolyline),
      ],
    },
  ],
};

/// `GET …/itinerary` (itinerary-api.md v0.11 §2.7), chỉ phần `MapItineraryDto` đọc.
Map<String, dynamic> sampleItineraryJson() => {
  'tripId': sampleTripId,
  'version': 7,
  'days': [
    {
      'date': '2026-12-25',
      'dayIndex': 1,
      'activities': [
        _activity(sonTraId, '2026-12-25', '08:30', _place(sonTraId, 'Bán đảo Sơn Trà', 'attraction', rating: 4.6, count: 1280, address: sonTraAddress)),
        _activity(chamId, '2026-12-25', '11:00', _place(chamId, 'Bảo tàng Điêu khắc Chăm', 'attraction', rating: 4.4, count: 310, address: chamAddress)),
        _activity(quanDId, '2026-12-25', '12:30', _place(quanDId, 'Quán D', 'dining', address: quanDAddress)),
        _activity(cauRongId, '2026-12-25', '15:00', _place(cauRongId, 'Cầu Rồng', 'attraction', rating: 4.7, count: 5400)),
      ],
      'legs': [
        {
          'id': legSonTraCham,
          'fromActivityId': sonTraId,
          'toActivityId': chamId,
          'transportMode': 'taxi_ride_hailing',
          'duration': {'minutes': 25, 'status': 'known'},
          'distance': {'meters': 11800, 'status': 'known'},
          'source': {'name': 'Vietmap', 'isEstimate': true, 'updatedAt': null},
        },
        {
          'id': legQuanDCauRong,
          'fromActivityId': quanDId,
          'toActivityId': cauRongId,
          'transportMode': 'taxi_ride_hailing',
          'duration': {'minutes': null, 'status': 'unknown'},
          'distance': {'meters': 3200, 'status': 'known'},
          'source': {'name': 'Vietmap', 'isEstimate': true, 'updatedAt': null},
        },
      ],
    },
    {'date': '2026-12-26', 'dayIndex': 2, 'activities': <Object>[], 'legs': <Object>[]},
    {
      'date': '2026-12-27',
      'dayIndex': 3,
      'activities': [
        _activity(myKheId, '2026-12-27', '08:00', _place(myKheId, 'Biển Mỹ Khê', 'attraction', rating: 4.8, count: 920, address: myKheAddress)),
        _activity(choHanId, '2026-12-27', '10:30', _place(choHanId, 'Chợ Hàn', 'dining')),
      ],
      'legs': [
        {
          'id': legMyKheChoHan,
          'fromActivityId': myKheId,
          'toActivityId': choHanId,
          'transportMode': 'motorbike',
          'duration': {'minutes': 15, 'status': 'known'},
          'distance': {'meters': 5200, 'status': 'known'},
          'source': {'name': 'Vietmap', 'isEstimate': false, 'updatedAt': null},
        },
      ],
    },
  ],
};

/// Mẫu đã qua mapper, cho test màn và bản giả.
TripMap sampleTripMap({bool versionDrift = false}) {
  final itinerary = sampleItineraryJson();
  if (versionDrift) itinerary['version'] = 8;
  return tripMapFromDtos(ItineraryMapDto.fromJson(sampleMapJson()), MapItineraryDto.fromJson(itinerary));
}

/// Mẫu sau khi sửa JSON của hai endpoint bằng [edit] (TASK-087): đổi chặng, nguồn, toạ độ cho từng ca.
TripMap editedTripMap(void Function(Map<String, dynamic> map, Map<String, dynamic> itinerary) edit) {
  // Qua chuỗi JSON để mọi map, list nhận được giá trị bất kỳ, như dữ liệu máy chủ.
  final map = jsonDecode(jsonEncode(sampleMapJson())) as Map<String, dynamic>;
  final itinerary = jsonDecode(jsonEncode(sampleItineraryJson())) as Map<String, dynamic>;
  edit(map, itinerary);
  return tripMapFromDtos(ItineraryMapDto.fromJson(map), MapItineraryDto.fromJson(itinerary));
}

/// Các chặng của ngày thứ [index] (từ 0) trong JSON lịch trình, sửa tại chỗ được.
List<Map<String, dynamic>> legsOf(Map<String, dynamic> itinerary, int index) =>
    (((itinerary['days'] as List<dynamic>)[index] as Map<String, dynamic>)['legs'] as List<dynamic>).cast<Map<String, dynamic>>();

/// Một ngày trong JSON bản đồ.
Map<String, dynamic> mapDayOf(Map<String, dynamic> map, int index) =>
    (map['days'] as List<dynamic>)[index] as Map<String, dynamic>;

/// Bỏ toạ độ mọi nơi của ngày thứ [index]: chuyển hết sang `unlocatable`.
void dropCoordinates(Map<String, dynamic> map, int index) {
  final day = mapDayOf(map, index);
  final points = (day['points'] as List<dynamic>).cast<Map<String, dynamic>>();
  day['unlocatable'] = <Map<String, dynamic>>[
    ...(day['unlocatable'] as List<dynamic>).cast<Map<String, dynamic>>(),
    for (final p in points)
      {'order': p['order'], 'activityId': p['activityId'], 'placeId': p['placeId'], 'name': p['name'], 'type': p['type']},
  ];
  day['points'] = <Map<String, dynamic>>[];
}
