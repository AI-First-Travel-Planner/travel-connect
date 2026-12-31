# 2026-12-31 · tweak · Ẩn dòng nguồn ảnh ở bài check-in

- Ghi nhận: Sang chốt 31/12/2026 "ở mấy cái bài đăng checkin bỏ nguồn ảnh", rồi "ẩn ở UI thôi" → chỉ sửa cách hiện ở app, không sửa dữ liệu staging hay script của backend. Cỡ S, treo hard rule #1, #2 theo rule 11.
- Nguồn của dòng này: 48 bài check-in mẫu trên staging (travel-backend `scripts/demo-data/load-check-ins.sql`) có đoạn cuối "Ảnh: {tác giả} ({giấy phép}), Wikimedia Commons." nằm trong `story`.

## AC
1. WHEN lời kể của bài check-in kết thúc bằng một đoạn riêng đúng dạng "Ảnh: {tác giả} ({giấy phép}), Wikimedia Commons.", THE app SHALL không hiện đoạn đó ở thẻ bài (RD-60, RD-08, RD-36) và ở RD-09.
2. THE app SHALL giữ nguyên phần lời kể phía trên, kể cả chữ đậm và xuống dòng, không để lại dòng trống ở cuối.
3. IF chữ "Ảnh:" hay "Wikimedia Commons" nằm giữa lời kể hoặc khác dạng trên, THEN THE app SHALL hiện nguyên văn.

## Ghi chú
- Ảnh CC BY, CC BY-SA vẫn phải ghi công. Tác giả và giấy phép của các ảnh này còn ở trang địa điểm (RD-06), mở được từ thẻ nơi trong bài.

## Kết quả
- Sửa ở `lib/core/shared/community/presentation/story_text.dart`, widget lời kể dùng chung của thẻ bài và RD-09.
- Đỏ trước: 2 ca ẩn nguồn ảnh trượt khi chưa sửa; 3 ca giữ nguyên chữ khác dạng đạt sẵn.
- Xanh sau: `flutter test test/core/shared/community test/features/post test/features/explore test/features/people` đạt 406 ca. `flutter analyze` không có cảnh báo.
- Chưa build APK, chưa xem trên máy thật. Bản staging 1.0.0+35 vẫn hiện dòng này tới bản build kế tiếp.
- Dashboard: gắn route mới `GET community/profiles/search` vào RD-03 (F-65, chưa có phiếu) vì lệnh kiểm báo thiếu; không thuộc việc này.
