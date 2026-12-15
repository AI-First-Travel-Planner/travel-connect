# Tính năng và thao tác theo bộ prototype RD

Nguồn: prototype `spikes/design/` (41 màn, 350 khung), [DANH-MUC.md](DANH-MUC.md), contract `specs/afp-ecosystem/api-contracts/`, page spec `specs/afp-design/app/pages/`. Userflow: [docs/rd-spec/USERFLOW.md](../../docs/rd-spec/USERFLOW.md).

Prototype là chuẩn. Chỗ lệch với page spec hoặc contract ghi ở mục "Lệch cần xử lý" của từng màn; `specs/` chỉ đọc, sửa qua đúng flow.

Mỗi màn gồm: giai đoạn · PO (story, tiêu chí chấp nhận, ưu tiên) · khung và thao tác · frontend · backend · lệch cần xử lý · prompt giao việc.

## Quy ước chung của frontend

Nguồn: `spikes/design/man-XX.js`, `app.js`, token và style gốc ở `spikes/design/design-system/` (`tokens.css`, `components.css`, `motion.css`), MASTER.md và page spec ở `specs/afp-design/app/`. Token lấy theo `tokens.css` (`--color-*`, `--space-*`, `--radius-*`, `--motion-*`). Thanh dưới năm mục: Trang chủ, Khám phá, nút máy ảnh, Cộng đồng, Tài khoản.

Quy ước chung cho mọi màn:
- 4 trạng thái dùng `StateView` theo MASTER §6: đang tải là skeleton đúng hình khối, rỗng có một câu và một nút, lỗi là MSG-ERR kèm mã tham chiếu và nút "Thử lại", mất mạng là MSG-NET kèm "Thử lại".
- Mọi chữ qua ARB locale `vi`. Số tiền `1.250.000 đ`, ngày `T3, 01/12/2026`, giờ `HH:mm`.
- Vùng chạm từ 48dp (`--size-touch-min`). Cỡ chữ 130% thì nội dung cuộn, không cắt chữ.
- Tôn trọng giảm chuyển động của máy: mọi hiệu ứng lặp và hiệu ứng đường bay đứng yên.

## Mục lục

- [RD-01 Trang chủ](#rd-01-trang-chủ) · 3 khung
- [RD-02 Bản đồ khám phá](#rd-02-bản-đồ-khám-phá) · 12 khung
- [RD-03 Trò chuyện](#rd-03-trò-chuyện) · 13 khung
- [RD-04 Tìm](#rd-04-tìm) · 8 khung
- [RD-05 Thông báo](#rd-05-thông-báo) · 8 khung
- [RD-06 Chi tiết địa điểm](#rd-06-chi-tiết-địa-điểm) · 13 khung
- [RD-08 Trang người khác](#rd-08-trang-người-khác) · 11 khung
- [RD-09 Bài đăng và bình luận](#rd-09-bài-đăng-và-bình-luận) · 8 khung
- [RD-10 Chuyến được chia sẻ](#rd-10-chuyến-được-chia-sẻ) · 10 khung
- [RD-11 Chuyến đi của tôi](#rd-11-chuyến-đi-của-tôi) · 10 khung
- [RD-13 Đi cùng nhau](#rd-13-đi-cùng-nhau) · 12 khung
- [RD-14 Chia sẻ chuyến đi](#rd-14-chia-sẻ-chuyến-đi) · 7 khung
- [RD-15 Nhìn lại chuyến đi](#rd-15-nhìn-lại-chuyến-đi) · 9 khung
- [RD-16 Xuất lịch trình](#rd-16-xuất-lịch-trình) · 6 khung
- [RD-18 Thêm vào lịch](#rd-18-thêm-vào-lịch) · 8 khung
- [RD-19 Tour](#rd-19-tour) · 5 khung
- [RD-22 Chi tiêu](#rd-22-chi-tiêu) · 11 khung
- [RD-25 Sự kiện](#rd-25-sự-kiện) · 9 khung
- [RD-28 Trợ lý AI](#rd-28-trợ-lý-ai) · 10 khung
- [RD-31 Thông tin chuyến](#rd-31-thông-tin-chuyến) · 13 khung
- [RD-36 Trang cá nhân](#rd-36-trang-cá-nhân) · 13 khung
- [RD-39 Cài đặt](#rd-39-cài-đặt) · 15 khung
- [RD-42 Đóng góp địa điểm](#rd-42-đóng-góp-địa-điểm) · 10 khung
- [RD-47 Quyền riêng tư](#rd-47-quyền-riêng-tư) · 8 khung
- [RD-50 Check-in](#rd-50-check-in) · 15 khung
- [RD-54 Quét hoá đơn](#rd-54-quét-hoá-đơn) · 7 khung
- [RD-56 Bản đồ chuyến đi](#rd-56-bản-đồ-chuyến-đi) · 5 khung
- [RD-57 Chi tiết hoạt động](#rd-57-chi-tiết-hoạt-động) · 9 khung
- [RD-58 Di chuyển giữa hai nơi](#rd-58-di-chuyển-giữa-hai-nơi) · 6 khung
- [RD-60 Khám phá](#rd-60-khám-phá) · 3 khung
- [RD-61 AI đang lên lịch trình](#rd-61-ai-đang-lên-lịch-trình) · 3 khung
- [RD-62 So sánh 3 phương án](#rd-62-so-sánh-3-phương-án) · 4 khung
- [RD-63 Lịch từng ngày, tùy chỉnh](#rd-63-lịch-từng-ngày-tùy-chỉnh) · 13 khung
- [RD-64 Chi phí ước tính](#rd-64-chi-phí-ước-tính) · 6 khung
- [RD-65 Tối ưu lịch trình](#rd-65-tối-ưu-lịch-trình) · 8 khung
- [RD-66 Hôm nay trên đường đi](#rd-66-hôm-nay-trên-đường-đi) · 7 khung
- [RD-70 Hướng dẫn lần đầu](#rd-70-hướng-dẫn-lần-đầu) · 4 khung
- [RD-71 Đăng ký, đăng nhập](#rd-71-đăng-ký-đăng-nhập) · 8 khung
- [RD-72 Xác minh email, đặt lại mật khẩu](#rd-72-xác-minh-email-đặt-lại-mật-khẩu) · 9 khung
- [RD-73 Hồ sơ du lịch](#rd-73-hồ-sơ-du-lịch) · 7 khung
- [RD-74 Xoá tài khoản](#rd-74-xoá-tài-khoản) · 4 khung

---

## RD-01 Trang chủ

Mã travel-connect: FL-07, FL-26 · OnDetour: OFL-38 · File: [man-01.js](man-01.js) · 3 khung

### Giai đoạn

Khung 01, 01s, 01t: khối kể một câu, chọn số ngày, số người, ngân sách, nút "Lên lịch với AI" và khối "Chuyến của bạn" thuộc GĐ1 (FL-07 feature-list.md:47, FL-15 feature-list.md:55, F-GD1-14 PRD-GD1.md:197, F-GD1-27 PRD-GD1.md:215). Trong khung 01, khối "Lịch trình mọi người đã đi" kèm nút "Dùng lịch này" thuộc GĐ3 (FL-26 feature-list.md:66, cần dữ liệu cộng đồng của FL-25). Nút "Hỏi La Cà" thuộc GĐ2 (FL-21 feature-list.md:61, mở RD-28). Nút chuông mở RD-05 và nút "Chào <tên>" mở RD-36 chỉ là điều hướng.

### PO · User story

- Là du khách, tôi muốn kể một câu về chuyến đi rồi bấm "Lên lịch với AI", để nhận các phương án mà không phải điền biểu mẫu dài.
- Là du khách đã có chuyến, tôi muốn thấy chuyến đang đi và sắp đi ngay trang chủ, để mở lại nhanh.
- Là du khách chưa biết đi đâu (GĐ3), tôi muốn xem lịch trình người khác đã đi và dùng lại, để có điểm bắt đầu.

### PO · Tiêu chí chấp nhận

1. Khi ô kể chuyến đang trống thì hệ thống để nút "Lên lịch với AI" ở trạng thái tắt; khi có chữ thì bật.
2. Khi người dùng chọn số ngày, số người hoặc ngân sách ở tấm chọn (khung 01t) thì hệ thống hiện giá trị đó trên nút chọn; chạm lại giá trị đang chọn thì bỏ chọn.
3. Khi người dùng bấm "Lên lịch với AI" thì hệ thống gửi yêu cầu kèm Idempotency-Key và chuyển sang RD-61; hệ thống không lưu lịch trình nào trước khi người dùng chọn một phương án.
4. Nếu người dùng chưa có chuyến nào (khung 01s) thì hệ thống ẩn khối "Chuyến của bạn" và vẫn hiện khối ý tưởng.
5. Khi có chuyến thì hệ thống hiện chuyến đang đi và tối đa hai chuyến mới nhất, phần còn lại xem ở RD-11.
6. Nếu người dùng bỏ trống số người hoặc ngân sách thì hệ thống không điền thay; số người thiếu thì hỏi lúc tạo lịch trình (AC-F13.1).

### PO · Ưu tiên

Must (phần AI, GĐ1), vì lên lịch bằng AI là mục tiêu số một của GĐ1 (OBJ-ATP-02). Nút Hỏi La Cà: Must của GĐ2 (FL-21). Khối lịch trình mọi người: Should của GĐ3 (FL-26).

### Khung và thao tác

| Khung | Người dùng thấy | Thao tác | Đi tới |
|---|---|---|---|
| RD-01 | Đầu trang xanh "Bạn muốn đi đâu?", ô kể chuyến đi, ba nút chọn Mấy ngày, Mấy người, Ngân sách, nút "Lên lịch với AI", khối Chuyến của bạn, Thử một ý tưởng, Lịch trình mọi người đã đi | Gõ một câu rồi bấm "Lên lịch với AI"; chạm một chuyến; chạm "Hỏi La Cà"; chạm chuông; chạm "Dùng lịch này" | RD-61; chuyến: RD-63, RD-62 hoặc RD-61 theo trạng thái; RD-28; RD-05; RD-10f |
| RD-01s | Người mới: không có khối Chuyến của bạn, chỉ ô kể chuyến, ý tưởng và lịch của mọi người | Chạm một thẻ ý tưởng để điền sẵn ô kể, số ngày, số người | Tại chỗ, ô đã điền, rồi RD-61 |
| RD-01t | Sheet "Mấy ngày" với chip 1 ngày tới 1 tuần, chip đang chọn được đánh dấu | Chạm một chip; chạm lại để bỏ; nút đóng | RD-01, nút đổi thành giá trị đã chọn |

### Frontend · Trạng thái

- Đang tải: ô kể chuyến dùng được ngay; skeleton hai dòng chuyến và ba thẻ lịch của mọi người.
- Rỗng: như RD-01s, ẩn khối Chuyến của bạn, không hiện câu báo trống.
- Lỗi: khối Chuyến của bạn hiện một dòng lỗi và "Thử lại"; ô kể và nút AI vẫn dùng được.
- Mất mạng: banner MSG-NET dưới đầu trang; nút "Lên lịch với AI" vô hiệu và ghi lý do; ý tưởng vẫn bấm được để điền sẵn.

### Frontend · Component và token

- `AskBar` (ô kể và ba nút chọn), `ChipGroup` chọn một trong `BottomSheet`, `Button` primary có `AiMark`, `Mascot` La Cà ở nút "Hỏi La Cà", `TripCard` dạng dòng, `PlaceTile` cho ý tưởng, `BottomNav` mục Trang chủ.
- Token: nền đầu trang `--color-primary`, chữ trắng `--color-on-primary`, tiêu đề `t-display`; nút AI `--color-ai`, `--color-on-ai`; thẻ `--radius-lg`, `--elevation-card`.
- Chuyển động: đường chấm trên đầu trang vẽ bằng `--motion-route`; thanh trạng thái đổi màu khi cuộn qua 190px; sheet trượt `--motion-slow`.

### Frontend · Nhãn dữ liệu thiếu và quyền

- Màn này không hiện số liệu thiếu. Bỏ trống Mấy người thì chi phí ở RD-64 ghi "tạm tính 1 người".
- Không xin quyền nào.
- Ô kể có nhãn đọc "Kể chuyến đi bạn muốn"; ba nút chọn khai báo mở hộp thoại; dải ý tưởng cuộn ngang cần nút thay thế cho trình đọc màn hình.

### Backend · Dữ liệu

- Chuyến của tôi (RD-01): `TripSummary` — `id`, `destinations[].name`, `startDate`, `endDate`, `calendarDays`, `hasItinerary`, `planning` (đang chờ AI, chờ chọn phương án).
- Ảnh bìa chuyến, ảnh điểm đến trên thẻ (RD-01): chưa có field.
- Ô "kể một câu để AI lên lịch" (RD-01, RD-01s): câu chữ tự do → nháp chuyến đi. Chưa có thực thể.
- Chọn số ngày (RD-01t): ra `startDate`, `endDate` của `TripInput`.
- "Ý tưởng", "lịch của mọi người" (RD-01, RD-01s): chuyến công khai của người khác. Chưa có thực thể.
- Thanh tiến trình khi AI đang chạy: `PlanJob.status`, `stage`.

### Backend · API

| Việc | Endpoint (METHOD path) | Contract (file § mục) | Ghi chú |
|---|---|---|---|
| Danh sách chuyến của tôi | GET /api/app/v1/trip/trips | trip-api.md §2.3 | Phân trang; thứ tự `updatedAt` giảm (CQ-TR-02) |
| Tạo chuyến từ số ngày đã chọn | POST /api/app/v1/trip/trips | trip-api.md §2.2 | `Idempotency-Key`; bắt buộc `destinationIds`, `budgetVnd` nên đi qua RD-31 để đủ trường |
| Bắt đầu lên lịch | POST /api/app/v1/planner/trips/{tripId}/plan-jobs | itinerary-api.md §2.1 | `202` + job; `Idempotency-Key`; `409 PLANNER_JOB_ALREADY_RUNNING` thì theo `activeJobId` |
| Theo dõi job thu nhỏ | GET /api/app/v1/planner/plan-jobs/{jobId} | itinerary-api.md §2.2 | Hỏi 2 giây (ADR-E03 D5) |
| Tách câu kể thành chuyến đi | chưa có contract | — | Gọi AI qua Backend; cần job hoặc sync có `Idempotency-Key` |
| Ý tưởng, lịch của mọi người | chưa có contract | — | Thuộc nhóm chia sẻ, bảng tin |

### Lệch cần xử lý

**Contract**

- Câu kể tự do → chuyến đi: không có endpoint; `TripInput` chỉ nhận field có cấu trúc. Đề xuất: CR contract (assistant-api hoặc mở rộng trip-api, có khai Data safety vì gửi câu chữ người dùng cho AI).
- Ảnh bìa chuyến, ảnh điểm đến: `Trip`, `Destination` không có field ảnh (cùng loại B-06). Đề xuất: CR trip-api + media.
- Lịch của mọi người: chưa có khái niệm chuyến công khai. Đề xuất: để giai đoạn sau (nhóm chia sẻ, xem RD-14, RD-10).

**Page spec**

- `trip-list`: spec đặt màn chính sau đăng nhập là danh sách chuyến với `BottomNav` hai mục; RD-01 là Trang chủ kể một câu với thanh dưới năm mục, danh sách đầy đủ nằm ở RD-11.
- `trip-form`: spec bắt buộc điểm đến, ngày, ngân sách trước khi tạo; RD-01 chỉ cần một câu, số ngày, số người, ngân sách đều không bắt buộc.
- Khối "Lịch trình mọi người đã đi" là cộng đồng, MASTER P8 xếp ngoài GĐ1.

### Prompt giao việc

```text
/task-write
Bối cảnh: App Android AI Travel Planner (Flutter). Màn RD-01 Trang chủ, khung 01, 01s, 01t. FL-07, FL-15 (GĐ1). Khối "Lịch trình mọi người đã đi" (FL-26, GĐ3) và nút "Hỏi La Cà" (FL-21, GĐ2) chỉ dựng vỏ, không nối dữ liệu.
Mục tiêu: người dùng kể một câu, chọn tuỳ ý số ngày, số người, ngân sách, bấm "Lên lịch với AI" để vào RD-61; thấy chuyến của mình ngay trang chủ.
Phạm vi khung: 01 (đã có chuyến), 01s (người mới, ẩn khối Chuyến của bạn), 01t (tấm chọn số ngày; cùng cơ chế cho số người, ngân sách).
Ràng buộc: rule 01 (no spec no code, test( đỏ trước feat(, không sửa expected value cho xanh, không thêm dependency, không đổi kiến trúc); rule 08 (page spec gần nhất trip-list.md và trip-form.md, đọc cả export gốc, token và component lấy từ MASTER.md, thiếu page spec thì dừng hỏi); đủ 4 trạng thái (đang tải, rỗng, lỗi có thử lại, mất mạng); nhãn dữ liệu thiếu "chưa xác định", "chưa gồm", "ước tính chưa đủ", "gợi ý chưa xếp giờ", không hiện 0 thay cho không biết; contract trong specs/afp-ecosystem/api-contracts/ chỉ đọc, thiếu field thì ghi ESCALATION.md, không tự chế; chỉ tầng data gọi API; chuỗi qua l10n; AI đề xuất, người dùng quyết định, không tự đổi lịch trình.
AC:
1. Ô kể trống thì nút Lên lịch với AI tắt, có chữ thì bật.
2. Chọn số ngày, số người, ngân sách thì giá trị hiện trên nút; chạm lại thì bỏ chọn.
3. Bấm Lên lịch với AI thì gửi kèm Idempotency-Key, chuyển RD-61, không lưu lịch trình trước khi chọn phương án.
4. Chưa có chuyến thì ẩn khối Chuyến của bạn, vẫn hiện ý tưởng.
5. Có chuyến thì hiện chuyến đang đi và tối đa hai chuyến mới nhất.
6. Số người hoặc ngân sách bỏ trống thì không điền thay.
Đầu ra mong muốn: màn Trang chủ theo prototype, repository giả và thật đổi bằng override provider, test unit và widget, journal ghi. Câu hỏi mở cần chủ dự án chốt trước khi code: ngân sách ở prototype là mức chữ (Tiết kiệm, Vừa phải, Thoải mái), còn FL-04 cần tổng ngân sách là số lớn hơn 0; ánh xạ thế nào.
Cách kiểm: flutter test test/features/trip_create và flutter analyze sạch; ảnh chụp máy thật bằng adb exec-out screencap đặt cạnh export của khung 01, 01s, 01t trong PR.
```

---

## RD-02 Bản đồ khám phá

Mã travel-connect: — · OnDetour: OFL-16 · File: [man-02.js](man-02.js) · 12 khung

### Giai đoạn

Ngoài phạm vi (cần CR). Màn chỉ có mã OFL-16 (spikes/research/ondetour/feature-list.md:45), cột FL của DANH-MUC.md:44 để trống. Một số thao tác bên trong mượn FL có sẵn: "Lên lịch với AI" (FL-07 GĐ1), xin quyền vị trí ở khung 02k (FL-23 GĐ3, feature-list.md:63), bản đồ hiển thị (ADR-E05), nhưng cả màn là bản đồ khám phá toàn quốc theo lớp, chưa có FL.

### PO · User story

- Là du khách, tôi muốn xem trên bản đồ các nơi tham quan, ăn uống, sự kiện quanh một thành phố, để chọn nơi đi trước khi lập chuyến.
- Là du khách, tôi muốn đổi thành phố và tìm lại ở khu vực đang xem, để khám phá nơi khác mà không phải thoát màn.
- Là du khách, tôi muốn từ chối quyền vị trí mà vẫn dùng được bản đồ, để không bị ép chia sẻ vị trí.

### PO · Tiêu chí chấp nhận

1. Khi người dùng chọn một trong bảy lớp (đề xuất, bạn bè, sự kiện, tham quan, ăn uống, tour và vé, lịch trình) thì hệ thống đổi ghim và tấm dưới theo lớp đó.
2. Khi người dùng kéo hoặc phóng to bản đồ thì hệ thống hiện nút tìm lại ở khu vực đang xem; chạm nút thì nạp lại dữ liệu cho khu vực đó.
3. Khi người dùng vuốt tấm dưới lên hoặc xuống (khung 02i) thì hệ thống đổi chiều cao tấm, bản đồ vẫn thao tác được.
4. Khi người dùng đổi thành phố (khung 02j) thì hệ thống cho tìm không dấu, hiện tìm gần đây và gợi ý gần bạn.
5. Nếu thành phố hoặc lớp chưa có dữ liệu (khung 02l, 02b) thì hệ thống ghi rõ "chưa có dữ liệu" và không hiện danh sách rỗng không giải thích.
6. Khi người dùng bấm vào chức năng cần vị trí thì hệ thống mới xin quyền (khung 02k); nếu bị từ chối thì các lớp còn lại vẫn chạy.

### PO · Ưu tiên

Won't ở phạm vi hiện tại, vì chưa có FL. Nếu CR được duyệt, đề xuất Could: bản đồ chuyến đi (RD-56) đã đủ cho nhu cầu lập lịch.

### Khung và thao tác

| Khung | Người dùng thấy | Thao tác | Đi tới |
|---|---|---|---|
| RD-02 | Bản đồ cả thành phố, hàng bảy lớp, lớp Đề xuất đang chọn, ghim và tấm dưới thẻ ảnh, nút đổi thành phố, nút Lên lịch với AI | Chạm ghim hoặc thẻ; chạm một lớp; chạm tên thành phố | RD-06, RD-19b, RD-10, RD-25b hoặc RD-09d theo loại; RD-02b tới RD-02h; RD-02j |
| RD-02b | Lớp Bạn bè khi chưa theo dõi ai: tấm dưới trống, lời mời tìm bạn | Bấm tìm bạn | RD-04d |
| RD-02c | Lớp Bạn bè: ghim ảnh đại diện ở nơi bạn bè check-in, thẻ bài ở tấm dưới | Chạm ghim hoặc thẻ | RD-09d |
| RD-02d | Lớp Sự kiện: ghim đúng nơi tổ chức, tấm dưới xếp theo thời gian | Chạm sự kiện | RD-25b |
| RD-02e | Lớp Tham quan: ghim nơi tham quan, thẻ ảnh, điểm, khoảng cách | Chạm nơi; nút lưu trên thẻ | RD-06; tại chỗ, snackbar |
| RD-02f | Lớp Ăn uống: ghim quán, món, giá | Chạm quán | RD-06e |
| RD-02g | Lớp Tour & vé: thẻ tour có giá và điểm | Chạm tour | RD-19b |
| RD-02h | Lớp Lịch trình: lịch công khai ở thành phố này | Chạm lịch | RD-10 |
| RD-02i | Tấm dưới kéo lên gần hết màn, danh sách đầy của lớp Tham quan | Vuốt tay nắm xuống; chạm một dòng | RD-02e; RD-06 |
| RD-02j | Sheet đổi thành phố: ô tìm gõ không dấu, Tìm gần đây, Gần bạn, điểm đến gợi ý | Gõ rồi chọn thành phố; chạm "Gần bạn" | RD-02 ở thành phố mới hoặc RD-02l; RD-02k |
| RD-02k | Sheet xin vị trí nêu lý do, nút Cho phép và Không | Cho phép mở hộp quyền của máy; Không thì đóng | RD-02 quanh vị trí hiện tại; RD-02, snackbar "Bản đồ vẫn dùng được khi không bật vị trí." |
| RD-02l | Thành phố chưa có dữ liệu ở lớp đang xem, ghi rõ chưa có, nút Lên lịch với AI điền sẵn điểm đến | Bấm Lên lịch với AI; chọn lớp khác | RD-01 có ô kể điền sẵn, hoặc RD-63 nếu đang có chuyến ở đây |

### Frontend · Trạng thái

- Đang tải: khung bản đồ xám có vòng tải; tấm dưới skeleton ba thẻ; hàng lớp bấm được ngay.
- Rỗng: lớp chưa có dữ liệu như RD-02l, có câu nói rõ và một nút.
- Lỗi: bản đồ không tải được thì ghi "Không tải được bản đồ" và "Thử lại"; tấm dưới vẫn hiện danh sách.
- Mất mạng: MSG-NET trên tấm dưới, ẩn ghim, giữ hàng lớp; "Thử lại".

### Frontend · Component và token

- `MapView` qua seam bản đồ của `core` (ADR-E05), `ChipGroup` cho hàng lớp, `BottomSheet` ba nấc kéo, `PlaceTile`, `SearchField`, `Dialog` lý do quyền, `Snackbar`, `StateView`, `Mascot`.
- Token: tấm dưới `--radius-lg` và `--elevation-sheet`; ghim chồng tên thì ẩn tên, giữ ghim.
- Chuyển động: tấm dưới `--motion-slow`; nút "Tìm ở khu vực này" hiện khi kéo xa, `--motion-base`.

### Frontend · Nhãn dữ liệu thiếu và quyền

- Giờ, vé, giá của nơi hoặc sự kiện thiếu ghi "chưa xác định".
- Quyền vị trí chỉ xin khi bấm "Gần bạn" hoặc nút về vị trí của tôi; luôn có sheet lý do trước hộp của máy; từ chối thì bản đồ vẫn dùng.
- Mọi ghim có nhãn đọc; tấm dưới là danh sách thay thế cho người không dùng bản đồ.

### Backend · Dữ liệu

- Bản đồ theo lớp (RD-02 → RD-02h): ghim gồm toạ độ, tên, loại, điểm đánh giá, ảnh. Bảy lớp: đề xuất, bạn bè check-in, sự kiện, tham quan, ăn uống, tour và vé, lịch trình.
- Tìm theo khung bản đồ đang xem (RD-02, RD-02i): lọc theo hình chữ nhật toạ độ.
- Đổi thành phố (RD-02j): danh sách thành phố, tìm không dấu, tìm gần đây, "gần bạn".
- Xin quyền vị trí (RD-02k): toạ độ người dùng dùng trên máy.
- Thành phố chưa có dữ liệu (RD-02l): cờ "chưa có dữ liệu" theo lớp và thành phố.
- Lưu nơi (tấm dưới): danh sách nơi đã lưu.

### Backend · API

| Việc | Endpoint (METHOD path) | Contract (file § mục) | Ghi chú |
|---|---|---|---|
| Lớp tham quan, ăn uống trong 6 điểm đến | GET /api/app/v1/place/destinations/{destinationId}/places | place-api.md §2.1 | Lọc `type`; không lọc theo khung bản đồ; không có ảnh |
| Danh mục thành phố | GET /api/app/v1/trip/destinations | trip-api.md §2.1 | Chỉ 6 điểm đến |
| Lớp lịch trình (chuyến của tôi) | GET /api/app/v1/routing/trips/{tripId}/itinerary/map | route-api.md §2.1 | Chỉ chuyến của chính người dùng |
| Tìm theo khung bản đồ, lớp đề xuất | chưa có contract | — | Cần query theo bbox hoặc tâm + bán kính |
| Lớp bạn bè, sự kiện, tour và vé | chưa có contract | — | Thuộc social, event, tour |
| Lưu nơi | chưa có contract | — | POST cần `Idempotency-Key` |

### Lệch cần xử lý

**Contract**

- Quyền vị trí: ADR-E05 Decision 1 ghi app "không bật lớp vị trí người dùng, không xin quyền vị trí". RD-02k trái ADR. Đề xuất: ADR sửa ADR-E05 trước khi build; toạ độ chỉ dùng trên máy, không gửi Backend, không log.
- Thành phố bất kỳ: contract chỉ có 6 điểm đến (R-05, BRULE-ATP-08). Đề xuất: để giai đoạn sau; GĐ1 hiện RD-02l cho thành phố ngoài danh sách.
- `Place` thiếu ảnh (B-06). Đề xuất: CR place-api.
- Không có lọc theo khung bản đồ. Đề xuất: CR place-api (thêm query vùng) hoặc discovery-api mới.
- Lớp bạn bè, sự kiện, tour: chưa có domain. Đề xuất: để giai đoạn sau.
- Lưu nơi: chưa có. Đề xuất: CR contract (saved-api, dùng chung RD-06, RD-36m).

**Page spec**

Chưa có page spec. MASTER P8 xếp cộng đồng và GPS ngoài GĐ1.

### Prompt giao việc

```text
Lập phiếu CR (không chạy /task-write, không code) cho màn RD-02 Bản đồ khám phá.
Bối cảnh: prototype RD có màn bản đồ khám phá bảy lớp (đề xuất, bạn bè, sự kiện, tham quan, ăn uống, tour và vé, lịch trình), tương ứng OFL-16. Không có FL nào trace tới màn này (DANH-MUC.md:44). 12 khung: 02, 02b đến 02l.
Mục tiêu: có quyết định của chủ dự án thêm hay không thêm màn vào phạm vi, và vào giai đoạn nào.
Phạm vi khung: 02 đến 02l; ghi rõ khung nào mượn FL có sẵn (Lên lịch với AI = FL-07, xin quyền vị trí 02k = FL-23, lớp bạn bè = FL-25) và khung nào là mới hoàn toàn (lớp sự kiện, tour và vé, đổi thành phố, tìm lại khu vực).
Ràng buộc: phiếu CR đi theo specs/docs/specflow/NEW-FEATURE-WORKFLOW.md, đề xuất mức CR; không build màn khi chưa duyệt (rule 08 mục "Màn ngoài phạm vi"); không sửa specs/; bản đồ hiển thị chỉ dùng mapbox_maps_flutter qua file seam (ADR-E05); không gọi dịch vụ dữ liệu địa điểm trực tiếp, chỉ qua Backend; quyền vị trí phải xin đúng lúc, Data safety khai đúng.
Nội dung phiếu phải có: lý do cần; ảnh hưởng tới FL-35 (6 điểm đến, trong khi màn cho đổi thành phố bất kỳ); ảnh hưởng contract Backend (dữ liệu sự kiện, tour, ghim theo khu vực chưa có); ảnh hưởng Data safety (vị trí); phương án thu hẹp (chỉ lớp tham quan và ăn uống trên 6 điểm đến); ước lượng công; phụ thuộc RD-60, RD-25, RD-19.
AC của phiếu (EARS): khi mở bản đồ thì ghim đổi theo lớp; khi kéo bản đồ thì có nút tìm lại khu vực; nếu chưa có dữ liệu thì ghi rõ; nếu từ chối vị trí thì vẫn dùng được.
Đầu ra mong muốn: một file phiếu CR trong specs/afp-ecosystem/ theo mẫu của dự án (qua PR, tiêu đề bắt đầu bằng (ecosystem)), kèm dòng DECISIONS.md khi chủ dự án chốt.
Cách kiểm: người duyệt đối chiếu 12 khung với danh sách trong phiếu, không thiếu khung nào; mọi con số trích dẫn có file:dòng.
```

---

## RD-03 Trò chuyện

Mã travel-connect: FL-27 · OnDetour: OFL-26, OFL-28, OFL-33 · File: [man-03.js](man-03.js) · 13 khung

### Giai đoạn

Ngoài phạm vi (cần CR). Màn gắn OFL-26, OFL-28, OFL-33; OFL-33 (chat nhóm chuyến) không có FL (spikes/research/ondetour/feature-list.md:62). SOW loại "chat thời gian thực giữa người dùng" (SOW-ai-travel-planner.md:295, BRD-ai-travel-planner.md:103). FL-27 (feature-list.md:67) chỉ có tạo nhóm, mời, sửa cộng tác, bình chọn, chia chi phí, không có chat. Trong màn, bình chọn (khung 03b) trùng FL-27 GĐ3 và @La Cà (03c, 03d) trùng FL-21 GĐ2, nhưng chúng nằm trong khung chat nên đi chung phiếu CR.

### PO · User story

- Là thành viên một chuyến đi nhóm, tôi muốn có một nhóm chat của chuyến, để bàn lịch trình mà không phải mở app khác.
- Là thành viên nhóm, tôi muốn gọi @La Cà trong nhóm để hỏi lịch trình, bữa ăn, chi tiêu, để cả nhóm cùng thấy câu trả lời.
- Là người dùng, tôi muốn nhắn riêng, tắt thông báo, xoá hoặc chặn một cuộc trò chuyện, để kiểm soát hộp thư của mình.

### PO · Tiêu chí chấp nhận

1. Khi người dùng mở màn thì hệ thống hiện danh sách có bốn tab Tất cả, Chưa đọc, Nhóm, Tin nhắn, và cho tìm theo tên và lời nhắn (khung 03, 03m).
2. Khi một chuyến có từ hai thành viên thì hệ thống tạo một nhóm chat của chuyến và hiện thông tin nhóm (khung 03b, 03k).
3. Khi người dùng gõ @ trong nhóm thì hệ thống hiện gợi ý gọi La Cà (khung 03d); La Cà chỉ đề xuất, lịch trình chỉ đổi khi người dùng chọn.
4. Khi người dùng chạm một tin nhắn thì hệ thống cho trả lời, thả tim, thu hồi, báo cáo (khung 03h, 03i).
5. Khi người dùng gửi kèm thì hệ thống cho chọn ảnh, một nơi trong lịch trình, hoặc bài của người khác (khung 03e, 03f, 03g).
6. Nếu tài khoản mới chưa có cuộc trò chuyện (khung 03n) thì hệ thống hiện trạng thái rỗng kèm lối nhắn tin mới (khung 03l).

### PO · Ưu tiên

Won't ở phạm vi hiện tại, vì SOW loại chat giữa người dùng và chưa có FL. Nếu CR được duyệt, đề xuất Could và đi sau FL-27.

### Khung và thao tác

| Khung | Người dùng thấy | Thao tác | Đi tới |
|---|---|---|---|
| RD-03 | Danh sách trò chuyện, tab Tất cả, Chưa đọc, Nhóm, Tin nhắn, thanh Hỏi La Cà, nút tìm và nút nhắn tin mới | Chạm một cuộc; chạm tab; chạm Hỏi La Cà; nút bút; nút kính lúp | RD-03b hoặc RD-03g; tại chỗ; RD-28; RD-03l; RD-03m |
| RD-03b | Nhóm chat của chuyến, tin nhắn, thẻ bình chọn bầu ngay trong chat | Bầu một lựa chọn; chạm nút thông tin; gõ @; nút gửi kèm | Tại chỗ; RD-03k; RD-03d; RD-03e |
| RD-03c | La Cà trả lời trong nhóm từ lịch trình và sổ chi của chuyến | Chạm thẻ nơi trong câu trả lời | RD-63 |
| RD-03d | Gõ @: danh sách người trong nhóm và La Cà, câu hỏi mẫu | Chọn La Cà rồi chọn một câu mẫu | RD-03c |
| RD-03e | Sheet gửi kèm: Ảnh, Nơi trong lịch trình, Bình chọn | Chọn một mục | Sheet chọn ảnh; RD-03f; RD-13h |
| RD-03f | Sheet nơi trong lịch trình theo từng ngày | Chạm một nơi | RD-03b, thẻ nơi vừa gửi |
| RD-03g | Nhắn riêng, có thẻ bài check-in được gửi tới | Chạm thẻ bài | RD-09d hoặc RD-10 |
| RD-03h | Menu khi chạm một tin: Trả lời, thả tim, Sao chép, Thu hồi, Báo cáo | Chọn một việc | RD-03i; tại chỗ, snackbar; sheet báo cáo |
| RD-03i | Ô gõ có dải trích tin đang trả lời, nút thôi trả lời | Gõ rồi gửi | RD-03b, câu trả lời dưới tin gốc |
| RD-03k | Sheet thông tin nhóm: thành viên, tắt thông báo, mở chuyến, xoá cuộc trò chuyện | Bật tắt thông báo; mở chuyến; xoá | Tại chỗ; RD-63 hoặc RD-13; RD-03 |
| RD-03l | Sheet nhắn tin mới, chọn người | Chọn một người | RD-03g |
| RD-03m | Ô tìm theo tên cuộc và lời nhắn, kết quả tô đậm | Chạm một kết quả | RD-03g, tới đúng tin đó |
| RD-03n | Tài khoản mới: chưa có cuộc trò chuyện nào, gợi ý | Bấm nút gợi ý | RD-01 hoặc RD-04 |

### Frontend · Trạng thái

- Đang tải: skeleton dòng trò chuyện; trong một cuộc, skeleton bong bóng.
- Rỗng: RD-03n, một câu và một nút.
- Lỗi: tải lỗi thì ST-ERROR và "Thử lại"; gửi lỗi thì tin có dấu cảnh báo và "Gửi lại".
- Mất mạng: banner MSG-NET; tin vừa gõ ở trạng thái chờ gửi, không mất chữ.

### Frontend · Component và token

- `ChatMessage`, `Composer`, `Tabs`, `ListRow`, `Avatar`, `AiMark` cho tin của La Cà, `Switch`, `BottomSheet`, `Dialog`, `Snackbar`, `StateView`, `Mascot`, `BottomNav` mục Cộng đồng.
- Token: bong bóng của mình `--color-primary-container`, của La Cà `--color-ai-container` có viền `--color-ai-outline`; chấm chưa đọc `--color-primary`.
- Chuyển động: tin mới trượt lên `--motion-base`; đang đọc ở cuối thì giữ ở cuối khi ô gõ cao lên.

### Frontend · Nhãn dữ liệu thiếu và quyền

- La Cà chỉ đọc dữ liệu của chuyến; điều không có thì nói "chưa xác định". Nơi chưa có giờ trong thẻ gửi đi ghi "gợi ý chưa xếp giờ".
- Gửi ảnh dùng trình chọn ảnh của hệ thống, không cần quyền; chụp mới thì xin máy ảnh lúc bấm chụp. Thông báo tin nhắn xin ở RD-05f.
- Mỗi tin đọc kèm người gửi và giờ; nút thả tim và thu hồi có nhãn.

### Backend · Dữ liệu

- Cuộc trò chuyện (RD-03, RD-03n): loại nhóm của chuyến hoặc nhắn riêng, tên, ảnh, tin cuối, số chưa đọc, tắt thông báo. Tab Tất cả, Chưa đọc, Nhóm, Tin nhắn.
- Tin nhắn (RD-03b → RD-03i): người gửi, nội dung, thời điểm, trả lời tin nào, thả tim, thu hồi, đính kèm (ảnh, nơi trong lịch trình, bài đăng).
- Bình chọn trong chat (RD-03b): câu hỏi, lựa chọn, phiếu của từng người.
- Hỏi La Cà trong nhóm (RD-03c, RD-03d): tin của trợ lý AI, ngữ cảnh lịch trình, bữa ăn, chi tiêu.
- Thông tin nhóm (RD-03k): thành viên, ảnh đã gửi, tắt thông báo, rời nhóm.
- Nhắn tin mới (RD-03l): tìm người theo tên. Tìm tin (RD-03m): tìm theo tên và lời nhắn.
- Báo cáo tin, chặn người.

### Backend · API

| Việc | Endpoint (METHOD path) | Contract (file § mục) | Ghi chú |
|---|---|---|---|
| Danh sách cuộc trò chuyện | chưa có contract | — | Phân trang theo con trỏ thời gian |
| Gửi, trả lời, thu hồi, thả tim | chưa có contract | — | POST gửi tin cần `Idempotency-Key` để không gửi trùng khi mạng chập chờn |
| Nhận tin mới | chưa có contract | — | Cần kênh thời gian thực hoặc hỏi định kỳ |
| Gửi nơi trong lịch trình | chưa có contract | — | Tham chiếu `activityId`, `placeId` của itinerary-api.md §3.4 |
| Hỏi @La Cà | chưa có contract | — | Gọi AI qua Backend, job async, tính lượt |
| Bình chọn | chưa có contract | — | Dùng chung mô hình bình chọn với RD-13 |
| Báo cáo, chặn | chưa có contract | — | Dùng chung với RD-08 |

### Lệch cần xử lý

**Contract**

- Toàn bộ chat: chưa có contract. Đề xuất: chat-api mới, kèm ADR kênh thời gian thực (WebSocket hoặc SSE hoặc hỏi định kỳ). Ngoài GĐ1.
- Nhóm chat theo chuyến cần khái niệm thành viên chuyến (RD-13). Đề xuất: collab-api làm trước chat-api.
- AI trong nhóm gửi nội dung chat của nhiều người cho nhà cung cấp AI: §3.11 itinerary-api không phủ. Đề xuất: ESCALATION + khai Data safety mới.
- Nội dung do người dùng tạo cần báo cáo và chặn (chính sách UGC của Google Play). Đề xuất: moderation-api dùng chung.

**Page spec**

Chưa có page spec. MASTER P8 xếp chatbot, nhóm và cộng đồng ngoài GĐ1.

### Prompt giao việc

```text
Lập phiếu CR (không chạy /task-write, không code) cho màn RD-03 Cộng đồng, trò chuyện.
Bối cảnh: prototype RD có hộp thư và nhóm chat theo chuyến (OFL-33, OFL-26, OFL-28). Không có FL trace tới màn (DANH-MUC.md:51). SOW mục 8 (SOW-ai-travel-planner.md:295) loại "chat thời gian thực giữa người dùng". 13 khung: 03, 03b đến 03n.
Mục tiêu: chủ dự án quyết định đưa chat vào phạm vi hay giữ loại, và nếu đưa thì ở giai đoạn nào, với quy mô nào.
Phạm vi khung: 03 đến 03n. Đánh dấu khung phụ thuộc FL có sẵn: bình chọn 03b (FL-27 GĐ3), hỏi @La Cà 03c và 03d (FL-21 GĐ2), gửi nơi trong lịch 03f (FL-15), xuất lịch gửi vào chat (RD-16c).
Ràng buộc: phiếu CR theo specs/docs/specflow/NEW-FEATURE-WORKFLOW.md; không build khi chưa duyệt (rule 08 mục "Màn ngoài phạm vi"); không sửa specs/; không có kênh thời gian thực trong contract hiện tại nên phải nêu rõ cần contract mới và ADR (rule 01 số 6); không log nội dung tin nhắn, email, vị trí; chặn và báo cáo phải khớp kiểm duyệt nội dung của FL-25 (Q-08 chưa có).
Nội dung phiếu phải có: mâu thuẫn với SOW mục 8 và cách xử lý (sửa SOW hay thu hẹp thành bình luận trong chuyến); ảnh hưởng Backend (lưu tin nhắn, đẩy thời gian thực hoặc hỏi định kỳ, thông báo FL-29); ảnh hưởng Data safety và chính sách quyền riêng tư; phương án thu hẹp (chỉ @La Cà và bình chọn trong chuyến, bỏ nhắn riêng); ước lượng công.
AC của phiếu (EARS): khi mở màn thì có bốn tab và tìm theo tên; khi chuyến có từ hai thành viên thì có nhóm chat; khi gõ @ thì gợi ý La Cà; khi chạm tin thì trả lời, thả tim, thu hồi, báo cáo; nếu chưa có cuộc trò chuyện thì hiện trạng thái rỗng.
Đầu ra mong muốn: một file phiếu CR trong specs/afp-ecosystem/ qua PR tiêu đề bắt đầu bằng (ecosystem), kèm dòng DECISIONS.md khi chủ dự án chốt.
Cách kiểm: người duyệt đối chiếu 13 khung với phiếu, không thiếu khung; trích dẫn có file:dòng.
```

---

## RD-04 Tìm

Mã travel-connect: — · OnDetour: OFL-18 · File: [man-04.js](man-04.js) · 8 khung

### Giai đoạn

Ngoài phạm vi (cần CR). Màn gắn OFL-18 (spikes/research/ondetour/feature-list.md:47) và không có FL (DANH-MUC.md:43). Kết quả tìm gồm người, bài check-in, lịch trình chia sẻ, sự kiện, tour: phần lớn phụ thuộc nội dung của FL-25 (GĐ3), RD-25 (cũng ngoài phạm vi) và RD-03.

### PO · User story

- Là du khách, tôi muốn có một ô tìm cho mọi thứ, để không phải biết nội dung nằm ở tab nào.
- Là du khách, tôi muốn gõ không dấu vẫn ra kết quả, để tìm nhanh trên điện thoại.
- Là du khách, tôi muốn thấy các lần tìm gần đây và xoá được, để tìm lại và giữ riêng tư.

### PO · Tiêu chí chấp nhận

1. Khi mở lần đầu (khung 04) thì hệ thống hiện gợi ý đi đâu, ăn gì và chưa hiện mục tìm gần đây.
2. Khi người dùng mở một kết quả thì hệ thống lưu từ khoá vào tìm gần đây; người dùng xoá hết được (khung 04b).
3. Khi người dùng gõ không dấu thì hệ thống vẫn khớp kết quả có dấu.
4. Khi có kết quả thì hệ thống hiện thẻ theo loại kèm số kết quả; thẻ Tất cả chia nhóm có mũi tên sang thẻ riêng (khung 04c đến 04f).
5. Khi người dùng chạm theo dõi trong kết quả người dùng thì hệ thống ghi nhận ngay, không rời màn (khung 04d).
6. Nếu không có kết quả (khung 04h) thì hệ thống hiện thông báo và gợi ý; nếu sự kiện chưa có nơi tổ chức, giờ hoặc vé thì ghi "chưa xác định" (khung 04g).

### PO · Ưu tiên

Won't ở phạm vi hiện tại, vì chưa có FL. Nếu CR được duyệt, đề xuất Could và đi sau FL-25, vì tìm kiếm chỉ có giá trị khi đã có nội dung cộng đồng.

### Khung và thao tác

| Khung | Người dùng thấy | Thao tác | Đi tới |
|---|---|---|---|
| RD-04 | Ô tìm, gợi ý đi đâu ăn gì, chưa có tìm gần đây | Gõ chữ; chạm một gợi ý | RD-04c |
| RD-04b | Danh sách Tìm gần đây, nút Xoá hết | Chạm một lời tìm; Xoá hết | RD-04c; RD-04 |
| RD-04c | Kết quả thẻ Tất cả: các nhóm người, bài, lịch trình, địa điểm, chỗ ở, tour, sự kiện, mỗi thẻ có số kết quả | Chạm mũi tên của nhóm; chạm một kết quả | RD-04d, RD-04e, RD-04f; RD-06, RD-08, RD-09d, RD-10, RD-19b, RD-25b |
| RD-04d | Thẻ Người dùng, nút Theo dõi trên từng dòng | Bấm Theo dõi; chạm một người | Tại chỗ; RD-08 |
| RD-04e | Thẻ Lịch trình chia sẻ | Chạm một lịch | RD-10 |
| RD-04f | Thẻ Sự kiện, nút lưu; giờ và vé chưa có ghi "chưa xác định" | Chạm một sự kiện; lưu | RD-04g; tại chỗ |
| RD-04g | Trang một sự kiện mở từ kết quả | Xem nơi tổ chức; quay lại | RD-06; RD-04f |
| RD-04h | Không thấy kết quả, gợi ý điểm đến khác | Chạm gợi ý | RD-04c |

### Frontend · Trạng thái

- Đang tải: skeleton kết quả dưới ô tìm, gõ tới đâu tìm tới đó sau một nhịp nghỉ ngắn.
- Rỗng: RD-04h với `Mascot` và gợi ý.
- Lỗi: "Chưa tìm được" kèm "Thử lại", giữ chữ đang gõ.
- Mất mạng: MSG-NET; Tìm gần đây vẫn hiện vì lưu trên máy.

### Frontend · Component và token

- `SearchField`, `Tabs` theo loại có số đếm, `ListRow`, `PlaceTile`, `Avatar`, `Button` tonal "Theo dõi", `ChipGroup` gợi ý, `StateView`, `Mascot`.
- Token: số đếm `t-caption` màu `--color-text-secondary`; khoảng cách nhóm `--space-5`.
- Chuyển động: đổi thẻ `--motion-base`.

### Frontend · Nhãn dữ liệu thiếu và quyền

- Sự kiện thiếu ngày, giờ hoặc vé ghi "chưa xác định".
- Không xin quyền.
- Ô tìm có nút xoá chữ có nhãn; số kết quả đọc cùng tên thẻ.

### Backend · Dữ liệu

- Một ô tìm cho người, bài check-in, lịch trình chia sẻ, địa điểm, chỗ ở, tour, sự kiện (RD-04c → RD-04f). Thẻ theo loại có số kết quả.
- Tìm không dấu.
- Tìm gần đây (RD-04b): lưu khi mở kết quả, xoá hết.
- Gợi ý đi đâu ăn gì (RD-04): danh sách gợi ý.
- Theo dõi ngay trong kết quả người dùng (RD-04d).
- Xem sự kiện (RD-04g): nơi tổ chức, giờ, vé; thiếu thì "chưa xác định".
- Không thấy kết quả (RD-04h): gợi ý thay.

### Backend · API

| Việc | Endpoint (METHOD path) | Contract (file § mục) | Ghi chú |
|---|---|---|---|
| Tìm địa điểm, chỗ ở trong một điểm đến | GET /api/app/v1/place/destinations/{destinationId}/places | place-api.md §2.1 | `q` 2–100 ký tự, ⏳ không phân biệt dấu; chỉ 1 điểm đến mỗi lần |
| Tìm chung mọi loại, đếm theo loại | chưa có contract | — | Cần endpoint tìm tổng hợp |
| Tìm gần đây | chưa có contract | — | Có thể giữ trên máy bằng `shared_preferences` nếu không nhạy cảm; quyết theo quyền riêng tư |
| Theo dõi người dùng | chưa có contract | — | social-api |
| Sự kiện | chưa có contract | — | event-api |

### Lệch cần xử lý

**Contract**

- Tìm chung nhiều loại: chưa có. Đề xuất: CR contract search-api, để giai đoạn sau.
- `place-api` §2.1 bắt buộc `destinationId`; không tìm được qua nhiều điểm đến. Đề xuất: CR place-api nếu GĐ1 cần.
- Tour không có trong enum `Place.type` (`attraction`, `lodging`, `dining`). Đề xuất: CR place-api hoặc tour-api.
- Tìm gần đây lưu trên máy hay máy chủ: chưa quyết. Đề xuất: hỏi chủ dự án; nếu máy chủ thì phải xoá cùng tài khoản.

**Page spec**

Chưa có page spec. Ô tìm địa điểm của `activity-add` chỉ trong dữ liệu điểm đến; RD-04 tìm cả người và bài, MASTER P8 xếp ngoài GĐ1.

### Prompt giao việc

```text
Lập phiếu CR (không chạy /task-write, không code) cho màn RD-04 Tìm.
Bối cảnh: prototype RD có ô tìm chung cho người, bài check-in, lịch trình chia sẻ, địa điểm, chỗ ở, tour, sự kiện (OFL-18). Không có FL trace tới màn (DANH-MUC.md:43). 8 khung: 04, 04b đến 04h.
Mục tiêu: chủ dự án quyết định có đưa tìm kiếm chung vào phạm vi hay không, và nếu có thì thu hẹp tới đâu.
Phạm vi khung: 04 đến 04h. Đánh dấu loại kết quả phụ thuộc màn khác: người dùng (RD-08, FL-25), lịch trình (RD-10, FL-25 và FL-26), sự kiện (RD-25, ngoài phạm vi), địa điểm, chỗ ở, tour (RD-06, RD-19).
Ràng buộc: phiếu CR theo specs/docs/specflow/NEW-FEATURE-WORKFLOW.md; không build khi chưa duyệt (rule 08); không sửa specs/; tìm không dấu và tìm gần đây cần contract Backend mới nên ghi vào phiếu, không tự chế field; không log từ khoá tìm kèm danh tính.
Nội dung phiếu phải có: phương án thu hẹp (chỉ tìm địa điểm, chỗ ở, tour trong 6 điểm đến, bỏ người và sự kiện); ảnh hưởng contract Backend và chỉ mục tìm kiếm; ảnh hưởng Data safety (lịch sử tìm lưu ở đâu); phụ thuộc FL-25 và RD-25; ước lượng công.
AC của phiếu (EARS): khi mở lần đầu thì có gợi ý; khi mở kết quả thì lưu tìm gần đây; khi gõ không dấu thì vẫn khớp; nếu không có kết quả thì có gợi ý.
Đầu ra mong muốn: một file phiếu CR trong specs/afp-ecosystem/ qua PR tiêu đề bắt đầu bằng (ecosystem), kèm dòng DECISIONS.md khi chủ dự án chốt.
Cách kiểm: người duyệt đối chiếu 8 khung với phiếu, không thiếu khung; trích dẫn có file:dòng.
```

---

## RD-05 Thông báo

Mã travel-connect: FL-29, FL-07, FL-27 · OnDetour: OFL-40, OFL-30 · File: [man-05.js](man-05.js) · 8 khung

### Giai đoạn

Màn trộn. Khung 05e, 05f, 05g (người mới chưa bật thông báo, xin quyền gửi thông báo, nhắc lịch trên màn khoá) và dòng "Nhắc lịch" ở khung 05: GĐ2 (FL-29 feature-list.md:69; 02-tech-stack.md ghi GĐ1 không dùng thông báo đẩy). Dòng "Phương án AI đã xong" ở khung 05: GĐ2 qua FL-29, suy luận, chưa có nguồn riêng (FL-07 GĐ1 chỉ nói tạo phương án). Khung 05b, 05c, 05d, 05h (lời mời, yêu cầu xin vào, đã nhận lời vào chuyến bạn bè) và dòng "hai người cùng sửa": GĐ3 (FL-27 feature-list.md:67). Dòng tin nhắn và người theo dõi trong khung 05: Ngoài phạm vi (cần CR), vì OFL-40 không có FL (spikes/research/ondetour/feature-list.md:69) và phụ thuộc RD-03, RD-08.

### PO · User story

- Là du khách có chuyến đang đi, tôi muốn được nhắc 30 phút trước mỗi hoạt động kèm thời gian đi, để không trễ giờ.
- Là du khách, tôi muốn app chỉ xin quyền thông báo khi tôi bấm bật, để tôi quyết định có nhận hay không.
- Là thành viên được mời vào chuyến (GĐ3), tôi muốn nhận hoặc từ chối lời mời ở một chỗ, để vào chuyến của bạn bè nhanh.

### PO · Tiêu chí chấp nhận

1. Khi người dùng bấm bật thông báo (khung 05e) thì hệ thống mới mở hộp xin quyền của điện thoại (khung 05f); người dùng chưa có chuyến nào thì app chưa từng xin quyền.
2. Khi còn 30 phút tới giờ bắt đầu một hoạt động thì hệ thống gửi nhắc kèm thời gian đi, kể cả khi màn khoá (khung 05g), theo giờ địa phương.
3. Nếu người dùng từ chối quyền thì hệ thống vẫn cho xem hộp thông báo trong app và không xin lại ngay.
4. Khi người dùng mở thẻ Lời mời hoặc Yêu cầu (GĐ3, khung 05b, 05c) thì hệ thống hiện đúng loại; chưa có yêu cầu thì hiện trạng thái rỗng (khung 05d).
5. Khi người dùng nhận lời mời thì hệ thống mở chuyến của bạn bè và cho rời chuyến (khung 05h); khi trưởng nhóm đồng ý hoặc từ chối người xin vào thì ghi nhận ngay.
6. Khi người dùng bấm đọc hết thì hệ thống đánh dấu mọi mục đã đọc; mục đã xử lý xong thì tự hết khỏi danh sách.

### PO · Ưu tiên

Should (GĐ2, FL-29 Should) cho phần nhắc lịch và xin quyền; Could (GĐ3, FL-27 Could) cho lời mời và yêu cầu; Won't cho tin nhắn, người theo dõi cho tới khi có CR. Vì nhắc lịch là phần có nguồn rõ nhất.

### Khung và thao tác

| Khung | Người dùng thấy | Thao tác | Đi tới |
|---|---|---|---|
| RD-05 | Thẻ Tất cả: nhắc 30 phút trước hoạt động, hai người cùng sửa, phương án AI đã xong, tin nhắn, người theo dõi; nút Đọc hết | Chạm một dòng; Đọc hết | Nhắc: RD-57; cùng sửa: RD-13i; phương án: RD-62; tin nhắn: RD-03b; theo dõi: RD-08; tại chỗ |
| RD-05b | Thẻ Lời mời vào chuyến, nút Nhận lời và Từ chối | Nhận lời; Từ chối | RD-05h; tại chỗ, snackbar |
| RD-05c | Thẻ Yêu cầu: người xin vào chuyến, nút Đồng ý và Từ chối | Đồng ý hoặc Từ chối | Tại chỗ, dòng mất; RD-13 |
| RD-05d | Thẻ Yêu cầu khi không có ai xin vào | Không có | Không đi đâu |
| RD-05e | Người mới, chưa bật thông báo: khối mời bật | Bấm Bật | RD-05f |
| RD-05f | Hộp hỏi quyền gửi thông báo của máy | Cho phép; Không cho phép | RD-05; RD-05e |
| RD-05g | Nhắc trên màn khoá: nơi kế tiếp, 30 phút nữa, thời gian đi | Chạm thông báo | RD-66 |
| RD-05h | Đã nhận lời: vào Thành viên của chuyến bạn bè, có nút Rời | Rời chuyến; mở lịch | RD-11; RD-63 |

### Frontend · Trạng thái

- Đang tải: skeleton dòng thông báo.
- Rỗng: "Chưa có thông báo" theo từng thẻ, như RD-05d.
- Lỗi: ST-ERROR và "Thử lại".
- Mất mạng: ST-OFFLINE và "Thử lại".

### Frontend · Component và token

- `Tabs`, `ListRow`, `Avatar`, `Button` cặp Đồng ý, Từ chối, `Banner` mời bật, `Dialog` của hệ thống, `Snackbar`, `StateView`, `Mascot`.
- Token: dòng chưa đọc nền `--color-primary-container`; nhắc lịch có icon đồng hồ.
- Chuyển động: dòng bị xử lý thu lại `--motion-base`.

### Frontend · Nhãn dữ liệu thiếu và quyền

- Thời gian đi chưa đo được ghi "chưa xác định".
- Quyền gửi thông báo (Android 13 trở lên) chỉ xin khi người dùng bấm Bật; từ chối thì danh sách trong app vẫn đủ.
- Thông báo màn khoá không chứa vị trí chính xác.

### Backend · Dữ liệu

- Thông báo (RD-05): loại (nhắc hoạt động, lời mời, yêu cầu vào chuyến, hai người cùng sửa, phương án AI đã xong, tin nhắn, người theo dõi), thời điểm, đã đọc, đích mở.
- Lời mời (RD-05b), yêu cầu xin vào (RD-05c, RD-05d): người gửi, chuyến, hạn, trạng thái.
- Nhắc 30 phút trước hoạt động kèm thời gian đi (RD-05g): `Activity.startTime`, `Leg.duration`.
- Xin quyền gửi thông báo (RD-05e, RD-05f): đăng ký token thiết bị đẩy.
- Nhận lời, vào chuyến bạn bè, rời được (RD-05h).

### Backend · API

| Việc | Endpoint (METHOD path) | Contract (file § mục) | Ghi chú |
|---|---|---|---|
| Biết phương án AI đã xong | GET /api/app/v1/planner/plan-jobs/{jobId} | itinerary-api.md §2.2 | GĐ1 chỉ hỏi định kỳ, không đẩy |
| Dữ liệu cho lời nhắc | GET /api/app/v1/itinerary/trips/{tripId}/itinerary | itinerary-api.md §2.7 | Giờ hoạt động, thời gian chặng; lời nhắc cục bộ trên máy được nếu không có máy chủ đẩy |
| Hộp thông báo, đọc hết | chưa có contract | — | Phân trang |
| Đăng ký token thiết bị | chưa có contract | — | Token đẩy là dữ liệu thiết bị, khai Data safety |
| Đồng ý, từ chối lời mời, yêu cầu | chưa có contract | — | collab-api; POST có `Idempotency-Key` |

### Lệch cần xử lý

**Contract**

- Thông báo đẩy: rule 02 ghi GĐ1 không dùng đẩy, FL-29 là GĐ2. Đề xuất: để giai đoạn sau; cần ADR chọn dịch vụ đẩy (FCM) và thêm dependency qua duyệt.
- Hộp thông báo trong app: chưa có. Đề xuất: notification-api mới.
- Lời mời, yêu cầu: phụ thuộc collab-api (RD-13).
- "Hai người cùng sửa": contract hiện chỉ có `409 ITINERARY_VERSION_CONFLICT` cho người gửi sau, không báo người kia. Đề xuất: CR khi có collab-api.

**Page spec**

Chưa có page spec. MASTER P8 xếp nhắc lịch và nhóm ngoài GĐ1.

### Prompt giao việc

```text
/task-write
Bối cảnh: App Android AI Travel Planner (Flutter). Màn RD-05 Thông báo. Làm phần GĐ2: khung 05e, 05f, 05g và dòng Nhắc lịch ở khung 05 (FL-29). Phần GĐ3 (khung 05b, 05c, 05d, 05h, FL-27) tách task sau. Dòng tin nhắn và người theo dõi: không build, lập phiếu CR riêng.
Mục tiêu: nhắc 30 phút trước hoạt động kèm thời gian đi, kể cả trên màn khoá; chỉ xin quyền thông báo khi người dùng bấm bật.
Phạm vi khung: 05 (chỉ dòng nhắc lịch và phương án AI đã xong), 05e, 05f, 05g.
Ràng buộc: rule 01 (no spec no code, test( đỏ trước feat(, không sửa expected value cho xanh, không thêm dependency ngoài 02-tech-stack.md, không đổi kiến trúc; thông báo đẩy cần ADR và contract nên nếu chưa có thì dừng và nêu hai phương án); rule 08 (page spec chưa có cho màn này, cần commit design({page}) hoặc chủ dự án chốt tại chỗ có ghi vết); quyền xin đúng lúc kèm giải thích, từ chối thì tính năng khác vẫn chạy; không log token, email, vị trí; đủ 4 trạng thái; nhãn dữ liệu thiếu đúng chữ; contract chỉ đọc, thiếu field thì ESCALATION.md.
AC:
1. Bấm bật thông báo thì mới xin quyền; chưa có chuyến thì chưa từng xin.
2. Còn 30 phút tới giờ bắt đầu thì nhắc kèm thời gian đi, kể cả màn khoá, theo giờ địa phương.
3. Từ chối quyền thì vẫn xem được hộp thông báo, không xin lại ngay.
4. Đọc hết thì đánh dấu đã đọc; mục đã xử lý xong thì tự hết.
Đầu ra mong muốn: màn hộp thông báo phần GĐ2, test unit và widget, journal ghi; câu hỏi mở cần chốt: nhà cung cấp thông báo đẩy (feature-list.md mục 6 dòng PRD).
Cách kiểm: flutter test test/features/notifications và flutter analyze sạch; ảnh chụp máy thật cạnh export các khung 05e, 05f, 05g; thử trên máy thật nhắc đúng 30 phút.
```

---

## RD-06 Chi tiết địa điểm

Mã travel-connect: FL-10, FL-11, FL-12, FL-25 · OnDetour: OFL-19, OFL-29 · File: [man-06.js](man-06.js) · 13 khung

### Giai đoạn

Màn trộn. Khung 06, 06d, 06e, 06f, 06g, 06h (phần thêm vào chuyến), 06i: GĐ1 (FL-10 feature-list.md:50, FL-11 :51, FL-12 :52, FL-30 :70; F-GD1-21 đến 23 PRD-GD1.md:204 đến 206; page spec place-detail.md). Khung 06b (phần đánh giá), 06c (check-in của mọi người), 06k (chấm sao), 06l (có trong lịch trình của ai), và phần "Lưu kèm ghi chú" ở khung 06h: GĐ3 (FL-25 feature-list.md:65; riêng việc lưu địa điểm kèm ghi chú là suy luận từ RD-36m, chưa có nguồn riêng). Khung 06m (báo đóng cửa), 06n (đề xuất chỉnh sửa): Ngoài phạm vi (cần CR), vì OFL-29 không có FL (spikes/research/ondetour/feature-list.md:58).

### PO · User story

- Là du khách, tôi muốn xem ảnh, điểm, giờ mở cửa, thời lượng, chi phí của một nơi, để quyết định có đưa vào lịch hay không.
- Là du khách, tôi muốn thêm nơi này vào một chuyến đã có, để không phải nhập lại.
- Là du khách (GĐ3), tôi muốn chấm sao và xem check-in của người khác, để biết nơi đó có đáng đi.

### PO · Tiêu chí chấp nhận

1. Khi người dùng mở một nơi thì hệ thống hiện ảnh, điểm, giờ mở cửa, thời lượng gợi ý, chi phí, trang nhà cung cấp (nếu có) và bản đồ.
2. Nếu nơi thiếu giờ mở cửa, thời lượng hoặc giá (khung 06g) thì hệ thống ghi "chưa xác định" cho từng mục thiếu và không hiện 0.
3. Khi người dùng chọn thêm vào chuyến (khung 06h, 06i) thì hệ thống hiện danh sách chuyến để chọn; thiếu thời lượng thì nơi vào "gợi ý chưa xếp giờ".
4. Khi mở quán ăn (06e) hoặc chỗ ở (06f) thì hệ thống hiện món hoặc giá phòng theo loại; thiếu giá thì "chưa gồm" khi tính chi phí.
5. Khi mở liên kết nhà cung cấp thì hệ thống mở trang ngoài, không đặt chỗ, không thanh toán, không theo dõi lượt bấm (FL-30).
6. Khi người dùng chấm sao 1 đến 5 (GĐ3, khung 06k) thì hệ thống lưu đánh giá của người dùng và cập nhật điểm.

### PO · Ưu tiên

Must (GĐ1, FL-11 Must) cho thông tin tham quan; Should cho chỗ ở và ăn uống (FL-10, FL-12); Could cho liên kết nhà cung cấp (FL-30); Should GĐ3 cho đánh giá (FL-25). Vì đây là màn người dùng dùng để quyết định thêm nơi vào lịch.

### Khung và thao tác

| Khung | Người dùng thấy | Thao tác | Đi tới |
|---|---|---|---|
| RD-06 | Một nơi tham quan: ảnh lớn, điểm, giờ mở cửa, thời lượng, chi phí, nút lưu, gửi, Chỉ đường, Check-in | Bấm "Lưu hoặc thêm"; gửi; Chỉ đường; Check-in | RD-06h; RD-09f; Google Maps ngoài app; RD-50 |
| RD-06b | Bản đồ nhỏ đứng yên, khối đánh giá có chấm sao | Chạm sao; Chỉ đường | RD-06k; Google Maps |
| RD-06c | Lưới check-in của mọi người ở nơi này | Chạm một bài | RD-09d |
| RD-06d | Khối Gần đây: nơi trong 15 km, gần trước | Chạm một nơi | RD-06 của nơi đó |
| RD-06e | Quán ăn: món, giá mỗi người, giờ mở cửa | Lưu hoặc thêm | RD-06h |
| RD-06f | Chỗ ở: giá mỗi đêm, khoảng cách | Thêm vào chuyến | Sheet chọn chuyến, thành chỗ nghỉ của chuyến |
| RD-06g | Nơi còn thiếu thông tin, ghi rõ từng chỗ thiếu | Đề xuất chỉnh sửa | RD-06n |
| RD-06h | Sheet lưu hoặc thêm: Lưu kèm ghi chú, Thêm vào chuyến | Chọn Thêm vào chuyến | RD-06i |
| RD-06i | Sheet chọn chuyến chưa đi xong, báo trước chuyến ở xa | Chạm một chuyến | Sheet chọn ngày giờ như RD-63m |
| RD-06k | Sheet chấm sao và viết đánh giá | Gửi; xoá đánh giá | RD-06b, snackbar |
| RD-06l | Sheet "Có trong lịch trình của ai" | Chạm một lịch | RD-10 |
| RD-06m | Sheet báo đóng cửa | Gửi | RD-06, snackbar; ghi vào RD-42i |
| RD-06n | Sheet đề xuất chỉnh sửa | Gửi | RD-06, snackbar "Đã gửi đề xuất. Cảm ơn bạn" |

### Frontend · Trạng thái

- Đang tải: skeleton ảnh đầu và bảng thông tin.
- Rỗng: không áp dụng; khối Check-in và Gần đây trống thì ẩn khối, không để khoảng trắng.
- Lỗi: ST-ERROR và "Thử lại".
- Mất mạng: ST-OFFLINE và "Thử lại".

### Frontend · Component và token

- `PlaceDetail`, ảnh đầu kiểu `photohead`, `IconButton` trên ảnh có nền trắng, `RatingInput`, `MapView` nhỏ, `ListRow`, `BottomSheet`, `ChipGroup`, `Snackbar`. Liên kết nhà cung cấp dùng dòng mở trang ngoài.
- Token: điểm `t-title-md`; nhãn "Ước tính" `--color-info`; khối cảnh báo `--color-warning-container`.
- Chuyển động: thanh trên đổi nền khi cuộn qua ảnh, `--motion-base`.

### Frontend · Nhãn dữ liệu thiếu và quyền

- Giờ mở cửa, giá, món, đánh giá thiếu ghi "chưa xác định"; không hiện `0 đ`. Thời lượng thiếu thì khi thêm vào chuyến nơi này nằm ở "gợi ý chưa xếp giờ".
- Mọi số tiền gắn "Ước tính" và nguồn.
- Chỉ đường mở app bản đồ ngoài, không xin vị trí. Check-in xin máy ảnh ở RD-50b.

### Backend · Dữ liệu

- Một nơi (RD-06, RD-06e, RD-06f): `Place` — `name`, `type`, `coordinates`, `openingHours`, `visitDuration`, `price`, `rating`, `ratingCount`, `dishes` (quán ăn), `providerUrl`, `source`, `updatedAt`.
- Ảnh nơi (RD-06): chưa có field (B-06).
- Địa chỉ, số điện thoại: chưa có field.
- Đánh giá người dùng, chấm sao (RD-06b, RD-06k): sao, nội dung, người viết.
- Check-in của mọi người (RD-06c), có trong lịch trình của ai (RD-06l).
- Gần đây (RD-06d): nơi lân cận theo toạ độ.
- Nơi thiếu thông tin (RD-06g): dùng `status = unknown`.
- Lưu kèm ghi chú, thêm vào chuyến (RD-06h, RD-06i): danh sách chuyến của tôi, ngày, giờ.
- Báo đóng cửa (RD-06m), đề xuất sửa (RD-06n).

### Backend · API

| Việc | Endpoint (METHOD path) | Contract (file § mục) | Ghi chú |
|---|---|---|---|
| Lấy một nơi theo id | chưa có contract | — | place-api chỉ có tìm theo điểm đến; mở từ lịch trình thì dùng `Activity.place` đã có |
| Tìm nơi (mở từ tìm kiếm) | GET /api/app/v1/place/destinations/{destinationId}/places | place-api.md §2.1 | |
| Chọn chuyến để thêm | GET /api/app/v1/trip/trips | trip-api.md §2.3 | |
| Thêm nơi vào lịch | GET /api/app/v1/itinerary/trips/{tripId}/itinerary rồi PUT /api/app/v1/itinerary/trips/{tripId}/itinerary/activities | itinerary-api.md §2.7, §2.8 | PUT gửi toàn bộ ngày + `version`; `409` thì tải lại; nơi phải thuộc điểm đến của chuyến (`ITINERARY_PLACE_NOT_ALLOWED`) |
| Mở trang nhà cung cấp | — (link ngoài) | place-api.md §3.1 `providerUrl` | Không gắn tham số, không ghi lượt bấm |
| Chấm sao, viết đánh giá | chưa có contract | — | UGC, cần báo cáo |
| Gần đây, check-in, có trong lịch của ai | chưa có contract | — | |
| Lưu nơi kèm ghi chú | chưa có contract | — | saved-api |
| Báo đóng cửa, đề xuất sửa | chưa có contract | — | contribution-api (dùng chung RD-42) |

### Lệch cần xử lý

**Contract**

- Ảnh nơi: B-06, place-api chưa có. Đề xuất: CR place-api (kèm nguồn, giấy phép ảnh).
- GET một nơi theo id: chưa có. Đề xuất: CR place-api (additive, minor).
- Địa chỉ: `Place` không có. Đề xuất: CR place-api.
- `rating` hiện là điểm của nguồn ngoài (ADR-E04), không phải đánh giá người dùng app. Trộn hai nguồn cần quy tắc. Đề xuất: ESCALATION cho chủ dự án trước khi CR.
- Thêm nơi ngoài điểm đến của chuyến bị chặn (`ITINERARY_PLACE_NOT_ALLOWED`). App phải lọc chuyến hợp lệ ở RD-06i. Không cần CR.
- Gần đây, check-in, lịch của ai, lưu, báo đóng cửa: để giai đoạn sau.

**Page spec**

`place-detail`: spec là `BottomSheet` chỉ có bảng thông tin và liên kết nhà cung cấp; RD-06 là màn đầy đủ, thêm đánh giá, check-in, gần đây, lưu, gửi, báo đóng cửa (cộng đồng, ngoài GĐ1). Spec có "Lựa chọn {k} trong {n}" và "tính theo lựa chọn 1" khi mở từ phương án; RD-06 chưa thấy hai dòng này.

### Prompt giao việc

```text
/task-write
Bối cảnh: App Android AI Travel Planner (Flutter). Màn RD-06 Chi tiết địa điểm. Làm phần GĐ1: khung 06, 06d, 06e, 06f, 06g, 06h (chỉ thêm vào chuyến), 06i. FL-10, FL-11, FL-12, FL-30. Khung GĐ3 (06b đánh giá, 06c, 06k, 06l, lưu kèm ghi chú) để task sau. Khung 06m, 06n: không build, lập phiếu CR riêng.
Mục tiêu: người dùng xem đủ thông tin một nơi, thấy đúng chỗ thiếu dữ liệu, và thêm nơi vào một chuyến đã có.
Phạm vi khung: 06 (tham quan), 06d (gần đây), 06e (quán ăn), 06f (chỗ ở), 06g (thiếu thông tin), 06h và 06i (chọn chuyến để thêm).
Ràng buộc: rule 01 (no spec no code, test( đỏ trước feat(, không sửa expected value cho xanh, không thêm dependency, không đổi kiến trúc); rule 08 (page spec place-detail.md, đọc cả export gốc, token và component lấy từ MASTER.md); đủ 4 trạng thái; nhãn "chưa xác định", "chưa gồm", "ước tính chưa đủ", "gợi ý chưa xếp giờ", không hiện 0 thay cho không biết; tiền VND định dạng 1.250.000 đ; contract chỉ đọc, thiếu field thì ESCALATION.md; liên kết nhà cung cấp chỉ mở trang ngoài, không đặt chỗ, không theo dõi lượt bấm; không gọi trực tiếp dịch vụ dữ liệu địa điểm.
AC:
1. Mở nơi thì hiện ảnh, điểm, giờ mở cửa, thời lượng, chi phí, bản đồ, liên kết nhà cung cấp.
2. Thiếu giờ mở cửa, thời lượng hoặc giá thì ghi chưa xác định đúng mục, không hiện 0.
3. Thêm vào chuyến thì chọn chuyến; thiếu thời lượng thì nơi vào gợi ý chưa xếp giờ.
4. Quán ăn và chỗ ở hiện món hoặc giá theo loại; thiếu giá thì chưa gồm khi tính chi phí.
5. Liên kết nhà cung cấp mở trang ngoài, không theo dõi lượt bấm.
Đầu ra mong muốn: màn Chi tiết địa điểm phần GĐ1, repository giả và thật đổi bằng override provider, test unit và widget, journal ghi.
Cách kiểm: flutter test test/features/itinerary và flutter analyze sạch; ảnh chụp máy thật cạnh export các khung 06, 06e, 06f, 06g, 06i; một ca nơi thiếu cả giờ mở cửa và giá.
```

---

## RD-08 Trang người khác

Mã travel-connect: FL-25, FL-27 · OnDetour: OFL-26, OFL-27, OFL-28 · File: [man-08.js](man-08.js) · 11 khung

### Giai đoạn

GĐ3 (FL-25 feature-list.md:65, FL-27 feature-list.md:67; DANH-MUC.md:50). Mọi khung 08 đến 08l thuộc GĐ3. Nút "Nhắn tin" mở RD-03 nên phụ thuộc phiếu CR của RD-03 (Ngoài phạm vi). Mô tả FL-25 hẹp hơn màn (không nêu theo dõi, chặn, bản đồ thành phố đã tới), xem câu hỏi mở số 3 ở cuối file.

### PO · User story

- Là du khách, tôi muốn xem trang của một người khác với bài check-in và chuyến đã chia sẻ, để biết họ đi đâu và học cách họ lên lịch.
- Là trưởng nhóm một chuyến, tôi muốn mời người này vào chuyến của tôi từ trang của họ, để không phải tìm lại tên.
- Là người dùng, tôi muốn ẩn bài, chặn hoặc báo cáo một người, để kiểm soát điều mình thấy.

### PO · Tiêu chí chấp nhận

1. Khi người dùng mở trang người khác thì hệ thống hiện giới thiệu, số người theo dõi, lượt thích, nút theo dõi, và các thẻ bài, chuyến đi (khung 08, 08c, 08d).
2. Nếu người này chưa có bài công khai thì hệ thống hiện trạng thái rỗng (khung 08e).
3. Khi người dùng chạm một thành phố trên bản đồ thì hệ thống hiện các bài thuộc thành phố đó (khung 08f).
4. Khi người dùng chọn "Mời vào chuyến đi" thì hệ thống hiện các chuyến mà người dùng là trưởng nhóm (khung 08h); người đang đi cùng bạn hiện nhãn riêng (khung 08b).
5. Khi người dùng chặn một người thì hệ thống yêu cầu xác nhận, ẩn bài của người đó và hiện trạng thái "đã chặn" kèm lối bỏ chặn (khung 08i, 08k).
6. Khi người dùng báo cáo thì hệ thống ghi nhận lý do và không tự xoá nội dung (khung 08l).

### PO · Ưu tiên

Should (FL-25 Should) cho xem trang, theo dõi, báo cáo; Could cho mời vào chuyến (FL-27 Could). Vì chỉ có giá trị khi đã có nội dung cộng đồng ở GĐ3.

### Khung và thao tác

| Khung | Người dùng thấy | Thao tác | Đi tới |
|---|---|---|---|
| RD-08 | Trang một người: ảnh, tên, người theo dõi, lượt thích, nút Theo dõi và Nhắn tin, bản đồ thành phố đã tới, tab Bài và Chuyến đi | Theo dõi; Nhắn tin; mở bản đồ lớn; nút ba chấm | Tại chỗ; RD-03g; bản đồ lớn như RD-36k; RD-08g |
| RD-08b | Khối "Chuyến đi cùng nhau" khi đang đi cùng người này | Chạm chuyến | RD-63 |
| RD-08c | Tab Bài: lưới bài công khai | Chạm một bài | RD-09d |
| RD-08d | Tab Chuyến đi: lịch đã chia sẻ | Chạm một lịch | RD-10 |
| RD-08e | Người chưa có bài công khai | Không có | Không đi đâu |
| RD-08f | Sheet một thành phố trên bản đồ, các bài ở đó | Chạm một bài | RD-09d |
| RD-08g | Menu: Ẩn bài, Mời vào chuyến đi, Chặn, Báo cáo | Chọn một việc | RD-08h, RD-08i, RD-08l |
| RD-08h | Sheet chọn chuyến để mời | Chạm chuyến | RD-08, snackbar đã mời |
| RD-08i | Hộp thoại chặn, nói rõ sẽ bỏ theo dõi | Chặn; Huỷ | RD-08k; RD-08 |
| RD-08k | Trang đã chặn, thu gọn, nút Bỏ chặn | Bỏ chặn | RD-08 |
| RD-08l | Sheet báo cáo chọn lý do | Gửi | RD-08, snackbar |

### Frontend · Trạng thái

- Đang tải: skeleton đầu trang và lưới.
- Rỗng: RD-08e, một câu, không nút.
- Lỗi: ST-ERROR và "Thử lại".
- Mất mạng: ST-OFFLINE và "Thử lại".

### Frontend · Component và token

- `Avatar`, `Button` Theo dõi và Nhắn tin, `Tabs`, `MapView` nhỏ, `PostCard` dạng lưới, `Dialog` phá huỷ, `BottomSheet`, `Snackbar`, `StateView`, `Mascot`.
- Token: bản đồ đã tới dùng `--color-primary` cho ghim; nút Chặn `--color-error`.

### Frontend · Nhãn dữ liệu thiếu và quyền

- Chỉ hiện bài người đó để công khai. Không có nhãn thiếu riêng.
- Không xin quyền.
- Ghim thành phố có nhãn đọc tên và số bài.

### Backend · Dữ liệu

- Hồ sơ công khai (RD-08): tên, tên người dùng, ảnh đại diện, giới thiệu, số người theo dõi, lượt thích.
- Đang đi cùng bạn (RD-08b): chuyến chung.
- Bài của người này (RD-08c), chuyến đi chia sẻ (RD-08d), chưa có bài (RD-08e).
- Bản đồ thành phố đã tới, chạm một thành phố (RD-08f).
- Tuỳ chọn (RD-08g): ẩn bài, chặn (RD-08i, RD-08k), bỏ chặn, báo cáo (RD-08l).
- Mời vào chuyến đi (RD-08h).
- Theo dõi, nhắn tin.

### Backend · API

| Việc | Endpoint (METHOD path) | Contract (file § mục) | Ghi chú |
|---|---|---|---|
| Hồ sơ người khác | chưa có contract | — | Chỉ trả field công khai; không bao giờ trả email |
| Theo dõi, bỏ theo dõi | chưa có contract | — | Idempotent theo cặp người |
| Bài, chuyến của người này | chưa có contract | — | Phân trang; lọc theo quyền xem |
| Chặn, bỏ chặn, báo cáo | chưa có contract | — | POST báo cáo có `Idempotency-Key` |
| Mời vào chuyến | chưa có contract | — | collab-api |
| Nhắn tin | chưa có contract | — | chat-api |

### Lệch cần xử lý

**Contract**

- `Account` chỉ có `id`, `email`, `signInMethods`, `emailVerification`, `consent`, `createdAt`; không có tên hiển thị, tên người dùng, ảnh. Đề xuất: CR account-api hoặc profile-api mới.
- Theo dõi, chặn, báo cáo: chưa có. Đề xuất: social-api; chặn phải lọc ở mọi domain (feed, chat, tìm).
- Bản đồ thành phố đã tới: suy từ chuyến đã đi hoặc check-in, cần quyết nguồn. Đề xuất: ESCALATION.
- Ngoài GĐ1.

**Page spec**

Chưa có page spec. MASTER P5 ghi không màn nào hiện dữ liệu người dùng khác; RD-08 trái nguyên tắc này, cần phiếu CR.

### Prompt giao việc

```text
/task-write
Bối cảnh: App Android AI Travel Planner (Flutter). Màn RD-08 Trang người khác, 11 khung 08 đến 08l. FL-25, FL-27 (GĐ3, bắt đầu chỉ sau cổng M2). Nút Nhắn tin chỉ dựng vỏ, không nối (RD-03 ngoài phạm vi).
Mục tiêu: xem trang một người khác, theo dõi, mời vào chuyến, ẩn bài, chặn, bỏ chặn, báo cáo.
Phạm vi khung: 08 đến 08l.
Ràng buộc: rule 01 (no spec no code, test( đỏ trước feat(, không sửa expected value cho xanh, không thêm dependency, không đổi kiến trúc); rule 08 (chưa có page spec cho màn, cần commit design({page}) hoặc chủ dự án chốt tại chỗ có ghi vết; đọc cả export gốc; token từ MASTER.md); đủ 4 trạng thái (khung 08e là rỗng); nhãn dữ liệu thiếu đúng chữ; contract chỉ đọc, field người theo dõi, chặn, báo cáo chưa có thì ESCALATION.md; Q-08 (tiêu chí vi phạm) chưa chốt nên chặn và báo cáo chỉ ghi nhận; không log email, vị trí; Luật 91/2025: bản đồ thành phố đã tới là dữ liệu vị trí, cần chủ dự án chốt trước khi build.
AC:
1. Mở trang thì hiện giới thiệu, số theo dõi, lượt thích, nút theo dõi, thẻ bài và chuyến.
2. Chưa có bài công khai thì hiện trạng thái rỗng.
3. Chạm một thành phố trên bản đồ thì hiện các bài của thành phố đó.
4. Mời vào chuyến thì chỉ hiện chuyến mà người dùng là trưởng nhóm.
5. Chặn thì xác nhận, ẩn bài, hiện trạng thái đã chặn và lối bỏ chặn.
6. Báo cáo thì ghi lý do, không tự xoá nội dung.
Đầu ra mong muốn: màn Trang người khác, repository giả và thật đổi bằng override provider, test unit và widget, journal ghi.
Cách kiểm: flutter test test/features/profile và flutter analyze sạch; ảnh chụp máy thật cạnh export các khung 08, 08e, 08g, 08i, 08k, 08l.
```

---

## RD-09 Bài đăng và bình luận

Mã travel-connect: FL-25 · OnDetour: OFL-26, OFL-28 · File: [man-09.js](man-09.js) · 8 khung

### Giai đoạn

Khung 09, 09b, 09c, 09d, 09e, 09g, 09h: GĐ3 (FL-25 feature-list.md:65, phần tương tác, Could; DANH-MUC.md:47). Khung 09f "Gửi cho bạn bè": Ngoài phạm vi (cần CR), vì gửi cho bạn bè và nhóm đi qua RD-03 (OFL-33 không có FL).

### PO · User story

- Là du khách, tôi muốn bình luận ngay trên bảng tin, để phản hồi nhanh mà không phải mở bài.
- Là du khách, tôi muốn xem bài đầy đủ với điểm chấm từng mặt, để biết nơi đó đáng đi hay không.
- Là du khách, tôi muốn thêm một nơi trong bài vào chuyến của tôi, để không phải nhập lại.

### PO · Tiêu chí chấp nhận

1. Khi bài chưa có bình luận (khung 09b) thì hệ thống hiện trạng thái rỗng kèm ô viết bình luận.
2. Khi người dùng trả lời một bình luận (khung 09c) thì hệ thống gắn câu trả lời dưới bình luận gốc.
3. Khi người dùng thích hoặc xoá bình luận của mình thì hệ thống cập nhật số lượng ngay; bình luận của người khác không xoá được.
4. Khi mở bài đầy đủ (khung 09d, 09e) thì hệ thống hiện điểm chấm đồ ăn, giá cả, không gian, dịch vụ và bình luận trong bài.
5. Khi người dùng chọn "Thêm nơi này vào chuyến đi" (khung 09g) thì hệ thống hiện danh sách chuyến để chọn, và chỉ thêm khi người dùng xác nhận.
6. Khi người dùng báo cáo bình luận (khung 09h) thì hệ thống ghi nhận lý do và ẩn bình luận với riêng người báo.

### PO · Ưu tiên

Could (GĐ3, FL-25 tương tác là Could). Vì bình luận chỉ có ý nghĩa khi bảng tin RD-60 đã chạy.

### Khung và thao tác

| Khung | Người dùng thấy | Thao tác | Đi tới |
|---|---|---|---|
| RD-09 | Tấm bình luận trượt lên trên bảng tin: danh sách bình luận, ô viết | Gõ rồi gửi; thích; Trả lời; giữ một bình luận | Tại chỗ; RD-09c; menu xoá hoặc báo cáo |
| RD-09b | Bài chưa có bình luận, ô viết sẵn sàng | Gõ bình luận đầu | RD-09 |
| RD-09c | Đang trả lời: câu trả lời đứng dưới câu gốc, ô ghi tên người được trả lời | Gửi | RD-09 |
| RD-09d | Bài đầy đủ: ảnh, nơi, điểm chấm bốn mặt, lời kể, nút thích, bình luận, gửi, lưu, thêm nơi vào chuyến | Chạm nơi; chạm người đăng; các nút | RD-06; RD-08; RD-09e, RD-09f, RD-09g |
| RD-09e | Tấm bình luận mở trong bài đầy đủ | Gửi bình luận | RD-09d |
| RD-09f | Sheet gửi cho bạn bè hoặc nhóm chuyến, chọn nhiều nơi nhận | Gửi | RD-09d, snackbar; tin hiện ở RD-03g |
| RD-09g | Sheet chọn chuyến chưa xong để thêm nơi | Chạm chuyến | RD-09d, snackbar; nơi vào "gợi ý chưa xếp giờ" của RD-63 |
| RD-09h | Sheet báo cáo một bình luận | Gửi | RD-09, snackbar |

### Frontend · Trạng thái

- Đang tải: skeleton ba bình luận; bài đầy đủ skeleton ảnh.
- Rỗng: RD-09b, "Chưa có bình luận".
- Lỗi: gửi lỗi giữ chữ trong ô, snackbar có "Thử lại".
- Mất mạng: MSG-NET trong tấm; nút gửi vô hiệu, giữ bản đang viết.

### Frontend · Component và token

- `PostCard`, `BottomSheet`, `Composer`, `ListRow`, `Avatar`, `RatingInput` chỉ đọc, `Dialog`, `Snackbar`, `StateView`, `Mascot`.
- Token: câu trả lời lùi vào `--space-6`; tim đã thích `--color-error`.
- Chuyển động: tấm trượt `--motion-slow`; tim nảy `--motion-spring`.

### Frontend · Nhãn dữ liệu thiếu và quyền

- Nơi thêm vào chuyến mà chưa có giờ hay thời lượng thì nằm ở "gợi ý chưa xếp giờ".
- Không xin quyền.
- Tim đọc trạng thái đã thích; bình luận đọc tên, giờ, nội dung.

### Backend · Dữ liệu

- Bài check-in (RD-09d): ảnh, cảm nghĩ, nơi, điểm chấm từng mặt, chi phí, người đăng.
- Bình luận (RD-09, RD-09b, RD-09c, RD-09e): nội dung, người viết, trả lời bình luận nào, thích, xoá.
- Gửi cho bạn bè hoặc nhóm (RD-09f).
- Thêm nơi trong bài vào chuyến (RD-09g): `placeId` + chuyến của tôi.
- Báo cáo bình luận (RD-09h).

### Backend · API

| Việc | Endpoint (METHOD path) | Contract (file § mục) | Ghi chú |
|---|---|---|---|
| Đọc bài, bình luận | chưa có contract | — | Phân trang |
| Viết, trả lời, thích, xoá bình luận | chưa có contract | — | POST có `Idempotency-Key` |
| Báo cáo bình luận | chưa có contract | — | moderation |
| Gửi cho bạn bè | chưa có contract | — | chat-api |
| Chọn chuyến để thêm nơi | GET /api/app/v1/trip/trips | trip-api.md §2.3 | |
| Thêm nơi vào lịch | PUT /api/app/v1/itinerary/trips/{tripId}/itinerary/activities | itinerary-api.md §2.8 | Chỉ khi nơi có trong dữ liệu điểm đến của chuyến |

### Lệch cần xử lý

**Contract**

- Bài, bình luận, thích: chưa có. Đề xuất: post-api (social), để giai đoạn sau.
- Nơi trong bài do người dùng tự đặt tên (RD-50) không có `placeId` thì không thêm vào lịch được. Đề xuất: quyết cùng RD-18g (nơi nhập tay), ESCALATION.

**Page spec**

Chưa có page spec. Cộng đồng ngoài GĐ1 (MASTER P8).

### Prompt giao việc

```text
/task-write
Bối cảnh: App Android AI Travel Planner (Flutter). Màn RD-09 Bài đăng và bình luận. FL-25 (GĐ3, bắt đầu chỉ sau cổng M2). Làm khung 09, 09b, 09c, 09d, 09e, 09g, 09h. Khung 09f (gửi cho bạn bè, qua RD-03): không build, lập phiếu CR riêng.
Mục tiêu: bình luận, trả lời, thích, xoá, báo cáo bình luận; xem bài đầy đủ; thêm nơi trong bài vào chuyến.
Phạm vi khung: 09, 09b, 09c, 09d, 09e, 09g, 09h.
Ràng buộc: rule 01 (no spec no code, test( đỏ trước feat(, không sửa expected value cho xanh, không thêm dependency, không đổi kiến trúc); rule 08 (chưa có page spec cho màn, cần commit design({page}) hoặc chủ dự án chốt tại chỗ có ghi vết; đọc cả export gốc; token từ MASTER.md); đủ 4 trạng thái (09b là rỗng); nhãn dữ liệu thiếu đúng chữ; contract chỉ đọc, bình luận chưa có trong contract thì ESCALATION.md; Q-08 chưa chốt nên báo cáo chỉ ghi nhận; thêm nơi vào chuyến là người dùng quyết, không tự đổi lịch trình.
AC:
1. Bài chưa có bình luận thì hiện trạng thái rỗng kèm ô viết.
2. Trả lời thì gắn dưới bình luận gốc.
3. Thích hoặc xoá bình luận của mình thì cập nhật số ngay; không xoá được bình luận của người khác.
4. Bài đầy đủ hiện điểm chấm bốn mặt và bình luận.
5. Thêm nơi vào chuyến thì chọn chuyến và chỉ thêm khi xác nhận.
6. Báo cáo bình luận thì ghi lý do và ẩn với người báo.
Đầu ra mong muốn: màn bình luận và bài đầy đủ, test unit và widget, journal ghi.
Cách kiểm: flutter test test/features/community và flutter analyze sạch; ảnh chụp máy thật cạnh export các khung 09, 09b, 09d, 09g, 09h.
```

---

## RD-10 Chuyến được chia sẻ

Mã travel-connect: FL-25, FL-26 · OnDetour: OFL-24, OFL-25, OFL-26, OFL-28 · File: [man-10.js](man-10.js) · 10 khung

### Giai đoạn

GĐ3 (FL-25 feature-list.md:65, FL-26 feature-list.md:66; DANH-MUC.md:48). Mọi khung 10 đến 10k thuộc GĐ3. FL-26 chỉ dùng nội dung công khai do FL-25 tạo ra (feature-list.md:104). Khung 10h, 10i (nhờ AI chỉnh) thuộc FL-26 "điều chỉnh theo người dùng"; số ngày, số người, ngân sách khớp FL-04, FL-05. Nút "Video" của OFL-24 gắn RD-15 (ngoài phạm vi).

### PO · User story

- Là du khách, tôi muốn xem một chuyến người khác đã chia sẻ theo kiểu câu chuyện hoặc kiểu gọn, để hiểu họ đi thế nào.
- Là du khách, tôi muốn chép nguyên chuyến đó thành chuyến của tôi, để bắt đầu từ một lịch trình có sẵn.
- Là du khách, tôi muốn nhờ AI chỉnh chuyến đó theo số ngày, số người, ngân sách của tôi, để vừa với điều kiện của mình.

### PO · Tiêu chí chấp nhận

1. Khi người dùng mở một chuyến được chia sẻ thì hệ thống hiện kiểu câu chuyện hoặc lịch trình gọn tuỳ lựa chọn (khung 10, 10b, 10c) và cho xem bản đồ (khung 10e).
2. Khi người dùng chọn "Dùng lịch này" (khung 10f) thì hệ thống tạo một bản sao thành chuyến của người dùng, giữ nguyên chuyến gốc, và báo đã chép (khung 10g).
3. Khi người dùng nhờ AI chỉnh (khung 10h) thì hệ thống hiện bản đề xuất theo số ngày, số người, ngân sách đã nhập; người dùng xem và chỉ nhận khi bấm đồng ý.
4. Nếu AI không đáp ứng được một điều kiện (khung 10i) thì hệ thống nêu rõ điều kiện nào chưa đáp ứng và giữ nguyên bản chép.
5. Khi chi phí của chuyến gốc thiếu giá thì hệ thống ghi "chưa gồm" hoặc "ước tính chưa đủ", không hiện 0.
6. Khi người dùng xem bài của chính mình như người khác thấy (khung 10k) thì hệ thống hiện đúng phần đã chọn chia sẻ ở RD-14.

### PO · Ưu tiên

Should (GĐ3, FL-25 và FL-26 Should). Vì đây là cách dữ liệu cộng đồng quay lại hỗ trợ lập lịch, nhưng chỉ chạy được khi RD-14 đã đăng bài.

### Khung và thao tác

| Khung | Người dùng thấy | Thao tác | Đi tới |
|---|---|---|---|
| RD-10 | Chuyến của người khác: ảnh bìa, người đăng, Theo dõi, thích, lưu, chia sẻ, nút "Dùng lịch này" | Dùng lịch này; Chia sẻ; ba chấm | RD-10f; sheet gửi như RD-09f; menu ẩn, báo cáo |
| RD-10b | Kiểu câu chuyện: các nơi so le hai bên, nối bằng đường chấm | Đổi kiểu; chạm một nơi | RD-10c; RD-06 |
| RD-10c | Lịch trình gọn: mỗi ngày một bảng giờ và tên | Đổi kiểu | RD-10b |
| RD-10d | Tấm bình luận của chuyến | Gửi bình luận | RD-10 |
| RD-10e | Bản đồ chuyến được chia sẻ | Chạm ghim; quay lại | RD-56 mượn chuyến; RD-10 |
| RD-10f | Sheet Dùng lịch này: Chép nguyên, Nhờ AI chỉnh | Chép nguyên; Nhờ AI chỉnh | RD-10g; RD-10h |
| RD-10g | Đã chép thành chuyến của bạn, nút mở chuyến | Mở chuyến | RD-63 |
| RD-10h | Màn Nhờ AI chỉnh, chọn sẵn số ngày, số người, ngân sách theo chuyến gốc | Đổi điều khác mình rồi bấm lên lịch | RD-61 |
| RD-10i | AI chỉnh xong, ghi rõ điều không đáp ứng được và đã bỏ gì | Xem phương án | RD-62 |
| RD-10k | Bài của bạn như người khác thấy, chỉ phần đã cho xem | Sửa phần người xem thấy | RD-14c |

### Frontend · Trạng thái

- Đang tải: skeleton ảnh bìa và ba dòng nơi.
- Rỗng: chuyến đã gỡ hoặc ẩn: "Chuyến này không còn được chia sẻ." và nút về.
- Lỗi: ST-ERROR và "Thử lại"; chép lỗi thì snackbar "Thử lại".
- Mất mạng: ST-OFFLINE và "Thử lại".

### Frontend · Component và token

- `TripCard` đầu trang, `Avatar`, `Button` primary "Dùng lịch này", `ChipGroup` chọn kiểu xem, `ActivityRow` gọn, `LegRow`, `BottomSheet`, `Snackbar`, `AiMark` ở lối Nhờ AI chỉnh.
- Token: đường chấm `--color-ai-outline`; ngày `t-title-md`.
- Chuyển động: đường chấm vẽ bằng `--motion-route`.

### Frontend · Nhãn dữ liệu thiếu và quyền

- Người đăng không cho xem chi phí thì không hiện khối chi phí, không hiện 0. Chặng thiếu quãng đường ghi "chưa xác định".
- Không xin quyền.
- Kiểu câu chuyện cần thứ tự đọc theo giờ, không theo vị trí trái phải.

### Backend · Dữ liệu

- Chuyến của người khác (RD-10, RD-10b, RD-10c): chủ chuyến, ngày, điểm đến, lịch từng ngày, ảnh, chi phí (theo phần chủ chuyến cho xem).
- Thích, lưu, theo dõi, bình luận (RD-10d), ẩn, báo cáo.
- Bản đồ (RD-10e): điểm và tuyến.
- Dùng lịch này (RD-10f, RD-10g): chép thành chuyến của tôi.
- Nhờ AI chỉnh theo số ngày, số người, ngân sách (RD-10h); điều không đáp ứng được (RD-10i).
- Bài của bạn như người khác thấy (RD-10k).

### Backend · API

| Việc | Endpoint (METHOD path) | Contract (file § mục) | Ghi chú |
|---|---|---|---|
| Xem chuyến chia sẻ | chưa có contract | — | Đọc bằng link hoặc công khai; tôn trọng phần bị ẩn |
| Bản đồ chuyến chia sẻ | chưa có contract | — | route-api §2.1 chỉ cho chuyến của chính người gọi |
| Chép thành chuyến của tôi | chưa có contract | — | POST có `Idempotency-Key`; cần tạo cả `Trip` lẫn `Itinerary` |
| Nhờ AI chỉnh | chưa có contract | — | Job async như plan-jobs, trả danh sách điều không đáp ứng |
| Xem trước bài của tôi | chưa có contract | — | share-api |

### Lệch cần xử lý

**Contract**

- Chép lịch trình: `POST /trip/trips` tạo chuyến không có lịch; itinerary chỉ sinh qua chọn phương án. Không có đường tạo lịch từ bản có sẵn. Đề xuất: CR itinerary-api (endpoint chép) — cần ADR vì đổi vòng đời lịch trình.
- AI chỉnh: plan-jobs không nhận lịch nguồn của người khác. Đề xuất: CR itinerary-api, kèm khai dữ liệu gửi AI.
- Chuyến chia sẻ, bình luận: share-api, post-api. Để giai đoạn sau.

**Page spec**

Chưa có page spec. Cộng đồng ngoài GĐ1 (MASTER P8, P5).

### Prompt giao việc

```text
/task-write
Bối cảnh: App Android AI Travel Planner (Flutter). Màn RD-10 Chuyến được chia sẻ, 10 khung (10, 10b đến 10k). FL-25, FL-26 (GĐ3, bắt đầu chỉ sau cổng M2). Nút Video: chỉ dựng vỏ ẩn, không nối RD-15.
Mục tiêu: xem chuyến người khác (kiểu câu chuyện, kiểu gọn, bản đồ), chép thành chuyến của mình, nhờ AI chỉnh theo số ngày, số người, ngân sách.
Phạm vi khung: 10 đến 10k.
Ràng buộc: rule 01 (no spec no code, test( đỏ trước feat(, không sửa expected value cho xanh, không thêm dependency, không đổi kiến trúc); rule 08 (chưa có page spec cho màn, cần commit design({page}) hoặc chủ dự án chốt tại chỗ có ghi vết; đọc cả export gốc; token từ MASTER.md); đủ 4 trạng thái; nhãn dữ liệu thiếu "chưa xác định", "chưa gồm", "ước tính chưa đủ"; contract chỉ đọc, thiếu field thì ESCALATION.md; AI đề xuất, người dùng quyết định, không tự đổi lịch trình; ngưỡng tương đồng Q-30 chưa chốt nên không xếp hạng gợi ý.
AC:
1. Mở chuyến thì hiện kiểu câu chuyện hoặc gọn, có bản đồ.
2. Dùng lịch này thì tạo bản sao thành chuyến của người dùng, chuyến gốc giữ nguyên, báo đã chép.
3. Nhờ AI chỉnh thì hiện bản đề xuất theo số ngày, số người, ngân sách; chỉ nhận khi bấm đồng ý.
4. AI không đáp ứng được điều kiện thì nêu rõ điều kiện đó và giữ nguyên bản chép.
5. Thiếu giá thì ghi chưa gồm hoặc ước tính chưa đủ, không hiện 0.
6. Xem bài của mình như người khác thì hiện đúng phần đã chọn chia sẻ.
Đầu ra mong muốn: màn Chuyến được chia sẻ, test unit và widget, journal ghi; nêu rõ contract nào cần cho chép chuyến và AI chỉnh.
Cách kiểm: flutter test test/features/itinerary và flutter analyze sạch; ảnh chụp máy thật cạnh export các khung 10, 10b, 10c, 10g, 10i.
```

---

## RD-11 Chuyến đi của tôi

Mã travel-connect: FL-15 · OnDetour: OFL-12, OFL-13 · File: [man-11.js](man-11.js) · 10 khung

### Giai đoạn

Khung 11, 11b, 11c, 11d, 11f (và 11e): GĐ1 (FL-15 feature-list.md:55, F-GD1-26 và F-GD1-27 PRD-GD1.md:214 đến 215; page spec trip-list.md và trip-detail.md). Khung 11e (đổi ảnh bìa): GĐ1, suy luận vì OFL-12 gần FL-15 nhưng FL-15 không nêu ảnh bìa. Trạng thái "chờ AI, chờ chọn phương án" trong khung 11: GĐ1 (FL-07, AC-F14.8). Khung 11g (ghi chú và việc cần làm), 11h, 11i, 11k (kỷ niệm): Ngoài phạm vi (cần CR), vì OFL-13 không có FL (spikes/research/ondetour/feature-list.md:42).

### PO · User story

- Là du khách, tôi muốn thấy chuyến đang đi, sắp đi và đã đi ở một chỗ, để mở lại nhanh.
- Là du khách, tôi muốn sửa, đổi ảnh bìa hoặc xoá một chuyến, để danh sách đúng với thực tế.
- Là du khách vừa gửi yêu cầu AI, tôi muốn thấy chuyến đó đang chờ hoặc cần chọn phương án, để quay lại đúng bước.

### PO · Tiêu chí chấp nhận

1. Khi người dùng mở màn thì hệ thống nhóm chuyến thành đang đi, sắp đi, đã đi; chưa có chuyến thì hiện trạng thái rỗng kèm lối tạo chuyến (khung 11, 11b).
2. Khi chuyến đang chờ AI hoặc chờ chọn phương án thì hệ thống hiện đúng trạng thái đó, đọc từ máy chủ, và chạm vào thì mở RD-61 hoặc RD-62.
3. Khi người dùng mở tuỳ chọn của chuyến (khung 11c, 11d) thì hệ thống cho sửa thông tin (mở RD-31), chia sẻ (RD-14), xuất (RD-16), xoá.
4. Khi người dùng chọn xoá (khung 11f) thì hệ thống yêu cầu xác nhận trước và sau khi xoá thì chuyến và lịch trình không còn (AC-F27.3).
5. Nếu chuyến đã có lịch trình mà ngày hoặc điểm đến đổi thì hệ thống giữ lịch cũ, gắn cảnh báo không khớp và gợi ý tạo lại, không tự sửa (AC-F27.4).
6. Khi người dùng đổi ảnh bìa (khung 11e) thì hệ thống chỉ đổi ảnh bìa, không đổi lịch trình.

### PO · Ưu tiên

Must (GĐ1, FL-15 Must). Phần ghi chú, việc cần làm, kỷ niệm: Won't cho tới khi có CR. Vì mở lại và quản lý chuyến là điều kiện để mọi màn sau chuyến dùng được.

### Khung và thao tác

| Khung | Người dùng thấy | Thao tác | Đi tới |
|---|---|---|---|
| RD-11 | Chuyến đi của tôi: nhóm Đang đi (ảnh lớn, việc kế tiếp), Sắp đi, Đã đi; nhãn trạng thái AI đang lên lịch trình, Chờ chọn phương án, Lịch trình chưa khớp; nút Ví, nút cộng | Chạm một chuyến; nút cộng; Ví; ba chấm | RD-63, RD-61, RD-62 hoặc RD-31 theo trạng thái; RD-31n; RD-22l; RD-11c |
| RD-11b | Chưa có chuyến nào: La Cà, nút "Lên lịch với AI" và "Tự điền thông tin" | Một trong hai nút | RD-01; RD-31b |
| RD-11c | Menu một chuyến: Quản lý chuyến đi, Đổi ảnh bìa, Xoá chuyến đi | Chọn một việc | RD-11d, RD-11e, RD-11f |
| RD-11d | Quản lý chuyến: tab Thành viên, Bình chọn, Hoạt động, Quản lý; dòng Trò chuyện, Chia sẻ, Đổi ảnh bìa, Điểm đến và ngày đi, Nhìn lại, Xuất lịch trình, Xoá | Chạm một dòng hoặc tab | RD-03b, RD-14, RD-11e, RD-31i, RD-15, RD-16, RD-11f; RD-13, RD-13e, RD-13i |
| RD-11e | Sheet lưới ảnh để đổi ảnh bìa | Chạm một ảnh | RD-11d, snackbar "Đã đổi ảnh bìa" |
| RD-11f | Hộp thoại xoá nêu hậu quả, nút Huỷ và Xoá đỏ | Xoá; Huỷ | RD-11; RD-11d |
| RD-11g | Tab Ghi chú: việc cần làm có ô tick, ghi chú, ô gõ đổi loại | Gõ rồi thêm; tick; chạm một mục | Tại chỗ; sheet sửa ghi chú |
| RD-11h | Tab Kỷ niệm chưa có ảnh: nút Chụp và Chọn ảnh | Chụp; Chọn ảnh | Máy ảnh rồi RD-11k; sheet ảnh rồi RD-11k |
| RD-11i | Tab Kỷ niệm có lưới ảnh và tiêu đề | Chạm một ảnh; thêm ảnh | RD-11k |
| RD-11k | Sheet một kỷ niệm: ảnh lớn, tiêu đề, lời kể, xoá | Sửa chữ; Xoá ảnh | RD-11i, snackbar |

### Frontend · Trạng thái

- Đang tải: skeleton ba thẻ chuyến.
- Rỗng: RD-11b.
- Lỗi: ST-ERROR "Không tải được danh sách chuyến đi." kèm mã tham chiếu và "Thử lại".
- Mất mạng: ST-OFFLINE theo MASTER P6. Bản dùng khi mất mạng ở RD-39i là việc GĐ2.

### Frontend · Component và token

- `TripCard`, `TripStatus`, `Banner` nhắc xác minh email (RD-72d), `Button`, `IconButton` ba chấm, `Tabs`, `BottomSheet`, `Dialog` phá huỷ, `Snackbar`, `StateView`, `Mascot`.
- Token: nhãn AI `--color-ai`; nhãn chưa khớp `--color-warning` kèm icon; nút cộng nổi `--elevation-sheet`.
- Chuyển động: tab đổi `--motion-base`; nút cộng nảy `--motion-spring`.

### Frontend · Nhãn dữ liệu thiếu và quyền

- Nhãn trạng thái lấy từ lifecycle chuyến; không đoán. Chưa có số người thì không hiện ô Người đi.
- Máy ảnh xin khi bấm Chụp ở Kỷ niệm; chọn ảnh dùng trình chọn ảnh của hệ thống.
- Thẻ chuyến đọc một câu: điểm đến, trạng thái, số ngày.

### Backend · Dữ liệu

- Danh sách (RD-11, RD-11b): `TripSummary`; tab đang đi, sắp đi, đã đi suy từ `startDate`, `endDate` so với hôm nay; trạng thái chờ AI, chờ chọn từ `planning`.
- Tên chuyến, ảnh bìa (RD-11, RD-11e): chưa có field.
- Quản lý chuyến (RD-11c, RD-11d): sửa điểm đến, ngày (sang RD-31), xoá (RD-11f).
- Ghi chú và việc cần làm (RD-11g): nội dung, đã xong.
- Kỷ niệm (RD-11h, RD-11i, RD-11k): ảnh, thời điểm, nơi, chú thích.
- Lời nhắc xác minh email ở danh sách (RD-72d dùng chung): `Account.emailVerification`.

### Backend · API

| Việc | Endpoint (METHOD path) | Contract (file § mục) | Ghi chú |
|---|---|---|---|
| Danh sách chuyến | GET /api/app/v1/trip/trips | trip-api.md §2.3 | Không có lọc theo tab; App phải tải hết trang rồi chia |
| Chi tiết chuyến | GET /api/app/v1/trip/trips/{tripId} | trip-api.md §2.4 | |
| Xoá chuyến | DELETE /api/app/v1/trip/trips/{tripId} | trip-api.md §2.6 | Gọi lại `404` coi như đã xoá |
| Đổi ảnh bìa | chưa có contract | — | Cần upload ảnh |
| Ghi chú, việc cần làm | chưa có contract | — | |
| Kỷ niệm | chưa có contract | — | Ảnh lấy từ check-in (RD-50) |

### Lệch cần xử lý

**Contract**

- `GET /trips` không có tham số lọc thời gian (đang đi, sắp đi, đã đi). Người nhiều chuyến phải tải nhiều trang. Đề xuất: CR trip-api (thêm query lọc, additive).
- Tên chuyến, ảnh bìa: không có trong `Trip`. Đề xuất: CR trip-api + media-api.
- Ghi chú, việc cần làm, kỷ niệm: chưa có. Đề xuất: CR trip-api mở rộng hoặc trip-notes-api; để giai đoạn sau.
- Xoá chuyến khi có thành viên khác (RD-13): `DELETE` hiện xoá luôn. Đề xuất: quyết cùng collab-api.

**Page spec**

- `trip-list`: spec là tab gốc có `BottomNav` hai mục và xếp mới trước; RD-11 là màn con có nút quay lại, chia Đang đi, Sắp đi, Đã đi. Chip spec "Đang tạo", RD ghi "AI đang lên lịch trình". `TripCard` spec có dòng ngân sách, RD hiện số ngày và số người.
- `trip-detail`: RD không có màn chi tiết riêng cho chuyến chưa có lịch, chạm vào mở RD-31; xoá nằm ở menu và Quản lý.
- Kỷ niệm, Ghi chú, Ví, Rời chuyến không có trong spec.

### Prompt giao việc

```text
/task-write
Bối cảnh: App Android AI Travel Planner (Flutter). Màn RD-11 Chuyến đi của tôi. Làm khung 11, 11b, 11c, 11d, 11e, 11f (FL-15, F-GD1-26, F-GD1-27). Khung 11g, 11h, 11i, 11k (ghi chú, việc cần làm, kỷ niệm): không build, lập phiếu CR riêng vì OFL-13 không có FL.
Mục tiêu: danh sách chuyến theo trạng thái, trạng thái chờ AI và chờ chọn phương án, quản lý, đổi ảnh bìa, xoá có xác nhận.
Phạm vi khung: 11, 11b, 11c, 11d, 11e, 11f.
Ràng buộc: rule 01 (no spec no code, test( đỏ trước feat(, không sửa expected value cho xanh, không thêm dependency, không đổi kiến trúc); rule 08 (page spec trip-list.md và trip-detail.md, đọc cả export gốc, token và component từ MASTER.md); đủ 4 trạng thái (11b là rỗng); nhãn dữ liệu thiếu đúng chữ; contract chỉ đọc, ảnh bìa chưa có field thì ESCALATION.md; trạng thái job đọc từ máy chủ, không giữ cục bộ (AC-F14.8); không CSDL cục bộ ở GĐ1; không tự sửa lịch trình khi đổi ngày hoặc điểm đến.
AC:
1. Nhóm chuyến thành đang đi, sắp đi, đã đi; chưa có chuyến thì hiện rỗng kèm lối tạo.
2. Chuyến chờ AI hoặc chờ chọn phương án hiện đúng trạng thái, chạm thì mở RD-61 hoặc RD-62.
3. Tuỳ chọn cho sửa, chia sẻ, xuất, xoá.
4. Xoá thì xác nhận trước; sau xoá chuyến và lịch trình không còn.
5. Đổi ngày hoặc điểm đến khi đã có lịch trình thì giữ lịch cũ, gắn cảnh báo không khớp, gợi ý tạo lại.
6. Đổi ảnh bìa chỉ đổi ảnh bìa.
Đầu ra mong muốn: màn Chuyến đi của tôi, test unit và widget, journal ghi.
Cách kiểm: flutter test test/features/trip_create và flutter analyze sạch (coverage luồng tạo chuyến từ 85%); ảnh chụp máy thật cạnh export các khung 11, 11b, 11d, 11f.
```

---

## RD-13 Đi cùng nhau

Mã travel-connect: FL-27 · OnDetour: OFL-30, OFL-31 · File: [man-13.js](man-13.js) · 12 khung

### Giai đoạn

GĐ3 (FL-27 feature-list.md:67, Could; OFL-30, OFL-31; DANH-MUC.md:31). Mọi khung 13 đến 13m thuộc GĐ3. Q-09 (quyền giải quyết xung đột, lịch sử phiên bản) chưa chốt (feature-list.md:112) nên khung 13i và 13m chưa có luật đầy đủ. Mời bằng tên người dùng (khung 13c) phụ thuộc tên người dùng ở RD-36, mà sửa hồ sơ đó đang là Ngoài phạm vi.

### PO · User story

- Là trưởng nhóm, tôi muốn mời người vào chuyến bằng tên người dùng hoặc mã, để cùng lập lịch.
- Là thành viên, tôi muốn bình chọn giữa các lựa chọn của nhóm, để nhóm chốt nhanh mà không cãi nhau.
- Là thành viên, tôi muốn biết khi hai người cùng sửa một chỗ và chọn bản giữ lại, để không mất thay đổi.

### PO · Tiêu chí chấp nhận

1. Khi trưởng nhóm thêm người (khung 13b, 13c, 13d) thì hệ thống cho ba cách: tên người dùng, mã, và thêm người chưa có tài khoản; lời mời chờ hiện trạng thái, hết hạn thì tự đóng (thời hạn chưa xác định, chưa có nguồn).
2. Khi người dùng nhập mã để xin vào (khung 13k, 13l) thì hệ thống hiện trạng thái chờ được đồng ý; chỉ khi trưởng nhóm duyệt mới vào chuyến.
3. Khi tạo bình chọn (khung 13h) thì hệ thống cho mỗi người một phiếu và cho đổi phiếu đến khi đóng (khung 13e).
4. Nếu hoà phiếu (khung 13f) thì hệ thống để trưởng nhóm đóng và chọn; kết quả đưa vào lịch chỉ khi người dùng xác nhận (khung 13g).
5. Khi hai người cùng sửa một hoạt động (khung 13i, 13m) thì hệ thống ghi vào nhật ký thay đổi và cho chọn bản giữ lại; hệ thống không tự ghi đè.
6. Nếu người dùng không phải trưởng nhóm thì hệ thống không hiện nút đóng bình chọn hay duyệt người xin vào.

### PO · Ưu tiên

Could (GĐ3, FL-27 Could). Vì chuyến đi nhóm là phần mở rộng sau khi lịch trình cá nhân chạy ổn, và còn Q-09.

### Khung và thao tác

| Khung | Người dùng thấy | Thao tác | Đi tới |
|---|---|---|---|
| RD-13 | Tab Thành viên: trưởng nhóm, người đi cùng, người chỉ có tên, lời mời chờ và hết hạn, người xin vào | Thêm người; chạm một người; duyệt người xin vào | RD-13b; sheet một người; tại chỗ |
| RD-13b | Sheet ba cách thêm: tên người dùng, mã, người chưa có tài khoản | Chọn một cách | RD-13c, RD-13d, sheet ghi tên |
| RD-13c | Sheet tìm theo tên người dùng | Chọn người rồi mời | RD-13, snackbar |
| RD-13d | Sheet mã của chuyến: Sao chép, Gửi link, Đổi mã | Sao chép; Gửi; Đổi mã | Tại chỗ, snackbar; bảng chia sẻ của máy |
| RD-13e | Tab Bình chọn: mỗi người một phiếu, đổi được, nút Tạo bình chọn | Bầu; Tạo bình chọn; trưởng nhóm đóng | Tại chỗ; RD-13h; RD-13f hoặc RD-13g |
| RD-13f | Hộp thoại hoà phiếu, trưởng nhóm chọn | Chọn một nơi | RD-13g |
| RD-13g | Bình chọn đã đóng, nơi thắng thay vào bữa tối của ngày | Xem lịch | RD-63 |
| RD-13h | Màn tạo bình chọn: loại, tối đa 5 nơi | Gửi cho cả nhóm | RD-13e, thẻ bình chọn ở RD-03b |
| RD-13i | Tab Hoạt động: nhật ký thay đổi, khối hai người cùng sửa một nơi | Chọn bản giữ lại | RD-63 |
| RD-13k | Màn xin vào chuyến bằng mã, đã dán mã, chỉ thấy tên người tạo | Gửi yêu cầu | RD-13l |
| RD-13l | Chờ được đồng ý, dòng chờ ở danh sách chuyến | Xem trạng thái | RD-11 |
| RD-13m | Lịch trình có banner báo hai người cùng sửa | Chạm banner | RD-13i |

### Frontend · Trạng thái

- Đang tải: skeleton dòng thành viên, thẻ bình chọn.
- Rỗng: chưa ai đi cùng thì một câu và nút "Thêm người"; chưa có bình chọn thì nút "Tạo bình chọn".
- Lỗi: ST-ERROR và "Thử lại"; mời lỗi thì snackbar có "Thử lại".
- Mất mạng: ST-OFFLINE; nút mời và bầu vô hiệu.

### Frontend · Component và token

- `Members`, `ListRow`, `Avatar`, `Tabs`, `ChipGroup`, `BottomSheet`, `Dialog`, `Banner` warning, `Snackbar`, `StateView`, `Mascot`.
- Token: trưởng nhóm có huy hiệu `--color-primary`; lời mời hết hạn `--color-text-muted`; xung đột `--color-warning-container`.

### Frontend · Nhãn dữ liệu thiếu và quyền

- Người chưa có tài khoản chỉ hiện tên đã ghi. Mã dán từ bộ nhớ tạm, Android 13 trở lên hiện thông báo đã đọc bộ nhớ tạm của hệ thống.
- Không xin quyền.
- Phiếu bầu đọc số phiếu và lựa chọn của mình.

### Backend · Dữ liệu

- Thành viên và lời mời (RD-13): người, vai trò (trưởng nhóm), trạng thái lời mời chờ, hết hạn.
- Ba cách thêm người (RD-13b): tên người dùng (RD-13c), mã mời (RD-13d), người chưa có tài khoản.
- Xin vào bằng mã (RD-13k), chờ đồng ý (RD-13l).
- Bình chọn (RD-13e → RD-13h): câu hỏi, lựa chọn, mỗi người một phiếu, đổi phiếu, đóng, chọn khi hoà, đưa vào lịch.
- Nhật ký thay đổi (RD-13i): ai sửa gì, lúc nào.
- Hai người cùng sửa (RD-13i, RD-13m): chọn bản giữ lại.

### Backend · API

| Việc | Endpoint (METHOD path) | Contract (file § mục) | Ghi chú |
|---|---|---|---|
| Phát hiện sửa chồng | PUT /api/app/v1/itinerary/trips/{tripId}/itinerary/activities | itinerary-api.md §2.8 | `409 ITINERARY_VERSION_CONFLICT` + `currentVersion`; chỉ đúng cho một người nhiều thiết bị |
| Đưa lựa chọn bình chọn vào lịch | PUT /api/app/v1/itinerary/trips/{tripId}/itinerary/activities | itinerary-api.md §2.8 | |
| Thành viên, lời mời, mã, xin vào | chưa có contract | — | POST có `Idempotency-Key`; mã mời có hạn, giới hạn tần suất |
| Bình chọn | chưa có contract | — | |
| Nhật ký thay đổi | chưa có contract | — | |

### Lệch cần xử lý

**Contract**

- Mọi contract lọc theo `Account.id` của chủ (R-03): người khác đọc chuyến bị `404`. Cho nhiều người cùng chuyến đổi mô hình quyền toàn hệ. Đề xuất: ADR mới (quyền theo thành viên) + collab-api. Hard rule #6, không tự làm.
- PUT gửi cả lịch trình: hai người sửa hai ngày khác nhau vẫn xung đột. "Chọn bản giữ lại" cần diff theo hoạt động. Đề xuất: CR itinerary-api (thao tác theo từng hoạt động) trong cùng ADR.
- Thêm người chưa có tài khoản: cần gửi lời mời ra ngoài (email, link). Email chỉ qua Backend. Đề xuất: để giai đoạn sau.
- Ngoài GĐ1 (FL-27).

**Page spec**

Chưa có page spec. MASTER P8 xếp nhóm ngoài GĐ1; `ConflictDialog` của MASTER chỉ cho "Tải lại", RD-13i cho chọn bản giữ lại.

### Prompt giao việc

```text
/task-write
Bối cảnh: App Android AI Travel Planner (Flutter). Màn RD-13 Đi cùng nhau, 12 khung (13, 13b đến 13m). FL-27 (GĐ3, bắt đầu chỉ sau cổng M2).
Mục tiêu: thành viên và lời mời (tên người dùng, mã, người chưa có tài khoản), duyệt người xin vào, bình chọn (một phiếu mỗi người, đổi được, trưởng nhóm đóng và chọn khi hoà, đưa vào lịch), nhật ký thay đổi và chọn bản giữ lại khi hai người cùng sửa.
Phạm vi khung: 13 đến 13m.
Ràng buộc: rule 01 (no spec no code, test( đỏ trước feat(, không sửa expected value cho xanh, không thêm dependency, không đổi kiến trúc); rule 08 (chưa có page spec cho màn, cần commit design({page}) hoặc chủ dự án chốt tại chỗ có ghi vết; đọc cả export gốc); đủ 4 trạng thái; nhãn dữ liệu thiếu đúng chữ; contract chỉ đọc, phân quyền nhóm chưa có thì ESCALATION.md và ADR (rule 01 số 6); Q-09 chưa chốt nên khung 13i và 13m dừng ở hỏi chủ dự án trước khi viết luật giải quyết xung đột; không log email, tên người dùng của người mời; đưa kết quả bình chọn vào lịch phải qua xác nhận của người dùng.
AC:
1. Thêm người bằng tên người dùng, mã, hoặc người chưa có tài khoản; lời mời chờ có trạng thái.
2. Xin vào bằng mã thì chờ đồng ý, chỉ vào chuyến khi trưởng nhóm duyệt.
3. Bình chọn: mỗi người một phiếu, đổi được đến khi đóng.
4. Hoà phiếu thì trưởng nhóm đóng và chọn; đưa vào lịch khi xác nhận.
5. Hai người cùng sửa thì ghi nhật ký và cho chọn bản giữ lại, không tự ghi đè.
6. Không phải trưởng nhóm thì không có nút đóng hoặc duyệt.
Đầu ra mong muốn: màn Đi cùng nhau, test unit và widget, journal ghi; ghi rõ câu hỏi mở: thời hạn lời mời, quyền khi xung đột (Q-09).
Cách kiểm: flutter test test/features/group và flutter analyze sạch; ảnh chụp máy thật cạnh export các khung 13, 13b, 13e, 13f, 13i, 13l, 13m.
```

---

## RD-14 Chia sẻ chuyến đi

Mã travel-connect: FL-25 · OnDetour: OFL-32 · File: [man-14.js](man-14.js) · 7 khung

### Giai đoạn

GĐ3 (FL-25 feature-list.md:65, "đăng chuyến đi"; OFL-32; DANH-MUC.md:34). Mọi khung 14 đến 14g thuộc GĐ3. Q-08 (tiêu chí nội dung vi phạm) chưa chốt (feature-list.md:111). Tuỳ chọn hiện "ảnh kỷ niệm" phụ thuộc RD-11 kỷ niệm đang là Ngoài phạm vi.

### PO · User story

- Là du khách, tôi muốn chọn chuyến của mình là riêng tư, chỉ có link hay công khai, để kiểm soát ai xem.
- Là du khách, tôi muốn chọn người xem thấy phần nào (ngày đi, chi phí), để không lộ thứ tôi muốn giữ.
- Là du khách, tôi muốn đăng chuyến lên Khám phá và gỡ lại được, để chia sẻ mà không mất quyền quyết định.

### PO · Tiêu chí chấp nhận

1. Khi chuyến mới tạo thì hệ thống để mức xem mặc định là riêng tư (khung 14).
2. Khi người dùng chọn "chỉ link" (khung 14b) thì hệ thống tạo link, cho chép, gửi, đổi link; link cũ hết hiệu lực khi đổi.
3. Khi người dùng chọn phần người xem thấy (khung 14c) thì hệ thống chỉ hiện các phần đã bật; chi phí thiếu giá hiện "chưa gồm" hoặc "ước tính chưa đủ".
4. Khi người dùng đăng lên Khám phá (khung 14d, 14e) thì hệ thống yêu cầu mức xem công khai và hiện xem trước bài; chỉ đăng khi người dùng xác nhận.
5. Khi người dùng sửa hoặc gỡ bài (khung 14f) thì hệ thống cập nhật hoặc gỡ khỏi Khám phá ngay, chuyến của người dùng không bị xoá.
6. Nếu chuyến chưa có lịch trình (khung 14g) thì hệ thống không cho đăng và nói rõ lý do.

### PO · Ưu tiên

Should (GĐ3, FL-25 Should). Vì là nguồn nội dung cho Khám phá và FL-26.

### Khung và thao tác

| Khung | Người dùng thấy | Thao tác | Đi tới |
|---|---|---|---|
| RD-14 | Sheet chia sẻ ba mức: Riêng tư (đang chọn), Chỉ link, Công khai | Chọn một mức | RD-14b; RD-14d |
| RD-14b | Mức Chỉ link: link, nút Chép, Gửi, Đổi link | Chép; Gửi; Đổi link | Tại chỗ, snackbar "Đã chép link"; bảng chia sẻ của máy; snackbar "Link cũ không mở được nữa" |
| RD-14c | Sheet "Người xem thấy gì": công tắc ngày đi, chi phí, ảnh kỷ niệm | Bật tắt từng phần | RD-14b |
| RD-14d | Màn đăng lên Khám phá: xem trước bài, nhắc ngày đi cho người lạ biết bạn đang ở đâu | Đăng | RD-14e |
| RD-14e | Mức Công khai: đã đăng, nút Sửa bài, Gỡ bài | Xem bài; Gỡ | RD-14f; RD-14 |
| RD-14f | Bài của bạn trong bảng tin Khám phá | Chạm bài | RD-10k |
| RD-14g | Chuyến chưa có lịch trình, chưa chia sẻ được | Bấm xem phương án | RD-62 |

### Frontend · Trạng thái

- Đang tải: nút mức đang chọn có vòng tải; xem trước bài skeleton.
- Rỗng: RD-14g.
- Lỗi: đổi mức lỗi thì giữ mức cũ, snackbar "Thử lại".
- Mất mạng: MSG-NET trong sheet, không đổi mức.

### Frontend · Component và token

- `BottomSheet`, `ListRow` dạng radio, `Switch`, `Button`, `PostCard` xem trước, `Banner` warning nhắc ngày đi, `Snackbar`.
- Token: mức đang chọn `--color-primary-container`; cảnh báo `--color-warning-container`.

### Frontend · Nhãn dữ liệu thiếu và quyền

- Chi phí lấy số đã chi, chưa chi thì số ước tính kèm "Ước tính".
- Không xin quyền. Gửi link dùng bảng chia sẻ của máy.
- Ba mức đọc như nhóm radio.

### Backend · Dữ liệu

- Chế độ chia sẻ (RD-14, RD-14b, RD-14e): riêng tư, chỉ link, công khai.
- Link: chép, gửi, đổi link (thu hồi link cũ).
- Người xem thấy gì (RD-14c): bật tắt ngày đi, chi phí, ảnh kỷ niệm.
- Đăng lên Khám phá (RD-14d, RD-14f): bài, sửa, gỡ.
- Chưa có lịch trình (RD-14g): `Trip.hasItinerary = false`.

### Backend · API

| Việc | Endpoint (METHOD path) | Contract (file § mục) | Ghi chú |
|---|---|---|---|
| Biết chuyến có lịch chưa | GET /api/app/v1/trip/trips/{tripId} | trip-api.md §2.4 | `hasItinerary` |
| Đặt chế độ, phần được xem | chưa có contract | — | |
| Tạo, đổi link | chưa có contract | — | Token link ngẫu nhiên, thu hồi được |
| Đăng, sửa, gỡ bài Khám phá | chưa có contract | — | post-api |

### Lệch cần xử lý

**Contract**

- Chia sẻ: chưa có. Đề xuất: share-api. Mở link cho người chưa đăng nhập cần bề mặt `web` hoặc endpoint không cần đăng nhập — đổi ranh giới hiện tại (Khách không xem chuyến đi, trip-api §2). Đề xuất: ESCALATION + ADR.
- Để giai đoạn sau (FL-25).

**Page spec**

Chưa có page spec. Chia sẻ và cộng đồng ngoài GĐ1 (MASTER P8).

### Prompt giao việc

```text
/task-write
Bối cảnh: App Android AI Travel Planner (Flutter). Màn RD-14 Chia sẻ chuyến đi, 7 khung (14, 14b đến 14g). FL-25 (GĐ3, bắt đầu chỉ sau cổng M2). Tuỳ chọn "ảnh kỷ niệm" ẩn vì RD-11 kỷ niệm là ngoài phạm vi.
Mục tiêu: chọn mức xem (riêng tư, chỉ link, công khai), chọn phần người xem thấy, đăng lên Khám phá, sửa và gỡ bài.
Phạm vi khung: 14 đến 14g.
Ràng buộc: rule 01 (no spec no code, test( đỏ trước feat(, không sửa expected value cho xanh, không thêm dependency, không đổi kiến trúc); rule 08 (chưa có page spec cho màn, cần commit design({page}) hoặc chủ dự án chốt tại chỗ có ghi vết; đọc cả export gốc); đủ 4 trạng thái; nhãn dữ liệu thiếu "chưa xác định", "chưa gồm", "ước tính chưa đủ"; contract chỉ đọc, thiếu field thì ESCALATION.md; Q-08 chưa chốt nên chỉ đăng khi người dùng xác nhận, kiểm duyệt do Backend; link chia sẻ không chứa token; Data safety khai đúng.
AC:
1. Chuyến mới mặc định riêng tư.
2. Chỉ link thì tạo link, chép, gửi, đổi link; link cũ hết hiệu lực.
3. Người xem chỉ thấy phần đã bật; thiếu giá thì chưa gồm hoặc ước tính chưa đủ.
4. Đăng lên Khám phá cần mức công khai và xác nhận sau khi xem trước.
5. Sửa hoặc gỡ bài thì cập nhật ngay, không xoá chuyến.
6. Chưa có lịch trình thì không cho đăng và nói rõ lý do.
Đầu ra mong muốn: màn Chia sẻ chuyến đi, test unit và widget, journal ghi.
Cách kiểm: flutter test test/features/itinerary và flutter analyze sạch; ảnh chụp máy thật cạnh export các khung 14, 14b, 14c, 14d, 14f, 14g.
```

---

## RD-15 Nhìn lại chuyến đi

Mã travel-connect: — · OnDetour: OFL-15 · File: [man-15.js](man-15.js) · 9 khung

### Giai đoạn

Ngoài phạm vi (cần CR). Màn chỉ có OFL-15 (spikes/research/ondetour/feature-list.md:44), cột FL của DANH-MUC.md:36 để trống. SOW loại "video ngắn" (SOW-ai-travel-planner.md:295); chưa rõ câu này chỉ nói video mạng xã hội hay cả video xuất từ chuyến, xem câu hỏi mở số 5.

### PO · User story

- Là du khách đã đi xong, tôi muốn xem lại chuyến như một phim ngắn trên bản đồ, để nhớ lại hành trình.
- Là du khách, tôi muốn xuất phim thành video dọc hoặc vuông, để chia sẻ ngoài app.
- Là du khách có chuyến chưa định vị được nơi nào, tôi muốn biết vì sao chưa có phim, để biết cần làm gì.

### PO · Tiêu chí chấp nhận

1. Khi người dùng mở phim (khung 15) thì hệ thống phát theo các nơi có toạ độ, tuyến đã đi hiện dần, giờ và thẻ nơi đổi theo; chuyển sang ngày mới có cảnh chuyển (khung 15b, 15c).
2. Khi người dùng dừng, phát, kéo thanh thời gian, đổi tốc độ hoặc chọn ngày (khung 15e) thì hệ thống phản hồi ngay.
3. Khi phim hết (khung 15d) thì hệ thống hiện lối xem lại và xuất video.
4. Khi người dùng xuất video dọc hoặc vuông (khung 15f) thì hệ thống hiện đang tạo (khung 15g), rồi báo đã lưu (khung 15h).
5. Nếu chuyến chưa có nơi nào định vị được (khung 15i) thì hệ thống hiện trạng thái rỗng và nói rõ nơi nào thiếu vị trí.

### PO · Ưu tiên

Won't ở phạm vi hiện tại, vì chưa có FL. Nếu CR được duyệt, đề xuất Could: là tính năng ghi nhớ, không ảnh hưởng lập lịch.

### Khung và thao tác

| Khung | Người dùng thấy | Thao tác | Đi tới |
|---|---|---|---|
| RD-15 | Phim trên bản đồ: La Cà ở nơi đầu, thẻ nơi, đồng hồ, thanh thời gian, nút Phát, Tuỳ chọn, Xuất video | Phát hoặc dừng; kéo thanh thời gian | RD-15b |
| RD-15b | Đang đi tới nơi kế, tuyến đã đi hiện dần | Dừng; kéo thanh | Tại chỗ |
| RD-15c | Chuyển cảnh sang ngày mới | Tiếp tục xem | RD-15d |
| RD-15d | Hết phim, nút phát lại | Phát lại; Xuất video | RD-15; RD-15f |
| RD-15e | Sheet tuỳ chọn: tốc độ, chọn ngày | Chọn rồi đóng | RD-15 |
| RD-15f | Sheet xuất video: dọc hoặc vuông | Chọn khổ rồi tạo | RD-15g |
| RD-15g | Đang tạo video 60%, nút Huỷ | Huỷ; chờ | RD-15, snackbar "Đã huỷ tạo video."; RD-15h |
| RD-15h | Đã tạo video: Chia sẻ, đã lưu vào máy | Chia sẻ | Bảng chia sẻ của máy |
| RD-15i | Chưa có gì để nhìn lại: chuyến không có nơi định vị được | Mở Lịch trình | RD-63 |

### Frontend · Trạng thái

- Đang tải: bản đồ xám, nút Phát vô hiệu tới khi có dòng thời gian.
- Rỗng: RD-15i.
- Lỗi: tạo video lỗi thì trong sheet có "Thử lại"; bản đồ lỗi thì ST-ERROR.
- Mất mạng: ST-OFFLINE cho bản đồ nền; video đã lưu vẫn chia sẻ được.

### Frontend · Component và token

- `MapView`, `Mascot` La Cà chạy theo tuyến, thanh tiến trình, `ChipGroup` tốc độ, `BottomSheet`, `Button`, `Snackbar`, `StateView`.
- Token: tuyến `--color-map-day-1…7` theo ngày; `--motion-route` cho tuyến hiện dần.
- Chuyển động: chạy theo nhịp màn hình; máy bật giảm chuyển động thì không tự phát.

### Frontend · Nhãn dữ liệu thiếu và quyền

- Nơi không có toạ độ bị bỏ qua trong phim, đếm và ghi "Không định vị được" ở danh sách.
- Lưu video qua MediaStore, không cần quyền bộ nhớ từ Android 10.
- Thanh thời gian có nhãn và bước kéo bằng phím; thẻ nơi đọc tên và giờ khi đổi.

### Backend · Dữ liệu

- Nơi có toạ độ theo thứ tự từng ngày, tuyến đã đi (RD-15 → RD-15d): `ItineraryMap.days[].points`, `segments[].encodedPolyline`.
- Giờ và thẻ nơi đổi theo: `Activity.startTime`, `place.name`, ảnh check-in.
- Tốc độ, chọn ngày (RD-15e): trên máy.
- Xuất video dọc hoặc vuông (RD-15f → RD-15h): tệp video.
- Chưa có gì để nhìn lại (RD-15i): không có `points`.

### Backend · API

| Việc | Endpoint (METHOD path) | Contract (file § mục) | Ghi chú |
|---|---|---|---|
| Điểm và tuyến | GET /api/app/v1/routing/trips/{tripId}/itinerary/map | route-api.md §2.1 | Bỏ `date` để lấy mọi ngày; đoạn `unavailable` không vẽ đường thẳng |
| Giờ, tên nơi | GET /api/app/v1/itinerary/trips/{tripId}/itinerary | itinerary-api.md §2.7 | |
| Ảnh trên thẻ nơi | chưa có contract | — | Ảnh check-in hoặc ảnh nơi (B-06) |
| Xuất video | chưa có contract | — | Đề xuất dựng trên máy, không cần Backend |

### Lệch cần xử lý

**Contract**

- Phim đi "theo đường": đoạn `unavailable` (chặng liên tỉnh luôn `unavailable`) không được nối thẳng (AC-F32.2). Phim phải nhảy cảnh ở đoạn đó. Không cần CR; ghi vào page spec.
- Ảnh: phụ thuộc B-06 và check-in. Để giai đoạn sau.
- Quay lại bản đồ Mapbox thành video: cần kiểm điều khoản Mapbox. Đề xuất: ESCALATION, thêm vào câu hỏi mở ADR-E05.

**Page spec**

Chưa có page spec.

### Prompt giao việc

```text
Lập phiếu CR (không chạy /task-write, không code) cho màn RD-15 Nhìn lại chuyến đi.
Bối cảnh: prototype RD có phim ngắn trên bản đồ theo các nơi đã đi và xuất video dọc hoặc vuông (OFL-15). Không có FL trace tới màn (DANH-MUC.md:36). SOW mục 8 loại "video ngắn" (SOW-ai-travel-planner.md:295). 9 khung: 15, 15b đến 15i.
Mục tiêu: chủ dự án quyết định đưa hay không, và nếu đưa thì chỉ phần xem phim trong app hay cả xuất video.
Phạm vi khung: 15 đến 15i; tách phần xem phim (không cần dựng tệp) khỏi phần xuất video (15f, 15g, 15h, cần dựng và lưu tệp).
Ràng buộc: phiếu CR theo specs/docs/specflow/NEW-FEATURE-WORKFLOW.md; không build khi chưa duyệt (rule 08 mục "Màn ngoài phạm vi"); không sửa specs/; dùng toạ độ có sẵn của chuyến, thiếu toạ độ thì ghi rõ chưa định vị, không đoán; xuất video ghi vào kho ảnh cần quyền và khai Data safety; thêm plugin phải nêu license và tình trạng bảo trì (00-authority mục C).
Nội dung phiếu phải có: mâu thuẫn với SOW mục 8 và cách đọc; ảnh hưởng dependency (dựng video trên máy hay trên Backend); phụ thuộc RD-56 (bản đồ chuyến đi) và nguồn ảnh (RD-11 kỷ niệm đang ngoài phạm vi); ước lượng công.
AC của phiếu (EARS): khi mở phim thì phát theo các nơi có toạ độ; khi chọn tốc độ hoặc ngày thì phản hồi ngay; khi xuất thì có trạng thái đang tạo và đã lưu; nếu không có nơi định vị được thì hiện trạng thái rỗng.
Đầu ra mong muốn: một file phiếu CR trong specs/afp-ecosystem/ qua PR tiêu đề bắt đầu bằng (ecosystem), kèm dòng DECISIONS.md khi chủ dự án chốt.
Cách kiểm: người duyệt đối chiếu 9 khung với phiếu, không thiếu khung; trích dẫn có file:dòng.
```

---

## RD-16 Xuất lịch trình

Mã travel-connect: — · OnDetour: OFL-14 · File: [man-16.js](man-16.js) · 6 khung

### Giai đoạn

Ngoài phạm vi (cần CR). Màn chỉ có OFL-14 (spikes/research/ondetour/feature-list.md:43), cột FL của DANH-MUC.md:35 để trống. Khung 16c (gửi bảng lịch trình vào trò chuyện của chuyến) còn phụ thuộc RD-03, cũng ngoài phạm vi. Khung 16d, 16e, 16f (mẫu xin visa) có thông tin hộ chiếu, là dữ liệu nhạy cảm, cần cân nhắc riêng ở phiếu CR.

### PO · User story

- Là du khách, tôi muốn xuất lịch trình thành bảng PDF khổ A4, để in hoặc gửi cho người không dùng app.
- Là du khách đi nước ngoài, tôi muốn tạo mẫu xin visa tiếng Anh từ lịch trình, để nộp hồ sơ.
- Là du khách, tôi muốn thông tin hộ chiếu chỉ dùng để tạo tệp mà không bị lưu, để giữ riêng tư.

### PO · Tiêu chí chấp nhận

1. Khi người dùng chọn xuất từ Quản lý chuyến (khung 16) thì hệ thống hiện hai kiểu: bảng lịch trình và lịch trình xin visa.
2. Khi người dùng xem bảng lịch trình (khung 16b) thì hệ thống hiện xem trước khổ A4 và cho bật tắt chi phí ước tính; chỗ thiếu giá ghi "chưa xác định" hoặc "chưa gồm", không hiện 0.
3. Khi người dùng tải PDF thì hệ thống tạo tệp; gửi vào trò chuyện của chuyến (khung 16c) chỉ làm được nếu RD-03 được duyệt.
4. Khi người dùng chọn mẫu xin visa (khung 16d) thì hệ thống yêu cầu thông tin hộ chiếu và mục đích chuyến đi; nếu thiếu thông tin hộ chiếu (khung 16e) thì hệ thống nêu trường còn thiếu và không tạo tệp.
5. Khi tạo xong (khung 16f) thì hệ thống cho tải PDF, ảnh hoặc Word và xem tệp đã tạo; thông tin hộ chiếu không được lưu lại sau khi tạo.

### PO · Ưu tiên

Won't ở phạm vi hiện tại, vì chưa có FL. Nếu CR được duyệt, đề xuất tách đôi: bảng lịch trình PDF là Could, mẫu xin visa là Won't vì dữ liệu hộ chiếu và phạm vi chỉ trong nước (Việt Nam).

### Khung và thao tác

| Khung | Người dùng thấy | Thao tác | Đi tới |
|---|---|---|---|
| RD-16 | Sheet chọn kiểu xuất: Bảng lịch trình, Lịch trình xin visa | Chọn một kiểu | RD-16b; RD-16d |
| RD-16b | Bảng lịch trình xem trước khổ A4, công tắc chi phí ước tính, nút Tải PDF và Gửi | Bật tắt chi phí; Tải PDF; Gửi | Tại chỗ; trình lưu tệp; RD-16c |
| RD-16c | Sheet gửi: vào trò chuyện của chuyến, hoặc ứng dụng khác | Chọn một nơi | RD-16b, snackbar; tin ở RD-03b |
| RD-16d | Mẫu xin visa tiếng Anh: ô hộ chiếu, mục đích, nút tải PDF, ảnh, Word | Điền rồi tải | RD-16f hoặc RD-16e |
| RD-16e | Thiếu thông tin hộ chiếu: lỗi dưới từng ô thiếu | Điền đủ | RD-16f |
| RD-16f | Tệp đã tạo, trang Schedule of Stay | Mở; chia sẻ | Trình xem tệp; bảng chia sẻ |

### Frontend · Trạng thái

- Đang tải: trang A4 skeleton; nút tải có vòng tải khi đang tạo tệp.
- Rỗng: chuyến chưa có lịch trình thì không mở được Xuất (lối vào ẩn ở RD-11d).
- Lỗi: tạo tệp lỗi thì snackbar có "Thử lại", giữ thông tin đã nhập.
- Mất mạng: MSG-NET khi tạo tệp cần máy chủ; xem trước vẫn hiện.

### Frontend · Component và token

- `BottomSheet`, `Switch`, `TextField`, `Button`, `Snackbar`. Trang A4 luôn nền trắng kể cả nền tối.
- Token: lỗi trường `--color-error`; trang xem trước `--elevation-card`.

### Frontend · Nhãn dữ liệu thiếu và quyền

- Chỗ thiếu giá trong bảng ghi "chưa xác định"; nhóm chưa có giá trong tổng ghi "chưa gồm".
- Lưu tệp qua trình lưu của hệ thống, không cần quyền bộ nhớ.
- Thông tin hộ chiếu chỉ ở trong máy để tạo tệp, rời màn là xoá, không ghi log.

### Backend · Dữ liệu

- Bảng lịch trình khổ A4 (RD-16b): ngày, giờ, nơi, chặng, chi phí ước tính; chỗ thiếu ghi "chưa xác định", "chưa gồm" — từ `Itinerary`.
- Bật tắt chi phí ước tính: trên máy.
- Gửi vào trò chuyện của chuyến (RD-16c).
- Mẫu xin visa tiếng Anh (RD-16d → RD-16f): thông tin hộ chiếu (không lưu), mục đích chuyến; tệp PDF, ảnh, Word.

### Backend · API

| Việc | Endpoint (METHOD path) | Contract (file § mục) | Ghi chú |
|---|---|---|---|
| Dữ liệu bảng | GET /api/app/v1/itinerary/trips/{tripId}/itinerary | itinerary-api.md §2.7 | Dùng `costEstimate`, `excludesIntercityTransport` |
| Thông tin chuyến | GET /api/app/v1/trip/trips/{tripId} | trip-api.md §2.4 | |
| Tạo tệp PDF, Word | chưa có contract | — | Đề xuất dựng trên máy |
| Gửi vào chat | chưa có contract | — | chat-api |

### Lệch cần xử lý

**Contract**

- Thông tin hộ chiếu: nếu gửi lên Backend thì thành dữ liệu nhạy cảm phải khai Data safety. Đề xuất: dựng tệp trên máy, không gửi Backend, không lưu; ghi vào page spec. Nếu bắt buộc dựng ở máy chủ ⇒ ESCALATION.
- Mẫu visa tiếng Anh cần tên nơi tiếng Anh; `Place.name` chỉ một chuỗi. Đề xuất: CR place-api (tên theo ngôn ngữ) hoặc giữ tên gốc.
- Dựng PDF, Word trên máy cần thư viện ngoài danh sách 02-tech-stack. Đề xuất: xin duyệt dependency (hard rule #5).
- Gửi vào chat: phụ thuộc chat-api.

**Page spec**

Chưa có page spec.

### Prompt giao việc

```text
Lập phiếu CR (không chạy /task-write, không code) cho màn RD-16 Xuất lịch trình.
Bối cảnh: prototype RD có xuất bảng lịch trình PDF khổ A4 và mẫu xin visa tiếng Anh (OFL-14). Không có FL trace tới màn (DANH-MUC.md:35). Sản phẩm chỉ phục vụ du lịch trong nước (BRD-ai-travel-planner.md:102 loại điểm đến ngoài Việt Nam). 6 khung: 16, 16b đến 16f.
Mục tiêu: chủ dự án quyết định đưa phần nào vào phạm vi: chỉ bảng lịch trình PDF, cả mẫu xin visa, hay không đưa.
Phạm vi khung: 16, 16b, 16c, 16d, 16e, 16f; tách bảng lịch trình (16, 16b, 16c) khỏi mẫu xin visa (16d, 16e, 16f).
Ràng buộc: phiếu CR theo specs/docs/specflow/NEW-FEATURE-WORKFLOW.md; không build khi chưa duyệt (rule 08 mục "Màn ngoài phạm vi"); không sửa specs/; chi phí ghi "chưa xác định", "chưa gồm", không hiện 0; thông tin hộ chiếu không lưu, không log (00-authority mục D, quyền riêng tư); tạo PDF hoặc Word thêm dependency phải nêu license và tình trạng bảo trì (00-authority mục C); ghi tệp ra máy cần khai Data safety.
Nội dung phiếu phải có: mâu thuẫn giữa mẫu visa và phạm vi chỉ trong nước; phương án dựng tệp (trên máy hay Backend) và ảnh hưởng quyền riêng tư; phụ thuộc RD-03 cho khung 16c; ước lượng công.
AC của phiếu (EARS): khi chọn xuất thì có hai kiểu; khi xem bảng thì có xem trước A4 và bật tắt chi phí; nếu thiếu giá thì ghi chưa xác định hoặc chưa gồm; nếu thiếu thông tin hộ chiếu thì nêu trường thiếu và không tạo tệp; sau khi tạo thì không lưu thông tin hộ chiếu.
Đầu ra mong muốn: một file phiếu CR trong specs/afp-ecosystem/ qua PR tiêu đề bắt đầu bằng (ecosystem), kèm dòng DECISIONS.md khi chủ dự án chốt.
Cách kiểm: người duyệt đối chiếu 6 khung với phiếu, không thiếu khung; trích dẫn có file:dòng.
```

---

## RD-18 Thêm vào lịch

Mã travel-connect: FL-10, FL-11, FL-12, FL-16 · OnDetour: OFL-08 · File: [man-18.js](man-18.js) · 8 khung

### Giai đoạn

GĐ1 (FL-10 feature-list.md:50, FL-11 :51, FL-12 :52, FL-16 :56; F-GD1-28 PRD-GD1.md:216; page spec activity-add.md). Mọi khung 18 đến 18h thuộc GĐ1. Tab Tour (khung 18d) trỏ sang RD-19 (FL-30 Could).

### PO · User story

- Là du khách, tôi muốn tìm và thêm nơi tham quan, quán ăn, chỗ ở vào một ngày, để lịch trình có đúng nơi tôi muốn.
- Là du khách, tôi muốn thêm nơi tự nhập hoặc ghim trên bản đồ khi không tìm thấy, để không bị chặn bởi dữ liệu thiếu.
- Là du khách, tôi muốn biết giờ mở cửa khi chọn giờ, để không xếp ngoài giờ.

### PO · Tiêu chí chấp nhận

1. Khi người dùng mở màn thì hệ thống hiện các tab tham quan, quán ăn, chỗ ở, tour kèm gợi ý theo điểm đến của ngày (khung 18, 18b, 18c, 18d).
2. Khi người dùng gõ để tìm (khung 18e) thì hệ thống lọc theo từ khoá, không dấu cũng khớp; không có kết quả thì mở lối nhập thủ công.
3. Khi người dùng chọn một nơi thì hệ thống hiện giờ mở cửa của ngày chọn, gợi ý giờ bắt đầu và cho chọn thời lượng; không xếp ngoài giờ mở cửa đã biết.
4. Nếu nơi chưa có thời lượng (khung 18f) thì hệ thống đưa nơi vào "gợi ý chưa xếp giờ" thay vì lịch có giờ.
5. Khi người dùng nhập thủ công (khung 18g) hoặc ghim vị trí (khung 18h) thì hệ thống tạo hoạt động với tên và vị trí người dùng nhập; nơi thiếu vị trí ghi "chưa xác định".
6. Nếu giờ chọn chồng giờ hoạt động khác thì hệ thống cảnh báo và vẫn cho lưu (FL-16).

### PO · Ưu tiên

Must (GĐ1, FL-11 và FL-16 Must; FL-10, FL-12 Should). Vì thêm nơi bằng tay là đường thoát khi AI xếp chưa đúng ý.

### Khung và thao tác

| Khung | Người dùng thấy | Thao tác | Đi tới |
|---|---|---|---|
| RD-18 | Sheet Thêm vào lịch, thẻ Nơi tham quan: giờ mở cửa, thời lượng, cách bao xa | Chạm một nơi | Sheet chọn ngày giờ như RD-63m |
| RD-18b | Thẻ Quán ăn | Chạm quán | Sheet chọn ngày giờ |
| RD-18c | Thẻ Chỗ ở | Chạm chỗ ở | RD-63, snackbar "Đã đổi chỗ ở sang …" |
| RD-18d | Thẻ Tour | Chạm tour | RD-19b |
| RD-18e | Gõ "bien": kết quả tìm trong mọi loại, gõ không dấu | Chạm kết quả | Sheet chọn ngày giờ |
| RD-18f | Nơi chưa có thời lượng | Thêm | Sheet chọn giờ, nơi đi vào "gợi ý chưa xếp giờ" nếu không nhập thời lượng |
| RD-18g | Sheet nhập thủ công: tên, ghi chú | Lưu | Sheet chọn ngày giờ |
| RD-18h | Sheet ghim vị trí: ghim giữa, kéo bản đồ | Xác nhận vị trí | RD-18g |

### Frontend · Trạng thái

- Đang tải: skeleton danh sách theo thẻ.
- Rỗng: tìm không thấy: "Không tìm thấy địa điểm phù hợp trong dữ liệu của {điểm đến}." và nút xoá ô tìm.
- Lỗi: ST-ERROR trong sheet và "Thử lại".
- Mất mạng: ST-OFFLINE trong sheet.

### Frontend · Component và token

- `BottomSheet` cao, `SearchField`, `Tabs` bốn loại, `PlaceRow`, `ChipGroup`, `MapView` ghim giữa, `Button`, `Snackbar`, `StateView`, `Mascot`.
- Token: giờ mở cửa `t-body-sm`; nhãn thiếu `--color-text-muted` đạt 4,5:1.

### Frontend · Nhãn dữ liệu thiếu và quyền

- Thời lượng thiếu ghi "Chưa có thời lượng"; giờ mở cửa thiếu ghi "chưa xác định". Nơi thiếu thời lượng vào "gợi ý chưa xếp giờ".
- Ghim vị trí không xin quyền vị trí.
- Dòng nơi đọc tên, loại, giờ mở cửa, thời lượng.

### Backend · Dữ liệu

- Tìm nơi tham quan, quán ăn, chỗ ở (RD-18, RD-18b, RD-18c, RD-18e): `Place` theo `type`, `q`.
- Tour (RD-18d): chưa có loại.
- Giờ mở cửa, thời lượng: `openingHours`, `visitDuration`.
- Nơi chưa có thời lượng (RD-18f): `visitDuration.status = unknown` → người dùng tự nhập thời lượng, App tính `endTime`.
- Chọn giờ, ngày: `startTime`, `endTime`, `date`.
- Nhập thủ công (RD-18g), ghim vị trí (RD-18h): tên, toạ độ tự đặt.

### Backend · API

| Việc | Endpoint (METHOD path) | Contract (file § mục) | Ghi chú |
|---|---|---|---|
| Tìm nơi | GET /api/app/v1/place/destinations/{destinationId}/places | place-api.md §2.1 | `type` ∈ `attraction`, `lodging`, `dining`; phân trang |
| Đọc lịch hiện tại | GET /api/app/v1/itinerary/trips/{tripId}/itinerary | itinerary-api.md §2.7 | Lấy `version` |
| Lưu hoạt động mới | PUT /api/app/v1/itinerary/trips/{tripId}/itinerary/activities | itinerary-api.md §2.8 | `id = null`; cảnh báo không chặn; `409` thì tải lại |
| Tìm tour | chưa có contract | — | |
| Nơi nhập tay, ghim vị trí | chưa có contract | — | |

### Lệch cần xử lý

**Contract**

- Nhập thủ công, ghim vị trí: `activities[].placeId` bắt buộc và phải thuộc dữ liệu điểm đến (`ITINERARY_PLACE_NOT_ALLOWED`, R-01). Không thêm được nơi ngoài dữ liệu. Đề xuất: CR itinerary-api (hoạt động tự đặt, không có `placeId`) — cần chủ dự án quyết vì chạm R-01.
- Tour: không có `type = tour`. Đề xuất: CR place-api hoặc tour-api.
- Ảnh nơi trong kết quả: B-06.

**Page spec**

`activity-add`: spec là màn có AppBar "Thêm hoạt động · Ngày {n}", RD là sheet. Spec cấm ô nhập địa điểm tự do (R-01, AC-F28.7); RD-18g và RD-18h cho nhập thủ công và ghim. Spec lọc Tất cả, Tham quan, Ăn uống, Lưu trú; RD thêm Tour. Spec đặt "Gợi ý chưa xếp giờ của chuyến đi" lên đầu danh sách; RD chưa thấy nhóm này trong sheet.

### Prompt giao việc

```text
/task-write
Bối cảnh: App Android AI Travel Planner (Flutter). Màn RD-18 Thêm vào lịch, 8 khung (18, 18b đến 18h). FL-10, FL-11, FL-12, FL-16 (GĐ1, F-GD1-28).
Mục tiêu: người dùng thêm nơi tham quan, quán ăn, chỗ ở vào một ngày bằng tìm kiếm, nhập thủ công hoặc ghim vị trí; thấy giờ mở cửa và chọn giờ.
Phạm vi khung: 18, 18b, 18c, 18e, 18f, 18g, 18h. Tab Tour (18d) chỉ chuyển sang RD-19.
Ràng buộc: rule 01 (no spec no code, test( đỏ trước feat(, không sửa expected value cho xanh, không thêm dependency, không đổi kiến trúc); rule 08 (page spec activity-add.md, đọc cả export gốc, token và component từ MASTER.md); đủ 4 trạng thái; nhãn "chưa xác định", "chưa gồm", "ước tính chưa đủ", "gợi ý chưa xếp giờ"; contract chỉ đọc, thiếu field thì ESCALATION.md; không xếp ngoài giờ mở cửa đã biết, thiếu giờ mở cửa thì cảnh báo; chồng giờ thì cảnh báo, không chặn; bản đồ ghim dùng mapbox_maps_flutter qua file seam; không gọi trực tiếp dịch vụ dữ liệu địa điểm.
AC:
1. Mở màn thì hiện tab và gợi ý theo điểm đến của ngày.
2. Gõ tìm thì lọc, không dấu cũng khớp; không có kết quả thì mở lối nhập thủ công.
3. Chọn nơi thì hiện giờ mở cửa, gợi ý giờ, cho chọn thời lượng, không xếp ngoài giờ mở cửa đã biết.
4. Thiếu thời lượng thì đưa vào gợi ý chưa xếp giờ.
5. Nhập thủ công hoặc ghim vị trí thì tạo hoạt động; thiếu vị trí ghi chưa xác định.
6. Chồng giờ thì cảnh báo, vẫn cho lưu.
Đầu ra mong muốn: màn Thêm vào lịch, repository giả và thật đổi bằng override provider, test unit và widget, journal ghi.
Cách kiểm: flutter test test/features/itinerary và flutter analyze sạch; ảnh chụp máy thật cạnh export các khung 18, 18e, 18f, 18g, 18h.
```

---

## RD-19 Tour

Mã travel-connect: FL-30 · OnDetour: OFL-21 · File: [man-19.js](man-19.js) · 5 khung

### Giai đoạn

GĐ1 (FL-30 feature-list.md:70, Could; F-GD1-25 PRD-GD1.md:208; DANH-MUC.md:28). Mọi khung 19 đến 19e thuộc GĐ1. FL-30 chỉ nói "liên kết tĩnh tới trang nhà cung cấp"; danh sách tour, giá gồm và chưa gồm, thêm vào lịch là phần mở rộng, nguồn dữ liệu tour chưa có trong FL-35, suy luận, chưa có nguồn riêng (câu hỏi mở số 11).

### PO · User story

- Là du khách, tôi muốn xem các tour quanh điểm đến, để cân nhắc đưa vào lịch.
- Là du khách, tôi muốn mở trang nhà cung cấp để đặt tour ở đó, để app không giữ tiền hay thông tin thanh toán của tôi.
- Là du khách, tôi muốn thêm tour vào lịch của một ngày, để thấy tour trong chi phí và giờ.

### PO · Tiêu chí chấp nhận

1. Khi người dùng mở màn thì hệ thống hiện danh sách tour theo điểm đến của chuyến (khung 19); không có tour thì hiện trạng thái rỗng.
2. Khi người dùng mở một tour (khung 19b) thì hệ thống hiện ảnh, điểm nổi bật, giá gồm và chưa gồm; giá thiếu ghi "chưa xác định".
3. Khi người dùng chọn đọc tiếp (khung 19c) thì hệ thống mở trang nhà cung cấp bên ngoài; hệ thống không đặt chỗ, không thanh toán, không theo dõi lượt bấm, không gắn affiliate.
4. Khi người dùng thêm tour vào lịch (khung 19d) thì hệ thống chọn ngày, giờ rồi thêm; chi phí tour thiếu giá thì tính vào "chưa gồm".
5. Nếu tour đã có trong lịch (khung 19e) thì hệ thống hiện trạng thái "đã có trong lịch" và không thêm trùng.

### PO · Ưu tiên

Could (GĐ1, FL-30 Could). Vì tour không cần cho lập lịch cơ bản và giá chưa chắc có đủ nguồn.

### Khung và thao tác

| Khung | Người dùng thấy | Thao tác | Đi tới |
|---|---|---|---|
| RD-19 | Danh sách tour quanh điểm đến: ảnh, giá, điểm | Chạm một tour | RD-19b |
| RD-19b | Một tour: ảnh, điểm nổi bật, thời lượng, giá gồm và chưa gồm, nút Thêm vào lịch | Thêm vào lịch; cuộn | RD-19d; RD-19c |
| RD-19c | Cuối trang: liên kết trang nhà cung cấp, ghi app không đặt chỗ | Mở trang nhà cung cấp | Trình duyệt ngoài |
| RD-19d | Sheet chọn ngày và giờ cho tour | Lưu | RD-19e |
| RD-19e | Nút đổi thành "Đã có trong lịch" | Quay lại | RD-63 hoặc sheet RD-18d còn nguyên chữ đang tìm |

### Frontend · Trạng thái

- Đang tải: skeleton thẻ tour.
- Rỗng: "Chưa có tour quanh điểm đến này."
- Lỗi: ST-ERROR và "Thử lại".
- Mất mạng: ST-OFFLINE.

### Frontend · Component và token

- `PlaceTile`, `PlaceDetail`, ảnh đầu `photohead`, `Button`, `IconButton` trên ảnh, `BottomSheet`. Liên kết ngoài có icon mũi tên ra ngoài.
- Token: giá `t-money` kèm "Ước tính"; chưa gồm `--color-text-secondary`.

### Frontend · Nhãn dữ liệu thiếu và quyền

- Khoản không nằm trong giá ghi "chưa gồm"; thời lượng nguồn chưa ghi thì "chưa xác định" và tour vào "gợi ý chưa xếp giờ" khi thêm.
- Không xin quyền. Mở trang ngoài không gắn tham số theo dõi.

### Backend · Dữ liệu

- Danh sách tour quanh điểm đến (RD-19): tên, ảnh, giá, thời lượng, điểm, nhà cung cấp.
- Một tour (RD-19b, RD-19c): điểm nổi bật, giá gồm và chưa gồm, link nhà cung cấp.
- Thêm vào lịch (RD-19d), đã có trong lịch (RD-19e).

### Backend · API

| Việc | Endpoint (METHOD path) | Contract (file § mục) | Ghi chú |
|---|---|---|---|
| Danh sách, chi tiết tour | chưa có contract | — | Phân trang |
| Mở trang nhà cung cấp | — (link ngoài) | — | Không đặt trong app, không gắn tham số theo AC-F25 |
| Thêm tour vào lịch | PUT /api/app/v1/itinerary/trips/{tripId}/itinerary/activities | itinerary-api.md §2.8 | Chỉ được nếu tour là `Place` có `placeId` hợp lệ |
| Biết tour đã có trong lịch | GET /api/app/v1/itinerary/trips/{tripId}/itinerary | itinerary-api.md §2.7 | So `place.id` |

### Lệch cần xử lý

**Contract**

- Tour: chưa có domain, chưa có nguồn dữ liệu (ADR-E04 chỉ nói địa điểm). Đề xuất: tour-api + ADR nguồn dữ liệu tour. Để giai đoạn sau.
- itinerary-api §3.10 ghi không có link affiliate (SOW §8). Tour phải tuân. Ghi vào page spec.

**Page spec**

Chưa có page spec. Dòng liên kết nhà cung cấp khớp `ExternalLinkRow` của `place-detail`.

### Prompt giao việc

```text
/task-write
Bối cảnh: App Android AI Travel Planner (Flutter). Màn RD-19 Tour, 5 khung (19, 19b đến 19e). FL-30 (GĐ1, Could, F-GD1-25).
Mục tiêu: xem tour quanh điểm đến, xem chi tiết, mở trang nhà cung cấp, thêm vào lịch; không đặt chỗ trong app.
Phạm vi khung: 19, 19b, 19c, 19d, 19e.
Ràng buộc: rule 01 (no spec no code, test( đỏ trước feat(, không sửa expected value cho xanh, không thêm dependency, không đổi kiến trúc); rule 08 (chưa có page spec riêng cho Tour, cần commit design({page}) hoặc chủ dự án chốt tại chỗ có ghi vết; đọc cả export gốc); đủ 4 trạng thái; nhãn "chưa xác định", "chưa gồm", "ước tính chưa đủ"; không hiện 0 thay cho không biết giá; contract chỉ đọc, dữ liệu tour (danh sách, giá gồm và chưa gồm) chưa có trong contract thì ESCALATION.md, không tự chế; liên kết nhà cung cấp tĩnh, không theo dõi lượt bấm, không affiliate (FL-30).
AC:
1. Mở màn thì hiện tour theo điểm đến; không có tour thì rỗng.
2. Chi tiết tour hiện ảnh, điểm nổi bật, giá gồm và chưa gồm; giá thiếu ghi chưa xác định.
3. Đọc tiếp thì mở trang nhà cung cấp ngoài app, không theo dõi lượt bấm.
4. Thêm vào lịch thì chọn ngày, giờ; giá thiếu thì tính vào chưa gồm.
5. Tour đã có trong lịch thì hiện đã có, không thêm trùng.
Đầu ra mong muốn: màn Tour, repository giả và thật đổi bằng override provider, test unit và widget, journal ghi; câu hỏi mở: nguồn dữ liệu tour.
Cách kiểm: flutter test test/features/itinerary và flutter analyze sạch; ảnh chụp máy thật cạnh export các khung 19, 19b, 19c, 19d, 19e.
```

---

## RD-22 Chi tiêu

Mã travel-connect: FL-27, FL-28 · OnDetour: OFL-34, OFL-35 · File: [man-22.js](man-22.js) · 11 khung

### Giai đoạn

Màn trộn. Khung 22b, 22c, 22d, 22e, 22f, 22g, 22l (và phần tổng đã chi trên ngân sách ở khung 22): GĐ2 (FL-28 feature-list.md:68, Should; ghi khoản chi, số dư, cảnh báo 80% và 100%). Khung 22h, 22i, 22k (chia theo phần, chia theo số tiền, ai đưa ai) và phần "hai người cùng chia" ở khung 22: GĐ3 (FL-27 feature-list.md:67, "chia chi phí nhóm", Could). Ví gom mọi chuyến (khung 22l) thuộc GĐ2 theo DANH-MUC.md:32, suy luận vì FL-28 không nêu ví riêng.

### PO · User story

- Là du khách đang đi, tôi muốn ghi khoản chi và thấy đã chi bao nhiêu trên ngân sách, để không vượt mà không biết.
- Là du khách, tôi muốn được cảnh báo khi dùng 80% và 100% ngân sách, để kịp điều chỉnh.
- Là thành viên một chuyến nhóm (GĐ3), tôi muốn chia khoản chi và biết ai đưa ai bao nhiêu, để thanh toán rõ ràng.

### PO · Tiêu chí chấp nhận

1. Khi chuyến chưa có chi tiêu và chưa đặt ngân sách (khung 22b) thì hệ thống hiện trạng thái rỗng kèm lối thêm chi tiêu và đặt ngân sách.
2. Khi tổng đã chi đạt 80% ngân sách (khung 22c) thì hệ thống hiện cảnh báo; đạt 100% hoặc vượt (khung 22d) thì hiện cảnh báo vượt và số tiền vượt.
3. Khi người dùng xem theo ngày hoặc theo nhóm (khung 22e) thì hệ thống nhóm khoản chi theo sáu nhóm và tổng từng nhóm.
4. Khi người dùng thêm khoản chi (khung 22f, 22g) thì hệ thống yêu cầu số tiền; ngày, nhóm, nơi, người trả, ảnh hoá đơn là tuỳ chọn; thiếu số tiền thì không lưu.
5. Khi chuyến nhóm chia khoản chi (GĐ3, khung 22h, 22i) thì hệ thống cho chia đều, theo phần, theo số tiền; nếu tổng các phần chưa đủ (khung 22i) thì hệ thống báo còn thiếu bao nhiêu và không lưu.
6. Khi người dùng mở "ai đưa ai" (GĐ3, khung 22k) thì hệ thống hiện số tiền cần trả giữa các thành viên và cho đánh dấu đã đưa.

### PO · Ưu tiên

Should (GĐ2, FL-28 Should) cho ghi chi tiêu, số dư, cảnh báo; Could (GĐ3, FL-27 Could) cho chia tiền nhóm. Vì dự toán FL-13 ở GĐ1 là nền, chi tiêu thực tế chỉ so với nó.

### Khung và thao tác

| Khung | Người dùng thấy | Thao tác | Đi tới |
|---|---|---|---|
| RD-22 | Tab Chi tiêu: đã chi trên ngân sách, thanh, còn lại, khoản chi theo ngày, hai người cùng chia | Thêm chi tiêu; chạm một khoản; Ai đưa ai | RD-22f; màn khoản chi; RD-22k |
| RD-22b | Chưa có khoản chi, chưa đặt ngân sách: nút Đặt ngân sách | Đặt ngân sách; Thêm chi tiêu | Sheet ngân sách; RD-22f |
| RD-22c | Đã dùng 80%: "Sắp hết ngân sách, còn …" | Xem | Tại chỗ |
| RD-22d | Vượt ngân sách: "Vượt ngân sách …" | Xem | Tại chỗ |
| RD-22e | Xem theo nhóm | Đổi về theo ngày | RD-22 |
| RD-22f | Thêm chi tiêu còn trống: số tiền, sáu nhóm, ngày, nơi, người trả, cách chia, ảnh hoá đơn | Nhập số tiền; Quét hoá đơn | Tại chỗ; RD-54 |
| RD-22g | Thêm chi tiêu đã điền | Lưu | RD-22, snackbar |
| RD-22h | Sheet chia theo phần | Xong | RD-22g |
| RD-22i | Chia theo số tiền, chưa đủ: báo còn thiếu bao nhiêu | Sửa số | Tại chỗ |
| RD-22k | Ai đưa ai bao nhiêu, nút đánh dấu đã đưa | Đánh dấu | Tại chỗ, snackbar |
| RD-22l | Ví: chi tiêu của mọi chuyến | Chạm một chuyến; Thêm chi tiêu | RD-22; sheet chọn chuyến rồi RD-22f |

### Frontend · Trạng thái

- Đang tải: skeleton khối tổng và năm dòng.
- Rỗng: RD-22b.
- Lỗi: tải lỗi ST-ERROR; lưu lỗi thì snackbar MSG-SAVE-FAIL và "Thử lại", form giữ nguyên.
- Mất mạng: ST-OFFLINE; nút lưu vô hiệu.

### Frontend · Component và token

- `ExpenseRow`, `MoneyField`, `ChipGroup` sáu nhóm, `Avatar`, `Members`, `Tabs`, `BottomSheet`, `Dialog`, `Snackbar`, `StateView`, `Mascot`.
- Token: thanh ngân sách `--color-primary`, 80% `--color-warning`, vượt `--color-error`, luôn kèm chữ và icon; số tiền `t-money`.

### Frontend · Nhãn dữ liệu thiếu và quyền

- Chưa đặt ngân sách thì không hiện thanh, không hiện 0.
- Ảnh hoá đơn xin máy ảnh ở RD-54b; chọn ảnh dùng trình chọn của hệ thống.
- Màu ngân sách luôn đi cùng chữ; số tiền đọc bằng đồng.

### Backend · Dữ liệu

- Tab Chi tiêu (RD-22 → RD-22e): đã chi, ngân sách (`Trip.budgetVnd`), còn lại, cảnh báo 80% và 100%, xem theo ngày hoặc nhóm.
- Khoản chi (RD-22f, RD-22g): số tiền, nhóm (sáu nhóm), ngày, nơi, người trả, ảnh hoá đơn.
- Chia tiền (RD-22h, RD-22i): chia đều, theo phần, theo số tiền; kiểm tổng.
- Ai đưa ai bao nhiêu, đánh dấu đã đưa (RD-22k).
- Ví gom các chuyến (RD-22l).

### Backend · API

| Việc | Endpoint (METHOD path) | Contract (file § mục) | Ghi chú |
|---|---|---|---|
| Ngân sách chuyến | GET /api/app/v1/trip/trips/{tripId} | trip-api.md §2.4 | `budgetVnd` |
| Đặt ngân sách (RD-22b) | PATCH /api/app/v1/trip/trips/{tripId} | trip-api.md §2.5 | Kèm `version` |
| Ghi, sửa, xoá khoản chi | chưa có contract | — | POST có `Idempotency-Key` |
| Chia tiền, ai đưa ai, đã đưa | chưa có contract | — | Tính ở Backend để mọi thành viên thấy cùng số |
| Ví | chưa có contract | — | Tổng theo chuyến, phân trang |

### Lệch cần xử lý

**Contract**

- Chi tiêu thực: chưa có. Đề xuất: expense-api mới (FL-28). Ngoài GĐ1.
- Sáu nhóm chi tiêu trên màn (ăn uống, lưu trú, di chuyển, vé, mua sắm…) khác `CostCategory` (`transport`, `lodging`, `dining`, `attraction_tickets`, `parking`, `contingency`). Đề xuất: quyết bộ nhóm chung trước khi viết expense-api, ESCALATION.
- Người trả, chia tiền cần thành viên chuyến. Phụ thuộc collab-api.
- Tiền tệ: contract chỉ VND số nguyên. Chi ở nước ngoài hoặc đổi tiền tệ (RD-39c) chưa có. Đề xuất: để giai đoạn sau.

**Page spec**

Chưa có page spec. MASTER P8 xếp nhóm và thanh toán ngoài GĐ1; app chỉ ghi, không chuyển tiền.

### Prompt giao việc

```text
/task-write
Bối cảnh: App Android AI Travel Planner (Flutter). Màn RD-22 Chi tiêu. Làm phần GĐ2: khung 22 (chỉ phần của một người), 22b, 22c, 22d, 22e, 22f, 22g, 22l (FL-28, GĐ2). Phần chia tiền nhóm (khung 22h, 22i, 22k, FL-27) tách task GĐ3.
Mục tiêu: ghi, sửa, xoá khoản chi; thấy đã chi trên ngân sách, còn lại; cảnh báo 80% và 100%; xem theo ngày hoặc nhóm; ví gom các chuyến.
Phạm vi khung: 22, 22b, 22c, 22d, 22e, 22f, 22g, 22l.
Ràng buộc: rule 01 (no spec no code, test( đỏ trước feat(, không sửa expected value cho xanh, không thêm dependency, không đổi kiến trúc); rule 08 (chưa có page spec cho màn Chi tiêu, cần commit design({page}) hoặc chủ dự án chốt tại chỗ có ghi vết; đọc cả export gốc; token từ MASTER.md); đủ 4 trạng thái (22b là rỗng); tiền VND số nguyên định dạng 1.250.000 đ, không làm tròn lại; không hiện 0 thay cho không biết; nhãn dữ liệu thiếu đúng chữ; contract chỉ đọc, chi tiêu chưa có contract thì ESCALATION.md; POST tạo khoản chi gửi Idempotency-Key, thử lại giữ nguyên key; tách khỏi dự toán FL-13 (feature-list.md:98).
AC:
1. Chưa có chi tiêu và chưa đặt ngân sách thì hiện rỗng kèm lối thêm và đặt ngân sách.
2. Đạt 80% ngân sách thì cảnh báo; đạt hoặc vượt 100% thì cảnh báo vượt và số tiền vượt.
3. Xem theo ngày hoặc nhóm: sáu nhóm, tổng từng nhóm.
4. Thêm khoản chi bắt buộc có số tiền; ngày, nhóm, nơi, người trả, ảnh hoá đơn là tuỳ chọn.
5. Sửa và xoá khoản chi cập nhật số dư ngay.
Đầu ra mong muốn: màn Chi tiêu phần GĐ2, test unit và widget, journal ghi; coverage dòng không dưới 70%.
Cách kiểm: flutter test test/features/expense và flutter analyze sạch; ảnh chụp máy thật cạnh export các khung 22b, 22c, 22d, 22e, 22g, 22l.
```

---

## RD-25 Sự kiện

Mã travel-connect: — · OnDetour: OFL-20 · File: [man-25.js](man-25.js) · 9 khung

### Giai đoạn

Ngoài phạm vi (cần CR). Màn chỉ có OFL-20 (spikes/research/ondetour/feature-list.md:49), cột FL của DANH-MUC.md:46 để trống. Nguồn dữ liệu sự kiện chưa có trong FL-35 (6 điểm đến) hay PRD-GD1.

### PO · User story

- Là du khách, tôi muốn xem sự kiện theo thời gian ở điểm đến, để biết có gì đang diễn ra trong chuyến.
- Là du khách, tôi muốn tham gia hoặc lưu một sự kiện, để nhớ và nhận nhắc.
- Là du khách, tôi muốn thêm sự kiện vào đúng ngày của chuyến, để lịch có sự kiện đó.

### PO · Tiêu chí chấp nhận

1. Khi người dùng mở màn thì hệ thống hiện danh sách sự kiện theo thời gian (khung 25); sự kiện đang diễn ra có nhãn riêng (khung 25b).
2. Khi người dùng mở một sự kiện (khung 25c) thì hệ thống hiện địa điểm, vé, giới thiệu; thiếu ngày, giờ hoặc vé thì ghi "chưa xác định" (khung 25g).
3. Khi người dùng chọn tham gia (khung 25d, 25h) thì hệ thống ghi nhận và hiện số người tham gia.
4. Khi người dùng thêm sự kiện vào chuyến (khung 25e, 25f) thì hệ thống chỉ hiện các chuyến trùng ngày và thêm vào đúng ngày đó; không có chuyến trùng thì nói rõ.
5. Khi người dùng lưu sự kiện thì hệ thống hiện trong danh sách đã lưu (khung 25i).

### PO · Ưu tiên

Won't ở phạm vi hiện tại, vì chưa có FL và chưa có nguồn dữ liệu. Nếu CR được duyệt, đề xuất Could.

### Khung và thao tác

| Khung | Người dùng thấy | Thao tác | Đi tới |
|---|---|---|---|
| RD-25 | Tấm dưới lớp Sự kiện: danh sách theo thời gian, nhãn Đang diễn ra, Sắp tới, Chưa rõ ngày | Chạm một sự kiện | RD-25b |
| RD-25b | Trang một sự kiện đang diễn ra: ảnh, thời gian, nơi, nút Tham gia, Lưu, Gửi, Thêm vào chuyến | Tham gia; Thêm vào chuyến; Gửi | RD-25d; RD-25e; RD-09f |
| RD-25c | Đọc tiếp: địa điểm, vé, giới thiệu | Chạm nơi tổ chức; Chỉ đường | RD-06; Google Maps |
| RD-25d | Sự kiện tối nay, đã tham gia, nút Check-in | Check-in; Ai tham gia | RD-50; RD-25h |
| RD-25e | Sheet chọn chuyến trùng ngày diễn ra | Chạm chuyến | RD-25f |
| RD-25f | Sheet thêm vào đúng ngày của chuyến, chọn giờ | Lưu | RD-25b, snackbar |
| RD-25g | Chưa rõ ngày, giờ và vé | Thêm vào chuyến, tự chọn ngày | Sheet chọn ngày |
| RD-25h | Sheet ai tham gia | Chạm một người | RD-08 |
| RD-25i | Đã lưu ở Trang cá nhân, nhóm sự kiện | Chạm sự kiện | RD-25b |

### Frontend · Trạng thái

- Đang tải: skeleton dòng sự kiện, trang skeleton ảnh.
- Rỗng: "Chưa có sự kiện ở thành phố này" như RD-02l.
- Lỗi: ST-ERROR và "Thử lại".
- Mất mạng: ST-OFFLINE.

### Frontend · Component và token

- `ListRow`, `PlaceDetail`, ảnh đầu, `ChipGroup` nhãn trạng thái, `Avatar`, `BottomSheet`, `Button`, `Snackbar`.
- Token: Đang diễn ra `--color-success`, Sắp tới `--color-info`, Chưa rõ `--color-text-muted`, luôn có chữ.

### Frontend · Nhãn dữ liệu thiếu và quyền

- Ngày, giờ, vé chưa có ghi "chưa xác định"; vé null không hiện "Miễn phí".
- Check-in xin máy ảnh ở RD-50b.

### Backend · Dữ liệu

- Sự kiện (RD-25, RD-25b, RD-25c): tên, ảnh, thời gian, nơi tổ chức, vé, giới thiệu, trạng thái đang diễn ra.
- Chưa rõ ngày, giờ, vé (RD-25g): `null` + "chưa xác định".
- Tham gia, ai tham gia (RD-25d, RD-25h).
- Thêm vào ngày của chuyến trùng ngày (RD-25e, RD-25f).
- Sự kiện đã lưu (RD-25i).

### Backend · API

| Việc | Endpoint (METHOD path) | Contract (file § mục) | Ghi chú |
|---|---|---|---|
| Danh sách, chi tiết sự kiện | chưa có contract | — | Phân trang theo thời gian |
| Tham gia, lưu | chưa có contract | — | |
| Chuyến trùng ngày | GET /api/app/v1/trip/trips | trip-api.md §2.3 | App lọc theo ngày |
| Thêm vào ngày | PUT /api/app/v1/itinerary/trips/{tripId}/itinerary/activities | itinerary-api.md §2.8 | Sự kiện không phải `Place` ⇒ bị chặn |

### Lệch cần xử lý

**Contract**

- Sự kiện: chưa có domain, chưa có nguồn. Đề xuất: event-api + ADR nguồn dữ liệu. Ngoài GĐ1.
- Thêm sự kiện vào lịch: hoạt động phải có `placeId`. Đề xuất: gộp vào CR hoạt động tự đặt (xem RD-18).

**Page spec**

Chưa có page spec.

### Prompt giao việc

```text
Lập phiếu CR (không chạy /task-write, không code) cho màn RD-25 Sự kiện.
Bối cảnh: prototype RD có danh sách sự kiện theo thời gian, trang sự kiện, tham gia, thêm vào chuyến đúng ngày, sự kiện đã lưu (OFL-20). Không có FL trace tới màn (DANH-MUC.md:46). 10 khung: 25, 25b đến 25i.
Mục tiêu: chủ dự án quyết định đưa sự kiện vào phạm vi hay không, và nếu đưa thì nguồn dữ liệu nào.
Phạm vi khung: 25 đến 25i. Đánh dấu phần mượn FL có sẵn (thêm vào lịch = FL-16) và phần mới (danh sách, tham gia, lưu, ai tham gia).
Ràng buộc: phiếu CR theo specs/docs/specflow/NEW-FEATURE-WORKFLOW.md; không build khi chưa duyệt (rule 08 mục "Màn ngoài phạm vi"); không sửa specs/; không gọi nguồn sự kiện trực tiếp, chỉ qua Backend; thiếu ngày, giờ, vé phải ghi chưa xác định; danh sách người tham gia là dữ liệu người dùng, không log.
Nội dung phiếu phải có: nguồn dữ liệu sự kiện cho 6 điểm đến; ảnh hưởng contract Backend (chưa có); phụ thuộc RD-04 và RD-02 (cùng ngoài phạm vi); phương án thu hẹp (chỉ xem và thêm vào lịch, bỏ tham gia và ai tham gia); ước lượng công.
AC của phiếu (EARS): khi mở thì có danh sách theo thời gian; nếu thiếu ngày, giờ hoặc vé thì ghi chưa xác định; khi thêm vào chuyến thì chỉ hiện chuyến trùng ngày; khi lưu thì hiện ở đã lưu.
Đầu ra mong muốn: một file phiếu CR trong specs/afp-ecosystem/ qua PR tiêu đề bắt đầu bằng (ecosystem), kèm dòng DECISIONS.md khi chủ dự án chốt.
Cách kiểm: người duyệt đối chiếu 10 khung với phiếu, không thiếu khung; trích dẫn có file:dòng.
```

---

## RD-28 Trợ lý AI

Mã travel-connect: FL-21 · OnDetour: OFL-37, OFL-39 · File: [man-28.js](man-28.js) · 10 khung

### Giai đoạn

Màn trộn. Khung 28d, 28e, 28f, 28g (mở từ một chuyến, nhờ sửa lịch trình, đã đồng ý, không làm được thì lịch giữ nguyên): GĐ2 (FL-21 feature-list.md:61, Must; F-GD1 không có). Khung 28, 28b, 28c, 28i (hỏi đáp chung, hỏi nơi nên đi, gửi ảnh để hỏi, các cuộc trò chuyện): GĐ2 theo OFL-37 gần FL-21, nhưng FL-21 chỉ nêu "sửa lịch trình bằng câu nói" nên hỏi đáp tự do và gửi ảnh là suy luận, chưa có nguồn, cần chủ dự án xác nhận. Khung 28h, 28k (số lượt còn lại, ghi nhớ sở thích, hết lượt): Ngoài phạm vi (cần CR), vì OFL-39 không có FL (spikes/research/ondetour/feature-list.md:68).

### PO · User story

- Là du khách có lịch trình, tôi muốn sửa lịch bằng câu nói thường, để không phải thao tác từng bước.
- Là du khách, tôi muốn La Cà chỉ đề xuất và tôi đồng ý mới đổi, để lịch không bị đổi ngoài ý muốn.
- Là du khách, tôi muốn hỏi La Cà nơi nên đi, kể cả gửi ảnh, để có ý tưởng khi chưa có chuyến.

### PO · Tiêu chí chấp nhận

1. Khi người dùng mở từ một chuyến (khung 28d) thì hệ thống gắn cuộc trò chuyện với chuyến đó; mở từ Trang chủ (khung 28) thì hỏi chung.
2. Khi người dùng nhờ sửa lịch (khung 28e) thì hệ thống hiện bản đề xuất kèm so sánh trước và sau; lịch chỉ đổi sau khi người dùng đồng ý (khung 28f).
3. Nếu La Cà không hiểu hoặc không làm được (khung 28g) thì hệ thống giữ nguyên lịch, nói rõ lý do và không tính lượt.
4. Khi người dùng sửa lịch thì hệ thống giữ nơi đã cố định và ngày đã qua, tính lại quãng đường, và khi thiếu số chặng thì ghi "chưa xác định" cho tiền đi lại.
5. Khi người dùng hỏi nơi nên đi hoặc gửi ảnh (khung 28b, 28c, GĐ2, cần xác nhận) thì hệ thống trả lời kèm thẻ điểm đến; câu trả lời chỉ là đề xuất.
6. Nếu Backend từ chối vì quá hạn mức thì hệ thống báo rõ và giữ nguyên lịch; màn hiện số lượt còn lại và màn hết lượt (khung 28h, 28k) chỉ dựng khi CR được duyệt.

### PO · Ưu tiên

Must (GĐ2, FL-21 Must) cho sửa lịch bằng câu nói. Hỏi đáp chung và gửi ảnh: Could cho tới khi chủ dự án xác nhận. Số lượt, ghi nhớ: Won't. Vì sửa lịch là điều FL-21 cam kết.

### Khung và thao tác

| Khung | Người dùng thấy | Thao tác | Đi tới |
|---|---|---|---|
| RD-28 | Trợ lý mở từ Trang chủ: La Cà chào, câu hỏi mẫu, ô gõ, nút gửi ảnh, số lượt còn lại | Gõ rồi gửi; chạm câu mẫu; gửi ảnh | RD-28b; RD-28c |
| RD-28b | Hỏi nơi nên đi: thẻ nơi có ảnh và lý do, nút lên lịch | Lên lịch với nơi này | RD-61 |
| RD-28c | Ảnh đã gửi và câu trả lời nơi chụp | Hỏi tiếp | Tại chỗ |
| RD-28d | Mở từ một chuyến: thẻ chuyến ở đầu, nói tiếp cuộc gần nhất | Gõ yêu cầu sửa | RD-28e |
| RD-28e | Đề xuất sửa lịch: so trước và sau, nút Đồng ý, Không | Đồng ý; Không | RD-28f; tại chỗ |
| RD-28f | Đã đồng ý, lịch đã đổi, nút xem lịch | Xem lịch | RD-63 |
| RD-28g | Không làm được, lịch giữ nguyên, không tính lượt | Hỏi việc khác | Tại chỗ |
| RD-28h | Sheet số lượt và ghi nhớ: lượt còn, các điều La Cà nhớ, công tắc | Tắt và xoá ghi nhớ; xem hết | Tại chỗ, snackbar; RD-47c |
| RD-28i | Sheet các cuộc trò chuyện | Chạm một cuộc | RD-28 hoặc RD-28d |
| RD-28k | Hết lượt: ô gõ khoá, báo khi có lượt lại | Không | Không đi đâu |

### Frontend · Trạng thái

- Đang tải: bong bóng La Cà ba chấm; không khoá ô gõ của cuộc khác.
- Rỗng: RD-28 với câu mẫu.
- Lỗi: câu trả lời lỗi thì bong bóng báo lỗi và "Thử lại", không trừ lượt.
- Mất mạng: MSG-NET trên ô gõ; nút gửi vô hiệu, giữ chữ.

### Frontend · Component và token

- `ChatMessage`, `Composer`, `AiMark`, `Mascot`, `ProposalCard` dạng so trước sau (`.proposal`, `.delta`), `DecisionBar` hai nút ngang cỡ, `Switch`, `BottomSheet`, `Snackbar`.
- Token: bong bóng AI `--color-ai-container`; so sánh tăng giảm `--color-success` hoặc `--color-warning` kèm dấu.
- Chuyển động: ba chấm chờ chỉ lặp khi đang chờ; giảm chuyển động thì đứng yên.

### Frontend · Nhãn dữ liệu thiếu và quyền

- Điều không có dữ liệu thì La Cà nói "chưa xác định". Chặng mới chưa đo quãng đường ghi "chưa xác định", tiền đi lại khi đó là "ước tính chưa đủ".
- Gửi ảnh dùng trình chọn ảnh; chụp thì xin máy ảnh lúc bấm.
- Lịch chỉ đổi khi người dùng bấm Đồng ý (MASTER P1). Câu trả lời mới được trình đọc màn hình báo.

### Backend · Dữ liệu

- Cuộc trò chuyện với trợ lý (RD-28, RD-28i): tin hỏi, tin trả lời, ngữ cảnh (Trang chủ hoặc một chuyến).
- Hỏi nơi nên đi (RD-28b), gửi ảnh để hỏi (RD-28c).
- Nhờ sửa lịch (RD-28d → RD-28g): đề xuất thay đổi, người dùng đồng ý thì áp, không làm được thì lịch giữ nguyên.
- Số lượt còn lại hôm nay, hết lượt (RD-28h, RD-28k).
- Ghi nhớ sở thích (RD-28h): danh sách điều trợ lý nhớ (dùng chung RD-47c).

### Backend · API

| Việc | Endpoint (METHOD path) | Contract (file § mục) | Ghi chú |
|---|---|---|---|
| Hỏi, trả lời | chưa có contract | — | Gọi AI qua Backend; `Idempotency-Key`; nên job async hoặc stream |
| Gửi ảnh | chưa có contract | — | Upload ảnh, AI đọc ảnh |
| Áp đề xuất sửa lịch | PUT /api/app/v1/itinerary/trips/{tripId}/itinerary/activities | itinerary-api.md §2.8 | Chỉ sau khi người dùng đồng ý; kèm `version` |
| Tạo lại phần chưa cố định | POST /api/app/v1/planner/trips/{tripId}/plan-jobs | itinerary-api.md §2.1 | Nếu đề xuất là lên lịch lại |
| Số lượt, ghi nhớ | chưa có contract | — | |

### Lệch cần xử lý

**Contract**

- Trợ lý AI: chưa có. Đề xuất: assistant-api mới, khai dữ liệu gửi AI như itinerary-api §3.11. FL-21 ngoài GĐ1.
- Đề xuất sửa lịch từ AI chạy qua PUT nhưng `placeId` phải thuộc dữ liệu điểm đến (R-01); AI chỉ được chọn nơi có trong kho. Ghi vào assistant-api.
- Ảnh người dùng gửi AI: dữ liệu mới cho Data safety. ESCALATION.
- Giới hạn lượt: OQ-16 còn mở cho cả plan-jobs. Đề xuất: chốt OQ-16 chung cho mọi lời gọi AI.

**Page spec**

Chưa có page spec. MASTER P8 xếp chatbot ngoài GĐ1.

### Prompt giao việc

```text
/task-write
Bối cảnh: App Android AI Travel Planner (Flutter). Màn RD-28 Trợ lý AI (La Cà). Làm phần GĐ2: khung 28d, 28e, 28f, 28g (FL-21, sửa lịch bằng câu nói). Khung 28, 28b, 28c, 28i: dựng sau khi chủ dự án xác nhận hỏi đáp chung và gửi ảnh thuộc FL-21. Khung 28h, 28k: không build, lập phiếu CR riêng (OFL-39, không có FL).
Mục tiêu: nhờ La Cà sửa lịch trình bằng câu nói; xem bản đề xuất so sánh trước và sau; lịch chỉ đổi khi người dùng đồng ý; không làm được thì giữ nguyên và báo rõ.
Phạm vi khung: 28d, 28e, 28f, 28g.
Ràng buộc: rule 01 (no spec no code, test( đỏ trước feat(, không sửa expected value cho xanh, không thêm dependency, không đổi kiến trúc); rule 08 (chưa có page spec cho màn, cần commit design({page}) hoặc chủ dự án chốt tại chỗ có ghi vết; đọc cả export gốc; token từ MASTER.md); đủ 4 trạng thái; app không gọi thẳng dịch vụ AI, chỉ qua Backend; gọi AI gửi Idempotency-Key, thử lại giữ nguyên key; nhãn "chưa xác định", "chưa gồm", "ước tính chưa đủ"; contract chỉ đọc, thiếu field thì ESCALATION.md; AI đề xuất, người dùng quyết định, không tự đổi lịch trình; không log nội dung câu hỏi kèm danh tính hay vị trí.
AC:
1. Mở từ chuyến thì gắn cuộc trò chuyện với chuyến; mở từ Trang chủ thì hỏi chung.
2. Nhờ sửa lịch thì hiện đề xuất kèm so sánh trước và sau; chỉ đổi lịch sau khi người dùng đồng ý.
3. Không hiểu hoặc không làm được thì giữ nguyên lịch, nói rõ lý do, không tính lượt.
4. Sửa lịch giữ nơi đã cố định và ngày đã qua; thiếu số chặng thì tiền đi lại ghi chưa xác định.
Đầu ra mong muốn: màn Trợ lý AI phần sửa lịch, test unit và widget, journal ghi; câu hỏi mở: hạn mức lượt hỏi, hỏi đáp chung.
Cách kiểm: flutter test test/features/itinerary và flutter analyze sạch; ảnh chụp máy thật cạnh export các khung 28d, 28e, 28f, 28g.
```

---

## RD-31 Thông tin chuyến

Mã travel-connect: FL-04, FL-05, FL-18 · OnDetour: OFL-07 · File: [man-31.js](man-31.js) · 13 khung

### Giai đoạn

GĐ1 (FL-04 feature-list.md:44, FL-05 :45, FL-18 :58, FL-15 :55; F-GD1-10, 11, 13, 33 PRD-GD1.md:188, 189, 191, 226; page spec trip-form.md, destination-order.md, people-count-prompt.md). Mọi khung 31 đến 31n thuộc GĐ1. Thứ tự điểm đến AI đề xuất (khung 31g) thuộc FL-18, Should.

### PO · User story

- Là du khách, tôi muốn nhập hoặc sửa thông tin chuyến (điểm đến, ngày, ngân sách), để AI lên lịch đúng nhu cầu.
- Là du khách đi nhiều điểm, tôi muốn so thứ tự hiện tại với thứ tự AI đề xuất và tự chọn, để đi hợp lý mà tôi vẫn quyết định.
- Là du khách đã có lịch trình, tôi muốn sửa thông tin chuyến mà lịch cũ không mất, để quyết định tạo lại sau.

### PO · Tiêu chí chấp nhận

1. Khi người dùng chọn điểm đến (khung 31c) thì hệ thống cho từ 1 đến 5 điểm đến và không vượt số ngày; khi chọn ngày đi và về trên lịch tháng (khung 31d) thì không quá 14 ngày lịch.
2. Khi người dùng đặt ngân sách (khung 31e) thì hệ thống yêu cầu tổng ngân sách lớn hơn 0; số người (1 đến 20), giờ đi, giờ về, sở thích, phương tiện (khung 31h) là tuỳ chọn và bỏ trống thì không điền thay.
3. Khi có nhiều điểm đến thì hệ thống hiện thứ tự hiện tại và thứ tự AI đề xuất (khung 31f, 31g); thứ tự chỉ đổi khi người dùng chọn.
4. Nếu người dùng bấm lên lịch mà chưa có số người (khung 31m) thì hệ thống hỏi số người, có nút bỏ qua; bỏ qua thì tạm tính 1 người và nhắc (AC-F13.1).
5. Khi người dùng đổi ngày, điểm đến hoặc thứ tự của chuyến đã có lịch trình (khung 31i, 31k) thì hệ thống giữ lịch cũ, báo lịch trình chưa khớp và gợi ý tạo lại, không tự sửa (AC-F27.4).
6. Nếu chuyến còn phương án chờ chọn mà người dùng đổi thông tin (khung 31l) thì hệ thống hỏi trước khi bỏ phương án đang chờ.

### PO · Ưu tiên

Must (GĐ1, FL-04 và FL-05 Must); Should cho đề xuất thứ tự (FL-18). Vì không có thông tin chuyến thì AI không lên lịch được.

### Khung và thao tác

| Khung | Người dùng thấy | Thao tác | Đi tới |
|---|---|---|---|
| RD-31 | Thông tin chuyến đã điền đủ: nhiều điểm đến theo thứ tự, ngày đi và về, ngân sách; khối Không bắt buộc: số người, giờ đi về, sở thích, phương tiện; nút "Lên lịch với AI" và "Lưu để lên lịch sau" | Chạm từng ô; Lên lịch với AI; Lưu | RD-31c, RD-31d, RD-31e, RD-31h; RD-31m hoặc RD-61; RD-11 |
| RD-31b | Chuyến mới chưa điền, nút chính vô hiệu | Chạm Điểm đến | RD-31c |
| RD-31c | Màn chọn điểm đến: ô tìm, thẻ có số thứ tự, tối đa 5 | Chọn rồi xong; chạm Thứ tự | RD-31; RD-31f |
| RD-31d | Sheet lịch tháng: chạm ngày đi rồi ngày về | Xong | RD-31 |
| RD-31e | Sheet ngân sách | Xong | RD-31 |
| RD-31f | Màn thứ tự: thẻ Thứ tự hiện tại và tổng giờ di chuyển | Chọn thẻ AI đề xuất; tự xếp | RD-31g; tại chỗ |
| RD-31g | Thẻ Thứ tự AI đề xuất đang chọn | Dùng thứ tự này | RD-31 |
| RD-31h | Sheet phương tiện hai nhóm Liên tỉnh, Nội thành | Xong | RD-31 |
| RD-31i | Sửa chuyến đã có lịch trình, đổi điểm đến, có cảnh báo trước khi lưu | Lưu | RD-31k |
| RD-31k | Lịch trình có banner "chưa khớp" và nút lên lịch lại | Lên lịch lại; giữ | RD-63d; RD-63 |
| RD-31l | Hộp thoại khi còn phương án chờ chọn: đổi sẽ bỏ các phương án | Đổi và bỏ; Huỷ | RD-11; RD-31 |
| RD-31m | Sheet hỏi số người, nút Bỏ qua | Lưu và lên lịch; Bỏ qua | RD-61 |
| RD-31n | Sheet tạo chuyến: Kể cho AI, Tự điền | Chọn một cách | RD-01; RD-31b |

### Frontend · Trạng thái

- Đang tải: sửa chuyến thì skeleton form; nút chính đang xử lý khi gửi.
- Rỗng: RD-31b.
- Lỗi: lỗi tại trường dưới ô và focus nhảy tới ô đầu; lỗi máy chủ snackbar MSG-ERR.
- Mất mạng: snackbar MSG-NET, giữ dữ liệu đang nhập.

### Frontend · Component và token

- `DestinationCard`, `SearchField`, `DateRangePicker`, `MoneyField`, `TimeField`, `NumberStepper`, `ChipGroup`, `Banner` warning, `Dialog`, `BottomSheet`, `Button`, `Snackbar`, `StateView`, `Mascot`.
- Token: số thứ tự trên thẻ `--color-primary`; thẻ đề xuất có `AiMark` và viền `--color-ai-outline`; tổng giờ `t-title-md`.

### Frontend · Nhãn dữ liệu thiếu và quyền

- Thiếu toạ độ thì tổng giờ di chuyển ghi "chưa xác định". Bỏ qua số người thì chi phí ghi "tạm tính 1 người".
- Không xin quyền.
- Đổi thứ tự có nút Lên, Xuống thay kéo thả. Lịch tháng đọc ngày và trạng thái chọn.

### Backend · Dữ liệu

- Thông tin chuyến (RD-31, RD-31b): `TripInput` — `destinationIds` (1–5), `startDate`, `endDate`, `budgetVnd`, `departureTime`, `returnTime`, `travelerCount`, `interests`, `preferredTransport`, `intercityTransport`.
- Chọn điểm đến (RD-31c): `Destination` (`id`, `code`, `name`).
- Chọn ngày (RD-31d): tối đa 14 ngày, không trước hôm nay.
- Ngân sách (RD-31e): `budgetVnd` > 0.
- Thứ tự hiện tại và AI đề xuất (RD-31f, RD-31g): `DestinationOrderSuggestion`.
- Phương tiện (RD-31h): `preferredTransport`, `intercityTransport`.
- Sửa chuyến đã có lịch (RD-31i), lịch chưa khớp (RD-31k): `itineraryMismatch`, `itineraryMismatchReasons`.
- Đổi khi còn phương án chờ chọn (RD-31l): `planning.optionsPending`.
- Hỏi số người (RD-31m): `travelerCount`.
- Kể hoặc tự điền (RD-31n): câu kể tự do.
- Hồ sơ du lịch làm giá trị mặc định: `TravelProfile`.

### Backend · API

| Việc | Endpoint (METHOD path) | Contract (file § mục) | Ghi chú |
|---|---|---|---|
| Danh mục điểm đến | GET /api/app/v1/trip/destinations | trip-api.md §2.1 | 6 điểm đến |
| Tạo chuyến | POST /api/app/v1/trip/trips | trip-api.md §2.2 | `Idempotency-Key`; lỗi trả hết trong `fieldErrors` |
| Đọc chuyến | GET /api/app/v1/trip/trips/{tripId} | trip-api.md §2.4 | |
| Sửa chuyến | PATCH /api/app/v1/trip/trips/{tripId} | trip-api.md §2.5 | `merge-patch+json`, `version`; đổi ngày, điểm đến khi có phương án chờ ⇒ Backend huỷ job, bỏ phương án; `409 TRIP_VERSION_CONFLICT` |
| Đề xuất thứ tự | GET /api/app/v1/routing/destination-order | route-api.md §2.2 | Cần ≥ 2 điểm đến và `intercityTransport`; `insufficient_data` thì giữ thứ tự |
| Lên lịch sau khi lưu | POST /api/app/v1/planner/trips/{tripId}/plan-jobs | itinerary-api.md §2.1 | `202`; hỏi số người trước, nhập thì PATCH trước |
| Gợi ý từ hồ sơ | GET /api/app/v1/account/me/travel-profile | account-api.md §2.7 | |
| Tách câu kể (RD-31n) | chưa có contract | — | Gọi AI qua Backend |

### Lệch cần xử lý

**Contract**

- Màn cho chọn thành phố ngoài 6 điểm đến (Huế, Nha Trang, Sa Pa, Phú Quốc, Quy Nhơn có trong mockup). Contract trả `TRIP_DESTINATION_NOT_SUPPORTED`. Đề xuất: GĐ1 chỉ hiện 6 điểm đến từ API; mở rộng là CR trip-api + dữ liệu, để giai đoạn sau.
- Câu kể (RD-31n): chưa có. Đề xuất: CR (assistant-api hoặc trip-api), ngoài GĐ1.
- Tên chuyến (nếu màn có): `TripInput` không có. Đề xuất: CR trip-api chung với RD-11.
- Đổi giờ đi, sở thích, phương tiện khi đang tạo phương án có huỷ job không: CQ-TR-04 còn mở. App phải hiện đúng theo trả về `planning`.

**Page spec**

- `trip-form`: spec chỉ 6 điểm đến cố định bằng chip; RD tìm nơi bất kỳ, tối đa 5. Spec dùng hai `DateField`; RD dùng lịch tháng. Nút spec "Lưu và tạo lịch trình" và "Chỉ lưu chuyến đi"; RD "Lên lịch với AI" và "Lưu để lên lịch sau". Spec cấm điền sẵn từ Hồ sơ; RD-73g cần soát lại cách hiện giá trị hồ sơ.
- `destination-order`: spec là màn riêng mở từ menu; RD đặt trong luồng điền điểm đến (RD-31f, RD-31g).
- `people-count-prompt`: spec là `Dialog`; RD-31m là sheet.

### Prompt giao việc

```text
/task-write
Bối cảnh: App Android AI Travel Planner (Flutter). Màn RD-31 Thông tin chuyến, 13 khung (31, 31b đến 31n). FL-04, FL-05, FL-18, FL-15 (GĐ1; F-GD1-10, 11, 13, 33).
Mục tiêu: tạo hoặc sửa chuyến với 1 đến 5 điểm đến, ngày đi và về, ngân sách, tuỳ chọn số người, giờ, sở thích, phương tiện; so thứ tự điểm đến; báo lịch trình chưa khớp.
Phạm vi khung: 31, 31b, 31c, 31d, 31e, 31f, 31g, 31h, 31i, 31k, 31l, 31m, 31n.
Ràng buộc: rule 01 (no spec no code, test( đỏ trước feat(, không sửa expected value cho xanh, không thêm dependency, không đổi kiến trúc); rule 08 (page spec trip-form.md, destination-order.md, people-count-prompt.md, đọc cả export gốc, token và component từ MASTER.md); đủ 4 trạng thái; nhãn dữ liệu thiếu đúng chữ, không hiện 0 thay cho không biết; contract chỉ đọc, thiếu field thì ESCALATION.md; POST tạo chuyến gửi Idempotency-Key; điểm đến theo danh mục 6 điểm đến của FL-35 (prototype cho nơi bất kỳ, cần chủ dự án chốt); không tự đổi lịch trình khi sửa thông tin chuyến; cỡ chữ hệ thống 130% không vỡ bố cục, vùng chạm từ 48dp.
AC:
1. Chọn 1 đến 5 điểm đến, không vượt số ngày; chọn ngày đi và về không quá 14 ngày lịch.
2. Ngân sách lớn hơn 0; số người 1 đến 20, giờ, sở thích, phương tiện tuỳ chọn, bỏ trống thì không điền thay.
3. Nhiều điểm đến thì hiện thứ tự hiện tại và thứ tự AI đề xuất; chỉ đổi khi người dùng chọn.
4. Thiếu số người khi lên lịch thì hỏi, có nút bỏ qua; bỏ qua thì tạm tính 1 người và nhắc.
5. Đổi ngày, điểm đến, thứ tự khi đã có lịch trình thì giữ lịch cũ, báo chưa khớp, gợi ý tạo lại.
6. Còn phương án chờ chọn mà đổi thông tin thì hỏi trước khi bỏ.
Đầu ra mong muốn: màn Thông tin chuyến, repository giả và thật đổi bằng override provider, test unit và widget, journal ghi.
Cách kiểm: flutter test test/features/trip_create, coverage luồng tạo chuyến từ 85%, flutter analyze sạch; ảnh chụp máy thật cạnh export các khung 31, 31b, 31d, 31g, 31k, 31m.
```

---

## RD-36 Trang cá nhân

Mã travel-connect: FL-25 · OnDetour: OFL-01, OFL-26, OFL-27 · File: [man-36.js](man-36.js) · 13 khung

### Giai đoạn

Màn trộn. Khung 36, 36b, 36c, 36e, 36i, 36k, 36l, 36m, 36n (trang cá nhân với bài, chuyến, người theo dõi, bản đồ thành phố đã tới, đã lưu): GĐ3 (FL-25 feature-list.md:65; DANH-MUC.md:61). Khung 36d, 36f, 36g, 36h (giới thiệu, sửa hồ sơ, tên người dùng, ảnh đại diện, Instagram, Facebook): Ngoài phạm vi (cần CR), vì OFL-01 không có FL (spikes/research/ondetour/feature-list.md:30). Lối vào Ví (RD-22) và Cài đặt (RD-39) nằm trên màn này nhưng thuộc giai đoạn của chính chúng (GĐ2, GĐ1). Hồ sơ du lịch FL-02 là màn khác (RD-73).

### PO · User story

- Là du khách, tôi muốn có trang cá nhân hiện bài check-in, chuyến đã chia sẻ, bản đồ những nơi đã tới, để giới thiệu mình với người khác.
- Là du khách, tôi muốn xem địa điểm và lịch trình đã lưu ở một chỗ, để mở lại khi lập chuyến.
- Là du khách, tôi muốn sửa tên, ảnh đại diện, giới thiệu, để người khác nhận ra mình.

### PO · Tiêu chí chấp nhận

1. Khi người dùng mở trang (khung 36) thì hệ thống hiện tên, tên người dùng, ảnh đại diện, số người theo dõi và đang theo dõi; tài khoản mới chưa có bài hoặc chuyến (khung 36e) thì hiện trạng thái rỗng.
2. Khi người dùng mở thẻ bài hoặc chuyến (khung 36b, 36c) thì hệ thống hiện từng mục kèm ai được xem.
3. Khi người dùng mở bản đồ lớn và chạm một thành phố (khung 36k, 36l) thì hệ thống hiện các bài của thành phố đó.
4. Khi người dùng mở Đã lưu (khung 36m, 36n) thì hệ thống hiện địa điểm, bài viết, lịch trình đã lưu, có trạng thái rỗng.
5. Khi người dùng sửa hồ sơ (khung 36f, Ngoài phạm vi) mà tên người dùng đã có người dùng (khung 36g) thì hệ thống báo trùng và không lưu; chỉ khi CR được duyệt.
6. Nếu người dùng chưa có giới thiệu (khung 36d) thì hệ thống hiện lời mời viết giới thiệu, không hiện ô trống.

### PO · Ưu tiên

Should (GĐ3, FL-25 Should) cho trang, đã lưu, bản đồ; Won't cho sửa hồ sơ kiểu mạng xã hội cho tới khi có CR. Vì GĐ3 cần một chỗ hiện nội dung của mình.

### Khung và thao tác

| Khung | Người dùng thấy | Thao tác | Đi tới |
|---|---|---|---|
| RD-36 | Trang cá nhân: ảnh, tên, tên người dùng, giới thiệu, Instagram, Facebook, người theo dõi, bản đồ thành phố đã tới, tab Bài và Chuyến đi, nút Đã lưu, Ví, Cài đặt | Sửa hồ sơ; Đã lưu; Ví; Cài đặt; số người theo dõi | RD-36f; RD-36m; RD-22l; RD-39; RD-36i |
| RD-36b | Tab Bài của mình, mỗi bài có ai xem được | Chạm bài | RD-09d |
| RD-36c | Tab Chuyến đi, kèm mức xem | Chạm chuyến; chạm mức xem | RD-63; RD-14 |
| RD-36d | Chưa có giới thiệu, dòng mời thêm | Thêm giới thiệu | RD-36f |
| RD-36e | Tài khoản mới, chưa có bài và chuyến | Bấm gợi ý | RD-60 hoặc RD-50 |
| RD-36f | Sheet sửa hồ sơ: tên, tên người dùng, giới thiệu, liên kết | Lưu | RD-36, snackbar "Đã lưu hồ sơ" |
| RD-36g | Tên người dùng đã có người dùng: lỗi dưới ô | Sửa tên | RD-36f |
| RD-36h | Sheet chọn ảnh đại diện | Chọn ảnh | RD-36 |
| RD-36i | Sheet Đang theo dõi, dòng vừa bỏ vẫn giữ để bấm lại | Bỏ theo dõi; chạm người | Tại chỗ; RD-08 |
| RD-36k | Bản đồ lớn kéo và phóng | Chạm thành phố | RD-36l |
| RD-36l | Sheet một thành phố, các bài ở đó | Chạm bài | RD-09d |
| RD-36m | Đã lưu: Địa điểm kèm ghi chú | Chạm nơi | RD-06 |
| RD-36n | Đã lưu: Lịch trình của mọi người | Chạm lịch | RD-10 |

### Frontend · Trạng thái

- Đang tải: skeleton đầu trang và lưới.
- Rỗng: RD-36e; Đã lưu trống thì "Chưa lưu gì" và nút sang Khám phá.
- Lỗi: ST-ERROR; lưu hồ sơ lỗi thì snackbar MSG-SAVE-FAIL.
- Mất mạng: ST-OFFLINE.

### Frontend · Component và token

- `Avatar`, `Button`, `Tabs`, `MapView` biên Việt Nam, `PostCard` lưới, `TextField`, `BottomSheet`, `Snackbar`, `StateView`, `Mascot`, `BottomNav` mục Tài khoản.
- Token: ghim thành phố `--color-primary`; nhãn mức xem `t-caption`.

### Frontend · Nhãn dữ liệu thiếu và quyền

- Nơi tự đặt tên chưa có vị trí thì không lên bản đồ, không đoán chỗ.
- Ảnh đại diện dùng trình chọn ảnh; chụp mới thì xin máy ảnh lúc bấm.
- Hai thành phố sát nhau chung một ghim, đọc đủ hai tên.

### Backend · Dữ liệu

- Hồ sơ (RD-36, RD-36d, RD-36e): tên, tên người dùng, ảnh đại diện, giới thiệu, Instagram, Facebook, người theo dõi, đang theo dõi.
- Sửa hồ sơ (RD-36f), tên người dùng đã có (RD-36g), chọn ảnh đại diện (RD-36h).
- Đang theo dõi (RD-36i).
- Bản đồ lớn, thành phố đã tới (RD-36k, RD-36l).
- Bài của mình (RD-36b), chuyến đi kèm ai xem được (RD-36c).
- Đã lưu: địa điểm (RD-36m), bài viết, lịch trình (RD-36n).
- Lối vào Ví và Cài đặt.

### Backend · API

| Việc | Endpoint (METHOD path) | Contract (file § mục) | Ghi chú |
|---|---|---|---|
| Tài khoản hiện tại | GET /api/app/v1/account/me | account-api.md §2.3 | Chỉ có email, phương thức đăng nhập, xác minh |
| Chuyến của tôi | GET /api/app/v1/trip/trips | trip-api.md §2.3 | Không có "ai xem được" |
| Sửa hồ sơ công khai, kiểm tên người dùng | chưa có contract | — | Tên người dùng duy nhất, trả lỗi có mã riêng |
| Ảnh đại diện | chưa có contract | — | Upload ảnh |
| Theo dõi, người theo dõi | chưa có contract | — | social-api |
| Đã lưu | chưa có contract | — | saved-api |

### Lệch cần xử lý

**Contract**

- Hồ sơ công khai: `Account` không có tên, tên người dùng, ảnh, giới thiệu, mạng xã hội. Đề xuất: profile-api mới hoặc CR account-api; tên hiển thị là PII, không gửi AI (`_conventions` §8).
- Đã lưu, theo dõi, bài của mình: chưa có. Để giai đoạn sau.
- Xoá tài khoản (account-api §2.9) chưa liệt kê dữ liệu hồ sơ, ảnh, bài. Thêm domain thì phải bổ sung bước xoá. Đề xuất: CR account-api cùng lúc với mỗi domain mới.

**Page spec**

Chưa có page spec riêng. `settings` của MASTER là tab Tài khoản; RD tách thành Trang cá nhân (tab) và Cài đặt (màn con RD-39).

### Prompt giao việc

```text
/task-write
Bối cảnh: App Android AI Travel Planner (Flutter). Màn RD-36 Trang cá nhân. Làm khung 36, 36b, 36c, 36e, 36i, 36k, 36l, 36m, 36n (FL-25, GĐ3, bắt đầu chỉ sau cổng M2). Khung 36d, 36f, 36g, 36h (sửa hồ sơ kiểu mạng xã hội, OFL-01): không build, lập phiếu CR riêng.
Mục tiêu: trang cá nhân hiện bài, chuyến, người theo dõi, bản đồ thành phố đã tới, mục Đã lưu; lối vào Ví và Cài đặt.
Phạm vi khung: 36, 36b, 36c, 36e, 36i, 36k, 36l, 36m, 36n.
Ràng buộc: rule 01 (no spec no code, test( đỏ trước feat(, không sửa expected value cho xanh, không thêm dependency, không đổi kiến trúc); rule 08 (chưa có page spec cho màn, cần commit design({page}) hoặc chủ dự án chốt tại chỗ có ghi vết; đọc cả export gốc; token từ MASTER.md); đủ 4 trạng thái (36e là rỗng); nhãn dữ liệu thiếu đúng chữ; contract chỉ đọc, thiếu field thì ESCALATION.md; bản đồ thành phố đã tới dùng dữ liệu vị trí nên không log vị trí; mapbox_maps_flutter qua file seam; xoá tài khoản vẫn phải tới được trong app (FL-03) dù màn này chưa dựng.
AC:
1. Mở trang thì hiện tên, tên người dùng, ảnh đại diện, số theo dõi; tài khoản mới thì hiện rỗng.
2. Thẻ bài và chuyến hiện từng mục kèm ai được xem.
3. Bản đồ lớn: chạm thành phố thì hiện bài của thành phố đó.
4. Đã lưu hiện địa điểm, bài, lịch trình, có trạng thái rỗng.
Đầu ra mong muốn: màn Trang cá nhân phần GĐ3, test unit và widget, journal ghi.
Cách kiểm: flutter test test/features/profile và flutter analyze sạch; ảnh chụp máy thật cạnh export các khung 36, 36e, 36k, 36m, 36n.
```

---

## RD-39 Cài đặt

Mã travel-connect: FL-01, FL-22, FL-29 · OnDetour: OFL-02, OFL-05, OFL-06, OFL-29 · File: [man-39.js](man-39.js) · 15 khung

### Giai đoạn

Màn trộn. GĐ1: khung 39 (khối tài khoản và xác minh email), 39l (người mới chưa xác minh email), 39o, 39p (đăng xuất, đã đăng xuất), lối xem lại hướng dẫn (FL-01 feature-list.md:41, FL-36 :76; F-GD1-02, F-GD1-06 PRD-GD1.md:175, 179; page spec settings.md). GĐ2: khung 39e (chọn loại thông báo, FL-29 feature-list.md:69), 39f, 39g, 39h, 39i, 39k (dùng khi mất mạng, thay đổi chờ gửi, danh sách chuyến khi không có mạng, phần cần có mạng; FL-22 feature-list.md:62); phần chọn bản giữ lại khi hai người cùng sửa ở khung 39h phụ thuộc FL-27 và Q-09 (GĐ3). Ngoài phạm vi (cần CR): khung 39b (ngôn ngữ), 39c (tiền tệ), 39d (giao diện tối), tự dịch bài, vì OFL-02 không có FL, và SOW loại tiền tệ khác VND (SOW-ai-travel-planner.md:292 đến 293); khung 39m (mã giới thiệu) vì OFL-06 phần mã giới thiệu không có FL; khung 39n (góp ý và báo lỗi): suy luận, chưa có nguồn riêng (FL-31 chỉ nêu báo cáo lỗi ở RD-47).

### PO · User story

- Là du khách, tôi muốn xem tài khoản, xác minh email và đăng xuất ở một chỗ, để quản lý tài khoản.
- Là du khách sắp đi nơi sóng yếu, tôi muốn tải chuyến trước và sửa khi mất mạng, để có lịch trình khi không có mạng (GĐ2).
- Là du khách, tôi muốn chọn loại thông báo, để chỉ nhận nhắc lịch (GĐ2).

### PO · Tiêu chí chấp nhận

1. Khi người dùng mở Cài đặt (khung 39) thì hệ thống hiện tài khoản, và nếu email chưa xác minh (khung 39l) thì hiện nhắc xác minh kèm nút gửi lại.
2. Khi người dùng đăng xuất (khung 39o) thì hệ thống hỏi xác nhận, và nếu còn thay đổi chưa gửi thì nói trước, không để mất; sau đăng xuất hiện màn chào (khung 39p) và phiên cũ không dùng được (AC-F06.2).
3. Khi người dùng chọn xem lại hướng dẫn thì hệ thống mở RD-70 mà không đổi cờ "đã xem".
4. Khi người dùng tải một chuyến để dùng khi mất mạng (GĐ2, khung 39f) thì hệ thống ghi thời điểm tải; khi mất mạng (khung 39g, 39i) thì cho xem chuyến đã tải, ghi thay đổi chờ gửi, và các phần cần mạng (khung 39k) hiện rõ là cần mạng.
5. Khi có mạng lại (GĐ2, khung 39h) thì hệ thống gửi các thay đổi; nếu hai người cùng sửa thì hỏi người dùng giữ bản nào, không tự ghi đè.
6. Nếu người dùng chọn loại thông báo (GĐ2, khung 39e) thì hệ thống chỉ gửi các loại đã bật.

### PO · Ưu tiên

Must (GĐ1, FL-01 Must; xác minh email Should) cho tài khoản, đăng xuất, xem lại hướng dẫn; Should (GĐ2, FL-22 và FL-29 Should) cho mất mạng và loại thông báo; Won't cho ngôn ngữ, tiền tệ, giao diện tối, mã giới thiệu cho tới khi có CR. Vì đăng xuất là yêu cầu cơ bản của tài khoản.

### Khung và thao tác

| Khung | Người dùng thấy | Thao tác | Đi tới |
|---|---|---|---|
| RD-39 | Cài đặt: khối tài khoản, Hồ sơ du lịch, ngôn ngữ, tự dịch bài, tiền tệ, giao diện tối, thông báo, dùng khi mất mạng, mã giới thiệu, góp ý, đóng góp địa điểm, hướng dẫn, quyền riêng tư, đăng xuất, xoá tài khoản | Chạm một mục | RD-73, RD-39b, RD-39c, RD-39d, RD-39e, RD-39f, RD-39m, RD-39n, RD-42, RD-70d, RD-47, RD-39o, RD-74 |
| RD-39b | Sheet chọn ngôn ngữ | Chọn | RD-39 |
| RD-39c | Sheet chọn tiền tệ | Chọn | RD-39, số tiền đổi ở lớp hiển thị |
| RD-39d | Giao diện tối đã bật | Tắt | RD-39 |
| RD-39e | Màn chọn loại thông báo, mỗi loại một công tắc | Bật tắt | Tại chỗ; RD-05f nếu máy chưa cho phép |
| RD-39f | Dùng khi mất mạng: tải trước từng chuyến, lúc tải | Tải; xoá bản tải | Tại chỗ |
| RD-39g | Không có mạng, có thay đổi chờ gửi | Xem chuyến đã sửa | RD-63 |
| RD-39h | Có mạng lại, hai người cùng sửa: hỏi chọn bản | Chọn bản giữ lại | RD-39f |
| RD-39i | Danh sách chuyến khi không có mạng: chuyến chưa tải ghi "Chưa tải về máy" | Chạm chuyến chưa tải | Sheet báo cần mạng |
| RD-39k | Phần cần có mạng: Khám phá báo không dùng được | Thử lại | RD-60 |
| RD-39l | Người mới, chưa xác minh email: banner nhắc, nút gửi lại | Gửi lại email | Tại chỗ, snackbar |
| RD-39m | Sheet nhập mã giới thiệu | Gửi | RD-39 |
| RD-39n | Sheet góp ý và báo lỗi | Gửi | RD-39, snackbar "Đã gửi. Cảm ơn bạn đã góp ý" |
| RD-39o | Hộp thoại đăng xuất, nói trước nếu còn thay đổi chưa gửi | Đăng xuất; Huỷ | RD-39p; RD-39 |
| RD-39p | Đã đăng xuất | Không | RD-71 |

### Frontend · Trạng thái

- Đang tải: skeleton khối tài khoản; các mục khác hiện ngay.
- Rỗng: không áp dụng.
- Lỗi: khối tài khoản "Không tải được thông tin tài khoản." và "Thử lại"; mục khác vẫn dùng.
- Mất mạng: khối tài khoản ST-OFFLINE; đăng xuất vẫn xoá phiên trên máy.

### Frontend · Component và token

- `AppBar`, `ListRow`, `Switch`, `ChipGroup`, `Banner` (VerifyEmailBanner), `BottomSheet`, `Dialog`, `Snackbar`, `StateView`, `Mascot`.
- Token: mục Xoá tài khoản `--color-error`, tách nhóm cuối; giao diện tối đổi bộ token nền và chữ.

### Frontend · Nhãn dữ liệu thiếu và quyền

- Chuyến chưa tải ghi "Chưa tải về máy", không hiện dữ liệu cũ.
- Thông báo: công tắc trong app, quyền của máy chỉ xin khi bật lần đầu.
- Mỗi công tắc có nhãn đọc tên và trạng thái.

### Backend · Dữ liệu

- Tài khoản và xác minh email (RD-39, RD-39l): `Account.email`, `emailVerification`.
- Ngôn ngữ (RD-39b), tự dịch bài; tiền tệ (RD-39c); giao diện tối (RD-39d).
- Loại thông báo (RD-39e).
- Dùng khi mất mạng (RD-39f → RD-39k): chuyến tải về, thay đổi chờ gửi, hai người cùng sửa khi có mạng lại.
- Mã giới thiệu (RD-39m), góp ý và báo lỗi (RD-39n).
- Đăng xuất (RD-39o, RD-39p).
- Xem lại hướng dẫn (RD-70d), chính sách, điều khoản.

### Backend · API

| Việc | Endpoint (METHOD path) | Contract (file § mục) | Ghi chú |
|---|---|---|---|
| Tài khoản | GET /api/app/v1/account/me | account-api.md §2.3 | |
| Gửi lại email xác minh | POST /api/app/v1/account/me/email-verification | account-api.md §2.4 | `Idempotency-Key`; `409` đã xác minh hoặc Google; `429`, `503` |
| Đăng xuất | POST /api/app/v1/account/sign-out | account-api.md §2.6 | Mọi `401` coi như đã đăng xuất; xoá phiên IdP trên máy |
| Điều khoản, chính sách | GET /api/app/v1/account/legal | account-api.md §2.1 | Không cần đăng nhập |
| Ngôn ngữ | — (header `Accept-Language`) | _conventions.md §5 | Không lưu ở máy chủ |
| Tải chuyến để dùng ngoại tuyến | GET /api/app/v1/trip/trips/{tripId} + GET /api/app/v1/itinerary/trips/{tripId}/itinerary + GET /api/app/v1/routing/trips/{tripId}/itinerary/map | trip-api.md §2.4 · itinerary-api.md §2.7 · route-api.md §2.1 | Gửi thay đổi sau bằng PUT có `version`; `409` thì cho người dùng chọn |
| Tiền tệ, loại thông báo, mã giới thiệu, góp ý | chưa có contract | — | |

### Lệch cần xử lý

**Contract**

- Ngoại tuyến: rule 02 cấm CSDL cục bộ ở GĐ1; FL-22 là GĐ2, cần ADR-AP và mã hoá cache. Đề xuất: để giai đoạn sau.
- Gửi thay đổi sau: PUT cả lịch trình theo `version` nên mọi sửa ngoại tuyến sẽ `409` nếu có người khác sửa. Đề xuất: CR itinerary-api theo thao tác (chung với RD-13).
- Ngôn ngữ: rule 02 GĐ1 chỉ locale `vi`. Màn chọn ngôn ngữ ngoài phạm vi GĐ1.
- Tiền tệ: contract chỉ VND. Đổi tiền tệ cần nguồn tỷ giá có `source`, `updatedAt`. Đề xuất: để giai đoạn sau, CR.
- Góp ý, báo lỗi: chưa có. Đề xuất: feedback-api; không gửi kèm email, vị trí trừ khi người dùng đồng ý.
- Mã giới thiệu: chưa có, chưa có trong PRD. Đề xuất: ESCALATION (có thể là màn ngoài phạm vi, rule 08).
- Loại thông báo: phụ thuộc notification-api.

**Page spec**

`settings`: spec chỉ có khối tài khoản, Hồ sơ du lịch, Chính sách, Điều khoản, Đăng xuất, Xoá tài khoản, dòng phiên bản, `BottomNav` hai mục. RD thêm ngôn ngữ (NFR-GD1-09 chỉ tiếng Việt), tiền tệ, giao diện tối (chưa yêu cầu ở GĐ1), loại thông báo, dùng khi mất mạng (MASTER P6 cấm offline GĐ1), mã giới thiệu, góp ý, đóng góp. RD-39 là màn con mở từ RD-36, không phải tab.

### Prompt giao việc

```text
/task-write
Bối cảnh: App Android AI Travel Planner (Flutter). Màn RD-39 Cài đặt. Làm phần GĐ1: khung 39, 39l, 39o, 39p và lối xem lại hướng dẫn (FL-01, FL-36). Phần GĐ2 (39e, 39f, 39g, 39h, 39i, 39k, FL-22 và FL-29) tách task sau. Khung 39b, 39c, 39d, 39m, 39n: không build, lập phiếu CR riêng.
Mục tiêu: màn Cài đặt có khối tài khoản, nhắc xác minh email và gửi lại, đăng xuất có xác nhận, lối vào Hồ sơ du lịch, Quyền riêng tư, Xoá tài khoản, xem lại hướng dẫn.
Phạm vi khung: 39, 39l, 39o, 39p.
Ràng buộc: rule 01 (no spec no code, test( đỏ trước feat(, không sửa expected value cho xanh, không thêm dependency, không đổi kiến trúc); rule 08 (page spec settings.md, đọc cả export gốc, token và component từ MASTER.md); đủ 4 trạng thái; chuỗi qua l10n, một locale vi, không thêm chọn ngôn ngữ; tiền chỉ VND; token chỉ ở flutter_secure_storage; không log token, email; contract chỉ đọc, thiếu field thì ESCALATION.md; xoá tài khoản ngay trong app theo FL-03 (Google Play).
AC:
1. Mở Cài đặt thì hiện tài khoản; email chưa xác minh thì hiện nhắc và nút gửi lại.
2. Đăng xuất thì xác nhận; sau đăng xuất hiện màn chào, phiên cũ bị từ chối.
3. Xem lại hướng dẫn mở RD-70, không đổi cờ đã xem.
4. Lối vào Hồ sơ du lịch, Quyền riêng tư, Xoá tài khoản có đủ.
Đầu ra mong muốn: màn Cài đặt phần GĐ1, test unit và widget, journal ghi.
Cách kiểm: flutter test test/features/auth và flutter analyze sạch; ảnh chụp máy thật cạnh export các khung 39, 39l, 39o, 39p.
```

---

## RD-42 Đóng góp địa điểm

Mã travel-connect: — · OnDetour: OFL-29 · File: [man-42.js](man-42.js) · 10 khung

### Giai đoạn

Ngoài phạm vi (cần CR). Màn chỉ có OFL-29 (spikes/research/ondetour/feature-list.md:58), cột FL của DANH-MUC.md:52 để trống. Dữ liệu địa điểm của dự án do nguồn dữ liệu chọn ở PRD cấp (FL-35), người dùng chưa có quyền thêm địa điểm.

### PO · User story

- Là du khách, tôi muốn thêm một nơi chưa có trong app bằng link Google Maps hoặc ghim bản đồ, để nơi đó dùng được khi lập lịch.
- Là du khách, tôi muốn xem trạng thái các đóng góp của mình, để biết đã được xác minh chưa.
- Là du khách, tôi muốn đề xuất sửa hoặc báo đóng cửa, để dữ liệu đúng hơn.

### PO · Tiêu chí chấp nhận

1. Khi người dùng dán link Google Maps (khung 42, 42b) thì hệ thống tìm địa điểm và hiện để xác nhận; link sai (khung 42d) thì báo link không đúng và không tạo gì.
2. Nếu nơi đã có trong ứng dụng (khung 42e) thì hệ thống báo đã có và không tạo trùng.
3. Khi người dùng ghim trên bản đồ (khung 42f) thì hệ thống lấy vị trí ghim; viết đánh giá và đính ảnh là tuỳ chọn (khung 42c).
4. Khi người dùng mở Đóng góp của tôi (khung 42g, 42h) thì hệ thống hiện từng đóng góp kèm trạng thái xác minh; chưa có gì thì hiện rỗng.
5. Khi người dùng sửa, rút lại, đề xuất sửa hoặc báo đóng cửa (khung 42i, 42j) thì hệ thống ghi nhận và hiện trạng thái chờ; không đổi dữ liệu chung cho tới khi xác minh.

### PO · Ưu tiên

Won't ở phạm vi hiện tại, vì chưa có FL và cần kiểm duyệt. Nếu CR được duyệt, đề xuất Could và đi sau FL-25.

### Khung và thao tác

| Khung | Người dùng thấy | Thao tác | Đi tới |
|---|---|---|---|
| RD-42 | Đóng góp địa điểm mở lần đầu: ô dán link Google Maps, lối ghim trên bản đồ | Dán link; Ghim trên bản đồ | RD-42b, RD-42d hoặc RD-42e; RD-42f |
| RD-42b | Đã tìm thấy địa điểm: thẻ nơi, chọn loại | Tiếp | RD-42c |
| RD-42c | Viết đánh giá bốn mặt, ảnh, sẵn sàng gửi | Gửi | RD-42h, snackbar |
| RD-42d | Link không đúng: lỗi dưới ô | Sửa link | RD-42b |
| RD-42e | Nơi đã có trong ứng dụng | Mở nơi đó | RD-06 |
| RD-42f | Sheet ghim trên bản đồ | Xác nhận | RD-42b |
| RD-42g | Đóng góp của tôi, chưa có gì | Thêm nơi mới | RD-42 |
| RD-42h | Đóng góp của tôi: đang chờ, đã nhận, chưa nhận kèm lý do | Chạm một đóng góp | RD-42j |
| RD-42i | Tab Chỉnh sửa đã gửi: đề xuất sửa, báo đóng cửa | Chạm một mục | Sheet chi tiết |
| RD-42j | Sheet một đóng góp đang chờ: Sửa, Rút lại | Sửa; Rút lại | RD-42c; RD-42h |

### Frontend · Trạng thái

- Đang tải: kiểm tra link có vòng tải dưới ô; danh sách skeleton.
- Rỗng: RD-42g.
- Lỗi: gửi lỗi giữ nội dung, snackbar "Thử lại".
- Mất mạng: MSG-NET; nút gửi vô hiệu.

### Frontend · Component và token

- `TextField`, `PlaceTile`, `RatingInput`, `ChipGroup`, `MapView` ghim giữa, `Tabs`, `ListRow`, `BottomSheet`, `Snackbar`, `StateView`, `Mascot`.
- Token: trạng thái đang chờ `--color-info`, đã nhận `--color-success`, chưa nhận `--color-error`, luôn có chữ.

### Frontend · Nhãn dữ liệu thiếu và quyền

- Nơi không bán đồ ăn thì không hỏi sao Đồ ăn. Thông tin chưa đọc được từ link ghi "chưa xác định".
- Ảnh dùng trình chọn ảnh. Ghim không xin vị trí.

### Backend · Dữ liệu

- Thêm nơi mới (RD-42, RD-42b): link Google Maps hoặc ghim bản đồ (RD-42f); tên, toạ độ, loại.
- Link không đúng (RD-42d), nơi đã có (RD-42e).
- Đánh giá và ảnh (RD-42c).
- Đóng góp của tôi (RD-42g → RD-42j): trạng thái xác minh, sửa, rút lại; đề xuất sửa, báo đóng cửa.

### Backend · API

| Việc | Endpoint (METHOD path) | Contract (file § mục) | Ghi chú |
|---|---|---|---|
| Kiểm nơi đã có (trong 6 điểm đến) | GET /api/app/v1/place/destinations/{destinationId}/places | place-api.md §2.1 | Chỉ tìm theo tên |
| Gửi đóng góp, đọc link Google Maps | chưa có contract | — | Backend đọc link, không để app gọi dịch vụ ngoài; `Idempotency-Key` |
| Đóng góp của tôi, sửa, rút lại | chưa có contract | — | Phân trang theo trạng thái |

### Lệch cần xử lý

**Contract**

- Đóng góp địa điểm: chưa có. Đề xuất: contribution-api + quy trình duyệt nội bộ. Nơi do người dùng thêm có được vào kho dùng cho AI không chạm R-01, ADR-E04. ESCALATION.
- Đọc link Google Maps: điều khoản Google về lấy dữ liệu từ link chưa kiểm. Đề xuất: kiểm trong ADR nguồn dữ liệu.
- Ngoài GĐ1.

**Page spec**

Chưa có page spec.

### Prompt giao việc

```text
Lập phiếu CR (không chạy /task-write, không code) cho màn RD-42 Đóng góp địa điểm.
Bối cảnh: prototype RD cho người dùng thêm nơi mới bằng link Google Maps hoặc ghim bản đồ, đánh giá, ảnh, báo đóng cửa, đề xuất sửa, xem đóng góp của tôi (OFL-29). Không có FL trace tới màn (DANH-MUC.md:52). 10 khung: 42, 42b đến 42j.
Mục tiêu: chủ dự án quyết định có cho người dùng đóng góp dữ liệu địa điểm hay không.
Phạm vi khung: 42 đến 42j; tách phần thêm nơi mới (42 đến 42f) khỏi phần Đóng góp của tôi (42g đến 42j) và báo đóng cửa, đề xuất sửa (cũng ở RD-06m, 06n).
Ràng buộc: phiếu CR theo specs/docs/specflow/NEW-FEATURE-WORKFLOW.md; không build khi chưa duyệt (rule 08 mục "Màn ngoài phạm vi"); không sửa specs/; app không gọi trực tiếp Google Maps hay dịch vụ dữ liệu địa điểm, chỉ qua Backend; ảnh người dùng tải lên cần lưu trữ ảnh và Data safety; Q-08 (tiêu chí nội dung vi phạm) chưa chốt.
Nội dung phiếu phải có: ảnh hưởng nguồn dữ liệu địa điểm FL-35 và quy trình xác minh phía Backend; ảnh hưởng điều khoản dịch vụ Google Maps khi đọc link; kiểm duyệt; phương án thu hẹp (chỉ báo đóng cửa và đề xuất sửa trong RD-06, bỏ thêm nơi mới); ước lượng công.
AC của phiếu (EARS): khi dán link đúng thì hiện nơi để xác nhận; nếu link sai thì báo và không tạo; nếu nơi đã có thì không tạo trùng; khi xem đóng góp của tôi thì hiện trạng thái xác minh; chưa có thì hiện rỗng.
Đầu ra mong muốn: một file phiếu CR trong specs/afp-ecosystem/ qua PR tiêu đề bắt đầu bằng (ecosystem), kèm dòng DECISIONS.md khi chủ dự án chốt.
Cách kiểm: người duyệt đối chiếu 10 khung với phiếu, không thiếu khung; trích dẫn có file:dòng.
```

---

## RD-47 Quyền riêng tư

Mã travel-connect: FL-31, FL-34 · OnDetour: OFL-03, OFL-28, OFL-39 · File: [man-47.js](man-47.js) · 8 khung

### Giai đoạn

Màn trộn. GĐ1: khung 47 (menu), 47g (chính sách quyền riêng tư), 47h (điều khoản sử dụng), và mục gửi báo cáo lỗi (FL-31 feature-list.md:71, FL-34 :74 phần chính sách; F-GD1-36 PRD-GD1.md:234, AC-F36.1; page spec privacy-policy-viewer.md). Mục gửi báo cáo lỗi là suy luận từ ADR-E09 (Crashlytics) và AC-F37.5 (không thu analytics), chưa thấy nguồn cho việc bật tắt. GĐ3: khung 47d (quyền vị trí, FL-23 feature-list.md:63), khung 47e, 47f (người đã chặn, OFL-28 gần FL-25 feature-list.md:65) và mục hiện trang cá nhân trên Google (cần RD-36). Ngoài phạm vi (cần CR): khung 47b, 47c (ghi nhớ của La Cà và xoá từng điều), vì OFL-39 không có FL (spikes/research/ondetour/feature-list.md:68).

### PO · User story

- Là du khách, tôi muốn đọc chính sách quyền riêng tư và điều khoản ngay trong app, để biết dữ liệu của mình được dùng thế nào.
- Là du khách, tôi muốn chọn có gửi báo cáo lỗi hay không, để kiểm soát dữ liệu rời máy.
- Là du khách, tôi muốn xem và đổi quyền vị trí và thông báo, để dùng app theo ý mình (vị trí ở GĐ3).

### PO · Tiêu chí chấp nhận

1. Khi người dùng mở chính sách hoặc điều khoản (khung 47g, 47h) thì hệ thống mở trang web trong ứng dụng, và đóng thì về đúng màn vừa mở.
2. Khi người dùng bật hoặc tắt gửi báo cáo lỗi thì hệ thống chỉ gửi báo cáo lỗi, không gửi dữ liệu sử dụng (AC-F37.5).
3. Nếu người dùng xem quyền vị trí (GĐ3, khung 47d) thì hệ thống hiện trạng thái hiện tại và đường dẫn mở cài đặt hệ điều hành; app không tự xin quyền ở màn này.
4. Khi người dùng mở người đã chặn (GĐ3, khung 47e) thì hệ thống hiện danh sách kèm nút bỏ chặn; chưa chặn ai (khung 47f) thì hiện rỗng.
5. Khi chính sách không tải được vì mất mạng thì hệ thống hiện lỗi có thử lại, không hiện trang trắng.

### PO · Ưu tiên

Must (GĐ1, FL-31 Must) cho chính sách, điều khoản; Should (GĐ3) cho quyền vị trí, người đã chặn; Won't cho ghi nhớ của La Cà. Vì chính sách mở được từ trong app là điều kiện phát hành Google Play.

### Khung và thao tác

| Khung | Người dùng thấy | Thao tác | Đi tới |
|---|---|---|---|
| RD-47 | Quyền riêng tư: gửi báo cáo lỗi, ghi nhớ của AI, hiện trang cá nhân trên Google, quyền vị trí, thông báo, người đã chặn, chính sách, điều khoản, xoá tài khoản | Bật tắt; chạm mục | Tại chỗ; RD-47d; RD-39e; RD-47e; RD-47g; RD-47h; RD-74 |
| RD-47b | Ghi nhớ đã bật, dòng "Những điều La Cà đang nhớ" | Chạm dòng | RD-47c |
| RD-47c | Sheet các điều La Cà nhớ, quên từng điều, tắt và xoá hết | Quên; Tắt và xoá hết | Tại chỗ, snackbar |
| RD-47d | Sheet quyền vị trí: trạng thái, lối mở cài đặt của máy | Mở cài đặt máy | Cài đặt hệ thống |
| RD-47e | Người đã chặn, nút Bỏ chặn | Bỏ chặn | Tại chỗ, snackbar |
| RD-47f | Chưa chặn ai | Không | Không đi đâu |
| RD-47g | Chính sách quyền riêng tư mở trong app | Đóng | RD-47 |
| RD-47h | Điều khoản sử dụng mở trong app | Đóng | RD-47 |

### Frontend · Trạng thái

- Đang tải: công tắc có vòng tải nhỏ khi đang lưu.
- Rỗng: RD-47f; ghi nhớ trống thì "La Cà chưa nhớ điều gì".
- Lỗi: lưu công tắc lỗi thì trả về trạng thái cũ, snackbar "Thử lại"; trang chính sách lỗi thì câu có đường dẫn và nút sao chép.
- Mất mạng: công tắc vô hiệu, MSG-NET; trang chính sách hiện trang lỗi của trình duyệt.

### Frontend · Component và token

- `ListRow`, `Switch`, `BottomSheet`, `Snackbar`, `StateView`, `Mascot`; trang chính sách dùng Custom Tab.
- Token: nhóm cách nhau `--space-5`; chữ phụ `t-body-sm`.

### Frontend · Nhãn dữ liệu thiếu và quyền

- Chỉ gửi báo cáo lỗi, không gửi dữ liệu sử dụng (AC-F37.5).
- Quyền vị trí và thông báo chỉ xem và dẫn sang cài đặt máy, không xin tại đây.

### Backend · Dữ liệu

- Gửi báo cáo lỗi (bật tắt): Crashlytics trên máy.
- Ghi nhớ của AI (RD-47, RD-47b, RD-47c): danh sách điều nhớ, xoá từng điều.
- Hiện trang cá nhân trên Google: cờ công khai.
- Quyền vị trí (RD-47d), thông báo.
- Người đã chặn (RD-47e, RD-47f).
- Chính sách, điều khoản mở trong app (RD-47g, RD-47h): URL.

### Backend · API

| Việc | Endpoint (METHOD path) | Contract (file § mục) | Ghi chú |
|---|---|---|---|
| Chính sách, điều khoản | GET /api/app/v1/account/legal | account-api.md §2.1 | `privacyPolicyUrl`, `termsUrl` |
| Ghi nhớ của AI, xoá | chưa có contract | — | Thuộc assistant-api |
| Người đã chặn, bỏ chặn | chưa có contract | — | social-api |
| Hiện trên Google | chưa có contract | — | profile-api |
| Bật tắt báo lỗi | — (trên máy) | — | Không cần Backend |

### Lệch cần xử lý

**Contract**

- Ghi nhớ AI là dữ liệu cá nhân mới lưu ở máy chủ: phải xoá cùng tài khoản, khai Data safety. Đề xuất: assistant-api + CR account-api §2.9.
- Quyền vị trí trái ADR-E05 Decision 1. Đề xuất: sửa ADR-E05 (xem RD-02).
- Người đã chặn: phụ thuộc social-api.

**Page spec**

`privacy-policy-viewer`: spec dùng Custom Tab có nút "Mở bằng trình duyệt"; RD-47g, RD-47h dựng trang giả trong app, khi làm thật theo spec. Các mục còn lại chưa có page spec.

### Prompt giao việc

```text
/task-write
Bối cảnh: App Android AI Travel Planner (Flutter). Màn RD-47 Quyền riêng tư. Làm phần GĐ1: khung 47, 47g, 47h và mục gửi báo cáo lỗi (FL-31, F-GD1-36). Khung 47d, 47e, 47f (GĐ3) tách task sau. Khung 47b, 47c: không build, lập phiếu CR riêng (OFL-39, không có FL).
Mục tiêu: mở chính sách quyền riêng tư và điều khoản như trang web trong app; bật tắt gửi báo cáo lỗi; không thu dữ liệu sử dụng.
Phạm vi khung: 47, 47g, 47h.
Ràng buộc: rule 01 (no spec no code, test( đỏ trước feat(, không sửa expected value cho xanh, không thêm dependency, không đổi kiến trúc); rule 08 (page spec privacy-policy-viewer.md, đọc cả export gốc, token và component từ MASTER.md); đủ 4 trạng thái (mất mạng thì lỗi có thử lại); nhãn dữ liệu thiếu đúng chữ; chính sách khớp dữ liệu thu thập và cách xoá (AC-F36.2); firebase_crashlytics theo ADR-E09, khai Data safety, không thêm analytics (AC-F37.5); không log token, email, vị trí; contract chỉ đọc, thiếu field thì ESCALATION.md.
AC:
1. Mở chính sách hoặc điều khoản thì hiện trang web trong app; đóng thì về đúng màn vừa mở.
2. Bật hoặc tắt báo cáo lỗi thì chỉ báo cáo lỗi được gửi, không gửi dữ liệu sử dụng.
3. Chính sách không tải được thì hiện lỗi có thử lại.
Đầu ra mong muốn: màn Quyền riêng tư phần GĐ1, test unit và widget, journal ghi; câu hỏi mở: có cho tắt báo cáo lỗi không, vì ADR-E09 chưa nêu.
Cách kiểm: flutter test test/features/privacy và flutter analyze sạch; bash scripts/ci/check-android.sh devDebug sạch; ảnh chụp máy thật cạnh export các khung 47, 47g, 47h.
```

---

## RD-50 Check-in

Mã travel-connect: FL-25 · OnDetour: OFL-23 · File: [man-50.js](man-50.js) · 15 khung

### Giai đoạn

GĐ3 (FL-25 feature-list.md:65; DANH-MUC.md:49). Mọi khung 50 đến 50p thuộc GĐ3. Mô tả FL-25 không nêu check-in, nên đây là mở rộng của FL-25, xem câu hỏi mở số 3. Phần có phụ thuộc giai đoạn khác: khung 50l (báo khi ở xa nơi này) cần vị trí (FL-23 GĐ3); khung 50m (ghi chi phí, tiền vào Chi tiêu) cần FL-28 (GĐ2) xong trước; ảnh vào "Kỷ niệm" thuộc RD-11k, đang là Ngoài phạm vi, nên không nối.

### PO · User story

- Là du khách, tôi muốn chụp hoặc chọn ảnh rồi check-in vào một nơi, để lưu lại và chia sẻ.
- Là du khách, tôi muốn chấm điểm đồ ăn, giá cả, không gian, dịch vụ và ghi chi phí, để lần sau tôi và người khác tham khảo.
- Là du khách, tôi muốn chọn ai xem được bài, để không chia sẻ ngoài ý muốn.

### PO · Tiêu chí chấp nhận

1. Khi người dùng mở camera (khung 50) thì hệ thống mới xin quyền máy ảnh kèm giải thích (khung 50b); nếu từ chối thì vẫn chọn được ảnh có sẵn (khung 50f).
2. Khi người dùng chọn nơi (khung 50g, 50h) thì hệ thống gợi ý nơi trong lịch hôm nay, nơi gần đây, ghim bản đồ, hoặc cho tự đặt tên.
3. Khi người dùng viết bài (khung 50i, 50k) thì hệ thống cho viết cảm nghĩ, chấm bốn mặt, chọn ngày, ghi chi phí và chọn ai xem được; thiếu mục nào thì không bắt buộc, trừ ảnh và nơi.
4. Nếu người dùng đang ở xa nơi chọn (khung 50l) thì hệ thống báo và để người dùng quyết định đăng hay không.
5. Khi người dùng thoát giữa chừng (khung 50n) thì hệ thống hỏi trước khi bỏ những gì đã nhập.
6. Khi đăng xong (khung 50o) thì hệ thống hiện bài; người dùng sửa hoặc xoá bài được ở tuỳ chọn (khung 50p).

### PO · Ưu tiên

Could (GĐ3). FL-25 là Should nhưng check-in nằm xa mô tả của FL-25. Vì nội dung check-in nuôi bảng tin RD-60.

### Khung và thao tác

| Khung | Người dùng thấy | Thao tác | Đi tới |
|---|---|---|---|
| RD-50 | Máy ảnh check-in: khung ngắm, nút chụp, lật, tỉ lệ, đèn, bộ lọc, nút chọn ảnh có sẵn | Chụp; chọn ảnh có sẵn; đóng | RD-50d; RD-50f; màn trước |
| RD-50b | Xin quyền máy ảnh: lý do, rồi hộp của máy | Cho phép; Không | RD-50; RD-50f |
| RD-50c | Sheet khung ảnh | Chọn khung | RD-50 |
| RD-50d | Đã chụp vài tấm, khung ngắm nhỏ lại, hàng ảnh | Chạm một tấm; Tiếp | RD-50e; RD-50g |
| RD-50e | Sửa một tấm: bộ lọc, khung, thẻ địa điểm, xoá | Chọn bộ lọc; xoá ảnh | Tại chỗ |
| RD-50f | Sheet chọn ảnh có sẵn, có giới hạn số ảnh | Tick ảnh; xong | RD-50d |
| RD-50g | Bước chọn nơi: nơi trong lịch hôm nay, gần đây, ghim bản đồ, tự đặt tên | Chạm một nơi | RD-50i |
| RD-50h | Gõ "mì quảng" để tìm nơi | Chạm kết quả | RD-50i |
| RD-50i | Viết bài còn trống: cảm nghĩ, chấm bốn mặt, ngày, chi phí, ai xem được, chuyến gắn | Điền; Đăng | RD-50k; RD-50o |
| RD-50k | Viết bài đã điền | Đăng | RD-50o |
| RD-50l | Đang ở xa nơi này: báo bài chưa xác thực | Vẫn đăng; đổi nơi | RD-50o; RD-50g |
| RD-50m | Sheet ghi chi phí, số tiền vào Chi tiêu của chuyến | Xong | RD-50k |
| RD-50n | Hộp thoại bỏ những gì đã nhập | Bỏ; Ở lại | Màn trước lúc bắt đầu; RD-50i |
| RD-50o | Vừa đăng xong, mở bài | Quay lại | RD-09d, quay lại về đúng chỗ bắt đầu |
| RD-50p | Menu bài của mình: Sửa, Ai xem được, Xoá | Chọn | RD-50k; sheet ai xem; hộp thoại xoá |

### Frontend · Trạng thái

- Đang tải: đăng bài có vòng tải trên nút Đăng; danh sách nơi gần skeleton.
- Rỗng: chưa có nơi gần thì chỉ còn tìm và tự đặt tên.
- Lỗi: đăng lỗi giữ ảnh và chữ, snackbar "Thử lại".
- Mất mạng: MSG-NET trên nút Đăng; giữ bản nháp trong phiên.

### Frontend · Component và token

- Máy ảnh qua seam `core`, `ChipGroup` bộ lọc, `IconButton` trên nền tối, `SearchField`, `PlaceRow`, `RatingInput`, `MoneyField`, `Switch`, `BottomSheet`, `Dialog`, `Snackbar`.
- Token: nút chụp `--color-on-primary` viền trắng; bước hiện tại `--color-primary`.
- Chuyển động: khung ngắm thu nhỏ `--motion-slow`; nút chụp nảy `--motion-spring`.

### Frontend · Nhãn dữ liệu thiếu và quyền

- Mọi phần ngoài ảnh và nơi đều bỏ trống được; trống thì không hiện ở bài.
- Máy ảnh xin lúc mở lần đầu (RD-50b), từ chối thì vẫn chọn ảnh có sẵn. Vị trí xin khi cần xác thực "đang ở gần"; từ chối thì bài vẫn đăng, không có dấu đã xác thực.
- Vị trí không ghi log, không gửi kèm ảnh nếu người dùng không chọn nơi.

### Backend · Dữ liệu

- Ảnh (RD-50 → RD-50f): chụp, chọn có sẵn, bộ lọc, khung, sửa từng tấm, thẻ địa điểm trên ảnh.
- Nơi (RD-50g, RD-50h): nơi trong lịch hôm nay, gần đây, ghim bản đồ, tự đặt tên.
- Bài (RD-50i, RD-50k): cảm nghĩ, chấm bốn mặt, ngày, chi phí (RD-50m), ai xem được.
- Ở xa nơi này (RD-50l): so vị trí máy với toạ độ nơi.
- Bỏ nháp (RD-50n), vừa đăng (RD-50o), tuỳ chọn bài của mình (RD-50p): sửa, xoá.
- Ảnh vào Kỷ niệm, tiền vào Chi tiêu.

### Backend · API

| Việc | Endpoint (METHOD path) | Contract (file § mục) | Ghi chú |
|---|---|---|---|
| Nơi trong lịch hôm nay | GET /api/app/v1/itinerary/trips/{tripId}/itinerary | itinerary-api.md §2.7 | Lọc ngày hôm nay |
| Tìm nơi | GET /api/app/v1/place/destinations/{destinationId}/places | place-api.md §2.1 | |
| Upload ảnh | chưa có contract | — | Nên dùng URL ký sẵn; xoá EXIF GPS ở máy chủ |
| Đăng, sửa, xoá bài | chưa có contract | — | POST có `Idempotency-Key` |
| Ghi chi phí sang Chi tiêu | chưa có contract | — | expense-api |

### Lệch cần xử lý

**Contract**

- Bài check-in, ảnh: chưa có. Đề xuất: post-api + media-api. Ngoài GĐ1.
- So vị trí: cần quyền vị trí, trái ADR-E05. Toạ độ chỉ so trên máy, không gửi lên. Đề xuất: sửa ADR-E05.
- Ảnh có toạ độ trong EXIF là dữ liệu vị trí: phải xoá trước khi lưu, không log. Ghi vào media-api.
- Chấm bốn mặt: khác `Place.rating` của nguồn. Đề xuất: quyết cùng RD-06, ESCALATION.

**Page spec**

Chưa có page spec. Cộng đồng ngoài GĐ1 (MASTER P8).

### Prompt giao việc

```text
/task-write
Bối cảnh: App Android AI Travel Planner (Flutter). Màn RD-50 Check-in, 15 khung (50, 50b đến 50p). FL-25 (GĐ3, bắt đầu chỉ sau cổng M2). Ảnh vào Kỷ niệm: không nối (RD-11k ngoài phạm vi). Ghi chi phí chỉ nối sau khi FL-28 (RD-22) xong.
Mục tiêu: chụp hoặc chọn ảnh, chọn nơi, viết bài, chấm bốn mặt, ghi chi phí, chọn ai xem được, đăng, sửa và xoá bài.
Phạm vi khung: 50 đến 50p.
Ràng buộc: rule 01 (no spec no code, test( đỏ trước feat(, không sửa expected value cho xanh, không thêm dependency, nhất là plugin máy ảnh và lọc ảnh phải nêu license và tình trạng bảo trì, không đổi kiến trúc); rule 08 (chưa có page spec cho màn, cần commit design({page}) hoặc chủ dự án chốt tại chỗ có ghi vết; đọc cả export gốc; token từ MASTER.md); quyền máy ảnh và vị trí xin đúng lúc kèm giải thích, từ chối thì tính năng khác vẫn chạy; không log vị trí, ảnh; Data safety khai ảnh và vị trí; đủ 4 trạng thái; contract chỉ đọc, thiếu field thì ESCALATION.md; Q-08 chưa chốt.
AC:
1. Mở camera thì mới xin quyền kèm giải thích; từ chối thì vẫn chọn ảnh có sẵn.
2. Chọn nơi: gợi ý nơi trong lịch hôm nay, gần đây, ghim bản đồ, tự đặt tên.
3. Viết bài: cảm nghĩ, chấm bốn mặt, ngày, chi phí, ai xem được; chỉ ảnh và nơi là bắt buộc.
4. Ở xa nơi chọn thì báo và để người dùng quyết định.
5. Thoát giữa chừng thì hỏi trước khi bỏ.
6. Đăng xong thì hiện bài; sửa, xoá ở tuỳ chọn.
Đầu ra mong muốn: luồng Check-in, test unit và widget, journal ghi; nêu rõ phụ thuộc FL-28.
Cách kiểm: flutter test test/features/community và flutter analyze sạch; ảnh chụp máy thật cạnh export các khung 50, 50b, 50e, 50g, 50k, 50l, 50n.
```

---

## RD-54 Quét hoá đơn

Mã travel-connect: FL-28 · OnDetour: OFL-36 · File: [man-54.js](man-54.js) · 7 khung

### Giai đoạn

Ngoài phạm vi (cần CR). Màn chỉ có OFL-36 (spikes/research/ondetour/feature-list.md:65), cột FL của OnDetour để trống. DANH-MUC.md:33 gắn FL-28, nhưng FL-28 (feature-list.md:68) chỉ nêu ghi khoản chi, số dư, cảnh báo; đọc tự động từ ảnh hoá đơn không nằm trong đó, suy luận. Việc đính ảnh hoá đơn vào một khoản chi (không đọc) thuộc RD-22 GĐ2, không phụ thuộc phiếu này.

### PO · User story

- Là du khách, tôi muốn chụp hoá đơn để app điền sẵn số tiền, nhóm, ngày, để ghi chi tiêu nhanh hơn.
- Là du khách, tôi muốn kiểm tra và sửa số app đọc, để số cuối cùng do tôi quyết.
- Là du khách, tôi muốn biết khi app không đọc được, để tự nhập.

### PO · Tiêu chí chấp nhận

1. Khi người dùng chụp hoặc chọn ảnh (khung 54, 54b) thì hệ thống xin quyền máy ảnh lúc cần và hiện đang đọc (khung 54c).
2. Khi đọc xong (khung 54d) thì hệ thống điền số tiền, mô tả, nhóm, ngày vào khoản chi để chờ người dùng kiểm tra; không tự lưu.
3. Nếu chưa đọc được số tiền (khung 54e) thì hệ thống để trống số tiền và báo "chưa xác định"; không điền 0.
4. Nếu số người dùng đã gõ khác số trên hoá đơn (khung 54f) thì hệ thống giữ số đã gõ và nêu số đọc được để so.
5. Nếu ảnh không có hoá đơn (khung 54g) thì hệ thống báo rõ và cho chụp lại hoặc nhập tay.
6. Khi người dùng xem lại ảnh thì hệ thống mở ảnh hoá đơn gốc.

### PO · Ưu tiên

Won't ở phạm vi hiện tại, vì chưa có FL cho đọc hoá đơn. Nếu CR được duyệt, đề xuất Could và đi sau FL-28.

### Khung và thao tác

| Khung | Người dùng thấy | Thao tác | Đi tới |
|---|---|---|---|
| RD-54 | Sheet trên biểu mẫu chi tiêu: Chụp hoá đơn, Chọn ảnh | Chụp; Chọn ảnh | RD-54b; trình chọn ảnh rồi RD-54c |
| RD-54b | Máy ảnh có khung hoá đơn | Chụp | RD-54c |
| RD-54c | Đang đọc hoá đơn | Chờ | RD-54d, RD-54e hoặc RD-54g |
| RD-54d | Đã điền số tiền, mô tả, nhóm, ngày; ô được điền có đánh dấu | Kiểm tra rồi Lưu; xem lại ảnh | RD-22, snackbar; sheet ảnh |
| RD-54e | Chưa đọc được số tiền, ô số tiền trống | Tự nhập số | RD-22g |
| RD-54f | Số đã gõ khác số trên hoá đơn: giữ số đã gõ, báo số trên hoá đơn | Dùng số trên hoá đơn; giữ | Tại chỗ |
| RD-54g | Ảnh không có hoá đơn | Chụp lại; tự nhập | RD-54b; RD-22f |

### Frontend · Trạng thái

- Đang tải: RD-54c, vòng tải trên ảnh.
- Rỗng: không áp dụng.
- Lỗi: đọc lỗi thì báo như RD-54g, form vẫn dùng được.
- Mất mạng: MSG-NET; ảnh vẫn gắn vào khoản chi, chỉ không đọc.

### Frontend · Component và token

- `BottomSheet`, máy ảnh qua seam `core`, `MoneyField`, `TextField`, `ChipGroup`, `Banner` info, `Button`.
- Token: ô do máy điền `--color-ai-container` và `AiMark`; cảnh báo lệch số `--color-warning-container`.

### Frontend · Nhãn dữ liệu thiếu và quyền

- Chỉ điền ô còn trống, không tự lưu. Không đọc được thì để trống, không hiện 0.
- Máy ảnh xin khi bấm Chụp; chọn ảnh dùng trình chọn của hệ thống.

### Backend · Dữ liệu

- Ảnh hoá đơn (RD-54, RD-54b).
- Kết quả đọc (RD-54c, RD-54d): số tiền, mô tả, nhóm, ngày; điền vào khoản chi để kiểm tra.
- Chưa đọc được số tiền (RD-54e): `amount = null` + trạng thái.
- Số đã gõ khác số trên hoá đơn (RD-54f): giữ số đã gõ, báo lệch.
- Ảnh không có hoá đơn (RD-54g).

### Backend · API

| Việc | Endpoint (METHOD path) | Contract (file § mục) | Ghi chú |
|---|---|---|---|
| Gửi ảnh để đọc | chưa có contract | — | Job async như plan-jobs: `202` + id, hỏi trạng thái; `Idempotency-Key` |
| Lấy kết quả đọc | chưa có contract | — | Mã thất bại: không đọc được số tiền, không phải hoá đơn |
| Lưu khoản chi | chưa có contract | — | expense-api |

### Lệch cần xử lý

**Contract**

- Đọc hoá đơn: chưa có. App không gọi thẳng dịch vụ AI hay OCR. Đề xuất: CR expense-api có job đọc ảnh, ADR chọn nhà cung cấp OCR hoặc AI đọc ảnh, khai Data safety (ảnh hoá đơn có thể chứa tên, số thẻ).
- Ngoài GĐ1 (FL-28).

**Page spec**

Chưa có page spec.

### Prompt giao việc

```text
Lập phiếu CR (không chạy /task-write, không code) cho màn RD-54 Quét hoá đơn.
Bối cảnh: prototype RD cho chụp hoá đơn, đọc số tiền, mô tả, nhóm, ngày rồi điền vào khoản chi (OFL-36). OnDetour không có FL tương ứng (spikes/research/ondetour/feature-list.md:65); DANH-MUC.md:33 gắn FL-28 nhưng FL-28 không nêu đọc hoá đơn. 7 khung: 54, 54b đến 54g.
Mục tiêu: chủ dự án quyết định đọc hoá đơn tự động có nằm trong FL-28 hay cần CR, và dùng nhà cung cấp nào.
Phạm vi khung: 54 đến 54g.
Ràng buộc: phiếu CR theo specs/docs/specflow/NEW-FEATURE-WORKFLOW.md; không build khi chưa duyệt (rule 08 mục "Màn ngoài phạm vi"); không sửa specs/; app không gọi trực tiếp dịch vụ đọc ảnh hay dịch vụ AI, chỉ qua Backend; ảnh hoá đơn là dữ liệu người dùng, không log, khai Data safety; kết quả đọc chỉ điền sẵn, người dùng kiểm tra rồi mới lưu; không hiện 0 thay cho chưa đọc được.
Nội dung phiếu phải có: nhà cung cấp đọc ảnh và chi phí vận hành; ảnh hưởng contract Backend; ảnh hưởng chính sách quyền riêng tư; phụ thuộc RD-22 (khoản chi); phương án thu hẹp (chỉ đính ảnh, không đọc); ước lượng công.
AC của phiếu (EARS): khi đọc xong thì điền sẵn và chờ kiểm tra; nếu chưa đọc được số tiền thì để trống và báo chưa xác định; nếu số đã gõ khác thì giữ số đã gõ; nếu ảnh không có hoá đơn thì báo rõ.
Đầu ra mong muốn: một file phiếu CR trong specs/afp-ecosystem/ qua PR tiêu đề bắt đầu bằng (ecosystem), kèm dòng DECISIONS.md khi chủ dự án chốt.
Cách kiểm: người duyệt đối chiếu 7 khung với phiếu, không thiếu khung; trích dẫn có file:dòng.
```

---

## RD-56 Bản đồ chuyến đi

Mã travel-connect: FL-17 · OnDetour: OFL-17 · File: [man-56.js](man-56.js) · 5 khung

### Giai đoạn

GĐ1 (FL-17 feature-list.md:57, Must; F-GD1-31 và F-GD1-32 PRD-GD1.md:224 đến 225; page spec itinerary-map.md). Mọi khung 56 đến 56e thuộc GĐ1. Nút "chỉ đường" trong DANH-MUC.md:29 chưa có nguồn trong FL-17, suy luận, cần chủ dự án xác nhận.

### PO · User story

- Là du khách, tôi muốn xem các nơi trong một ngày trên bản đồ theo thứ tự, để hình dung đường đi.
- Là du khách, tôi muốn xem cả chuyến hoặc danh sách chặng, để so các ngày.
- Là du khách, tôi muốn biết nơi nào không định vị được, để biết bản đồ chưa đủ.

### PO · Tiêu chí chấp nhận

1. Khi người dùng mở bản đồ (khung 56) thì hệ thống hiện các nơi của ngày theo thứ tự lịch trình, nối bằng tuyến; chọn một nơi khác (khung 56b) thì hiện thẻ nơi đó.
2. Khi người dùng chuyển sang danh sách chặng (khung 56c) thì hệ thống hiện thời gian, quãng đường, chi phí từng chặng; thiếu thì ghi "chưa xác định".
3. Khi người dùng chọn cả chuyến (khung 56d) thì hệ thống hiện mọi ngày trên một bản đồ, phân biệt theo ngày.
4. Nếu một nơi thiếu toạ độ (khung 56e) thì hệ thống không vẽ ghim, liệt kê nơi đó là "chưa xác định" vị trí và báo thiếu dữ liệu.
5. Nếu tuyến giữa hai nơi thiếu thì hệ thống báo thiếu tuyến và không làm phương án mất hợp lệ.

### PO · Ưu tiên

Must (GĐ1, FL-17 Must). Vì xem lịch trình trên bản đồ là phần người dùng kỳ vọng ở app lập lịch.

### Khung và thao tác

| Khung | Người dùng thấy | Thao tác | Đi tới |
|---|---|---|---|
| RD-56 | Bản đồ các nơi trong ngày: ghim đánh số, tuyến giữa hai nơi liền nhau, hàng chọn ngày, tấm dưới thẻ nơi | Vuốt thẻ; chạm ghim; chạm thẻ | RD-56b; RD-56b; RD-57 hoặc RD-06 |
| RD-56b | Một nơi khác được chọn, bản đồ dời tới nếu ghim bị che | Chạm "Nơi sau" | Tại chỗ |
| RD-56c | Danh sách chặng theo thứ tự, thời gian, quãng đường | Chạm một chặng | RD-58 |
| RD-56d | Cả chuyến: ghim màu theo ngày kèm số | Chọn một ngày | RD-56 |
| RD-56e | Có nơi không định vị được, nằm ở mục riêng trong danh sách | Chạm nơi đó | RD-57 |

### Frontend · Trạng thái

- Đang tải: khung bản đồ xám có vòng tải; danh sách chặng skeleton.
- Rỗng: không nơi nào có toạ độ: "Chưa có địa điểm nào định vị được trên bản đồ." và nút "Xem dạng danh sách".
- Lỗi: "Không tải được bản đồ. Lịch trình vẫn xem được dạng danh sách." với "Thử lại" và "Xem dạng danh sách".
- Mất mạng: ST-OFFLINE và "Thử lại".

### Frontend · Component và token

- `MapView`, `MapPin` đánh số, `RouteSegment`, `UnlocatedList`, `BottomSheet`, `ChipGroup` chọn ngày, `LegRow`, `Button`, `StateView`.
- Token: `--color-map-day-1…7` luôn kèm số; tuyến dày theo `--space-1`.
- Chuyển động: lướt tới khung nhìn mới `--motion-slow`; giảm chuyển động thì nhảy thẳng.

### Frontend · Nhãn dữ liệu thiếu và quyền

- Nơi thiếu toạ độ ghi "Không định vị được" và giữ số thứ tự. Chặng thiếu thời gian, quãng đường ghi "chưa xác định". Đoạn không có tuyến ghi "Không có dữ liệu tuyến đường", không vẽ đường.
- Không xin vị trí; chỉ đường mở app bản đồ ngoài.
- Ghim đọc số thứ tự, tên, giờ; danh sách chặng là cách thay thế bản đồ.

### Backend · Dữ liệu

- Các nơi trong ngày theo thứ tự (RD-56, RD-56b): `points[]` — `order`, `activityId`, `placeId`, `name`, `type`, `coordinates`.
- Tuyến: `segments[]` — `status`, `encodedPolyline` (polyline5).
- Danh sách chặng (RD-56c): `Leg` — `transportMode`, `duration`, `distance`, `cost`, `source`, `routeStatus`.
- Cả chuyến (RD-56d): mọi ngày.
- Nơi không định vị được (RD-56e): `unlocatable[]`.
- Chỉ đường: mở app bản đồ ngoài bằng toạ độ.

### Backend · API

| Việc | Endpoint (METHOD path) | Contract (file § mục) | Ghi chú |
|---|---|---|---|
| Bản đồ một ngày | GET /api/app/v1/routing/trips/{tripId}/itinerary/map | route-api.md §2.1 | Query `date`; `422 ROUTING_DATE_NOT_IN_ITINERARY` |
| Bản đồ cả chuyến | GET /api/app/v1/routing/trips/{tripId}/itinerary/map | route-api.md §2.1 | Bỏ `date` |
| Thời gian, quãng đường, chi phí chặng | GET /api/app/v1/itinerary/trips/{tripId}/itinerary | itinerary-api.md §2.7, §3.6 | `itineraryVersion` lệch thì tải lại lịch trình |
| Hiển thị bản đồ | — (Mapbox SDK trên máy) | ADR-E05 Decision 1 | Token công khai; không vẽ đường thẳng cho đoạn `unavailable` |

### Lệch cần xử lý

**Contract**

- Chỉ đường bằng app bản đồ ngoài: mở intent ngoài app, không qua Backend; ADR-E05 không nói tới. Đề xuất: ghi thêm vào ADR-E05 (không cần CR contract).
- Lựa chọn lưu trú, ăn uống chưa xếp lịch có hiện trên bản đồ không: CQ-RT-01 còn mở.

**Page spec**

`itinerary-map`: spec là tab Bản đồ cạnh tab Lịch trình; RD-56 là màn riêng mở từ lịch. Spec ghi chip "Tất cả" và ghim "N1·1"; RD ghi "Cả chuyến". Spec cho chạm ghim ra thẻ nhỏ rồi `place-detail`; RD dùng tấm dưới vuốt ngang, mở RD-57. Bản mẫu vẽ tuyến theo phố minh hoạ; khi làm thật đoạn không có tuyến phải để trống theo AC-F32.2.

### Prompt giao việc

```text
/task-write
Bối cảnh: App Android AI Travel Planner (Flutter). Màn RD-56 Bản đồ chuyến đi, 5 khung (56, 56b đến 56e). FL-17 (GĐ1, Must; F-GD1-31, F-GD1-32).
Mục tiêu: hiện các nơi theo thứ tự trong ngày hoặc cả chuyến, tuyến nối, danh sách chặng, nơi thiếu vị trí.
Phạm vi khung: 56, 56b, 56c, 56d, 56e. Nút chỉ đường: hỏi chủ dự án trước khi làm.
Ràng buộc: rule 01 (no spec no code, test( đỏ trước feat(, không sửa expected value cho xanh, không thêm dependency, không đổi kiến trúc); rule 08 (page spec itinerary-map.md, đọc cả export gốc, token và component từ MASTER.md); bản đồ chỉ dùng mapbox_maps_flutter qua đúng một file seam trong core (ADR-E05); đủ 4 trạng thái; nhãn "chưa xác định", "chưa gồm", "ước tính chưa đủ"; thiếu toạ độ hoặc tuyến thì báo thiếu dữ liệu, không đoán; contract chỉ đọc, thiếu field thì ESCALATION.md; không gọi trực tiếp dịch vụ tuyến đường, chỉ qua Backend.
AC:
1. Mở bản đồ thì hiện các nơi của ngày theo thứ tự, nối bằng tuyến; chọn nơi khác thì hiện thẻ nơi đó.
2. Danh sách chặng hiện thời gian, quãng đường, chi phí; thiếu thì chưa xác định.
3. Cả chuyến hiện mọi ngày, phân biệt theo ngày.
4. Nơi thiếu toạ độ thì không vẽ ghim, liệt kê là chưa xác định vị trí.
5. Thiếu tuyến thì báo thiếu tuyến, phương án vẫn hợp lệ.
Đầu ra mong muốn: màn Bản đồ chuyến đi, repository giả và thật đổi bằng override provider, test unit và widget, journal ghi.
Cách kiểm: flutter test test/features/map và flutter analyze sạch; bash scripts/ci/check-android.sh devDebug sạch; ảnh chụp máy thật cạnh export các khung 56, 56c, 56d, 56e.
```

---

## RD-57 Chi tiết hoạt động

Mã travel-connect: FL-14, FL-16, FL-30 · OnDetour: OFL-09, OFL-10 · File: [man-57.js](man-57.js) · 9 khung

### Giai đoạn

Màn trộn. GĐ1: khung 57, 57b, 57d, 57e, 57g, 57i (xem một nơi trong lịch trình, trùng giờ và gợi ý giờ khác, chọn giờ, chuyển ngày, tuỳ chọn như cố định hoặc xoá, nơi thiếu thông tin): FL-14 feature-list.md:54, FL-16 :56, FL-30 :70; F-GD1-18, 19, 28, 29 PRD-GD1.md:201, 202, 216, 217; page spec activity-edit.md. GĐ2: khung 57h (thêm chi tiêu) và phần chi tiêu, ngân sách của hoạt động trong khung 57c: FL-28 feature-list.md:68. Suy luận, chưa có nguồn: khung 57f (thêm dự phòng) và phần ghi chú trong khung 57c, vì OFL-10 và OFL-13 không có FL tương ứng trực tiếp (FL-08 là phương án thay thế cả lịch, không phải nơi dự phòng của từng hoạt động); cần chủ dự án quyết nằm trong GĐ1 hay lập CR. Lối vào check-in từ màn này thuộc RD-50 (GĐ3).

### PO · User story

- Là du khách, tôi muốn xem giờ mở cửa và được gợi ý giờ khác khi trùng giờ, để xếp đúng giờ.
- Là du khách, tôi muốn đổi ngày, giờ, đánh dấu cố định hoặc xoá một hoạt động, để lịch đúng ý mình.
- Là du khách đang đi (GĐ2), tôi muốn ghi chi tiêu ngay từ hoạt động, để không phải mở màn khác.

### PO · Tiêu chí chấp nhận

1. Khi người dùng mở một hoạt động (khung 57) thì hệ thống hiện giờ mở cửa, thời lượng, giờ bắt đầu và liên kết nhà cung cấp nếu có; thiếu thì ghi "chưa xác định".
2. Nếu giờ chọn trùng hoạt động khác (khung 57b) thì hệ thống cảnh báo, gợi ý giờ khác và vẫn cho lưu theo lựa chọn của người dùng.
3. Khi người dùng chọn giờ (khung 57d) hoặc chuyển sang ngày khác (khung 57e) thì hệ thống không xếp ngoài giờ mở cửa đã biết; thiếu giờ mở cửa thì cảnh báo.
4. Khi người dùng đánh dấu cố định (khung 57g) thì hệ thống giữ hoạt động nguyên ngày, giờ, nơi khi tạo lại lịch trình (AC-F29.1), nhưng người dùng vẫn sửa tay được (AC-F29.3).
5. Nếu nơi thiếu giờ mở cửa hoặc thời lượng (khung 57i) thì hệ thống ghi "chưa xác định" và đưa vào "gợi ý chưa xếp giờ" khi thiếu thời lượng.
6. Khi người dùng thêm chi tiêu (GĐ2, khung 57h) thì hệ thống ghi khoản chi gắn với hoạt động và cập nhật số dư ngân sách.

### PO · Ưu tiên

Must (GĐ1, FL-14 và FL-16 Must; đánh dấu cố định Could) cho xem, đổi giờ, chuyển ngày; Should (GĐ2, FL-28) cho chi tiêu. Vì đổi giờ theo giờ mở cửa là lõi của chỉnh sửa tay.

### Khung và thao tác

| Khung | Người dùng thấy | Thao tác | Đi tới |
|---|---|---|---|
| RD-57 | Một nơi trong lịch: ảnh, tên, ngày, giờ, giờ mở cửa, thời lượng, phương tiện, Cố định, dự phòng, ghi chú, chi tiêu, ngân sách, Check-in, trang nhà cung cấp | Chạm giờ; chạm ngày; Thêm dự phòng; ba chấm; Check-in | RD-57d; RD-57e; RD-57f; RD-57g; RD-50 |
| RD-57b | Trùng giờ với nơi khác: cảnh báo và giờ gợi ý | Dùng giờ gợi ý; giữ | Tại chỗ |
| RD-57c | Đã có dự phòng, ngân sách, ghi chú, chi tiêu | Đổi sang dự phòng; Thêm chi tiêu | Tại chỗ; RD-57h |
| RD-57d | Sheet chọn giờ hai cột cuộn | Xong | RD-57 |
| RD-57e | Sheet chuyển sang ngày khác | Chọn ngày | RD-63, snackbar "Đã chuyển sang ngày …" |
| RD-57f | Sheet thêm dự phòng | Chọn nơi | RD-57c |
| RD-57g | Menu: đổi quán, chuyển vào dự phòng, xoá | Chọn | Sheet đổi quán như RD-63c; RD-63; hộp thoại xoá |
| RD-57h | Thêm chi tiêu cho nơi này | Lưu | RD-57c |
| RD-57i | Nơi còn thiếu thông tin | Xem trang nhà cung cấp | Trình duyệt ngoài |

### Frontend · Trạng thái

- Đang tải: skeleton ảnh và các dòng; lưu một thay đổi hiện "Đang lưu…" rồi "Đã lưu".
- Rỗng: không áp dụng.
- Lỗi: lưu lỗi thì MSG-SAVE-FAIL, trả giá trị cũ trên màn, "Thử lại".
- Mất mạng: MSG-NET, thao tác không áp.

### Frontend · Component và token

- `PlaceDetail`, `ActivityRow` dạng chi tiết, `Switch` Cố định, `TimeField` kiểu cuộn, `MoneyField`, `ExpenseRow`, `BottomSheet`, `Snackbar`.
- Token: cảnh báo `--color-warning-container` với `--color-on-warning-container`; cố định có icon ghim.

### Frontend · Nhãn dữ liệu thiếu và quyền

- Giờ mở cửa thiếu: "Chưa có giờ mở cửa — hãy kiểm tra trước khi đi". Thời lượng, giá thiếu: "chưa xác định".
- Check-in xin máy ảnh ở RD-50b.
- Cảnh báo không chặn lưu (MASTER P4); luôn có icon và chữ.

### Backend · Dữ liệu

- Một nơi trong lịch (RD-57): `Activity` — `date`, `startTime`, `endTime`, `place`, `isPinned`, `isManuallyEdited`, `warnings`.
- Giờ mở cửa, gợi ý giờ (RD-57b): `place.openingHours`, cảnh báo `time_overlap`, `outside_opening_hours`.
- Chọn giờ (RD-57d), chuyển ngày (RD-57e).
- Dự phòng (RD-57c, RD-57f): nơi thay thế cho hoạt động.
- Ngân sách, ghi chú, chi tiêu của hoạt động (RD-57c, RD-57h).
- Tuỳ chọn hoạt động (RD-57g): cố định, xoá.
- Nơi thiếu thông tin (RD-57i): `status = unknown`.
- Liên kết nhà cung cấp: `providerUrl`. Lối vào check-in.

### Backend · API

| Việc | Endpoint (METHOD path) | Contract (file § mục) | Ghi chú |
|---|---|---|---|
| Đọc hoạt động | GET /api/app/v1/itinerary/trips/{tripId}/itinerary | itinerary-api.md §2.7 | Không có GET một hoạt động; lấy từ lịch trình |
| Đổi giờ, chuyển ngày, xoá | PUT /api/app/v1/itinerary/trips/{tripId}/itinerary/activities | itinerary-api.md §2.8 | Giờ bắt đầu ≥ giờ kết thúc bị chặn `422`; chồng giờ chỉ cảnh báo |
| Cố định, bỏ cố định | PATCH /api/app/v1/itinerary/trips/{tripId}/itinerary/activities/{activityId} | itinerary-api.md §2.9 | `{ version, isPinned }` |
| Dự phòng, ghi chú, ngân sách hoạt động | chưa có contract | — | |
| Thêm chi tiêu | chưa có contract | — | expense-api |

### Lệch cần xử lý

**Contract**

- Gợi ý giờ khác khi trùng (RD-57b): contract chỉ trả cảnh báo, không trả giờ gợi ý. App tự tính từ `openingHours` được, hoặc CR. Đề xuất: App tính trên máy, ghi page spec; cần thì CR itinerary-api.
- Dự phòng, ghi chú, ngân sách riêng của hoạt động: `Activity` không có. Đề xuất: CR itinerary-api (OFL-09, OFL-10), để giai đoạn sau.
- Đổi phương tiện từ màn này: không có field chọn phương tiện cho chặng. Xem RD-58.
- Ảnh nơi: B-06.

**Page spec**

`activity-edit`: spec là `BottomSheet` chỉ có giờ bắt đầu, giờ kết thúc, Cố định, nút Lưu; RD-57 là màn đầy đủ, sửa từng dòng tự lưu. Dự phòng, ghi chú, chi tiêu, ngân sách, check-in không có trong spec. Spec có biến thể B "Đưa vào lịch" bắt buộc nhập thời lượng; RD làm ở RD-63m.

### Prompt giao việc

```text
/task-write
Bối cảnh: App Android AI Travel Planner (Flutter). Màn RD-57 Chi tiết hoạt động. Làm phần GĐ1: khung 57, 57b, 57d, 57e, 57g, 57i (FL-14, FL-16, FL-30; F-GD1-18, 19, 28, 29). Khung 57h và phần chi tiêu, ngân sách trong 57c (FL-28) để GĐ2. Khung 57f (dự phòng) và ghi chú: dừng, hỏi chủ dự án có nằm trong FL-14 hay FL-16 không, nếu không thì lập phiếu CR riêng.
Mục tiêu: xem một hoạt động, đổi giờ có gợi ý theo giờ mở cửa, chuyển ngày, đánh dấu cố định, xoá.
Phạm vi khung: 57, 57b, 57d, 57e, 57g, 57i.
Ràng buộc: rule 01 (no spec no code, test( đỏ trước feat(, không sửa expected value cho xanh, không thêm dependency, không đổi kiến trúc); rule 08 (page spec activity-edit.md, đọc cả export gốc, token và component từ MASTER.md); đủ 4 trạng thái; nhãn "chưa xác định", "chưa gồm", "ước tính chưa đủ", "gợi ý chưa xếp giờ", không hiện 0 thay cho không biết; không xếp ngoài giờ mở cửa đã biết, thiếu giờ mở cửa thì cảnh báo; chồng giờ thì cảnh báo, không chặn; contract chỉ đọc, thiếu field thì ESCALATION.md; liên kết nhà cung cấp tĩnh, không theo dõi lượt bấm; không tự đổi lịch trình.
AC:
1. Mở hoạt động thì hiện giờ mở cửa, thời lượng, giờ bắt đầu; thiếu thì chưa xác định.
2. Trùng giờ thì cảnh báo, gợi ý giờ khác, vẫn cho lưu.
3. Chọn giờ hoặc chuyển ngày không xếp ngoài giờ mở cửa đã biết; thiếu giờ mở cửa thì cảnh báo.
4. Đánh dấu cố định thì giữ nguyên khi tạo lại; vẫn sửa tay được.
5. Thiếu thời lượng thì vào gợi ý chưa xếp giờ.
Đầu ra mong muốn: màn Chi tiết hoạt động phần GĐ1, test unit và widget, journal ghi.
Cách kiểm: flutter test test/features/itinerary và flutter analyze sạch; ảnh chụp máy thật cạnh export các khung 57, 57b, 57d, 57e, 57g, 57i.
```

---

## RD-58 Di chuyển giữa hai nơi

Mã travel-connect: FL-09 · OnDetour: OFL-11 · File: [man-58.js](man-58.js) · 6 khung

### Giai đoạn

GĐ1 (FL-09 feature-list.md:49, Must; F-GD1-20 PRD-GD1.md:203; thêm chặng bằng tay theo FL-16 feature-list.md:56; OFL-11). Mọi khung 58 đến 58f thuộc GĐ1. Chưa có page spec riêng cho màn này trong specs/afp-design/app/pages (gần nhất activity-edit.md). Việc thêm chặng có giờ đi, giờ tới, qua đêm là suy luận từ OFL-11, vì FL-09 chỉ nêu phương tiện và chặng do hệ thống tính.

### PO · User story

- Là du khách, tôi muốn xem thời gian, quãng đường, chi phí giữa hai nơi, để biết đi có kịp không.
- Là du khách, tôi muốn đổi phương tiện của một chặng, để hợp ngân sách và sức khoẻ.
- Là du khách, tôi muốn thêm chặng di chuyển tự nhập với giờ đi, giờ tới, kể cả qua đêm, để lịch có cả chuyến tàu hoặc xe đêm.

### PO · Tiêu chí chấp nhận

1. Khi người dùng mở một chặng (khung 58) thì hệ thống hiện thời gian, quãng đường, chi phí và phương tiện đang chọn; dữ liệu thiếu ghi "chưa xác định" và không làm phương án mất hợp lệ.
2. Khi người dùng đổi phương tiện thì hệ thống cho chọn trong các phương tiện hợp lệ của chặng (liên tỉnh hoặc nội thành) và tính lại thời gian, chi phí.
3. Khi người dùng thêm di chuyển (khung 58b, 58c) thì hệ thống cho chọn điểm xuất phát; khi đã điền đủ (khung 58d) thì mới cho lưu.
4. Khi người dùng chọn giờ tới và ngày tới (khung 58e) thì hệ thống cho giờ tới sang ngày sau (qua đêm); giờ tới không được trước giờ đi.
5. Nếu chặng nằm trong lịch (khung 58f) thì hệ thống hiện vị trí của chặng giữa các hoạt động và báo khi chặng làm trễ hoạt động sau.

### PO · Ưu tiên

Must (GĐ1, FL-09 Must). Vì chặng và phương tiện quyết định giờ và chi phí của cả lịch trình.

### Khung và thao tác

| Khung | Người dùng thấy | Thao tác | Đi tới |
|---|---|---|---|
| RD-58 | Sheet một chặng: thời gian, quãng đường, chi phí, tám phương tiện, báo trễ | Chọn phương tiện khác | Tại chỗ, số đổi theo |
| RD-58b | Sheet thêm di chuyển: điểm đầu, điểm cuối, phương tiện, giờ đi, giờ tới | Chạm điểm xuất phát | RD-58c |
| RD-58c | Sheet chọn điểm: nơi trong lịch, bến xe, nhà ga, sân bay, tên tự gõ | Chọn | RD-58d |
| RD-58d | Đã điền đủ chuyến bay | Chạm giờ tới | RD-58e |
| RD-58e | Sheet giờ và ngày tới, qua đêm thì sang hôm sau | Xong; Lưu | RD-58d; RD-58f |
| RD-58f | Chuyến đi lại nằm trong lịch, trước nơi bắt đầu sau nó | Chạm để sửa | RD-58b |

### Frontend · Trạng thái

- Đang tải: số của chặng skeleton khi đổi phương tiện.
- Rỗng: không áp dụng.
- Lỗi: lưu lỗi MSG-SAVE-FAIL, "Thử lại".
- Mất mạng: MSG-NET, không lưu.

### Frontend · Component và token

- `LegRow`, `ChipGroup` hai nhóm Liên tỉnh và Nội thành, `TimeField`, `BottomSheet`, `Button`, `Snackbar`.
- Token: phương tiện đang chọn luôn thấy trọn trong hàng; trễ `--color-warning`.

### Frontend · Nhãn dữ liệu thiếu và quyền

- Thời gian, quãng đường, chi phí thiếu: "chưa xác định". Xe khách, tàu, máy bay chạy theo lịch riêng nên không ước tính giờ.
- Không xin quyền.

### Backend · Dữ liệu

- Một chặng (RD-58): `Leg` — `scope`, `transportMode`, `duration`, `distance`, `cost`, `source.isEstimate`, `routeStatus`.
- Thêm di chuyển (RD-58b → RD-58f): điểm xuất phát, phương tiện, giờ đi, giờ tới, ngày tới (qua đêm), nằm trong lịch.
- Tám phương tiện trên màn (có tàu thuỷ).
- Báo trễ: so `duration` với khoảng trống giữa hai hoạt động.

### Backend · API

| Việc | Endpoint (METHOD path) | Contract (file § mục) | Ghi chú |
|---|---|---|---|
| Đọc chặng | GET /api/app/v1/itinerary/trips/{tripId}/itinerary | itinerary-api.md §2.7, §3.6 | `null` + `unknown` hiện "chưa xác định" |
| Đổi phương tiện liên tỉnh của chuyến | PATCH /api/app/v1/trip/trips/{tripId} | trip-api.md §2.5 | `intercityTransport`; không làm lệch lịch |
| Thêm chuyến đi lại có giờ, qua đêm | chưa có contract | — | |
| Đổi phương tiện một chặng nội thành | chưa có contract | — | |

### Lệch cần xử lý

**Contract**

- `TransportMode` có 7 giá trị (`plane`, `train`, `coach`, `private_car`, `walking`, `motorbike`, `taxi_ride_hailing`). Màn có tám, gồm tàu thuỷ. Đề xuất: CR account-api §3.3 (enum dùng chung) hoặc bỏ tàu thuỷ khỏi màn; ESCALATION.
- Chặng do người dùng thêm, giờ đi, giờ tới, qua đêm: `Leg` là dữ liệu suy ra, không ghi được. Đề xuất: CR itinerary-api (chặng tự nhập), FL-09, OFL-11.
- Đổi phương tiện từng chặng nội thành: không có endpoint; chỉ có `preferredTransport` cả chuyến. Đề xuất: CR itinerary-api.
- Chi phí chặng liên tỉnh luôn `unknown` (CQ-IT-04). Màn phải ghi "chưa gồm chi phí di chuyển liên tỉnh".

**Page spec**

Chưa có page spec riêng. Phần chặng khớp `LegRow` của `plan-detail` và `itinerary`; tám phương tiện khớp hai nhóm của BRULE-ATP-32 ở `trip-form`.

### Prompt giao việc

```text
/task-write
Bối cảnh: App Android AI Travel Planner (Flutter). Màn RD-58 Di chuyển giữa hai nơi, 6 khung (58, 58b đến 58f). FL-09 (GĐ1, F-GD1-20) và FL-16 cho phần thêm tay.
Mục tiêu: xem chặng, đổi phương tiện, thêm chặng tự nhập có giờ đi, giờ tới, qua đêm.
Phạm vi khung: 58, 58b, 58c, 58d, 58e, 58f.
Ràng buộc: rule 01 (no spec no code, test( đỏ trước feat(, không sửa expected value cho xanh, không thêm dependency, không đổi kiến trúc); rule 08 (chưa có page spec riêng, gần nhất activity-edit.md; cần commit design({page}) hoặc chủ dự án chốt tại chỗ có ghi vết; đọc cả export gốc; token từ MASTER.md); đủ 4 trạng thái; nhãn "chưa xác định", "chưa gồm", "ước tính chưa đủ"; chặng thiếu dữ liệu không làm phương án mất hợp lệ; tiền VND số nguyên định dạng 1.250.000 đ; contract chỉ đọc, thiếu field thì ESCALATION.md; không gọi trực tiếp dịch vụ tuyến đường.
AC:
1. Mở chặng thì hiện thời gian, quãng đường, chi phí, phương tiện; thiếu thì chưa xác định.
2. Đổi phương tiện thì chỉ cho các phương tiện hợp lệ và tính lại thời gian, chi phí.
3. Thêm di chuyển phải chọn điểm xuất phát, điền đủ mới lưu.
4. Giờ tới cho phép sang ngày sau; không được trước giờ đi.
5. Chặng làm trễ hoạt động sau thì báo.
Đầu ra mong muốn: màn Di chuyển giữa hai nơi, test unit và widget, journal ghi; câu hỏi mở: số phương tiện (DANH-MUC ghi tám, FL-09 liệt kê bảy tên khác nhau nếu gộp taxi và xe công nghệ).
Cách kiểm: flutter test test/features/itinerary và flutter analyze sạch; ảnh chụp máy thật cạnh export các khung 58, 58b, 58d, 58e.
```

---

## RD-60 Khám phá

Mã travel-connect: FL-25 · OnDetour: OFL-22, OFL-26, OFL-28, OFL-29 · File: [man-60.js](man-60.js) · 3 khung

### Giai đoạn

GĐ3 (FL-25 feature-list.md:65, Should; DANH-MUC.md:42). Mọi khung 60, 60b, 60g thuộc GĐ3. Tab "nơi đang ở" (bài trong 15 km) cần vị trí (FL-23, GĐ3). Nút dịch bài ở khung 60g thuộc OFL-29, không có FL: Ngoài phạm vi (cần CR); app chỉ có một locale vi. Bảng tin check-in dựa vào RD-50 để có nội dung.

### PO · User story

- Là du khách, tôi muốn xem bảng tin check-in của mọi người, để lấy ý tưởng nơi đi.
- Là du khách, tôi muốn xem riêng bài của bạn bè, để biết bạn mình đi đâu.
- Là du khách, tôi muốn thích, lưu, ẩn hoặc báo cáo một bài, để kiểm soát điều mình thấy.

### PO · Tiêu chí chấp nhận

1. Khi người dùng mở Khám phá (khung 60) thì hệ thống hiện bảng tin thứ tự thời gian, mỗi bài có người đăng, ảnh kèm tên nơi, hàng nút và lời kể.
2. Khi người dùng vuốt ngang thì hệ thống đổi giữa các tab bảng tin và vạch dưới tab chạy theo tay.
3. Nếu người dùng chưa theo dõi ai hoặc bạn bè chưa có bài (khung 60b) thì hệ thống hiện trạng thái rỗng kèm gợi ý theo dõi.
4. Khi người dùng mở tuỳ chọn của bài (khung 60g) thì hệ thống cho lưu, ẩn bài, ẩn bài của một người, báo cáo.
5. Khi người dùng thích hoặc lưu thì hệ thống cập nhật ngay; nếu lỗi mạng thì hoàn lại trạng thái cũ và báo.
6. Nếu tab nơi đang ở cần vị trí mà người dùng chưa cấp thì hệ thống xin quyền đúng lúc kèm giải thích, từ chối thì các tab khác vẫn dùng được.

### PO · Ưu tiên

Should (GĐ3, FL-25 Should). Vì bảng tin là cửa vào cộng đồng, nhưng chỉ có giá trị khi có bài.

### Khung và thao tác

| Khung | Người dùng thấy | Thao tác | Đi tới |
|---|---|---|---|
| RD-60 | Khám phá: ba tab nơi đang ở, Dành cho bạn, Bạn bè; bảng tin bài check-in; nút Bản đồ và Tìm | Vuốt đổi tab; chạm ảnh; bình luận; chạm người; Bản đồ; Tìm | Tại chỗ; RD-09d; RD-09; RD-08; RD-02; RD-04 |
| RD-60b | Tab Bạn bè chưa có bài | Tìm bạn | RD-04d |
| RD-60g | Menu một bài: ẩn bài, ẩn mọi bài của người này, báo cáo | Chọn | Tại chỗ, snackbar; sheet báo cáo |

### Frontend · Trạng thái

- Đang tải: skeleton hai thẻ bài.
- Rỗng: RD-60b; tab hết bài: "Hết bài để xem".
- Lỗi: ST-ERROR và "Thử lại".
- Mất mạng: ST-OFFLINE, như RD-39k.

### Frontend · Component và token

- `PostCard`, `Tabs` vuốt ngang, `IconButton`, `BottomSheet`, `Dialog`, `Snackbar`, `StateView`, `BottomNav` mục Khám phá.
- Token: chữ trên ảnh có nền đậm; vạch dưới tab `--color-primary`.
- Chuyển động: vạch tab chạy theo tay khi vuốt; tim nảy `--motion-spring`.

### Frontend · Nhãn dữ liệu thiếu và quyền

- Tab nơi đang ở cần vị trí: xin khi mở tab này lần đầu, từ chối thì dùng thành phố của chuyến đang đi.
- Ảnh có mô tả cho trình đọc màn hình; tab vuốt có thể chạm.

### Backend · Dữ liệu

- Bảng tin ba tab (RD-60, RD-60b): Dành cho bạn, Bạn bè, … — bài check-in, chuyến chia sẻ.
- Thích, lưu, dịch, ẩn, báo cáo (RD-60g).
- Bạn bè chưa có bài (RD-60b).

### Backend · API

| Việc | Endpoint (METHOD path) | Contract (file § mục) | Ghi chú |
|---|---|---|---|
| Bảng tin | chưa có contract | — | Phân trang theo con trỏ; lọc người đã chặn |
| Thích, lưu, ẩn, báo cáo | chưa có contract | — | Idempotent theo (người, bài) |
| Dịch bài | chưa có contract | — | Gọi dịch vụ dịch qua Backend |

### Lệch cần xử lý

**Contract**

- Bảng tin: chưa có. Đề xuất: feed-api / post-api, ngoài GĐ1.
- Dịch bài gửi nội dung người khác ra dịch vụ ngoài: khai Data safety. ESCALATION.
- Xếp hạng "Dành cho bạn" có dùng hồ sơ du lịch không: chưa quyết.

**Page spec**

Chưa có page spec. Cộng đồng ngoài GĐ1 (MASTER P8).

### Prompt giao việc

```text
/task-write
Bối cảnh: App Android AI Travel Planner (Flutter). Màn RD-60 Khám phá, 3 khung (60, 60b, 60g). FL-25 (GĐ3, bắt đầu chỉ sau cổng M2). Nút dịch bài: không build (OFL-29, một locale vi), lập phiếu CR riêng nếu chủ dự án muốn.
Mục tiêu: bảng tin check-in ba tab vuốt ngang, thích, lưu, ẩn, báo cáo.
Phạm vi khung: 60, 60b, 60g.
Ràng buộc: rule 01 (no spec no code, test( đỏ trước feat(, không sửa expected value cho xanh, không thêm dependency, không đổi kiến trúc); rule 08 (chưa có page spec cho màn, cần commit design({page}) hoặc chủ dự án chốt tại chỗ có ghi vết; đọc cả export gốc; token từ MASTER.md); đủ 4 trạng thái (60b là rỗng); nhãn dữ liệu thiếu đúng chữ; contract chỉ đọc, thiếu field bảng tin thì ESCALATION.md; Q-08 chưa chốt nên báo cáo chỉ ghi nhận; quyền vị trí xin đúng lúc, từ chối thì tab khác vẫn chạy; không log vị trí.
AC:
1. Mở Khám phá thì hiện bảng tin theo thời gian, mỗi bài có người đăng, ảnh kèm tên nơi, hàng nút, lời kể.
2. Vuốt ngang thì đổi tab, vạch dưới chạy theo tay.
3. Chưa theo dõi ai hoặc bạn chưa có bài thì hiện rỗng kèm gợi ý.
4. Tuỳ chọn bài: lưu, ẩn bài, ẩn bài của một người, báo cáo.
5. Thích hoặc lưu cập nhật ngay, lỗi mạng thì hoàn lại.
6. Tab nơi đang ở: xin quyền đúng lúc, từ chối thì tab khác vẫn chạy.
Đầu ra mong muốn: màn Khám phá, test unit và widget, journal ghi.
Cách kiểm: flutter test test/features/community và flutter analyze sạch; ảnh chụp máy thật cạnh export các khung 60, 60b, 60g.
```

---

## RD-61 AI đang lên lịch trình

Mã travel-connect: FL-07 · OnDetour: OFL-38 · File: [man-61.js](man-61.js) · 3 khung

### Giai đoạn

GĐ1 (FL-07 feature-list.md:47, F-GD1-14 PRD-GD1.md:197, NFR-ATP-11 tạo lịch trình p95 dưới 60 giây feature-list.md:72; page spec plan-generating.md). Mọi khung 61, 61b, 61c thuộc GĐ1. Việc "báo khi xong" lúc app ở nền bằng thông báo đẩy thuộc GĐ2 (FL-29); ở GĐ1 báo trong app (02-tech-stack.md: GĐ1 không dùng thông báo đẩy).

### PO · User story

- Là du khách, tôi muốn thấy tiến trình khi AI đang lên lịch, để biết app không bị treo.
- Là du khách, tôi muốn rời màn mà việc vẫn chạy, để làm việc khác trong lúc chờ.
- Là du khách, tôi muốn được đưa tới màn chọn phương án khi xong, để không phải tìm lại.

### PO · Tiêu chí chấp nhận

1. Khi người dùng gửi yêu cầu lập lịch thì hệ thống hiện màn chờ có tiến trình và nút huỷ, không khoá cả app (khung 61).
2. Khi người dùng thu nhỏ màn (khung 61b) thì hệ thống hiện chuyến đang chờ ở Trang chủ và việc vẫn chạy trên máy chủ.
3. Khi lập lịch xong và người dùng đang ở app (khung 61c) thì hệ thống tự mở màn chọn phương án RD-62.
4. Khi người dùng mở lại app thì hệ thống đọc trạng thái job từ máy chủ, không dựa vào bộ nhớ cục bộ (AC-F14.8), hỏi trạng thái định kỳ 2 giây một lần.
5. Nếu quá thời gian chờ, lỗi hoặc không có phương án thì hệ thống nói rõ và cho thử lại giữ nguyên Idempotency-Key.
6. Khi người dùng huỷ thì hệ thống dừng việc và không lưu lịch trình nào.

### PO · Ưu tiên

Must (GĐ1, FL-07 Must). Vì đây là mục tiêu số một của GĐ1 và là lúc người dùng dễ bỏ app nhất.

### Khung và thao tác

| Khung | Người dùng thấy | Thao tác | Đi tới |
|---|---|---|---|
| RD-61 | Đang lên lịch: cảnh nền trôi, La Cà kể lần lượt việc AI đang làm, không ghi phần trăm, nút thu nhỏ | Thu nhỏ; chờ | RD-61b; RD-61c |
| RD-61b | Đã thu nhỏ về Trang chủ, dòng chuyến ghi "AI đang lên lịch trình", snackbar "AI vẫn đang lên lịch trình, xong sẽ báo" | Chạm dòng chuyến | RD-61 |
| RD-61c | Vừa xong, mừng một chút rồi tự mở màn chọn phương án | Không cần thao tác | RD-62 |

### Frontend · Trạng thái

- Đang tải: chính là màn này, tiến trình không xác định; gọi `202` và `jobId`, hỏi trạng thái 2 giây một lần.
- Rỗng: xong mà không có phương án: MSG-PLAN-NONE, nút "Sửa chuyến đi" sang RD-31 và "Thử lại".
- Lỗi: MSG-PLAN-FAIL, lịch đang có giữ nguyên, nút "Thử lại" và "Về chuyến đi".
- Mất mạng: ST-OFFLINE; lượt vẫn chạy trên máy chủ, có mạng lại thì hỏi trạng thái.

### Frontend · Component và token

- `GeneratingProgress`, `Mascot` La Cà kể chuyện, `IconButton` thu nhỏ, `Snackbar`.
- Token: nền `--color-primary` nhạt, chữ `t-title-md`; nét đứt `--color-ai-outline`.
- Chuyển động: cảnh nền lặp mỗi 360px, chỉ lặp khi đang chờ; giảm chuyển động thì đứng yên.

### Frontend · Nhãn dữ liệu thiếu và quyền

- Không có nhãn thiếu. Không xin quyền ở đây; báo khi xong dùng thông báo trong app.
- Trình đọc màn hình báo khi tạo xong.

### Backend · Dữ liệu

- Job đang chạy (RD-61): `PlanJob` — `status`, `stage` (`analyzing_request`, `loading_place_data`, `generating_candidates`, `validating_and_costing`), `createdAt`, `startedAt`.
- Thu nhỏ về Trang chủ (RD-61b): job vẫn chạy ở máy chủ; mở lại lấy `jobId` từ `Trip.planning`.
- Vừa xong, tự mở chọn phương án (RD-61c): `status = succeeded`, `optionCount`.
- Thất bại: `failure.code`, `messageVi`.

### Backend · API

| Việc | Endpoint (METHOD path) | Contract (file § mục) | Ghi chú |
|---|---|---|---|
| Tạo job | POST /api/app/v1/planner/trips/{tripId}/plan-jobs | itinerary-api.md §2.1 | `202`; `Idempotency-Key`; cùng key không gọi AI lần hai |
| Hỏi trạng thái | GET /api/app/v1/planner/plan-jobs/{jobId} | itinerary-api.md §2.2 | 2 giây một lần tới `succeeded`, `failed`, `cancelled`; giá trị `stage` lạ hiện "đang tạo" |
| Mở lại sau khi rời màn | GET /api/app/v1/trip/trips/{tripId} | trip-api.md §2.4 | `planning.jobId` |
| Huỷ | POST /api/app/v1/planner/plan-jobs/{jobId}/cancel | itinerary-api.md §2.3 | `scaffold`, chờ DX-03; App chưa dựng nút |

### Lệch cần xử lý

**Contract**

- `04-conventions` yêu cầu màn chờ AI "cho huỷ", nhưng DX-03 chưa duyệt và frame RD-61 không có nút huỷ. Đề xuất: chủ dự án chốt DX-03; không dựng nút tới khi chốt.
- Báo xong khi người dùng đã thu nhỏ: GĐ1 không có đẩy; chỉ báo khi app còn mở và đang hỏi định kỳ. Ghi page spec.
- Ngưỡng 55 giây (OQ-22) còn đề xuất.

**Page spec**

`plan-generating`: spec tiêu đề "AI đang tạo phương án cho chuyến đi của bạn", câu thêm sau 30 giây, nút text "Về danh sách chuyến đi". RD kể từng việc và thu nhỏ về Trang chủ. Spec không cho tự mở so sánh; RD-61c tự mở RD-62 nếu người dùng còn ở màn này. Chế độ tạo lại của spec có câu "Lịch trình hiện tại được giữ nguyên…"; RD chưa thấy câu này.

### Prompt giao việc

```text
/task-write
Bối cảnh: App Android AI Travel Planner (Flutter). Màn RD-61 AI đang lên lịch trình, 3 khung (61, 61b, 61c). FL-07 (GĐ1, F-GD1-14).
Mục tiêu: màn chờ có tiến trình và nút huỷ; rời màn việc vẫn chạy; xong thì tự mở RD-62.
Phạm vi khung: 61, 61b, 61c.
Ràng buộc: rule 01 (no spec no code, test( đỏ trước feat(, không sửa expected value cho xanh, không thêm dependency, không đổi kiến trúc); rule 08 (page spec plan-generating.md, đọc cả export gốc, token và component từ MASTER.md); thao tác chạy lâu: gửi nhận 202 và jobId, hỏi trạng thái định kỳ 2 giây (ADR-E03 Decision 5, 02-tech-stack.md); đọc trạng thái job từ máy chủ khi mở lại (AC-F14.8); không thông báo đẩy ở GĐ1; thử lại giữ nguyên Idempotency-Key, tối đa 1 lần tự động sau refresh token; đủ 4 trạng thái; nhãn dữ liệu thiếu đúng chữ; contract chỉ đọc, thiếu field thì ESCALATION.md; app không gọi thẳng dịch vụ AI.
AC:
1. Gửi yêu cầu thì hiện màn chờ có tiến trình và nút huỷ, không khoá app.
2. Thu nhỏ thì chuyến chờ hiện ở Trang chủ, việc vẫn chạy.
3. Xong khi đang ở app thì tự mở RD-62.
4. Mở lại app thì đọc trạng thái job từ máy chủ, hỏi 2 giây một lần.
5. Quá thời gian, lỗi, không có phương án thì nói rõ, cho thử lại giữ nguyên Idempotency-Key.
6. Huỷ thì dừng và không lưu lịch trình.
Đầu ra mong muốn: màn chờ AI, repository giả và thật đổi bằng override provider, test unit và widget, journal ghi.
Cách kiểm: flutter test test/features/itinerary_options và flutter analyze sạch; ảnh chụp máy thật cạnh export các khung 61, 61b, 61c; thử rời app giữa chừng và mở lại.
```

---

## RD-62 So sánh 3 phương án

Mã travel-connect: FL-07, FL-08, FL-13, FL-20 · OnDetour: OFL-38 · File: [man-62.js](man-62.js) · 4 khung

### Giai đoạn

GĐ1 (FL-07 feature-list.md:47, FL-08 :48, FL-13 :53, FL-20 :60; F-GD1-16, 17, 30, 40 PRD-GD1.md:199, 200, 218, 238; page spec plan-compare.md, plan-detail.md, plan-report.md). Mọi khung 62 đến 62d thuộc GĐ1. Phần "phương án thay thế kèm các điểm vi phạm" (FL-08, Should) chưa có khung trong prototype (DANH-MUC.md:14 ghi còn thiếu); khung 62d "lên lịch lại" thuộc FL-20, Could.

### PO · User story

- Là du khách, tôi muốn so tối đa ba phương án cạnh nhau, để chọn phương án hợp ngân sách và sở thích.
- Là du khách, tôi muốn báo một phương án không phù hợp, để nhóm vận hành biết và AI tốt hơn.
- Là du khách, tôi muốn lên lịch lại khi không ưng phương án nào, để thử lần nữa.

### PO · Tiêu chí chấp nhận

1. Khi mở màn thì hệ thống hiện tối đa 3 phương án, phương án gần ngân sách nhất đứng đầu; hai phương án bằng tổng ước tính thì phương án ít khoản "chưa gồm" hơn đứng trước (khung 62).
2. Khi người dùng chạm một phương án thì hệ thống mở chi tiết theo ngày; chọn phương án thì hệ thống hỏi lại trước khi lưu (khung 62b) và chỉ lưu phương án được chọn.
3. Khi người dùng báo "phương án không phù hợp" (khung 62c) thì hệ thống lưu báo cáo kèm chuyến và phương án, không đổi lịch trình hay phương án, báo lại cùng phương án thì không tạo trùng (AC-F40.1 đến 40.3).
4. Khi người dùng chọn lên lịch lại (khung 62d) thì hệ thống tạo phương án mới và giữ các hoạt động đã cố định hoặc sửa tay.
5. Nếu không có phương án hợp lệ thì hệ thống trả phương án ít vi phạm giờ mở cửa nhất, rồi ít trùng giờ nhất, kèm danh sách điểm vi phạm (FL-08; khung chưa có, cần bổ sung design).
6. Nếu thiếu giá thì hệ thống ghi "chưa gồm" hoặc "ước tính chưa đủ", không hiện 0.

### PO · Ưu tiên

Must (GĐ1, FL-07 Must); Should cho phương án thay thế (FL-08); Could cho lên lịch lại (FL-20). Vì chọn phương án là điểm quyết định của người dùng, đúng nguyên tắc AI đề xuất, người dùng quyết định.

### Khung và thao tác

| Khung | Người dùng thấy | Thao tác | Đi tới |
|---|---|---|---|
| RD-62 | Ba phương án theo đúng thứ tự máy chủ trên một màn, chạm để mở; cái đang mở có ảnh, nơi, tổng chi phí; hai cái kia vẫn thấy tên và chi phí; nút Chọn, Lịch từng ngày, Lên lịch lại, giữ lịch đang dùng | Chạm phương án; xem lịch; Chọn; Báo; Lên lịch lại | Tại chỗ; RD-63e; RD-62b; RD-62c; RD-62d |
| RD-62b | Hộp thoại hỏi lại trước khi chọn: các phương án còn lại sẽ không được lưu | Chọn phương án này; Huỷ | RD-63, snackbar "Đã lưu lịch trình."; RD-62 |
| RD-62c | Sheet báo phương án không phù hợp, ô lý do | Gửi báo cáo | RD-62, snackbar cảm ơn, nút thành "Đã báo" |
| RD-62d | Sheet lên lịch lại với chip điều muốn đổi | Lên lịch lại | RD-61 |

### Frontend · Trạng thái

- Đang tải: skeleton ba thẻ.
- Rỗng: "Chuyến đi này không còn phương án chờ chọn." và "Về chuyến đi".
- Lỗi: ST-ERROR; chọn lỗi thì snackbar "Chưa lưu được lựa chọn. Chưa có phương án nào thành lịch trình."
- Mất mạng: ST-OFFLINE.

### Frontend · Component và token

- `PlanCard`, `PlanOverBudget`, `CostSummary`, `DecisionBar`, `ReportContent`, `ChipGroup`, `Dialog`, `BottomSheet`, `Snackbar`, `AiMark`.
- Token: thẻ mở `--elevation-card`; vượt ngân sách `--color-warning` kèm số tiền vượt; tổng `t-money`.
- Chuyển động: thẻ co giãn tại chỗ `--motion-slow`, không vẽ lại màn.

### Frontend · Nhãn dữ liệu thiếu và quyền

- Tổng có khoản thiếu: "ước tính chưa đủ" và "chưa gồm: …". Số người thiếu: "tạm tính 1 người". Mọi số tiền "Ước tính".
- Không xin quyền.
- Mỗi thẻ đọc một câu: "Phương án 1. Tổng chi phí ước tính … đồng. Trong ngân sách."

### Backend · Dữ liệu

- Tối đa 3 phương án (RD-62): `PlanOption` — `rank`, `kind`, `violations`, `days`, `unscheduledSuggestions`, `lodgingOptions`, `costEstimate` (`totalVnd`, `isOverBudget`, `overBudgetVnd`, `isIncomplete`, `excludesIntercityTransport`, `notIncluded`).
- Hỏi lại trước khi chọn (RD-62b): xác nhận trên máy.
- Báo không phù hợp (RD-62c): `reason` ≤ 1.000 ký tự.
- Lên lịch lại (RD-62d): job mới, phương án cũ bị bỏ.
- Ảnh từng nơi trên thẻ phương án.

### Backend · API

| Việc | Endpoint (METHOD path) | Contract (file § mục) | Ghi chú |
|---|---|---|---|
| Lấy phương án | GET /api/app/v1/planner/plan-jobs/{jobId}/options | itinerary-api.md §2.4 | `limit` 3, một trang |
| Chọn | POST /api/app/v1/itinerary/trips/{tripId}/itinerary/selection | itinerary-api.md §2.6 | `Idempotency-Key`; `201` mới, `200` đã chọn; `410` thì tải lại |
| Báo không phù hợp | POST /api/app/v1/planner/plan-jobs/{jobId}/options/{optionId}/report | itinerary-api.md §2.5 | `Idempotency-Key`; báo lại `200`; báo lần đầu khi đã bị bỏ `410` |
| Lên lịch lại | POST /api/app/v1/planner/trips/{tripId}/plan-jobs | itinerary-api.md §2.1 | `202`; key mới |

### Lệch cần xử lý

**Contract**

- Ảnh nơi: B-06, place-api chưa có. Đề xuất: CR place-api; chưa có thì hiện ô biểu tượng.
- DANH-MUC ghi RD-62 "còn thiếu phương án thay thế kèm các điểm vi phạm": contract đã có (`kind = alternative`, `violations`). Thiếu ở màn, không thiếu ở contract.
- Câu lý do ngắn của từng phương án (ADR-E03 D1.3) không có field trong `PlanOption`. Nếu màn cần ⇒ CR itinerary-api.

**Page spec**

`plan-compare`: spec là danh sách dọc `PlanCard` mở hết, mỗi thẻ có "Xem chi tiết" và "Chọn phương án này"; RD gom thành thẻ chạm để mở. Spec có phương án thay thế kèm `ViolationList`; DANH-MUC ghi RD-62 còn thiếu phần này. Spec có dòng "Ngân sách của bạn" và chân MSG-ESTIMATE; cần soát RD. "Lên lịch lại" là F-GD1-30 (Could).

### Prompt giao việc

```text
/task-write
Bối cảnh: App Android AI Travel Planner (Flutter). Màn RD-62 So sánh 3 phương án, 4 khung (62, 62b, 62c, 62d). FL-07, FL-08, FL-13, FL-20 (GĐ1; F-GD1-16, 17, 30, 40).
Mục tiêu: so tối đa ba phương án, chọn có hỏi lại, báo phương án không phù hợp, lên lịch lại.
Phạm vi khung: 62, 62b, 62c, 62d. Phương án thay thế kèm điểm vi phạm (FL-08): chưa có khung, dừng và yêu cầu commit design({page}) trước khi dựng.
Ràng buộc: rule 01 (no spec no code, test( đỏ trước feat(, không sửa expected value cho xanh, không thêm dependency, không đổi kiến trúc); rule 08 (page spec plan-compare.md, plan-detail.md, plan-report.md, đọc cả export gốc, token và component từ MASTER.md); đủ 4 trạng thái; nhãn "chưa xác định", "chưa gồm", "ước tính chưa đủ", "gợi ý chưa xếp giờ", không hiện 0 thay cho không biết; tiền VND số nguyên định dạng 1.250.000 đ; contract chỉ đọc, thiếu field thì ESCALATION.md; chỉ lưu phương án được chọn; báo phương án không đổi lịch trình (BRULE-ATP-01); AI đề xuất, người dùng quyết định.
AC:
1. Hiện tối đa 3 phương án, gần ngân sách nhất đứng đầu; bằng nhau thì ít chưa gồm hơn đứng trước.
2. Chạm một phương án thì mở chi tiết; chọn thì hỏi lại trước khi lưu, chỉ lưu phương án được chọn.
3. Báo không phù hợp thì lưu kèm chuyến và phương án, không đổi gì, báo lại cùng phương án không tạo trùng.
4. Lên lịch lại thì giữ hoạt động đã cố định hoặc sửa tay.
5. Thiếu giá thì ghi chưa gồm hoặc ước tính chưa đủ.
Đầu ra mong muốn: màn So sánh phương án, repository giả và thật đổi bằng override provider, test unit và widget, journal ghi.
Cách kiểm: flutter test test/features/itinerary_options và flutter analyze sạch; ảnh chụp máy thật cạnh export các khung 62, 62b, 62c, 62d.
```

---

## RD-63 Lịch từng ngày, tùy chỉnh

Mã travel-connect: FL-10, FL-11, FL-12, FL-14, FL-15, FL-16, FL-20 · OnDetour: OFL-08, OFL-09, OFL-10, OFL-12 · File: [man-63.js](man-63.js) · 13 khung

### Giai đoạn

GĐ1 (FL-10 feature-list.md:50, FL-11 :51, FL-12 :52, FL-14 :54, FL-15 :55, FL-16 :56, FL-20 :60; F-GD1-26, 28, 29, 30 PRD-GD1.md:214, 216, 217, 218; page spec itinerary.md, itinerary-edit.md). Mọi khung 63 đến 63n thuộc GĐ1. Suy luận, chưa có nguồn riêng: khung 63f và 63g (thêm, chuyển, xoá ngày, ngày còn trống), vì FL-15 nêu đổi ngày của chuyến giữ lịch cũ và cảnh báo, không nêu thêm xoá ngày từng cái; và mục "dự phòng" trong DANH-MUC.md:15 (xem RD-57).

### PO · User story

- Là du khách, tôi muốn xem lịch trình từng ngày và chỉnh tay (thêm, bớt, đổi giờ, đổi thứ tự), để lịch đúng ý mình.
- Là du khách, tôi muốn đổi quán ăn hoặc chỗ ở trong ba lựa chọn, để hợp khẩu vị và ngân sách.
- Là du khách, tôi muốn lên lịch lại phần chưa cố định mà phần đã cố định không đổi, để thử lại mà không mất công.

### PO · Tiêu chí chấp nhận

1. Khi người dùng mở lịch trình (khung 63) thì hệ thống hiện bốn tab, và khi cuộn xuống (khung 63h) thì bốn tab ở lại trên đầu; hoạt động có giờ nằm trong 08:00 đến 21:00 và mỗi ngày có ít nhất một hoạt động có giờ.
2. Khi người dùng sửa một nơi bị trùng giờ (khung 63b) thì hệ thống cảnh báo và vẫn cho lưu.
3. Khi người dùng đổi quán ăn (khung 63c) thì hệ thống hiện ba lựa chọn mỗi ngày; chỗ ở hiện ba lựa chọn mỗi điểm đến; thiếu giá ghi "chưa gồm".
4. Khi người dùng giữ lâu một nơi (khung 63i), đổi phương tiện (khung 63k), bấm nút cộng (khung 63l), thêm nơi (khung 63m), chọn giờ (khung 63n) thì hệ thống mở đúng thao tác tương ứng của FL-16; nơi thiếu thời lượng vào "gợi ý chưa xếp giờ".
5. Khi người dùng lên lịch lại (khung 63d, 63e) thì hệ thống tạo lại phần chưa cố định, giữ nơi đã cố định và hoạt động đã sửa tay, và cho xem, chỉnh trước khi chọn.
6. Nếu đổi thông tin chuyến làm lịch không khớp thì hệ thống giữ lịch cũ, báo không khớp và không tự sửa (AC-F27.4).

### PO · Ưu tiên

Must (GĐ1, FL-16 và FL-14 Must; FL-10, FL-12 Should; đánh dấu cố định và tạo lại FL-20 Could). Vì chỉnh tay là cách người dùng giữ quyền quyết định sau khi AI đề xuất.

### Khung và thao tác

| Khung | Người dùng thấy | Thao tác | Đi tới |
|---|---|---|---|
| RD-63 | Lịch trình đã lưu: ảnh bìa, tên chuyến, tab Lịch trình, Chi tiêu, Kỷ niệm, Ghi chú; hàng ngày; dòng thời gian thẻ nơi xen chặng; gợi ý chưa xếp giờ; nút cộng; menu | Chạm thẻ nơi; chạm chặng; nút cộng; menu; tab; giữ lâu thẻ | RD-57; RD-63k; RD-63l; Chi phí RD-64, Chia sẻ RD-14, Thành viên RD-13, Quản lý RD-11d; RD-22, RD-11i, RD-11g; RD-63i |
| RD-63b | Phương án đang xem: sheet sửa nhanh một nơi, đổi giờ thành trùng giờ, cảnh báo không chặn | Lưu | RD-63e |
| RD-63c | Sheet đổi quán ăn: ba lựa chọn, tên, cách bao xa, giá | Chọn một quán | RD-63 |
| RD-63d | Sheet lên lịch lại, giữ nơi đã cố định | Lên lịch lại | RD-61 |
| RD-63e | Xem và chỉnh phương án trước khi chọn, nút "Chọn phương án này" | Chọn | RD-62b |
| RD-63f | Menu một ngày: thêm ngày trước, sau, chuyển ngày, sắp xếp, xoá ngày | Chọn | Sheet chọn ngày; sheet sắp xếp; hộp thoại xoá ngày |
| RD-63g | Ngày còn trống, nút thêm nơi | Thêm | RD-63l |
| RD-63h | Cuộn xuống, bốn tab dính trên đầu, thanh trên nền sáng có tên chuyến | Chạm tab đang chọn | Về đầu trang |
| RD-63i | Menu khi giữ lâu một nơi: chuyển ngày, cố định, xoá | Chọn | Tại chỗ, snackbar có Hoàn tác |
| RD-63k | Menu đổi phương tiện của chặng | Chọn phương tiện | RD-63; xem chặng RD-58 |
| RD-63l | Menu nút cộng: Địa điểm tham quan, Tìm tour, Khách sạn, Nhà hàng, Di chuyển, Chi tiêu, Quét hoá đơn | Chọn một mục | RD-18, RD-18d, RD-18c, RD-18b, RD-58b, RD-22f, RD-54 |
| RD-63m | Sheet thêm một nơi: ngày, giờ, ghi chú | Chọn giờ; Lưu | RD-63n; RD-63 |
| RD-63n | Sheet chọn giờ hai cột cuộn, mỗi nấc 48px | Xong | RD-63m |

### Frontend · Trạng thái

- Đang tải: skeleton ảnh bìa, hàng ngày, dòng thời gian; mỗi thao tác sửa hiện "Đang lưu…" rồi "Đã lưu".
- Rỗng: ngày không còn nơi nào: "Ngày này chưa có hoạt động." và nút thêm (RD-63g).
- Lỗi: tải lỗi "Không mở được lịch trình." và "Thử lại"; lưu lỗi MSG-SAVE-FAIL, hoàn lại thay đổi trên màn.
- Mất mạng: ST-OFFLINE; thao tác không áp. Xung đột hai người hoặc hai máy theo RD-13m.

### Frontend · Component và token

- `DayTabs`, `ActivityRow` (thường, cố định, cảnh báo), `LegRow`, `UnscheduledList`, `OptionList` cho đổi quán, `Tabs`, `Banner`, `CostSummary`, `BottomSheet`, `Dialog`, `Snackbar`, `StateView`, `Mascot`.
- Token: cột giờ `t-label`; cảnh báo `--color-warning-container`; cố định icon ghim; nút cộng `--elevation-sheet`.
- Chuyển động: giữ rồi kéo, thẻ khác dời `--motion-base`; sheet trượt `--motion-slow`; thanh trên đổi nền khi cuộn qua ảnh bìa.

### Frontend · Nhãn dữ liệu thiếu và quyền

- Nơi thiếu thời lượng nằm ở "gợi ý chưa xếp giờ". Chặng thiếu dữ liệu: "chưa xác định". Thiếu giờ mở cửa: "Chưa có giờ mở cửa — hãy kiểm tra trước khi đi".
- Không xin quyền.
- Kéo thả cần nút Lên, Xuống thay thế (MASTER §9); giữ lâu phải có lối bằng nút ba chấm.

### Backend · Dữ liệu

- Lịch trình (RD-63, RD-63h): `Itinerary` — `version`, `days[]` (`dayIndex`, `destinationId`, `isIntercityTravelDay`, `activities`, `legs`, `diningOptions`), `unscheduledSuggestions`, `lodgingOptions`, `costEstimate`, `mismatch`.
- Sửa một nơi, trùng giờ (RD-63b, RD-63n): `warnings`.
- Đổi quán ăn (RD-63c): 3 `DiningOption` của ngày.
- Lên lịch lại giữ nơi cố định (RD-63d): job `regenerate`.
- Xem và chỉnh trước khi chọn (RD-63e): phương án chưa chọn.
- Giữ lâu một nơi (RD-63i): cố định, xoá, đổi ngày.
- Đổi phương tiện (RD-63k).
- Thêm một nơi (RD-63l, RD-63m).
- Tuỳ chọn một ngày (RD-63f), ngày còn trống (RD-63g).
- Gợi ý chưa xếp giờ, dự phòng, 3 lựa chọn ăn và ở.

### Backend · API

| Việc | Endpoint (METHOD path) | Contract (file § mục) | Ghi chú |
|---|---|---|---|
| Đọc lịch trình | GET /api/app/v1/itinerary/trips/{tripId}/itinerary | itinerary-api.md §2.7 | `404 ITINERARY_NOT_FOUND` khi chưa chọn |
| Thêm, xoá, đổi giờ, đổi ngày, đưa gợi ý vào lịch | PUT /api/app/v1/itinerary/trips/{tripId}/itinerary/activities | itinerary-api.md §2.8 | Gửi mọi ngày + `version`; thứ tự trong ngày theo `startTime` (CQ-IT-03) |
| Cố định | PATCH /api/app/v1/itinerary/trips/{tripId}/itinerary/activities/{activityId} | itinerary-api.md §2.9 | |
| Lên lịch lại phần chưa cố định | POST /api/app/v1/planner/trips/{tripId}/plan-jobs | itinerary-api.md §2.1 | `kind = regenerate` do Backend tự đặt |
| Xem phương án trước khi chọn | GET /api/app/v1/planner/plan-jobs/{jobId}/options | itinerary-api.md §2.4 | Chỉ xem |
| Tìm nơi để thêm | GET /api/app/v1/place/destinations/{destinationId}/places | place-api.md §2.1 | |
| Đổi phương tiện chặng | chưa có contract | — | |
| Chỉnh phương án trước khi chọn | chưa có contract | — | |

### Lệch cần xử lý

**Contract**

- Đổi quán ăn, chọn chỗ ở khác trong 3 lựa chọn: không có endpoint đổi lựa chọn dùng tính chi phí (`isUsedForCost` luôn ở `rank = 1`). Thêm quán thành hoạt động qua PUT thì được, nhưng chi phí vẫn tính theo lựa chọn 1. Đề xuất: CR itinerary-api, ESCALATION vì đổi công thức AC-F22.4, F23.4.
- Chỉnh trước khi chọn (RD-63e): PUT chỉ áp cho lịch đã lưu. Đề xuất: App chọn trước rồi sửa, hoặc CR; chủ dự án quyết.
- Đổi phương tiện chặng (RD-63k): như RD-58, CR itinerary-api.
- Dự phòng: `Activity` không có. CR itinerary-api, để giai đoạn sau.
- Đổi thứ tự độc lập với giờ: CQ-IT-03 còn mở.
- Ảnh nơi: B-06.

**Page spec**

- `itinerary`: spec có tab Lịch trình và Bản đồ; RD có Lịch trình, Chi tiêu, Kỷ niệm, Ghi chú, bản đồ là RD-56. Spec có `CostSummary` gọn ở đầu và banner theo thứ tự ưu tiên; RD đưa chi phí vào menu.
- `itinerary-edit`: spec có chế độ sửa riêng (nút Sửa, Xong, tay kéo, nút Lên, Xuống, xoá); RD sửa thẳng trên lịch, chưa thấy nút Lên, Xuống.
- `plan-detail`: spec có `OptionList` ăn uống và lưu trú 1–3 lựa chọn với "tính theo lựa chọn 1"; RD-63c có ba lựa chọn nhưng cần soát nhãn này.

### Prompt giao việc

```text
/task-write
Bối cảnh: App Android AI Travel Planner (Flutter). Màn RD-63 Lịch từng ngày, tùy chỉnh, 13 khung (63, 63b đến 63n, 63f, 63g). FL-10, FL-11, FL-12, FL-14, FL-15, FL-16, FL-20 (GĐ1). Khung 63f, 63g (thêm, chuyển, xoá ngày) và mục dự phòng: hỏi chủ dự án trước khi làm vì chưa có nguồn riêng.
Mục tiêu: xem lịch theo ngày; thêm, bớt, đổi giờ, đổi thứ tự, giữ cố định; đổi quán ăn, chỗ ở; đổi phương tiện; lên lịch lại phần chưa cố định.
Phạm vi khung: 63, 63b, 63c, 63d, 63e, 63h, 63i, 63k, 63l, 63m, 63n.
Ràng buộc: rule 01 (no spec no code, test( đỏ trước feat(, không sửa expected value cho xanh, không thêm dependency, không đổi kiến trúc); rule 08 (page spec itinerary.md và itinerary-edit.md, đọc cả export gốc, token và component từ MASTER.md); đủ 4 trạng thái; nhãn "chưa xác định", "chưa gồm", "ước tính chưa đủ", "gợi ý chưa xếp giờ", không hiện 0 thay cho không biết; không xếp ngoài giờ mở cửa đã biết, hoạt động có giờ trong 08:00 đến 21:00; chồng giờ cảnh báo, không chặn; contract chỉ đọc, thiếu field thì ESCALATION.md; AI đề xuất, người dùng quyết định, không tự đổi lịch trình; cỡ chữ hệ thống 130% không vỡ bố cục.
AC:
1. Mở lịch thì bốn tab ở lại trên đầu khi cuộn; hoạt động có giờ trong 08:00 đến 21:00, mỗi ngày có ít nhất một hoạt động có giờ.
2. Sửa nơi trùng giờ thì cảnh báo, vẫn cho lưu.
3. Đổi quán ăn hiện ba lựa chọn mỗi ngày, chỗ ở ba lựa chọn mỗi điểm đến; thiếu giá ghi chưa gồm.
4. Giữ lâu, đổi phương tiện, nút cộng, thêm nơi, chọn giờ mở đúng thao tác; thiếu thời lượng vào gợi ý chưa xếp giờ.
5. Lên lịch lại giữ nơi đã cố định và phần đã sửa tay; cho xem trước khi chọn.
6. Thông tin chuyến đổi làm lịch không khớp thì giữ lịch cũ và báo.
Đầu ra mong muốn: màn Lịch từng ngày, repository giả và thật đổi bằng override provider, test unit và widget, journal ghi.
Cách kiểm: flutter test test/features/itinerary và flutter analyze sạch; ảnh chụp máy thật cạnh export các khung 63, 63b, 63c, 63d, 63h, 63k, 63n.
```

---

## RD-64 Chi phí ước tính

Mã travel-connect: FL-13 · OnDetour: — · File: [man-64.js](man-64.js) · 6 khung

### Giai đoạn

GĐ1 (FL-13 feature-list.md:53, Must; F-GD1-24 PRD-GD1.md:207; page spec cost-breakdown.md). Mọi khung 64 đến 64f thuộc GĐ1. Nút "nhờ AI tiết kiệm hơn" trong DANH-MUC.md:16 mở RD-65, thuộc GĐ2 (FL-19 feature-list.md:59).

### PO · User story

- Là du khách, tôi muốn thấy tổng chi phí ước tính theo số người và so với ngân sách, để biết chuyến có vừa túi không.
- Là du khách, tôi muốn mở từng nhóm trong sáu nhóm chi phí, để biết tiền đi vào đâu.
- Là du khách, tôi muốn biết khoản nào chưa tính được, để không tưởng chi phí thấp hơn thực tế.

### PO · Tiêu chí chấp nhận

1. Khi chưa đặt ngân sách (khung 64) thì hệ thống hiện tổng ước tính và lời mời đặt ngân sách (khung 64e); đặt ngân sách phải lớn hơn 0.
2. Khi chi phí trong ngân sách (khung 64b) thì hệ thống hiện phần còn lại và cho mở từng nhóm trong sáu nhóm; vượt ngân sách (khung 64c) thì hiện số tiền vượt, ngân sách là giới hạn mềm nên không chặn.
3. Khi tính chi phí thì hệ thống cộng dự phòng 10% làm tròn lên bội 1.000 VND và hiện riêng khoản dự phòng.
4. Nếu thiếu số người (khung 64d, 64f) thì hệ thống tạm tính 1 người và nhắc nhập số người; khi người dùng nhập thì tính lại.
5. Nếu khoản nào thiếu giá (khung 64d) thì hệ thống ghi "chưa gồm" hoặc "ước tính chưa đủ" và không hiện 0 thay cho không biết.
6. Khi người dùng đổi ngân sách hoặc số người thì hệ thống tính lại chi phí và số tiền vượt.

### PO · Ưu tiên

Must (GĐ1, FL-13 Must). Vì chi phí ước tính là một trong hai thứ (cùng ngân sách) để so ba phương án.

### Khung và thao tác

| Khung | Người dùng thấy | Thao tác | Đi tới |
|---|---|---|---|
| RD-64 | Chi phí ước tính khi chưa đặt ngân sách: tổng theo số người, sáu nhóm, dự phòng, phần chưa gồm, nút "Nhờ AI tiết kiệm hơn" | Đặt ngân sách; chạm một nhóm; nhờ AI | RD-64e; RD-64b; RD-65 hoặc RD-62d |
| RD-64b | Trong ngân sách, một nhóm đang mở ra chi tiết | Đóng nhóm | RD-64 |
| RD-64c | Vượt ngân sách: "Vượt ngân sách …" | Nhờ AI tiết kiệm hơn | RD-65 |
| RD-64d | Thiếu số người và giá vé: "tạm tính 1 người", "chưa gồm: vé tham quan", "ước tính chưa đủ" | Nhập số người | RD-64f |
| RD-64e | Sheet đặt ngân sách | Lưu | RD-64b hoặc RD-64c |
| RD-64f | Sheet nhập số người | Lưu | RD-64 |

### Frontend · Trạng thái

- Đang tải: skeleton khối tổng và sáu dòng.
- Rỗng: không khoản nào có giá: tổng "chưa xác định", "ước tính chưa đủ", "chưa gồm" mọi nhóm.
- Lỗi: ST-ERROR và "Thử lại".
- Mất mạng: ST-OFFLINE.

### Frontend · Component và token

- `CostSummary`, `CostBreakdownTable` dạng nhóm mở được (`.cost`, `.budget`), `MoneyField`, `NumberStepper`, `BottomSheet`, `Button`, `AiMark`.
- Token: tổng `t-money`; "Ước tính" `--color-info`; vượt `--color-warning` kèm icon.
- Chuyển động: nhóm mở tại chỗ `--motion-base`.

### Frontend · Nhãn dữ liệu thiếu và quyền

- "chưa gồm: {khoản}", "ước tính chưa đủ", "tạm tính 1 người", "tính theo lựa chọn 1" cho lưu trú và ăn uống. Không hiện `0 đ`. Chân màn MSG-ESTIMATE.
- Không xin quyền.

### Backend · Dữ liệu

- Chi phí ước tính (RD-64, RD-64b, RD-64c): `CostEstimate` — `totalVnd`, `budgetVnd`, `isOverBudget`, `overBudgetVnd`, `isIncomplete`, `excludesIntercityTransport`, `notIncluded`, `travelerCountUsed`, `isTravelerCountAssumed`, `categories[]` (sáu nhóm, `status`, `sources`).
- Chi tiết từng nhóm: suy từ `place.price` của hoạt động, lựa chọn lưu trú, ăn uống, `Leg.cost`.
- Thiếu số người và giá vé (RD-64d): `isTravelerCountAssumed`, `status = partial`.
- Đặt ngân sách (RD-64e), nhập số người (RD-64f).
- Nhờ AI tiết kiệm hơn.

### Backend · API

| Việc | Endpoint (METHOD path) | Contract (file § mục) | Ghi chú |
|---|---|---|---|
| Đọc chi phí | GET /api/app/v1/itinerary/trips/{tripId}/itinerary | itinerary-api.md §2.7, §3.8 | Tính lại theo ngân sách, số người hiện tại |
| Đặt ngân sách, số người | PATCH /api/app/v1/trip/trips/{tripId} | trip-api.md §2.5 | `version`; hoạt động giữ nguyên, chi phí tính lại lần đọc sau |
| Nhờ AI tiết kiệm hơn | chưa có contract | — | Xem RD-65 |

### Lệch cần xử lý

**Contract**

- `categories[]` chỉ có tổng mỗi nhóm, không có dòng chi tiết. App ghép từ hoạt động và chặng; con số ghép có thể lệch công thức Backend (số phòng, số đêm, 3 bữa). Đề xuất: CR itinerary-api thêm dòng chi tiết, hoặc App chỉ hiện tổng nhóm.
- "Nhờ AI tiết kiệm hơn": chưa có. Xem RD-65.

**Page spec**

`cost-breakdown`: spec "Nhập số người" dẫn sang `trip-form`; RD-64f là sheet tại chỗ. Spec không có nút "Nhờ AI tiết kiệm hơn" và đặt ngân sách tại màn. Spec chỉ hiện nhóm có dữ liệu hoặc nhóm "chưa gồm", gửi xe chỉ khi dùng xe riêng; cần soát RD với AC-F24.9.

### Prompt giao việc

```text
/task-write
Bối cảnh: App Android AI Travel Planner (Flutter). Màn RD-64 Chi phí ước tính, 6 khung (64, 64b đến 64f). FL-13 (GĐ1, Must; F-GD1-24). Nút nhờ AI tiết kiệm hơn chỉ chuyển RD-65 (GĐ2), ẩn ở GĐ1.
Mục tiêu: hiện tổng chi phí theo số người, so ngân sách, sáu nhóm mở được, dự phòng, phần chưa gồm; đặt ngân sách; nhập số người.
Phạm vi khung: 64, 64b, 64c, 64d, 64e, 64f.
Ràng buộc: rule 01 (no spec no code, test( đỏ trước feat(, không sửa expected value cho xanh, không thêm dependency, không đổi kiến trúc); rule 08 (page spec cost-breakdown.md, đọc cả export gốc, token và component từ MASTER.md); đủ 4 trạng thái; nhãn "chưa xác định", "chưa gồm", "ước tính chưa đủ", không hiện 0 thay cho không biết; tiền VND số nguyên định dạng 1.250.000 đ, không làm tròn lại ở tầng hiển thị; dự phòng 10% làm tròn lên bội 1.000 do Backend tính, app chỉ hiện; contract chỉ đọc, thiếu field thì ESCALATION.md; ngân sách là giới hạn mềm.
AC:
1. Chưa đặt ngân sách thì hiện tổng ước tính và lời mời đặt; ngân sách phải lớn hơn 0.
2. Trong ngân sách thì hiện phần còn lại, mở được sáu nhóm; vượt thì hiện số tiền vượt, không chặn.
3. Dự phòng 10% làm tròn lên bội 1.000 VND hiện riêng.
4. Thiếu số người thì tạm tính 1 người và nhắc; nhập thì tính lại.
5. Thiếu giá thì ghi chưa gồm hoặc ước tính chưa đủ, không hiện 0.
6. Đổi ngân sách hoặc số người thì tính lại.
Đầu ra mong muốn: màn Chi phí ước tính, repository giả và thật đổi bằng override provider, test unit và widget, journal ghi.
Cách kiểm: flutter test test/features/itinerary_options và flutter analyze sạch; ảnh chụp máy thật cạnh export các khung 64, 64b, 64c, 64d, 64e, 64f.
```

---

## RD-65 Tối ưu lịch trình

Mã travel-connect: FL-19, FL-37 · OnDetour: — · File: [man-65.js](man-65.js) · 8 khung

### Giai đoạn

GĐ2 (FL-19 feature-list.md:59, Should, "gần hơn", "rẻ hơn"; FL-37 feature-list.md:77, Should, sắp lại mọi điểm dừng; DANH-MUC.md:17). Mọi khung 65 đến 65h thuộc GĐ2. FL-19 phụ thuộc FL-13 và FL-21; FL-37 phụ thuộc FL-18 và dịch vụ tuyến đường. Chưa có page spec cho màn.

### PO · User story

- Là du khách có lịch trình, tôi muốn nhờ AI làm lịch gần hơn hoặc rẻ hơn, để tiết kiệm thời gian hoặc tiền.
- Là du khách, tôi muốn thấy so sánh trước và sau và bỏ từng thay đổi, để chỉ nhận phần tôi đồng ý.
- Là du khách, tôi muốn hoàn tác sau khi áp dụng, để không sợ thử.

### PO · Tiêu chí chấp nhận

1. Khi người dùng mở màn thì hệ thống cho chọn mục tiêu: gần hơn, rẻ hơn, sắp lại điểm dừng (khung 65).
2. Khi AI đang tính (khung 65b) thì hệ thống hiện tiến trình và cho huỷ, lịch hiện tại không đổi.
3. Khi có kết quả (khung 65c, 65d, 65f) thì hệ thống hiện so sánh trước và sau cho mục tiêu đã chọn; mục tiêu "rẻ hơn" giữ nguyên ngày đi và sở thích chính; thiếu dữ liệu so sánh thì ghi "ước tính chưa đủ".
4. Khi người dùng bỏ một thay đổi (khung 65e) thì hệ thống loại thay đổi đó khỏi bản áp dụng và tính lại phần so sánh.
5. Khi người dùng áp dụng (khung 65h) thì hệ thống chỉ đổi lịch sau khi người dùng bấm áp dụng, giữ nơi đã cố định và ngày đã qua, và cho hoàn tác.
6. Nếu không tìm được cách tốt hơn (khung 65g) hoặc thiếu dữ liệu thì hệ thống nói rõ và giữ nguyên lịch.

### PO · Ưu tiên

Should (GĐ2, FL-19 và FL-37 Should). Vì tối ưu chỉ có ích khi đã có lịch trình và chi phí GĐ1 đúng.

### Khung và thao tác

| Khung | Người dùng thấy | Thao tác | Đi tới |
|---|---|---|---|
| RD-65 | Sheet chọn mục tiêu: Gần hơn, Rẻ hơn, Sắp lại điểm dừng | Chọn một mục tiêu | RD-65b |
| RD-65b | Đang tính | Chờ | RD-65c, RD-65d, RD-65f hoặc RD-65g |
| RD-65c | Gần hơn: so trước và sau phút đi, danh sách thay đổi theo ngày | Bỏ một thay đổi; Áp dụng | RD-65e; RD-65h |
| RD-65d | Rẻ hơn: so tiền trước và sau | Áp dụng | RD-65h |
| RD-65e | Một thay đổi đã bỏ chọn, tổng tính lại | Áp dụng | RD-65h |
| RD-65f | Sắp lại điểm dừng trong ngày | Áp dụng | RD-65h |
| RD-65g | Không tìm được cách tốt hơn, nơi đã cố định và ngày đã qua giữ nguyên | Đổi mục tiêu | RD-65 |
| RD-65h | Đã áp dụng, snackbar có Hoàn tác | Hoàn tác | RD-63 |

### Frontend · Trạng thái

- Đang tải: RD-65b, có `Mascot` và câu ngắn.
- Rỗng: RD-65g.
- Lỗi: "Chưa tính được" và "Thử lại", lịch giữ nguyên.
- Mất mạng: MSG-NET, không tính.

### Frontend · Component và token

- `OptimizeOptions`, `ProposalCard` so trước sau, `Checkbox` từng thay đổi, `DecisionBar`, `BottomSheet`, `Snackbar`, `StateView`, `Mascot`.
- Token: giảm `--color-success` kèm dấu trừ; thay đổi bị bỏ `--color-text-muted`.

### Frontend · Nhãn dữ liệu thiếu và quyền

- Ngày thiếu một chặng thì phút và tiền của ngày đó là "ước tính chưa đủ"; quãng đường không có vị trí là "chưa xác định".
- Không xin quyền. Lịch chỉ đổi khi bấm Áp dụng (MASTER P1).

### Backend · Dữ liệu

- Mục tiêu (RD-65): gần hơn, rẻ hơn, sắp lại điểm dừng (RD-65f).
- Đang tính (RD-65b): job.
- Kết quả (RD-65c, RD-65d): so trước và sau theo từng thay đổi (thời gian đi, tiền).
- Bỏ một thay đổi (RD-65e), áp dụng (RD-65h), hoàn tác.
- Không tìm được cách tốt hơn hoặc thiếu dữ liệu (RD-65g).
- Giữ nơi cố định, ngày đã qua.

### Backend · API

| Việc | Endpoint (METHOD path) | Contract (file § mục) | Ghi chú |
|---|---|---|---|
| Tính tối ưu | chưa có contract | — | Job async `202` + id, như plan-jobs; `Idempotency-Key` |
| Áp dụng thay đổi đã chọn | PUT /api/app/v1/itinerary/trips/{tripId}/itinerary/activities | itinerary-api.md §2.8 | Kèm `version` |
| Hoàn tác | PUT /api/app/v1/itinerary/trips/{tripId}/itinerary/activities | itinerary-api.md §2.8 | App giữ bản trước để gửi lại; `version` mới |
| Sắp lại thứ tự điểm đến | GET /api/app/v1/routing/destination-order | route-api.md §2.2 | Chỉ cấp điểm đến, không cấp điểm dừng trong ngày |

### Lệch cần xử lý

**Contract**

- Tối ưu lịch trình (FL-19, FL-37): chưa có. Đề xuất: CR itinerary-api (optimize job) + ADR thuật toán (tất định hay AI). ADR-E05 ghi FL-37 cần định tuyến nhiều hơn.
- Hoàn tác bằng PUT bản cũ đặt `isManuallyEdited = true` cho mọi hoạt động bị đổi, ảnh hưởng lần tạo lại sau. Đề xuất: ESCALATION.
- Ngoài GĐ1.

**Page spec**

Chưa có page spec.

### Prompt giao việc

```text
/task-write
Bối cảnh: App Android AI Travel Planner (Flutter). Màn RD-65 Tối ưu lịch trình, 8 khung (65, 65b đến 65h). FL-19, FL-37 (GĐ2, bắt đầu chỉ sau cổng M1).
Mục tiêu: chọn mục tiêu gần hơn, rẻ hơn hoặc sắp lại điểm dừng; xem so sánh trước và sau; bỏ từng thay đổi; áp dụng và hoàn tác.
Phạm vi khung: 65 đến 65h.
Ràng buộc: rule 01 (no spec no code, test( đỏ trước feat(, không sửa expected value cho xanh, không thêm dependency, không đổi kiến trúc); rule 08 (chưa có page spec cho màn, cần commit design({page}) hoặc chủ dự án chốt tại chỗ có ghi vết; đọc cả export gốc; token từ MASTER.md); đủ 4 trạng thái; nhãn "chưa xác định", "chưa gồm", "ước tính chưa đủ"; không hiện 0 thay cho không biết; app không gọi thẳng dịch vụ AI; thao tác chạy lâu dùng 202 và jobId, hỏi 2 giây một lần; contract chỉ đọc, thiếu field thì ESCALATION.md; AI đề xuất, người dùng quyết định, lịch chỉ đổi khi người dùng bấm áp dụng; giữ nơi đã cố định và ngày đã qua; rẻ hơn giữ nguyên ngày đi và sở thích chính (BRULE-ATP-16).
AC:
1. Chọn mục tiêu gần hơn, rẻ hơn, sắp lại điểm dừng.
2. Đang tính hiện tiến trình, cho huỷ, lịch không đổi.
3. Kết quả hiện so sánh trước và sau; thiếu dữ liệu ghi ước tính chưa đủ.
4. Bỏ một thay đổi thì loại khỏi bản áp dụng và tính lại so sánh.
5. Chỉ đổi lịch khi bấm áp dụng; giữ nơi cố định và ngày đã qua; hoàn tác được.
6. Không tìm được cách tốt hơn hoặc thiếu dữ liệu thì nói rõ, giữ nguyên lịch.
Đầu ra mong muốn: màn Tối ưu lịch trình, repository giả và thật đổi bằng override provider, test unit và widget, journal ghi.
Cách kiểm: flutter test test/features/itinerary và flutter analyze sạch; ảnh chụp máy thật cạnh export các khung 65, 65b, 65c, 65e, 65g, 65h.
```

---

## RD-66 Hôm nay trên đường đi

Mã travel-connect: FL-23, FL-24, FL-29 · OnDetour: — · File: [man-66.js](man-66.js) · 7 khung

### Giai đoạn

GĐ3 (FL-23 feature-list.md:63, FL-24 feature-list.md:64, cả hai Should; DANH-MUC.md:30). Mọi khung 66 đến 66g thuộc GĐ3. DANH-MUC.md:30 còn gắn FL-29 (nhắc lịch, GĐ2) làm phụ thuộc. Q-07 (chu kỳ lấy vị trí nền) chưa chốt (feature-list.md:110). OnDetour không có màn này (spikes/design/man-66.js dòng 1).

### PO · User story

- Là du khách đang đi, tôi muốn thấy nơi kế tiếp và giờ nên đi, để không trễ.
- Là du khách, tôi muốn được báo khi sắp trễ từ 15 phút kèm cách điều chỉnh, để chọn cách hợp lý.
- Là du khách, tôi muốn được gợi ý đổi giờ hoặc đổi nơi khi mưa từ 60%, để không đi nơi ngoài trời lúc mưa.

### PO · Tiêu chí chấp nhận

1. Khi chuyến đang diễn ra thì hệ thống hiện nơi kế tiếp, giờ nên đi, thời tiết theo giờ và nơi gần xếp theo số phút đi bằng phương tiện đang chọn (khung 66).
2. Khi người dùng chưa cho phép vị trí (khung 66b, 66c) thì hệ thống xin quyền lúc người dùng bấm, kèm giải thích; nếu từ chối thì vẫn xem được lịch, thời tiết, và nơi gần ghi "chưa xác định".
3. Khi dự kiến trễ từ 15 phút (khung 66d, 66e) thì hệ thống báo và đưa cách điều chỉnh: lùi giờ nơi này (nơi sau chỉ lùi khi bị đè giờ) hoặc bỏ qua để đi thẳng tới nơi sau; lịch chỉ đổi khi người dùng chọn.
4. Khi xác suất mưa từ 60% ở nơi ngoài trời (khung 66f) thì hệ thống gợi ý đổi giờ với một nơi trong nhà cùng ngày hoặc thay bằng nơi trong nhà khác; nếu không có dự báo thì không gợi ý.
5. Khi người dùng chọn một cách điều chỉnh thì hệ thống đổi lịch, báo ngay trên lịch trình và cho hoàn tác.
6. Khi hôm nay đã đi xong (khung 66g) thì hệ thống hiện tóm tắt và không hiện cảnh báo nữa.

### PO · Ưu tiên

Should (GĐ3, FL-23 và FL-24 Should). Vì cần quyền vị trí và dịch vụ thời tiết, và chỉ có ích khi người dùng đang đi.

### Khung và thao tác

| Khung | Người dùng thấy | Thao tác | Đi tới |
|---|---|---|---|
| RD-66 | Hôm nay: nơi kế tiếp, giờ nên đi, thời gian đi, thời tiết theo giờ, nơi gần xếp theo phút đi | Đã tới nơi; đổi phương tiện; chạm nơi gần; xem cả lịch | Tại chỗ; sheet phương tiện; RD-06; RD-63 |
| RD-66b | Chưa cho phép vị trí: thời gian đi lấy theo chặng trong lịch, nút bật vị trí | Bật vị trí | RD-66c |
| RD-66c | Sheet lý do dùng vị trí, rồi hộp của máy | Cho phép; Không | RD-66; RD-66b |
| RD-66d | Sắp trễ từ 15 phút, cảnh báo | Điều chỉnh | RD-66e |
| RD-66e | Sheet điều chỉnh khi trễ: lùi giờ nơi này, bỏ qua để đi thẳng nơi sau | Chọn một cách | RD-66, snackbar có Hoàn tác |
| RD-66f | Sheet cách đổi khi mưa từ 60%: đổi giờ với nơi trong nhà, thay nơi trong nhà khác | Chọn một cách | RD-66, snackbar có Hoàn tác |
| RD-66g | Hôm nay đi xong | Xem ngày mai | RD-63 |

### Frontend · Trạng thái

- Đang tải: skeleton thẻ nơi kế tiếp và dải thời tiết.
- Rỗng: RD-66g; ngày không có nơi nào thì "Hôm nay chưa có hoạt động".
- Lỗi: thời tiết lỗi thì "Vẫn chưa có dự báo. Thử lại sau nhé" và phần còn lại vẫn hiện.
- Mất mạng: MSG-NET; nơi kế tiếp lấy theo lịch đã tải, không có thời tiết.

### Frontend · Component và token

- `WeatherDay`, `ActivityRow` lớn, `LegRow`, `PlaceRow`, `Banner` warning, `ChipGroup` phương tiện, `Switch`, `BottomSheet`, `Dialog`, `Snackbar`, `StateView`, `Mascot`.
- Token: cảnh báo trễ và mưa `--color-warning-container`; nhiệt độ `t-title-md`.

### Frontend · Nhãn dữ liệu thiếu và quyền

- Không có dự báo thì ghi "chưa xác định", không đoán. Số phút đi chưa đo thì lấy theo chặng và ghi "ước tính".
- Vị trí chỉ xin khi bấm bật (RD-66c), từ chối thì màn vẫn dùng. Không ghi log vị trí.
- Lịch chỉ đổi khi người dùng chọn, có Hoàn tác.

### Backend · Dữ liệu

- Nơi kế tiếp và giờ nên đi (RD-66): `Activity` hôm nay, `Leg.duration`.
- Đã tới nơi, cảnh báo trễ từ 15 phút (RD-66d), cách điều chỉnh (RD-66e).
- Thời tiết theo giờ, mưa từ 60% (RD-66f): dự báo theo toạ độ.
- Nơi gần, xếp theo thời gian đi: toạ độ người dùng.
- Chưa cho phép vị trí, xin quyền (RD-66b, RD-66c).
- Hôm nay đi xong (RD-66g).

### Backend · API

| Việc | Endpoint (METHOD path) | Contract (file § mục) | Ghi chú |
|---|---|---|---|
| Lịch hôm nay | GET /api/app/v1/itinerary/trips/{tripId}/itinerary | itinerary-api.md §2.7 | Lọc ngày hiện tại theo `timezone` |
| Áp điều chỉnh khi trễ, khi mưa | PUT /api/app/v1/itinerary/trips/{tripId}/itinerary/activities | itinerary-api.md §2.8 | Chỉ khi người dùng chọn; hoàn tác bằng PUT bản trước |
| Thời tiết | chưa có contract | — | Backend gọi dịch vụ thời tiết; không gửi toạ độ người dùng, dùng toạ độ nơi |
| Nơi gần, thời gian đi từ vị trí hiện tại | chưa có contract | — | Cần gửi vị trí lên Backend để tính tuyến |
| Gợi ý điều chỉnh | chưa có contract | — | |

### Lệch cần xử lý

**Contract**

- Vị trí: trái ADR-E05 Decision 1. Tính thời gian đi từ vị trí hiện tại cần gửi toạ độ lên Backend (vị trí là dữ liệu cấm log, phải khai Data safety). Đề xuất: sửa ADR-E05 + ESCALATION quyền riêng tư.
- Thời tiết: chưa có nguồn, chưa có contract. Đề xuất: ADR nguồn thời tiết + weather-api; FL-23, FL-24 ngoài GĐ1.
- Gợi ý khi trễ, khi mưa: chưa có. Đề xuất: CR itinerary-api, để giai đoạn sau.

**Page spec**

Chưa có page spec. MASTER P8 xếp GPS, thời tiết, nhắc lịch ngoài GĐ1.

### Prompt giao việc

```text
/task-write
Bối cảnh: App Android AI Travel Planner (Flutter). Màn RD-66 Hôm nay trên đường đi, 7 khung (66, 66b đến 66g). FL-23, FL-24 (GĐ3, bắt đầu chỉ sau cổng M2); phụ thuộc FL-29 (GĐ2).
Mục tiêu: nơi kế tiếp và giờ nên đi, cảnh báo trễ từ 15 phút kèm cách điều chỉnh, thời tiết theo giờ, đổi giờ hoặc đổi nơi khi mưa từ 60%, nơi gần xếp theo thời gian đi.
Phạm vi khung: 66 đến 66g.
Ràng buộc: rule 01 (no spec no code, test( đỏ trước feat(, không sửa expected value cho xanh, không thêm dependency, không đổi kiến trúc; plugin vị trí phải nêu license và tình trạng bảo trì); rule 08 (chưa có page spec cho màn, cần commit design({page}) hoặc chủ dự án chốt tại chỗ có ghi vết; đọc cả export gốc; token từ MASTER.md); quyền vị trí xin đúng lúc kèm giải thích, từ chối thì tính năng khác vẫn chạy; không log vị trí; Data safety khai vị trí; Q-07 chưa chốt nên chu kỳ lấy vị trí nền hỏi chủ dự án trước khi làm; đủ 4 trạng thái; nhãn dữ liệu thiếu đúng chữ; thiếu dự báo thì không gợi ý; contract chỉ đọc, thiếu field thời tiết thì ESCALATION.md; AI đề xuất, người dùng quyết định, lịch chỉ đổi khi người dùng chọn và hoàn tác được.
AC:
1. Chuyến đang diễn ra thì hiện nơi kế tiếp, giờ nên đi, thời tiết theo giờ, nơi gần xếp theo số phút đi.
2. Chưa cấp vị trí thì xin khi bấm; từ chối thì vẫn xem lịch, thời tiết; nơi gần ghi chưa xác định.
3. Trễ từ 15 phút thì báo kèm cách điều chỉnh; lịch chỉ đổi khi người dùng chọn.
4. Mưa từ 60% ở nơi ngoài trời thì gợi ý đổi giờ hoặc đổi nơi trong nhà; không có dự báo thì không gợi ý.
5. Chọn cách điều chỉnh thì đổi lịch, báo trên lịch trình, hoàn tác được.
6. Đi xong thì hiện tóm tắt, hết cảnh báo.
Đầu ra mong muốn: màn Hôm nay trên đường đi, repository giả và thật đổi bằng override provider, test unit và widget, journal ghi.
Cách kiểm: flutter test test/features/itinerary và flutter analyze sạch; ảnh chụp máy thật cạnh export các khung 66, 66b, 66d, 66e, 66f, 66g; thử cấp và từ chối quyền vị trí trên máy thật.
```

---

## RD-70 Hướng dẫn lần đầu

Mã travel-connect: FL-36 · OnDetour: OFL-06 · File: [man-70.js](man-70.js) · 4 khung

### Giai đoạn

GĐ1 (FL-36 feature-list.md:76, Should; F-GD1-35 PRD-GD1.md:233, AC-F35.1 đến 35.3 PRD-GD1.md:325; page spec onboarding.md). Mọi khung 70 đến 70d thuộc GĐ1.

### PO · User story

- Là người mới, tôi muốn xem hướng dẫn ngắn ngay lần đầu mở app, để biết cách tạo chuyến đầu tiên.
- Là người mới, tôi muốn bỏ qua hướng dẫn ở mọi trang, để vào app ngay.
- Là người dùng cũ, tôi muốn xem lại hướng dẫn từ Cài đặt, để nhớ cách dùng.

### PO · Tiêu chí chấp nhận

1. Khi người dùng mở app lần đầu thì hệ thống hiện hướng dẫn ba trang vuốt được (khung 70, 70b, 70c).
2. Khi người dùng bấm bỏ qua ở bất kỳ trang nào hoặc xem hết thì hệ thống ghi cờ "đã xem" ở lưu trữ không nhạy cảm và không tự hiện lại khi mở app (AC-F35.3).
3. Khi người dùng làm theo hướng dẫn thì hệ thống dẫn tới tạo chuyến đầu tiên mà không cần tài liệu ngoài (AC-F35.2).
4. Khi trang hướng dẫn nói về thông tin thiếu (khung 70c) thì hệ thống dùng đúng nhãn "chưa xác định", "chưa gồm", "ước tính chưa đủ".
5. Khi người dùng chọn xem lại từ Cài đặt (khung 70d) thì hệ thống mở lại hướng dẫn mà không đổi cờ "đã xem".

### PO · Ưu tiên

Should (GĐ1, FL-36 Should). Vì giúp người mới tạo chuyến đầu tiên, nhưng app chạy được khi thiếu nó.

### Khung và thao tác

| Khung | Người dùng thấy | Thao tác | Đi tới |
|---|---|---|---|
| RD-70 | Trang 1 "Tạo chuyến đi": máy bay bay theo đường nét đứt, ảnh mở ra từ điểm đến, nút Bỏ qua, Tiếp | Tiếp; vuốt; Bỏ qua | RD-70b; RD-71 |
| RD-70b | Trang 2 "Ba phương án" | Tiếp; Bỏ qua | RD-70c; RD-71 |
| RD-70c | Trang 3 "Thông tin thiếu", nút Bắt đầu | Bắt đầu | RD-71 |
| RD-70d | Xem lại từ Cài đặt | Xong hoặc Bỏ qua | RD-39 |

### Frontend · Trạng thái

Không áp dụng. Nội dung tĩnh, không cần mạng. Cờ đã xem lưu bằng `shared_preferences`.

### Frontend · Component và token

- Pager có chấm vị trí, `Button` primary và text, ảnh điểm đến.
- Token: tiêu đề `t-display` với phần tô `--sun-400`; nét đứt `--color-ai-outline`.
- Chuyển động: máy bay bay `--motion-route`, ảnh mở theo vòng tròn, tiêu đề hiện từng chữ; giảm chuyển động thì hiện ngay.

### Frontend · Nhãn dữ liệu thiếu và quyền

- Trang 3 giới thiệu "chưa xác định", "chưa gồm", "Gợi ý chưa xếp giờ" đúng chữ.
- Không xin quyền hệ thống.
- Nút Bỏ qua có ở mọi trang; chấm vị trí đọc "Trang 1 trên 3".

### Backend · Dữ liệu

- Ba trang hướng dẫn (RD-70 → RD-70c): nội dung tĩnh trong app.
- Đã xem thì không tự hiện lại: cờ không nhạy cảm trên máy (`shared_preferences`).
- Xem lại từ Cài đặt (RD-70d).

### Backend · API

| Việc | Endpoint (METHOD path) | Contract (file § mục) | Ghi chú |
|---|---|---|---|
| Không gọi Backend | — | — | Cờ đã xem lưu trên máy (rule 02, F-GD1-35) |

### Lệch cần xử lý

**Contract**

- Không.

**Page spec**

`onboarding`: câu chữ theo spec. Spec ghi minh hoạ tĩnh chờ brand; RD dùng ảnh thật và hiệu ứng bay. Khớp ba trang, Bỏ qua ở mọi trang, không tự hiện lại.

### Prompt giao việc

```text
/task-write
Bối cảnh: App Android AI Travel Planner (Flutter). Màn RD-70 Hướng dẫn lần đầu, 4 khung (70, 70b, 70c, 70d). FL-36 (GĐ1, Should; F-GD1-35).
Mục tiêu: hướng dẫn ba trang vuốt được ngay lần đầu mở app, bỏ qua được ở mọi trang, không tự hiện lại, xem lại từ Cài đặt.
Phạm vi khung: 70, 70b, 70c, 70d.
Ràng buộc: rule 01 (no spec no code, test( đỏ trước feat(, không sửa expected value cho xanh, không thêm dependency, không đổi kiến trúc); rule 08 (page spec onboarding.md, đọc cả export gốc, token và component từ MASTER.md; hình động theo design, không tự chế); cờ đã xem lưu bằng shared_preferences (cờ không nhạy cảm); đủ 4 trạng thái nếu có dữ liệu từ máy chủ, nếu không thì ghi rõ trong journal; nhãn dữ liệu thiếu đúng chữ; cỡ chữ hệ thống 130% không vỡ bố cục; chuỗi qua l10n.
AC:
1. Mở app lần đầu thì hiện hướng dẫn ba trang vuốt được.
2. Bỏ qua ở bất kỳ trang nào hoặc xem hết thì ghi cờ đã xem, không tự hiện lại.
3. Làm theo hướng dẫn thì tạo được chuyến đầu tiên.
4. Trang thông tin thiếu dùng đúng nhãn chưa xác định, chưa gồm, ước tính chưa đủ.
5. Xem lại từ Cài đặt không đổi cờ đã xem.
Đầu ra mong muốn: màn Hướng dẫn, test unit và widget, journal ghi.
Cách kiểm: flutter test test/features/onboarding và flutter analyze sạch; ảnh chụp máy thật cạnh export các khung 70, 70b, 70c, 70d; thử mở app lần hai không thấy hướng dẫn; ba người chưa dùng app tạo được chuyến đầu (AC-F35.2).
```

---

## RD-71 Đăng ký, đăng nhập

Mã travel-connect: FL-01, FL-31 · OnDetour: — · File: [man-71.js](man-71.js) · 8 khung

### Giai đoạn

GĐ1 (FL-01 feature-list.md:41, Must, Google là Should; FL-31 feature-list.md:71, Must; F-GD1-01, 03, 04, 06, 39 PRD-GD1.md:174, 176, 177, 179, 237; page spec auth-welcome.md, auth-login.md, auth-register.md, auth-google-consent.md). Mọi khung 71 đến 71h thuộc GĐ1. Khung 71g, 71h (Google) là Should, đang `[AT-RISK, INT-05]` và chờ ADR-E06 `Proposed` (02-tech-stack.md).

### PO · User story

- Là du khách mới, tôi muốn đăng ký bằng email, xác nhận đủ 18 tuổi và đồng ý điều khoản, để dùng app hợp lệ.
- Là du khách, tôi muốn đăng nhập bằng email hoặc Google, để vào lại chuyến đã lưu trên mọi thiết bị.
- Là du khách, tôi muốn được báo rõ khi đăng nhập sai nhiều lần hoặc phiên hết hạn, để biết phải làm gì.

### PO · Tiêu chí chấp nhận

1. Khi người dùng đăng ký bằng email (khung 71b) thì hệ thống yêu cầu email hợp lệ, mật khẩu từ 8 ký tự, xác nhận 18 tuổi trở lên và đồng ý điều khoản; thiếu thông tin (khung 71c) thì chỉ ra trường thiếu và không gửi.
2. Khi người dùng nhập sai mật khẩu 5 lần (khung 71e) thì hệ thống khoá đăng nhập bằng mật khẩu 15 phút và nói rõ thời gian còn lại; đăng nhập bằng Google không bị khoá này.
3. Khi phiên hết hạn (khung 71f) thì hệ thống yêu cầu đăng nhập lại và giữ người dùng ở chỗ họ đang làm nếu có thể, không mất dữ liệu đã lưu.
4. Khi người dùng đăng nhập Google lần đầu (khung 71g, 71h) thì hệ thống yêu cầu đồng ý điều khoản và xác nhận 18+ trước khi hoàn tất; lần sau thì không hỏi lại.
5. Khi đăng nhập thành công thì hệ thống lưu token chỉ ở kho bảo mật của hệ điều hành và không ghi token hay email vào log.
6. Nếu mất mạng hoặc lỗi máy chủ thì hệ thống hiện lỗi có thử lại và giữ nguyên chữ đã nhập, trừ mật khẩu.

### PO · Ưu tiên

Must (GĐ1, FL-01 và FL-31 Must); Should cho Google. Vì không có tài khoản thì không lưu được chuyến và không phát hành được lên Google Play.

### Khung và thao tác

| Khung | Người dùng thấy | Thao tác | Đi tới |
|---|---|---|---|
| RD-71 | Màn chào: trời sáng, đường chấm, La Cà, "Tiếp tục với Google", "Đăng ký bằng email", "Đã có tài khoản? Đăng nhập", Chính sách | Chọn một cách; mở chính sách | RD-71g; RD-71b; RD-71d; RD-47g |
| RD-71b | Đăng ký bằng email: email, mật khẩu, ô xác nhận 18 tuổi và đồng ý điều khoản, "Tạo tài khoản" | Tạo tài khoản | RD-72 hoặc RD-71c |
| RD-71c | Thiếu thông tin: lỗi dưới email, mật khẩu, ô đồng ý | Sửa rồi gửi | RD-72 |
| RD-71d | Đăng nhập: email điền sẵn, mật khẩu, Quên mật khẩu | Đăng nhập; Quên mật khẩu | RD-01; RD-72e |
| RD-71e | Sai mật khẩu 5 lần: khoá 15 phút | Quên mật khẩu | RD-72e |
| RD-71f | Phiên hết hạn: banner trên màn đăng nhập | Đăng nhập lại | Màn đang dùng trước đó (RD-11) |
| RD-71g | Sheet chọn tài khoản Google | Chọn tài khoản; huỷ | RD-71h hoặc RD-01; RD-71 |
| RD-71h | Hoàn tất đăng ký bằng Google: email, ô đồng ý, "Tạo tài khoản", Huỷ | Tạo tài khoản; Huỷ | RD-01; RD-71 |

### Frontend · Trạng thái

- Đang tải: nút đang bấm chuyển đang xử lý và vô hiệu; nút khác vô hiệu.
- Rỗng: form trống, ô đồng ý chưa tick.
- Lỗi: lỗi tại trường; Google lỗi thì MSG-GOOGLE-FAIL, nút email vẫn dùng.
- Mất mạng: snackbar MSG-NET, giữ dữ liệu đã nhập.

### Frontend · Component và token

- `TextField` email và mật khẩu, `Checkbox` đồng ý, `Button` primary và secondary, `Banner` info, `IconButton`, `Snackbar`, `Mascot`. Nút Google theo hướng dẫn thương hiệu Google, qua seam đăng nhập của `core`.
- Token: đầu trang nền trời `--blue-50`; lỗi `--color-error` kèm icon.

### Frontend · Nhãn dữ liệu thiếu và quyền

- Không có nhãn thiếu. Không xin quyền.
- Token phiên chỉ ở `flutter_secure_storage`; không log email, mật khẩu.
- Lỗi trường được trình đọc màn hình báo khi xuất hiện; focus nhảy tới trường lỗi đầu.

### Backend · Dữ liệu

- Màn chào, đăng ký email (RD-71, RD-71b, RD-71c): email, mật khẩu (chỉ tới IdP), ô đồng ý 18+ + điều khoản.
- Đăng nhập (RD-71d), sai mật khẩu 5 lần khoá 15 phút (RD-71e).
- Phiên hết hạn (RD-71f): `401 AUTH_TOKEN_EXPIRED`.
- Google (RD-71g, RD-71h): tài khoản Google, lần đầu đồng ý điều khoản, 18+.
- Kết quả: `Account` (`id`, `signInMethods`, `emailVerification`, `consent`).

### Backend · API

| Việc | Endpoint (METHOD path) | Contract (file § mục) | Ghi chú |
|---|---|---|---|
| Phiên bản điều khoản, URL | GET /api/app/v1/account/legal | account-api.md §2.1 | Không cần đăng nhập |
| Tạo tài khoản ATP kèm đồng ý | POST /api/app/v1/account/me | account-api.md §2.2 | `Idempotency-Key`; `consent.accepted`, `termsVersion`; `409 ACCOUNT_TERMS_VERSION_OUTDATED` thì tải lại điều khoản |
| Kiểm có tài khoản chưa | GET /api/app/v1/account/me | account-api.md §2.3 | `403 ACCOUNT_NOT_REGISTERED` ⇒ màn đồng ý (RD-71h); `401 AUTH_TOKEN_EXPIRED` ⇒ làm mới token một lần |
| Đăng ký, đăng nhập email, Google | — (App ↔ IdP Firebase) | account-api.md §1.1 · ADR-E06 | Ngoại lệ ADR-E06; Backend không nhận mật khẩu |

### Lệch cần xử lý

**Contract**

- Khoá 15 phút sau 5 lần sai (RD-71e): account-api để App ↔ IdP; ADR-E06 (Proposed) lại đề xuất Backend đếm sai qua Identity Toolkit. CQ-AC-01 còn mở, Firebase có khoá đúng 15 phút không chưa kiểm. Đề xuất: ESCALATION, chốt ADR-E06 và CQ-AC-01; nếu cần proxy thì CR account-api thêm endpoint đăng nhập.
- ADR-E06 còn `Proposed` trong khi account-api đã `impl` theo giả định Firebase. Đề xuất: chốt ADR-E06.
- Danh tính IdP tạo xong nhưng bỏ ô đồng ý: CQ-AC-02 còn mở (dọn bản ghi mồ côi).

**Page spec**

- `auth-welcome`, `auth-login`, `auth-google-consent`: spec đưa người dùng vào `trip-list` sau đăng nhập; RD vào Trang chủ RD-01.
- `auth-welcome` spec có logo và câu "Lập lịch trình du lịch trong nước với AI."; RD dùng cảnh trời và La Cà, cần soát câu giới thiệu.
- `auth-register`: khớp ô đồng ý không tick sẵn và chữ "Tối thiểu 8 ký tự."; cần soát.

### Prompt giao việc

```text
/task-write
Bối cảnh: App Android AI Travel Planner (Flutter). Màn RD-71 Đăng ký, đăng nhập, 8 khung (71, 71b đến 71h). FL-01, FL-31 (GĐ1; F-GD1-01, 03, 04, 06, 39). Phần Google (71g, 71h) chờ ADR-E06 Accepted, làm sau phần email.
Mục tiêu: màn chào, đăng ký bằng email, đăng nhập, khoá 15 phút sau 5 lần sai, phiên hết hạn, đăng nhập Google lần đầu có đồng ý điều khoản và xác nhận 18+.
Phạm vi khung: 71, 71b, 71c, 71d, 71e, 71f; sau đó 71g, 71h.
Ràng buộc: rule 01 (no spec no code, test( đỏ trước feat(, không sửa expected value cho xanh, không thêm dependency ngoài 02-tech-stack.md, không đổi kiến trúc); rule 08 (page spec auth-welcome.md, auth-login.md, auth-register.md, auth-google-consent.md, đọc cả export gốc, token và component từ MASTER.md); token chỉ ở flutter_secure_storage, tắt sao lưu tự động vùng chứa phiên; không log mật khẩu, token, email; mật khẩu từ 8 ký tự; đủ 4 trạng thái; contract chỉ đọc, thiếu field thì ESCALATION.md; đăng nhập Google chỉ qua google_sign_in và firebase_auth custom token (ADR-E01, E06); chuỗi qua l10n; coverage luồng đăng ký từ 70%.
AC:
1. Đăng ký bằng email cần email hợp lệ, mật khẩu từ 8 ký tự, xác nhận 18+ và đồng ý điều khoản; thiếu thì chỉ trường thiếu.
2. Sai mật khẩu 5 lần thì khoá 15 phút, nói rõ thời gian còn lại.
3. Phiên hết hạn thì yêu cầu đăng nhập lại, không mất dữ liệu đã lưu.
4. Google lần đầu thì đồng ý điều khoản và xác nhận 18+ trước khi hoàn tất.
5. Token chỉ ở kho bảo mật, không vào log.
6. Mất mạng hoặc lỗi máy chủ thì có thử lại, giữ chữ đã nhập trừ mật khẩu.
Đầu ra mong muốn: luồng đăng ký, đăng nhập, repository giả và thật đổi bằng override provider, test unit và widget, journal ghi.
Cách kiểm: flutter test test/features/auth và flutter analyze sạch; bash scripts/ci/check-android.sh devDebug sạch; ảnh chụp máy thật cạnh export các khung 71, 71b, 71c, 71e, 71f, 71h.
```

---

## RD-72 Xác minh email, đặt lại mật khẩu

Mã travel-connect: FL-01 · OnDetour: — · File: [man-72.js](man-72.js) · 9 khung

### Giai đoạn

GĐ1 (FL-01 feature-list.md:41; F-GD1-02 xác minh email Should `[AT-RISK, INT-04]` PRD-GD1.md:175, F-GD1-05 đặt lại mật khẩu Must PRD-GD1.md:178; page spec auth-verify-email.md, auth-forgot-password.md). Mọi khung 72 đến 72i thuộc GĐ1. Khung 72b (email xác minh) và 72h, 72i (trang đặt mật khẩu mới mở từ email) là bề mặt do Backend cấp, App chỉ mở liên kết (02-tech-stack.md: GĐ1 không dùng App Links, liên kết mở trang web của Backend).

### PO · User story

- Là du khách vừa đăng ký, tôi muốn kiểm tra hộp thư và xác minh email, để tài khoản được xác nhận.
- Là du khách quên mật khẩu, tôi muốn nhận liên kết đặt lại, để vào lại tài khoản.
- Là du khách đăng ký bằng Google, tôi muốn được báo rõ khi tôi bấm quên mật khẩu, để biết dùng Google để vào.

### PO · Tiêu chí chấp nhận

1. Khi đăng ký bằng email xong (khung 72) thì hệ thống hiện màn kiểm tra hộp thư kèm nút gửi lại email.
2. Khi người dùng chưa xác minh email thì hệ thống nhắc ở danh sách chuyến đi và ở Cài đặt (khung 72d) mà không chặn việc tạo chuyến; xác minh xong (khung 72c) thì bỏ nhắc.
3. Khi người dùng nhập email ở màn quên mật khẩu (khung 72e) thì hệ thống gửi liên kết và hiện xác nhận đã gửi (khung 72g).
4. Nếu tài khoản đăng nhập bằng Google (khung 72f) hoặc chưa xác minh thì hệ thống báo rõ tình trạng đó thay vì gửi liên kết.
5. Khi người dùng mở liên kết trong email thì trang web của Backend cho đặt mật khẩu mới (khung 72h, 72i) với mật khẩu từ 8 ký tự; liên kết hết hạn hoặc đã dùng thì báo và cho gửi lại.
6. Khi đặt mật khẩu mới xong thì hệ thống không tự đăng nhập, đưa người dùng về màn đăng nhập.

### PO · Ưu tiên

Must cho đặt lại mật khẩu (F-GD1-05); Should cho xác minh email (F-GD1-02). Vì nhà cung cấp email còn rủi ro (INT-04) nên xác minh không được chặn các luồng lõi.

### Khung và thao tác

| Khung | Người dùng thấy | Thao tác | Đi tới |
|---|---|---|---|
| RD-72 | "Kiểm tra hộp thư của bạn", nút Tiếp tục, Gửi lại email xác minh | Tiếp tục; Gửi lại; mở hộp thư | RD-72d; tại chỗ, snackbar; RD-72b |
| RD-72b | Email xác minh trong hộp thư mẫu | Bấm liên kết | RD-72c |
| RD-72c | Trang web đã xác minh email | Về ứng dụng | RD-11 |
| RD-72d | Banner nhắc xác minh ở danh sách chuyến đi, không đóng hẳn được | Gửi lại email | Tại chỗ, snackbar |
| RD-72e | Quên mật khẩu: email điền sẵn, "Gửi liên kết" | Gửi liên kết | RD-72g hoặc RD-72f |
| RD-72f | Tài khoản Google không có mật khẩu, báo rõ | Về đăng nhập | RD-71d |
| RD-72g | Đã gửi liên kết, "Về đăng nhập", "Gửi lại" | Mở email; Về đăng nhập | RD-72h; RD-71d |
| RD-72h | Trang web đặt mật khẩu mới | Lưu mật khẩu | RD-72i |
| RD-72i | Đã đặt mật khẩu mới | Đăng nhập | RD-71d |

### Frontend · Trạng thái

- Đang tải: nút Gửi đang xử lý.
- Rỗng: ô email trống.
- Lỗi: gửi lỗi "Chưa gửi được email. Vui lòng thử lại sau ít phút." và "Thử lại".
- Mất mạng: MSG-NET và "Thử lại".

### Frontend · Component và token

- `Button`, `TextField`, `Banner` info (VerifyEmailBanner), `IconButton`, `Snackbar`, `StateView`.
- Token: banner `--color-info`; trang web dùng chung token, một cột rộng tối đa 560.

### Frontend · Nhãn dữ liệu thiếu và quyền

- Tài khoản Google không bao giờ thấy màn xác minh hay banner.
- Không xin quyền. Liên kết email mở trang web của Backend, không dùng App Links ở GĐ1.

### Backend · Dữ liệu

- Kiểm tra hộp thư (RD-72), gửi lại email xác minh: `sentAt`.
- Email xác minh, đã xác minh (RD-72b, RD-72c): trang hành động Firebase; app thấy qua `emailVerification` sau khi làm mới token.
- Nhắc xác minh ở danh sách chuyến (RD-72d).
- Quên mật khẩu (RD-72e): email; lý do không gửi `google_only`, `email_unverified`, `not_found` (RD-72f).
- Đã gửi liên kết (RD-72g), đặt mật khẩu mới (RD-72h, RD-72i): trang web Firebase.

### Backend · API

| Việc | Endpoint (METHOD path) | Contract (file § mục) | Ghi chú |
|---|---|---|---|
| Gửi lại email xác minh | POST /api/app/v1/account/me/email-verification | account-api.md §2.4 | `Idempotency-Key`; `202`; `409` đã xác minh, Google; `429`, `503` |
| Đọc trạng thái xác minh | GET /api/app/v1/account/me | account-api.md §2.3 | Sau khi làm mới token |
| Yêu cầu đặt lại mật khẩu | POST /api/app/v1/account/password-reset-requests | account-api.md §2.5 | Không cần đăng nhập; `Idempotency-Key`; `409 ACCOUNT_PASSWORD_RESET_NOT_AVAILABLE` + `details.reason` |
| Trang xác minh, đặt mật khẩu mới | — (trang hành động Firebase) | account-api.md §2.10 | App không gọi |

### Lệch cần xử lý

**Contract**

- RD-72b, RD-72h, RD-72i vẽ như màn trong app, nhưng contract §2.10 là trang web Firebase, mẫu có sẵn. Giao diện các trang này không đổi được nhiều. Đề xuất: ghi page spec là trang web ngoài app; không cần CR.
- Ngưỡng giới hạn tần suất (OQ-16) chưa chốt; bắt buộc vì §2.5 tiết lộ trạng thái tài khoản.

**Page spec**

`auth-verify-email`, `auth-forgot-password`: khớp câu chữ chính. Trang web xác minh và đặt mật khẩu thuộc `../web/pages/`, không phải màn app; RD dựng hộp thư và trang web giả để bấm hết luồng.

### Prompt giao việc

```text
/task-write
Bối cảnh: App Android AI Travel Planner (Flutter). Màn RD-72 Xác minh email, đặt lại mật khẩu, 9 khung (72, 72b đến 72i). FL-01 (GĐ1; F-GD1-02, F-GD1-05). Khung 72b, 72h, 72i là trang web của Backend: App không dựng, chỉ mở liên kết và nhận kết quả.
Mục tiêu: màn kiểm tra hộp thư và gửi lại, nhắc xác minh ở danh sách chuyến đi và Cài đặt, quên mật khẩu, báo rõ tài khoản Google hoặc chưa xác minh.
Phạm vi khung: 72, 72c, 72d, 72e, 72f, 72g.
Ràng buộc: rule 01 (no spec no code, test( đỏ trước feat(, không sửa expected value cho xanh, không thêm dependency, không đổi kiến trúc); rule 08 (page spec auth-verify-email.md và auth-forgot-password.md, đọc cả export gốc, token và component từ MASTER.md); app không gọi thẳng dịch vụ email, chỉ qua Backend; nhà cung cấp email chưa chốt (INT-04) nên dùng repository giả; không log email, token; đủ 4 trạng thái; contract chỉ đọc, thiếu field thì ESCALATION.md; GĐ1 không dùng App Links; nhắc xác minh không chặn tạo chuyến.
AC:
1. Đăng ký email xong thì hiện kiểm tra hộp thư và nút gửi lại.
2. Chưa xác minh thì nhắc ở danh sách chuyến và Cài đặt, không chặn tạo chuyến; xác minh xong thì bỏ nhắc.
3. Quên mật khẩu thì gửi liên kết và hiện đã gửi.
4. Tài khoản Google hoặc chưa xác minh thì báo rõ, không gửi liên kết.
5. Liên kết hết hạn hoặc đã dùng thì báo và cho gửi lại.
6. Đặt mật khẩu xong thì về màn đăng nhập, không tự đăng nhập.
Đầu ra mong muốn: phần App của luồng xác minh và đặt lại mật khẩu, repository giả và thật đổi bằng override provider, test unit và widget, journal ghi; câu hỏi mở: báo "tài khoản Google" khi quên mật khẩu có lộ loại tài khoản của một email bất kỳ không.
Cách kiểm: flutter test test/features/auth và flutter analyze sạch; ảnh chụp máy thật cạnh export các khung 72, 72d, 72e, 72f, 72g.
```

---

## RD-73 Hồ sơ du lịch

Mã travel-connect: FL-02, FL-05 · OnDetour: — · File: [man-73.js](man-73.js) · 7 khung

### Giai đoạn

GĐ1 (FL-02 feature-list.md:42, Must; FL-05 feature-list.md:45; F-GD1-07 PRD-GD1.md:180; page spec profile-travel.md). Mọi khung 73 đến 73g thuộc GĐ1.

### PO · User story

- Là du khách, tôi muốn lưu sở thích, phong cách, phương tiện, ngân sách thường dùng, tuổi, để chuyến mới tự dùng.
- Là du khách, tôi muốn bỏ trống hoặc xoá từng mục, để chỉ chia sẻ điều tôi muốn.
- Là du khách, tôi muốn tuỳ chọn riêng của chuyến thắng hồ sơ, để một chuyến đặc biệt không phải sửa hồ sơ.

### PO · Tiêu chí chấp nhận

1. Khi hồ sơ chưa điền (khung 73) thì hệ thống hiện trạng thái rỗng và nói rõ mọi mục đều không bắt buộc.
2. Khi người dùng điền hoặc xoá một mục (khung 73b, 73c, 73d, 73e) thì hệ thống lưu hoặc xoá đúng mục đó, các mục khác không đổi.
3. Khi người dùng rời màn mà chưa lưu (khung 73f) thì hệ thống hỏi trước khi bỏ thay đổi.
4. Khi tạo chuyến mới mà người dùng không chọn riêng (khung 73g) thì hệ thống dùng giá trị trong hồ sơ; nếu chuyến có tuỳ chọn riêng thì tuỳ chọn của chuyến thắng.
5. Nếu hồ sơ thiếu mục nào thì hệ thống để trống, không điền thay và không hiện 0 cho tuổi hoặc ngân sách.

### PO · Ưu tiên

Must (GĐ1, FL-02 Must). Vì hồ sơ giúp AI hợp sở thích, nhưng mọi trường được để trống nên không chặn luồng chính.

### Khung và thao tác

| Khung | Người dùng thấy | Thao tác | Đi tới |
|---|---|---|---|
| RD-73 | Hồ sơ chưa điền: sở thích, phong cách, phương tiện, ngân sách thường dùng, tuổi; câu "mọi thông tin đều không bắt buộc" | Chọn sở thích; chạm từng mục; Lưu | Tại chỗ; RD-73c, RD-73d, RD-73e; snackbar "Đã lưu hồ sơ du lịch." |
| RD-73b | Hồ sơ đã điền, mỗi mục có nút xoá | Xoá một mục; Lưu | Tại chỗ |
| RD-73c | Sheet phương tiện yêu thích hai nhóm | Xong | RD-73b |
| RD-73d | Sheet ngân sách thường dùng | Xong | RD-73b |
| RD-73e | Sheet tuổi | Xong | RD-73b |
| RD-73f | Hộp thoại quay lại khi chưa lưu | Bỏ thay đổi; Ở lại | RD-39; RD-73 |
| RD-73g | Chuyến mới dùng hồ sơ: ô ghi rõ lấy từ hồ sơ | Đổi riêng cho chuyến | RD-31 |

### Frontend · Trạng thái

- Đang tải: skeleton form; nút Lưu đang xử lý khi gửi.
- Rỗng: RD-73, không báo lỗi.
- Lỗi: tải lỗi ST-ERROR; lưu lỗi MSG-SAVE-FAIL và "Thử lại".
- Mất mạng: ST-OFFLINE hoặc snackbar MSG-NET.

### Frontend · Component và token

- `ChipGroup` chọn nhiều và chọn một, `MoneyField`, `NumberStepper` hoặc ô số cho tuổi, `BottomSheet`, `Dialog`, `Button`, `IconButton` xoá, `Snackbar`.
- Token: chip đang chọn `--color-primary-container`.

### Frontend · Nhãn dữ liệu thiếu và quyền

- Mục trống thì không hiện giá trị; chuyến không chọn riêng thì dùng hồ sơ và nói rõ nguồn.
- Không xin quyền. Tuổi là dữ liệu cá nhân, không ghi log.

### Backend · Dữ liệu

- Hồ sơ du lịch (RD-73, RD-73b): `TravelProfile` — `age`, `interests` (1–8), `travelStyle`, `usualBudgetVnd`, `preferredTransport` (một giá trị), `updatedAt`.
- Phương tiện yêu thích (RD-73c), ngân sách thường dùng (RD-73d), tuổi (RD-73e).
- Bỏ trống, xoá từng mục: gửi `null`.
- Quay lại khi chưa lưu (RD-73f): trên máy.
- Chuyến mới dùng hồ sơ (RD-73g): Backend tự dùng khi chuyến để trống (trip-api §3.3).

### Backend · API

| Việc | Endpoint (METHOD path) | Contract (file § mục) | Ghi chú |
|---|---|---|---|
| Xem hồ sơ | GET /api/app/v1/account/me/travel-profile | account-api.md §2.7 | Chưa lưu ⇒ mọi trường `null` |
| Lưu hồ sơ | PUT /api/app/v1/account/me/travel-profile | account-api.md §2.8 | Thay toàn bộ; mảng rỗng không hợp lệ, gửi `null`; `422` + `fieldErrors` |

### Lệch cần xử lý

**Contract**

- Khoảng tuổi hợp lệ: CQ-AC-05 còn mở (tạm 18–120).
- Nếu màn RD-73c cho chọn nhiều phương tiện thì lệch `preferredTransport` một giá trị. Đề xuất: giữ một giá trị theo contract, hoặc CR account-api.

**Page spec**

`profile-travel`: spec tuổi là `TextField` số, phong cách chọn một; RD dùng sheet. Spec nút "Lưu hồ sơ" cố định đáy. `trip-form` spec cấm điền sẵn giá trị hồ sơ vào chuyến (BRULE-ATP-27); RD-73g hiện giá trị hồ sơ ở chuyến mới, cần làm rõ là nhãn gợi ý chứ không phải giá trị chuyến.

### Prompt giao việc

```text
/task-write
Bối cảnh: App Android AI Travel Planner (Flutter). Màn RD-73 Hồ sơ du lịch, 7 khung (73, 73b đến 73g). FL-02, FL-05 (GĐ1, Must; F-GD1-07).
Mục tiêu: lưu sở thích, phong cách, phương tiện yêu thích, ngân sách thường dùng, tuổi; bỏ trống hoặc xoá từng mục; chuyến mới dùng hồ sơ khi không chọn riêng.
Phạm vi khung: 73, 73b, 73c, 73d, 73e, 73f, 73g.
Ràng buộc: rule 01 (no spec no code, test( đỏ trước feat(, không sửa expected value cho xanh, không thêm dependency, không đổi kiến trúc); rule 08 (page spec profile-travel.md, đọc cả export gốc, token và component từ MASTER.md); đủ 4 trạng thái (73 là rỗng); nhãn dữ liệu thiếu đúng chữ, không hiện 0 thay cho không biết; contract chỉ đọc, thiếu field thì ESCALATION.md; hồ sơ là dữ liệu cá nhân nên không log; tuỳ chọn của chuyến thắng hồ sơ; vùng chạm từ 48dp.
AC:
1. Hồ sơ chưa điền thì hiện rỗng, nói mọi mục không bắt buộc.
2. Điền hoặc xoá một mục chỉ đổi mục đó.
3. Rời màn khi chưa lưu thì hỏi trước.
4. Chuyến mới không chọn riêng thì dùng hồ sơ; có tuỳ chọn riêng thì tuỳ chọn thắng.
5. Thiếu mục thì để trống, không điền thay.
Đầu ra mong muốn: màn Hồ sơ du lịch, repository giả và thật đổi bằng override provider, test unit và widget, journal ghi.
Cách kiểm: flutter test test/features/profile và flutter analyze sạch; ảnh chụp máy thật cạnh export các khung 73, 73b, 73c, 73f, 73g.
```

---

## RD-74 Xoá tài khoản

Mã travel-connect: FL-03, FL-34 · OnDetour: OFL-04 · File: [man-74.js](man-74.js) · 4 khung

### Giai đoạn

GĐ1 (FL-03 feature-list.md:43, Must; FL-34 phần người dùng thấy ở đây; F-GD1-08 PRD-GD1.md:181; page spec account-delete.md). Mọi khung 74 đến 74d thuộc GĐ1. Là yêu cầu bắt buộc của Google Play (00-authority mục D).

### PO · User story

- Là người dùng, tôi muốn xoá tài khoản ngay trong app, để không phải liên hệ ai.
- Là người dùng, tôi muốn biết rõ dữ liệu nào xoá ngay và dữ liệu nào xoá trong 30 ngày, để quyết định có xoá không.
- Là người dùng, tôi muốn xác nhận hai bước, để không xoá nhầm.

### PO · Tiêu chí chấp nhận

1. Khi người dùng mở màn (khung 74) thì hệ thống nói rõ dữ liệu đang dùng bị xoá ngay, bản sao lưu và nhật ký xoá trong tối đa 30 ngày.
2. Khi người dùng đồng ý bước đầu thì hệ thống hiện bước xác nhận lần hai (khung 74b); chỉ khi xác nhận lần hai mới gửi yêu cầu xoá.
3. Khi đang xoá (khung 74c) thì hệ thống hiện tiến trình và không cho thao tác khác trên tài khoản.
4. Khi xoá xong (khung 74d) thì hệ thống đăng xuất và đưa về màn chào; đăng ký lại là tài khoản mới.
5. Nếu xoá lỗi hoặc mất mạng thì hệ thống báo rõ, cho thử lại, không đăng xuất và không báo đã xoá.

### PO · Ưu tiên

Must (GĐ1, FL-03 Must). Vì Google Play bắt buộc xoá tài khoản trong app.

### Khung và thao tác

| Khung | Người dùng thấy | Thao tác | Đi tới |
|---|---|---|---|
| RD-74 | Dữ liệu xoá ngay và xoá trong 30 ngày, cảnh báo chuyến có người đi cùng, nút "Xoá tài khoản" đỏ và "Giữ tài khoản" | Xoá tài khoản; Giữ | RD-74b; RD-39 |
| RD-74b | Hộp thoại xác nhận lần hai | Xoá; Huỷ | RD-74c; RD-74 |
| RD-74c | Đang xoá, hộp thoại không đóng được | Chờ | RD-74d |
| RD-74d | Đã xoá: đóng phiên, về màn chào, snackbar "Tài khoản của bạn đã được xoá." | Không | RD-71 |

### Frontend · Trạng thái

- Đang tải: RD-74c, không đóng phiên trước khi máy chủ xác nhận.
- Rỗng: không áp dụng.
- Lỗi: MSG-DELETE-FAIL, phiên giữ nguyên, "Thử lại".
- Mất mạng: MSG-NET, không xoá gì.

### Frontend · Component và token

- `AppBar`, khối thông tin, `Button` destructive và text, `Dialog` phá huỷ, `Snackbar`.
- Token: nút xoá `--color-error`, `--color-on-error`.

### Frontend · Nhãn dữ liệu thiếu và quyền

- Không có nhãn thiếu. Xoá xong thì xoá token ở kho bảo mật. Không hỏi mật khẩu, không bắt gõ chữ.

### Backend · Dữ liệu

- Dữ liệu nào bị xoá (RD-74): nội dung tĩnh theo account-api §2.9 — xoá ngay tài khoản, hồ sơ, đồng ý, chuyến, lịch trình, phương án, báo cáo; sao lưu, nhật ký hết trong 30 ngày.
- Xác nhận lần hai (RD-74b), đang xoá (RD-74c), đã xoá và đăng xuất (RD-74d).

### Backend · API

| Việc | Endpoint (METHOD path) | Contract (file § mục) | Ghi chú |
|---|---|---|---|
| Xoá tài khoản | DELETE /api/app/v1/account/me | account-api.md §2.9 | Chỉ gọi sau xác nhận lần hai; `503` thì gọi lại; `401` sau khi mất mạng coi như đã xoá |

### Lệch cần xử lý

**Contract**

- Danh sách dữ liệu bị xoá trong contract chỉ có dữ liệu GĐ1. Mọi domain mới (hồ sơ công khai, ảnh, bài, bình luận, chat, chi tiêu, ghi nhớ AI, thông báo, token thiết bị) phải thêm vào bước 2 và vào nội dung RD-74. Đề xuất: CR account-api cùng mỗi contract mới.
- Có bắt xác thực lại không: CQ-AC-04 còn mở (tạm không).
- Dữ liệu đã gửi nhà cung cấp AI giữ bao lâu: OQ-27 còn mở; nội dung RD-74 phụ thuộc câu trả lời.
- Chuyến có thành viên khác: xoá chủ chuyến thì chuyến của nhóm ra sao, chưa quyết (phụ thuộc collab-api).

**Page spec**

`account-delete`: khớp hai bước, không hỏi mật khẩu, về màn chào. Spec có khối "Dữ liệu đã gửi cho nhà cung cấp xử lý (AI, email)" giữ chỗ (OQ-27); cần soát RD. Cảnh báo chuyến có người đi cùng là thêm, vì nhóm ngoài GĐ1.

### Prompt giao việc

```text
/task-write
Bối cảnh: App Android AI Travel Planner (Flutter). Màn RD-74 Xoá tài khoản, 4 khung (74, 74b, 74c, 74d). FL-03 (GĐ1, Must; F-GD1-08).
Mục tiêu: nói rõ dữ liệu xoá ngay và trong 30 ngày, hai bước xác nhận, xoá xong thì đăng xuất về màn chào.
Phạm vi khung: 74, 74b, 74c, 74d.
Ràng buộc: rule 01 (no spec no code, test( đỏ trước feat(, không sửa expected value cho xanh, không thêm dependency, không đổi kiến trúc); rule 08 (page spec account-delete.md, đọc cả export gốc, token và component từ MASTER.md); đủ 4 trạng thái; xoá tài khoản có trong app, hai bước xác nhận, đăng xuất sau khi xoá (04-conventions.md); POST xoá gửi Idempotency-Key, thử lại giữ nguyên key; xoá token ở kho bảo mật sau khi xoá; không log token, email; coverage luồng xoá tài khoản từ 85%; contract chỉ đọc, thiếu field thì ESCALATION.md; chữ về hạn 30 ngày theo BRULE-ATP-49.
AC:
1. Mở màn thì nói rõ dữ liệu xoá ngay và dữ liệu sao lưu, nhật ký xoá trong tối đa 30 ngày.
2. Chỉ gửi yêu cầu xoá sau khi xác nhận lần hai.
3. Đang xoá thì hiện tiến trình, khoá thao tác khác trên tài khoản.
4. Xoá xong thì đăng xuất, về màn chào; đăng ký lại là tài khoản mới.
5. Lỗi hoặc mất mạng thì báo, cho thử lại, không đăng xuất, không báo đã xoá.
Đầu ra mong muốn: luồng Xoá tài khoản, repository giả và thật đổi bằng override provider, test unit và widget, journal ghi.
Cách kiểm: flutter test test/features/profile, coverage luồng xoá tài khoản từ 85%, flutter analyze sạch; ảnh chụp máy thật cạnh export các khung 74, 74b, 74c, 74d.
```

---

## Tổng hợp

### Góc nhìn PO

#### Bảng 41 màn

| Màn | Tên | Giai đoạn | Ưu tiên |
|---|---|---|---|
| RD-01 | Trang chủ | GĐ1; khối lịch trình mọi người GĐ3; nút Hỏi La Cà GĐ2 | Must |
| RD-02 | Bản đồ khám phá | Ngoài phạm vi (cần CR) | Won't |
| RD-03 | Trò chuyện | Ngoài phạm vi (cần CR) | Won't |
| RD-04 | Tìm | Ngoài phạm vi (cần CR) | Won't |
| RD-05 | Thông báo | GĐ2 (nhắc lịch); GĐ3 (lời mời, yêu cầu); tin nhắn, người theo dõi Ngoài phạm vi | Should |
| RD-06 | Chi tiết địa điểm | GĐ1; đánh giá, check-in GĐ3; báo đóng cửa, đề xuất sửa Ngoài phạm vi | Must |
| RD-08 | Trang người khác | GĐ3 | Should |
| RD-09 | Bài đăng và bình luận | GĐ3; khung 09f Ngoài phạm vi | Could |
| RD-10 | Chuyến được chia sẻ | GĐ3 | Should |
| RD-11 | Chuyến đi của tôi | GĐ1; khung 11g, 11h, 11i, 11k Ngoài phạm vi | Must |
| RD-13 | Đi cùng nhau | GĐ3 | Could |
| RD-14 | Chia sẻ chuyến đi | GĐ3 | Should |
| RD-15 | Nhìn lại chuyến đi | Ngoài phạm vi (cần CR) | Won't |
| RD-16 | Xuất lịch trình | Ngoài phạm vi (cần CR) | Won't |
| RD-18 | Thêm vào lịch | GĐ1 | Must |
| RD-19 | Tour | GĐ1 | Could |
| RD-22 | Chi tiêu | GĐ2; chia tiền nhóm GĐ3 | Should |
| RD-25 | Sự kiện | Ngoài phạm vi (cần CR) | Won't |
| RD-28 | Trợ lý AI | GĐ2; khung 28h, 28k Ngoài phạm vi | Must (sửa lịch) |
| RD-31 | Thông tin chuyến | GĐ1 | Must |
| RD-36 | Trang cá nhân | GĐ3; sửa hồ sơ kiểu mạng xã hội Ngoài phạm vi | Should |
| RD-39 | Cài đặt | GĐ1; mất mạng, loại thông báo GĐ2; ngôn ngữ, tiền tệ, giao diện tối, mã giới thiệu Ngoài phạm vi | Must |
| RD-42 | Đóng góp địa điểm | Ngoài phạm vi (cần CR) | Won't |
| RD-47 | Quyền riêng tư | GĐ1; quyền vị trí, người đã chặn GĐ3; ghi nhớ La Cà Ngoài phạm vi | Must |
| RD-50 | Check-in | GĐ3 | Could |
| RD-54 | Quét hoá đơn | Ngoài phạm vi (cần CR) | Won't |
| RD-56 | Bản đồ chuyến đi | GĐ1 | Must |
| RD-57 | Chi tiết hoạt động | GĐ1; chi tiêu GĐ2; dự phòng, ghi chú suy luận, chưa có nguồn | Must |
| RD-58 | Di chuyển giữa hai nơi | GĐ1 | Must |
| RD-60 | Khám phá | GĐ3 | Should |
| RD-61 | AI đang lên lịch trình | GĐ1 | Must |
| RD-62 | So sánh 3 phương án | GĐ1 | Must |
| RD-63 | Lịch từng ngày, tùy chỉnh | GĐ1 | Must |
| RD-64 | Chi phí ước tính | GĐ1 | Must |
| RD-65 | Tối ưu lịch trình | GĐ2 | Should |
| RD-66 | Hôm nay trên đường đi | GĐ3 | Should |
| RD-70 | Hướng dẫn lần đầu | GĐ1 | Should |
| RD-71 | Đăng ký, đăng nhập | GĐ1 | Must |
| RD-72 | Xác minh email, đặt lại mật khẩu | GĐ1 | Must (đặt lại), Should (xác minh) |
| RD-73 | Hồ sơ du lịch | GĐ1 | Must |
| RD-74 | Xoá tài khoản | GĐ1 | Must |

#### Đếm theo nhãn giai đoạn

- Màn thuần một nhãn: GĐ1 14 màn (18, 19, 31, 56, 58, 61, 62, 63, 64, 70, 71, 72, 73, 74); GĐ2 1 màn (65); GĐ3 7 màn (08, 10, 13, 14, 50, 60, 66); Ngoài phạm vi (cần CR) 8 màn (02, 03, 04, 15, 16, 25, 42, 54). Cộng 30 màn.
- Màn trộn nhiều nhãn: 11 màn (01, 05, 06, 09, 11, 22, 28, 36, 39, 47, 57), tách theo khung ở từng mục.
- Tính cả màn trộn, số màn có ít nhất một khung ở từng nhãn: GĐ1 20 màn, GĐ2 7 màn, GĐ3 14 màn, Ngoài phạm vi (cần CR) 16 màn. Tổng không bằng 41 vì màn trộn đếm ở nhiều nhãn.

#### Câu hỏi mở cho chủ dự án

1. Điểm đến: prototype cho chọn nơi bất kỳ ở Việt Nam (ví dụ ý tưởng Huế ở RD-01), còn FL-35 chỉ có 6 điểm đến (feature-list.md:75). Bản build GĐ1 giới hạn 6 điểm đến hay mở rộng? Chưa trả lời thì RD-01 và RD-31 không chốt được danh sách chọn.
2. Ngân sách ở RD-01 là mức chữ (Tiết kiệm, Vừa phải, Thoải mái), còn FL-04 cần tổng ngân sách là số tiền lớn hơn 0 (feature-list.md:44). Ánh xạ mức chữ sang số thế nào, hay bỏ mức chữ?
3. FL-25 chỉ nêu đăng chuyến đi, lưu lịch trình cộng đồng, đánh giá 1 đến 5 sao, tương tác, báo cáo (feature-list.md:65). Các màn RD-08, 36, 50, 60 có check-in, theo dõi, chặn, bản đồ thành phố đã tới. File này lấy FL-25 làm mốc GĐ3 theo DANH-MUC.md; xác nhận giữ, hay lập CR cho phần vượt FL-25.
4. RD-03 (chat giữa người dùng) mâu thuẫn với SOW mục 8 (SOW-ai-travel-planner.md:295). Giữ loại, sửa SOW, hay thu hẹp thành bình luận và @La Cà trong chuyến?
5. RD-15 xuất video: "video ngắn" ở SOW mục 8 chỉ nói video mạng xã hội hay cả video xuất từ chuyến? Quyết định này quyết RD-15 vào CR kiểu nào.
6. RD-16 mẫu xin visa có thông tin hộ chiếu, trong khi sản phẩm chỉ phục vụ du lịch trong nước (BRD-ai-travel-planner.md:102). Bỏ mẫu visa, hay lập CR?
7. RD-39 có chọn ngôn ngữ, tiền tệ, giao diện tối, mã giới thiệu. SOW mục 8 loại tiền tệ khác VND và 02-tech-stack.md chỉ có locale vi. Bỏ các khung 39b, 39c, 39d, 39m khỏi prototype, hay lập CR?
8. RD-57 và RD-63: "dự phòng" của từng hoạt động, ghi chú theo hoạt động, thêm chuyển xoá ngày có nằm trong FL-14, FL-15, FL-16 không? Nếu không, ra CR hay bỏ.
9. RD-28: hỏi đáp tự do, gửi ảnh có nằm trong FL-21 (chỉ nêu sửa lịch bằng câu nói) không? Hạn mức lượt hỏi AI (khung 28h, 28k) và ghi nhớ sở thích chưa có nguồn nào; cần quyết hay bỏ.
10. RD-54 đọc hoá đơn tự động: nằm trong FL-28 hay cần CR, và dùng nhà cung cấp nào qua Backend.
11. RD-19 Tour: FL-30 chỉ nêu liên kết tĩnh tới nhà cung cấp; danh sách tour, giá gồm và chưa gồm cần nguồn dữ liệu chưa có trong FL-35. Nguồn dữ liệu tour là gì, hay RD-19 chỉ là liên kết?
12. RD-11: ghi chú, việc cần làm, kỷ niệm có ảnh (OFL-13) không có FL. Kéo theo RD-14 (chọn hiện ảnh kỷ niệm) và RD-50 (ảnh vào Kỷ niệm). Đưa vào CR hay bỏ?
13. RD-36: sửa hồ sơ kiểu mạng xã hội (tên người dùng, giới thiệu, Instagram, Facebook, ảnh đại diện) không có FL, nhưng RD-13c mời bằng tên người dùng cần tên người dùng. Ngoài ra FL-03 (xoá tài khoản, bắt buộc Google Play) và Cài đặt phải có lối vào ở GĐ1, trong khi trang cá nhân là GĐ3: lối vào GĐ1 đặt ở đâu, và nút "Chào <tên>" ở RD-01 mở màn nào ở GĐ1?
14. RD-05: GĐ1 không dùng thông báo đẩy (02-tech-stack.md), vậy "phương án AI đã xong" ở GĐ1 báo trong app thế nào ngoài việc RD-61 tự mở? Hộp thông báo trong app có được làm ở GĐ2 không, và chọn nhà cung cấp thông báo đẩy nào.
15. RD-47: có cho người dùng tắt gửi báo cáo lỗi không (ADR-E09 chưa nêu)? Ghi nhớ của La Cà (47b, 47c) có làm không?
16. Các điểm chưa chốt chặn GĐ3: Q-07 (chu kỳ vị trí nền, RD-66), Q-08 (tiêu chí nội dung vi phạm, RD-08, 09, 14, 60), Q-09 (xung đột khi hai người cùng sửa, RD-13 và RD-39h), Q-30 (ngưỡng tương đồng, RD-10), thời hạn lời mời (RD-13). Chưa chốt thì task GĐ3 tương ứng dừng ở bước hỏi.
17. RD-72: màn quên mật khẩu báo "tài khoản Google" hoặc "chưa xác minh" cho một email nhập vào có lộ loại tài khoản của email đó không? Cần chủ dự án và Backend chốt cách báo.
18. Mục nhỏ GĐ1 cần xác nhận: RD-56 nút chỉ đường (chưa có nguồn trong FL-17); RD-58 số phương tiện (DANH-MUC ghi tám, FL-09 liệt kê bảy tên nếu gộp taxi và xe công nghệ); RD-62 thiếu khung cho phương án thay thế kèm điểm vi phạm (FL-08), cần commit design({page}) trước khi dựng.
19. PRD-GD2 và PRD-GD3 chưa có trong specs/afp-ecosystem/prd/, nên giai đoạn GĐ2, GĐ3 chỉ dựa vào feature-list.md. Ngày cổng M1 12/11, M2 26/11, M3 10/12/2026 (feature-list.md:12 đến 14) đều đã qua so với ngày hôm nay 15/12/2026. Cần chủ dự án xác nhận GĐ2, GĐ3 còn là nhãn phạm vi, hay đã có lịch mới; các prompt GĐ2, GĐ3 ở trên ghi "sau cổng M1 hoặc M2" theo thứ tự, không theo ngày.
20. Page spec: trong specs/afp-design/app/pages chỉ có page spec cho màn GĐ1. Màn GĐ2, GĐ3 và các màn GĐ1 như RD-19, RD-58 chưa có page spec riêng. Trước khi dựng cần commit design({page}) hoặc chủ dự án chốt tại chỗ có ghi vết (rule 08 luật 1, 00-authority). Prototype RD đã được duyệt làm chuẩn (journal 2026-12-15-tinh-nang-userflow-rd.md).

### Góc nhìn Backend

#### 1. Endpoint đã có và màn dùng

| Endpoint | Contract | Status registry | Màn dùng |
|---|---|---|---|
| GET /api/app/v1/account/legal | account-api.md §2.1 | impl | RD-71, RD-39, RD-47 |
| POST /api/app/v1/account/me | account-api.md §2.2 | impl | RD-71 |
| GET /api/app/v1/account/me | account-api.md §2.3 | impl | RD-71, RD-72, RD-39, RD-36, RD-11 (nhắc xác minh) |
| POST /api/app/v1/account/me/email-verification | account-api.md §2.4 | impl | RD-72, RD-39 |
| POST /api/app/v1/account/password-reset-requests | account-api.md §2.5 | impl | RD-72 |
| POST /api/app/v1/account/sign-out | account-api.md §2.6 | impl | RD-39 |
| GET /api/app/v1/account/me/travel-profile | account-api.md §2.7 | impl | RD-73, RD-31 |
| PUT /api/app/v1/account/me/travel-profile | account-api.md §2.8 | impl | RD-73 |
| DELETE /api/app/v1/account/me | account-api.md §2.9 | impl | RD-74 |
| GET /api/app/v1/trip/destinations | trip-api.md §2.1 | impl | RD-31, RD-02 |
| POST /api/app/v1/trip/trips | trip-api.md §2.2 | impl | RD-31, RD-01 |
| GET /api/app/v1/trip/trips | trip-api.md §2.3 | impl | RD-01, RD-11, RD-06, RD-09, RD-25, RD-36 |
| GET /api/app/v1/trip/trips/{tripId} | trip-api.md §2.4 | impl | RD-11, RD-14, RD-16, RD-22, RD-31, RD-39, RD-61 |
| PATCH /api/app/v1/trip/trips/{tripId} | trip-api.md §2.5 | impl | RD-31, RD-64, RD-22, RD-58 |
| DELETE /api/app/v1/trip/trips/{tripId} | trip-api.md §2.6 | impl | RD-11 |
| GET /api/app/v1/place/destinations/{destinationId}/places | place-api.md §2.1 | impl (staging `mock`) | RD-18, RD-63, RD-06, RD-04, RD-02, RD-42, RD-50 |
| POST /api/app/v1/planner/trips/{tripId}/plan-jobs | itinerary-api.md §2.1 | impl | RD-01, RD-31, RD-61, RD-62, RD-63, RD-28 |
| GET /api/app/v1/planner/plan-jobs/{jobId} | itinerary-api.md §2.2 | impl | RD-61, RD-01, RD-05 |
| POST /api/app/v1/planner/plan-jobs/{jobId}/cancel | itinerary-api.md §2.3 | scaffold | RD-61 (chưa dùng, chờ DX-03) |
| GET /api/app/v1/planner/plan-jobs/{jobId}/options | itinerary-api.md §2.4 | impl | RD-62, RD-63 |
| POST /api/app/v1/planner/plan-jobs/{jobId}/options/{optionId}/report | itinerary-api.md §2.5 | impl | RD-62 |
| POST /api/app/v1/itinerary/trips/{tripId}/itinerary/selection | itinerary-api.md §2.6 | impl | RD-62 |
| GET /api/app/v1/itinerary/trips/{tripId}/itinerary | itinerary-api.md §2.7 | impl | RD-63, RD-64, RD-57, RD-58, RD-56, RD-66, RD-16, RD-15, RD-18, RD-06, RD-19, RD-50, RD-05, RD-39 |
| PUT /api/app/v1/itinerary/trips/{tripId}/itinerary/activities | itinerary-api.md §2.8 | impl | RD-63, RD-57, RD-18, RD-06, RD-09, RD-19, RD-25, RD-13, RD-28, RD-65, RD-66 |
| PATCH /api/app/v1/itinerary/trips/{tripId}/itinerary/activities/{activityId} | itinerary-api.md §2.9 | impl | RD-63, RD-57 |
| GET /api/app/v1/routing/trips/{tripId}/itinerary/map | route-api.md §2.1 | impl | RD-56, RD-15, RD-02, RD-39 |
| GET /api/app/v1/routing/destination-order | route-api.md §2.2 | impl | RD-31, RD-65 |

Phân loại 41 màn:
- Đủ endpoint (chỉ còn lệch field nhỏ hoặc câu hỏi mở): RD-56, RD-61, RD-62, RD-70, RD-71, RD-72, RD-73, RD-74 — 8 màn.
- Một phần (lõi có, phần mở rộng chưa có contract): RD-01, RD-06, RD-11, RD-15, RD-16, RD-18, RD-31, RD-39, RD-47, RD-57, RD-58, RD-63, RD-64, RD-66 — 14 màn.
- Chưa có contract cho phần chính: RD-02, RD-03, RD-04, RD-05, RD-08, RD-09, RD-10, RD-13, RD-14, RD-19, RD-22, RD-25, RD-28, RD-36, RD-42, RD-50, RD-54, RD-60, RD-65 — 19 màn.

#### 2. Contract mới cần, gom theo nhóm

| Nhóm | Contract đề xuất | Việc chính | Màn cần |
|---|---|---|---|
| Danh tính công khai | profile-api (hoặc CR account-api) | Tên, tên người dùng duy nhất, ảnh đại diện, giới thiệu, link mạng xã hội, hiện trên Google | RD-36, RD-08, RD-47, RD-04 |
| Quan hệ xã hội, kiểm duyệt | social-api + moderation-api | Theo dõi, chặn, bỏ chặn, báo cáo người, bài, bình luận, tin nhắn; lọc người bị chặn ở mọi domain | RD-08, RD-36, RD-47, RD-60, RD-09, RD-03, RD-04 |
| Bài và bảng tin | post-api / feed-api | Bài check-in, thích, lưu, ẩn, bình luận, trả lời, dịch, bảng tin ba tab | RD-50, RD-60, RD-09, RD-10, RD-36, RD-08, RD-14 |
| Ảnh | media-api | Upload bằng URL ký, xoá EXIF GPS, kích thước, kiểm duyệt; ảnh bìa, đại diện, check-in, kỷ niệm, hoá đơn | RD-11, RD-36, RD-50, RD-54, RD-42, RD-28 |
| Ảnh địa điểm, mở rộng địa điểm | CR place-api (B-06) | Ảnh có nguồn và giấy phép, GET theo id, địa chỉ, lọc theo vùng bản đồ, nơi gần, loại `tour`, thành phố ngoài 6 điểm đến | RD-06, RD-18, RD-62, RD-63, RD-57, RD-02, RD-04, RD-01 |
| Đã lưu | saved-api | Lưu nơi kèm ghi chú, lưu bài, lưu lịch trình, lưu sự kiện | RD-02, RD-06, RD-36, RD-25, RD-10 |
| Chia sẻ chuyến | share-api | Riêng tư, chỉ link, công khai; phần người xem thấy; đổi link; xem chuyến người khác; chép chuyến; nhờ AI chỉnh | RD-14, RD-10, RD-01 |
| Đi cùng nhau | collab-api + ADR quyền thành viên | Thành viên, vai trò, lời mời, mã, xin vào, duyệt, rời; bình chọn; nhật ký; sửa theo thao tác thay cho PUT cả lịch | RD-13, RD-05, RD-08, RD-03, RD-22, RD-39 |
| Trò chuyện | chat-api + ADR thời gian thực | Cuộc trò chuyện, tin, trả lời, thả tim, thu hồi, đính kèm nơi và bài, tắt thông báo, tìm tin, @La Cà | RD-03, RD-09, RD-16 |
| Thông báo | notification-api + ADR đẩy (FCM) | Hộp thông báo, đọc hết, loại thông báo, token thiết bị, nhắc 30 phút | RD-05, RD-39, RD-61 |
| Chi tiêu | expense-api | Khoản chi, nhóm, người trả, chia đều/theo phần/theo số tiền, ai đưa ai, đã đưa, cảnh báo 80% và 100%, ví | RD-22, RD-57, RD-50 |
| Đọc hoá đơn | CR expense-api (job đọc ảnh) + ADR nhà cung cấp | Job async đọc số tiền, mô tả, nhóm, ngày; mã thất bại | RD-54 |
| Trợ lý AI | assistant-api | Hỏi đáp có ngữ cảnh, gửi ảnh, đề xuất sửa lịch, lượt mỗi ngày, ghi nhớ và xoá từng điều, tách câu kể thành chuyến | RD-28, RD-47, RD-01, RD-31, RD-03 |
| Mở rộng lịch trình | CR itinerary-api | Hoạt động tự đặt không có `placeId`, dự phòng, ghi chú, ngân sách hoạt động, chặng tự nhập có giờ và qua đêm, đổi phương tiện từng chặng, đổi lựa chọn ăn/ở, dòng chi tiết chi phí, chép lịch trình, tối ưu (job), lý do phương án | RD-18, RD-57, RD-58, RD-63, RD-64, RD-65, RD-10, RD-25, RD-62 |
| Mở rộng chuyến | CR trip-api | Tên chuyến, ảnh bìa, lọc theo thời gian, ghi chú, việc cần làm, kỷ niệm | RD-11, RD-01, RD-31 |
| Trên đường đi | weather-api + CR itinerary-api + sửa ADR-E05 | Thời tiết theo giờ, nơi gần theo thời gian đi, cảnh báo trễ, gợi ý khi mưa | RD-66 |
| Nội dung ngoài | event-api, tour-api, search-api, contribution-api | Sự kiện, tour, tìm tổng hợp, đóng góp địa điểm, báo đóng cửa, đề xuất sửa | RD-25, RD-19, RD-04, RD-42, RD-06, RD-02 |
| Cài đặt | settings-api, feedback-api | Tiền tệ, loại thông báo, mã giới thiệu, góp ý và báo lỗi | RD-39 |
| Ngoại tuyến | ADR-AP + CR itinerary-api | Tải chuyến, hàng đợi thay đổi, gộp khi có mạng | RD-39 |
| Xoá tài khoản | CR account-api §2.9 | Thêm mọi domain mới vào bước xoá | RD-74 và mọi màn có dữ liệu mới |
| Không cần Backend | — | Xuất PDF, Word, visa dựng trên máy (thông tin hộ chiếu không gửi đi); xuất video dựng trên máy; hướng dẫn lần đầu | RD-16, RD-15, RD-70 |

#### 3. Rủi ro kỹ thuật lớn

- **Thời gian thực cho chat và cùng sửa.** Hệ hiện chỉ có REST + hỏi định kỳ 2 giây (ADR-E03 D5) và job trong tiến trình (ADR-E02). Chat, bình chọn, cùng sửa cần WebSocket hoặc SSE, giữ kết nối, xếp thứ tự tin, gửi lại khi rớt mạng. Lịch trình đang lưu bằng PUT cả lịch + `version`: hai người sửa hai ngày khác nhau vẫn `409`. Cần ADR mới: đổi sang thao tác theo từng hoạt động, quy tắc gộp, nhật ký. Mô hình quyền hiện tại (mọi dữ liệu lọc theo chủ, R-03) phải đổi cho cả trip, itinerary, route.
- **Xử lý ảnh và OCR hoá đơn.** Chưa có lưu trữ tệp, URL ký, giới hạn kích thước, kiểm duyệt nội dung. Ảnh có toạ độ trong EXIF là dữ liệu vị trí, phải xoá trước khi lưu. Ảnh địa điểm (B-06) còn vướng nguồn và giấy phép. OCR phải qua Backend, là job async, gửi ảnh có thể chứa tên, số thẻ cho nhà cung cấp ngoài ⇒ khai Data safety mới, chi phí theo lượt.
- **Xuất video và tệp.** Dựng video trên máy tốn pin, bộ nhớ, khác nhau theo máy; quay lại bản đồ Mapbox cần kiểm điều khoản. PDF, Word trên máy cần thư viện ngoài 02-tech-stack (hard rule #5). Dựng ở máy chủ thì phải gửi thông tin hộ chiếu lên — nên tránh.
- **Ngoại tuyến.** Rule 02 cấm CSDL cục bộ ở GĐ1; FL-22 là GĐ2. Cần cache mã hoá, hàng đợi thay đổi, gộp khi có mạng; với PUT cả lịch thì mọi sửa ngoại tuyến dễ `409`. Phụ thuộc ADR cùng sửa ở trên.
- **Vị trí.** ADR-E05 Decision 1 cấm xin quyền vị trí; RD-02, RD-47, RD-50, RD-66 cần. Tính thời gian đi từ vị trí hiện tại phải gửi toạ độ lên Backend, là dữ liệu cấm log và phải khai Data safety.
- **AI ngoài lập lịch.** Trợ lý, @La Cà, tách câu kể, chỉnh chuyến người khác, tối ưu, dịch bài, OCR đều là lời gọi AI mới. Mỗi cái cần khai dữ liệu gửi đi như itinerary-api §3.11, giới hạn lượt (OQ-16 chưa chốt), thời hạn nhà cung cấp giữ dữ liệu (OQ-27 chưa chốt), lọc nội dung.
- **Nội dung người dùng tạo (UGC).** Bảng tin, bình luận, chat cần báo cáo, chặn, xử lý báo cáo theo chính sách UGC của Google Play; mỗi domain mới phải vào bước xoá tài khoản.
- **Phạm vi dữ liệu.** Mockup cho thành phố bất kỳ, sự kiện, tour; contract và dữ liệu chỉ có 6 điểm đến (R-05). Mở rộng kéo theo nạp dữ liệu (ADR-E04), bảng chặng liên tỉnh, eval AI.
