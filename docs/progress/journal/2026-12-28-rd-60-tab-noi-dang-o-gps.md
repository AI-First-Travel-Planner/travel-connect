# 28/12/2026 · RD-60 tab "nơi đang ở" theo GPS (F-61)

`specs/` ghim `faced10` (lúc mở; nay `b741705`, xem "Sau merge"). Chưa có code, chưa có phiếu.

## Vì sao tab ghi "Đà Nẵng"
- Tên tab là chuỗi cố định `exploreNearbyCity = "Đà Nẵng"` (`lib/core/l10n/arb/app_vi.arb:526`), được dùng ở `explore_screen.dart:82` và trong câu báo rỗng ở dòng 268.
- `remote_feed_repository.dart:22-24`: `FeedTab.nearby` trả `UnsupportedFailure`, không gọi mạng.
- App chưa có package vị trí. Contract `community-api.md` v0.1.3 §2.7 và travel-backend `origin/main` (`FeedTab.java`) chỉ có `for_you`, `following`.
- Yêu cầu: AC-KP-61.1 "bài trong 15 km, gần trước; chưa cho vị trí thì theo thành phố của chuyến đang đi hoặc thành phố đã chọn".

## Quyết định
Có ba cách được nêu: (1) lọc theo một thành phố bằng `destinationId` có sẵn, chưa dùng GPS; (2) ẩn tab; (3) làm GPS: mở ADR-AP vị trí và gửi handoff Backend xin bảng tin theo toạ độ.

