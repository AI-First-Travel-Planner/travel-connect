/// Buffer vòng có trần cứng — đầy thì đè phần tử cũ nhất, bộ nhớ không phình.
class RingBuffer<T> {
  /// Tạo buffer chứa tối đa [capacity] phần tử (> 0).
  RingBuffer(this.capacity)
    : assert(capacity > 0, 'capacity phải > 0'),
      _slots = List<T?>.filled(capacity, null);

  /// Số phần tử tối đa.
  final int capacity;

  final List<T?> _slots;
  int _start = 0;
  int _length = 0;

  /// Số phần tử đang giữ.
  int get length => _length;

  /// Rỗng.
  bool get isEmpty => _length == 0;

  /// Thêm vào cuối; đầy thì bỏ phần tử cũ nhất.
  void add(T item) {
    if (_length < capacity) {
      _slots[(_start + _length) % capacity] = item;
      _length++;
    } else {
      _slots[_start] = item;
      _start = (_start + 1) % capacity;
    }
  }

  /// Phần tử thứ [index], 0 = cũ nhất.
  T operator [](int index) {
    RangeError.checkValidIndex(index, this, 'index', _length);
    return _slots[(_start + index) % capacity] as T;
  }

  /// Thay phần tử MỚI NHẤT thoả [test] bằng `update(cũ)`. Trả `false` nếu
  /// không còn (đã bị đè vì buffer đầy).
  bool updateLatestWhere(bool Function(T item) test, T Function(T old) update) {
    for (var i = _length - 1; i >= 0; i--) {
      final slot = (_start + i) % capacity;
      final item = _slots[slot] as T;
      if (test(item)) {
        _slots[slot] = update(item);
        return true;
      }
    }
    return false;
  }

  /// Bản chụp, cũ nhất trước.
  List<T> toList() => List<T>.generate(_length, (i) => this[i]);

  /// Xoá hết.
  void clear() {
    _slots.fillRange(0, capacity, null);
    _start = 0;
    _length = 0;
  }
}
