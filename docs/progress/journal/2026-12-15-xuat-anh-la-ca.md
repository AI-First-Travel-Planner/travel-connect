# 2026-12-15 · chore/xuat-anh-la-ca · Xuất ảnh La Cà cho app

- Ghi nhận: **Sang chốt** "ok viết script xuất 12 ảnh PNG đi" ⇒ thêm `scripts/design/export-mascot.mjs`, xuất 12 ảnh PNG vào `assets/mascot/` (1x, `2.0x/`, `3.0x/`, nền trong suốt). Không thêm gói: script chạy `mascots.js` trong Node và chụp bằng Chrome chạy ngầm.
- 12 ảnh: `la_ca_{hi,think,happy,oops,sleep}` (cả người, 204×233dp), `la_ca_{vali,bando,chup,bien,pho,nui}` (204×213dp), `la_ca_dau` (48×48dp). Ảnh đứng yên, không có chuyển động.
- Chi tiết trang trí bị cắt ở mép (ghim ở `think`, chấm ở `happy`, cờ ở `nui`), giống hệt mockup: lỗi nằm ở viewBox trong `mascots.js`, không phải ở script.
- Ghi nhận: **Sang chốt** "commit đi và tạo nhánh tạo pr" ⇒ nhánh `chore/xuat-anh-la-ca` đi từ `main` (`mascots.js` trên `main` giống nhánh spike), PR riêng, không gộp vào PR #13.
- Chưa làm: khai báo `assets` trong `pubspec.yaml`, widget mascot trong `lib/core/design_system/` (cần MASTER có component mascot và task spec trước), thử trên máy thật.
