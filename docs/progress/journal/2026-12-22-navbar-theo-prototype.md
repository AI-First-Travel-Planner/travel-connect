# 22/12/2026 — Thanh điều hướng đáy theo artboard tổng hợp và prototype

Cỡ S: một widget (`lib/app/shell/app_bottom_nav.dart`) cùng một file seam icon, không chạm contract, không thêm màn.
Mẫu: `spikes/design/design-system/nav.js` (`navBar`, dùng chung cho artboard `spikes/design/index.html` và trang design system) và `nav.css`, `components.css` §`.bottomnav`. Thanh dưới của mockup đã làm ngày 14/12 (`2026-12-14-navbar.md`).

## Quyết định

Ghi nhận: Sang chốt nút giữa theo prototype (máy ảnh, không chữ, nhãn đọc màn hình "Tạo mới") → sửa giá trị kỳ vọng ở test BUG-015 (`test/app_bottom_nav_test.dart`) và `test/core/l10n/l10n_test.dart`: còn 4 nhãn hiện chữ, nút giữa đọc được "Tạo mới". Luật bị treo: hard rule #3, chỉ trong phần Sang nói ra (`00-authority` §A).

Câu chốt (trả lời câu hỏi trong phiên): "Theo prototype (Recommended)": nút máy ảnh, bỏ chữ, giữ nhãn đọc màn hình "Tạo mới"; sửa test BUG-015 và l10n theo lời anh.

Ghi nhận: Sang chốt thêm `phosphor_flutter` → ghim `2.1.0`, thêm dòng ở `docs/tech-stack-deps.md`. Luật bị treo: hard rule #5 (`00-authority` §C).

Câu chốt: "Thêm phosphor_flutter".

- License MIT (`LICENSE` trong pub cache: "Copyright (c) 2020-2021 Phosphor Icons"). Nhà xuất bản đã xác minh `phosphoricons.com`. Chỉ phụ thuộc `flutter`.
- Bảo trì: bản 2.1.0 là bản mới nhất, phát hành khoảng 2 năm trước (pub.dev chỉ ghi "2 years ago"). Gói chỉ chứa font icon nên ít rủi ro, nhưng ít được cập nhật.
- Import ở đúng một file seam: `lib/core/design_system/tokens/app_icons.dart` (rule 03 luật 4).
- **Không dùng được**: `flutter test` báo lỗi biên dịch `phosphor_icon_data.dart:5:32: The class 'IconData' can't be extended outside of its library because it's a final class` trên Flutter 3.47.9 đang ghim. Đã gỡ package (`flutter pub remove`), không thêm dòng vào `docs/tech-stack-deps.md`. File seam tạm dùng icon Material, chờ Sang chọn cách lấy icon Phosphor khác.
- Ghi nhận: Sang chốt "Chép font TTF" → chép `Phosphor.ttf` (đổi tên `Phosphor-Regular.ttf`) và `Phosphor-Fill.ttf` nguyên bản vào `assets/fonts/phosphor/`, kèm `LICENSE.txt`; khai `fonts:` trong pubspec; `AppIcons` dùng `IconData(mã, fontFamily)`; `AppIcons.registerLicense()` gọi trong `bootstrap()` để giấy phép hiện ở trang Giấy phép. Thêm một dòng vào `docs/tech-stack-deps.md`. Bản release cắt font chỉ còn glyph đang dùng (tree-shake icon).

## Đối chiếu prototype

Mở `spikes/design/index.html` ("Artboard Tổng hợp") trên server cục bộ, đọc style đã tính của `.bottomnav`: thanh 340×68 trong khung 360 (cách mép 10), đĩa 60 nhô 24, bóng đĩa `0 8px 18px -4px rgba(8,98,210,.55)`, bóng thanh `drop-shadow(0 8px 18px .16) drop-shadow(0 1px 2px .1)`, vệt chọn `#E6F0FD`. Code dùng đúng các số này. Ảnh chụp bản Flutter (font thật) đã soi: dáng thanh, khấc, icon Regular/Fill, vệt chọn đúng mẫu. Chưa thử trên máy thật.

