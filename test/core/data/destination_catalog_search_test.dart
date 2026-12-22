// TASK-020 · TC-07: tìm không dấu trên danh mục máy chủ, `_bare` bỏ cả dấu câu (FR-T020-4).

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/data/destination_catalog.dart';
import 'package:travel_connect/core/models/models.dart';

const _six = [
  Destination(id: 'd1', code: 'ha_noi', name: 'Hà Nội', province: ''),
  Destination(id: 'd2', code: 'da_nang', name: 'Đà Nẵng', province: ''),
  Destination(id: 'd3', code: 'hoi_an', name: 'Hội An', province: ''),
  Destination(id: 'd4', code: 'da_lat', name: 'Đà Lạt', province: ''),
  Destination(id: 'd5', code: 'tp_hcm', name: 'TP.HCM', province: ''),
  Destination(id: 'd6', code: 'vung_tau', name: 'Vũng Tàu', province: ''),
];

List<String> _names(String query) => DestinationCatalog.searchIn(_six, query).map((d) => d.name).toList();

void main() {
  group('TC-07 · searchIn', () {
    test('"tp hcm" và "tp.hcm" ra TP.HCM', () {
      expect(_names('tp hcm'), ['TP.HCM']);
      expect(_names('tp.hcm'), ['TP.HCM']);
    });

    test('"vung tau" ra Vũng Tàu', () {
      expect(_names('vung tau'), ['Vũng Tàu']);
    });

    test('từ khoá rỗng ra đủ 6 nơi, đúng thứ tự', () {
      expect(_names(''), ['Hà Nội', 'Đà Nẵng', 'Hội An', 'Đà Lạt', 'TP.HCM', 'Vũng Tàu']);
    });

    test('"zzz" ra rỗng', () {
      expect(_names('zzz'), isEmpty);
    });

    test('chữ hoa có dấu và khoảng trắng thừa', () {
      expect(_names('  ĐÀ   LẠT '), ['Đà Lạt']);
    });
  });

  test('search(query) vẫn tìm trên danh sách trong app như cũ', () {
    expect(DestinationCatalog.search('da lat').map((d) => d.name), contains('Đà Lạt'));
    expect(DestinationCatalog.search(''), DestinationCatalog.all);
  });
}
