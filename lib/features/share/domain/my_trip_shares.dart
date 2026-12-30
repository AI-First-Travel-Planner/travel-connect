import '../../../core/result/result.dart';
import 'trip_share.dart';

/// Mức ai xem được của mọi chuyến mình đang chia sẻ (`community-api.md` v0.2 §2.5, `GET …/me/shares`).
abstract interface class MyTripSharesRepository {
  /// Theo mã chuyến. Chuyến vắng mặt là Riêng tư; giá trị `null` là mức app chưa biết.
  Future<Result<Map<String, ShareLevel?>>> fetchLevels();
}