Ghi nhận: Sang chốt "3" → soạn nháp ADR-AP-04 và handoff Backend. Không treo luật nào: package chưa thêm (hard rule #5 giữ nguyên, chờ duyệt ADR), contract chưa sửa (#6, cần CR).

## Đã làm (bản nháp đầu, đã đổi ở mục Review)
- `docs/progress/cr-drafts/ADR-AP-04-vi-tri-thiet-bi.md`: đề xuất `geolocator` 14.2.0 (MIT, Baseflow), chỉ quyền `ACCESS_COARSE_LOCATION`, lấy một lần lúc mở tab, không lưu và không log toạ độ, làm tròn 2 chữ số trước khi gửi. Không có vị trí thì dùng `for_you&destinationId` của chuyến đang đi.
- `docs/progress/cr-drafts/HANDOFF-backend-bang-tin-gan-ban.md`: `tab=nearby&lat&lng`, `FeedItem.distanceKm`, route tên nơi đang ở, cam kết không lưu và không log toạ độ.
- BLOCKERS B-28 (ADR), B-29 (Backend). Dashboard: `WAIT`, `JOBS` J26, dòng RD-60 ở `SCREENS`.

## Chốt lần hai
Ghi nhận: Sang chốt "duyệt geolocator, lấy cả chuyến chia sẻ, hiện nút Bật vị trí" → ADR-AP-04 sang `Accepted`; tab gồm cả chuyến chia sẻ (tính theo nơi gần nhất trong lịch); không có vị trí và không có chuyến đang đi thì hiện nút "Bật vị trí".
Luật bị treo:
- Hard rule #5 cho riêng `geolocator` `14.2.0` (`00-authority` §C): đã thêm dòng vào `docs/tech-stack-deps.md`, nêu license MIT và người bảo trì Baseflow. Package chưa thêm vào `pubspec.yaml`; thêm ở phiếu triển khai.
- Rule 08 luật 1 cho trạng thái nút "Bật vị trí" chưa có trên thiết kế: chủ dự án chốt tại chỗ.

Cập nhật: ADR, handoff (mục "Đã chốt"), B-28 đóng, B-29 ghi nội dung đã chốt, dashboard J26 "Cần viết phiếu".

## Đổi số
Bản nháp đầu ghi ADR-AP-02 và J23. Trên `main` của travel-spec, ADR-AP-02, 03 đã dùng (`bfe3db3`), J23 đã dùng ở dashboard, nên đổi thành **ADR-AP-04** và **J26**. Nhánh `app/docs/rd-60-vi-tri` tách từ `origin/main` `cf2f2ea`.

## Review hai PR (28/12)
- travel-connect #178: REQUEST CHANGES, không có lỗi chặn. Sửa: sha spec `faced10`; số dòng trích dẫn; ADR dùng lại `LaunchStore.locationOn`, nêu công tắc "Báo trễ khi không mở ứng dụng" trái AC-TK-10.3; RD-02j đã có thiết kế; handoff bỏ đường lui về NFR-02; `distanceMeters` integer như `place-api` §3.6; chữ trên màn chốt ở phiếu; khoảng cách không hiện trên thẻ chuyến; rút dòng BLOCKERS; ô camera ở `tech-stack-deps`.
- travel-spec #188: REQUEST CHANGES, hai lỗi chặn: ADR-AP-04 trái ADR-E10 (cấm `COARSE`) và trái TASK-035 (đã gật `geolocator` với `FINE`, seam `geolocator_location_service.dart`). Sửa ở #188: thêm "Sửa 28/12/2026" vào ADR-E10, ADR-AP-04 dùng chung seam, luồng quyền chỉ khi bấm, route tên nơi sang `trip-api`, nấc L2 và Delta.

Ghi nhận: Sang chọn "Chung seam, RD-60 gần đúng (Recommended)" → một seam theo TASK-035; RD-60 đọc mức gần đúng; RD-66 giữ `FINE`; ADR-E10 mở `COARSE` ngay, `FINE` khi làm TASK-035. Không treo thêm luật; ADR-E10 sửa qua PR travel-spec (#6 giữ nguyên).

## Review lại (28/12)
- #188 trên `fc17c21`: REQUEST CHANGES, không chặn. Nên sửa N1: câu cấm "service vị trí chạy nền" ở ADR-E10 có thể chặn chính `geolocator_android` (tự khai `GeolocatorLocationService`, chưa đo). Nhỏ: Data safety "không chia sẻ" đổi khi TASK-035 lên; seam cần tham số độ chính xác; điều kiện hiện nút; câu bối cảnh ADR-E10; chọn điểm đến khi chuyến nhiều thành phố.
- #178 trên `1852bab`: REQUEST CHANGES, không chặn. Nên sửa: mục "Còn lại" ghi sai contract. Nhỏ: route tên nơi trả `Destination`; bật `locationOn` khi được cấp quyền; Hệ quả liệt kê manifest, `check-android.sh`.

Ghi nhận: Sang chốt "gỡ service bằng tools:node remove, sửa hết rồi push lại hai PR" → app gỡ `GeolocatorLocationService` bằng `tools:node="remove"`, CI fail nếu còn; sửa hết các mục trên. Không treo thêm luật.

## Review lần ba (28/12)
- #188 trên `6dc48af`: APPROVE. Nhỏ: phiếu nào gỡ service (TASK-035 có thể lên trước); tên đầy đủ của service. Nên sửa ở #178: seam kiểm `locationOn` chặn RD-66 vì TASK-035 không bật cờ.
- #178 trên `0f67492`: APPROVE. Nhỏ: phiếu nào gỡ service; ca thử máy thật đọc vị trí sau khi gỡ service (để phiếu L).

Ghi nhận: Sang chốt "sửa locationOn, phiếu gỡ service, tên service rồi push lại" → `request()` của seam tự bật `locationOn`; phiếu đầu tiên dùng vị trí gỡ service; ghi `com.baseflow.geolocator.GeolocatorLocationService`. Không treo thêm luật.

## Review lần bốn
- #188 trên `910f6e5`: APPROVE. Nên sửa ngoài PR: TASK-035 chưa nhắc bật `locationOn`, gỡ service (thêm §11 khi nhận phiếu). Nhỏ: seam ở `core` ghi cờ ở `app`, phiếu chốt cách đi.
- #178 trên `bd080be`: APPROVE. Nhỏ: ADR dòng 16, 43 gắn `COARSE` với "phiếu RD-60"; phiếu L thêm ca thử sau "Ngừng dùng vị trí".

Ghi nhận: Sang chốt "ok sửa ADR dòng COARSE rồi push lại" → ADR-AP-04 mục 2 và Hệ quả ghi `COARSE` theo phiếu đầu tiên dùng vị trí (RD-60 hoặc TASK-035). Không treo thêm luật.

## Sau merge
- Sang merge travel-spec #188 (`9e30aaf`, gồm `910f6e5`) và travel-connect #178 (gồm `a44b3a6`; commit này chỉ sửa hai câu `COARSE` theo mục nhỏ của review lần bốn, chưa review lại). `main` travel-connect đã ghim `specs/` ở `b741705` (travel-connect #186), có sẵn ADR-AP-04, ADR-E10 sửa 28/12, CR-018.

Ghi nhận: Sang chốt "ok gỡ hai worktree, mở PR TASK-035 và sửa journal" → gỡ worktree `tc-docs-rd60-vi-tri`, `ts-cr-018`; thêm vào TASK-035 §11 các việc ADR-AP-04 giao cho phiếu đầu tiên dùng vị trí (travel-spec #199); sửa mục "Còn lại". Không treo thêm luật.

Review: travel-spec #199 trên `f7ed254` REQUEST CHANGES (chặn: chưa nhắc bỏ dòng gỡ `FINE`, `COARSE` ở manifest); travel-connect #188 trên `5a22f5a` APPROVE, vài mục nhỏ.

Ghi nhận: Sang chốt "ok sửa hết rồi push lại, chạy reviewer lần hai" → sửa TASK-035 (#199, `c9fd0c2`) và journal theo review; chấp nhận không review lại `a44b3a6` vì chỉ sửa chữ theo mục nhỏ của review lần bốn. Không treo thêm luật.

Review lần hai: #199 trên `c9fd0c2` REQUEST CHANGES, không chặn (RD-60 làm trước thì lọt dòng gỡ `ACCESS_FINE_LOCATION`); #188 trên `86c55b2` APPROVE.

Ghi nhận: Sang chốt "ok sửa hết rồi push lại, chạy reviewer lần ba" → sửa TASK-035 ở `80fa71c` (RD-60 làm trước thì TASK-035 vẫn mở FINE; cờ tắt thì `check()` trả `denied`; nút RD-47 không tự bật cờ; dòng gỡ `ACCESS_BACKGROUND_LOCATION` chưa có trên main, thêm theo FR-T035-1, sửa chú thích `AndroidManifest.xml:8`), chạy review lần ba #199. Không treo thêm luật.

Review lần ba: #199 trên `80fa71c` REQUEST CHANGES, không chặn: bỏ dòng gỡ `FINE`, `COARSE` làm đỏ TC-49 của TASK-031 (`test/android/vietmap_config_test.dart`, AC-25), chưa có căn cứ sửa expected (hard rule #3).

Ghi nhận: Sang chọn "Sửa cả TASK-031 (Recommended)" → #199 thêm ghi chú sửa 28/12 theo ADR-AP-04 vào AC-25, TC-49 của TASK-031 (căn cứ cho phiếu dùng vị trí sửa danh sách quyền gỡ ở TC-49); TASK-035 ghi việc sửa TC-49 theo từng trường hợp, dòng Trạng thái nói cả hai trường hợp (`89055a5`). Không treo thêm luật.

Review lần bốn #199 trên `89055a5`: APPROVE, ba mục nhỏ. Review lần ba #188 trên `bbfbc96`: REQUEST CHANGES, không chặn (mục 4 "Còn lại" chỉ nói một trường hợp).

Ghi nhận: Sang chốt "ok sửa hết rồi push lại, chạy reviewer cho hai PR" → #199 `756435c`: `TASK-031.md` mục thay đổi, bảng truy vết dẫn về AC-25 sửa 28/12; #188: ADR-AP-04 Hệ quả thêm `vietmap_config_test.dart`, sửa journal. Không treo thêm luật.

## Ghim spec
- Sang merge travel-spec #199 (`0241c4b`), #201 (`461adf0`: afp-app ACK CASC-E-039, 040, 041), travel-connect #193 (ghim `specs/` `461adf0`; gộp `main` sau khi #192 ghim `9319f00`) và #188.

Ghi nhận: Sang chốt "ok anh merge #193, #188 rồi, cập nhật journal và gỡ worktree" → gỡ worktree `tc-rd60-sau-merge`, `tc-ghim-spec-0241c4b`, `ts-task-035`; cập nhật mục 4 "Còn lại". Không treo thêm luật.

## Còn lại
1. ~~ADR-AP-04, ADR-E10, CR-018 merge, ghim `specs/`~~: xong 28/12 (mục "Sau merge").
2. Bình xem CR-018 phần contract; sau đó PR sửa `rd-60-kham-pha.md`, `community-api.md` v0.1.4, `trip-api.md` v0.3, mở issue travel-backend.
3. Phiếu triển khai cỡ L (`/task-write` → `/task-review`). Có thể làm bằng mock khi contract đã ghim (rule 09).
4. ~~PR travel-spec #199 (TASK-035 §11, TASK-031 AC-25, ADR-AP-04) merge, ghim `specs/`~~: xong 28/12 (mục "Ghim spec"). Nhận TASK-035 (trước hay sau RD-60 đều vậy) thì sửa phiếu theo §11, nâng cỡ L, chạy lại `/task-review`; RD-60 làm trước thì theo câu cuối khối §11 (TASK-035 vẫn mở `FINE`, sửa TC-49).
