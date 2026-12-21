# 2026-12-20 · Nhận diện ứng dụng Travel Connect

Ghi nhận yêu cầu nguyên văn “tôi muốn tạo logo và tên Travel Connect cho app”. Áp dụng quy trình L4 theo `08-design-spec.md` và ghi tiêu chí nghiệm thu trước khi sửa mã theo `00-authority.md` §A (ngoại lệ cho hard rule #1).

Tên **Travel Connect** và logo đầu **La Cà** theo [DESIGN.md](../../../DESIGN.md#brand-và-mascot-la-cà) và [quyết định ngày 15/12](2026-12-15-logo-la-ca.md). Tên cũng khớp [MASTER.md](../../../specs/afp-design/app/MASTER.md). Nguồn ảnh tại `spikes/design/brand/logo/` gồm `app-icon`, `adaptive-foreground.svg` và `mark-mono.svg`. Phạm vi gồm nhãn và biểu tượng launcher Android, tên và biểu tượng web. Tiêu đề `MaterialApp` đã là **Travel Connect**.

## Tiêu chí nghiệm thu

- **AC1.** Khi launcher Android lấy nhãn ứng dụng, hệ thống cung cấp đúng tên **Travel Connect** cho các biến thể `dev`, `staging` và `prod`.
- **AC2.** Khi launcher Android dùng PNG dự phòng, ứng dụng hiển thị đầu La Cà ở đủ năm mật độ hiện có. Khi launcher dùng adaptive icon, ứng dụng cung cấp lớp nền và lớp đầu La Cà, với nét nhận diện nhìn rõ dưới mặt nạ tròn và bo góc.
- **AC3.** Khi launcher hỗ trợ themed icon và người dùng bật tùy chọn này, ứng dụng cung cấp phiên bản đầu La Cà đơn sắc từ `mark-mono.svg`.
- **AC4.** Khi mở web hoặc tạo lối tắt từ web, ứng dụng cung cấp tên **Travel Connect** trong tiêu đề tab, metadata cho lối tắt Apple và cả `name` lẫn `short_name` của web manifest.
- **AC5.** Khi trình duyệt tải favicon hoặc biểu tượng cài đặt, web cung cấp đầu La Cà ở các tệp được khai báo, gồm favicon, biểu tượng 192×192 và 512×512, và hai bản maskable cùng kích thước. Các bản maskable giữ nét nhận diện khi bị cắt theo mặt nạ của trình duyệt.

## Review đặc tả

**PASS** · Có mẫu nhận diện đã duyệt và đủ tài nguyên nguồn. Thay đổi tại tài nguyên Android và metadata/ảnh web thuộc L4. Đối chiếu PRD, USERFLOW và phạm vi contract cho thấy hạng mục chỉ cần tài nguyên cục bộ. Phạm vi triển khai giới hạn ở tên hiển thị và biểu tượng. Kiểm XML, JSON, kích thước PNG và tham chiếu tài nguyên, sau đó đối chiếu hình dưới mặt nạ. Dùng bản build cục bộ để kiểm launcher và trình duyệt khi môi trường hỗ trợ.
