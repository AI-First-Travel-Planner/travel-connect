import 'dart:ui';

/// Bảng màu minh hoạ nhân vật La Cà, chép từ `spikes/design/brand/mascot/mascots.js`.
///
/// Đây KHÔNG phải token thương hiệu: các giá trị giữ nguyên bản vẽ gốc và đều
/// chờ nhận diện chính thức (MASTER §3 ghi `⏳ chờ brand`). Khi có brand thì
/// thay giá trị ở đây, không rải mã màu trong widget.
abstract final class AppIllustration {
  // Bộ lông hươu (3 tông).
  static const mascotMat = [Color(0xFFFFE9B8), Color(0xFFFDC66C), Color(0xFFE59C40)]; // ⏳ chờ brand
  static const mascotDom = [Color(0xFFDDA066), Color(0xFFC47F42), Color(0xFF9C5C28)]; // ⏳ chờ brand
  static const mascotCream = [Color(0xFFFFFDF7), Color(0xFFFFF0DA), Color(0xFFF0D3AC)]; // ⏳ chờ brand
  static const mascotDark = [Color(0xFF70503F), Color(0xFF42281B), Color(0xFF26150D)]; // ⏳ chờ brand
  static const mascotRed = [Color(0xFFFF8A70), Color(0xFFE8533C), Color(0xFFB5301F)]; // ⏳ chờ brand
  static const mascotPink = [Color(0xFFFFD3C2), Color(0xFFF3AE96), Color(0xFFD98468)]; // ⏳ chờ brand
  static const mascotInk = Color(0xFF2A1710); // ⏳ chờ brand

  // Xe máy của La Cà ở phim RD-15 (TASK-222), theo bản xem thử. Thân xe dùng [scarf].
  static const bikeTyre = Color(0xFF17222F); // ⏳ chờ brand
  static const bikeHub = Color(0xFFB9C7D4); // ⏳ chờ brand
  static const bikeShine = Color(0xFF4E9BFF); // ⏳ chờ brand
  static const bikeFrame = Color(0xFF2B3B4D); // ⏳ chờ brand
  static const bikeLamp = Color(0xFFFFE58A); // ⏳ chờ brand

  // Chi tiết phụ.
  static const tail = Color(0xFFF0AE54); // ⏳ chờ brand
  static const shadow = Color(0xFF0B2E5E); // ⏳ chờ brand
  static const scarf = Color(0xFF0F6BE0); // ⏳ chờ brand
  static const scarfKnot = Color(0xFF0862D2); // ⏳ chờ brand
  static const hatBase = Color(0xFFA86405); // ⏳ chờ brand
  static const hatCap = [Color(0xFFFFE9A0), Color(0xFFFFC936), Color(0xFFE58E0B)]; // ⏳ chờ brand
  static const hatHighlight = Color(0xFFFFF0B8); // ⏳ chờ brand
  static const nose = Color(0xFFA66A42); // ⏳ chờ brand
  static const brow = Color(0xFF6E3512); // ⏳ chờ brand
  static const blush = Color(0xFFFF8A6B); // ⏳ chờ brand
  static const mouth = Color(0xFF4A1F18); // ⏳ chờ brand
  static const tongue = Color(0xFFFF8A7A); // ⏳ chờ brand
  static const irisTop = Color(0xFF1A1220); // ⏳ chờ brand
  static const irisBottom = Color(0xFF7A4B32); // ⏳ chờ brand
  static const neckShade = Color(0xFF7A3E12); // ⏳ chờ brand

  // Bản đồ Việt Nam (RD-36), chép từ `spikes/design/app.css` (.mp36, .sea36).
  static const mapSea = Color(0xFFDCEBFA); // ⏳ chờ brand
  static const mapLand = Color(0xFFF1F4F7); // ⏳ chờ brand
  static const mapLandLine = Color(0xFFCBD6E2); // ⏳ chờ brand
  static const mapVietnam = Color(0xFFCFE8D6); // ⏳ chờ brand
  static const mapVietnamLine = Color(0xFF8DBE9D); // ⏳ chờ brand
  static const mapSeaText = Color(0xFF064EA8); // ⏳ chờ brand (blue-700)

  // Màn chờ AI (RD-61), chép từ `specs/afp-design/app/prototype/rd-61.html`. Xanh đêm dùng [shadow].
  static const onPhoto = Color(0xFFFFFFFF); // ⏳ chờ brand
  static const routeStart = Color(0xFF2A7DE1); // ⏳ chờ brand (blue-500)
  static const routeFlow = Color(0xFF7FB2F2); // ⏳ chờ brand (blue-300)

  /// Nền thẻ phương án khi nơi đến chưa có ảnh: bình minh, ban ngày, hoàng hôn.
  static const planCards = [
    [Color(0xFF5E8FD6), Color(0xFFF7C9A8)], // ⏳ chờ brand
    [Color(0xFF0F6FDB), Color(0xFFCDE8FB)], // ⏳ chờ brand
    [Color(0xFF3B4C96), Color(0xFFFFB765)], // ⏳ chờ brand
  ];

  // RD-61, từ bình minh tới đêm, theo prototype. ⏳ chờ brand
  static const skies = [
    [Color(0xFF5E8FD6), Color(0xFFF7C9A8), Color(0xFFFFE3B8)],
    [Color(0xFF0F6FDB), Color(0xFF6FB6F5), Color(0xFFCDE8FB)],
    [Color(0xFF3B4C96), Color(0xFFD9727A), Color(0xFFFFB765)],
    [Color(0xFF071B3D), Color(0xFF143C78), Color(0xFF2F62A6)],
  ];
  static const hills = [
    [Color(0xFFB99BB0), Color(0xFF6F8494), Color(0xFF3C6467)],
    [Color(0xFF7FA8C9), Color(0xFF4F8A86), Color(0xFF2C6A56)],
    [Color(0xFF9A5F83), Color(0xFF5E4777), Color(0xFF33305C)],
    [Color(0xFF24508A), Color(0xFF17396A), Color(0xFF0C254A)],
  ];
  static const orbs = [Color(0xFFFFE08A), Color(0xFFFFE08A), Color(0xFFFFCF70), Color(0xFFF4F1DE)];
}
