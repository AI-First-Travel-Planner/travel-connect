# HANDOFF backend · Cài đặt và Quyền riêng tư (RD-39, RD-47)

> Trạng thái: **chờ Sang duyệt**. Đối chiếu OpenAPI staging `/v3/api-docs` ngày 25/12/2026. App đã ẩn các dòng dưới (Sang chốt 25/12; TASK-102, TASK-103), mở lại khi có API.

## Staging đã có, nối ở TASK-101 đến 103
Người đã chặn · hai công tắc `tripChanges`, `community` · đường dẫn chính sách và điều khoản.

## Staging chưa có

| # | Cần gì | Nguồn | Mức | App hiện khi thiếu |
|---|---|---|---|---|
| 1 | Gửi góp ý, báo lỗi (nháp `feedback.md` §2.1 `POST /feedback`) | FR-TK-15, F-15 | Should | Ẩn dòng |
| 2 | Bốn công tắc còn lại ở `/notification/settings`: `activityReminder`, `delayAndWeather`, `invitesAndRequests`, `messages` (`notification-api.md` §3.4 ghi thêm cùng tính năng) | FR-TK-12, F-12 | Should | Ẩn công tắc |
| 3 | Lời mời, yêu cầu vào chuyến và số đang chờ | F-45, F-76 | Should | Ẩn dòng |
| 4 | Ghi nhớ của La Cà: bật tắt, danh sách, xoá từng điều | FR-LT-38, F-38 | Could, cần CR | Ẩn mục ghi nhớ |
| 5 | Gửi đóng góp địa điểm, xem đóng góp của mình | F-82 (phía duyệt) | Could, cần CR | Ẩn dòng |

Không xin: mã giới thiệu (F-14) và hiện trang cá nhân trên Google (F-79), cả hai là Won't.

## Việc phía app khi có API
- Mỗi mục mở lại bằng phiếu mới, lấy giao diện cũ từ lịch sử git trước TASK-103.
- Công tắc ở mục 2 có sẵn chỗ: app hiện công tắc khi phản hồi có field tương ứng, cần thêm tên và câu phụ.
