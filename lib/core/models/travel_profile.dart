/// Hồ sơ du lịch (RD-73): sở thích, phong cách, phương tiện, ngân sách thường
/// dùng và tuổi. Mọi mục đều bỏ trống được; chuyến đi chọn riêng thì theo chuyến
/// đi, không có thì lấy từ hồ sơ. Prototype: `man-73.js` (`STATE.pf`).
library;

/// Danh mục chọn trong hồ sơ, khớp `LIKE31` / `MOVE31` / `STYLE73` của prototype.
abstract final class TravelOptions {
  static const likes = [
    'Ẩm thực',
    'Thiên nhiên',
    'Biển',
    'Văn hoá – lịch sử',
    'Mua sắm',
    'Vui chơi giải trí',
    'Chụp ảnh',
    'Nghỉ dưỡng',
  ];

  static const styles = ['Tiết kiệm', 'Cân bằng', 'Thoải mái'];

  static const moveFarTitle = 'Đi giữa các thành phố';
  static const moveFar = ['Máy bay', 'Tàu hoả', 'Xe khách', 'Ô tô cá nhân'];
  static const moveNearTitle = 'Đi trong thành phố';
  static const moveNear = ['Đi bộ', 'Xe máy', 'Taxi, xe công nghệ', 'Ô tô cá nhân'];

  static const _photos = ['miquang', 'dalat', 'mykhe', 'hue', 'hoianst', 'hcm', 'haidang', 'palms'];

  /// Ảnh nền thẻ sở thích theo chỉ số (cùng thứ tự với [likes]).
  static String photo(int index) => _photos[index % _photos.length];

  /// Tên phương tiện đã chọn, gộp theo đúng thứ tự và bỏ trùng
  /// (`Ô tô cá nhân` có ở cả hai nhóm nên chỉ kể một lần).
  static List<String> moveNames(Set<int> far, Set<int> near) {
    final names = <String>{
      for (final i in far) moveFar[i],
      for (final i in near) moveNear[i],
    }.toList();
    names.sort((a, b) => _moveRank(a).compareTo(_moveRank(b)));
    return names;
  }

  static int _moveRank(String name) {
    final a = moveFar.indexOf(name);
    if (a >= 0) return a;
    return moveFar.length + moveNear.indexOf(name);
  }
}

/// Hồ sơ du lịch đang lưu. Bản sao dùng để sửa; chỉ ghi vào hồ sơ khi bấm Lưu.
class TravelProfile {
  TravelProfile({
    Set<int>? likes,
    this.style,
    Set<int>? far,
    Set<int>? near,
    this.money,
    this.age,
  })  : likes = Set.of(likes ?? const {}),
        far = Set.of(far ?? const {}),
        near = Set.of(near ?? const {});

  final Set<int> likes;
  int? style;
  final Set<int> far;
  final Set<int> near;
  int? money;
  int? age;

  /// Chưa điền gì: dùng để biết có nên hiện nút Xoá theo mục không.
  bool get isEmpty => likes.isEmpty && style == null && far.isEmpty && near.isEmpty && money == null && age == null;

  TravelProfile copy() => TravelProfile(likes: likes, style: style, far: far, near: near, money: money, age: age);

  /// Chép toàn bộ nội dung của [other] vào bản này (giữ nguyên đối tượng đang lưu).
  void setFrom(TravelProfile other) {
    likes
      ..clear()
      ..addAll(other.likes);
    style = other.style;
    far
      ..clear()
      ..addAll(other.far);
    near
      ..clear()
      ..addAll(other.near);
    money = other.money;
    age = other.age;
  }

  /// Cùng nội dung với [other] hay không (tương đương so JSON của prototype).
  bool sameAs(TravelProfile other) =>
      _sameSet(likes, other.likes) &&
      style == other.style &&
      _sameSet(far, other.far) &&
      _sameSet(near, other.near) &&
      money == other.money &&
      age == other.age;

  static bool _sameSet(Set<int> a, Set<int> b) => a.length == b.length && a.containsAll(b);
}
