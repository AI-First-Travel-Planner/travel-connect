# HANDOFF backend · Ghi chú, việc cần làm và Kỷ niệm của chuyến (RD-11, RD-63)

> Trạng thái: Sang duyệt 31/12/2026, đã gửi ở travel-backend #209. B-35. Phần dưới đường kẻ là nguyên văn issue lúc gửi. Câu 3 đã chốt 31/12: giữ ghi chú, bỏ tên người viết (bình luận ở #209).
> Tiêu đề: `(backend) Chuyến đi RD-11: ghi chú, việc cần làm; thêm ảnh, tiêu đề, lời kể ở Kỷ niệm` · nhãn `enhancement`

---

Kiểm OpenAPI staging `/v3/api-docs` và `travel-backend` `origin/main` `0e4e8de` ngày 31/12/2026: chưa có route nào cho ghi chú, việc cần làm của chuyến. Kỷ niệm mới có `GET /trip/trips/{tripId}/memories`, chỉ trả ảnh từ bài check-in đang gắn chuyến.

> Nguồn: F-43, F-44 · FR-CD-43, FR-CD-44 (Could, cần CR) · AC-CD-43.1, 43.2, AC-CD-44.1, 44.2 · R-07.4, R-08.7, R-09.7 · nháp [trip-manage.md](https://github.com/AI-First-Travel-Planner/travel-connect/blob/main/docs/rd-spec/api-contracts/trip-manage.md) §2.5 → §2.12, §3.3, §3.4 · [community-api.md](https://github.com/AI-First-Travel-Planner/travel-spec/blob/main/afp-ecosystem/api-contracts/community-api.md) v0.6 §1.2, §2.13, §3.17 · nối tiếp #191 mục 1.

## Tóm tắt
Màn chuyến đi (RD-63) có bốn tab. Lịch trình đã chạy, Chi tiêu đã có đủ route. Hai tab còn lại chưa đủ để app làm trọn: Ghi chú chưa có gì, Kỷ niệm xem được nhưng chưa thêm ảnh, chưa đặt tiêu đề, lời kể.

Hai phần không phụ thuộc nhau, xong phần nào thì lên phần đó. Phần dưới là đề xuất; điểm nào không làm được thì báo ở issue này trước khi ký contract.

## 1. Ghi chú và việc cần làm

Theo đúng `trip-manage.md` §2.5 → §2.8, §3.3:

| Route | Tóm tắt |
|---|---|
| `GET /trip/trips/{tripId}/notes` | Lọc `kind` (`note`, `todo`), `limit`, `offset`; mới nhất trước |
| `POST /trip/trips/{tripId}/notes` | `kind`, `text` 1 đến 1.000 ký tự; `Idempotency-Key`; tối đa 200 mục mỗi chuyến (CQ-D03) |
| `PATCH /trip/trips/{tripId}/notes/{noteId}` | `version` kèm `text` hoặc `done`; lệch `version` thì `409` |
| `DELETE /trip/trips/{tripId}/notes/{noteId}` | Xoá hẳn |

`done` là `null` khi `kind = note`. Đổi `kind` thì xoá rồi tạo lại.

## 2. Thêm vào Kỷ niệm

Theo `trip-manage.md` §2.10 → §2.12, sửa cho khớp `TripMemory` đã ký ở `community-api.md` v0.6:

| Route | Tóm tắt |
|---|---|
| `POST /trip/trips/{tripId}/memories` | `mediaId` (loại `trip_memory`, dịch vụ ảnh đã nhận loại này), `title` tối đa 100 ký tự, `story` tối đa 1.000 ký tự; `Idempotency-Key`; tối đa 100 ảnh mỗi chuyến (CQ-D03) |
| `PATCH /trip/trips/{tripId}/memories/{memoryId}` | `version` kèm `title`, `story`; `null` là xoá chữ. Dùng được cho cả ảnh từ bài check-in |
| `DELETE /trip/trips/{tripId}/memories/{memoryId}` | Ảnh tải thẳng: xoá, bỏ khỏi kho trong 7 ngày (CQ-D02). Ảnh từ bài check-in: chỉ gỡ khỏi Kỷ niệm, bài giữ nguyên |

`TripMemory` giữ mọi field của v0.6, chỉ thêm:

| Field | Đề xuất |
|---|---|
| `title`, `story` | `string` hoặc `null`. Ảnh từ bài check-in bắt đầu bằng `null`; không chép lời kể của bài sang, vì bài có thể là riêng tư |
| `version` | integer, tăng 1 mỗi lần sửa |
| `source` | Thêm giá trị `upload` |
| `visitedOn` | v0.6 ghi không bao giờ `null`. Ảnh tải thẳng dùng ngày thêm ảnh theo giờ Việt Nam để giữ nguyên kiểu; `placeName`, `checkInId` là `null` |

Hiện `TripMemoryService` tính Kỷ niệm lúc đọc và `id` chính là `mediaId`, chưa có chỗ lưu riêng. Sửa chữ và gỡ ảnh cần `id` không đổi giữa các lần đọc.

## Quy tắc cần giữ
- Trưởng nhóm, Người sửa: thêm, sửa, xoá. Người xem: chỉ xem, ghi thì `403 TRIP_NOT_EDITOR` (R-07.4, CQ-D04). Không phải thành viên: `404 TRIP_NOT_FOUND`.
- Ghi chú, việc cần làm, tiêu đề và lời kể ở Kỷ niệm không ra ở chuyến được chia sẻ, bản chép chuyến hay trang cá nhân (R-08.7).
- Nội dung ghi chú, tiêu đề, lời kể là dữ liệu cá nhân: không ghi log.
- Xoá chuyến thì xoá hết ghi chú và ảnh tải thẳng của chuyến.
- Không cần route hoàn tác. Design có nút "Hoàn tác" sau khi xoá: app chờ hết thời gian đó rồi mới gọi `DELETE`, như cách từ chối người xin vào chuyến (`collab-api.md` §2.14).

## Cần Backend trả lời
1. Trần 100 ảnh có tính ảnh từ bài check-in không. Đề xuất: chỉ tính ảnh tải thẳng, để đăng check-in không bị chặn vì Kỷ niệm đầy.
2. Đã gỡ một ảnh check-in khỏi Kỷ niệm rồi sửa bài thì ảnh đó có hiện lại không. Đề xuất: không, trừ khi gỡ chuyến rồi gắn lại.
3. Người viết xoá tài khoản mà chuyến vẫn còn. Đề xuất: ghi chú giữ lại với `createdBy = null` như khoản chi (`expense-api.md` §3.2); ảnh tải thẳng thì xoá như ảnh check-in (`community-api.md` §3.13).

## Backend xong khi
- [ ] Contract đã thêm ở `travel-spec` (CR, `registry.md`, `CASC-E`).
- [ ] Thêm, sửa, đánh dấu xong, xoá ghi chú được; gọi lại cùng `Idempotency-Key` không tạo trùng.
- [ ] Hai máy cùng sửa một ghi chú thì người lưu sau nhận `409`, không ghi đè.
- [ ] Thêm ảnh kèm tiêu đề, lời kể thì ảnh có trong Kỷ niệm cùng ảnh từ bài check-in; ảnh lưu không còn GPS.
- [ ] Gỡ ảnh check-in khỏi Kỷ niệm thì bài vẫn đủ ảnh.
- [ ] Người xem gọi route ghi thì bị từ chối; người ngoài chuyến nhận `404`.
- [ ] Chuyến được chia sẻ không trả ghi chú, tiêu đề, lời kể.

## Khi chưa có
Tab Kỷ niệm chỉ xem được ảnh từ bài check-in. Tab Ghi chú hiện trạng thái rỗng "Sắp có" và sẽ bị ẩn trước khi nộp Google Play nếu lúc đó chưa có route. Lên staging thì báo sha ở issue này để app đối chiếu và nối.
