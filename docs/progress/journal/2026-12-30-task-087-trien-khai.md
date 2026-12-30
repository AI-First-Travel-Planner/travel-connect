# 2026-12-30 — TASK-087: danh sách chặng và nơi không định vị được ở RD-56

- Cỡ M, phiếu PASS 24/12, `specs/` ghim `b4c2efb`. Tấm dưới có tay nắm (chạm, kéo), danh sách nơi và chặng, mục "Không định vị được", khối ước tính và nguồn.
- Tấm mở luôn cao 60% màn, không co theo số dòng: đổi ngày thì bản đồ và `MapInsets` không nhảy. Phiếu ghi "tối đa 60%".
- Tay nắm thêm 24dp vào chiều cao tấm thu; vùng chạm 96 × 48dp, lấn xuống khoảng trống giữa hàng "{k}/{n} · Lịch trình".
- Không nơi nào có toạ độ: danh sách thay thẻ, tay nắm tắt. Giữ dòng "{k}/{n} · Lịch trình" ở đầu danh sách nên TC-25 của TASK-086 không đổi giá trị.
- Lỗi có sẵn, sửa luôn: hàng câu báo và nút "Xem dạng danh sách" tràn ngang từ cỡ chữ 130%; nay xếp dọc.
- Chạm nơi không có toạ độ ở giữa chuỗi (phiếu không nói): hiện thẻ của nơi đó, bản đồ đứng yên. Chọn ghim khi tấm đang mở: tấm giữ mức mở.
- Mục 12 của phiếu có `trip_map_controller.dart` nhưng không cần sửa: mức mở là trạng thái của màn. Ngoài mục 12 chỉ có journal, checklist, dashboard.
- Review lượt một (`b13e6a7..8bd692a`): REQUEST CHANGES. Đã sửa: đoạn có tuyến mà thiếu hết dữ liệu chặng từng để dòng trống, nay ghi "chưa xác định" ở từng phần; ngày không nơi nào có toạ độ, chạm nơi mở RD-57; thêm test thiếu giờ. TC-25 của TASK-086 còn tên "thẻ vẫn xem được" dù danh sách đã thay thẻ (FR-T087-5); file đó ngoài mục 12 nên chưa đổi tên.
- Còn lệch FR-T087-3: đoạn không tuyến mà chặng có thật nhưng rỗng cả phương tiện, phút, mét, tên nguồn thì chỉ ghi "Không có dữ liệu tuyến đường". Muốn phân biệt phải thêm cờ ở `trip_map.dart`, `trip_map_mapper.dart`, ngoài mục 12; chờ Sang chốt.
- Kiểm: `flutter test test/features/map test/core/l10n` 157 ca đạt (33 ca mới, trước khi code đỏ 32); `flutter analyze` sạch; build APK dev debug và `check-android.sh devDebug` đạt. Chưa đo coverage.
- Còn lại: SP-05 với staging, TalkBack, ảnh RD-56c và 56e trên máy thật (chưa có máy cắm).
