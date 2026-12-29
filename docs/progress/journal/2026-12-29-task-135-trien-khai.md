# 2026-12-29 — TASK-135: danh sách trò chuyện RD-03, tìm, nhắn tin mới

- Sang yêu cầu "code và nối api cho RD-03". Phần nối bị chặn (B-27): kiểm 29/12, `/v3/api-docs` staging có 94 route trên 71 đường dẫn, không route nào cho trò chuyện; `travel-backend` `origin/main` `bd9ec40` cũng chưa có mã. Contract `chat.md` là bản nháp 0.1. Làm phần giao diện theo phiếu đã PASS, trên dữ liệu mẫu ở dev, staging; prod giữ màn chờ.
- Khác phiếu: TC-T135-25 ghi nút giữa đưa về Trang chủ "như Khám phá", nhưng từ 28/12 Khám phá dùng `AppTabBar` mở menu làm nhanh (Sang chốt 28/12). RD-03 theo `AppTabBar`, ca kiểm viết theo hướng đó.
- Phiếu không ghi, tự chọn: nút lùi lúc đang tìm thì về danh sách; người bị chặn trong nhóm thì tin chưa đọc của họ không tính; không đặt La Cà nổi vì đã có dòng La Cà.
- Ngoài mục 12 của phiếu: thêm `test/features/chat/chat_harness.dart`, sửa `test/app/tab_screens_quick_menu_test.dart` (mục Cộng đồng nay mở qua `openChats`).
- Sửa hai chỗ viết sai trong test sau commit `test(`: chuỗi tìm câu lỗi, mất mạng cho khớp chuỗi l10n có sẵn ("Không có kết nối mạng", "Đã có lỗi"); bấm nút lùi bằng `BackButton` vì `pageBack` tìm nhãn tiếng Anh. Khung test đổi cả bảng màu tối.
- Lỗi tìm thấy khi đọc lại mã: kéo tải lại lúc lần tải đầu chưa xong mà lỗi thì màn kẹt ở đang tải. Đã thêm ca tái hiện rồi sửa.
- Kiểm: `flutter analyze` sạch; test phần thay đổi 355 ca đạt (`test/features/chat` 57, `test/app` và `test/features/search` 152, `test/core/l10n`, `test/core/design_system`, thanh đáy, `home_*` 146), không chạy cả bộ và không đo coverage trên máy; build APK dev debug đạt với `--android-project-arg=kotlin.incremental=false` (pub cache khác ổ đĩa). Đã so ảnh dựng với `rd-03-tro-chuyen.png`. Chưa thử trên máy thật.
