# 28/12/2026 — Nối thông báo đẩy (đăng ký máy) và tải ảnh lên

## Yêu cầu
Sang: "noi api Thông báo đẩy (đăng ký thiết bị), tải ảnh lên".

## Đối chiếu trước khi chốt (28/12)
- Staging `/v3/api-docs`: có `PUT`, `DELETE /api/app/v1/notification/devices/{deviceId}`; `POST /media/uploads`, `POST /media/uploads/{mediaId}/complete`, `GET`, `DELETE /media/{mediaId}`.
- `travel-backend` origin/main `0334072`: Backend gửi FCM thật (`integrations/push/FcmPushSender.java`); kho ảnh Cloudinary (`integrations/media/CloudinaryMediaStorage.java`), bản mock khi thiếu khoá.
- Chưa schema nào trên staging nhận `mediaId` (không avatar, ảnh bìa, check-in, hoá đơn). Tải được ảnh nhưng chưa gắn vào đâu được.
- App: chưa có `firebase_messaging`, `flutter_secure_storage` (đã duyệt ở `docs/tech-stack-deps.md`, chưa ghim), `image_picker`. `docs/tech-stack-deps.md` ghi FCM, chọn ảnh, camera "Chờ ADR-AP".

## Quyết định
Ghi nhận: Sang chốt 28/12/2026 qua bảng hỏi trong phiên:
1. Thông báo đẩy dùng `firebase_messaging` **+ `flutter_local_notifications`** (hiện banner cả khi app đang mở).
2. Tải ảnh dùng `image_picker` + `flutter_image_compress` (bỏ EXIF/GPS trên máy, CQ-M02).
3. Tải ảnh **chỉ làm phần lõi dùng chung**, chưa gắn màn nào; màn đầu tiên gắn khi Backend có field nhận `mediaId` (B-22 avatar).
4. Phiên này viết ADR-AP-02 (FCM), ADR-AP-03 (chọn ảnh, bỏ EXIF) và phiếu; phiếu đẩy làm trước. Triển khai ở phiên riêng.

Luật bị treo: hard rule #5 (package) theo `00-authority` §C. Cùng lượt thêm package: ghim version, thêm dòng ở `docs/tech-stack-deps.md`, nêu license và tình trạng bảo trì. Hard rule #6 không treo: hai quyết định ghi thành ADR-AP-02, ADR-AP-03 ở `specs/afp-app/docs/specs/architecture.md` §6.

## Cỡ
Cỡ L (rule 11): thêm package, `AndroidManifest.xml` (quyền thông báo), Gradle, token FCM nhạy cảm, Data safety.

## Tách phiếu (Bước 0 của `/task-write`)
Đẩy có `flutter_local_notifications` vượt trần file và giờ (thêm desugaring Gradle, kênh, bấm thông báo); ảnh có 4 endpoint, vượt trần 3.
Ghi nhận: Sang chốt 28/12/2026 phương án ba phiếu:
- `CH-149-day` (1/2) **TASK-149** đăng ký máy nhận đẩy: `firebase_messaging`, ghim `flutter_secure_storage`, `deviceId` ở kho bảo mật, RD-05e/05f xin quyền, `PUT`/`DELETE /notification/devices/{deviceId}`, quyền `POST_NOTIFICATIONS`.
- `CH-149-day` (2/2) **TASK-150** hiện đẩy khi app đang mở, bấm thông báo mở RD-05: `flutter_local_notifications`, desugaring Gradle. `blocks` bởi 149.
- **TASK-151** lõi tải ảnh `lib/core/shared/media/`: `image_picker`, `flutter_image_compress`, `POST /media/uploads` → tải lên kho → `complete` → `GET` tới `ready`. `DELETE /media/{mediaId}` để cho phiếu màn đầu tiên dùng ảnh.

