import '../../../../core/l10n/strings.dart';
import '../../../../core/utils/format.dart';
import '../../data/itinerary_mock_data.dart';

class Rd19Tour {
  const Rd19Tour({
    required this.name,
    required this.photo,
    required this.price,
    required this.rating,
    required this.reviews,
    required this.pics,
    required this.highlights,
    required this.description,
    required this.included,
    required this.excluded,
    this.lengthMinutes,
    this.hasProviderPage = false,
  });

  final String name;
  final String photo;
  final int price;
  final double rating;
  final String reviews;
  final List<String> pics;
  final List<String> highlights;
  final String description;
  final String included;
  final String excluded;
  final int? lengthMinutes;
  final bool hasProviderPage;

  String get lengthText => lengthMinutes == null
      ? L10n.rd19UnknownDuration
      : long(lengthMinutes!);
}

abstract final class Rd19Data {
  static const _info = <String, ({
    int? len,
    bool web,
    List<String> pics,
    List<String> hi,
    String txt,
    String has,
    String not,
  })>{
    'Bán đảo Sơn Trà nửa ngày': (
      len: 240,
      web: true,
      pics: ['sontra', 'mykhe', 'danang'],
      hi: [
        'Lên đỉnh Bàn Cờ nhìn toàn cảnh thành phố và vịnh',
        'Ghé chùa Linh Ứng và tượng Phật Bà cao 67 m',
        'Đi đường ven biển, dừng chụp ảnh ở ba điểm',
      ],
      txt: 'Xe đón buổi sáng, chạy vòng quanh bán đảo rồi về lại trung tâm trước giờ trưa. Nhịp đi nhẹ, hợp với người lớn tuổi và trẻ nhỏ.',
      has: 'Xe đưa đón, hướng dẫn viên, nước uống',
      not: 'Bữa trưa',
    ),
    'Phố cổ lúc lên đèn': (
      len: null,
      web: true,
      pics: ['hoianst', 'hoian'],
      hi: [
        'Đi bộ qua các con phố treo đèn lồng',
        'Ngồi thuyền và thả hoa đăng trên sông Hoài',
        'Nếm thử ba món ăn vặt của Hội An',
      ],
      txt: 'Buổi dạo phố bắt đầu lúc chập tối, khi đèn lồng vừa lên. Nhóm nhỏ, đi chậm, có nhiều chỗ dừng để chụp ảnh.',
      has: 'Hướng dẫn viên, vé thuyền, hoa đăng',
      not: 'Vé tham quan phố cổ',
    ),
    'Đà Nẵng trong một ngày': (
      len: 480,
      web: true,
      pics: ['danang', 'mykhe', 'cham'],
      hi: [
        'Ngắm Cầu Rồng và dạo bờ sông Hàn',
        'Tắm biển Mỹ Khê',
        'Xem tượng đá ở Bảo tàng Chăm',
      ],
      txt: 'Một ngày đi qua các nơi quen thuộc nhất của Đà Nẵng, xe đón và trả tại chỗ ở.',
      has: 'Xe đưa đón, hướng dẫn viên, vé bảo tàng',
      not: 'Bữa trưa, đồ tắm',
    ),
    'Hải đăng lúc mặt trời mọc': (
      len: 150,
      web: true,
      pics: ['haidang', 'nhinhaidang'],
      hi: [
        'Đón mặt trời lên từ đỉnh Núi Nhỏ',
        'Nghe chuyện ngọn hải đăng hơn trăm năm tuổi',
        'Nhìn trọn Bãi Trước và Bãi Sau',
      ],
      txt: 'Đi từ sáng sớm, leo dốc nhẹ khoảng 30 phút. Nên mang giày đế bám và áo khoác mỏng.',
      has: 'Hướng dẫn viên, cà phê sáng',
      not: 'Xe tới điểm hẹn',
    ),
    'Chèo thuyền quanh Hòn Bà': (
      len: 180,
      web: false,
      pics: ['honba', 'baisau'],
      hi: [
        'Chèo thuyền quanh đảo nhỏ ngoài Bãi Sau',
        'Ghé miếu Hòn Bà khi nước rút',
        'Có người kèm, không cần biết chèo trước',
      ],
      txt: 'Giờ đi phụ thuộc con nước nên có thể đổi theo ngày. Hợp với người thích vận động ngoài trời.',
      has: 'Thuyền, áo phao, người kèm',
      not: 'Đồ ăn, khăn tắm',
    ),
  };

  static List<Rd19Tour> tours(String city) => [
        for (final card in ItineraryMockData.tourCards(city))
          _build(card),
      ];

  static Rd19Tour? tour(String name) {
    for (final city in ItineraryMockData.tours.keys) {
      for (final card in ItineraryMockData.tours[city]!) {
        if (card.name == name) return _build(card);
      }
    }
    return null;
  }

  static String cityOf(String name) {
    for (final entry in ItineraryMockData.tours.entries) {
      if (entry.value.any((c) => c.name == name)) return entry.key;
    }
    return '';
  }

  static Rd19Tour _build(TourCard card) {
    final info = _info[card.name];
    return Rd19Tour(
      name: card.name,
      photo: card.photo,
      price: card.price,
      rating: card.rating,
      reviews: card.reviews,
      pics: info?.pics ?? [card.photo],
      highlights: info?.hi ?? const [],
      description: info?.txt ?? '',
      included: info?.has ?? '',
      excluded: info?.not ?? '',
      lengthMinutes: info?.len,
      hasProviderPage: info?.web ?? ItineraryMockData.hasProviderPage(card.name),
    );
  }
}
