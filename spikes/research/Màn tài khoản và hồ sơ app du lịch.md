# Màn tài khoản và hồ sơ app du lịch

13/12/2026. Áp vào SCR-APP-42 Tài khoản (đã gộp Hồ sơ). Độ tin cậy: cao với phần quy tắc, thấp tới trung bình với phần app du lịch.

## Tóm tắt

- Gộp hồ sơ và tài khoản vào một màn là hợp lệ nếu số mục còn ít. SCR-APP-42 đang có khoảng 13 mục bấm được, sát ngưỡng 10 đến 15.
- Các phần đã đúng: thông tin cá nhân ở đầu, hiện sẵn giá trị đang dùng, "Nơi đã đi" trong hồ sơ, đăng xuất ở cuối, đường tới xoá tài khoản.
- Nên sửa: thêm nút đóng cho bảng sửa, đổi tên thẻ "Sở thích du lịch", nói lý do hỏi tuổi, thu gọn mục "Quyền truy cập".

## 1. App du lịch làm thế nào

| App | Điều đã xác nhận | Nguồn |
|---|---|---|
| Airbnb | Có tab Hồ sơ riêng; bản làm lại năm 2025 cho chia sẻ nơi đã đi. Chi tiết về bản thân đều không bắt buộc. Hồ sơ là công khai, thông tin liên hệ thì không | [Bản phát hành hè 2025](https://news.airbnb.com/product-releases/airbnb-2025-summer-release/), [Trợ giúp hồ sơ](https://www.airbnb.com/help/article/3386) |
| Wanderlog | Hồ sơ ở góc dưới bên phải; bấm bút trên ảnh để đổi ảnh | [Hỏi đáp](https://wanderlog.com/blog/faq) (*) |
| Polarsteps | Đổi ảnh: biểu tượng bánh răng, vào Hồ sơ, bấm ảnh. Có thống kê nước đã đi, quãng đường | [Trợ giúp](https://support.polarsteps.com/hc/en-us/articles/29003687580690-How-do-I-update-my-profile-picture) (*) |

(*) Chỉ đọc được qua tóm tắt của công cụ tìm kiếm, chưa mở được trang gốc.

Không tìm được nguồn đủ tin cậy cho bố cục màn tài khoản của Booking.com, Agoda, Traveloka, Tripadvisor. Muốn chắc thì phải chụp màn hình từ app thật.

## 2. Quy tắc

**Nhóm và thứ tự**
- Mục hay dùng đặt trên cùng. Một màn quá 10 đến 15 mục là nhiều ([Android, hướng dẫn cài đặt](https://source.android.com/docs/core/settings/settings-guidelines?hl=en)). Từ 15 mục thì chuyển bớt vào màn con ([Android Developers](https://developer.android.com/design/ui/mobile/guides/patterns/settings)).
- Mỗi dòng hiện luôn giá trị đang dùng. Chữ quan trọng đứng đầu; nhãn không bắt đầu bằng "quản lý", "chỉnh sửa" (Android, hướng dẫn cài đặt).
- Có thể gộp cài đặt với Tài khoản nếu cách chia hợp lý. Không lặp lại thứ điện thoại đã có trong cài đặt máy (Android Developers).

**Sửa thông tin**
- Bảng dưới hợp với việc ngắn. Không chồng bảng lên bảng, phải có nút đóng rõ và đóng được bằng nút Quay lại của máy ([NN/g, bảng dưới](https://www.nngroup.com/articles/bottom-sheet/)).
- Người dùng hay đóng nhầm và mất việc đang làm; có nút X rõ thì ít nhầm hơn ([NN/g, đóng nhầm](https://www.nngroup.com/articles/accidental-overlay-dismissal/)).

**Thông tin cá nhân**
- Ngày sinh luôn để không bắt buộc; 27% người dùng ngại đưa. Hỏi thông tin nhạy cảm thì nói rõ để làm gì ([Baymard](https://baymard.com/blog/explain-phone-number-field)). Nghiên cứu này làm trên trang mua hàng, áp cho ô Tuổi là suy luận.

**Xoá tài khoản**
- Google Play buộc có đường xoá tài khoản trong app, dễ thấy, ví dụ trong phần cài đặt tài khoản; thêm một trang web để yêu cầu xoá ([Chính sách](https://support.google.com/googleplay/android-developer/answer/13327111?hl=en)).
- Google khuyên đưa thẳng tới bước xoá, tránh bắt qua nhiều màn ([Blog Android](https://android-developers.googleblog.com/2024/03/designing-your-account-deletion-experience-google-play.html)).

**Vùng chạm**
- Ít nhất 48dp mỗi chiều, cách nhau từ 8dp ([Google](https://support.google.com/accessibility/android/answer/7101858?hl=en)).

## 3. Đối chiếu SCR-APP-42

| Phần | Nhận xét | Việc nên làm |
|---|---|---|
| Ảnh, tên, email ở đầu, bấm để sửa | Đúng | Giữ |
| Nơi đã đi | Đúng hướng các app du lịch | Giữ |
| Giá trị hiện bên phải mỗi dòng | Đúng | Giữ |
| Đăng xuất ở cuối, có hỏi lại | Đúng | Giữ |
| Xoá tài khoản sau dòng "Dữ liệu và quyền riêng tư" | Đạt, vì dòng phụ ghi rõ "Gồm xoá tài khoản" | Giữ; ở SCR-APP-46 để mục xoá dễ thấy |
| Bảng sửa chỉ đóng bằng cách bấm ra ngoài hoặc Quay lại | Thiếu nút đóng; bấm nhầm ra ngoài là mất chữ đang gõ | **Thêm nút X.** Đã gõ thì bấm ra ngoài không đóng |
| Thẻ "Sở thích du lịch" chứa cả ngân sách và tuổi | Tên không khớp nội dung | **Đổi thành "Cho chuyến sau"**, kèm câu "Điền sẵn khi bạn tạo chuyến mới." |
| Ô Tuổi | Chưa nói hỏi để làm gì | **Thêm lý do**; cần chốt tuổi được dùng vào việc gì |
| Công tắc Vị trí | Trùng với cài đặt máy; nên hỏi lúc mở bản đồ | **Bỏ dòng Vị trí**, giữ "Nhắc trước giờ đi" |

Hai cột cuối là nhận định rút từ quy tắc ở mục 2, chưa thử với người dùng.

## 4. Giới hạn

- 16 lượt tìm kiếm; đọc trực tiếp 13 trang, một trang trong đó chỉ đọc được một phần. Bốn trang không mở được: SAP Fiori, Polarsteps, AllTrails, một bài trên UX Collective.
- Phần lớn quy tắc của Android viết cho màn cài đặt nói chung, không riêng app du lịch.
