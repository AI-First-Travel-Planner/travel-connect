---
name: finish-task
description: Dùng khi user gõ /finish-task.
---
<!-- GENERATED FROM KNOWLEDGE v1.7 — thuộc governance SpecFlow team; replace bằng bản official từ template repo khi có -->
# Skill: finish-task
> Bản fallback gen theo spec H5 — đối chiếu template repo official khi có.
## Protocol
Chạy DoD checklist: full test, build, JOURNAL, commit prefix, TEST_PLAN nếu cần → tick từng mục có evidence.
## Gate chính
Mọi mục PASS mới đóng task

## Soạn PR (sau khi DoD PASS)
1. Đọc `.github/pull_request_template.md` của từng repo nhận PR (travel-connect cho code, travel-spec cho phiếu) — rule 06 mục "Thân PR".
2. Điền đủ từng mục của template, tiêu đề `(hệ) <dòng commit chính>`. Ô checkbox chỉ tick khi có bằng chứng; thiếu thì để trống + lý do.
3. Review của lần sửa cuối phải có kết luận; chưa có ⇒ chạy agent `reviewer` trước, hoặc ghi rõ trong mục Review.
4. PR spec merge trước; sau đó ghim submodule `specs/` vào commit đó và điền sha vào PR code.
