// TASK-082 · TC-20: tra ảnh nơi đến, phân biệt "không có ảnh" với ảnh chung.

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/widgets/place_image.dart';

void main() {
  test('photoKeyOf: có ảnh riêng thì trả khoá, không có thì null', () {
    expect(PlaceImage.photoKeyOf('Đà Lạt'), 'dalat');
    expect(PlaceImage.photoKeyOf('Sài Gòn'), 'hcm');
    expect(PlaceImage.photoKeyOf('Côn Đảo'), isNull);
  });

  test('keyFor giữ ảnh chung cho nơi chưa có ảnh', () {
    expect(PlaceImage.keyFor('Đà Lạt'), 'dalat');
    expect(PlaceImage.keyFor('Côn Đảo'), 'palms');
  });
}
