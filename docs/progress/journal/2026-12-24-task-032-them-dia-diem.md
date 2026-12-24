# 2026-12-24 · TASK-032 thêm địa điểm vào lịch, nối staging

Ghi nhận: Sang chốt "Thêm địa điểm … mỗi cái 1 worktree riêng" → viết lại TASK-032 theo backend staging, nhánh `app/feat/task-032`.

- Ghi nhận: Sang chốt "Theo đề xuất" (phiếu §11 Q1, Q2, Q4, Q6) → ẩn "chưa xác định ngày giờ"; chỗ ở xem được, chạm thì báo chưa đổi được; nhập tay và ghim hiện nút, chạm thì báo có ở bản sau; "Hoàn tác" để phiếu sửa lịch; phần thiếu ghi handoff. Không treo luật.
- Ghi nhận: Sang chốt "Duyệt đổi" (Type B, §11 Q3, Q5) → TC-01 đến TC-06, TC-10, TC-11, TC-14, TC-15 và ca "TC-08 (b)" của TASK-052 (`day_plan_artboard_test.dart`) thay bằng TC-17 đến TC-28 như phiếu §10; treo #3 theo `00-authority` §A cho đúng các ca này.
- Cùng câu chốt: tìm kiếm theo staging (bỏ dấu cả hai phía), sửa AC-LT-30.2 trong PRD; duyệt phiếu để commit spec và chấm độc lập trước khi code.
- Chấm độc lập TASK-032 24/12 (spec e28c783): NEEDS-FIX (còn đường thêm trùng sau khi hết giờ chờ, đọc lại lỗi chưa quy định, "Tìm gần đây" lộ sang tài khoản khác, tấm giờ lệch artboard).
- Ghi nhận: Sang chốt "Tách TASK-088" (phiếu §11 Q8) → mục "Chưa xếp giờ" chuyển sang TASK-088, làm sau TASK-032. Không treo luật.
- Chấm lần 2 24/12: TASK-088 PASS; TASK-032 NEEDS-FIX hẹp (đối chiếu lần lưu chưa rõ), đã sửa, chờ chấm lại. Còn chờ Sang: §11 Q9 (chip thời lượng thay nút tăng giảm, đổi TC-21).
- Ghi nhận: Sang chốt "Chip như bản vẽ" (Type B, §11 Q9) → "Ở lại bao lâu?" dùng chip theo artboard, đổi kỳ vọng TC-21 so với bản duyệt sáng 24/12; treo #3 theo `00-authority` §A cho đúng ca này.
- Ghi nhận: Sang chốt "Cho phép 9 giờ" (§11 Q10) → làm trọn trong một phiếu, có cả gõ để tìm; nới trần 8 giờ một phiếu cho riêng TASK-032.
- Bỏ nhánh hỏi "Bạn vẫn muốn thêm?" (đưa vào lúc sửa lần 2, chưa ai duyệt): gây mâu thuẫn trong luật đối chiếu; giới hạn còn lại ghi ở §11 A10.
- Chấm độc lập TASK-032 lần 4: PASS. Code trên nền `app/feat/task-026` (PR #74) và `app/fix/bug-024`.
- Thi công TASK-032: nút cộng → RD-63l → RD-18 → RD-63m, ghi bằng `PUT …/activities`, đối chiếu lần lưu chưa rõ; handoff §11 C chờ Sang duyệt.
- Ca ghi thử TC-28 chưa chạy: thiếu `STAGING_ID_TOKEN`, `STAGING_EDIT_TRIP_ID` (§11 A6).
- Kiểm 24/12: analyze sạch · 1199 test đạt, 27 bỏ qua · coverage toàn hệ 93.0% · build dev debug và check-android đạt. Chưa chạy `reviewer`, chưa thử trên máy thật.
- Review bản ee8dc54: REQUEST-CHANGES (thêm trùng khi mở lại tấm lúc đang đối chiếu; nơi đã thêm không được báo, AC-21; giờ mặc định khi ngày biến mất; thiếu test chặn gửi lại). Đã sửa, chờ review lại.
- Cách sửa: lần lưu đã thấy trong lịch giữ tới khi người dùng thấy câu báo; trong lúc đó bấm thêm lại đúng nơi (kể cả giờ khác, theo §6) thì báo chứ không gửi.
- Kiểm sau sửa: analyze sạch · 1212 test đạt, 27 bỏ qua · coverage toàn hệ 93.1% · build dev debug và check-android đạt.
- Review TASK-032 lần 2 (24e4ba4): APPROVE. 1212 test đạt, 27 bỏ qua. Chưa thử máy thật, chưa ghi thử lên staging.
- Giới hạn đã biết: nơi A đã vào lịch mà chưa kịp báo, thêm nơi B thành công thì câu báo của A bị bỏ (§6 luật 6); thêm lại A sau đó thì lịch có hai A. Dòng nơi có ghi "Đã có trong ngày {n}".
- Còn mở: snackbar "Chưa rõ …" không tự tắt và che nút cộng tới khi vuốt hoặc chạm "Tải lại".
- Ghi nhận: Sang chốt "ok cả 4" (24/12) → push và mở PR TASK-032; TASK-084, 085, BUG-025 mở khi duyệt xong; sửa lỗi quay lại lúc đang gửi Chọn (BUG-026); chuyển file giả sang `test/` sau khi các PR merge (B-16); thêm 11 điểm đến vào handoff.
