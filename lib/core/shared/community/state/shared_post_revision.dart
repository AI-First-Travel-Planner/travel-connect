import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Số lần bài chuyến đi của mình đổi ở máy chủ (đăng, sửa, gỡ, không còn chuyến). Nơi ghi gọi [SharedPostRevision.bump],
/// bảng tin đang mở nghe để đọc lại.
final sharedPostRevisionProvider = NotifierProvider<SharedPostRevision, int>(SharedPostRevision.new);

class SharedPostRevision extends Notifier<int> {
  @override
  int build() => 0;

  void bump() {
    if (ref.mounted) state++;
  }
}
