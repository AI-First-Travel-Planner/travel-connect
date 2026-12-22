import '../../../core/data/destination_catalog.dart';
import '../../../core/models/models.dart';

abstract final class OptionPhotos {
  static const _spotCovers = <String, String>{
    'mì quảng': 'miquang',
    'bánh khọt': 'banhkhot',
    'bảo tàng chăm': 'cham',
    'mỹ khê': 'mykhe',
    'sơn trà': 'sontra',
    'cầu rồng': 'danang',
    'chợ hàn': 'danang',
    'ngũ hành sơn': 'danang',
    'hải đăng': 'haidang',
    'bãi sau': 'baisau',
    'tượng chúa': 'tuongchua',
    'hòn bà': 'honba',
    'phố cổ': 'hoianst',
    'chùa cầu': 'hoian',
    'làng rau': 'hoian',
    'biển an bàng': 'hoian',
    'làng gốm': 'hoian',
    'rừng dừa': 'hoian',
    'đại nội': 'hue',
    'chợ đông ba': 'hue',
    'thiên mụ': 'hue',
    'lăng tự đức': 'hue',
    'sông hương': 'hue',
    'hồ xuân hương': 'dalat',
    'dinh bảo đại': 'dalat',
    'datanla': 'dalat',
    'chợ đêm đà lạt': 'dalat',
    'đồi chè': 'dalat',
    'nhà thờ con gà': 'dalat',
    'hồ hoàn kiếm': 'hanoi',
    'văn miếu': 'hanoi',
    'lăng chủ tịch': 'hanoi',
    'hồ tây': 'hanoi',
    'chợ đồng xuân': 'hanoi',
    'dinh độc lập': 'hcm',
    'chợ bến thành': 'hcm',
    'đức bà': 'hcm',
    'bưu điện': 'hcm',
    'chợ lớn': 'hcm',
    'chứng tích chiến tranh': 'hcm',
    'tháp bà': 'nhatrang',
    'biển nha trang': 'nhatrang',
    'vinpearl': 'nhatrang',
    'chợ đầm': 'nhatrang',
    'hòn chồng': 'nhatrang',
    'làng chài': 'nhatrang',
    'hồ mây': 'vungtau',
    'bãi trước': 'vungtau',
    'bạch dinh': 'vungtau',
  };

  static List<String> candidates(PlanOption option, String? city) {
    final keys = <String>[];
    void add(String key) {
      if (!keys.contains(key)) keys.add(key);
    }

    for (final day in option.days) {
      for (final stop in day.stops) {
        final hit = _match('${stop.name} ${stop.address}');
        if (hit != null) add(hit);
      }
    }
    final cover = city == null ? null : DestinationCatalog.coverFor(city);
    if (cover != null) add(cover);
    add('palms');
    return keys;
  }

  static List<String> pick(List<PlanOption> options, String? city) {
    final used = <String>[];
    final out = <String>[];
    for (final option in options) {
      final list = candidates(option, city);
      final key = list.firstWhere((k) => !used.contains(k), orElse: () => list.first);
      used.add(key);
      out.add(key);
    }
    return out;
  }

  static String? _match(String text) {
    final lower = text.toLowerCase();
    for (final entry in _spotCovers.entries) {
      if (lower.contains(entry.key)) return entry.value;
    }
    return null;
  }
}