## Hai chỗ vướng khi đọc contract đã ký, và lời chốt
- `afp-ecosystem/api-contracts/notification-api.md` v0.1 (signed) §3.6: "App đang mở: không hiện thông báo hệ thống, chỉ gọi lại §2.4." Banner khi app đang mở (quyết định 1) trái dòng này; đổi contract không nới được bằng chốt tại chỗ (`00-authority` §D).
  Ghi nhận: Sang chốt 28/12/2026 **mở CR sửa §3.6, giữ banner**. TASK-150 phụ thuộc CR đó (contract), chưa triển khai tới khi CR ký và contract đổi.
- `ADR-E12` (FCM) đang `Proposed`; ADR ghi phải thử trên máy thật (≤4h) trước khi `Accepted` và sửa ADR-E10 mở `POST_NOTIFICATIONS`.
  Ghi nhận: Sang chốt 28/12/2026 **đổi ADR-E12 sang `Accepted` ngay trong PR spec này**, ghi rõ chưa thử trên máy thật (staging đã gửi FCM thật); sửa ADR-E10 cùng lúc. Ba bước thử của ADR-E12 chuyển thành ca máy thật ở TASK-149. Chạm >1 hệ ⇒ ghi `afp-ecosystem/progress/DECISIONS.md`.

## Chấm `/task-review` lần một (28/12/2026)
Cả ba phiếu BLOCKED:
- TASK-149: dep `file` hai chiều với 151 (mục N); thiếu AC-TK-12.2, 12.3 (TASK-102 dời sang "làm cùng FR-KP-77"); trên Android `firebase_messaging` không trả "chưa hỏi"; đăng xuất lỗi thì máy mất đẩy tới lần mở app sau. Đã sửa: dep một chiều (151 rebase sau 149), cờ `push.permissionAsked` để gửi đúng `unknown`, gọi `PUT` ngay khi đăng xuất lỗi (TC-T149-14, 15), ca redactor chuyển vào test repository.
- TASK-150: banner dựa vào §3.6 bản v0.1.1 chưa có (CR-017 chưa ký, mục J); dùng loại `chat.message.new` không có trong contract (mục D).
- TASK-151: §12 sẽ thành 25 file khi chốt cách thử máy thật (mục L). Đã sửa: gộp hàm quét vào `image_sanitizer.dart`, ca redactor chuyển vào test repository (23 file); chặn mọi khối `APP1` (cả XMP); thu nhỏ hai lượt cho đúng cạnh dài 2.048 px; dùng lại `JobPoller`; F-52 đổi thành F-57.

## Lời chốt sau lần chấm một
Ghi nhận: Sang chốt 28/12/2026 qua bảng hỏi trong phiên:
1. **Tách TASK-150**: TASK-150 chỉ giữ phần chạm thông báo FCM khi app ở nền hoặc đã tắt (gọi `notification-api.md` §2.2 rồi mở RD-05), không thêm package, không sửa Gradle. **TASK-152** (mới, `CH-149-day` 3/3) nhận banner khi app đang mở, kênh, biểu tượng đơn sắc, `flutter_local_notifications`, desugaring, quyền `VIBRATE`; chờ CR-017 ký.
2. Chạm thông báo mở RD-05 dù hộp thông báo còn dữ liệu mẫu; nối hộp thông báo (J8) ở phiếu sau.
3. AC-TK-12.2, 12.3 đi **phiếu riêng sau TASK-149** (ghi `JOBS` "cần viết phiếu"); AC-TK-12.2 còn chờ công tắc RD-39 (B-19).
4. **Duyệt Type B** cho `test/notifications_screen_test.dart:214` và `:226`: bỏ hộp xin quyền tự vẽ, fake seam trả `granted` hoặc `denied`, giữ các kỳ vọng còn lại. Luật bị treo: hard rule #3 theo `00-authority` §A (Sang nói ra).

TASK-151 §11 Q4 (10 MB tính trên byte sau làm sạch) chưa hỏi; phiếu giữ cách đang viết tới khi Sang đổi.

