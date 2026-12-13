class Destination {
  const Destination({
    required this.id,
    required this.name,
    required this.region,
    this.popular = false,
  });

  final String id;
  final String name;
  final String region;
  final bool popular;
}

const _fold = <String, String>{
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

String normalizeForSearch(String value) {
  final lower = value.toLowerCase();
  final buffer = StringBuffer();
  for (final rune in lower.runes) {
    final char = String.fromCharCode(rune);
    buffer.write(_fold[char] ?? char);
  }
  return buffer.toString();
}

const allDestinations = <Destination>[
  Destination(
    id: 'da-nang',
    name: 'Đà Nẵng',
    region: 'Miền Trung',
    popular: true,
  ),
  Destination(
    id: 'hoi-an',
    name: 'Hội An',
    region: 'Quảng Nam',
    popular: true,
  ),
  Destination(
    id: 'hue',
    name: 'Huế',
    region: 'Thừa Thiên Huế',
    popular: true,
  ),
  Destination(
    id: 'da-lat',
    name: 'Đà Lạt',
    region: 'Lâm Đồng',
    popular: true,
  ),
  Destination(
    id: 'nha-trang',
    name: 'Nha Trang',
    region: 'Khánh Hoà',
    popular: true,
  ),
  Destination(
    id: 'phu-quoc',
    name: 'Phú Quốc',
    region: 'Kiên Giang',
    popular: true,
  ),
  Destination(
    id: 'sa-pa',
    name: 'Sa Pa',
    region: 'Lào Cai',
    popular: true,
  ),
  Destination(
    id: 'vung-tau',
    name: 'Vũng Tàu',
    region: 'Bà Rịa – Vũng Tàu',
    popular: true,
  ),
  Destination(
    id: 'ha-noi',
    name: 'Hà Nội',
    region: 'Miền Bắc',
    popular: true,
  ),
  Destination(
    id: 'ho-chi-minh',
    name: 'TP. Hồ Chí Minh',
    region: 'Miền Nam',
    popular: true,
  ),
  Destination(id: 'ha-long', name: 'Hạ Long', region: 'Quảng Ninh'),
  Destination(id: 'ninh-binh', name: 'Ninh Bình', region: 'Miền Bắc'),
  Destination(id: 'phan-thiet', name: 'Phan Thiết', region: 'Bình Thuận'),
  Destination(id: 'quy-nhon', name: 'Quy Nhơn', region: 'Bình Định'),
  Destination(id: 'can-tho', name: 'Cần Thơ', region: 'Đồng bằng sông Cửu Long'),
  Destination(id: 'ha-giang', name: 'Hà Giang', region: 'Miền Bắc'),
  Destination(id: 'moc-chau', name: 'Mộc Châu', region: 'Sơn La'),
  Destination(id: 'con-dao', name: 'Côn Đảo', region: 'Bà Rịa – Vũng Tàu'),
  Destination(id: 'buon-ma-thuot', name: 'Buôn Ma Thuột', region: 'Đắk Lắk'),
  Destination(id: 'tam-dao', name: 'Tam Đảo', region: 'Vĩnh Phúc'),
];

Destination? destinationById(String id) {
  for (final destination in allDestinations) {
    if (destination.id == id) return destination;
  }
  return null;
}

Destination? destinationByName(String name) {
  final target = normalizeForSearch(name.trim());
  for (final destination in allDestinations) {
    if (normalizeForSearch(destination.name) == target) return destination;
  }
  return null;
}

List<Destination> get popularDestinations =>
    allDestinations.where((destination) => destination.popular).toList();

List<Destination> searchDestinations(String query) {
  final keyword = normalizeForSearch(query.trim());
  if (keyword.isEmpty) return popularDestinations;
  return allDestinations.where((destination) {
    return normalizeForSearch(destination.name).contains(keyword) ||
        normalizeForSearch(destination.region).contains(keyword);
  }).toList();
}
