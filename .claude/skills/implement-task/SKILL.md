---
name: implement-task
description: Dùng khi user gõ /implement-task TASK-NNN.
---
# Skill: implement-task

> Theo cỡ ở rule 11. Skill superpowers ghi kèm từng bước; rule dự án thắng khi khác nhau.

## Protocol
1. Đọc phiếu TASK-NNN. Contract và design page: chỉ đọc đúng mục phiếu dẫn chiếu (grep), không đọc nguyên file.
2. Điều kiện vào:
   - Mọi cỡ: dependency loại `blocks`/`data` đã xong; loại `contract` đã ghim thì chạy bằng mock.
   - Cỡ M: phiếu gọn đã commit `spec(`, journal của task ghi 5 cổng tự soát PASS.
   - Cỡ L: `/task-review` = PASS.
   - Thiếu field contract ⇒ DỪNG, ghi BLOCKERS.md + mục 6/11 phiếu (rule 09).
3. TDD — `superpowers:test-driven-development`: viết test theo AC → chạy thấy đỏ → code tối thiểu cho xanh. Chỉ chạm file trong mục Files.
   - Cỡ L: commit `test(TASK-NNN)` riêng trước. Cỡ M: được gộp vào commit `feat(`.
   - Task cỡ L nhiều phần: `superpowers:writing-plans` + `superpowers:subagent-driven-development`.
4. Kiểm — `superpowers:verification-before-completion`: `flutter test test/features/<feature>` trong lúc sửa; trước commit chạy `flutter analyze` + test toàn bộ + `flutter build apk --flavor dev --debug` (rule 05, DoD rule 04). Dán kết quả lệnh, không nói "đã chạy" suông.
5. Journal `docs/progress/journal/YYYY-MM-DD-<slug>.md`: ≤10 dòng (việc làm, quyết định, lệnh kiểm).
6. Commit `feat(TASK-NNN): …` → `superpowers:requesting-code-review` với agent `reviewer` (gửi: diff range + AC của phiếu) → `superpowers:receiving-code-review` xử lý kết quả.

## Gates
- §D giữ nguyên (rule 11): #3, #5, #6, #7, #8, quyền riêng tư, Google Play · cỡ L: #1, #2, #4 nguyên văn · chỉ chạm file trong phiếu · không ôm task thứ hai (trừ cỡ S).

## Outputs
- Commit(s) · journal · kết luận reviewer.
