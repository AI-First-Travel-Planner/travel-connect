/// Dữ liệu mẫu của bốn màn cộng đồng, chép từ prototype (`man-60.js`, `man-09.js`, `man-08.js`, `man-10.js`).
/// Người, bài và chuyến ở đây không có thật. Xoá cả tệp này khi nối backend.
library;

import '../domain/community_models.dart';

const mockMeId = 'me';

class MockPerson {
  const MockPerson(this.id, this.name, this.username, this.followers, this.bio, {this.followsMe = false});

  final String id;
  final String name;
  final String username;
  final int followers;
  final String? bio;
  final bool followsMe;
}

const mockPeople = [
  MockPerson(mockMeId, 'Bạn', 'ban', 0, null),
  MockPerson('u-minh-anh', 'Minh Anh', 'minhanh', 128, 'Ăn là chính, đi là phụ. Đà Nẵng và quanh đó.', followsMe: true),
  MockPerson('u-quoc-huy', 'Quốc Huy', 'quochuy', 64, 'Đi biển quanh năm, thích chỗ vắng.'),
  MockPerson('u-thu-ha', 'Thu Hà', 'thuha', 212, 'Hay đi cùng cả nhà, có hai bạn nhỏ.'),
  MockPerson('u-nam-phong', 'Nam Phong', 'namphong', 37, null, followsMe: true),
  // Chưa có bài công khai (RD-08e).
  MockPerson('u-lan-chi', 'Lan Chi', 'lanchi', 5, null),
];

typedef MockCheckin = ({
  String id,
  String who,
  DateTime at,
  String place,
  String city,
  double rating,
  int ratingCount,
  double km,
  String address,
  String? text,
  List<int> marks,
  List<String> photos,
  int likes,
  bool verified,
});

final List<MockCheckin> mockCheckins = [
  (id: 'p1', who: 'u-quoc-huy', at: DateTime(2026, 12, 12, 15), place: 'Sơn Trà Marina', city: 'Đà Nẵng', rating: 4.0, ratingCount: 3732, km: 12, address: 'Hồ Xanh, Sơn Trà, Đà Nẵng', text: 'Quán nhìn thẳng ra vịnh, đứng vào là có ảnh đẹp nhưng đồ uống ở mức bình thường. Tổng thể vẫn nên ghé khi đến Đà Nẵng.', marks: [3, 3, 5, 3], photos: ['sontra'], likes: 7, verified: false),
  (id: 'p2', who: 'u-minh-anh', at: DateTime(2026, 12, 10, 11), place: 'Mì Quảng Bà Mua', city: 'Đà Nẵng', rating: 4.3, ratingCount: 5118, km: 2, address: 'Trần Bình Trọng, Hải Châu, Đà Nẵng', text: 'Tô đầy thịt, rau tươi. Đi trước 11 giờ để khỏi chờ bàn.', marks: [5, 4, 3, 4], photos: ['miquang'], likes: 19, verified: true),
  (id: 'p3', who: 'u-nam-phong', at: DateTime(2026, 12, 13, 7, 40), place: 'Bánh khọt Gốc Vú Sữa', city: 'Vũng Tàu', rating: 4.2, ratingCount: 8640, km: 594, address: 'Nguyễn Trường Tộ, Vũng Tàu', text: null, marks: [5, 4, 3, 3], photos: ['banhkhot'], likes: 23, verified: true),
  (id: 'p4', who: 'u-thu-ha', at: DateTime(2026, 12, 11, 18, 12), place: 'Café Phố Hội', city: 'Hội An', rating: 5.0, ratingCount: 6, km: 23, address: 'Trần Phú, Hội An, Đà Nẵng', text: null, marks: [5, 4, 5, 4], photos: ['hoianst'], likes: 5, verified: false),
  (id: 'p5', who: 'u-minh-anh', at: DateTime(2026, 12, 9, 20), place: 'Cà phê Sân Thượng', city: 'Đà Nẵng', rating: 4.5, ratingCount: 904, km: 1, address: 'Bạch Đằng, Hải Châu, Đà Nẵng', text: 'Ngồi tầng trên cùng thấy trọn cầu Rồng. Tối cuối tuần rất đông.', marks: [4, 4, 5, 4], photos: ['danang', 'sontra'], likes: 14, verified: true),
  (id: 'p6', who: 'u-quoc-huy', at: DateTime(2026, 12, 10, 6), place: 'Bãi biển Mỹ Khê', city: 'Đà Nẵng', rating: 4.7, ratingCount: 4699, km: 3, address: 'Võ Nguyên Giáp, Sơn Trà, Đà Nẵng', text: 'Sáng sớm nước êm, có chỗ gửi xe ngay lối xuống.', marks: [4, 5, 5, 4], photos: ['mykhe'], likes: 31, verified: true),
  (id: 'p7', who: 'u-nam-phong', at: DateTime(2026, 12, 12, 9), place: 'Ngọ Môn', city: 'Huế', rating: 4.6, ratingCount: 12480, km: 98, address: 'Phú Hậu, Huế', text: null, marks: [4, 4, 5, 4], photos: ['hue'], likes: 12, verified: false),
  (id: 'p8', who: 'u-thu-ha', at: DateTime(2026, 12, 8, 14), place: 'Khu nghỉ Hàng Dừa', city: 'Đà Nẵng', rating: 4.8, ratingCount: 1276, km: 6, address: 'Trường Sa, Ngũ Hành Sơn, Đà Nẵng', text: 'Hồ bơi sát bãi biển, phòng sạch. Nên đặt phòng tầng cao.', marks: [4, 3, 5, 5], photos: ['palms'], likes: 9, verified: false),
];