## Test

- `test/app_bottom_nav_test.dart` viết lại theo AC 1–5. Hai test BUG-015 sửa theo câu chốt: nhãn còn 4, điểm lấy mẫu nền chuyển xuống dưới nút giữa, ở hàng chữ của 4 mục.
- Test thanh nổi lúc đầu đòi mép đúng bằng màu nền và bị đỏ, vì bóng của thanh (giống prototype) phủ nhẹ lên mép (lệch khoảng 8/255). Test này mới viết trong lượt, chưa ai duyệt. Assert sửa về đúng ý AC 1: mép không phải nền thanh, không lộ nền phía sau.
- `test/core/l10n/l10n_test.dart`: 4 nhãn chữ, `bySemanticsLabel('Tạo mới')`.
- `AppMetrics.bottomNav` từ 78 lên 112 (cả khối thanh nổi) để `me_screen`, `home_screen` chừa đủ đáy cuộn.

## AC (EARS)

1. Thanh đáy luôn nổi, cách mép trái, phải và đáy 10dp (đáy cộng thêm vùng cử chỉ của hệ thống), hai đầu bo 28dp, có khấc tròn ôm nút giữa.
2. Thanh đáy luôn hiện 4 mục có chữ: Trang chủ, Khám phá, Cộng đồng, Tài khoản, với icon Phosphor. Mục đang chọn dùng nét Fill, chữ đậm, màu primary và vệt nền `primaryContainer` 52×34. Mục khác dùng nét Regular.
3. Nút giữa luôn là đĩa tròn 60dp màu primary, nhô lên 24dp khỏi thanh, icon máy ảnh nét Fill màu trắng, không hiện chữ. Trình đọc màn hình đọc "Tạo mới" đúng một lần.
4. Khi người dùng chạm nút giữa, app gọi `onCreate` như trước (hành vi không đổi).
5. Ngay dưới nút giữa, ở hàng chữ của 4 mục, không lộ nội dung phía sau (giữ ý BUG-015): mép trên hàng chữ còn trong khấc nên là nền màn (lớp mờ đã đặc), như prototype; từ tâm hàng chữ xuống là nền thanh `surface`.

## Ngoài phạm vi lần này

Các hiệu ứng của prototype: cuộn xuống thì cất thanh, La Cà nhảy giữa các tab, icon cử động khi được chọn. Màu chữ `ink-700` chưa có token nên dùng `textSecondary`.

## Review

- Lần 1 (commit `20d2d08`): REQUEST CHANGES. AC 5 ghi "nền là `surface`" nhưng mép trên hàng chữ dưới đĩa còn trong khấc (khấc sâu khoảng 45dp), test chỉ lấy mẫu ở tâm hàng chữ nên không bắt được.
- Sửa theo hướng giữ hình prototype: viết lại AC 5; test BUG-015 lấy mẫu mép trên, tâm, mép dưới của hàng chữ, đòi gần màu nền màn hoặc nền thanh (lệch mỗi kênh tối đa 0.06), tâm phải đúng `surface`. Đã thử bỏ lớp mờ: test đỏ. Assert "khác `_backdrop`" lúc đầu không đỏ khi đột biến (bóng đĩa phủ lên màu phía sau) nên đổi sang so gần màu.
- Thêm test thanh lùi lên đúng bằng vùng cử chỉ (AC 1). Đã thử bỏ phần cộng `viewPadding`: test đỏ.
- Để sau: đáy cuộn của `me_screen.dart:73` và `home_screen.dart` chưa cộng vùng cử chỉ; trên máy dùng cử chỉ, mục cuối có thể nằm dưới thanh. Ngoài phạm vi commit này.
