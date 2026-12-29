# 29/12/2026 · RD-02 Bản đồ khám phá: chia phiếu, dữ liệu từng lớp

- Hiện trạng: `openExploreMap` (`lib/app/community_navigator.dart`) mở màn chờ RD-02. Chưa có phiếu, chưa có mã trong `lib/features/explore_map/`.
- `/v3/api-docs` staging ngày 29/12: có nơi theo điểm đến, danh mục điểm đến, lưu nơi, bảng tin lọc theo `destinationId`. Chưa có `discover/map/pins`, sự kiện, tour, check-in. Danh mục điểm đến không có toạ độ.
- Nền có sẵn trên `main`: seam bản đồ Vietmap (`lib/core/map/`), lưu nơi (`lib/core/shared/saved/`), RD-06. Nền vị trí (TASK-160) mới có phiếu, chưa code.

Ghi nhận: Sang chốt "4 phiếu theo lát dọc" → thay hai phiếu 133, 134 của kế hoạch 27/12 bằng chain CH-133-ban-do-kham-pha:

| Phiếu | Nội dung |
|---|---|
| TASK-133 | Khung bản đồ, lớp Đề xuất, Tham quan, Ăn uống, ghim, mở RD-06 |
| TASK-134 | Đổi thành phố, lưu nơi, thẻ Đang đi, lên lịch với AI |
| TASK-164 | Lớp Bạn bè, Lịch trình, Sự kiện, Tour & vé |
| TASK-165 | Tìm ở khu vực này, về vị trí của tôi, xếp Gần đây (sau TASK-160) |

Ghi nhận: Sang chốt "Danh sách thật, chưa có ghim" → lớp Bạn bè và Lịch trình đọc `GET /community/feed` theo điểm đến, chưa có ghim. Ghim và check-in ghi handoff cho Backend.

Ghi nhận: Sang chốt "Cả hai dùng dữ liệu mẫu" → lớp Sự kiện và Tour & vé chạy dữ liệu mẫu ở dev và staging, prod ẩn hai lớp. Đổi lại chốt CQ-E20 ngày 17/12 (không đưa tour lên bản đồ); PRD v0.9 đang ghi 7 lớp nên không phải sửa, `discover-map.md` còn ghi 6 lớp. Treo quy ước không giả, mock trong `lib/` cho hai lớp này, theo ngoại lệ 27/12.

## Viết phiếu và chấm

