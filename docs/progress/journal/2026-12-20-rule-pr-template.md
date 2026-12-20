# 2026-12-20 · app/chore/rule-pr-template · Thân PR theo template của repo

Người chốt: Sang (chủ dự án).

## Bối cảnh

- Khi đóng TASK-003, nội dung PR soạn tự do, không theo `.github/pull_request_template.md` của travel-connect và travel-spec. Sang hỏi: "tại sao mở PR không theo template".
- Nguyên nhân: SpecFlow đã quy định (travel-spec `docs/specflow/WORKFLOW.md` §4 dòng 249, `NEW-FEATURE-WORKFLOW.md` dòng 67: thân PR theo template từng repo) nhưng rule 06 của repo này chỉ nói tiêu đề PR, skill `finish-task` không có bước soạn PR.

## Câu chốt nguyên văn

> "sửa rule luôn theo specflow"

Ghi nhận: Sang chốt sửa rule theo SpecFlow → thêm mục "Thân PR" vào `.claude/rules/06-commit-style.md` và bước "Soạn PR" vào `.claude/skills/finish-task/SKILL.md`. Không treo luật nào.

## Nội dung

- Rule 06: chép nguyên khung template của repo nhận PR; đọc file template mỗi lần; ô checkbox chỉ tick khi có bằng chứng; Review là kết luận của lần sửa cuối; sha submodule `specs/` không điền giả; "Cần anh/chị nhìn" đúng một câu; không ghi công (rule 10).
- `finish-task`: sau DoD, đọc template, điền đủ, review lần sửa cuối phải có kết luận, PR spec merge trước rồi ghim `specs/`.
- Nội dung PR của TASK-003 đã soạn lại theo template trong cùng phiên.
