# Feature List: OnDetour

**Mục đích:** danh mục chức năng của app tham khảo OnDetour, để đối chiếu với Feature List của AI Travel Planner. Đây không phải phạm vi cam kết của dự án.
**Căn cứ:** bản Android 1.0.30, khảo sát ngày 13/12/2026. Ảnh và bảng màn ở [thong-ke.html](./thong-ke.html).

## 1. Cách đọc

- **Mã OFL-nn** là mã riêng của danh sách này, khác mã FL-nn của dự án.
- **Màn** là mã OD-nn trong `thong-ke.html`.
- **Mức kiểm:** *Đã thử* là đã bấm và thấy kết quả chính. *Một phần* là thử được một số bước. *Chỉ thấy* là có nút hoặc biểu mẫu, chưa chạy.
- **FL của ta:** feature gần nhất trong [Feature List của dự án](../../../specs/Docs-BA/feature-list.md). Gần nhau về mục đích, không có nghĩa là giống hệt. Dấu "—" là không có feature tương ứng.

## 2. Module

| Mã | Module | Feature |
|---|---|---|
| O1 | Tài khoản và cài đặt | OFL-01 đến OFL-06 |
| O2 | Tạo và sửa chuyến đi | OFL-07 đến OFL-15 |
| O3 | Bản đồ và khám phá | OFL-16 đến OFL-21 |
| O4 | Cộng đồng và check-in | OFL-22 đến OFL-29 |
| O5 | Đi cùng nhau | OFL-30 đến OFL-33 |
| O6 | Chi tiêu | OFL-34 đến OFL-36 |
| O7 | Trợ lý Pengoo | OFL-37 đến OFL-39 |
| O8 | Thông báo | OFL-40 |

## 3. Danh sách

