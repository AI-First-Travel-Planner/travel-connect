# 2026-12-30 — Thử ảnh đại diện trên staging (B-22)

- Ghi nhận: Sang chốt "thử ảnh đại diện trên staging đi". Không treo luật nào, không đổi mã app.
- App ở `8f6f9c56`, `specs/` ở `21e82b4`. Hai tài khoản thử mới (A, B), đã xoá bằng `DELETE /account/me` sau khi thử; đăng nhập lại bị từ chối.

## Ca của phiếu, chạy qua mã app

`flutter test --concurrency=1` với ba file `community_profile`, `media_upload`, `community_people` ở `test/staging/`, truyền `STAGING_ID_TOKEN` của A: 13 ca đạt.

- TC-T169-18: tải ảnh, đặt, bỏ hai lần, đặt lại ảnh cũ.
- TC-T151-13: `receipt` và `avatar` lên kho thật, tới `ready`.
- TC-T170-8: đạt, nhưng A đang không có ảnh nên chỉ so được `null` với `null`. Phần có ảnh kiểm ở mục dưới.
- TC-T167-13: bật, tắt Hồ sơ công khai.
- TC-T183-20: đạt với danh sách trống.

## Kiểm thêm, gọi thẳng API bằng hai tài khoản

19 mục, đều đúng `community-api.md` v0.2 §2.1 và `notification-api.md` v0.1.1:

- `url`, `thumbUrl` tải được, trả `image/jpeg`; gửi lại đúng ảnh đang dùng vẫn `200`.
- B mở trang của A (hồ sơ riêng tư) thấy ảnh của A; A đổi, hoàn tác, bỏ thì B thấy theo.
- Danh sách người theo dõi và thông báo "theo dõi" của A có ảnh của B.
- B chặn A: `avatar` là `null` ở trang của A và ở danh sách chặn.
- Mã lỗi: ảnh của người khác `404 MEDIA_NOT_FOUND`; sai `kind` `422 MEDIA_KIND_MISMATCH`; chưa tải xong `409 MEDIA_NOT_READY`; `mediaId` sai dạng `422 COMMON_VALIDATION_FAILED`.

## Chưa thử

- SP-35, SP-36 và bước nhìn ảnh người gửi ở SP-34 trên máy thật: chọn, chụp ảnh thật, chiều ảnh, mất mạng rồi Thử lại. B-22 giữ mở tới khi SP-35 đạt.
- Ảnh cũ còn đặt lại được trong 24 giờ: chỉ thử ngay sau khi đổi.
- Ảnh bị từ chối vì nội dung (`MEDIA_REJECTED`).
- B-37 còn chờ SP-33.

## Đóng B-22

- Ghi nhận: Sang chốt 30/12/2026 "SP-35 đạt rồi, đóng B-22 đi". Bản mới nhất đã gửi để thử là 1.0.0+26 (`4c0d9a96`); bản, máy và phiên bản Android đã dùng chưa ghi lại.
- Ghi nhận: Sang báo tiếp 30/12/2026 "SP-36 đạt rồi" (các bước ở `TEST_PLAN.md`).
- Ghi nhận: Sang báo tiếp 30/12/2026 "SP-34 đạt rồi", gồm bước nhìn ảnh người gửi (TASK-171) và số chưa đọc ở chuông (TASK-150).
- Chưa có kết quả: SP-41, SP-42. Các mục này không giữ B-22.
