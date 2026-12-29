# HANDOFF backend · Hồ sơ mặc định công khai (RD-08, RD-36)

> Trạng thái: **tạm gác 29/12/2026**. Đi theo công tắc ở RD-36f, không cần backend. Chỉ dùng lại nếu muốn mở mọi tài khoản một lượt · chưa tạo issue travel-backend.
> Quyết định: Sang chốt 29/12/2026 "mở công khai hết", journal `2026-12-29-ho-so-cong-khai.md`.
> Đối chiếu mã travel-backend `main` tại `bd9ec40`, chưa gọi staging.
> Đổi quy tắc đã ký: `community-api.md` §2, §2.1 (hồ sơ mới `private`), R-12.4, AC-KP-68.4 ⇒ cần CR và bump contract.

## Tóm tắt
Mọi tài khoản, cũ và mới, có `profileVisibility = public`. Không thêm route, field hay enum; `private` vẫn là giá trị hợp lệ.

## Vì sao cần backend
Hồ sơ `private` thì máy chủ trả `bio` và số đếm là `null`, danh sách chuyến và danh sách theo dõi là `403 COMMUNITY_PROFILE_PRIVATE`. App không có dữ liệu để hiện.

## Cần sửa

### 1. Tài khoản đã có dòng hồ sơ: migration mới
```sql
ALTER TABLE community_profile ALTER COLUMN profile_visibility SET DEFAULT 'public';
UPDATE community_profile SET profile_visibility = 'public' WHERE profile_visibility = 'private';
```
Lấy số kế tiếp sau `V40`, không sửa `V19`.

### 2. Tài khoản chưa có dòng hồ sơ: mặc định trong mã
Chỉ chạy migration thì nhóm này vẫn riêng tư. Đổi `PRIVATE` thành `PUBLIC` ở cả năm chỗ, nên gom về một hằng số:

| File (`community/`) | Dòng | Ảnh hưởng |
|---|---|---|
| `domain/CommunityProfile.java` | 13 | Xem hồ sơ |
| `application/CommunityProfileService.java` | 94 | Lưu hồ sơ lần đầu, không gửi `profileVisibility` |
| `application/CommunityFollowService.java` | 99 | Danh sách theo dõi |
| `application/CommunityFollowService.java` | 125 | `followerCount` khi bấm Theo dõi |
| `application/SharedTripQueryService.java` | 101 | Danh sách chuyến trên trang |

## Giữ nguyên
- Mức xem từng chuyến: chuyến Riêng tư hoặc Chỉ link không hiện trên trang người khác.
- Chặn hai chiều vẫn trả `404 COMMUNITY_PROFILE_NOT_FOUND`.
- Không trả email, ngày sinh, hồ sơ du lịch, vị trí.

## Cần biết trước khi duyệt
- Migration mở cả người đã tự chọn `private`. App chưa từng có chỗ chọn (TASK-016), nên chỉ có thể là người gọi thẳng API.
- App chưa có chỗ để người dùng chuyển lại riêng tư. Đề xuất thêm công tắc ở tấm Sửa hồ sơ (RD-36) trước khi phát hành Play; cần mockup và phiếu riêng.

## Backend xong khi
- [ ] Tài khoản cũ có dòng hồ sơ: người khác xem thấy `public`, đủ `bio` và số đếm.
- [ ] Tài khoản mới, chưa lưu hồ sơ: `public`; danh sách chuyến và danh sách theo dõi trả `200`.
- [ ] Lưu hồ sơ không gửi `profileVisibility`: giữ giá trị cũ, lần đầu là `public`.
- [ ] Gửi `profileVisibility = private`: vẫn ẩn như cũ.
- [ ] Chuyến Riêng tư, Chỉ link không lộ trên trang người khác.
- [ ] Test đang kỳ vọng mặc định `private` (`CommunityMyProfileIT`, `CommunityProfileViewIT`) sửa sau khi spec đổi.

## Việc ở spec và app
- travel-spec: CR, `community-api.md` bump phiên bản và changelog, `CASC-E`.
- travel-connect: `docs/rd-spec/PRD.md` AC-KP-68.4, `USERFLOW.md` R-12.4, `api-contracts/profile.md` §1.2, §3.
- App không phải đổi mã: đã đọc `public` và hiện đủ. Vẫn giữ `profileVisibility` vắng là riêng tư.
