import '../../../core/l10n/strings.dart';
import 'rd50_models.dart';

class Rd09Author {
  const Rd09Author(this.initials, this.tone, this.name);

  final String initials;
  final String tone;
  final String name;
}

class Rd09Scores {
  const Rd09Scores(this.values);

  final List<int> values;
}

class Rd09Comment {
  Rd09Comment({
    required this.key,
    required this.author,
    required this.at,
    required this.text,
    this.likes = 0,
    this.replyTo,
    this.mine = false,
  });

  final String key;
  final Rd09Author author;
  final String at;
  final String text;
  final int likes;
  final String? replyTo;
  final bool mine;
}

class Rd09Post {
  const Rd09Post({
    required this.id,
    required this.order,
    required this.author,
    required this.when,
    required this.place,
    required this.rating,
    required this.reviews,
    required this.km,
    required this.address,
    required this.photo,
    required this.likes,
    required this.scores,
    this.text = '',
    this.cost,
    this.shots = const [],
    this.checkinDraft,
    this.isMine = false,
    this.isVerified = true,
    this.privacy = 'all',
    this.scoresList,
  });

  final String id;
  final double order;
  final Rd09Author author;
  final String when;
  final String place;
  final String rating;
  final String reviews;
  final int km;
  final String address;
  final String photo;
  final int likes;
  final Rd09Scores scores;
  final String text;
  final int? cost;
  final List<Rd50Photo> shots;
  final Rd50Draft? checkinDraft;
  final bool isMine;
  final bool isVerified;
  final String privacy;
  final List<int>? scoresList;

  Rd09Post copyWith({
    String? id,
    double? order,
    Rd09Author? author,
    String? when,
    String? place,
    String? rating,
    String? reviews,
    int? km,
    String? address,
    String? photo,
    int? likes,
    Rd09Scores? scores,
    String? text,
    int? cost,
    bool clearCost = false,
    List<Rd50Photo>? shots,
    Rd50Draft? checkinDraft,
    bool? isMine,
    bool? isVerified,
    String? privacy,
    List<int>? scoresList,
  }) => Rd09Post(
        id: id ?? this.id,
        order: order ?? this.order,
        author: author ?? this.author,
        when: when ?? this.when,
        place: place ?? this.place,
        rating: rating ?? this.rating,
        reviews: reviews ?? this.reviews,
        km: km ?? this.km,
        address: address ?? this.address,
        photo: photo ?? this.photo,
        likes: likes ?? this.likes,
        scores: scores ?? this.scores,
        text: text ?? this.text,
        cost: clearCost ? null : (cost ?? this.cost),
        shots: shots ?? this.shots,
        checkinDraft: checkinDraft ?? this.checkinDraft,
        isMine: isMine ?? this.isMine,
        isVerified: isVerified ?? this.isVerified,
        privacy: privacy ?? this.privacy,
        scoresList: scoresList ?? this.scoresList,
      );
}

abstract final class Rd09Data {
  static const me = Rd09Author('', '', 'Bạn');

  static const authors = <String, Rd09Author>{
    'TH': Rd09Author('TH', 'c', 'Thu Hà'),
    'QH': Rd09Author('QH', 'a', 'Quốc Huy'),
    'MA': Rd09Author('MA', 'b', 'Minh Anh'),
    'NP': Rd09Author('NP', 'c', 'Nam Phong'),
  };

  static const marks = ['Đồ ăn', 'Giá cả', 'Không gian', 'Dịch vụ'];
  static const friends = ['Minh Anh', 'Quốc Huy', 'Thu Hà', 'Nam Phong'];

