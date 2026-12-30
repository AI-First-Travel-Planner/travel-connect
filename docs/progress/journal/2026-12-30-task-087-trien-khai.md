# 2026-12-30 — TASK-087: danh sách chặng và nơi không định vị được ở RD-56

- Cỡ M, phiếu PASS 24/12, `specs/` ghim `b4c2efb`. Tấm dưới có tay nắm (chạm, kéo), danh sách nơi và chặng, mục "Không định vị được", khối ước tính và nguồn.
- Tấm mở luôn cao 60% màn, không co theo số dòng: đổi ngày thì bản đồ và `MapInsets` không nhảy. Phiếu ghi "tối đa 60%".
- Tay nắm thêm 24dp vào chiều cao tấm thu; vùng chạm 96 × 48dp, lấn xuống khoảng trống giữa hàng "{k}/{n} · Lịch trình".
- Không nơi nào có toạ độ: danh sách thay thẻ, tay nắm tắt. Giữ dòng "{k}/{n} · Lịch trình" ở đầu danh sách nên TC-25 của TASK-086 không đổi giá trị.
- Lỗi có sẵn, sửa luôn: hàng câu báo và nút "Xem dạng danh sách" tràn ngang từ cỡ chữ 130%; nay xếp dọc.
- Chạm nơi không có toạ độ ở giữa chuỗi (phiếu không nói): hiện thẻ của nơi đó, bản đồ đứng yên. Chọn ghim khi tấm đang mở: tấm giữ mức mở.
- Mục 12 của phiếu có `trip_map_controller.dart` nhưng không cần sửa: mức mở là trạng thái của màn. Ngoài mục 12 chỉ có journal, checklist, dashboard.
- Review lượt một (`b13e6a7..8bd692a`): REQUEST CHANGES. Đã sửa: đoạn có tuyến mà thiếu hết dữ liệu chặng từng để dòng trống, nay ghi "chưa xác định" ở từng phần; ngày không nơi nào có toạ độ, chạm nơi mở RD-57; thêm test thiếu giờ. TC-25 của TASK-086 còn tên "thẻ vẫn xem được" dù danh sách đã thay thẻ (FR-T087-5); file đó ngoài mục 12 nên chưa đổi tên.
- Ghi nhận: Sang chốt "đồng ý, sửa thêm trip_map.dart và trip_map_mapper.dart" để đủ FR-T087-3. Treo giới hạn mục 12 của phiếu cho đúng hai file này. Thêm cờ `TripMapSegment.hasLeg`: đoạn không tuyến mà lịch có chặng rỗng cả phương tiện, phút, mét, tên nguồn vẫn hiện dòng "chưa xác định"; không đọc thêm field nào.
- Review lượt hai (`8bd692a..9964b57`, `7f82549..218bc41`): APPROVE. Góp ý cho spec: bảng FR-T087-3 chưa có ca "có tuyến mà lịch không có chặng"; app đang ghi "chưa xác định" ở từng phần.
- Kiểm sau khi gộp `main` (`d0687d3`) và thêm cờ: `flutter test test/features/map test/core/l10n` 162 ca đạt, 38 ca của phiếu này (mỗi lượt đều chạy thấy đỏ trước); `flutter analyze` sạch; build APK dev debug, `check-android.sh devDebug`, `build.mjs --check` đạt. Chưa đo coverage.
- Còn lại: SP-05 với staging, TalkBack, ảnh RD-56c và 56e trên máy thật (chưa có máy cắm).
- Đóng task: test toàn bộ kèm coverage tại máy trên `e68bc4b` 3834 ca đạt, 78 bỏ qua; coverage toàn hệ 94,3%, tạo chuyến đi 96,6%, hồ sơ và xoá tài khoản 95,7%. Sau đó `main` có thêm TASK-173, 176: đã gộp (`8029ea2`), chạy lại 162 ca bản đồ và chuỗi, `flutter analyze` sạch; test toàn bộ phải chạy lại trước khi merge (rule 05). Gỡ J41 (TASK-176 đã vào `main`) khỏi dashboard.
- Ghi nhận: Sang chốt "giữ cố định 60% màn, test xanh thì merge PR" (PR #258). Tấm danh sách không ôm theo nội dung như export RD-56c; lần sau vẽ lại export thì theo quyết định này. Luật bị treo: không có.
