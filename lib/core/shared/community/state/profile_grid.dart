import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Đang xem lưới (`true`) hay xem khung ở RD-36, RD-08. Dùng chung hai màn, nhớ tới khi tắt app.
final profileGridProvider = NotifierProvider<ProfileGrid, bool>(ProfileGrid.new);

class ProfileGrid extends Notifier<bool> {
  @override
  bool build() => false;

  void show(bool grid) => state = grid;
}
