import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Icon Phosphor cùng bộ với prototype (`spikes/design/icons.js`), vẽ từ font chép vào
/// `assets/fonts/phosphor/` (MIT). Chỉ nơi này biết font và mã ký tự (rule 03 luật 4).
/// Nét Regular cho mục thường, Fill cho mục đang chọn. Mã lấy từ phosphor_flutter 2.1.0.
abstract final class AppIcons {
  static const IconData navHome = IconData(0xe2c2, fontFamily: _regular);
  static const IconData navHomeFill = IconData(0xe2c2, fontFamily: _fill);
  static const IconData navExplore = IconData(0xe1c8, fontFamily: _regular);
  static const IconData navExploreFill = IconData(0xe1c8, fontFamily: _fill);
  static const IconData navSocial = IconData(0xe68e, fontFamily: _regular);
  static const IconData navSocialFill = IconData(0xe68e, fontFamily: _fill);
  static const IconData navMe = IconData(0xe4c2, fontFamily: _regular);
  static const IconData navMeFill = IconData(0xe4c2, fontFamily: _fill);

  /// Nút giữa của thanh đáy: máy ảnh, luôn nét Fill.
  static const IconData navCreate = IconData(0xe10e, fontFamily: _fill);

  /// Phương tiện của chặng ở cột trái RD-63 (TASK-052).
  static const IconData travelWalking = IconData(0xe73a, fontFamily: _regular);
  static const IconData travelMotorbike = IconData(0xe80a, fontFamily: _regular);
  static const IconData travelTaxi = IconData(0xe902, fontFamily: _regular);
  static const IconData travelCar = IconData(0xe112, fontFamily: _regular);
  static const IconData travelCoach = IconData(0xe106, fontFamily: _regular);
  static const IconData travelTrain = IconData(0xe496, fontFamily: _regular);
  static const IconData travelFerry = IconData(0xe786, fontFamily: _regular);
  static const IconData travelPlane = IconData(0xe002, fontFamily: _regular);

  /// Nút cộng nổi của RD-63.
  static const IconData plus = IconData(0xe3d4, fontFamily: _regular);

  /// Thông tin chuyến RD-31 và các tấm của màn.
  static const IconData path = IconData(0xe39c, fontFamily: _regular);
  static const IconData calendar = IconData(0xe10a, fontFamily: _regular);
  static const IconData coins = IconData(0xe78e, fontFamily: _regular);
  static const IconData users = IconData(0xe4d6, fontFamily: _regular);
  static const IconData heart = IconData(0xe2a8, fontFamily: _regular);
  static const IconData bus = IconData(0xe106, fontFamily: _regular);
  static const IconData mapPin = IconData(0xe316, fontFamily: _regular);
  static const IconData search = IconData(0xe30c, fontFamily: _regular);
  static const IconData close = IconData(0xe4f6, fontFamily: _regular);
  static const IconData caretRight = IconData(0xe13a, fontFamily: _regular);
  static const IconData caretLeft = IconData(0xe138, fontFamily: _regular);
  static const IconData warningFill = IconData(0xe4e2, fontFamily: _fill);
  static const IconData sparkle = IconData(0xe6a2, fontFamily: _fill);

  static const _regular = 'PhosphorRegular';
  static const _fill = 'PhosphorFill';

  /// Đưa giấy phép MIT của font vào trang Giấy phép của app. Gọi một lần lúc khởi động.
  static void registerLicense() {
    LicenseRegistry.addLicense(() async* {
      final text = await rootBundle.loadString('assets/fonts/phosphor/LICENSE.txt');
      yield LicenseEntryWithLineBreaks(const ['Phosphor Icons'], text);
    });
  }
}
