# 30/12/2026 — La Cà chuyển động

Ghi nhận: Sang chốt "duyệt kiểu luôn sống động, code vào app đi" → La Cà cử động thay cho ảnh đứng yên, treo hard rule #1 (`00-authority` §A): không viết phiếu FRS, AC ghi ở đây. Treo câu "Chỉ lặp khi đang chờ AI, còn lại chạy một lần rồi đứng yên" của `MASTER.md` cho hai chỗ: nút La Cà nổi và hình mở đầu màn trợ lý.

Yêu cầu gốc: "tôi muốn mascot AI chuyển động được chứ không phải hình", rồi "có thể nhúng nhúng thêm". Bản chạy thử đã duyệt: `spikes/design/la-ca-chuyen-dong.html`, kiểu B.

## AC (EARS)

1. Khi nút La Cà nổi đang hiện, La Cà nhún liên tục (nhịp 1,4 giây), chớp mắt, động tai và cứ 7 giây vẫy tay một lượt; bong bóng chat không che sừng.
2. Khi chạm La Cà, La Cà bật lên rồi app mở RD-28; chạm liên tiếp chỉ mở một lần.
3. Khi chờ AI (tin "La Cà đang nghĩ", màn tối ưu lịch), La Cà nhún và đảo mắt tới khi có kết quả; ở tin "La Cà đang nghĩ", ba chấm nhấp nhô lần lượt.
4. Khi mở cuộc trò chuyện mới, hình La Cà kéo vali hoặc xem bản đồ nhún cùng nhịp.
5. Ở các chỗ khác dùng `AppMascot`, La Cà diễn một lượt theo tâm trạng rồi đứng yên; đổi tâm trạng thì diễn lại.
6. Khi máy bật giảm chuyển động, La Cà đứng yên và chạm vào thì mở RD-28 ngay. Khi màn bị màn khác che, chuyển động dừng.

## Cách làm

- `lib/core/widgets/mascot_pose.dart`: nhịp và biên độ từng khớp. `motion_clock.dart`: đồng hồ chuyển động, tự dừng khi màn bị che hoặc máy bật giảm chuyển động.
- `AppMascot` thêm `motion`: `once` (mặc định), `lively` (nút La Cà nổi), `waiting` (chờ AI). Tư thế chỉ có ảnh dùng `MascotBob`.
- Nút La Cà nổi đổi từ ảnh sang bản vẽ bằng mã nên sửa bản vẽ cho khớp `mascots.js`: khăn caro, viền tay nâu, nón lệch khi có lỗi. Hình đứng yên ở các màn dùng `AppMascot` cũng đổi theo.
- `test/flutter_test_config.dart` tắt phần lặp mãi để `pumpAndSettle` dừng được; test của chuyển động tự bật lại. Không thêm package.

## Còn lại

- Sửa dòng `Mascot` ở `MASTER.md` §4 và câu "Chỉ màn chờ AI được lặp hiệu ứng" ở §3.4 (travel-spec, PR riêng) theo quyết định này.
- Đo độ mượt và mức tốn pin bằng bản profile trên máy thật.

## Review

- Lần 1: REQUEST CHANGES, 7 mục. Đã sửa: trợ lý không mở đè khi đổi tab lúc La Cà đang bật; bong bóng nằm trọn trong vùng chạm; thêm test hình thật sự cử động, ba chấm, màn tối ưu lịch; khăn caro chỉ dựng một lần.
- Lần 2: APPROVE.

## Kiểm (31/12)

Ghi nhận: Sang chốt "khong can kiem cap nhat PR" → dừng kiểm giữa chừng, cập nhật PR với kết quả đang có.

- Phần chuyển động, nút La Cà, RD-28, RD-65: 94/94 qua, trước khi đưa nhánh lên `8807f594`.
- Test mọi màn có La Cà trên `8807f594`, chia 10 nhóm: nhóm 1 đến 3 qua (690 ca); nhóm 4 qua 374, đỏ 1; nhóm 5 dừng khi đã qua 261 ca, chưa có ca đỏ; nhóm 6 đến 10 chưa chạy.
- Ca đỏ chưa rõ nguyên nhân: `stay_choices_section_test.dart` TC-T166-6, không thấy "600.000 đ" sau Hoàn tác. Đỏ một lần lúc máy quá tải, chưa chạy lại được.
- `flutter analyze` không lỗi, chạy trước khi đưa nhánh lên `8807f594`, chưa chạy lại.
- Dashboard `--check`: mã 0 trên `8807f594`.
- Chưa gộp `main` mới, chưa chạy test toàn bộ và coverage, chưa thử trên máy thật.

Ghi nhận: Sang chốt "merge PR 315 đi" (31/12) → merge khi chưa chạy test toàn bộ và coverage, TC-T166-6 còn đỏ chưa rõ nguyên nhân; treo yêu cầu chạy test toàn bộ trước khi merge của rule 05 cho PR này.