  static final posts = <Rd09Post>[
    Rd09Post(
      id: 'p1',
      order: 3,
      author: authors['QH']!,
      when: '12 thg 12',
      place: 'Sơn Trà Marina',
      rating: '4.0',
      reviews: '3.732',
      km: 12,
      address: 'Hồ Xanh, Sơn Trà, Đà Nẵng',
      photo: 'sontra',
      likes: 7,
      scores: Rd09Scores([3, 3, 5, 3]),
      text: 'Quán nhìn thẳng ra vịnh, đứng vào là có ảnh đẹp nhưng đồ uống ở mức bình thường. Tổng thể vẫn nên ghé khi đến Đà Nẵng.',
    ),
    Rd09Post(
      id: 'p2',
      order: 5,
      author: authors['MA']!,
      when: '10 thg 12',
      place: 'Mì Quảng Bà Mua',
      rating: '4.3',
      reviews: '5.118',
      km: 2,
      address: 'Trần Bình Trọng, Hải Châu, Đà Nẵng',
      photo: 'miquang',
      likes: 19,
      scores: Rd09Scores([5, 4, 3, 4]),
      text: 'Tô đầy thịt, rau tươi. Đi trước 11 giờ để khỏi chờ bàn.',
    ),
    Rd09Post(
      id: 'p3',
      order: 1,
      author: authors['NP']!,
      when: '07:40, 13 thg 12',
      place: 'Bánh khọt Gốc Vú Sữa',
      rating: '4.2',
      reviews: '8.640',
      km: 594,
      address: 'Nguyễn Trường Tộ, Vũng Tàu',
      photo: 'banhkhot',
      likes: 23,
      scores: Rd09Scores([5, 4, 3, 3]),
    ),
    Rd09Post(
      id: 'p4',
      order: 4,
      author: authors['TH']!,
      when: '18:12, 11 thg 12',
      place: 'Café Phố Hội',
      rating: '5.0',
      reviews: '6',
      km: 23,
      address: 'Trần Phú, Hội An, Đà Nẵng',
      photo: 'hoianst',
      likes: 5,
      scores: Rd09Scores([5, 4, 5, 4]),
    ),
    Rd09Post(
      id: 'p5',
      order: 7,
      author: authors['MA']!,
      when: '9 thg 12',
      place: 'Cà phê Sân Thượng',
      rating: '4.5',
      reviews: '904',
      km: 1,
      address: 'Bạch Đằng, Hải Châu, Đà Nẵng',
      photo: 'danang',
      likes: 14,
      scores: Rd09Scores([4, 4, 5, 4]),
      text: 'Ngồi tầng trên cùng thấy trọn cầu Rồng. Tối cuối tuần rất đông.',
    ),
    Rd09Post(
      id: 'p6',
      order: 6,
      author: authors['QH']!,
      when: '10 thg 12',
      place: 'Bãi biển Mỹ Khê',
      rating: '4.7',
      reviews: '4.699',
      km: 3,
      address: 'Võ Nguyên Giáp, Sơn Trà, Đà Nẵng',
      photo: 'mykhe',
      likes: 31,
      scores: Rd09Scores([4, 5, 5, 4]),
      text: 'Sáng sớm nước êm, có chỗ gửi xe ngay lối xuống.',
    ),
    Rd09Post(
      id: 'p7',
      order: 2,
      author: authors['NP']!,
      when: '12 thg 12',
      place: 'Ngọ Môn',
      rating: '4.6',
      reviews: '12.480',
      km: 98,
      address: 'Phú Hậu, Huế',
      photo: 'hue',
      likes: 12,
      scores: Rd09Scores([4, 4, 5, 4]),
    ),
    Rd09Post(
      id: 'p8',
      order: 8,
      author: authors['TH']!,
      when: '8 thg 12',
      place: 'Khu nghỉ Hàng Dừa',
      rating: '4.8',
      reviews: '1.276',
      km: 6,
      address: 'Trường Sa, Ngũ Hành Sơn, Đà Nẵng',
      photo: 'palms',
      likes: 9,
      scores: Rd09Scores([4, 3, 5, 5]),
      text: 'Hồ bơi sát bãi biển, phòng sạch. Nên đặt phòng tầng cao.',
    ),
  ];

  static final Map<String, List<Rd09Comment>> seedComments = _seed();

