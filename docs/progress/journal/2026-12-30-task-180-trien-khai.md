# TASK-180 — ảnh điểm đến từ máy chủ ở RD-31

- Cỡ L (luồng tạo chuyến đi), phiếu PASS `/task-review` lần 2, spec ghim `d6605b7`. Gọi backend thật, không thêm route, package.
- Làm: `Destination.photos`, `coverPhoto`; `destinationPhotosProvider` giữ ảnh theo phiên; `DestinationPhotoLoader` chỉ báo ảnh khi đã giải mã; nút ⓘ và tấm "Thông tin ảnh" chuyển từ RD-06 lên `core/shared/photos`. TASK-181, 182 dùng lại.
- Khác chữ của phiếu, FR-T180-2: RD-31 chỉ gọi lại lượt lỗi lúc mở khi đã có nơi hoặc là chuyến trên máy chủ. Chuyến trống chưa hiện ảnh; mở Chọn điểm đến tự gọi lại.
- Thêm so với phiếu: Chọn điểm đến nghe provider ảnh suốt lúc mở. Thiếu thì tìm không ra rồi xoá chữ lúc mất mạng làm gọi lại (đã gỡ thử, test đỏ).
- `build_runner` sinh lại cả DTO khác (chỉ khác xuống dòng): trả về bản cũ, chỉ giữ `destination_dto.*`.
- Build tại máy cần JDK 21, heap 3g và `kotlin.incremental=false` (pub cache ở ổ C, dự án ở ổ D); lần chạy lệnh gốc hỏng vì cache Kotlin.
