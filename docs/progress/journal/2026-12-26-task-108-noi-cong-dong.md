# 2026-12-26 — TASK-108 đến TASK-113 · Nối backend staging cho Cộng đồng (viết phiếu)

- Vì sao: bốn màn RD-60, RD-09, RD-08, RD-10 đang dùng `MockCommunityRepository` ở mọi bản, kể cả prod (BLOCKERS B-17, chặn phát hành Google Play).
- Đối chiếu OpenAPI staging `/v3/api-docs` ngày 26/12: có đủ route cho bảng tin `for_you`, `following`, thích, lưu chuyến, bình luận, hồ sơ, theo dõi, ẩn, chặn, báo cáo, xem và chép chuyến chia sẻ.
- Một phiếu cho cả bốn màn thì vượt ngân sách của `/task-write` (khoảng 17 route; trần là 3 endpoint, 2 màn), nên tách thành chuỗi `CH-108-noi-cong-dong`.

## Sang chốt 26/12

Ghi nhận: Sang chốt cả bốn câu theo đề xuất. Không treo luật nào.

- Chuỗi 6 phiếu: TASK-108 nền (DTO, mapper dùng chung, tách cổng bình luận) → TASK-109 bảng tin, thích, lưu (RD-60) · TASK-110 bình luận (RD-09) · TASK-111 hồ sơ người khác, theo dõi (RD-08) · TASK-112 ẩn, chặn, báo cáo · TASK-113 chuyến chia sẻ, chép (RD-10).
- TASK-108 tách 5 hàm bình luận khỏi `FeedRepository` sang `CommentRepository` riêng, để 109 và 110 mỗi phiếu viết một lớp `Remote…`.
- RD-10: `SharedTripResponse.itinerary` trên staging chỉ có `placeId` (contract ghi `place {name, type}`) → app tra `GET /place/places/{placeId}` cho từng nơi khác nhau, lỗi từng nơi thì hiện "chưa xác định"; ghi thêm vào handoff để backend trả kèm tên.
- Phần staging chưa có: theo bảng "App hiện khi thiếu" của `cr-drafts/HANDOFF-backend-cong-dong.md` (ẩn mục không có dữ liệu; nút có sẵn thì báo "Tính năng này sẽ có ở bản sau.").

## Sang chốt 26/12 · Bình luận và `community-api.md` §1.3

