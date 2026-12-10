---
name: deploy
description: Dùng khi user gõ /deploy.
---
<!-- GENERATED FROM KNOWLEDGE v1.7 — thuộc governance SpecFlow team; replace bằng bản official từ template repo khi có -->
# Skill: deploy
> Bản fallback gen theo spec H5 — đối chiếu template repo official khi có.
## Protocol
Quality gate theo track (local: test · APK staging ở GĐ1, GĐ2: build release + smoke máy thật · track Google Play từ GĐ3 — internal/closed testing: + build release AAB + smoke máy thật · production: + đủ `specs/afp-app/docs/specs/RELEASE-GOOGLE-PLAY.md`) → production: hỏi CONFIRM PROD chờ gõ đúng → tải AAB lên track → ghi docs/progress/DEPLOYS.md (version code, track, AAB trước để hồi lui).
## Gate chính
CONFIRM PROD bắt buộc (P4)