| Mã | Module | Tính năng | Mô tả | Màn | Mức kiểm | FL của ta |
|---|---|---|---|---|---|---|
| OFL-01 | O1 | Hồ sơ cá nhân | Tên, tên người dùng, ảnh đại diện, giới thiệu, Instagram, Facebook. Thẻ Tất cả và Chuyến đi. | OD-36, OD-37 | Một phần | — |
| OFL-02 | O1 | Ngôn ngữ, tiền tệ, giao diện | 12 ngôn ngữ, 13 loại tiền, giao diện sáng hoặc tối. | OD-39 | Chỉ thấy | — |
| OFL-03 | O1 | Quyền riêng tư | Bật tắt gửi dữ liệu sử dụng và báo cáo lỗi, ghi nhớ của Pengoo, hiện hồ sơ trên Google. | OD-47 | Một phần | FL-31 |
| OFL-04 | O1 | Xoá tài khoản | Có lối vào ở Nâng cao và Quyền riêng tư. Không mở. | OD-41, OD-47 | Chỉ thấy | FL-03 |
| OFL-05 | O1 | Chế độ offline | Dùng dữ liệu đã lưu trên máy; thay đổi được gửi khi tắt chế độ này. | OD-41 | Chỉ thấy | FL-22 |
| OFL-06 | O1 | Hướng dẫn và mã giới thiệu | Xem lại hướng dẫn trang chủ, bảng tin. Nhập mã giới thiệu để nhận 1 sao, trong 3 ngày sau đăng ký. | OD-40, OD-41 | Chỉ thấy | FL-36 |
| OFL-07 | O2 | Tạo chuyến đi bốn bước | Điểm đến (một hoặc nhiều, theo thứ tự), ngày đi, ngân sách không bắt buộc, xem lại. Kết quả là chuyến trống. | OD-31, OD-32, OD-33, OD-34 | Đã thử | FL-04, FL-05 |
| OFL-08 | O2 | Thêm hoạt động vào ngày | Thêm địa điểm, chỗ ở, nhà hàng, tour từ gợi ý, tìm kiếm, ghim bản đồ hoặc nhập tay. | OD-17, OD-18, OD-19, OD-20, OD-55 | Một phần | FL-16, FL-10 |
| OFL-09 | O2 | Gợi ý giờ theo giờ mở cửa | Hiện giờ mở cửa của ngày được chọn và gợi ý giờ bắt đầu. | OD-55, OD-57 | Đã thử | FL-14 |
| OFL-10 | O2 | Hoạt động dự phòng và chưa xếp giờ | Đưa một nơi vào mục dự phòng hoặc chưa xác định ngày giờ. | OD-55, OD-57 | Chỉ thấy | FL-08 |
| OFL-11 | O2 | Chặng di chuyển | Tự hiện khoảng cách giữa hai nơi. Đổi một trong bảy phương tiện; thêm chặng có giờ đi, giờ tới. | OD-21, OD-58 | Một phần | FL-09 |
| OFL-12 | O2 | Quản lý ngày và chuyến | Thêm, chuyển, sắp xếp, xoá ngày. Đổi ảnh bìa, điểm đến, ngày đi; xoá chuyến. | OD-11, OD-12 | Chỉ thấy | FL-15, FL-16 |
| OFL-13 | O2 | Ghi chú, danh sách việc, kỷ niệm | Ghi chú và danh sách việc của chuyến. Ảnh kỷ niệm có tiêu đề và mô tả. | OD-11 | Chỉ thấy | — |
| OFL-14 | O2 | Xuất lịch trình | PDF dạng bảng. Mẫu xin visa tiếng Anh, tải PDF, ảnh hoặc Word. | OD-12, OD-16 | Chỉ thấy | — |
| OFL-15 | O2 | Nhìn lại chuyến đi | Phim ngắn trên bản đồ theo thứ tự các điểm. Có nút xuất video, chưa thử. | OD-15 | Một phần | — |
| OFL-16 | O3 | Bản đồ khám phá theo lớp | Bảy lớp: đề xuất, bạn bè, sự kiện, tham quan, ăn uống, tour và vé, lịch trình. Đổi thành phố. | OD-02, OD-24 | Đã thử | — |
| OFL-17 | O3 | Bản đồ chuyến đi | Các điểm theo thứ tự, đường nối, thẻ từng nơi, nút chỉ đường. | OD-56 | Đã thử | FL-17 |
| OFL-18 | O3 | Tìm kiếm chung | Tìm người, bài viết, lịch trình, địa điểm, lưu trú, tour, sự kiện. Mỗi loại một thẻ có số kết quả. | OD-04, OD-27 | Đã thử | — |
| OFL-19 | O3 | Chi tiết địa điểm | Đánh giá, ảnh, check-in của mọi người, nơi gần đó. Lưu, thêm vào chuyến, mở Google Maps. | OD-06 | Một phần | FL-11, FL-12 |
| OFL-20 | O3 | Sự kiện | Danh sách theo thời gian. Trang chi tiết có lịch, nơi tổ chức, vé, tham gia. | OD-02, OD-25 | Một phần | — |
| OFL-21 | O3 | Tour và đặt qua đối tác | Tour quanh điểm đến, giá, điểm nổi bật. Nút đặt ghi "Đặt qua Klook", không bấm. | OD-19, OD-23 | Một phần | FL-30 |
| OFL-22 | O4 | Bảng tin | Dành cho bạn và Bạn bè. Lọc theo loại, ưu tiên bài quanh điểm đến của chuyến đang đi. | OD-01 | Đã thử | FL-25 |
| OFL-23 | O4 | Check-in | Chụp trong app có bộ lọc và khung ảnh, chọn nơi, viết cảm nghĩ, chấm đồ ăn, giá cả, không gian, dịch vụ, ghi chi phí. Báo khi ở xa nơi đó. Dừng trước khi đăng. | OD-50, OD-52, OD-53 | Một phần | FL-25 |
| OFL-24 | O4 | Xem chuyến được chia sẻ | Kiểu Câu chuyện và Lịch trình gọn, số lượt dùng và lượt xem, nút Video, Map. | OD-10 | Một phần | FL-25 |
| OFL-25 | O4 | Chép chuyến của người khác | Nút Copy trên chuyến được chia sẻ. Không bấm. | OD-10 | Chỉ thấy | FL-25, FL-26 |
| OFL-26 | O4 | Tương tác | Thích, bình luận, lưu, gửi vào nhóm chat, theo dõi, nhắn tin. Không gửi. | OD-01, OD-06, OD-08, OD-09 | Chỉ thấy | FL-25 |
| OFL-27 | O4 | Hồ sơ người khác | Bản đồ những nơi đã tới, bài check-in, số người theo dõi. | OD-08 | Đã thử | — |
| OFL-28 | O4 | Ẩn, chặn, báo cáo | Ẩn bài, ẩn bài của một người, báo cáo, danh sách người đã chặn. | OD-01, OD-10, OD-48 | Chỉ thấy | FL-25 |
| OFL-29 | O4 | Đóng góp và dịch nội dung | Thêm nơi mới bằng link Google Maps, đề xuất sửa, báo đóng cửa. Tự dịch bài viết. | OD-06, OD-39, OD-42, OD-43 | Chỉ thấy | — |
| OFL-30 | O5 | Thành viên và lời mời | Mời bằng tên người dùng hoặc mã, thêm người chưa có tài khoản, xin tham gia bằng mã và chờ duyệt. | OD-13, OD-49 | Chỉ thấy | FL-27 |
| OFL-31 | O5 | Nhật ký thay đổi | Ghi những gì thành viên khác thêm hoặc sửa. Đang trống. | OD-13 | Một phần | FL-27 |
| OFL-32 | O5 | Quyền xem chuyến | Riêng tư, chỉ link, công khai. Hai chuyến đã xem đều ở mức riêng tư. | OD-14 | Một phần | FL-25 |
| OFL-33 | O5 | Chat nhóm chuyến | Mỗi chuyến một nhóm chat, gọi @Pengoo để hỏi. | OD-03, OD-29 | Chỉ thấy | — |
| OFL-34 | O6 | Ghi chi tiêu và ngân sách | Số tiền, nhóm, ngày, nơi chi, ảnh hoá đơn. Hiện đã chi trên ngân sách; đặt ngân sách từng hoạt động; Ví gom chi tiêu. | OD-11, OD-22, OD-38, OD-57 | Một phần | FL-28 |
| OFL-35 | O6 | Chia tiền | Chọn người trả và người cùng chia. | OD-22 | Chỉ thấy | FL-27 |
| OFL-36 | O6 | Quét hoá đơn | Chụp hoặc chọn ảnh hoá đơn. Chưa thấy kết quả đọc. | OD-54 | Chỉ thấy | — |
| OFL-37 | O7 | Hỏi đáp với Pengoo | Trả lời kèm thẻ điểm đến và câu hỏi gợi ý; gửi ảnh; nhiều cuộc trò chuyện. Đã đọc cuộc có sẵn, không gửi câu mới. | OD-28 | Một phần | FL-21 |
| OFL-38 | O7 | Nhờ Pengoo lập lịch | Nút "Lên kế hoạch" và gợi ý "Lên plan 3 ngày". Không bấm, chưa thấy kết quả. | OD-28 | Chỉ thấy | FL-07 |
| OFL-39 | O7 | Credit AI và ghi nhớ | Hiện số credit còn lại. Có thể bật để Pengoo nhớ nơi ở, ăn kiêng, nhịp độ đi. | OD-28, OD-47 | Chỉ thấy | — |
| OFL-40 | O8 | Hộp thông báo | Ba thẻ: tất cả, lời mời, yêu cầu. | OD-05 | Đã thử | — |

