# 2026-12-24 · TASK-085 · RD-62 chỉ dùng phương án máy chủ, xoá `MockPlanner`

- RD-62, RD-63e chỉ chạy lượt máy chủ; "Lên lịch lại" hỏi lại rồi gửi lượt mới, phương án cũ chỉ bỏ khi có `202`; xoá `mock_planner.dart`, B-12 đóng.
- Đỏ trước ở `eb998b7`: 19 test đỏ ở mức assertion; TC-08 chạy tạm trên tấm chọn cũ thấy không POST lượt mới cho chuyến A.
- Test cũ đổi đúng B1 đến B4; phần còn lại chỉ đổi phần dựng. `test/support/sample_plan.dart` so khớp bản cũ ở 192 ca trước khi xoá.
- Ngoài bảng TC: RD-63e vẫn bấm được "Lên lịch lại" lúc đang gửi Chọn nên RD-62 bỏ qua; TC-05 sửa finder (RD-63e có hai nút).
- Còn lại ngoài phiếu: `lib/` vẫn có `fake_*`, `core/mock` (bốn tệp `fake_*` không tệp nào trong `lib/` import).
- Kiểm: `analyze` sạch; 1220 xanh, 25 bỏ qua; coverage toàn hệ 92.7%, tạo chuyến đi 96.2%; bốn tệp ở §8 đạt 98.1% đến 100%; `check-android.sh devDebug` đạt.
- Chưa chạy: thử trên máy thật hoặc giả lập với staging. Handoff §13 (mục E) chờ Sang duyệt.
- Review TASK-085 (043237f): APPROVE. 1220 test đạt, 25 bỏ qua. Chưa thử máy thật hay staging.
- Còn mở, mức thấp: đang gửi Chọn mà bấm quay lại của máy rồi mở lại phương án thì "Lên lịch lại" vẫn gửi lượt mới; cùng gốc với lỗi quay lại ghi ở BUG-024. Đề xuất một BUG riêng chặn quay lại khi đang gửi.
- File giả còn trong `lib/` theo dõi ở B-16.

## Gộp TASK-032 (24/12)

- Test của TASK-032 còn dùng `MockPlanner` nên không biên dịch được. Đổi phần dựng sang `samplePlan`, giữ kỳ vọng các ca khác.
- Ghi nhận: Sang chốt "ok cả 2" → bỏ ca TC-27 "phương án giả cục bộ: mở tấm cũ, không gọi mạng" vì đường giả đã gỡ; treo #3 theo `00-authority` §A cho đúng ca này.
