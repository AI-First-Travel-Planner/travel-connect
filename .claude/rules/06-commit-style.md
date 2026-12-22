<!-- GENERATED FROM KNOWLEDGE v1.7 — thuộc governance SpecFlow team; replace bằng bản official từ template repo khi có -->
# 06-commit-style.md — 9 prefixes (chuẩn v1.7)
feat(TASK-NNN) · fix(BUG-NNN) · test(TASK|BUG-NNN) · spec(TASK-NNN) ·
design({page}) · refactor({area}) · tweak({scope}) · docs({scope}) · chore({scope})
Quy tắc: test( trước feat( per task (cỡ S/M được gộp một commit, rule 11) · spec( commit riêng, không trộn code ·
sprint-close(SPRINT-N) dùng riêng cho retro auto-fill.
PR: tiêu đề BẮT ĐẦU bằng tiền tố hệ `(backend)` · `(app)` · `(ecosystem)` · `(design)` · `(ba)` (`docs/specflow/TRACEABILITY.md` §4). CHỈ tiêu đề PR; KHÔNG thêm `(tên-hệ)` vào subject commit. AI agent tạo PR = tự thêm.

## Thân PR — theo template của repo nhận PR (WORKFLOW §4, NEW-FEATURE-WORKFLOW)
- Chép nguyên khung `.github/pull_request_template.md` **của repo nhận PR**, giữ đủ mục, đúng tiêu đề và thứ tự mục; không tự viết khung khác. travel-connect: Spec · Thay đổi · Bằng chứng · Review · Cần anh/chị nhìn. travel-spec: Nguồn · Cascade · Review · Cần anh/chị nhìn.
- Đọc file template trước mỗi lần soạn PR (template có thể đổi); không soạn theo trí nhớ.
- Ô `[ ]` chỉ tick khi có bằng chứng (hash commit, log lệnh, kết luận review). Chưa có ⇒ để trống và ghi lý do ngay dòng đó (vd "chưa review lại sau khi sửa", "chờ CI").
- Mục Review dán kết luận review **của lần sửa cuối**. Sửa sau review mà chưa review lại ⇒ ghi rõ, chưa coi là đủ điều kiện merge.
- Mục Spec (travel-connect) ghi sha submodule `specs/` đang ghim; spec chưa merge ⇒ ghi "chờ PR spec merge", không điền sha giả.
- "Cần anh/chị nhìn": đúng một câu.
- Không footer, trailer ghi công (rule 10).
