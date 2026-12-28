# 26/12/2026 — Thử bản đồ Vietmap thay Mapbox (RD-56)

- Ghi nhận: Sang chốt "xài vietmap thử đi" → làm bản thử có nhãn ở `spikes/vietmap`, treo #5 cho riêng bản thử. ADR-E05 mục 1, 2 và TASK-031 chưa đổi; đổi thật phải qua ADR (`00-authority` §D).
- Ghi nhận: Sang chốt "dung vietmap" (sau khi xem kết quả bản thử) → App hiển thị bản đồ bằng Vietmap thay Mapbox; làm bản sửa ADR-E05 (PR travel-spec, nhánh `ecosystem/spec/adr-e05-vietmap`) rồi viết lại TASK-031; treo #5 cho gói `vietmap_flutter_gl`. Chưa merge ADR thì chưa đổi mã app. Dòng đã thêm vào DECISIONS 26/12/2026.
- Gói: `vietmap_flutter_gl` 4.1.3 (04/12/2026, BSD-3-Clause, nhà phát hành `maps.vietmap.vn`), SDK Android 4.1.1 tải từ JitPack. Phụ thuộc hai gói còn là bản `pre`.

## Số đo (app rỗng, Flutter 3.47.9, AGP 9.1.0, Gradle 9.3.1, minSdk 26)

| Mục | Vietmap | Mapbox (TASK-031 K1, trong app thật) |
|---|---|---|
| Dung lượng thêm, arm64 release | +10.660.143 byte (15.058.932 → 25.719.075) | +22.701.520 byte |
| Build release | Được, sau khi thêm 3 luật `-dontwarn` cho OkHttp | Được |
| Quyền SDK tự thêm | `ACCESS_FINE_LOCATION`, `ACCESS_COARSE_LOCATION`, `ACCESS_WIFI_STATE` | `ACCESS_WIFI_STATE` |
| Manifest gộp sau khi gỡ | Chỉ `INTERNET`, `ACCESS_NETWORK_STATE`, quyền nội bộ của app | Như vậy |
| OpenGL ES bắt buộc | 2.0 | 3.0 |
| Căn trang 16 KB (arm64, x86_64) | Đạt | Chưa đo |
| Telemetry | Hàm bật/tắt trong plugin là hàm rỗng; không thấy lớp telemetry theo tên. Chưa bắt gói tin để xác nhận | Bật sẵn, phải tắt bằng API nội bộ |

## Điểm yếu đã thấy
- Plugin không có callback báo lỗi tải bản đồ; app phải tự đặt giờ chờ.
- Khoá sai: `style.json` vẫn trả 200, ô bản đồ trả 401. SDK báo "nạp xong", ghim và tuyến vẫn vẽ trên nền trống, app không nhận được lỗi. AC-12 của TASK-031 không làm được bằng tín hiệu của SDK.
- Flutter cảnh báo: plugin còn áp Kotlin Gradle Plugin, bản Flutter sau này sẽ không build được nếu plugin chưa chuyển đổi.
- Khoá nằm trong URL của kiểu bản đồ và ô bản đồ; SDK ghi URL kèm khoá ra logcat, cả ở bản release.

## Chạy với khoá `public tile` thật (giả lập x86_64, 2 GB RAM)
- Nền bản đồ thật hiện đúng khu Hồ Gươm → Lăng Bác: đường, hồ, bệnh viện, ga; ghim 2, 3, tuyến xanh và logo Vietmap hiện. 12 ô bản đồ trả 200, không có 401/403.
- Kiểu bản đồ nạp xong sau 13,8 giây; giờ chờ 12 giây của bản thử đã báo lỗi trước 2 giây rồi tự gỡ khi nạp xong (đúng AC-16 của TASK-031). Giả lập quá tải, số giây không dùng để so tốc độ.
- Kiểu mặc định hiện rất nhiều điểm bệnh viện đè lên nền; kiểu `lm` (Light) chưa thử.
- Ảnh chụp bị hộp thoại ANR của Pixel Launcher che và làm tối: giả lập treo, mọi thao tác chạm đều không tới app.
- Trước đó, với khoá sai, ghim và tuyến vẫn vẽ trên nền trống và SDK báo "nạp xong" (xem phần điểm yếu).

## Chưa kiểm
- Máy thật (chưa có máy cắm vào): chạm ghim, "Xem tất cả", "Thử lại", đổi Wi-Fi sang dữ liệu di động.
- Bản thiếu khoá; bắt gói tin để xác nhận không có telemetry.
- Build trong app thật; giá, hạn mức ô bản đồ, điều khoản, cách giới hạn khoá theo ứng dụng.

## Duyệt phiếu TASK-031 (26/12/2026)

Ghi nhận: Sang chốt "Duyệt cả bảng" cho bảng đổi AC/TC (Type B) ở TASK-031 §11 Q10 và "Chấp nhận" cho Q11 (không phát hiện lỗi tải giữa phiên). Treo hard rule #3 cho đúng các dòng trong bảng. Sang cũng yêu cầu gộp phần sửa lời nhắc Mapbox ở TASK-043, 044, 086, 087, 107 vào cùng PR spec.
Vết: travel-spec PR #154, dòng DECISIONS 26/12/2026. `/task-review TASK-031` chưa chạy.
