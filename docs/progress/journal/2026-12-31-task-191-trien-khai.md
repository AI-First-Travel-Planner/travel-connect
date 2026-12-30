# TASK-191 — chọn nơi check-in, vị trí chính xác (RD-50 bước 2)

- Cỡ L (thêm quyền vị trí chính xác, đổi `AndroidManifest.xml`), phiếu PASS `/task-review` 31/12. Ghi nhận: Sang chốt 31/12 "đồng ý, merge #309 rồi làm TASK-191 đi": đồng ý nút "Tiếp" của TASK-190 chờ khi còn ảnh đang chuẩn bị, merge #309, làm phiếu này trước TASK-188.
- Vì làm trước TASK-188, `test/staging/community_checkin_staging_test.dart` được tạo mới ở đây; TASK-188 thêm ca vào tệp này.
- Làm: màn "Bạn đang ở đâu?" có nơi trong lịch hôm nay, nơi gần, tìm theo tên; xin vị trí khi bấm, nâng từ gần đúng lên chính xác; manifest và `check-android.sh` nhận `ACCESS_FINE_LOCATION`. Màn chưa có lối vào tới TASK-192. TC-49 đổi kỳ vọng theo §11 A1.
- Quyết định nhỏ: mức chính xác đọc bằng `forceLocationManager`, không qua dịch vụ của Google, vì dịch vụ này có thể tự bật hộp "Độ chính xác vị trí" (trái AC-T191-3). Cái giá: máy Android 11 trở xuống có thể chỉ dùng GPS, trong nhà dễ quá 10 giây và hiện "Chưa đọc được vị trí của bạn."
- Quyết định nhỏ: vị trí về sau khi đã tìm thì tìm lại một lần để có khoảng cách, giữ kết quả đang hiện; hộp quyền đóng cùng lúc app hiện lại thì chỉ tải gợi ý một lần.
- Kiểm: `flutter analyze` sạch; `flutter test` cho `test/features/checkin`, `test/core/{location,di}`, `test/android` và các test dùng vị trí hoặc `data_overrides`: SO_CA ca đạt; APK dev debug dựng được, `check-android.sh devDebug` đạt (TC-T191-21). Coverage chưa đo.
- Review lượt đầu: REQUEST CHANGES, không có điểm chặn. Đã sửa: bấm nơi lúc còn đọc vị trí thì đợi đọc xong (tối đa 10 giây) rồi mới sang bước 3; app hiện lại mà toạ độ đã quá 2 phút thì đọc lại êm (ngưỡng 2 phút tự chọn, phiếu không ghi); nghe cờ "cho dùng vị trí"; thêm ca hết phiên.
- Chưa làm: TC-T191-19 trên staging (cần token tài khoản thử); SP-56 trên máy thật, chạy khi TASK-192 mở lối vào. Hộp quyền ở RD-60, RD-47 có thêm lựa chọn "Chính xác" ngay từ bản kế tiếp, thử máy được mà không cần đợi TASK-192.
- Phát hành: bản có phiếu này mà chưa có TASK-192 không lên track production; khai "Vị trí chính xác" ở Data safety trước.