## 4. Tổng hợp

| Mức kiểm | Số feature |
|---|---|
| Đã thử | 8 |
| Một phần | 14 |
| Chỉ thấy | 18 |
| **Tổng** | **40** |

- **26 feature** gần với một FL của dự án, **14 feature** không có FL tương ứng: OFL-01, OFL-02, OFL-13, OFL-14, OFL-15, OFL-16, OFL-18, OFL-20, OFL-27, OFL-29, OFL-33, OFL-36, OFL-39, OFL-40.
- **FL của dự án chưa thấy ở OnDetour:** FL-01, FL-02, FL-13, FL-18, FL-19, FL-20, FL-23, FL-24, FL-29, FL-37. Chưa thấy không có nghĩa là không có. Ví dụ FL-01 phải đăng xuất mới xem được.
- **FL không đối chiếu được từ màn hình:** FL-06, FL-32, FL-33, FL-34, FL-35, vì là phần xử lý bên trong, chất lượng, dữ liệu hoặc việc phát hành.

## 5. Thông tin còn thiếu

| Nội dung | Ảnh hưởng |
|---|---|
| Kết quả Pengoo lập lịch | OFL-38 |
| Đăng ký, đăng nhập, hướng dẫn lần đầu | Chưa có mã riêng |
| Chức năng cần tài khoản thứ hai | OFL-30, OFL-31, OFL-33, OFL-35 |
| Credit AI trừ khi nào và có phải mua không | OFL-39 |
