# HANDOFF backend · Phần còn thiếu của check-in (RD-50)

> Trạng thái: Sang giao gửi Backend 31/12/2026, đã gửi ở travel-backend #191. Đối chiếu travel-backend `origin/main` `b84ed7e` và `/v3/api-docs` của staging ngày 31/12/2026 với `community-api.md` v0.3 §2.12. Phần đã có (gợi ý nơi, đăng, mở, sửa, xoá, danh sách theo người, lưu bài) app nối ở TASK-188 → 194, không cần làm thêm.

## Staging chưa có

| # | Cần gì | Nguồn | App hiện khi thiếu |
|---|---|---|---|
| 1 | Gắn, gỡ chuyến cho bài check-in; ảnh vào Kỷ niệm, chi phí vào Chi tiêu của chuyến | AC-KP-62.5, AC-CD-44.3, R-09.7; B-43 | Không có chip chuyến, không có "Ghi vào Chi tiêu" |
| 2 | Ảnh của nơi trong `PlaceSuggestion` | Thẻ nơi ở RD-50i, 50k có ảnh | Icon theo loại nơi |
| 3 | Check-in ở nơi ghim trên bản đồ hoặc tự gõ tên | Design RD-50 bước chọn nơi | Chỉ chọn được nơi có trong dữ liệu |
| 4 | Hoàn tác sau khi xoá bài | Design RD-50o | Hỏi xác nhận trước khi xoá |

Mục 1 là yêu cầu của PRD, cần trước. Mục 2 nhỏ, làm riêng được. Mục 3 và 4 Sang chốt làm ngày 31/12/2026; hai mục này mới có ở design, nên cần CR bổ sung PRD và contract trước khi code: CR-025 ở travel-spec, Sang chốt phương án 31/12/2026, chờ Bình xem. Chỗ nào khác nhau thì theo CR-025.

## 1. Gắn chuyến

Đặc tả đã có: [checkin.md](../../rd-spec/api-contracts/checkin.md) §2.1 (`suggestedTripId`), §2.2 quy tắc 5, §2.3 quy tắc 1 và 3, §2.4, §2.5 quy tắc 2, §3.1. Tên mã lỗi trong đó là bản nháp, đặt lại theo khuôn `COMMUNITY_*` của staging.

| Việc | Tóm tắt |
|---|---|
| Đăng kèm chuyến | `POST /community/posts` nhận thêm `tripId`, không bắt buộc |
| Gắn, gỡ sau khi đăng | `PUT`, `DELETE /community/posts/{postId}/trip`, đúng như `community-api.md` §1.2 đã ghi |
| Gợi ý sẵn chuyến | `place-suggestions` trả `suggestedTripId` khi đang đi một chuyến có điểm đến trùng nơi |
| `CheckIn` | Thêm chuyến đang gắn, `null` khi không gắn; chỉ tác giả thấy (đề xuất, vì người xem bài có thể không thuộc chuyến) |

Quy tắc chính: chỉ gắn chuyến đã bắt đầu, người gọi là chủ hoặc người sửa được; mỗi ảnh thành một mục Kỷ niệm; có `costVnd` thì tạo một khoản chi chỉ chia cho người đăng; gỡ chuyến hoặc xoá bài thì gỡ đúng ảnh và khoản chi do bài tạo (CQ-E07, chốt 17/12/2026).

**Phải có trước:** Kỷ niệm ([trip-manage.md](../../rd-spec/api-contracts/trip-manage.md) §2.9 → §2.12) và Chi tiêu ([expense.md](../../rd-spec/api-contracts/expense.md)). Hai phần này chưa có route nào trên staging và cũng đang chặn ba tab ở RD-63 (B-35). Chi tiêu còn mở "Ghi vào Chi tiêu" từ check-in (B-10).

## 2. Ảnh của nơi khi gợi ý

Thêm `coverPhoto` vào `PlaceSuggestion`, cùng kiểu và cùng nghĩa với `Place.coverPhoto` (`place-api.md` §3.7), `null` khi nơi chưa có ảnh. Chỉ thêm field. Staging cũng chưa nạp ảnh địa điểm (B-36, travel-backend #161), nên nạp xong mới thấy ảnh.

## 3. Nơi ghim hoặc tự gõ tên

Đặc tả RD và `community-api.md` §2.12 đều quy định chỉ nhận nơi có trong dữ liệu địa điểm. CR phải đổi quy định đó. Đề xuất:

- Bài mang tên tự gõ (tối đa 100 ký tự) thay cho `placeId`; tên là dữ liệu cá nhân, không ghi log.
- Toạ độ ghim chỉ dùng trong lời gọi để biết thành phố, không lưu, không ghi log.
- Bài như vậy không có "Đã xác thực", không chấm mặt đồ ăn. Bài ghim có thành phố thì tính vào thẻ thành phố, bài chỉ gõ tên thì không.

Lịch trình cũng cần nơi tự nhập (travel-backend #117, B-20); dùng chung được cách đặt tên field, không dùng chung chỗ lưu vì nơi tự thêm trong lịch xoá theo chuyến.

## 4. Hoàn tác xoá

`DELETE /community/posts/{postId}` xoá hẳn bài cùng bình luận, lượt thích, lượt lưu. App đăng lại bằng ảnh cũ thì được bài mới, mất các phần đó và mất dấu "Đã xác thực", nên không thay được Hoàn tác.
Đề xuất: `POST /community/posts/{postId}/restore` trong 5 phút sau khi xoá, trả lại nguyên bài. Trong khoảng đó không ai thấy bài.

## Cần chốt

1. Kỷ niệm và Chi tiêu làm đợt nào (Backend), vì mục 1 phụ thuộc hai phần này.
2. Mục 3, 4: Bình xem CR-025 (field có thể `null`, không lưu toạ độ, giữ bài đã xoá 5 phút).

Trong lúc chờ, app chỉ cho chọn nơi có trong dữ liệu và hỏi xác nhận trước khi xoá.

## Theo dõi riêng

Hàng chờ xử lý báo cáo bài viết thuộc contract quản trị, đang ở `ESC-006` và B-21. Cần xong hoặc có quyết định trước khi bản có đăng check-in lên Google Play.

## Việc phía app khi có API

- Mục 1: chip chuyến và công tắc "Ghi vào Chi tiêu" ở bước viết bài, "Gắn vào chuyến" và "Gỡ khỏi chuyến" ở menu bài của mình; viết phiếu mới.
- Mục 2: thay icon bằng ảnh ở thẻ nơi.
- Mục 3: thêm "Ghim bản đồ" và "Dùng “{chữ đã gõ}”" ở bước chọn nơi (RD-50g, 50h).
- Mục 4: snackbar "Đã xoá bài" có nút Hoàn tác, bỏ hộp hỏi trước khi xoá.
