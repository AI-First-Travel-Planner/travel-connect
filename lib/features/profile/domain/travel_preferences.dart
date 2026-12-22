import '../../../core/models/travel_profile.dart';

/// Sở thích trong hồ sơ du lịch (`Interest`, account-api v1.2 §3.3). Thứ tự = thứ tự ô ở RD-73 (`TravelOptions.likes`).
enum TravelInterest {
  food('food'),
  nature('nature'),
  beach('beach'),
  cultureHistory('culture_history'),
  shopping('shopping'),
  entertainment('entertainment'),
  photography('photography'),
  relaxation('relaxation');

  const TravelInterest(this.wire);

  /// Giá trị trên dây (snake_case).
  final String wire;

  /// `null` khi máy chủ gửi giá trị app chưa biết.
  static TravelInterest? fromWire(String? value) => _byWire(values, value, (e) => e.wire);
}

/// Phong cách (`TravelStyle`, §3.3). Thứ tự = `TravelOptions.styles`.
enum TravelStyle {
  budget('budget'),
  balanced('balanced'),
  comfort('comfort');

  const TravelStyle(this.wire);

  final String wire;

  static TravelStyle? fromWire(String? value) => _byWire(values, value, (e) => e.wire);
}

/// Phương tiện yêu thích (`TransportMode`, §3.3). Hồ sơ chỉ giữ một giá trị (Sang chốt 22/12, TASK-014).
enum TransportMode {
  plane('plane'),
  train('train'),
  coach('coach'),
  privateCar('private_car'),
  walking('walking'),
  motorbike('motorbike'),
  taxiRideHailing('taxi_ride_hailing');

  const TransportMode(this.wire);

  final String wire;

  /// Chip nhóm "Đi giữa các thành phố", cùng thứ tự `TravelOptions.moveFar`.
  static const far = [plane, train, coach, privateCar];

  /// Chip nhóm "Đi trong thành phố", cùng thứ tự `TravelOptions.moveNear`. "Ô tô cá nhân" có ở cả hai nhóm.
  static const near = [walking, motorbike, taxiRideHailing, privateCar];

  static TransportMode? fromWire(String? value) => _byWire(values, value, (e) => e.wire);
}

T? _byWire<T>(List<T> values, String? value, String Function(T) wire) {
  for (final v in values) {
    if (wire(v) == value) return v;
  }
  return null;
}

/// Hồ sơ du lịch của mình (`TravelProfile`, §3.2), bất biến. Mọi mục bỏ trống được.
class TravelPreferences {
  const TravelPreferences({this.age, this.interests = const {}, this.style, this.budgetVnd, this.transport});

  static const empty = TravelPreferences();

  final int? age;

  /// Rỗng là chưa chọn; khi gửi lên máy chủ thành `null`, không gửi mảng rỗng.
  final Set<TravelInterest> interests;
  final TravelStyle? style;
  final int? budgetVnd;
  final TransportMode? transport;

  bool get isEmpty => age == null && interests.isEmpty && style == null && budgetVnd == null && transport == null;

  static const _keep = Object();

  /// Đổi một vài mục; truyền `null` là xoá mục đó.
  TravelPreferences copyWith({
    Object? age = _keep,
    Set<TravelInterest>? interests,
    Object? style = _keep,
    Object? budgetVnd = _keep,
    Object? transport = _keep,
  }) =>
      TravelPreferences(
        age: identical(age, _keep) ? this.age : age as int?,
        interests: interests ?? this.interests,
        style: identical(style, _keep) ? this.style : style as TravelStyle?,
        budgetVnd: identical(budgetVnd, _keep) ? this.budgetVnd : budgetVnd as int?,
        transport: identical(transport, _keep) ? this.transport : transport as TransportMode?,
      );

  TravelPreferences toggleInterest(TravelInterest value) => copyWith(
        interests: interests.contains(value) ? ({...interests}..remove(value)) : {...interests, value},
      );

  /// Bấm lại phong cách đang chọn thì bỏ chọn.
  TravelPreferences toggleStyle(TravelStyle value) => copyWith(style: style == value ? null : value);

  /// Chọn một: phương tiện khác thì thay, bấm lại phương tiện đang chọn thì bỏ chọn.
  TravelPreferences toggleTransport(TransportMode value) => copyWith(transport: transport == value ? null : value);

  /// Bản chép sang `AppState.profile` để RD-31 ghi "Theo hồ sơ" (TASK-014 §5). Ô tô cá nhân vào nhóm đi xa.
  TravelProfile toLegacy() {
    final t = transport;
    final farIndex = t == null ? -1 : TransportMode.far.indexOf(t);
    final nearIndex = t == null || farIndex >= 0 ? -1 : TransportMode.near.indexOf(t);
    return TravelProfile(
      likes: {for (final i in interests) i.index},
      style: style?.index,
      far: {if (farIndex >= 0) farIndex},
      near: {if (nearIndex >= 0) nearIndex},
      money: budgetVnd,
      age: age,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is TravelPreferences &&
      other.age == age &&
      other.style == style &&
      other.budgetVnd == budgetVnd &&
      other.transport == transport &&
      other.interests.length == interests.length &&
      other.interests.containsAll(interests);

  @override
  int get hashCode => Object.hash(age, style, budgetVnd, transport, Object.hashAllUnordered(interests));
}
