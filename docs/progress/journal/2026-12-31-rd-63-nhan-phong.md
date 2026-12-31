# 2026-12-31 · RD-63: thẻ "Nhận phòng" trong dòng thời gian

Ghi nhận: Sang chốt 31/12/2026 "theo backend neu backend tra khong trong khung gio 14g-17g00 thi app lam" → giờ nhận phòng lấy theo Backend; Backend chưa trả giờ, hoặc trả giờ ngoài 14:00–17:00, thì app tự xếp. Treo hard rule #1 (cỡ S, AC ở đây) và rule 08 luật 1 (page spec sửa sau).

Cỡ S: một màn có sẵn, không chạm contract. 4 file mã, hơn ngưỡng cỡ S một file: `timeline_row.dart` chỉ thêm tham số để câu nhắc không bị cắt.

Ghi nhận: Sang chốt 31/12/2026 "dung y anh roi, merge PR 357 cho anh" → giữ AC-3 (ngày kín lịch 14:00–17:00 thì thẻ đứng sau các nơi buổi chiều, không ghi giờ) và merge PR #357.

Ghi nhận: Sang chốt 31/12/2026 "merge xong thi tao issue handoff cho backend" → PR #357 merge ở `47dd6472`, handoff gửi thành travel-backend issue #211.

## Căn cứ
- CR-016 §5.2, S3 (Sang xác nhận 29/12/2026): nhận phòng ở ngày đầu mỗi điểm đến có qua đêm, từ 14:00, dài 60 phút, kèm câu "giờ nhận phòng thường từ 14:00, hỏi lại khách sạn".
- `travel-backend` `896ee44`: `DayAnchors` có tính quãng nhận phòng nhưng sau cờ `PLANNER_DAY_SPREAD` (mặc định tắt), và `PlanPipeline.spreadDays` không giữ lại giờ đó. `itinerary-api.md` v0.19 ghi rõ contract chưa trả các quãng này.
- Vì vậy hiện app luôn tự xếp. Phần đọc giờ của Backend làm khi `Day.timeline` có trong contract (rule 09), handoff: `../cr-drafts/HANDOFF-backend-gio-nhan-phong.md`.

## AC
- AC-1: WHEN ngày là ngày đầu ở một điểm đến và có chỗ ở cho đêm đó THE SYSTEM SHALL hiện một thẻ "Nhận phòng · {tên chỗ ở}" trong dòng thời gian, kèm câu "Giờ nhận phòng thường từ 14:00, hỏi lại khách sạn". Dòng "Đêm" giữ nguyên. Ngày sau ở cùng điểm đến, ngày cuối, ngày chưa có chỗ ở thì không có thẻ này.
- AC-2: WHEN khung 14:00–17:00 còn khoảng trống từ 60 phút THE SYSTEM SHALL ghi giờ nhận phòng kèm "dự kiến": 14:00, hoặc đầu khoảng trống dài nhất nếu 14:00 đã bận; xong trước 17:00.
- AC-3: IF khung đó không còn 60 phút trống THEN THE SYSTEM SHALL đặt thẻ sau nơi cuối cùng bắt đầu trước 17:00, cột trái ghi "Nhận phòng", không ghi giờ.
- AC-4: WHERE ngày có quán cà phê THE SYSTEM SHALL xếp nhận phòng trước, giờ cà phê tính từ phần trống còn lại; hết chỗ thì cà phê không ghi giờ.
- AC-5: THE SYSTEM SHALL ghi quãng đường tới chỗ ở như chặng có quán (ước tính, dấu "~"); WHEN thẻ này là dòng cuối của ngày THE SYSTEM SHALL không ghi quãng đường ở dòng "Đêm", vì vẫn là chỗ đó.
- AC-6: WHILE lịch là chuyến cục bộ THE SYSTEM SHALL không hiện thẻ này. Thẻ không tính vào số hoạt động.

## Test
- Đỏ trước khi có mã: `stay_choices_section_test.dart` 58 đạt, 7 hỏng, đều vì chưa có thẻ "Nhận phòng".
- Lần chạy đầu sau khi có mã: 879 đạt, 5 hỏng.
  - 2 ca mới (màn 360, cỡ chữ 130%) là lỗi thật: câu nhắc bị cắt sau 2 dòng. Đã sửa ở `TimelineCard`.
  - 3 ca cũ (`TC-T166-10` hai biến thể, "quán trưa, tối nằm giữa các nơi…"): ngày dài thêm một thẻ nên dòng cuối nằm ngoài phần danh sách được dựng. Chỉ tăng chiều cao màn test của ba ca này, giá trị mong đợi giữ nguyên.
- Xanh sau khi gộp `main` `881c08fb`: 982 ca, lệnh `flutter test --no-pub test/features/itinerary test/features/itinerary_options test/itinerary_flow_test.dart test/features/map/trip_map_screen_test.dart test/features/trips/presentation/trip_manage_screen_test.dart`. Lượt này máy hết bộ nhớ ở `add_to_itinerary_sheet_test.dart` sau 917 ca đạt; chạy riêng file đó đạt đủ 65 ca còn lại.
- Trước khi merge, gộp `main` `71d9d5b7`: 1000 ca đạt trong một lượt, lệnh trên thêm `test/features/trip_create/home_pinned_trip_test.dart`. `dart analyze` toàn dự án không có cảnh báo.
- Ca AC-5 xanh sẵn khi chưa có mã nên đã siết lại; gỡ tạm đoạn mã tương ứng thì ca này đỏ.
- `dart analyze` toàn dự án: không có cảnh báo.
- Chưa build APK, chưa thử trên máy thật.
- Trước khi merge còn 2 ca đỏ ở `test/itinerary_flow_test.dart` (màn RD-11). Chạy file đó trên `main` sạch `4bf37f34` cũng đỏ đúng 2 ca này; bản gộp `main` trước PR #360 thì xanh. Không do việc này, cần sửa riêng.

## Để lại
- Ngày chuyển điểm đến tới muộn: contract không có giờ tới nơi, nên thẻ vẫn có thể ghi giờ sớm hơn giờ tới. Giờ ăn hiện nay cũng vậy. Đã hỏi trong handoff.
- Đọc giờ của Backend khi `Day.timeline` có trong contract (B-46).
- Page spec RD-63 ở travel-spec chưa có thẻ "Nhận phòng".
