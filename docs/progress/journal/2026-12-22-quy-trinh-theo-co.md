# 2026-12-22 — Quy trình theo cỡ S/M/L, gọn token

## Quyết định (Sang chốt tại chỗ, `00-authority` §E)
Câu hỏi: "hiện tại quy trình quá gắt và tốn token quá nhiều đề xuất rút gọn, ngoài ra kết hợp thêm superpower"
Sang chọn:
1. Áp cả 3 cỡ: S không phiếu · M phiếu gọn ≤6 KB, gộp task-review vào task-write · L giữ quy trình đầy đủ. (Phần M rút lại, xem mục Sửa sau 22/12.)
2. Chuyển agent và skill không dùng vào `.claude/_archive/`.
3. Tắt plugin ecc cho project này (Sang tự sửa `settings.json`; auto mode chặn sửa file này).
4. Rút rule 02 còn phần tóm tắt, bảng dependency chuyển `docs/tech-stack-deps.md`.

## Luật bị treo (chỉ với cỡ S, M)
- #1 no-spec-no-code: S chỉ cần 3–6 dòng AC (EARS) trong journal; M dùng phiếu gọn. (Rút lại, xem mục Sửa sau 22/12.)
- #2 thứ tự commit `test(` trước `feat(`: S, M được gộp một commit, vẫn viết test trước khi code. Fix bug vẫn kèm test tái hiện.
- #4 1 phiên 1 task: S được ôm nhiều việc; mỗi việc một commit + một ledger.
- Không treo: #3, #5, #6, #7, #8, quyền riêng tư, Google Play (§D).

## Căn cứ đo (22/12)
- Phiếu TASK-040…044: 24–41 KB; `_TEMPLATE.md` 1,9 KB. Phiếu đọc ≥4 lần mỗi task.
- Rule nạp mỗi phiên 33 KB, rule 02 chiếm 10,7 KB.
- 41 agent (515 KB), khoảng 25 skill backend/LLM không dùng trong app Flutter.

## Ghi vết thay đổi
- Thêm `.claude/rules/11-workflow-tiers.md`; sửa skill task-write, task-review, implement-task, fix-bug, finish-task, agent reviewer, CLAUDE.md, rule 02, `00-authority` §C (trỏ bảng dependency mới).

## Sửa theo phản biện PR #36 (Review: REQUEST CHANGES, 22/12)
Sang yêu cầu: "sửa hết theo reviewer rồi push lên PR 36".
- Rule 11: định nghĩa "chạm contract"; thêm dấu hiệu L (đăng nhập/token, manifest/Data safety/Gradle/ký, thêm package, log có thể lộ dữ liệu cá nhân, luồng tạo chuyến đi, phiếu cũ >6 KB); S không phiếu chỉ khi Sang/Nhi nêu việc.
- task-write: M không chạy Bước 0; 5 cổng ghi journal, cổng 1 gồm design page; có màn ⇒ ≥4 test case. implement-task: lại điều kiện dependency, build debug, Gates "§D giữ nguyên".
- Rule 04, 06 ghi ngoại lệ S/M; CLAUDE.md và fix-bug chỉ dẫn chiếu rule 11; rule 02 lấy lại câu "ghim không đoán số" và "spike không merge".
- Chuyển 3 lệnh `grill-*` vào `_archive/commands`; bỏ danh sách agent không tồn tại trong `flutter-expert`.
- Không làm: tách lại commit d387591 (phải force-push, hard rule #8); `docs/rd-spec` còn chữ "02-tech-stack.md" (bản ghi quyết định spec, rule 02 đã trỏ sang file mới).
- Còn mở: dòng `shared_preferences 2.5.6` (commit 5f5a9cb, PR #35) chuyển vào `docs/tech-stack-deps.md` khi PR nào merge sau.

## Sửa sau (22/12) — bỏ phiếu gọn cỡ M
- Câu chốt (Sang): "trả task-write lại như cũ" · "sửa luôn rule 11 và CLAUDE.md cho khớp".
- `/task-write` trả về bản commit 917bd35 (bỏ mục Chọn cỡ và Chế độ gọn).
- Cỡ M: phiếu FRS đầy đủ + `/task-review` PASS trước khi code (`/task-review` cho M: suy ra từ task-write 917bd35, chưa được Sang xác nhận — xem câu hỏi ở PR #42). Treo #1 cho M được rút lại; #2 vẫn treo cho S, M.
- Rule 11: bỏ dấu hiệu L "phiếu cũ vượt 6 KB" (không còn ngưỡng 6 KB).
- Sửa: rule 11, CLAUDE.md, skill task-write, implement-task, task-review.
- Sửa theo review PR #42 (REQUEST CHANGES): rule 11 bỏ câu "đừng sửa ngược về quy trình 5 bước", dòng L cùng chữ với M, mục Tiết kiệm token trỏ task-write mục 5; journal đánh dấu dòng đã rút lại.
