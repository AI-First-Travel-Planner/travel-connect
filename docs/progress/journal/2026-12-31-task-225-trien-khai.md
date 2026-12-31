# TASK-225: bản đồ nhỏ có chấm vị trí ở bước chọn nơi check-in

- Cỡ L, phiếu PASS `/task-review`, Sang duyệt 31/12. Ghi nhận: Sang chốt 31/12 "merge #359 xong thì làm TASK-225 đi" (treo luật #4) và "CODE va PR luon cho anh khoi test local chi khi conflict thi moi sua thoi con lai anh test tren staging" (treo luật #2 và phần kiểm ở rule 05, rule 11: không viết test trước, không chạy test, không build trên máy, không qua lượt review riêng).
- Làm: bản đồ 144dp trên đầu danh sách, chấm và vòng sai số vẽ đè ở giữa (`LocationDot`), mức phóng theo sai số, dòng "Vị trí của bạn, sai số khoảng {x}", nút "Đọc lại vị trí", khung chờ lúc đọc lần đầu, câu xin quyền thêm phần Vietmap (§11 A1).
- Giữ bản đồ khi gõ tìm, cuộn, sang bước 3; chỉ dựng khi màn đang hiện trước mặt. Khung gợi ý bị ẩn chứ không gỡ khi đang tìm.
- Không gửi sai số cho máy chủ; `toString()` của `GeoPoint` vẫn không in số.
- Gộp `main` có TASK-222: `moveTo` nhận `MapCamera`, bản đồ nhỏ luôn để nghiêng 0, hướng 0. `dart analyze` sạch ở `lib/core/map`, `lib/core/location`, `lib/features/checkin`, `trip_recap`, `map`.
- Đổi kỳ vọng test cũ đúng §11 A1: câu xin quyền ở `checkin_place_screen_test.dart`.

## Còn nợ

- Chưa viết ca nào của TC-T225-1 đến 28; test cũ của `test/features/checkin`, `test/core/map`, `test/core/location` chưa chạy lại với mã này. Lần chạy cả bộ kế tiếp (lúc build giao, rule 05) có thể lộ ca đỏ.
- SP-70 trên máy thật, gồm số yêu cầu Vietmap mỗi lần mở (OQ-VM1). ADR-E05 S28: phải biết hạn mức Tilemap trước khi bản có phiếu này gửi nhóm thử.
- Trước khi lên Google Play: khai vị trí chính xác có thể tới Vietmap, và nêu trong chính sách quyền riêng tư (ADR-E05 S29).
