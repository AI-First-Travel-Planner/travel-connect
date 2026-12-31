// TASK-108 · TC-T108-1 đến 7: đọc người đăng, chuyến chia sẻ theo schema staging rồi đổi sang model của app.

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/shared/community/data/community_mapper.dart';
import 'package:travel_connect/core/shared/community/data/dto/community_dto.dart';
import 'package:travel_connect/core/shared/community/domain/community_models.dart';

Map<String, dynamic> _trip({
  Map<String, dynamic>? author,
  Object? costEstimate,
  List<Object?>? stopCountsByType,
  List<Object?>? destinations,
  String? publishedAt = '2026-12-18T01:00:00Z',
  Object? itinerary,
}) =>
    {
      'id': 't1',
      'author': author ?? {'accountId': 'a1', 'displayName': 'Minh Anh', 'username': 'minhanh', 'isFollowing': true},
      'isMine': false,
      'caption': 'Ba ngày ở miền Trung',
      'level': 'public',
      'destinations': destinations ?? [{'id': 'd1', 'name': 'Đà Nẵng'}],
      'dayCount': 3,
      'activityCount': 9,
      'travelerCount': 2,
      'startDate': '2026-12-09',
      'endDate': '2026-12-11',
      'costEstimate': costEstimate,
      'stopCountsByType': stopCountsByType ?? [],
      'likeCount': 4,
      'commentCount': 2,
      'saveCount': 7,
      'isLiked': true,
      'isSaved': false,
      'copiedTripId': null,
      'publishedAt': publishedAt,
      'updatedAt': '2026-12-20T03:00:00Z',
      'itinerary': ?itinerary,
    };

SharedTripSummary _summary(Map<String, dynamic> json) => toSummary(SharedTripSummaryDto.fromJson(json));

