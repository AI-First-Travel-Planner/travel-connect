# 31/12/2026 — Cài đặt (RD-39) rõ ràng hơn, dòng chưa có ghi "Sắp có"

Ghi nhận: Sang chốt "sua ui man cai dat cho anh dep clear ro rang cai nao backend chua lam thi hien sap co" → sửa giao diện RD-39, treo hard rule #1 (`00-authority` §A, cỡ S, không viết phiếu). Câu này thay quyết định 25/12 "Ẩn và ghi handoff" (TASK-103) ở màn RD-39: dòng chưa có hiện lại, mờ, kèm "Sắp có". Kỳ vọng test cũ trái câu chốt đổi theo (treo #3, §A, chỉ trong phạm vi này).

Cỡ S vì: Sang nêu tại chỗ, một màn có sẵn, không chạm contract, không có dấu hiệu L.

## Đối chiếu staging (`/v3/api-docs`, 31/12) và mã app

| Dòng | Staging | App trước việc này | Làm |
|---|---|---|---|
| Hồ sơ du lịch, Thông báo, Quyền riêng tư, Người đã chặn, Đăng xuất, Xoá tài khoản, hai văn bản pháp lý | Có | Đã nối | Giữ |
| Giao diện tối, Xem lại hướng dẫn | Không cần | Chạy trên máy | Giữ |
| Tiền tệ | Không có tỷ giá (OQ-09 còn mở) | Chọn được, báo "Giá hiện bằng…" nhưng không màn nào đổi số tiền | "Sắp có" |
| Tự động dịch bài viết | Không có | Bật được nhưng không có gì dịch | "Sắp có" |
| Dùng khi mất mạng | Không có, kho lưu chờ ADR-AP | Màn mô phỏng: tải, gửi, xung đột đều giả | "Sắp có" |
| Góp ý và báo lỗi | Không có | Đang ẩn | "Sắp có" |
| Đóng góp địa điểm (gồm Đóng góp của tôi) | Không có | Đang ẩn | "Sắp có", một dòng |
| Lời mời và yêu cầu (gộp một dòng) | **Có** `GET /trip/invitations`, `GET /trip/join-requests` | Chưa có màn, nối ở TASK-037 (PR #369) | Mở thẳng thẻ Lời mời ở RD-05 |
| Ngôn ngữ | Không cần | Chọn được 12 thứ tiếng nhưng app chỉ có tiếng Việt | Gỡ, theo AC-TK-11.3 (Sang chốt 15/12) |

## Đổi bố cục giữa chừng

Bản đầu theo bản xuất RD-39 (thẻ bo, bốn nhóm có tiêu đề, "Sắp có" tại chỗ): Sang chê "gon lai xau qua". Ghi nhận: Sang chốt "giong zalo" → danh sách phẳng kiểu màn Cài đặt của Zalo, treo rule 08 (đổi bố cục trước khi sửa design spec, `00-authority` §A). `specs/afp-design/app/pages/rd-39-cai-dat.md` cập nhật sau ở travel-spec.

Ghi nhận: Sang chốt "em bor casi xoa tai khoan vao quyen rieng tu giup anh" → bỏ dòng "Xoá tài khoản" ở Cài đặt, giữ dòng đã có ở Quyền riêng tư. Việc xoá vẫn làm được trong app (00-authority §D, Google Play), sâu thêm một lần chạm. Test đi qua lối cũ đổi đường, giữ kỳ vọng sau khi xoá.

## AC (EARS)

1. Khi mở Cài đặt, app hiện danh sách phẳng: thanh trên nền xanh (giao diện tối thì nền thẻ), hàng tràn hai mép cao 48dp, không tiêu đề nhóm, các nhóm cách nhau bằng một dải nền.
2. Mọi dòng dùng được đứng trước nhóm chưa có. Nhóm chưa có gồm Tiền tệ, Tự động dịch bài viết, Dùng khi mất mạng, Đóng góp địa điểm, Góp ý và báo lỗi: luôn mờ, bên phải ghi "Sắp có", không có mũi tên hay công tắc.
3. Khi chạm dòng "Sắp có", app không làm gì; trình đọc màn hình đọc "{tên dòng}, Sắp có" là nút đang tắt.
4. Cài đặt không có mục Ngôn ngữ (AC-TK-11.3).
5. "Đăng xuất" là nút xám dài ở cuối. "Xoá tài khoản" không nằm ở Cài đặt mà ở Quyền riêng tư (RD-47), mục "Văn bản và tài khoản".
6. Khi chạm "Lời mời và yêu cầu", app mở Thông báo (RD-05) ở thẻ Lời mời; quay lại thì về Cài đặt.
7. Ở bốn cỡ màn, chữ 130%, sáng và tối, màn không tràn; công tắc, mũi tên và "Sắp có" cùng một lề phải.

## Đổi kỳ vọng test (theo câu chốt trên)

- `test/settings_screen_test.dart`: bỏ ca chọn ngôn ngữ, tiền tệ, bật tự dịch; thêm ca "Sắp có", trình đọc màn hình, thứ tự, danh sách phẳng, thanh trên, không có Ngôn ngữ. Các ca Dùng khi mất mạng giữ kỳ vọng, tự mở màn vì Cài đặt không còn lối vào.
- `test/settings_row_alignment_test.dart`: bỏ hai ca của ô chọn mở tại chỗ; lề phải so công tắc, mũi tên, "Sắp có".
- `settings_legal_documents_test.dart` TC-09: chỉ còn mã giới thiệu là dòng phải vắng; bỏ ba tiêu đề nhóm.
- `settings_push_permission_test.dart`: chỉ đổi cách tìm hàng.
- `privacy_delete_test.dart`: ca đi từ Cài đặt bỏ bước xoá tài khoản; ca xoá từ Quyền riêng tư giữ nguyên.
- `test/app/sign_out_test.dart`, `phone_session_test.dart`, `bug_041_session_end_trip_reads_test.dart`: vào Quyền riêng tư trước khi bấm Xoá tài khoản, thêm dịch vụ vị trí giả vì màn đó đọc quyền vị trí. Kỳ vọng sau khi xoá không đổi.

## Dọn

- Xoá `sheets/settings_sheets.dart` và các chuỗi ngôn ngữ, tiền tệ không còn ai dùng; làm tiền tệ thật thì lấy lại từ lịch sử git. `LaunchStore` giữ nguyên (B-16).
- `OfflineScreen` còn trong mã nhưng không có lối vào từ Cài đặt; chờ ADR-AP của F-13.

## Còn lại

- Cập nhật page spec `rd-39-cai-dat.md` ở travel-spec.
- Màn con (Thông báo, Quyền riêng tư, Người đã chặn) vẫn thanh trên nền sáng, chưa theo kiểu mới.
- Năm dòng "Sắp có" phải có chức năng hoặc ẩn trước khi nộp Play (B-19).

## Kiểm

- `flutter test` 9 file ngoài `test/features/profile` có mở Cài đặt hoặc Quyền riêng tư, và cả `test/features/profile`: 621 ca xanh (chạy lại sau khi bỏ dòng Xoá tài khoản). Coverage chưa đo. Chưa thử trên máy thật.
- Ghi nhận: Sang chốt 31/12/2026 "CODE va PR luon cho anh khoi test local chi khi conflict thi moi sua thoi con lai anh test tren staging" và "mo PR man cai dat luon di em" → mở PR luôn, treo phần chạy test trên máy của rule 05. Sau khi gộp `main` chưa chạy lại 621 ca trên; `main` không sửa file mã hay test nào của nhánh này, chỉ trùng ba file sổ theo dõi.
- Ghi nhận: Sang chốt 31/12/2026 "#369 merge roi, noi loi moi vao cai dat di em" → AC 6. Thêm ca test mở thẻ Lời mời, bỏ dòng này khỏi danh sách "Sắp có" của test. Chỉ chạy `dart analyze`, chưa chạy các test này.