## Chấm `/task-review` lần hai, lần ba (28/12/2026)
- Lần hai: 149, 150, 151 NEEDS-FIX (không còn mục chặn); 152 BLOCKED vì CR-017. Đã sửa: 149 thêm AC-T149-9/10/11, kích hoạt (e), khoá `push.permissionAsked` ở §5b, ghi lời chốt Type B và J25; 150 mốc tính 1 giây theo `_Stage.home`, AC-T150-5; 151 lượt hai làm tròn xuống (TC-T151-17), `stopOn` gồm 401, rủi ro hạn 60 giây; 152 bỏ `body`, nguồn biểu tượng `ic_launcher_monochrome.png` (Nhi duyệt hình), ba ca test; CR-017 ghi cùng câu.
- Lần ba: **TASK-149 PASS · TASK-150 PASS · TASK-151 PASS · TASK-152 BLOCKED** (chỉ vì CR-017 chưa ký; PASS nếu CR-017 ký đúng bản nháp).
- Lời reviewer "TASK-145, 148 đã có mã ở main" là sai: trên main chỉ có commit `chore(specs)` ghim spec, chưa có `feat(`. Giữ hai phiếu trong danh sách đụng file.

## Duyệt spec
Ghi nhận: Sang duyệt 28/12/2026 ("duyệt, commit và mở hai PR"): bốn phiếu TASK-149 → 152 cùng ADR-E12, ADR-E10, ADR-AP-02, ADR-AP-03, CR-017, DECISIONS, SP-27. Commit `spec(` ở travel-spec, PR journal và dashboard ở travel-connect; ghim `specs/` sau khi PR spec merge.

## Đổi số lần hai (28/12/2026)
Lúc commit, travel-spec `main` đã có TASK-149 (hộp thông báo RD-05 nối staging) và TASK-150 (số chưa đọc ở chuông) qua PR #185.
Ghi nhận: Sang chốt 28/12/2026 qua bảng hỏi trong phiên:
1. Đổi số: phiếu đăng ký máy **149 → TASK-153**, phiếu chạm thông báo **150 → TASK-154**; giữ TASK-151 (ảnh), TASK-152 (banner). Chuỗi đổi thành `CH-153-day`: 153 (1/3), 154 (2/3), 152 (3/3). Mọi chỗ "TASK-149", "TASK-150" ở các mục trên của journal này là số cũ của phiếu đẩy.
2. TASK-154 dùng `NotificationRepository.markRead` của TASK-149 (hộp thông báo), không viết API riêng; bấm thông báo vẫn mở RD-05.

Kéo theo: TASK-152 gọi `unreadCountController.refresh()` của TASK-150 khi có đẩy lúc đang mở (CR-017 phương án A); TASK-153 khai đụng file với TASK-149 (`notifications_screen.dart`, test của nó) và TASK-150 (`app.dart`, `sign_out_test.dart`). Chạy lại `/task-review` cho 152, 153, 154.
- Chấm lại sau đổi số: **TASK-151 PASS · TASK-153 PASS · TASK-154 PASS** (sau khi sửa ba chỗ chữ) · **TASK-152 BLOCKED** chỉ vì CR-017 chưa ký. Ghi rõ ở TASK-154 §6: chuông không nhận `unreadCount` từ lần bấm, cập nhật khi TASK-150 gọi lại (chấp nhận).

