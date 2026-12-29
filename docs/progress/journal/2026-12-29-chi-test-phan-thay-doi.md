# 29/12/2026 · Trên máy chỉ chạy test của phần thay đổi

Ghi nhận: Sang chốt "chỉ chạy test phần thay đổi không chạy test toàn bộ trên máy áp dụng tất cả task" → sửa quy trình, treo phần "toàn bộ suite xanh" trong Definition of Done (rule 04) khi làm trên máy.

- Định nghĩa phần thay đổi và cách ghi kết quả: chỉ ở rule 05. Rule 04, skill `implement-task`, `fix-bug`, `finish-task` dẫn chiếu về đó.
- Giữ nguyên: viết test trước, bug kèm test tái hiện, không sửa giá trị kỳ vọng, `flutter analyze`, build, ngưỡng coverage ở CI (rule 02).
- Rủi ro cần biết: ngày 29/12 workflow CI và CD staging trên GitHub đang tắt (`disabled_manually`, lượt gần nhất 24/12). Tới khi bật lại CI, không nơi nào chạy cả bộ test hay đo coverage; lỗi lan sang tính năng khác có thể không bị phát hiện trước khi merge.
- Áp dụng từ các việc sau quyết định này. TASK-050 (PR #206) đã chạy cả bộ trước đó.
