<!-- Tiêu đề: (app) feat(TASK-NNN): … — travel-spec docs/specflow/TRACEABILITY.md §4 -->

## Spec

- TASK: `afp-app/docs/specs/tasks/TASK-NNN.md` — submodule `specs/` ghim ở commit `<sha>`
- Feature / FR: F-GDn-xx · FR-AP-xx
- Contract (nếu có): `api-contracts/<file>.md` vX.Y — chạy bằng mock hay backend thật
- Màn: `afp-design/app/pages/<page-slug>.md`

## Thay đổi

<ảnh trước/sau, cây file hoặc pseudocode — chỉ thứ cần để hiểu>

## Bằng chứng

- [ ] `test(TASK-NNN)` đỏ trước, `feat(TASK-NNN)` xanh sau — <link commit / log>
- [ ] CI xanh (build + test)
- [ ] Chỉ đụng file trong §12 của TASK
- Coverage: toàn hệ __% (ngưỡng ≥70%) · luồng tạo chuyến đi / xoá tài khoản __% (ngưỡng ≥85%)

## Review

- Agent `reviewer`: APPROVE / REQUEST CHANGES — <dán kết luận 9 mục>
- [ ] Chạm module critical (đăng nhập · xoá tài khoản · Data safety · hiển thị phương án AI · chi phí FL-13) → Sang đọc kỹ toàn bộ diff (không lướt) trước khi merge
- Người duyệt: @Sang-Dev-IT
- [ ] PR do Sang mở (⚖️ kiêm vai: người viết = người duyệt) → dán kết luận agent phản biện

## Cần anh/chị nhìn

<đúng một câu>
