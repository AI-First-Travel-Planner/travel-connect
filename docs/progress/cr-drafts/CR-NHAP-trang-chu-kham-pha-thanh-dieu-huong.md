# CR nháp · Trang chủ, Khám phá, thanh điều hướng 5 mục và biểu mẫu chuyến đi

> Bản nháp theo `afp-ecosystem/cr/CR-TEMPLATE.md`, đặt tạm ở repo app. Chưa cấp mã CR: cấp khi chuyển sang `travel-spec`.
> Căn cứ: BRD v1.3 và Feature List v1.2, cả hai là bản nháp chưa ký. Hình mẫu: `spikes/design/design-system/index.html` (đã xoá ngày 15/12/2026, còn trong lịch sử git). Trang so sánh phương án brand đã xoá ngày 14/12, còn trong lịch sử nhánh `spike/mockups`.
> **Lưu ý (15/12):** mục 1 (thanh điều hướng) đã được thay bằng quyết định 13/12, xem `docs/progress/journal/2026-12-14-chot-design.md`. Phần còn lại của phiếu chưa soát lại theo bộ RD.

| Trường | Nội dung |
|---|---|
| **Ngày lập** | 12/12/2026 |
| **Người lập** (BA/PM) | |
| **Người yêu cầu** | Sang (chủ dự án) |
| **Sức ép thời gian** | Cần chốt trước khi viết design spec từng màn của M1. Không có hạn theo ngày |
| **Nấc vào** | Đề xuất L1 (có màn mới), người thẩm định xác nhận |
| **Hệ bị chạm** | app, design, backend (ảnh địa điểm) |
| **Contract đổi?** | Có: `place-api`, `itinerary-api`, có thể cả `trip-api` (mục 3.3) |
| **Feature / mã BRD liên quan** | FL2-06, 09, 20, 21, 22, 42, 46, 65, 66, 75; FR-ATP2-11, 20, 33, 34, 38, 70, 75, 93; BRULE-ATP2-10 |

> **Cập nhật 12/12/2026:** Sang chốt sửa design theo backend. Bảng BRD v1.3 lệch backend ở `afp-design/app/MASTER.md` §12 (nhánh `design/app-toan-bo-m1-m3`) là phần phải sửa của BRD trong phiếu này. Các dòng 3, 4, 6, 7, 8, 9 dưới đây đã sửa theo.

## 1. Cần gì

| # | Thay đổi | Đang ghi trong hồ sơ | Mốc đề xuất |
|---|---|---|---|
| 1 | Thanh điều hướng 5 mục: Trang chủ, Khám phá, nút AI (không có chữ, có nhãn cho trình đọc màn hình), Hành trình, Tài khoản | Không có thanh này. Các màn đi từ Danh sách chuyến đi | M1 |
| 2 | Màn mới **Trang chủ**, là màn đầu tiên sau đăng nhập, có ba dạng: chưa có chuyến, sắp đi, đang đi | Màn đầu tiên là SCR-APP-11 Danh sách chuyến đi | M1 |
| 3 | Màn mới **Khám phá**: ô tìm địa điểm, nhóm theo loại, lưới địa điểm, hàng sáu điểm đến | Không có | M1, đủ sáu điểm đến |
| 4 | Dải "Nơi tham quan ở {điểm đến}" ở Trang chủ, dẫn sang Khám phá | Không có | M1 |
| 5 | Ô hỏi AI ở Trang chủ | Trò chuyện với AI là FL2-65, M3 | M1 và M2 mở biểu mẫu; M3 mở trò chuyện |
| 6 | Số chuyến ở Tài khoản | SCR-APP-42 ở M1 chỉ có Đăng xuất và Thông tin ứng dụng | M1 |
| 7 | Avatar ở Trang chủ và Tài khoản | Ảnh đại diện là FL2-46, M2 | M1 hình mặc định; đổi ảnh chờ backend |
| 8 | Ba nơi tham quan đầu tiên (icon và tên) trên mỗi thẻ phương án; không có ảnh vì backend chưa có | FL2-09 không nêu | M1 |
| 9 | Biểu mẫu: chọn điểm đến bằng ảnh, 1 đến 5 nơi; số người và ngân sách là hai ô riêng, số người không bắt buộc, hiện số tiền ước tính cho mỗi người mỗi ngày | FR-ATP2-11, 13, 14 nêu trường nhập, không nêu cách nhập và không có số tiền mỗi người | M1 |
| 10 | Ngày đi và ngày về chỉ chọn trên lịch, bỏ cách nhập số ngày | FR-ATP2-11 và BRULE-ATP2-10 ghi "hoặc số ngày" | M1 |

Trang chủ theo trạng thái chuyến đi (FR-ATP2-38):

- **Chưa có chuyến**: ảnh lớn của Vũng Tàu và một nút "Tạo chuyến đầu tiên".
- **Sắp đi**: thẻ chuyến gần nhất có ảnh, ngày đi, số ngày còn lại.
- **Đang đi**: điểm đến tiếp theo, giờ, thời gian di chuyển từ điểm trước trong lịch. Không dùng GPS; GPS vẫn là FL2-71, M3.
- **Chỉ có chuyến Nháp hoặc Đã qua**: chưa có hình mẫu (mục 5.1, câu 2).

Vị trí các màn cũ: SCR-APP-11 Danh sách chuyến đi thành mục Hành trình. SCR-APP-42 Cài đặt thành mục Tài khoản. SCR-APP-36 Địa điểm đã lưu và SCR-APP-37 Cộng đồng (M3) đề xuất nằm trong Khám phá.

