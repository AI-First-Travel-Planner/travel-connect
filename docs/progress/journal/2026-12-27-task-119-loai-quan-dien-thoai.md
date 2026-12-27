# 27/12/2026 · TASK-119 RD-06 loại quán ăn và số điện thoại (F-58, CR-014 đợt 1)

## Việc
Viết phiếu FRS TASK-119: nối `Place.diningCategory` và `PlaceDetail.phone` (`place-api.md` v0.3, CASC-E-036) vào RD-06 đã làm ở TASK-114. Trước đó TASK-114 §11 A9 bỏ qua hai field này vì staging chưa có.

## Kiểm staging
OpenAPI staging (`/v3/api-docs`, 27/12):
- `PlaceResponse` có `diningCategory` và `coverPhoto`.
- `PlaceDetailResponse` có `phone` và `photos`.
- `PhotoResponse` có `url, width, height, author, license, licenseUrl, sourceUrl`.
- Có thêm route cộng đồng cho địa điểm: `review-summary`, `reviews`, `reviews/me`, `shared-trips`, `saved/places`.

Chưa gọi thử API, nên chưa biết dữ liệu staging đã điền giá trị cho các field này hay chưa.

## Số phiếu
App lấy TASK-119. Lý do: backend đã dùng TASK-115 đến 117 trên `travel-spec` main, và phiếu app gần nhất là TASK-118 (travel-spec PR #162).

## Contract
`travel-spec` main (`2947ca1`) đã có `place-api.md` v0.4 (CASC-E-037: `coverPhoto`, `photos`, `Photo`). Bản spec đang ghim (`e52db8f`) còn ở v0.3. Ảnh để phiếu riêng, vì contract buộc mở được `licenseUrl`, `sourceUrl`, mà việc đó cần `url_launcher` (B-23). Cột ACK của `afp-app` cho CASC-E-036 và 037 còn trống.

## Quyết định
Ghi nhận: Sang chốt mở phiếu nối `diningCategory` và `phone` vào RD-06 trước → làm TASK-119, ảnh để sau. Không treo luật nào.

Câu chốt nguyên văn (trả lời câu hỏi lúc viết phiếu, 27/12):
> mở phiếu nối diningCategory và phone vào RD-06 trước

> Nhãn theo loại (Đề xuất) — Nhà hàng/quán ăn ⇒ "Quán ăn" · cà phê ⇒ "Cà phê" · vỉa hè, xe đẩy ⇒ "Quán vỉa hè" · hải sản, ốc ⇒ "Hải sản" · kem, chè, trà sữa, nước ép ⇒ "Kem, chè, đồ uống" · bar ⇒ "Quán bar". Không rõ loại ⇒ "Ăn uống" như hiện nay. Biểu tượng đổi theo loại

> Chữ + nút chép (Đề xuất) — Dòng icon điện thoại, nhãn "Điện thoại", số nguyên dạng máy chủ trả, nút chép (Clipboard có sẵn trong Flutter, không thêm package), snackbar "Đã chép số điện thoại". Phiếu url_launcher sau thêm bấm gọi

> Dùng luật này (Đề xuất) — Di động +84 + 9 số: "+84 912 345 678" · Cố định Hà Nội/TP.HCM (+84 24, +84 28): "+84 24 1234 5678" · Cố định tỉnh khác (+84 2xx): "+84 236 382 1234" · Tổng đài 8 số: "1900 1234" · Tổng đài 10 số: "1800 123 456"

Có hai câu trả lời trái nhau về cách hiện số: câu đầu chọn "Nhóm số cho dễ đọc", còn lựa chọn dòng điện thoại ghi "số nguyên dạng máy chủ trả". Câu chốt sau cùng là dùng luật nhóm số, nên phiếu hiện số đã nhóm và nút sao chép chép chuỗi gốc.

Dòng điện thoại chưa có bố cục trong page spec RD-06 ("bố cục chưa vẽ"). Câu chốt trên là căn cứ để dựng dòng này theo kiểu dòng sẵn có của bảng (rule 08 luật 1).

Chữ theo đúng câu chốt: nút "Chép số điện thoại", snackbar "Đã chép số điện thoại", cùng cách với "Chép link" ở RD-14 (TASK-119 §11 A4).

## Review phiếu
- `/task-review` vòng 1: NEEDS-FIX. Lỗi chặn: phiếu đòi nhãn loại trên thẻ nơi gần, nhưng page spec không có nhãn này (`nearby_place_strip.dart` chỉ đổi biểu tượng); `Complexity` S lệch với quy trình cỡ L. Lệch nhẹ: cách cắt khoảng trắng của `phone`, thiếu ca biên nhóm số, chữ "chép", TASK-086 chưa lên `main`, trích sai mục CR-014, gộp ngữ nghĩa dòng điện thoại. Đã sửa cả hai lỗi chặn và mọi lệch nhẹ.
- Vòng 2: PASS. Một lệch nhẹ (chữ trình đọc ở §4 lệch với TC-T119-12) đã sửa cùng lượt.

## Cỡ
Phiếu ra 15 file, vượt trần 12 file của cỡ M, nên đi quy trình cỡ L (rule 11, cùng cách tính với TASK-114). Không có dấu hiệu L khác: không thêm package, không chạm manifest, không chạm contract.

## Trạng thái
Sang duyệt 27/12. Commit `spec(TASK-119)` `e959b7f` trên nhánh `app/spec/task-119` của `travel-spec`, PR #163.

Ghi nhận: Sang chốt ACK CASC-E-036 trong cùng PR spec. Câu chốt nguyên văn:
> duyệt, commit và mở PR, ACK luôn CASC-E-036

ACK ghi ở `afp-ecosystem/progress/CASCADE-ALERTS.md`, commit `docs(ecosystem)` `882e977`. CASC-E-037 (ảnh) chưa ACK, sẽ ACK khi viết phiếu ảnh. Không treo luật nào.

Sang chốt 27/12 "merge #163 giúp tôi rồi ghim spec". PR #163 đã merge, commit `c3098d2`. Ghim submodule `specs/` ở `c3098d2` trong commit `18c7708`, nhánh `app/docs/task-119-ghim-spec` (PR ghim spec). Lần ghim này kéo theo `place-api.md` v0.4.

Bước sau: `/implement-task TASK-119` ở phiên riêng, sau khi PR ghim spec merge.

## Triển khai (`/implement-task`, nhánh `app/feat/task-119`)
- Test đỏ trước (`395c6b7`): cả bốn file test không nạp được vì thiếu `DiningCategory`, `PlaceDetail.phone`, `formatPlacePhone`.
- Code: `DiningCategory` + `phone` ở domain, DTO, mapper (lạ hoặc sai `type` ⇒ `null`; `phone` cắt khoảng trắng); `formatPlacePhone` theo §6.2; nhãn và biểu tượng sáu loại; dòng "Điện thoại" kèm nút chép (`MergeSemantics` quanh chữ, nút đứng riêng); sáu hằng `AppIcons` mới; ba khoá ARB mới cùng nhánh `placeDetailKind`.
- Mã sinh: `build_runner` đụng thêm 40 file ngoài phiếu chỉ vì khác đầu dòng, đã không đưa vào commit. Chỉ giữ `place_dto.*` và `l10n/gen`.
- Kiểm: `flutter test test/features/place` 73/73 (50 ca TASK-114 giữ nguyên giá trị kỳ vọng, 23 ca mới) · `flutter analyze` sạch.
- Quyết định khi code: `diningCategory` ở nơi không phải `dining` (sai contract) bị bỏ qua, theo `type` (§6.1). Không chạm manifest, không thêm package.
- Review: APPROVE, không blocker. Sau review chỉnh `place_dto.g.dart` về 120 cột như bản cũ (diff còn 4 dòng). Giữ `semanticLabel` của icon chép vì thiếu nó thì nút không có nhãn đọc riêng (TC-T119-12).
- Còn đỏ có sẵn ở `main`, ngoài phiếu: `test/core/debug_log/debug_log_kit_test.dart` (PR #127 đổi mặc định "Cả app" mà chưa sửa test này). Cần phiếu `fix(BUG-NNN)` riêng.
