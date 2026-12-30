# HANDOFF backend · Tìm bạn bè gần đúng (RD-03)

> Trạng thái: Sang giao tạo issue 30/12/2026, đã gửi ở travel-backend #185. Hai điểm ở mục Đã chốt: Sang chốt 30/12/2026, đã ghi vào issue. Đối chiếu travel-backend `origin/main` `3d649f0` và `/v3/api-docs` của staging ngày 30/12/2026 với `community-api.md` v0.2. App đã có màn Tìm bạn bè (TASK-187), hiện chỉ tìm được khi gõ đủ tên người dùng.

## Staging chưa có

| Cần gì | Nguồn | App hiện khi thiếu |
|---|---|---|
| Tìm người theo một phần tên người dùng hoặc tên hiển thị, gõ không dấu được, trả nhiều người | Sang chốt 30/12/2026, kết quả "ra như facebook"; F-65, FR-KP-65 | Phải gõ đúng đủ tên người dùng, ra tối đa một người |

## Đề xuất

`GET /api/app/v1/community/profiles/search?q=&limit=&offset=`, trả `ProfileSummary[]` kèm `pagination` như `GET …/profiles/{accountId}/followers`.

| Điểm | Đề xuất |
|---|---|
| `q` | 2 đến 50 ký tự, bỏ "@" ở đầu, không phân biệt hoa thường và dấu |
| Thứ tự | Trùng nguyên tên người dùng, rồi bắt đầu bằng `q`, rồi có chứa `q`; người mình theo dõi và người theo dõi mình lên trước trong từng nhóm |
| Chặn | Không trả người đã chặn mình và người mình đã chặn (R-12.1, AC-KP-65.4) |
| Giới hạn lượt gọi | Có, để không dò được danh sách tài khoản; vượt thì `429 COMMON_RATE_LIMITED` |

## Đã chốt (Sang, 30/12/2026)

- Hồ sơ riêng tư không ra khi tìm theo tên hiển thị hay theo một phần tên người dùng, chỉ ra khi gõ đúng cả tên người dùng như hiện nay, vì hồ sơ mới mặc định riêng tư (AC-KP-68.4).
- Làm route riêng, không gộp vào API tìm tổng hợp (`search.md`, RD-04), để làm trước được.

## Việc phía app khi có API

- Màn Tìm bạn bè hiện nhiều dòng và tải trang tiếp; bỏ câu "Chưa tìm được theo tên hiển thị."
