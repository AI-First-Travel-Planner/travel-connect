# 28/12/2026 · RD-60 tab "nơi đang ở" theo GPS (F-61)

`specs/` ghim `f04ec6b`. Chưa có code, chưa có phiếu.

## Vì sao tab ghi "Đà Nẵng"
- Tên tab là chuỗi cố định `exploreNearbyCity = "Đà Nẵng"` (`lib/core/l10n/arb/app_vi.arb:518`), được dùng ở `explore_screen.dart:82` và trong câu báo rỗng ở dòng 268.
- `remote_feed_repository.dart:22-24`: `FeedTab.nearby` trả `UnsupportedFailure`, không gọi mạng.
- App chưa có package vị trí. Contract `community-api.md` v0.1.3 §2.7 và travel-backend `origin/main` (`FeedTab.java`) chỉ có `for_you`, `following`.
- Yêu cầu: AC-KP-61.1 "bài trong 15 km, gần trước; chưa cho vị trí thì theo thành phố của chuyến đang đi hoặc thành phố đã chọn".

## Quyết định
Có ba cách được nêu: (1) lọc theo một thành phố bằng `destinationId` có sẵn, chưa dùng GPS; (2) ẩn tab; (3) làm GPS: mở ADR-AP vị trí và gửi handoff Backend xin bảng tin theo toạ độ.

Ghi nhận: Sang chốt "3" → soạn nháp ADR-AP-04 và handoff Backend. Không treo luật nào: package chưa thêm (hard rule #5 giữ nguyên, chờ duyệt ADR), contract chưa sửa (#6, cần CR).

## Đã làm
- `docs/progress/cr-drafts/ADR-AP-04-vi-tri-thiet-bi.md`: đề xuất `geolocator` 14.2.0 (MIT, Baseflow), chỉ quyền `ACCESS_COARSE_LOCATION`, lấy một lần lúc mở tab, không lưu và không log toạ độ, làm tròn 2 chữ số trước khi gửi. Không có vị trí thì dùng `for_you&destinationId` của chuyến đang đi.
- `docs/progress/cr-drafts/HANDOFF-backend-bang-tin-gan-ban.md`: `tab=nearby&lat&lng`, `FeedItem.distanceKm`, route `GET /place/areas/nearest`, cam kết không lưu và không log toạ độ.
- BLOCKERS B-28 (ADR), B-29 (Backend). Dashboard: `WAIT`, `JOBS` J26, dòng RD-60 ở `SCREENS`.

## Chốt lần hai
Ghi nhận: Sang chốt "duyệt geolocator, lấy cả chuyến chia sẻ, hiện nút Bật vị trí" → ADR-AP-04 sang `Accepted`; tab gồm cả chuyến chia sẻ (tính theo nơi gần nhất trong lịch); không có vị trí và không có chuyến đang đi thì hiện nút "Bật vị trí".
Luật bị treo:
- Hard rule #5 cho riêng `geolocator` `14.2.0` (`00-authority` §C): đã thêm dòng vào `docs/tech-stack-deps.md`, nêu license MIT và người bảo trì Baseflow. Package chưa thêm vào `pubspec.yaml`; thêm ở phiếu triển khai.
- Rule 08 luật 1 cho trạng thái nút "Bật vị trí" chưa có trên thiết kế: chủ dự án chốt tại chỗ.

Cập nhật: ADR, handoff (mục "Đã chốt"), B-28 đóng, B-29 ghi nội dung đã chốt, dashboard J26 "Cần viết phiếu".

## Đổi số
Bản nháp đầu ghi ADR-AP-02 và J23. Trên `main` của travel-spec, ADR-AP-02, 03 đã dùng (`bfe3db3`), J23 đã dùng ở dashboard, nên đổi thành **ADR-AP-04** và **J26**. Nhánh `app/docs/rd-60-vi-tri` tách từ `origin/main` `cf2f2ea`.

## Còn lại
1. ADR-AP-04 và CR-018 (nháp) ở PR travel-spec #188 (`f945b34`), chờ merge. Sau khi merge: ghim `specs/` mới.
2. Bình xem CR-018 phần contract; sau đó PR sửa `community-api.md` v0.1.4, `place-api.md`, mở issue travel-backend.
3. Phiếu triển khai cỡ L (`/task-write` → `/task-review`). Có thể làm bằng mock khi contract đã ghim (rule 09).
