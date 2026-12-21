# 2026-12-20 · Bỏ chụp ảnh thật ở các bước test

## Quyết định

- Ghi nhận: chủ dự án chốt bỏ yêu cầu chụp ảnh thật ở các bước test.
- Phạm vi: quy tắc test/review UI trong `.claude/rules` và checklist reviewer.
- Giữ nguyên: test Flutter, integration, lint, build và lệnh chạy app trên máy thật hoặc giả lập.
- Không còn yêu cầu `adb exec-out screencap` hoặc ảnh thật trong checklist nghiệm thu test.
- Không đổi luồng app, spec nghiệp vụ hoặc contract.