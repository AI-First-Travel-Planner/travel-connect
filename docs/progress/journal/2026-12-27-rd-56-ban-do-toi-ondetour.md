# 2026-12-27 · Làm lại giao diện bản đồ chuyến đi (RD-56) theo OnDetour, có chế độ tối

- Việc: màn Bản đồ chuyến đi (RD-56, TASK-086) đẹp hơn, theo giao diện bản đồ của OnDetour.
- Nguồn: ảnh chụp màn bản đồ OnDetour trên điện thoại do Sang cung cấp 27/12/2026 (không đưa ảnh vào repo). Không đọc được trang web OnDetour (`ondetour.com` trả trang trống, `ondetour.ai` và `app.ondetour.com` không truy cập được), nên mô tả dưới đây chỉ lấy từ ảnh.

## Ghi nhận

- Sang chốt 27/12: "Sửa lại UI Map cho anh đẹp hơn như ondetour vậy"; chọn **đổi cả bố cục** (không chỉ đổi giao diện); chọn **màn Bản đồ theo giao diện hệ thống (sáng/tối)**, chấp nhận phạm vi lớn hơn vì phải duyệt chế độ tối cho cả app.
- Luật bị treo: không có. Làm đúng rule 08 ("Đổi design"): sửa design spec và mockup trước (`design(rd-56)`), rồi mới viết phiếu.
- Điểm đang đứng ở spec: `MASTER.md` ghi "Chưa làm chế độ tối"; `DESIGN.md` §Chế độ tối ghi bản thử tối trong `spikes/design/app.css` "chưa phải đề xuất". Quyết định ngày 27/12 biến bản thử này thành đề xuất cần viết vào spec.

## Đính chính 27/12 (cùng ngày)

- Ghi nhận: Sang chốt màn Bản đồ đổi sáng, tối **theo công tắc "Giao diện tối" ở Cài đặt (RD-39d, `LaunchStore.darkMode`)**, bỏ "theo hệ thống". Lý do: app đã có công tắc này đổi tông cả app, `AppColorPalette.dark` gần trùng bảng tối ở MASTER §3.1b; lúc chốt lần đầu tôi chưa thấy công tắc.
- Luật bị treo: không có. Sửa spec ở travel-spec PR #175. Bước 4 bên dưới không còn đúng: các màn khác đã tối theo công tắc, không giữ sáng.
- Đã kiểm 27/12: Vietmap có kiểu tối `dm` ("SEA Map Dark"), khoá hiện tại tải được (HTTP 200). Màu ngày bản tối trong app (`AppColorPalette.dark.mapDay`, 14 màu) khác bảng `map-day-1..7` ở MASTER §3.1b; để phiếu hỏi Sang chọn.

## Phiếu TASK-143 · Sang chốt ba điểm 27/12

- Ghi nhận: Sang chốt (1) giữ bộ màu ngày bản tối đang có trong app (`AppColorPalette.dark.mapDay`), không đổi theo MASTER §3.1b; (2) tách ảnh và địa chỉ thật của nơi sang phiếu riêng sau TASK-138, phiếu này giữ tên điểm đến làm địa chỉ và chưa có dải ảnh; (3) làm TASK-143 trước TASK-087. Luật bị treo: không có.
- Phiếu: TASK-143 ở travel-spec PR #178, đã merge `1f44572` (cỡ M, 15 file; số 142 bị phiếu RD-57 lấy trước nên đổi sang 143). Contract có `Place.address` (v0.2) và `Place.coverPhoto` (v0.4) trong `Activity.place`; bản nháp đầu của phiếu ghi "chưa có" là sai, đã sửa.
- Bước 3 ở dưới đổi thành: làm theo công tắc "Giao diện tối" (không theo máy), chỉ phần giao diện; ảnh và địa chỉ thật ở phiếu sau.

## Khác biệt đã quan sát (mockup RD-56 hiện tại so với ảnh OnDetour)

| | RD-56 hiện tại | OnDetour (từ ảnh) |
|---|---|---|
| Tông | Sáng, xanh dương | Tối: nền bản đồ đêm, tấm dưới xám than ấm, điểm nhấn xanh ngọc |
| Ghim đang chọn | Tròn xanh, tên nằm dưới ghim | Tròn xanh ngọc viền trắng, huy hiệu số; thẻ nổi trên ghim: tên, địa chỉ, "Ngày 1 · Th 7, 26 thg 12" |
| Tuyến | Xanh dương đậm | Hồng đỏ, có viền sáng |
| Tab ngày | Có | Không thấy trong ảnh (chưa biết ẩn hay không có) |
| Tấm dưới | Mũi tên Nơi trước, Nơi sau; ảnh bo lớn; một nút chính | Không mũi tên (vuốt ngang); ảnh cuộn ngang, ló ảnh kế; hai nút viền mảnh ngang hàng, có biểu tượng ↗ và ➤ |

Tab ngày giữ nguyên ở bản vẽ lại: spec RD-56 (FL-17) cần chọn ngày, ảnh OnDetour không chứng minh họ bỏ.

## Các bước

1. `design(rd-56)` ở `travel-spec` (repo spec, PR tiêu đề `(design)`): thêm bảng màu tối vào MASTER, cập nhật page spec `rd-56`, vẽ lại `man-56.js` có hai bản sáng, tối, xuất lại ảnh. Sang duyệt bản vẽ và bảng màu tối ngày 27/12/2026 (trả lời "ok"). Mở ở travel-spec PR #170.
2. Ghim spec mới ở repo app, viết phiếu (`/task-write`, `/task-review`).
3. Làm trong app: kiểu bản đồ tối của Vietmap, tấm dưới, thẻ nổi trên ghim, theo chế độ sáng/tối của máy.
4. Việc ngoài RD-56 sinh ra: các màn khác chưa có bản tối, nên chỉ màn Bản đồ đổi theo chế độ máy; phần còn lại giữ sáng tới khi có phiếu riêng. Ghi vào journal khi lập phiếu.
