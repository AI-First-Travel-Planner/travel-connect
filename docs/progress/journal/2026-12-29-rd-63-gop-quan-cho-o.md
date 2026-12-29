# 2026-12-29 · RD-63: đưa quán ăn và chỗ ở vào dòng thời gian

Ghi nhận: Sang chốt 29/12/2026 "chỉ sửa App" → chèn quán trưa, quán tối vào giữa các nơi theo bữa, chỗ ở nối ngay cuối dòng thời gian; không đổi contract, không chờ Backend. Treo hard rule #1 (cỡ S, AC ở đây) và rule 08 luật 1 (page spec sửa sau).

Cỡ S: một màn có sẵn, không chạm contract (`DiningOption.meal` đã đọc từ v0.13).

## AC
- AC-1: WHEN ngày có quán `meal = lunch` hoặc `dinner` THE SYSTEM SHALL đặt dòng "Trưa", "Tối" vào khoảng trống dài nhất giữa các nơi trong khung bữa (trưa 11:00–14:00, tối 17:00–21:00, như Backend); bằng nhau thì lấy khoảng sớm hơn; khung không còn chỗ trống thì đặt trước nơi đầu tiên bắt đầu từ đầu khung, không có thì sau nơi cuối.
- AC-2: WHEN khoảng trống đó từ 60 phút THE SYSTEM SHALL ghi ở cột trái một giờ ăn kèm chữ "dự kiến": trưa 12:00, tối 18:30, dời vào trong khoảng trống nếu lệch (còn đủ 60 phút trước nơi sau); IF ngắn hơn, hoặc là đầu ngày đầu tiên, cuối ngày cuối cùng (chưa biết giờ tới, giờ về) THEN ghi "Trưa", "Tối". Bữa ăn không tính vào số hoạt động.
- AC-7: THE SYSTEM SHALL ghi ở cột trái quãng đường từ dòng ngay trên. Chặng có đầu là quán hoặc chỗ ở thì app ước tính từ toạ độ (đường chim bay × 1,3 như Backend), có dấu "~"; thiếu toạ độ thì "chưa xác định".
- AC-8: THE SYSTEM SHALL vẽ quán ăn, chỗ ở, nơi tham quan bằng cùng một kiểu thẻ: ô biểu tượng theo loại, tên, địa chỉ tối đa hai dòng, giá trong nhãn. Địa chỉ (`Place.address`) bỏ tên nước và tên thành phố trên ảnh bìa ở cuối; thiếu thì ghi tên thành phố của ngày đó, không biết tên thì "chưa xác định". Nơi tham quan miễn phí hoặc chưa rõ giá thì không có nhãn giá; quán, chỗ ở luôn có ("Miễn phí", "Giá: chưa xác định").
- AC-9: THE SYSTEM SHALL cho trình đọc màn hình đọc tên bữa ở dòng bữa ăn đã có giờ.
- AC-10: WHERE bữa có từ hai quán THE SYSTEM SHALL ghi "Xem {n} quán gợi ý" ở cuối thẻ quán, n là số quán của bữa đó; một quán thì không ghi.
- AC-3: WHEN chạm dòng bữa ăn THE SYSTEM SHALL mở tấm "Quán ăn gợi ý" chỉ gồm quán của bữa đó, chỉ xem.
- AC-4: THE SYSTEM SHALL hiện dòng "Đêm" ngay sau dòng thời gian, trên mục "Ăn uống trong ngày".
- AC-5: Quán cà phê và quán không rõ bữa vẫn ở mục "Ăn uống trong ngày"; không còn quán nào thì ẩn mục.
- AC-6: WHILE lịch là chuyến cục bộ THE SYSTEM SHALL không hiện dòng bữa ăn.

## Chốt thêm trong ngày
- Ghi nhận: Sang duyệt bố cục qua ảnh, chốt chuyển số km vào thẻ của nơi đứng sau quán (AC-7).
- Ghi nhận: Sang chốt "đồng ý, thay bằng giờ dự kiến": bỏ câu "Gợi ý chưa xếp giờ" (AC-1, AC-2). Căn cứ: `travel-backend` `bd9ec40` `MealSlots`, `GapFiller`, `DiningChoices` chỉ chọn quán cho bữa, không gán giờ.
- Ghi nhận: Sang gửi ảnh mẫu, chốt "chưa đạt, tôi muốn như thế này các thẻ": quán và chỗ ở thành thẻ như mọi nơi, có giờ, số km ở cột trái, địa chỉ, nhãn giá (AC-2, 7, 8 viết lại; thay cách ghi "Khoảng …" và "km từ …" trước đó). Phải đọc thêm `address`, `coordinates` của `Place` (đã có trong `place-api.md` §3.1) nên vượt 3 file; vẫn không chạm contract. Theo `00-authority` §A làm từ lời chốt, không viết phiếu.
- Ghi nhận: Sang chốt "sửa mấy cái card và hiển thị địa chỉ đẹp hơn": thẻ gọn hơn, mọi loại có biểu tượng, địa chỉ không lặp tên thành phố (AC-8).
- Ghi nhận: Sang chốt "đồng ý, thêm lại dòng đó": thẻ quán có lại dòng "Xem {n} quán gợi ý" (AC-10); nhãn "Dùng để tính chi phí" chỉ còn trong tấm mở ra khi chạm (khác page spec dòng 31).
- Chưa có trong contract: giờ nhận phòng, nên chỗ ở vẫn ở cuối ngày, ghi "Đêm".

## Review
- Lượt 1 (PR #208): REQUEST CHANGES. Đã sửa, có test đỏ trước: thành phố sai ở chuyến nhiều điểm đến (AC-8), mất nhãn giá của quán, chỗ ở đã xếp (AC-8), ngày cuối tính sai khi lịch đọc lại ít ngày hơn (AC-2), trình đọc màn hình không nghe tên bữa (AC-9). Bổ sung test AC-1 và phương án chưa chọn.
- Lượt 2: REQUEST CHANGES. Tên điểm đến mới truyền từ RD-11; đã truyền ở mọi đường có danh sách điểm đến (RD-63e, sau khi chọn phương án, chuyến trong app), ngày trống chèn đầu không còn làm lệch tên. Có test đỏ trước.
- Lượt 3 (`42a4664`): APPROVE.
- Để lại: chuyến trong app nhiều điểm đến mà các nơi không có `id` máy chủ (lấy từ câu kể ở RD-01) vẫn có thể ghi sai thành phố khi người dùng đổi thứ tự hoặc xoá các ngày đầu; `reopen_options_screen` mở lịch mà không có tên điểm đến nên ghi "chưa xác định". Chưa có test cho đường `options_screen` → `ItineraryScreen.server`.
- Để lại: `Stop` chưa mang `price.unit`, đơn vị giá suy theo loại nơi (hai giá trị của contract §3.4 trùng với cách suy này).

## Còn lại
- Page spec RD-63 ở travel-spec (dòng 31, 32, 72) còn ghi quán nằm dưới danh sách nơi: cần PR design theo quyết định trên.
