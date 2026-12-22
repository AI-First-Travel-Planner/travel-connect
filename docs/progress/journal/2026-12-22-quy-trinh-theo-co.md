# 2026-12-22 — Quy trình theo cỡ S/M/L, gọn token

## Quyết định (Sang chốt tại chỗ, `00-authority` §E)
Câu hỏi: "hiện tại quy trình quá gắt và tốn token quá nhiều đề xuất rút gọn, ngoài ra kết hợp thêm superpower"
Sang chọn:
1. Áp cả 3 cỡ: S không phiếu · M phiếu gọn ≤6 KB, gộp task-review vào task-write · L giữ quy trình đầy đủ.
2. Chuyển agent và skill không dùng vào `.claude/_archive/`.
3. Tắt plugin ecc cho project này (Sang tự sửa `settings.json`; auto mode chặn sửa file này).
4. Rút rule 02 còn phần tóm tắt, bảng dependency chuyển `docs/tech-stack-deps.md`.

## Luật bị treo (chỉ với cỡ S, M)
- #1 no-spec-no-code: S chỉ cần 3–6 dòng AC (EARS) trong journal; M dùng phiếu gọn.
- #2 thứ tự commit `test(` trước `feat(`: S, M được gộp một commit, vẫn viết test trước khi code. Fix bug vẫn kèm test tái hiện.
- #4 1 phiên 1 task: S được ôm nhiều việc; mỗi việc một commit + một ledger.
- Không treo: #3, #5, #6, #7, #8, quyền riêng tư, Google Play (§D).

## Căn cứ đo (22/12)
- Phiếu TASK-040…044: 24–41 KB; `_TEMPLATE.md` 1,9 KB. Phiếu đọc ≥4 lần mỗi task.
- Rule nạp mỗi phiên 33 KB, rule 02 chiếm 10,7 KB.
- 41 agent (515 KB), khoảng 25 skill backend/LLM không dùng trong app Flutter.

## Ghi vết thay đổi
- Thêm `.claude/rules/11-workflow-tiers.md`; sửa skill task-write, task-review, implement-task, fix-bug, finish-task, agent reviewer, CLAUDE.md, rule 02, `00-authority` §C (trỏ bảng dependency mới).