  static Map<String, List<Rd09Comment>> _seed() {
    final raw = <String, List<List<Object?>>>{
      'p1': [
        ['TH', 'c', 'Thu Hà', '12 thg 12', 'Chiều tầm năm giờ ngồi đây đẹp nhất.', 3, null],
      ],
      'p2': [
        ['QH', 'a', 'Quốc Huy', '10 thg 12', 'Quán có chỗ để ô tô không bạn?', 1, null],
        ['MA', 'b', 'Minh Anh', '10 thg 12', 'Có, nhưng chỉ ba bốn xe. Đi xe máy tiện hơn.', 2, 'p2.0'],
        ['NP', 'c', 'Nam Phong', '11 thg 12', 'Gọi thêm bánh tráng nướng nhé, ngon lắm.', 5, null],
        ['TH', 'c', 'Thu Hà', '11 thg 12', 'Mình đi lúc 10 giờ vẫn phải chờ một chút.', 0, null],
      ],
      'p3': [
        ['MA', 'b', 'Minh Anh', '08:15, 13 thg 12', 'Nhìn thèm quá!', 2, null],
        ['QH', 'a', 'Quốc Huy', '08:40, 13 thg 12', 'Một phần có mấy cái vậy bạn?', 0, null],
      ],
      'p5': [
        ['TH', 'c', 'Thu Hà', '9 thg 12', 'Cầu Rồng phun lửa thứ bảy, chủ nhật đúng không?', 1, null],
        ['MA', 'b', 'Minh Anh', '9 thg 12', 'Đúng rồi, khoảng chín giờ tối.', 4, 'p5.0'],
        ['QH', 'a', 'Quốc Huy', '10 thg 12', 'Lên sớm mới có bàn ngoài trời.', 1, null],
      ],
      'p6': [
        ['NP', 'c', 'Nam Phong', '10 thg 12', 'Gửi xe bao nhiêu vậy bạn?', 0, null],
        ['QH', 'a', 'Quốc Huy', '10 thg 12', '5.000 ₫ một xe máy.', 3, 'p6.0'],
        ['TH', 'c', 'Thu Hà', '11 thg 12', 'Sáng sớm còn mua được hải sản tươi nữa.', 6, null],
        ['MA', 'b', 'Minh Anh', '11 thg 12', 'Mùa này sóng có lớn không?', 0, null],
        ['QH', 'a', 'Quốc Huy', '11 thg 12', 'Buổi chiều hơi lớn, có trẻ nhỏ thì tắm buổi sáng.', 2, 'p6.3'],
      ],
      'p8': [
        ['MA', 'b', 'Minh Anh', '8 thg 12', 'Phòng có nhìn ra biển không bạn?', 1, null],
      ],
    };
    return {
      for (final entry in raw.entries)
        entry.key: [
          for (var i = 0; i < entry.value.length; i++)
            Rd09Comment(
              key: '${entry.key}.$i',
              author: authors[entry.value[i][0] as String]!,
              at: entry.value[i][3] as String,
              text: entry.value[i][4] as String,
              likes: entry.value[i][5] as int,
              replyTo: entry.value[i][6] as String?,
            ),
        ],
    };
  }

  static final Map<String, List<Rd09Comment>> added = {};
  static final Set<String> liked = {};
  static final Set<String> cut = {};
  static final Set<String> postLiked = {};
  static final Set<String> saved = {};
  static final Set<String> hidden = {};
  static final Set<String> mutedAuthors = {};
  static final Set<String> following = {};
  static final Map<String, ({String text, String? replyTo, String? replyName})> drafts = {};

  static Rd09Post? postOf(String id) {
    for (final p in posts) {
      if (p.id == id) return p;
    }
    return null;
  }

  static List<Rd09Comment> commentsOf(String id) {
    final all = [...seedComments[id] ?? const <Rd09Comment>[], ...added[id] ?? const <Rd09Comment>[]]
        .where((c) => !cut.contains(c.key) && !mutedAuthors.contains(c.author.name))
        .toList();
    final roots = all.where((c) => c.replyTo == null).toList();
    return [
      for (final root in roots) ...[root, ...all.where((c) => c.replyTo == root.key)],
    ];
  }

  static ({String text, String? replyTo, String? replyName}) draftOf(String id) =>
      drafts[id] ?? (text: '', replyTo: null, replyName: null);

  static void setDraft(
    String id, {
    required String text,
    String? replyTo,
    String? replyName,
  }) =>
      drafts[id] = (text: text, replyTo: replyTo, replyName: replyName);

  static int commentCount(String id) => commentsOf(id).length;

  static List<Rd09Post> feedFor(String tab) {
    if (tab == 'friends' && following.isNotEmpty) return const <Rd09Post>[];
    final visible = posts
        .where((p) => !hidden.contains(p.id) && !mutedAuthors.contains(p.author.name))
        .toList();
    if (tab == 'friends') {
      return visible.where((p) => following.contains(p.author.name)).toList()
        ..sort((a, b) => a.order.compareTo(b.order));
    }
    if (tab == 'near') {
      return visible.where((p) => p.km <= 15).toList()
        ..sort((a, b) => a.km.compareTo(b.km));
    }
    return visible..sort((a, b) => a.order.compareTo(b.order));
  }

  static ({String title, String subtitle, String? photo, String initials, String tone, String kind}) recipientAt(
    int index,
    List<String> tripTitles,
    List<String> photos,
    List<String> memberCounts,
  ) {
    if (index < tripTitles.length) {
      return (
        title: tripTitles[index],
        subtitle: memberCounts[index],
        photo: photos[index],
        initials: '',
        tone: '',
        kind: 'g:$index',
      );
    }
    final friend = friends[index - tripTitles.length];
    final author = authors.values.firstWhere((a) => a.name == friend);
    return (
      title: friend,
      subtitle: L10n.rd09Friend,
      photo: null,
      initials: author.initials,
      tone: author.tone,
      kind: 'd:$friend',
    );
  }
}
