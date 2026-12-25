import '../models/models.dart';

/// Nơi chọn được trong màn Thông tin chuyến (prototype `SPOT31` ở `man-31.js`).
/// Nơi chưa có toạ độ là nơi nguồn chưa có thời gian di chuyển.
abstract final class DestinationCatalog {
  static const all = <Destination>[
    Destination(name: 'Đà Nẵng', province: 'Đà Nẵng', lat: 16.05, lng: 108.2),
    Destination(name: 'Hội An', province: 'Đà Nẵng', lat: 15.88, lng: 108.33),
    Destination(name: 'Huế', province: 'Huế', lat: 16.46, lng: 107.59),
    Destination(name: 'Đà Lạt', province: 'Lâm Đồng', lat: 11.94, lng: 108.44),
    Destination(name: 'Nha Trang', province: 'Khánh Hoà', lat: 12.24, lng: 109.19),
    Destination(name: 'Hà Nội', province: 'Hà Nội', lat: 21.03, lng: 105.85),
    Destination(name: 'Vũng Tàu', province: 'TP. Hồ Chí Minh', lat: 10.35, lng: 107.08),
    Destination(name: 'Hồ Chí Minh', province: 'TP. Hồ Chí Minh', lat: 10.78, lng: 106.7),
    Destination(name: 'Hà Tiên', province: 'An Giang', lat: 10.38, lng: 104.49),
    Destination(name: 'Sa Pa', province: 'Lào Cai', lat: 22.34, lng: 103.84),
    Destination(name: 'Ninh Bình', province: 'Ninh Bình', lat: 20.25, lng: 105.97),
    Destination(name: 'Hạ Long', province: 'Quảng Ninh', lat: 20.95, lng: 107.07),
    Destination(name: 'Quy Nhơn', province: 'Gia Lai', lat: 13.78, lng: 109.22),
    Destination(name: 'Phan Thiết', province: 'Lâm Đồng', lat: 10.93, lng: 108.1),
    Destination(name: 'Cần Thơ', province: 'Cần Thơ', lat: 10.04, lng: 105.78),
    Destination(name: 'Phú Quốc', province: 'An Giang'),
    Destination(name: 'Lý Sơn', province: 'Quảng Ngãi'),
  ];

  /// Ảnh bìa theo tên nơi (chỉ những nơi có ảnh trong prototype).
  static const _covers = {
    'Đà Lạt': 'dalat',
    'Hội An': 'hoianst',
    'Vũng Tàu': 'vungtau',
    'Huế': 'hue',
    'Đà Nẵng': 'danang',
    'Nha Trang': 'nhatrang',
    'Hà Nội': 'hanoi',
    'Hà Tiên': 'hatien',
    'Hồ Chí Minh': 'hcm',
  };

  /// Tên máy chủ khác tên trong danh sách này: ảnh bìa và toạ độ tra được bằng cả hai (BUG-025).
  static const _serverNames = {'TP.HCM': 'Hồ Chí Minh'};

  static String? coverFor(String place) => _covers[_serverNames[place] ?? place];

  static Destination? find(String name) {
    final known = _serverNames[name] ?? name;
    for (final d in all) {
      if (d.name == known) return d;
    }
    return null;
  }

  static List<Destination> search(String query) => searchIn(all, query);

  /// Lọc [list] theo [query] không dấu, giữ thứ tự của [list] (danh mục máy chủ, TASK-020).
  static List<Destination> searchIn(List<Destination> list, String query) {
    final q = _bare(query);
    if (q.isEmpty) return list;
    return list.where((d) => _bare('${d.name} ${d.province}').contains(q)).toList();
  }

  /// Bỏ dấu thanh, đổi "đ" thành "d", rồi thay mọi ký tự không phải chữ hoặc số bằng khoảng trắng và gộp lại,
  /// để "tp hcm" khớp "TP.HCM".
  static String _bare(String input) {
    const groups = {
      'a': 'àáạảãâầấậẩẫăằắặẳẵ',
      'e': 'èéẹẻẽêềếệểễ',
      'i': 'ìíịỉĩ',
      'o': 'òóọỏõôồốộổỗơờớợởỡ',
      'u': 'ùúụủũưừứựửữ',
      'y': 'ỳýỵỷỹ',
      'd': 'đ',
    };
    var out = input.toLowerCase();
    groups.forEach((plain, accented) {
      for (final ch in accented.split('')) {
        out = out.replaceAll(ch, plain);
      }
    });
    return out.replaceAll(RegExp(r'[^a-z0-9]+'), ' ').trim();
  }
}