void main() {
  test('TC-T108-1, AC-T108-1: displayName null thì là "Người dùng", giữ username', () {
    final author = toAuthor(ProfileSummaryDto.fromJson({'accountId': 'a1', 'displayName': null, 'username': 'minh', 'isFollowing': false}));

    expect(author.accountId, 'a1');
    expect(author.displayName, 'Người dùng');
    expect(author.username, 'minh');
    expect(author.avatar, isNull);
  });

  test('TC-T108-2: displayName chỉ có khoảng trắng cũng là "Người dùng"', () {
    final author = toAuthor(ProfileSummaryDto.fromJson({'accountId': 'a1', 'displayName': '  ', 'isFollowing': false}));

    expect(author.displayName, 'Người dùng');
  });

  test('TC-T108-3, AC-T108-2: publishedAt null thì lấy updatedAt', () {
    expect(_summary(_trip(publishedAt: null)).publishedAt, DateTime.utc(2026, 12, 20, 3));
    expect(_summary(_trip()).publishedAt, DateTime.utc(2026, 12, 18, 1));
  });

  test('TC-T108-4, AC-T108-3: costEstimate null thì tổng null, không phải 0', () {
    final trip = _summary(_trip(costEstimate: null));

    expect(trip.totalCostVnd, isNull);
    expect(trip.isCostIncomplete, isFalse);
  });

  test('§6.2: có costEstimate mà tổng null thì tổng null, cờ thiếu theo máy chủ', () {
    final trip = _summary(_trip(costEstimate: {'totalVnd': null, 'isIncomplete': true}));

    expect(trip.totalCostVnd, isNull);
    expect(trip.isCostIncomplete, isTrue);
  });

  test('tên có khoảng trắng hai đầu thì hiện bản đã cắt', () {
    expect(toAuthor(ProfileSummaryDto.fromJson({'accountId': 'a1', 'displayName': ' Minh '})).displayName, 'Minh');
  });

  test('TC-T108-5: đọc tổng và cờ thiếu, bỏ qua các field con khác', () {
    final trip = _summary(_trip(costEstimate: {
      'totalVnd': 4500000,
      'isIncomplete': true,
      'categories': [{'category': 'food', 'totalVnd': 1000000}],
    }));

    expect(trip.totalCostVnd, 4500000);
    expect(trip.isCostIncomplete, isTrue);
  });

  test('TC-T108-6, AC-T108-4: loại điểm dừng lạ gộp vào other, giữ thứ tự gặp lần đầu', () {
    final trip = _summary(_trip(stopCountsByType: [
      {'type': 'dining', 'count': 3},
      {'type': 'beach', 'count': 2},
      {'type': 'museum', 'count': 1},
    ]));

    expect([for (final s in trip.stopCounts) (s.type, s.count)], [(StopType.dining, 3), (StopType.other, 3)]);
  });

  test('toStopType: ba loại của contract giữ tên, còn lại là other', () {
    expect(toStopType('dining'), StopType.dining);
    expect(toStopType('lodging'), StopType.lodging);
    expect(toStopType('attraction'), StopType.attraction);
    expect(toStopType('beach'), StopType.other);
  });

  test('TC-T108-7: tên điểm đến đúng thứ tự máy chủ', () {
    final trip = _summary(_trip(destinations: [
      {'id': 'd2', 'name': 'Huế'},
      {'id': 'd1', 'name': 'Đà Nẵng'},
    ]));

    expect(trip.destinationNames, ['Huế', 'Đà Nẵng']);
    expect(trip.destinationIds, ['d2', 'd1'], reason: 'BUG-052: mã nơi để lấy ảnh điểm đến');
  });

  test('đổi đủ các field còn lại; ảnh, lượt dùng, lượt xem để trống', () {
    final trip = _summary(_trip());

    expect(trip.id, 't1');
    expect(trip.author.displayName, 'Minh Anh');
    expect(trip.author.isFollowing, isTrue);
    expect(trip.caption, 'Ba ngày ở miền Trung');
    expect((trip.dayCount, trip.activityCount, trip.travelerCount), (3, 9, 2));
    expect((trip.startDate, trip.endDate), ('2026-12-09', '2026-12-11'));
    expect((trip.likeCount, trip.commentCount, trip.isLiked, trip.isSaved), (4, 2, true, false));
    expect(trip.copiedTripId, isNull);
    expect(trip.photos, isEmpty);
    expect((trip.useCount, trip.viewCount, trip.sourceLanguage), (null, null, null));
  });

  test('toFeedPost trả SharedTripPost của cùng chuyến', () {
    final post = toFeedPost(SharedTripSummaryDto.fromJson(_trip()));

    expect(post, isA<SharedTripPost>());
    expect((post as SharedTripPost).trip.id, 't1');
  });

  test('SharedTripDto đọc JSON phẳng: tóm tắt và lịch, bỏ qua id hoạt động, quán ăn', () {
    final dto = SharedTripDto.fromJson(_trip(itinerary: {
      'days': [
        {
          'date': '2026-12-09',
          'activities': [
            {'id': 'x1', 'place': {'id': 'p1'}, 'startTime': '08:00', 'endTime': '09:30'},
            {'place': {'id': 'p2'}, 'startTime': '10:00', 'endTime': null},
          ],
          'meals': [{'kind': 'lunch'}],
          'diningPlaceIds': ['p9'],
        },
        {'date': null, 'activities': []},
      ],
    }));

    expect(dto.summary.id, 't1');
    final days = dto.itinerary!.days;
    expect(days.length, 2);
    expect(days[0].date, '2026-12-09');
    expect([for (final a in days[0].activities) (a.place.id, a.startTime, a.endTime)], [('p1', '08:00', '09:30'), ('p2', '10:00', null)]);
    expect(days[1].date, isNull);
    expect(SharedTripDto.fromJson(_trip()).itinerary, isNull);
  });

  test('TC-T170-1, AC-T170-1: ảnh tác giả lấy thumbUrl, vắng thì url; không có hoặc hỏng thì chưa có ảnh', () {
    CommunityPhoto? photo(Map<String, dynamic> extra) =>
        toAuthor(ProfileSummaryDto.fromJson({'accountId': 'a1', 'displayName': 'Minh', ...extra})).avatar;
    const url = 'https://i.test/a';
    const thumb = 'https://i.test/t';

    expect(photo({'avatar': {'mediaId': 'm', 'url': url, 'thumbUrl': thumb, 'width': 9, 'height': 9}})!.url, thumb);
    expect(photo({'avatar': {'mediaId': 'm', 'url': url, 'thumbUrl': null}})!.url, url);
    expect(photo({'avatar': null}), isNull);
    expect(photo({}), isNull);
    expect(photo({'avatar': {'mediaId': 'm'}}), isNull);
  });
}
