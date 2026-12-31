/// Thứ tự điểm đến do máy chủ đề xuất (route-api v0.3 §2.2, §3.2). Hàm thuần, không gọi mạng.
library;

import '../../../core/models/models.dart';
import 'trip_draft_mapper.dart';
import 'trip_input.dart';

sealed class DestinationOrder {
  const DestinationOrder({this.inputLegMinutes});

  /// Số phút từng chặng của thứ tự đã gửi, chặng chưa có dữ liệu là `null`. Cả danh sách `null` là không có số nào.
  final List<int?>? inputLegMinutes;
}

/// `status = suggested`. Thứ tự đã tốt nhất thì [suggestedOrder] trùng thứ tự đã gửi.
final class SuggestedDestinationOrder extends DestinationOrder {
  const SuggestedDestinationOrder({
    required this.suggestedOrder,
    required this.inputMinutes,
    required this.suggestedMinutes,
    super.inputLegMinutes,
    this.suggestedLegMinutes,
  });

  /// `id` danh mục, là hoán vị của danh sách đã gửi.
  final List<String> suggestedOrder;
  final int inputMinutes;
  final int suggestedMinutes;

  /// Như [inputLegMinutes], theo [suggestedOrder].
  final List<int?>? suggestedLegMinutes;
}

/// `status = insufficient_data`: không có đề xuất, không có tổng; chặng nào có dữ liệu thì vẫn có số.
final class InsufficientDestinationOrder extends DestinationOrder {
  const InsufficientDestinationOrder({super.inputLegMinutes});
}

/// Khoá yêu cầu (§6 luật 1): `id` theo thứ tự và phương tiện. So theo giá trị để cùng khoá thì không gọi lại.
class DestinationOrderKey {
  DestinationOrderKey(List<String> destinationIds, this.intercityTransport)
    : destinationIds = List.unmodifiable(destinationIds);

  final List<String> destinationIds;
  final String intercityTransport;

  @override
  bool operator ==(Object other) =>
      other is DestinationOrderKey &&
      intercityTransport == other.intercityTransport &&
      destinationIds.length == other.destinationIds.length &&
      Iterable<int>.generate(destinationIds.length).every((i) => destinationIds[i] == other.destinationIds[i]);

  @override
  int get hashCode => Object.hash(Object.hashAll(destinationIds), intercityTransport);
}

/// Mã phương tiện giữa các thành phố của nháp. Chưa chọn thì tính theo ô tô cá nhân, chỉ cho lần gọi này:
/// không ghi vào nháp, không gửi khi lưu chuyến (§6 luật 13).
String orderTransport(Set<int> far) {
  for (var i = 0; i < farTransportCodes.length; i++) {
    if (far.contains(i)) return farTransportCodes[i];
  }
  return 'private_car';
}

/// Đổi danh sách nơi thành khoá yêu cầu; `null` là chưa đủ dữ liệu để gọi: ngoài 2 đến 5 nơi, có nơi không tra
/// được `id` trong [catalog], hoặc hai nơi ra cùng một `id` (§6 luật 10).
DestinationOrderKey? destinationOrderKey(List<Destination> places, String transport, List<Destination> catalog) {
  if (places.length < 2 || places.length > 5) return null;
  final ids = <String>[];
  for (final place in places) {
    final id = place.id ?? destinationIdByName(place.name, catalog);
    if (id == null || ids.contains(id)) return null;
    ids.add(id);
  }
  return DestinationOrderKey(ids, transport);
}
