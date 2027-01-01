import '../../../core/map/map_types.dart';
import '../../../core/shared/community/domain/community_models.dart';
import '../domain/explore_layers.dart';

const _weeksAhead = 8;

/// Dữ liệu mẫu của lớp Sự kiện cho bản dev, staging (Sang chốt 29/12/2026). Chép từ prototype (`man-04.js`,
/// `man-25.js`, `man-63.js`), cùng mã với kết quả mẫu của màn Tìm. Ngày sinh theo hôm nay để dữ liệu không hết hạn
/// (TASK-164 §6.5).
class SampleExploreLayers implements ExploreSampleLayers {
  const SampleExploreLayers(this._now);

  /// Giờ Việt Nam lúc này.
  final DateTime Function() _now;

  @override
  List<ExploreEvent> events(String city) {
    final today = dayOf(_now());
    DateTime ahead(int days) => today.add(Duration(days: days));
    final weekends = [
      for (var i = 0; i < _weeksAhead * 7; i++)
        if (ahead(i).weekday >= DateTime.saturday) ahead(i),
    ];
    return switch (city) {
      'Đà Nẵng' => [
        ExploreEvent(
          id: 'event-0',
          name: 'Cầu Rồng phun lửa',
          kind: 'Biểu diễn',
          venue: 'Cầu Rồng',
          position: const MapLatLng(16.0612, 108.2272),
          photo: const CommunityPhoto.asset('danang'),
          days: weekends,
          startMinutes: 21 * 60,
          endMinutes: 21 * 60 + 15,
          priceVnd: 0,
        ),
      ],
      'Hội An' => [
        ExploreEvent(
          id: 'event-1',
          name: 'Đêm phố cổ thả đèn hoa đăng',
          kind: 'Lễ hội',
          venue: 'Phố cổ',
          position: const MapLatLng(15.8777, 108.3301),
          photo: const CommunityPhoto.asset('hoianst'),
          days: [ahead(9), ahead(39)],
          startMinutes: 18 * 60,
          endMinutes: 21 * 60 + 30,
        ),
        ExploreEvent(
          id: 'event-5',
          name: 'Không gian đèn lồng sông Hoài',
          kind: 'Triển lãm',
          venue: 'Chùa Cầu',
          position: const MapLatLng(15.8771, 108.326),
          photo: const CommunityPhoto.asset('hoian'),
          run: (from: ahead(-6), to: ahead(69)),
          isAllDay: true,
          priceVnd: 0,
        ),
      ],
      'Vũng Tàu' => [
        ExploreEvent(
          id: 'event-2',
          name: 'Ngắm bình minh trên Hải đăng',
          kind: 'Ngắm cảnh',
          venue: 'Hải đăng',
          position: const MapLatLng(10.3343, 107.0776),
          photo: const CommunityPhoto.asset('haidang'),
          days: weekends,
          startMinutes: 5 * 60 + 30,
          endMinutes: 6 * 60 + 30,
        ),
        const ExploreEvent(
          id: 'event-3',
          name: 'Tuần lễ ẩm thực biển',
          kind: 'Ẩm thực',
          venue: 'Bãi Sau',
          position: MapLatLng(10.3392, 107.0934),
          photo: CommunityPhoto.asset('banhkhot'),
        ),
      ],
      'Huế' => const [
        ExploreEvent(
          id: 'event-4',
          name: 'Đêm nhạc bên sông Hương',
          kind: 'Âm nhạc',
          venue: 'Đại Nội',
          position: MapLatLng(16.4698, 107.5774),
          photo: CommunityPhoto.asset('hue'),
        ),
      ],
      _ => const [],
    };
  }
}
