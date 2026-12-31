# 31/12/2026 · TASK-211 Thanh Tạo chuyến ở trò chuyện La Cà

- Ghi nhận: Sang chốt "chọn thanh trên ô nhập, viết phiếu rồi code luôn" → cách B của mockup `spikes/design/rd-28-tao-chuyen.html`; viết phiếu, chấm, làm mã trong cùng phiên, mã làm khi PR spec chưa merge (treo #1 phần spec đã vào `main`, #4).
- TASK-210 vào `main` lúc đang làm mockup, trùng phần lớn việc của thanh. Đã nêu lại, Sang chốt "Sửa câu gửi và vẫn làm thanh" → thanh là lối tắt cho người không muốn trả lời tiếp, lúc La Cà lỗi hoặc hết lượt; lấy phần La Cà đã gom, ẩn khi có nút "Xem lại thông tin chuyến". Câu gửi ở nhánh riêng `app/tweak/cau-gui-la-ca`.
- Khác mockup: nút mờ từ lúc bấm gửi tới khi La Cà trả lời, để không đổi luật tự mở RD-31 của TASK-210 (phiếu §11 A5).
- Nhánh đặt trên PR #322 (TASK-208) vì cùng sửa màn và controller La Cà; merge sau PR đó.
- `/task-review`: hai lượt NEEDS-FIX, đã sửa, PASS.
- Chưa chạy: SP-65 trên máy thật, thử với staging, test toàn bộ, coverage.
- Review mã (`2328d62c`): APPROVE, không lỗi chặn. Sửa thêm sau review, chưa review lại: tên nơi phải đứng trọn từ, tối đa 5 nơi, số có dấu phân nghìn, hai ca test chặt hơn.
- Kiểm: 1276 ca của La Cà, tạo chuyến, trò chuyện, `core/shared` và hai test khung app xanh trước lần sửa cuối; sau đó chạy lại ba file test đã đổi, 50 ca xanh. `flutter analyze` sạch. Build `app-dev-debug.apk` ở `2328d62c` được.
- Gộp `main` có BUG-047: vùng tin thấp đi thì tin được nâng lên, nên thanh hiện ra đẩy câu vừa hỏi khuất 44px. Viết ca tái hiện, đỏ; sửa bằng cách cho thanh nằm đè lên đáy vùng tin, cuối danh sách chừa khoảng cao bằng thanh. Mở, đóng bàn phím tin về đúng chỗ cũ. Chưa review lại, chưa thử máy thật.
- Ghim travel-spec `23063297` (PR #297 đã merge).
- Ghi nhận: Sang chốt "review lại e05c8ebf rồi merge 328 luôn" → review `b44fc80f`, `e05c8ebf`: APPROVE, không lỗi chặn; lỗi nhỏ ghi ở BUG-048. Merge khi chưa chạy test toàn bộ, chưa đo coverage, chưa thử máy thật; treo đoạn tạm của rule 05 cho PR này.
- Ghi nhận: Sang chốt "merge 327 luôn đi" → merge PR #327 cũng khi chưa chạy test toàn bộ, chưa đo coverage. `flutter analyze` chưa chạy lại trên bản #328 đã gộp `main`.
