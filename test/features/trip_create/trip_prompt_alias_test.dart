// BUG-025: nơi đến đọc từ câu kể ở RD-01 phải tra được `id` trong danh mục máy chủ.

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/data/destination_catalog.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/widgets/place_image.dart';
import 'package:travel_connect/features/trip_create/domain/destination_order.dart';
import 'package:travel_connect/features/trip_create/domain/trip_draft_mapper.dart';
import 'package:travel_connect/features/trip_create/domain/trip_input.dart';

/// Sáu điểm đến như `V5__trip.sql` của `travel-backend` (`id` ở đây là giả, app không viết cứng `id`).
const _catalog = [
  Destination(id: 'id-hn', code: 'ha_noi', name: 'Hà Nội', province: ''),
  Destination(id: 'id-dn', code: 'da_nang', name: 'Đà Nẵng', province: ''),
  Destination(id: 'id-ha', code: 'hoi_an', name: 'Hội An', province: ''),
  Destination(id: 'id-dl', code: 'da_lat', name: 'Đà Lạt', province: ''),
  Destination(id: 'id-hcm', code: 'tp_hcm', name: 'TP.HCM', province: ''),
  Destination(id: 'id-vt', code: 'vung_tau', name: 'Vũng Tàu', province: ''),
];

TripDraft _told(String prompt) => TripDraft.fromPrompt(prompt: prompt)
  ..start = DateTime(2026, 12, 1)
  ..end = DateTime(2026, 12, 3)
  ..budget = 10000000;

/// `id` sẽ gửi lên máy chủ; `null` là có nơi không tra được.
List<String>? _ids(String prompt) => switch (tripInputFromDraft(_told(prompt), _catalog)) {
  TripInputReady(:final input) => input.destinationIds,
  TripInputUnsupported() => null,
};

void main() {
  for (final name in ['Hồ Chí Minh', 'TP.HCM', 'Sài Gòn']) {
    test('AC-1 · câu kể có "$name": gửi đúng id của TP.HCM, đúng thứ tự nhắc tới', () {
      expect(_ids('Đi Đà Nẵng rồi vào $name chơi'), ['id-dn', 'id-hcm']);
    });

    test('AC-2 · câu kể có "$name": có khoá để hỏi thứ tự điểm đến', () {
      final draft = _told('Vào $name rồi ra Hà Nội');
      expect(
        destinationOrderKey(draft.destinations, 'plane', _catalog),
        DestinationOrderKey(['id-hcm', 'id-hn'], 'plane'),
      );
    });
  }

  for (final name in ['TPHCM', 'TP HCM', 'TP. HCM', 'tp.hcm', 'Thành phố Hồ Chí Minh']) {
    test('AC-1 · cách gõ "$name": gửi đúng id của TP.HCM', () {
      expect(_ids('Đi Đà Nẵng rồi vào $name, 3 ngày'), ['id-dn', 'id-hcm']);
    });
  }

  test('AC-1 · tên nằm giữa một từ khác thì không nhận', () {
    for (final prompt in ['Mã vé ATP.HCM', 'Mã TPHCM2026', 'Kênh TP HCMC', 'Quán Sài Gònese']) {
      expect(TripDraft.fromPrompt(prompt: prompt).destinations, isEmpty, reason: prompt);
    }
  });

  test('AC-3 · một câu nhắc hai tên của cùng nơi: chỉ một nơi đến', () {
    expect(_ids('Sài Gòn (TP.HCM, tức Hồ Chí Minh) 3 ngày'), ['id-hcm']);
    expect(_ids('TPHCM hay gọi là TP HCM, Sài Gòn'), ['id-hcm']);
  });

  test('AC-4 · "Vũng Tàu" (tỉnh cũ ghi TP. Hồ Chí Minh) không bị gán TP.HCM', () {
    expect(_ids('Cuối tuần đi Vũng Tàu'), ['id-vt']);
    expect(_ids('Vũng Tàu rồi về TP. HCM'), ['id-vt', 'id-hcm']);
  });

  test('AC-5 · nơi ngoài danh mục máy chủ vẫn là không khớp', () {
    final draft = _told('Sài Gòn rồi ra Huế');
    expect([for (final d in draft.destinations) destinationIdByName(d.name, _catalog)], ['id-hcm', null]);
    expect(tripInputFromDraft(draft, _catalog), isA<TripInputUnsupported>());
  });

  test('AC-5 · "HCM" đứng một mình không được đoán là TP.HCM', () {
    expect(TripDraft.fromPrompt(prompt: 'Đi dọc đường HCM').destinations, isEmpty);
  });

  const notAPlaceToGo = {
    'Từ Sài Gòn đi Đà Lạt 3 ngày': ['Đà Lạt'],
    'Xuất phát từ TP.HCM đi Đà Nẵng': ['Đà Nẵng'],
    'TỪ Thành phố Hồ Chí Minh đi Đà Nẵng': ['Đà Nẵng'],
    'Đi Đà Lạt từ TP. Hồ Chí Minh': ['Đà Lạt'],
    'Từ tp hcm đi Hội An': ['Hội An'],
    'Ra Hà Nội viếng lăng Hồ Chí Minh': ['Hà Nội'],
    'Lăng Hồ Chí Minh ở Hà Nội': ['Hà Nội'],
    'Ra Hà Nội viếng lăng Bác Hồ Chí Minh': ['Hà Nội'],
    'Hà Nội, thăm Lăng Chủ tịch Hồ Chí Minh': ['Hà Nội'],
    'Hà Nội, ghé Bảo tàng Hồ Chí Minh': ['Hà Nội'],
    'Phượt đường Hồ Chí Minh': <String>[],
    'Ở Khách sạn Sài Gòn tại Đà Lạt': ['Đà Lạt'],
  };
  for (final MapEntry(key: prompt, value: expected) in notAPlaceToGo.entries) {
    test('AC-7 · "$prompt": không thêm TP.HCM', () {
      expect([for (final d in TripDraft.fromPrompt(prompt: prompt).destinations) d.name], expected);
    });
  }

  test('AC-7 · còn lần nhắc khác trong câu thì TP.HCM vẫn là nơi đến, theo vị trí lần đó', () {
    expect(_ids('Từ Sài Gòn đi Đà Lạt rồi về TP.HCM chơi'), ['id-dl', 'id-hcm']);
  });

  test('AC-7 · không đổi: liệt kê "Vũng Tàu, TP.HCM" ra hai nơi, nơi khác sau "từ" giữ như cũ', () {
    expect(_ids('Vũng Tàu, TP.HCM'), ['id-vt', 'id-hcm']);
    expect(_ids('Từ Đà Nẵng đi Hội An'), ['id-dn', 'id-ha']);
    expect(_ids('Chơi lễ ở Sài Gòn'), ['id-hcm']);
  });

  test('AC-6 · tên "TP.HCM" vẫn có ảnh bìa và toạ độ', () {
    expect(PlaceImage.keyFor('TP.HCM'), 'hcm');
    expect(DestinationCatalog.coverFor('TP.HCM'), 'hcm');
    final spot = DestinationCatalog.find('TP.HCM');
    expect((spot?.lat, spot?.lng), (10.78, 106.7));
    expect(DestinationCatalog.find('Vũng Tàu')?.name, 'Vũng Tàu');
  });
}
