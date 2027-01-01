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

  /// Khám phá và cộng đồng (RD-60, 09, 08, 10), tên theo bộ Phosphor.
  static const IconData heart = IconData(0xe2a8, fontFamily: _regular);
  static const IconData chatCircle = IconData(0xe168, fontFamily: _regular);
  static const IconData paperPlaneTilt = IconData(0xe398, fontFamily: _regular);
  static const IconData bookmarkSimple = IconData(0xe0ea, fontFamily: _regular);
  static const IconData dotsThree = IconData(0xe1fe, fontFamily: _regular);
  static const IconData mapTrifold = IconData(0xe31a, fontFamily: _regular);
  static const IconData magnifyingGlass = IconData(0xe30c, fontFamily: _regular);
  static const IconData info = IconData(0xe2ce, fontFamily: _regular);
  static const IconData eyeSlash = IconData(0xe224, fontFamily: _regular);
  static const IconData eye = IconData(0xe220, fontFamily: _regular);
  static const IconData userMinus = IconData(0xe4ce, fontFamily: _regular);
  static const IconData userPlus = IconData(0xe4d0, fontFamily: _regular);
  static const IconData flag = IconData(0xe244, fontFamily: _regular);
  static const IconData prohibit = IconData(0xe3de, fontFamily: _regular);
  static const IconData suitcase = IconData(0xe5ae, fontFamily: _regular);
  static const IconData check = IconData(0xe182, fontFamily: _regular);
  static const IconData copy = IconData(0xe1ca, fontFamily: _regular);
  static const IconData quotes = IconData(0xe660, fontFamily: _regular);
  static const IconData shareNetwork = IconData(0xe408, fontFamily: _regular);
  static const IconData x = IconData(0xe4f6, fontFamily: _regular);
  static const IconData arrowLeft = IconData(0xe058, fontFamily: _regular);

  /// "Xem chi tiết" ở tấm dưới bản đồ (TASK-143): liên kết ra.
  static const IconData arrowSquareOut = IconData(0xe5de, fontFamily: _regular);

  /// "Chỉ đường" ở tấm dưới bản đồ (TASK-143).
  static const IconData navigationArrow = IconData(0xeade, fontFamily: _regular);

  /// Ô ảnh không tải được ở dải ảnh của bản đồ (TASK-145).
  static const IconData image = IconData(0xe2ca, fontFamily: _regular);
  static const IconData caretRight = IconData(0xe13a, fontFamily: _regular);
  static const IconData star = IconData(0xe46a, fontFamily: _regular);
  static const IconData filmSlate = IconData(0xe8c2, fontFamily: _regular);
  static const IconData checkCircle = IconData(0xe184, fontFamily: _regular);
  static const IconData sparkle = IconData(0xe6a2, fontFamily: _regular);
  static const IconData bed = IconData(0xe0cc, fontFamily: _regular);
  static const IconData arrowsOut = IconData(0xe0a2, fontFamily: _regular);
  static const IconData minus = IconData(0xe32a, fontFamily: _regular);
  static const IconData forkKnife = IconData(0xe262, fontFamily: _regular);
  static const IconData umbrella = IconData(0xe684, fontFamily: _regular);
  static const IconData bank = IconData(0xe0b4, fontFamily: _regular);
  static const IconData shoppingBag = IconData(0xe416, fontFamily: _regular);
  static const IconData church = IconData(0xecea, fontFamily: _regular);
  static const IconData tree = IconData(0xe6da, fontFamily: _regular);
  static const IconData maskHappy = IconData(0xe9f4, fontFamily: _regular);

  /// Loại quán ăn và số điện thoại ở RD-06 (TASK-119 §6.1).
  static const IconData coffee = IconData(0xe1c2, fontFamily: _regular);
  static const IconData bowlSteam = IconData(0xe8e4, fontFamily: _regular);
  static const IconData fishSimple = IconData(0xe72a, fontFamily: _regular);
  static const IconData iceCream = IconData(0xe804, fontFamily: _regular);
  static const IconData beerStein = IconData(0xeb62, fontFamily: _regular);
  static const IconData phone = IconData(0xe3b8, fontFamily: _regular);

  static const IconData warning = IconData(0xe4e0, fontFamily: _regular);
  static const IconData heartFill = IconData(0xe2a8, fontFamily: _fill);
  static const IconData bookmarkSimpleFill = IconData(0xe0ea, fontFamily: _fill);
  static const IconData starFill = IconData(0xe46a, fontFamily: _fill);
  static const IconData sparkleFill = IconData(0xe6a2, fontFamily: _fill);

  /// Thông tin chuyến RD-31 và các tấm của màn.
  static const IconData path = IconData(0xe39c, fontFamily: _regular);
  static const IconData calendar = IconData(0xe10a, fontFamily: _regular);
  static const IconData clock = IconData(0xe19a, fontFamily: _regular);

  /// Nơi chưa xếp giờ (RD-63, RD-18, TASK-088).
  static const IconData hourglass = IconData(0xe2b2, fontFamily: _regular);
  static const IconData coins = IconData(0xe78e, fontFamily: _regular);
  static const IconData users = IconData(0xe4d6, fontFamily: _regular);
  static const IconData bus = IconData(0xe106, fontFamily: _regular);
  static const IconData mapPin = IconData(0xe316, fontFamily: _regular);
  static const IconData search = IconData(0xe30c, fontFamily: _regular);
  static const IconData close = IconData(0xe4f6, fontFamily: _regular);
  static const IconData caretDown = IconData(0xe136, fontFamily: _regular);
  static const IconData caretLeft = IconData(0xe138, fontFamily: _regular);
  static const IconData warningFill = IconData(0xe4e2, fontFamily: _fill);

  /// Quản lý chuyến đi RD-11d (TASK-163).
  static const IconData fileArrowDown = IconData(0xe232, fontFamily: _regular);
  static const IconData trash = IconData(0xe4a6, fontFamily: _regular);
  static const IconData signOut = IconData(0xe42a, fontFamily: _regular);

  /// Phim nhìn lại chuyến RD-15 (TASK-043).
  static const IconData play = IconData(0xe3d0, fontFamily: _regular);
  static const IconData pause = IconData(0xe39e, fontFamily: _regular);
  static const IconData arrowCounterClockwise = IconData(0xe038, fontFamily: _regular);
  static const IconData crosshair = IconData(0xe1d6, fontFamily: _regular);
  static const IconData sunFill = IconData(0xe472, fontFamily: _fill);
  static const IconData mapPinFill = IconData(0xe316, fontFamily: _fill);
  static const IconData slidersHorizontal = IconData(0xe434, fontFamily: _regular);
  static const IconData checkCircleFill = IconData(0xe184, fontFamily: _fill);

  /// Loại kết quả và nút ở RD-04.
  static const IconData arrowRight = IconData(0xe06c, fontFamily: _regular);
  static const IconData camera = IconData(0xe10e, fontFamily: _regular);
  static const IconData ticket = IconData(0xe490, fontFamily: _regular);
  static const IconData mapPinPlus = IconData(0xe314, fontFamily: _regular);

  /// Lớp Sự kiện và Bạn bè của bản đồ khám phá (RD-02, TASK-164).
  static const IconData confetti = IconData(0xe81a, fontFamily: _regular);
  static const IconData usersThree = IconData(0xe68e, fontFamily: _regular);

  /// Trò chuyện RD-03: tắt thông báo và nút nhắn tin mới.
  static const IconData moonFill = IconData(0xe330, fontFamily: _fill);
  static const IconData notePencil = IconData(0xe34c, fontFamily: _regular);

  /// Bộ lọc ảnh check-in Biển, Đà Lạt (RD-50).
  static const IconData waves = IconData(0xe6de, fontFamily: _regular);
  static const IconData mountains = IconData(0xe7ae, fontFamily: _regular);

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
