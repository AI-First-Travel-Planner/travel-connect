# 2026-12-20 · TASK-004 · RD-11 Chuyến đi của tôi

## Quyết định về luồng hiện có

- Sang chốt: “Giữ một phiếu, bổ sung cầu nối AppState tạm thời để giữ luồng tạo, mở, sửa và xoá trong cả hai bản chạy (đề xuất).”
- RD-31 và luồng lên lịch hiện ghi vào `AppState`. Cầu nối giúp RD-11 thấy các thay đổi đó. Khi người dùng xác nhận xoá chuyến đã tạo trong phiên, các màn cùng đọc `AppState` cập nhật từ cùng nguồn.
- `main_dev.dart` dùng fixture cùng dữ liệu chuyến trong phiên. `main.dart` dùng dữ liệu trong phiên và giữ quy ước không đọc fixture của TASK-002.
- Phạm vi quyết định là một cầu nối trong app cho TASK-004. Contract, schema và dependency không đổi. Các cổng duyệt phiếu, kiểm thử và ảnh máy thật tiếp tục áp dụng.
- Phiếu nằm tại `travel-spec-task-002/afp-app/docs/specs/tasks/TASK-004.md`, trên nhánh `app/spec/master-plan-ui-mock`.

## Kết quả rà phiếu

`/task-review TASK-004` **PASS**. Bản phiếu chờ duyệt nội dung trước khi commit. Kiểm thử Flutter và ảnh máy thật là tiêu chí nghiệm thu ở lượt triển khai.

| Mục | Kết quả |
|---|---|
| A · Cấu trúc | PASS · Đủ 12 mục, kèm §5b về dữ liệu trong phiên |
| B · Truy vết | PASS · Dẫn PRD, USERFLOW, contract RD, nguồn mã và design ghim phiên bản |
| C · Phạm vi PRD | PASS · RD-11, RD-11b và RD-11f, các phần Trang chủ và Quản lý đầy đủ có ranh giới |
| D · Contract | PASS · Ba endpoint khớp bản nháp. Chênh lệch `updatedAt` ở dòng chờ duyệt được ghi ở §11 A11 để chốt trước khi tích hợp backend |
| E · Nghiệm thu | PASS · 11 tiêu chí EARS, có giữ luồng qua `AppState` |
| F · Ca kiểm thử | PASS · 9 ca, có hồi quy luồng cũ, phân trang, xoá đồng thời và hai entry point |
| G · Trạng thái UX | PASS · Đang tải, rỗng, lỗi, mất mạng |
| H · Lỗi | PASS · Mã lỗi theo tài liệu RD. Mã chung thiếu câu mẫu dùng envelope và hiển thị MSG-ERR |
| I · Ranh giới kỹ thuật | PASS · Cầu nối trong phiên theo quyết định của Sang, hợp đồng và schema giữ nguyên |
| J · Consumer | PASS · Repository giả hoạt động theo contract RD. Dữ liệu mẫu dạng file dành cho bản dev |
| K · Design | PASS · Đã đối chiếu trang RD-11 và hai export, ảnh máy thật nằm trong nghiệm thu thi công |
| L · Ngân sách | PASS · Ước tính 8 giờ, 24 tệp, 6 yêu cầu chức năng, 3 endpoint, một màn kèm hộp thoại |
| M · Đụng độ | PASS · `task-collision.sh` không báo tệp trùng trong nhóm Must còn lại, nguyên văn kết quả nằm cuối phiếu |
| N · Phụ thuộc | PASS · TASK-002 và TASK-003 là hai phiếu nền đi trước, không có vòng phụ thuộc |

## Triển khai

Sang chốt “duyệt và thực hiện”. Phiếu đã commit tại `f63c1a1`.

- `263965e` ghi kiểm thử trước. Hai tệp kiểm thử mới báo lỗi biên dịch do thiếu DTO, repository và `getEnvelope`.
- RD-11 dùng Riverpod và repository giả. Mã chuyến trong phiên ánh xạ sang UUIDv7 theo ID nguyên của AppState để giữ liên kết sau khi sửa. Các màn cũ vẫn mở đúng đối tượng đang lưu. Chuyến mẫu đủ ngày mở tóm tắt chỉ đọc.
- Fixture ngày 2/3 đặt `nextActivity.date` là 11/01/2027 cho chuyến từ 10/01 đến 12/01, theo TC-04 và mock §5. Ví dụ GET ở §2.1 ghi ngày 10/01.
- Khi chạy toàn bộ suite, hai ca trên ứng dụng tiếng Việt đã chuyển sang mô phỏng nút quay lại hệ thống. Ca chụp trạng thái tải xoá cache fixture trong môi trường test để tránh chờ Future gắn với đồng hồ giả của ca trước.
- Sang chốt “Cho phép cài bản dev, mở RD-11 và chụp các trạng thái, giữ dữ liệu hiện có.” Dùng điểm vào tạm trong `build/` để chuyển kịch bản trên thiết bị.

## Kiểm tra triển khai

- `flutter test --coverage --no-pub --concurrency=4` đạt 357/357. Coverage toàn hệ 91,6%, tạo chuyến 97,3%, hồ sơ và xoá tài khoản 92,8%.
- `flutter analyze --no-pub` sạch. Build APK dev debug thành công với cả `main.dart` và `main_dev.dart`. Quyền và phụ thuộc đạt qua `scripts/ci/check-android.sh devDebug`.