/// Mỗi ngày một chuỗi `giờ tên/loại`, giữ dạng của prototype cho gọn; loại là chỉ số trong [StopType].
typedef MockTrip = ({
  String id,
  String who,
  DateTime at,
  List<String> places,
  int people,
  String? start,
  int? cost,
  bool costIncomplete,
  List<String> photos,
  int likes,
  int uses,
  int views,
  String? text,
  String? vi,
  String? lang,
  String lodging,
  List<String> days,
});

final List<MockTrip> mockTrips = [
  (id: 't1', who: 'u-minh-anh', at: DateTime(2026, 12, 12, 21), places: ['Đà Nẵng', 'Hội An'], people: 2, start: '2026-12-09', cost: 3200000, costIncomplete: false, photos: ['mykhe', 'miquang', 'hoian', 'danang'], likes: 11, uses: 3, views: 189, text: 'A 3 days 2 nights trip explore Da Nang & Hoi An for 2 people by motobike', vi: 'Chuyến 3 ngày 2 đêm khám phá Đà Nẵng và Hội An cho 2 người, đi bằng xe máy', lang: 'tiếng Anh', lodging: 'Khu nghỉ Hàng Dừa', days: [
    '07:30 Mì Quảng Cô Bảy/0, 09:00 Bảo tàng Chăm/3, 11:30 Bún chả cá Ông Tư/0, 14:00 Bán đảo Sơn Trà/6, 16:30 Biển Mỹ Khê/2, 18:30 Bánh xèo Dì Lan/0, 20:30 Cầu Rồng/3',
    '07:30 Bánh mì Cô Tư/0, 09:00 Ngũ Hành Sơn/6, 11:00 Làng rau Trà Quế/3, 12:30 Cơm gà Bà Lành/0, 14:30 Chùa Cầu/3, 16:00 Phố cổ/3, 19:00 Cao lầu Cô Sáu/0',
    '06:00 Biển An Bàng/2, 08:00 Cà phê Góc Phố/0, 09:30 Làng gốm Thanh Hà/3, 11:30 Mì Quảng Chú Năm/0, 14:00 Chợ Hàn/4, 15:30 Cà phê Sân Thượng/0, 17:00 Chùa Linh Ứng/5',
  ]),
  (id: 't2', who: 'u-thu-ha', at: DateTime(2026, 7, 2, 10), places: ['Hội An', 'Đà Nẵng'], people: 2, start: null, cost: null, costIncomplete: false, photos: ['hoian', 'hoianst', 'cham', 'sontra'], likes: 8, uses: 12, views: 640, text: null, vi: null, lang: null, lodging: 'Nhà vườn Trà Quế', days: [
    '09:00 Chùa Cầu/3, 10:30 Phố cổ/3, 12:00 Cao lầu Cô Sáu/0, 14:30 Chợ Hội An/4, 16:00 Cà phê Góc Phố/0, 19:00 Phố đèn lồng/7',
    '06:00 Làng rau Trà Quế/3, 08:30 Lớp nấu ăn Trà Quế/7, 12:00 Cơm gà Bà Lành/0, 15:00 Biển An Bàng/2, 18:00 Mì Quảng Chú Năm/0, 20:00 Chè bắp Cẩm Nam/0',
    '08:00 Mì Quảng Cô Bảy/0, 09:30 Bảo tàng Chăm/3, 12:00 Bánh xèo Dì Lan/0, 14:30 Biển Mỹ Khê/2, 18:00 Bún chả cá Ông Tư/0, 21:00 Cầu Rồng/3',
    '07:00 Bán đảo Sơn Trà/6, 09:00 Chùa Linh Ứng/5, 11:30 Hải sản Cô Năm/0, 14:00 Ngũ Hành Sơn/6, 16:00 Chợ Hàn/4, 17:30 Cà phê Sân Thượng/0',
  ]),
  (id: 's1', who: 'u-quoc-huy', at: DateTime(2026, 8, 20, 10), places: ['Nha Trang'], people: 4, start: '2026-08-14', cost: null, costIncomplete: false, photos: ['nhatrang', 'palms'], likes: 27, uses: 8, views: 412, text: 'Một ngày ngoài đảo, còn lại thong thả trong phố. Đi tàu sớm thì nước êm.', vi: null, lang: null, lodging: 'Khách sạn Trần Phú', days: [
    '09:00 Bãi biển Trần Phú/2, 12:00 Bún cá Cô Ba/0, 15:00 Tháp Bà Ponagar/5, 18:30 Hải sản Chú Sáu/0',
    '08:00 Hòn Mun/6, 12:30 Cơm trưa trên đảo/0, 15:30 Hòn Tằm/2, 19:00 Chợ đêm Nha Trang/4',
    '08:30 Viện Hải dương học/3, 11:30 Nem nướng Dì Hoa/0, 15:00 Tắm bùn khoáng/7, 18:30 Quảng trường 2 Tháng 4/3',
    '07:00 Hòn Chồng/6, 09:00 Cà phê Sóng/0, 10:30 Chợ Đầm/4, 12:00 Bún sứa Cô Tám/0',
  ]),
  (id: 's5', who: 'u-thu-ha', at: DateTime(2026, 11, 2, 10), places: ['Vũng Tàu'], people: 4, start: '2026-10-31', cost: 2850000, costIncomplete: true, photos: ['vungtau', 'baisau', 'banhkhot', 'haidang'], likes: 9, uses: 4, views: 118, text: 'Nhớ lên hải đăng sớm, đứng trên đó thấy trọn hai bãi.', vi: null, lang: null, lodging: 'Nhà nghỉ Bãi Sau', days: [
    '09:00 Bãi Sau/2, 12:00 Bánh khọt Dì Tư/0, 14:30 Bạch Dinh/3, 16:30 Mũi Nghinh Phong/6, 18:30 Lẩu cá đuối Hai Lúa/0',
    '05:30 Hải đăng/3, 08:00 Tượng Chúa Kitô/5, 10:00 Hòn Bà/6, 12:00 Bún riêu Cô Út/0, 14:00 Chợ Xóm Lưới/4',
  ]),
  // Bài của mình, như người khác thấy (RD-10k).
  (id: 'mine', who: mockMeId, at: DateTime(2026, 12, 7, 9), places: ['Huế'], people: 2, start: null, cost: null, costIncomplete: false, photos: ['hue'], likes: 2, uses: 0, views: 14, text: 'Hai ngày đi bộ quanh Đại Nội.', vi: null, lang: null, lodging: 'Khách sạn Sông Hương', days: [
    '08:00 Ngọ Môn/3, 11:30 Bún bò Mệ Kéo/0, 15:00 Chùa Thiên Mụ/5',
    '',
  ]),
];