- Bốn phiếu ở travel-spec, nhánh `app/spec/task-133-rd-02-ban-do` (PR #210). Số 163 đã thuộc phiếu RD-11d nên dùng 164, 165; smoke là SP-31.
- `/task-review` lượt một: TASK-133, 134 NEEDS-FIX; TASK-164, 165 BLOCKED (thiếu file ở §12). Lượt hai: cả bốn PASS về nội dung, lỗi nhẹ đã sửa sau đó.
- Chưa làm: handoff Backend cho ghim theo khung bản đồ, check-in, sự kiện, tour có toạ độ.

Ghi nhận: Sang chốt "duyệt, commit rồi mở hai PR, giữ nút vị trí" → duyệt bốn phiếu; giữ nút "Về vị trí của tôi" ở TASK-165 dù Vietmap có thể biết vùng người dùng đang đứng qua ô bản đồ được tải. ADR-AP-04 thêm RD-02, dòng Data safety ở `RELEASE-GOOGLE-PLAY.md` sửa trong PR #210. Không treo luật nào.

- Việc kế: PR #210 merge thì ghim submodule `specs/`, rồi `/implement-task TASK-133`.

Ghi nhận: Sang chốt "merge #210, TASK-133 tạm dùng khung biểu tượng" → #210 đã vào `main`; phần khung biểu tượng ở travel-spec #211. Thẻ nơi chưa đọc `coverPhoto` tới khi TASK-138 có chỗ ghi công ảnh ở RD-06. Không treo luật nào.

## TASK-133 triển khai

- Nhánh `app/feat/task-133`. `test(TASK-133)` đỏ trước (`fbc78424`: chưa có `features/explore_map`, `MapPin.icon`).
- Seam bản đồ: ghim có biểu tượng và tên, ẩn tên đè nhau, chạm chọn ghim gần nhất, ghim cuối nảy trong 300 ms. Ghim đánh số của RD-56 giữ nguyên.
- Mục đầu danh mục điểm đến là thành phố mở sẵn; đổi thành phố ở TASK-134.
- Kiểm tại `0a3327a1`: `flutter analyze` sạch; 3.023 test đạt, 63 ca staging bỏ qua (không token); độ phủ 93,7%; build dev debug và `check-android.sh devDebug` đạt.
- Review lần một (`0a3327a1`): REQUEST CHANGES. Ghim chặn kéo bản đồ, test khung xương kiểm sai chỗ, ghim hiện ở chỗ cũ, tên thành phố bị cắt, thiếu test canh khung, J21 cũ. Đã sửa ở `826993af`.
- Review lần hai (`826993af`): APPROVE phần mã.
- Để TASK-134: thẻ bấm được ở đầu tấm dưới phải nằm ngoài dải 20dp mà tay nắm nhận chạm (`explore_map_sheet.dart`, `_contentTop`).
- Chưa kiểm: gọi staging có token; máy thật với Vietmap, nhất là kéo và phóng hai ngón từ trên ghim (SP-31).
- Gộp `origin/main` (`b823c846`) và ghim travel-spec `6839f51` ở `cb60cd11`: năm xung đột đều là hai bên cùng thêm dòng, giữ cả hai. Dòng J21 trên `main` bị một lần gộp khác trả về bản cũ, đã lấy lại.
- Kiểm tại `cb60cd11`: `flutter analyze` sạch; `flutter test test/features/explore_map test/core/map test/features/map test/features/explore test/app/sample_overrides_test.dart` 274 ca đạt; ca staging không token đạt, ca có token bỏ qua; `build.mjs --check` thoát mã 0; build dev debug và `check-android.sh devDebug` đạt.
- TASK-138 đã vào `main` nên RD-06 có chỗ ghi công ảnh: bật ảnh bìa ở thẻ RD-02 là việc riêng, chờ Sang chốt làm lúc nào.

Ghi nhận: Sang chốt "chạy toàn bộ test rồi merge #216, bật ảnh bìa cùng TASK-134" → chạy cả bộ kèm coverage trên commit cuối đã gộp `main`, xanh thì merge #216; phiếu TASK-134 thêm ảnh bìa ở thẻ nơi. Staging chưa có ảnh địa điểm (B-36) nên trước mắt thẻ vẫn hiện khung biểu tượng. Không treo luật nào.

Bổ sung cho lời chốt trên: gộp ảnh bìa làm phiếu TASK-134 có 7 FR, hơn trần 6 của `/task-write`. Suy ra từ lời chốt gộp, chưa hỏi Sang riêng về trần.

## TASK-134 triển khai

- Nhánh `app/feat/task-134` tách từ `app/feat/task-133` lúc #216 chưa merge, sau đó đã gộp `main` có #216. Phiếu bổ sung ở travel-spec #220, Sang merge ngày 29/12; `specs/` ghim `6027a09`.
- `/task-review` phần ảnh bìa: lượt một BLOCKED (25 file, luật ảnh thiếu `width`, `height`), lượt hai PASS. Test đỏ và phần đọc ảnh viết trước lượt hai; đối chiếu lại thì khớp phiếu.
- `test(TASK-134)` đỏ trước (`a08b6741`). Hai test cũ của TASK-133 thêm bước cuộn vì thẻ mới đẩy dải "Nổi bật" xuống; giá trị kỳ vọng giữ nguyên.
- Khác export: thẻ đầu lớp Đề xuất lùi 20dp để tay nắm không che mép thẻ. Nền thẻ AI pha từ `AppColors.ai` vì app chưa có token `color.ai-container`.
- Chưa kiểm: gọi staging có token, máy thật (SP-31), ảnh thật (B-36).
- Review lần một (`ac0b3091`): REQUEST CHANGES. Thiếu test ảnh tải xong và nút khoá khi đang gửi; chạm đúp báo "Đã bỏ lưu." sai; danh sách chuyến đang tải lại bị coi là lỗi; đổi thành phố lúc lớp rỗng thì bản đồ đứng ở chỗ cũ. Đã sửa, mỗi điểm có test.
- Để việc riêng: Hoàn tác lưu mà lỗi sau khi rời màn thì không báo, giống nhau ở RD-02 và RD-06.
- Review lần hai (`04802de4`): APPROVE, hai lỗi nhẹ về canh khung (lớp tải lỗi, bản đồ dựng lại khi đổi sáng tối) đã sửa sau đó, mỗi điểm có test.
- Kiểm: `flutter analyze` sạch; `flutter test test/features/explore_map test/features/trip_create/home_prompt_test.dart` 60 ca đạt trên mã cuối; `test/features/trip_create`, `test/app` và các phần dùng chung cổng điều hướng 952 ca đạt ở bản gộp `main` (`c059083e`); build dev debug và `check-android.sh devDebug` đạt.
