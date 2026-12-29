---
name: finish-task
description: Dùng khi user gõ /finish-task.
---
<!-- GENERATED FROM KNOWLEDGE v1.7 — thuộc governance SpecFlow team; replace bằng bản official từ template repo khi có -->
# Skill: finish-task
> Bản fallback gen theo spec H5 — đối chiếu template repo official khi có.
## Protocol
Theo `superpowers:finishing-a-development-branch` (kiểm test → chọn cách đóng nhánh), với các điều chỉnh của repo: không merge thẳng, chỉ mở PR (hard rule #8); không xoá nhánh hay worktree khi chưa hỏi.
Chạy DoD checklist: test của phần thay đổi (rule 05), build, JOURNAL, commit prefix, TEST_PLAN nếu cần, dashboard nối API (rule 13, `node scripts/dashboard/build.mjs --check` thoát mã 0) → tick từng mục có evidence. Cỡ S: bỏ bước reviewer, review trên PR (rule 11).
## Gate chính
Mọi mục PASS mới mở PR; CI xanh ở commit cuối của PR mới merge và đóng task. Trong lúc CI tắt: thay bằng một lần test toàn bộ tại máy trước khi merge (đoạn "Tạm" cuối rule 05), Sang quyết merge

## Soạn PR (sau khi DoD PASS)
1. Đọc `.github/pull_request_template.md` của từng repo nhận PR (travel-connect cho code, travel-spec cho phiếu) — rule 06 mục "Thân PR".
2. Điền đủ từng mục của template, tiêu đề `(hệ) <dòng commit chính>`. Ô checkbox chỉ tick khi có bằng chứng; thiếu thì để trống + lý do.
3. Review của lần sửa cuối phải có kết luận; chưa có ⇒ chạy agent `reviewer` trước, hoặc ghi rõ trong mục Review.
4. PR spec merge trước; sau đó ghim submodule `specs/` vào commit đó và điền sha vào PR code.