## 2. Vì sao

- Người mới đăng nhập gặp danh sách trống, chưa biết app làm được gì. Trang chủ cho họ thấy nơi đến và một việc để làm.
- Người đang đi cần biết điểm tiếp theo ngay, không phải mở chuyến rồi tìm đúng ngày.
- Ba phương án chỉ có chữ và số thì khó phân biệt. Ảnh và tên địa điểm cho thấy chúng khác nhau ở đâu.
- Nếu không làm: design spec M1 viết theo Danh sách chuyến đi là màn đầu, sau này đổi phải viết lại phần lớn luồng.

Đây là nhận định thiết kế, chưa thử với người dùng thật.

## 3. Thẩm định

| | |
|---|---|
| **TL thẩm định** | |
| **Người đối trọng** | |
| **Ảnh hưởng cổng M1/M2/M3** | M1 thêm hai màn (Trang chủ, Khám phá) và phần ảnh. Chưa ước lượng công |
| **Ảnh hưởng contract / cascade** | Có, xem 3.3. Cần `CASC-E` cho app và backend |
| **Ảnh hưởng Google Play** | Không xin quyền mới. Không thu thêm dữ liệu cá nhân nếu Khám phá không lưu từ khoá tìm |

### 3.1 Tài liệu phải sửa nếu duyệt

- BRD: sửa FR-ATP2-11, BRULE-ATP2-10; thêm yêu cầu cho Trang chủ, Khám phá, số chuyến (mã cấp khi sửa BRD).
- Feature List: thêm tính năng và hai màn, sửa mục Sitemap, thêm ảnh vào FL2-09.
- Design: `MASTER.md` (thanh điều hướng, AppBar, các component mới), page spec của các màn bị chạm.

### 3.2 Dùng lại được

- Khám phá dùng `GET /place/destinations/{destinationId}/places`: đã có `type`, `q`, `limit`, `offset`. Tìm không phân biệt dấu đang là mục ⏳ của contract.
- Danh sách chuyến dùng `GET /trip/trips`: đã có ngày đi, ngày về, `hasItinerary`, nên app tính được trạng thái và số ngày còn lại.

### 3.3 Dữ liệu còn thiếu

| Cần cho | Thiếu gì |
|---|---|
| Ảnh ở Trang chủ, Khám phá, thẻ phương án | `Place` chưa có trường ảnh, tác giả, giấy phép (FL2-20 bắt buộc ghi công). Đang là B-06 ở `BLOCKERS.md` |
| Ảnh đại diện của điểm đến | Cần nguồn cho ảnh trên thẻ điểm đến: theo `GET /trip/destinations` hoặc đóng gói trong app |
| Nhóm ở Khám phá | `type` chỉ có ba giá trị `attraction`, `lodging`, `dining`. Nhóm chi tiết hơn cần thêm tham số lọc |
| Số chuyến ở Tài khoản | `pagination.total` cho tổng số. Đếm riêng chuyến đã đi thì contract chưa có |
| Thẻ chuyến sắp đi và đang đi | Danh sách chuyến xếp theo lần sửa gần nhất. Người có nhiều chuyến cần lọc hoặc xếp theo ngày đi |

Contract hiện tại viết theo hồ sơ cũ, còn phải cập nhật theo BRD v1.3. Nên gộp các trường trên vào cùng đợt đó.

### 3.4 Rủi ro

- Ảnh Wikimedia Commons không đủ cho mọi địa điểm. Nơi thiếu ảnh dùng khung mặc định theo loại (FL2-20); lưới Khám phá và thẻ phương án phải đọc được khi không có ảnh nào.
- "Nên ghé" dễ bị hiểu là quảng cáo hoặc AI chọn riêng cho người dùng. Cần một quy tắc xếp rõ ràng (mục 5.1, câu 3).
- Số tiền mỗi người mỗi ngày chỉ là phép chia từ ngân sách người dùng nhập, không phải giá app ước tính.

## 4. Phương án

Lịch và công chưa ước lượng, người thẩm định điền.

| | Nội dung | Lịch | Công | Rủi ro |
|---|---|---|---|---|
| **A** (đề xuất) | Làm đủ mười thay đổi theo mốc ở mục 1 | | | M1 phụ thuộc trường ảnh của backend |
| **B** | M1 làm 1, 2, 5, 6, 7, 9, 10. Khám phá, "Nên ghé" và ảnh trên phương án sang M2 | | | M1 còn bốn mục; thêm Khám phá ở M2 làm đổi thanh điều hướng |
| **C** | Giữ Feature List v1.2, dời tất cả sang sau M1 | | | Design spec M1 phải viết lại về sau |

## 5. Kết cục

| | |
|---|---|
| **Phương án chọn** | Sang đồng ý đưa các phần này vào CR (12/12/2026). Chưa chọn A, B hay C |
| **Người quyết · ngày** | |
| **Delta hồ sơ** | |
| **Branch / PR** | |
| **Đã ghi DECISIONS** | chưa |

### 5.1 Câu còn mở

1. Đã chốt 12/12/2026: một chuyến tối đa 14 ngày, theo backend.
2. Trang chủ hiện gì khi chỉ còn chuyến Nháp hoặc Đã qua? Đề xuất: có Nháp thì mời làm tiếp; chỉ có Đã qua thì dùng dạng chưa có chuyến, đổi nút thành "Tạo chuyến mới".
3. Dải nơi tham quan theo thứ tự backend trả về, không gắn nhãn AI. Có cần PO chọn danh sách riêng không?
