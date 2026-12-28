# 2026-12-28 · RD-56 thẻ nổi nhỏ gọn, tấm dưới có ảnh, chuyển động

- Việc: màn Bản đồ chuyến đi. Sang gửi ảnh chụp, yêu cầu cải thiện giao diện; xem bốn bản vẽ rồi duyệt.
- Ghi nhận: Sang chốt "vẫn để như cũ nhưng nhỏ lại và nhìn đẹp hơn" → thẻ nổi giữ đủ tên, địa chỉ, ngày.
- Ghi nhận: Sang chốt "Thẻ nổi thêm viền vào giống màu nét vẽ", "có cả hình ảnh có nhiều hình thì có thể lướt ngang, kích thước vừa phải" → viền 2dp màu ngày; ảnh 156 × 104dp thay cho 128dp và 68% khung ở spec cũ.
- Ghi nhận: Sang chốt "ok duyệt animation, làm luôn đi" → làm ngay theo bản vẽ, treo hard rule #1 (thẻ nổi, chuyển động không có phiếu riêng) và #4 (TASK-146, TASK-145 làm cùng phiên; mỗi việc một commit) theo `00-authority` §A, §C.
- Giá trị test đổi theo bản vẽ Sang duyệt (hard rule #3, §A): tên nơi ở thẻ nổi từ hai dòng thành một dòng (TASK-143 TC-15). Các số của dải ảnh ở TASK-145 §10 đổi theo cỡ mới. Không sửa giá trị test nào khác.

## AC (EARS)
1. WHEN một ghim được chọn THE SYSTEM SHALL hiện thẻ nổi rộng tối đa 212dp (cỡ chữ 100%), ba dòng, mỗi dòng cắt bằng "…", viền 2dp cùng màu tuyến, mũi nhọn chỉ vào ghim.
2. WHEN bản đồ canh khung xong hoặc nơi chọn đổi THE SYSTEM SHALL dời bản đồ nếu ghim hoặc thẻ nổi bị hàng ngày, tấm dưới che.
3. THE SYSTEM SHALL đặt hai nút cách đáy tấm 12dp và cho hàng ngày cuộn tràn tới mép màn.
4. WHEN chọn nơi khác THE SYSTEM SHALL phóng ghim mới, thu ghim cũ (500ms), bung thẻ nổi (220ms), trượt tấm dưới (220ms); WHEN đổi ngày THE SYSTEM SHALL cho ghim nảy ra lần lượt (420ms, cách nhau 50ms).
5. WHEN chiều cao tấm dưới đổi THE SYSTEM SHALL co giãn trong 220ms; WHEN nhấn nút THE SYSTEM SHALL thu nút còn 97%.
6. WHILE máy bật giảm chuyển động THE SYSTEM SHALL tắt mọi hiệu ứng trên, nội dung không đổi.
