# 30/12/2026 — Xin quyền máy ảnh và quyền đọc ảnh

## Yêu cầu
Sang: "khi upload ảnh hoặc khi mở camera thì phải xin quyền".

## Hiện trạng (`main` `492387da`)
- App không khai và không xin quyền máy ảnh, đọc ảnh. ADR-AP-03 (Sang chốt 28/12) chọn Photo Picker và ứng dụng máy ảnh của Android vì hai đường này không cần quyền.
- Nơi duy nhất đang dùng: tấm "Ảnh đại diện" ở RD-36 (TASK-169), qua `lib/core/media/image_source_client.dart`.
- `image_picker_android` 0.8.13+26: manifest có `CAMERA` thì plugin tự xin quyền khi chụp, bị từ chối trả `camera_access_denied` (`ImagePickerDelegate.java:547`, `:679`). Plugin không tự xin quyền đọc ảnh khi chọn từ thư viện.

## Lời chốt
Ghi nhận: Sang chốt 30/12/2026 qua bảng hỏi trong phiên: **"Xin cả máy ảnh và thư viện"**. Phương án đề xuất là chỉ xin quyền máy ảnh; Sang chọn khác sau khi đã nêu rủi ro dưới đây.

Ghi nhận: Sang chốt tiếp 30/12/2026: đã cho quyền đọc ảnh thì hiện **lưới ảnh ngay trong app**; từ chối thì mở trình chọn ảnh của Android. Cần package đọc thư viện ảnh (ứng viên `photo_manager`), chưa ghim: Sang gật sau khi có license và tình trạng bảo trì (`00-authority` §C).

Luật bị treo: chưa có. Hard rule #6 không nới (`00-authority` §D): phải sửa ADR-AP-03 trước khi code.

## Rủi ro đã nêu khi chốt
- Google Play chỉ cho khai `READ_MEDIA_IMAGES` khi trình chọn ảnh của hệ thống không đủ dùng; app sai chính sách có thể bị gỡ (https://support.google.com/googleplay/android-developer/answer/14115180, đọc 30/12/2026). Trang này không nói tới quyền `CAMERA`.
- Khai `CAMERA` rồi thì người từ chối không chụp được trong app; trước đó ai cũng chụp được.

## Cỡ
Cỡ L (rule 11): `AndroidManifest.xml`, quyền máy, Data safety, sửa ADR.

## Package đọc thư viện ảnh (đọc pub.dev 30/12/2026, chưa ghim)
| Package | Bản | License | Bảo trì | Nhận xét |
|---|---|---|---|---|
| `photo_manager` (đề xuất) | 3.13.0 | Apache-2.0 | fluttercandies, vừa phát hành | Chỉ đọc ảnh, giao diện tự vẽ; xin riêng quyền ảnh từ 3.10.0; hỗ trợ mức "chỉ vài ảnh" của Android 14 (`presentLimited`) |
| `wechat_assets_picker` | 10.1.3 | Apache-2.0 | 5 tháng trước | Cả màn chọn kiểu WeChat, kéo theo `photo_manager`; khó theo design |
| `photo_gallery` | 2.2.1 | BSD-3-Clause | 2 năm trước, chưa xác minh nhà phát hành | Không nói tới Android 14 |

Khi ghim: đọc LICENSE trong pub cache, kiểm phiên bản Glide kéo theo, soi manifest gộp.

## Mockup, chờ duyệt
`spikes/design/rd-36-quyen-anh.html`. Đề xuất đi kèm:
- Giải thích trước hộp của Android, chỉ khi chưa có quyền.
- Từ chối máy ảnh: câu báo dưới ảnh, nút "Mở Cài đặt". Từ chối xem ảnh: mở trình chọn ảnh của Android, lần sau không hỏi lại.
- Android 14 cho xem vài ảnh: lưới chỉ có ảnh đó, nút "Chọn thêm".

## Tách phiếu, chờ duyệt
1. Quyền máy ảnh: `CAMERA`, giải thích, xử lý từ chối. Không thêm package.
2. Quyền xem ảnh và lưới ảnh: `photo_manager`, `READ_MEDIA_IMAGES`, `READ_MEDIA_VISUAL_USER_SELECTED`, `READ_EXTERNAL_STORAGE` tới Android 12. Sau phiếu 1.

## Duyệt
Ghi nhận: Sang duyệt 30/12/2026 ("duyệt, sửa ADR-AP-03 và viết hai phiếu"): mockup `rd-36-quyen-anh.html`, package `photo_manager`, tách hai phiếu. Luật bị treo: hard rule #5 cho `photo_manager` (`00-authority` §C); ghim bản và đọc license khi triển khai phiếu 2.

## Phiếu và kết quả chấm (30/12/2026)
- Chain `CH-177-quyen-anh`: TASK-177 quyền máy ảnh (21 file), TASK-178 quyền xem ảnh và lưới ảnh (24 file, sát trần). Số 175 để cho email liên hệ.
- Sửa cùng lúc: ADR-AP-03, ADR-E10 (danh sách quyền), DECISIONS, TEST_PLAN (SP-35, thêm SP-41, SP-42), RELEASE-GOOGLE-PLAY, page spec RD-36.
- `/task-review` độc lập: TASK-177 lượt hai PASS. TASK-178 hai lượt NEEDS-FIX, đã sửa đúng cách người chấm nêu là đủ PASS, không chấm lượt ba.
- Phát hiện khi chấm: `photo_manager` không tự sắp thứ tự ảnh; `FilterOptionGroup` bỏ mất ảnh chưa ghi kích thước; `check-android.sh` bỏ sót thẻ quyền viết nhiều dòng (sửa ở TASK-178).
- Trùng file: `task-collision.sh` khớp trường Parallel của hai phiếu.
- Mở B-40: khai quyền ảnh trên Play Console trước khi bản có TASK-178 lên Play.
- Đổi số trước khi commit: hai phiếu soạn và chấm dưới số 176, 177; số 176 vừa được phiếu khác dùng trên `main`, nên thành 177, 178. Nội dung không đổi, trường Parallel tính lại theo `main` mới (TASK-172 đã vào main).

Ghi nhận: Sang duyệt 30/12/2026 ("duyệt, commit và mở hai PR"): hai phiếu, phần sửa ADR-AP-03 và ADR-E10. Hai PR: travel-spec trước, travel-connect ghim `specs/` sau khi PR spec merge.

30/12/2026: travel-spec #242 đã merge, ghim `specs/` từ `d05db75` lên `bd883f8`. `build.mjs --check` mã 0.

## Chấm TASK-178 lượt ba (30/12/2026)
- NEEDS-FIX, không có lỗi chặn: phiếu ghi ảnh nhỏ "chỉ ở bộ nhớ", thực tế `photo_manager` lưu tạm trong cache của app. Kèm ba góp ý nhỏ về ca kiểm và chạm đúp.
- Sang yêu cầu sửa cả bốn điểm: travel-spec #243, đã merge. Người chấm ghi sửa đúng cách đã nêu là đủ PASS, không chấm lại.
- Ghim `specs/` từ `bd883f8` lên `b3bde0d`.
- Khi code TASK-178: phiếu đang đúng trần 24 file, phải sửa thêm file (vd `proguard-rules.pro`) thì dừng, báo Sang.
