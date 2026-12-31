# Structure Rules — afp-app

> Cây thư mục chi tiết điền sau ADR-E01. Các ranh giới dưới đây không phụ thuộc stack.
> ⏳ Bảng feature là **đề xuất lúc dựng scaffold (23/10)** — Mobile TL xác nhận khi audit harness ở nhóm Nền; sau đó đổi = ADR-AP.
> Từ `trips` tới `chat`: ADR-AP-01 (Sang chốt 27/12/2026), cột cuối ghi mã F của `docs/rd-spec/FEATURE-LIST.md`.

## Feature-first

| Feature (thư mục) | Màn / luồng | FL |
|---|---|---|
| `auth` | Đăng ký, đăng nhập, Google, xác minh email, đặt lại mật khẩu | FL-01 |
| `profile` | Hồ sơ du lịch, xoá tài khoản | FL-02, 03 |
| `trip_create` | Nhập chuyến đi bắt buộc + tuỳ chọn | FL-04, 05 |
| `itinerary_options` | Chờ AI, so sánh ≤3 phương án, chi phí, phần "chưa gồm" | FL-07, 08, 10–13 |
| `itinerary` | Lưu, mở lại, sửa tay | FL-15, 16, 20 |
| `map` | Bản đồ, tuyến, thứ tự điểm đến | FL-17, 18 |
| `onboarding` | Hướng dẫn lần đầu | FL-36 |
| `trips` | Chuyến đi của tôi (RD-11) | F-40, 41 |
| `trip_export` | Xuất lịch trình (RD-16) | F-49, 50 |
| `explore` | Khám phá, bảng tin (RD-60) | F-61 |
| `post` | Bài đăng, bình luận (RD-09) | F-63 |
| `people` | Trang người khác (RD-08) | F-69 đến 71 |
| `shared_trip` | Chuyến được chia sẻ (RD-10) | F-64 |
| `place` | Chi tiết địa điểm (RD-06) | F-58 |
| `notifications` | Thông báo (RD-05) | F-76 |
| `search` | Tìm tổng hợp (RD-04) | F-65 |
| `event` | Sự kiện (RD-25) | F-67 |
| `checkin` | Check-in (RD-50) | F-62 |
| `contribution` | Đóng góp địa điểm (RD-42) | F-74 |
| `explore_map` | Bản đồ khám phá (RD-02) | F-66 |
| `chat` | Trò chuyện (RD-03) | F-72, 73 |
| `trip_recap` | Nhìn lại chuyến đi (RD-15), ADR-AP-05 | F-51 |
| `expense` | Chi tiêu của chuyến (RD-22), ADR-AP-01 sửa 31/12/2026 | F-54 |
| `trip_collab` | Đi cùng nhau (RD-13), ADR-AP-01 sửa 31/12/2026; vai trò, kho thành viên ở `core/shared/trip_members` | F-45 |
| `core` | Network client, lỗi, token, design system, l10n | — |

## Luật lớp (bắt buộc)

1. Mỗi feature chia **presentation → state → domain → data**; phụ thuộc một chiều, không import ngược.
2. **Chỉ tầng data gọi API**, qua client typed của `core`. View không gọi API, không parse JSON.
3. Feature không import nội bộ feature khác — dùng chung qua `core`.
4. Package ngoài import ở **đúng một file seam** trong `core` (vd bản đồ, đăng nhập Google) — đổi nhà cung cấp chỉ sửa một chỗ.
5. Chuỗi hiển thị qua l10n, không hardcode trong view.

## Thư mục ngoài mã nguồn

```
afp-app/
├── specs/afp-app/docs/specs/{PRD.md, architecture.md, TEST_PLAN.md, RELEASE-GOOGLE-PLAY.md, tasks/}
├── docs/progress/{BLOCKERS.md, DEPLOYS.md, bugs/, journal/}
├── spikes/
├── scripts/
└── sprints/
```
