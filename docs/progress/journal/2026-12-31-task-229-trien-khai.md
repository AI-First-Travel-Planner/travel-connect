# 31/12/2026 · TASK-229 Ghi chi tiêu nhanh từ menu nút giữa và nút cộng của lịch

- Ghi nhận: Sang chốt "merge 385 rồi code TASK-229 luôn đi", theo cách chốt cùng ngày: mở PR ngay, không chạy test trên máy, Sang thử trên staging → treo thứ tự TDD, phần kiểm trên máy của rule 05 và DoD rule 04. Test viết kèm.
- #385 merge với cách "chưa biết vai trò thì chỉ được xem" như đã nêu trong PR.
- Khác phiếu §6 luật 6: tấm chọn chuyến bỏ chuyến mà mình chỉ được xem, vì danh sách chuyến đã có `myRole` từ PR #369. Mọi chuyến đều chỉ được xem thì hiện "Bạn chưa có chuyến nào ghi được chi tiêu." (câu mới, chưa có trong page spec).
- "Tham gia chuyến đi" đã mở ở TASK-233, nên menu nút giữa không còn mục "Sắp có": bỏ phần vẽ mục tắt, đóng B-32. Ca cũ "Sắp có" ở hai file test menu đổi theo.
- Xong chuỗi CH-226-chi-tieu.
