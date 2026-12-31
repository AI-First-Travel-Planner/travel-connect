# 31/12/2026 · TASK-182 ảnh nơi đến từ máy chủ ở RD-61

- Ghi nhận: Sang chốt "đồng ý, em làm TASK-181 và TASK-182 đi", theo cách chốt cùng ngày: không chạy test, không build trên máy, Sang thử trên staging → treo thứ tự TDD (test đỏ trước), phần kiểm trên máy của rule 05 và DoD rule 04 cho phiếu này. Test vẫn viết kèm.
- Ảnh tải lần lượt từng ảnh, giữ trong bộ nhớ tới khi đóng màn để lúc đổi khung không bị trống. Lượt đã dừng thì không tải thêm.
- Nút ⓘ và cụm thẻ xoè cùng đọc một nguồn "ảnh đang hiện" do phần ảnh báo ra, nên luôn đúng ảnh trên màn.
- Hành vi theo FR-T182-2: chuyến nhiều nơi mà chỉ một nơi tải được ảnh thì bốn bước dùng chung ảnh đầu của nơi đó, đổi góc lia; ảnh 2 đến 4 không tải. Page spec ghi "Từ 4 ảnh: mỗi bước một ảnh", muốn đủ bốn ảnh cho ca này thì sửa FR trước.
- Ngoài §12 của phiếu: `destination_photo_loader.dart` bỏ `@visibleForTesting` ở `destinationPhotoProvider`, vì RD-61 tự xếp lượt tải nên cần đúng luật cỡ giải mã của TASK-180.
- Nhánh này gộp sẵn nhánh TASK-181 vì hai phiếu sửa cùng dòng ở dashboard, checklist.
- Hai review độc lập (đối chiếu AC và FR; vòng đời ảnh, bộ nhớ, dựng cây): đều APPROVE. Hai góp ý nhỏ đã sửa, chưa review lại sau khi sửa: huỷ bộ đếm khi chỉ còn một nơi có ảnh; ghi nhớ ảnh đã tải theo cả cỡ giải mã. Góp ý thứ ba là dòng FR-T182-2 ở trên, giữ theo phiếu.
- Kiểm trên máy: chỉ `dart analyze` phần đổi (sạch). Chưa chạy test nào, chưa build, chưa đo coverage.
- Soát test độc lập: APPROVE. Thêm hai ca ngoài bảng TC: lượt xong khi còn là cảnh vẽ (§6.5), nơi đứng trước vừa có ảnh (§6.3).
- Phiếu §4 ghi mất mạng giữa lượt thì ảnh nhạt màu "như hiện có", nhưng app và page spec chỉ làm nhạt khi lượt thất bại. Giữ nguyên hành vi; câu ở §4 cần sửa bên travel-spec.