- Dữ kiện: §1.3 ghi bình luận và mức `public` chỉ mở cho người dùng khi đã có contract quản trị (hàng chờ báo cáo, xử lý; AD-02, AD-03). Ngày 26/12 chưa có contract quản trị, OpenAPI staging chưa có route quản trị.
- Ghi nhận: Sang chốt "MỞ CẢ 3" → TASK-110 mở đọc, viết, xoá, thích bình luận ở cả ba bản dev, staging, prod.
- Luật contract (hard rule #6, rule 09) thuộc `00-authority` §D, không treo tại chỗ. Vì vậy phần mã làm theo lời chốt, còn bản prod chỉ được nộp Google Play khi đã có CR sửa §1.3 hoặc đã có contract quản trị. Ghi ở TASK-110 §11 và BLOCKERS B-17.

## Chấm phiếu lần 1 (26/12)

- Ba lượt chấm độc lập: TASK-108 BLOCKED (đọc `activities[].id` ngoài contract; tách `SafetyRepository` chưa có lời chốt), TASK-112 BLOCKED (4 route vượt trần), 109, 110, 111, 113 NEEDS-FIX.
- Sửa lại cho đúng: interface có 4 hàm bình luận, không phải 5 như câu hỏi trước ghi.

## Sang chốt 26/12 · sau lần chấm 1

Ghi nhận: Sang chốt cả bốn câu theo đề xuất.

- TASK-108 tách thêm `SafetyRepository` (ẩn bài, ẩn người, chặn, báo cáo) khỏi `PeopleRepository`, để 111 và 112 mỗi phiếu một lớp `Remote…`.
- TASK-112 giữ 4 route (`hidden-posts`, `hidden-authors`, `blocks`, `reports`). **Treo trần 3 endpoint của `/task-write` cho riêng TASK-112**; phiếu đi cỡ L.
- RD-10 chép xong thì mở chuyến ngay, theo design RD-10g; đã chép trước (`isNew = false`) thì mở chuyến cũ, không báo "đã chép". **Sang phán Type B, treo hard rule #3** cho đúng hai giá trị kỳ vọng `navigator.calls == ['my-trip:copy-t1']` ở `test/features/shared_trip/use_trip_sheets_test.dart:104` và `:143` (TC-T093-4 và ca "chép xong mà tải lại lỗi"). TASK-113 đi cỡ L.
- Thứ tự merge: TASK-110 đến 113 code song song nhưng chỉ merge sau TASK-109 (phụ thuộc `data`). Tới khi xong chuỗi, `main` có thể lẫn phần thật và phần mẫu; chưa phát hành nên chấp nhận.

## Chấm phiếu lần 2 (26/12)

- Ba lượt chấm độc lập: TASK-110 PASS; 108, 109, 111, 112 NEEDS-FIX; 113 BLOCKED (TC-12 dùng `scope=` thay cho `tab=` ở `GET /community/feed`).
- Lỗi chung đáng nhớ: override ở scope con không có tác dụng với provider không khai `dependencies` (`communityInteractionsProvider`, `feedControllerProvider`); phải override cả provider mà màn watch (mẫu `test/trip_create_widget_test.dart:76–90`).

## Sang chốt 26/12 · sau lần chấm 2

Ghi nhận: Sang chốt "làm tiếp, ẩn thẻ Check-in" → TASK-111 bỏ thẻ "Check-in N" khỏi RD-08 (staging chưa có bài check-in của một người; bảng handoff ghi "Ẩn mục"), treo hard rule #3.

- Ca bị đổi giá trị kỳ vọng (Type B) — ghi đích danh ở TASK-111 §11 A7:
  - `test/features/people/person_screen_test.dart` ca "FR-T092-3: ba thẻ…" (dòng 106–108: chạm "Check-in 2").
  - Cùng file, ca "bài đã ẩn riêng lẻ không hiện…" (dòng 130: `Check-in 1`).
  - `test/features/people/person_sheets_test.dart` ca "mở trang người đang bị chặn…" (dòng 145: `Check-in 2`).
- Hai ca sau cùng hệ quả với ca đầu (kiểm nhãn của thẻ đã ẩn). Phiếu nêu rõ để Sang soát khi duyệt phiếu; ca nào khác đỏ thì dừng, báo Sang.

## Chấm phiếu lần 3 (26/12)

- 108, 110, 112, 113 PASS. 109 PASS sau khi đổi `overrideWith` sang `overrideWith2` (riverpod 3.5.0, family). 111 PASS sau khi sửa mã `COMMUNITY_FOLLOW_BLOCKED` (không có trong contract) thành `COMMUNITY_BLOCKED`, đổi header sang cỡ L, ghi lệch page spec RD-08 có chủ ý.
- 113 nit đã sửa: câu chung dưới biểu mẫu dùng `communityFailureText`, giữ câu cũ của hai ca `use_trip_sheets_test.dart:200`, `:221`.
- Chờ Sang duyệt sáu phiếu và hai bảng Type B (111 §11 A7, 113 §11 A5) trước khi commit `spec(` và mở PR travel-spec.

## Sang duyệt 26/12

Ghi nhận: Sang chốt "duyệt, commit và mở PR travel-spec" → duyệt sáu phiếu TASK-108→113, hai bảng Type B (111 §11 A7 gồm cả dòng 130 và `person_sheets_test.dart:145`; 113 §11 A5) và dòng "Mời vào chuyến" của handoff; commit `spec(` từng phiếu trên nhánh `app/spec/task-108-113`, mở PR travel-spec.

## Ghim spec (26/12)

- PR travel-spec #158 đã merge (`f7945f2`). travel-connect ghim `specs/` ở `f7945f2` cho TASK-108→113; lần ghim này kéo theo PR spec #153–156 (ADR-E05 Vietmap, TASK-031) đã merge trước đó.