## Phiếu J25: quyền thông báo ở RD-39 (TASK-155)
Sang yêu cầu 28/12/2026: "viết phiếu J25 quyền thông báo ở RD-39". Số trống kế tiếp là TASK-155. Kiểm 28/12: travel-spec `main` dừng ở TASK-150; PR mở chỉ có #186 (151–154) và #181 (backend).
PRD.md:252 (AC-TK-12.2) ghi "bật công tắc đầu tiên thì mới hỏi quyền". `rd-39-cai-dat.md:36` và `spikes/design/man-39.js:53-54` lại vẽ khối "Thông báo đang tắt" có nút "Bật thông báo", công tắc mờ và khoá. Hai nguồn vênh nhau.
Ghi nhận: Sang chốt 28/12/2026 qua bảng hỏi trong phiên:
1. **Gộp cả hai**: giữ khối và nút "Bật thông báo" như design, nhưng công tắc không khoá. Chưa từng xin quyền mà bật một công tắc thì hỏi quyền (đúng PRD, PRD thắng khi vênh), đồng thời vẫn lưu lên máy chủ. Đã bị từ chối thì không hỏi lại, công tắc vẫn lưu. Treo: chữ "mờ và khoá" ở `rd-39-cai-dat.md:36` (ghi ở TASK-155 §11).
2. Dòng "Thông báo" ở RD-39 ghi "Đang tắt" khi quyền khác `granted`, gồm cả lúc chưa từng hỏi (khớp design, prototype `on05`).
3. Android đã từ chối hẳn: xử lý như TASK-153. Vẫn gọi xin quyền; hộp không hiện thì kết quả là không cho phép, hiện snackbar "Lịch trình vẫn dùng được như thường". Không mở Cài đặt Android, không thêm mã native.
4. Phiếu nằm trong PR spec #186, commit `spec(TASK-155)` riêng, vì phiếu phụ thuộc TASK-153. Dòng J25 trên dashboard sửa ở PR #176.
- Chấm `/task-review TASK-155`: lần một NEEDS-FIX (thiếu vết hai dòng design `rd-39-cai-dat.md:102`, `rd-05-thong-bao.md:44`; ghi nhầm TASK-123 là chưa có mã; thiếu năm bộ test cũ ở TC-T155-13; hở biên thứ tự `PATCH` và hộp quyền; thiếu dep TASK-149). Lần hai NEEDS-FIX (câu văn trong §12 làm lệnh kiểm đụng file báo giả; chữ "đọc lỗi" ở §6; thứ tự snackbar). Lần ba **PASS**. Phiếu chờ TASK-153 merge rồi mới `/implement-task`.
- Ghi nhận: Sang chốt 28/12/2026 "PASS thì commit và thêm vào PR #186": commit `spec(TASK-155)` vào nhánh PR #186; J25 trên dashboard trỏ TASK-155.
- Ghi nhận: Sang chốt 28/12/2026 "sửa page spec RD-39 và RD-05 bằng commit design(rd-39)": commit `21b2277` vào nhánh PR #186. Bốn dòng đổi theo lời chốt 1: `rd-39-cai-dat.md:36` (công tắc bấm được, bật lần đầu khi chưa từng xin thì hỏi quyền, đã từ chối thì không hỏi lại), `rd-39-cai-dat.md:102`, `rd-05-thong-bao.md:44`, `rd-05-thong-bao.md:84` (hộp xin quyền mở khi bấm "Bật thông báo" hoặc khi bật công tắc lúc chưa từng xin). Ba dòng treo ở TASK-155 §11 Q1 hết treo. Prototype `man-39.js:54` còn vẽ công tắc khoá, chưa sửa.
- Ghi nhận: Sang chốt 28/12/2026 "sửa luôn prototype man-39.js": sửa cả hai bản chạy thử, `travel-spec` `afp-design/app/prototype/man-39.js` (commit `47450f9`, PR #186) và `spikes/design/man-39.js` (commit `6a2e81c`, PR này). Công tắc ở RD-39e không còn mờ, khoá; bật lần đầu lúc chưa từng hỏi thì mở hộp quyền `may05` một lần, đã từ chối thì không hỏi lại; bỏ `.dim39` ở `app.css`. Thử trên trình duyệt từ khung `?man=05e`: hộp mở khi bật công tắc, từ chối xong bật lại không hỏi nữa.