const mockPlacePhotos = {
  'Biển Mỹ Khê': 'mykhe', 'Bãi Sau': 'baisau', 'Hải đăng': 'haidang', 'Bảo tàng Chăm': 'cham', 'Bán đảo Sơn Trà': 'sontra',
  'Cầu Rồng': 'danang', 'Phố cổ': 'hoianst', 'Chùa Cầu': 'hoian', 'Mì Quảng Cô Bảy': 'miquang', 'Mì Quảng Chú Năm': 'miquang',
  'Bánh khọt Dì Tư': 'banhkhot', 'Tượng Chúa Kitô': 'tuongchua', 'Hòn Bà': 'honba', 'Ngọ Môn': 'hue', 'Bãi biển Trần Phú': 'nhatrang',
};

/// Người, ngày trong tháng 12, lời, lượt thích, trả lời câu thứ mấy.
typedef MockSay = (String, int, String, int, int?);

const Map<String, List<MockSay>> mockComments = {
  'p1': [('u-thu-ha', 12, 'Chiều tầm năm giờ ngồi đây đẹp nhất.', 3, null)],
  'p2': [
    ('u-quoc-huy', 10, 'Quán có chỗ để ô tô không bạn?', 1, null),
    ('u-minh-anh', 10, 'Có, nhưng chỉ ba bốn xe. Đi xe máy tiện hơn.', 2, 0),
    ('u-nam-phong', 11, 'Gọi thêm bánh tráng nướng nhé, ngon lắm.', 5, null),
    ('u-thu-ha', 11, 'Mình đi lúc 10 giờ vẫn phải chờ một chút.', 0, null),
  ],
  'p3': [('u-minh-anh', 13, 'Nhìn thèm quá!', 2, null), ('u-quoc-huy', 13, 'Một phần có mấy cái vậy bạn?', 0, null)],
  'p5': [
    ('u-thu-ha', 9, 'Cầu Rồng phun lửa thứ bảy, chủ nhật đúng không?', 1, null),
    ('u-minh-anh', 9, 'Đúng rồi, khoảng chín giờ tối.', 4, 0),
    ('u-quoc-huy', 10, 'Lên sớm mới có bàn ngoài trời.', 1, null),
  ],
  'p6': [
    ('u-nam-phong', 10, 'Gửi xe bao nhiêu vậy bạn?', 0, null),
    ('u-quoc-huy', 10, '5.000 đ một xe máy.', 3, 0),
    ('u-thu-ha', 11, 'Sáng sớm còn mua được hải sản tươi nữa.', 6, null),
    ('u-minh-anh', 11, 'Mùa này sóng có lớn không?', 0, null),
    ('u-quoc-huy', 11, 'Buổi chiều hơi lớn, có trẻ nhỏ thì tắm buổi sáng.', 2, 3),
  ],
  'p8': [('u-minh-anh', 8, 'Phòng có nhìn ra biển không bạn?', 1, null)],
  't2': [('u-quoc-huy', 3, 'Ngày ba có mệt quá không bạn?', 0, null), ('u-thu-ha', 3, 'Hơi dày, bỏ bớt chợ Hàn là vừa.', 0, 0)],
  's1': [('u-thu-ha', 21, 'Tắm bùn có hợp với trẻ nhỏ không bạn?', 0, null)],
};

const mockMyTrips = [
  TripPick(tripId: 'my-da-nang', title: 'Đà Nẵng', startDate: '2027-01-15', endDate: '2027-01-17', cover: CommunityPhoto.asset('danang')),
  TripPick(tripId: 'my-da-lat', title: 'Đà Lạt', startDate: '2027-02-20', endDate: '2027-02-22', cover: CommunityPhoto.asset('dalat')),
];
