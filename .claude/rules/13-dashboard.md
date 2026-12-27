# 13 — Mọi việc phải lên dashboard nối API

> Sang chốt 27/12/2026: "thống nhất lại tất cả các task hay việc gì làm thì phải cập nhật lên dashboard theo dõi nối api". Vết ở `docs/progress/journal/2026-12-27-dashboard-bat-buoc.md`.

Dashboard (`scripts/dashboard/`) là nơi duy nhất theo dõi việc nối API. `TONG-HOP-NOI-API.md` chỉ còn là bản chụp cũ.

## Khi nào cập nhật

Trong **cùng PR** với việc đó, không để sau:

| Việc | Sửa ở đâu |
|---|---|
| Viết phiếu mới, đổi số phiếu | `JOBS` (và `SCREENS`, `ROUTE_USE` nếu có) trong `data.mjs`; dòng mã F ở `CHECKLIST-TINH-NANG.md` |
| Xong phiếu, xong màn, nối thêm route | Tình trạng màn ở `SCREENS`; gỡ khỏi `JOBS`; mã F và bảng màn ở checklist |
| Mở, đóng BLOCKERS; staging có hoặc thiếu route, field | `WAIT`; `ROUTE_USE` cho route mới |
| Lên kế hoạch cho màn chưa có phiếu | `JOBS` cột "Cần viết phiếu" |
| Việc không có phiếu nhưng đổi tình trạng màn, route, mã F | Như trên, theo phần bị đổi |

Danh sách phiếu, bug và trạng thái của chúng, route staging, route app đã gọi: bộ sinh tự lấy, không ghi tay.

## Kiểm trước khi mở PR

```bash
git fetch origin && node scripts/dashboard/build.mjs --check
```

Mã 1 là còn chỗ chưa cập nhật (lệnh in ra từng chỗ): sửa hết rồi mới mở PR. Việc của phiếu đang mở PR chỉ được coi là "đã vào main" sau khi merge, nên lệnh có thể báo ở lần chạy kế tiếp; phiên nào thấy thì sửa luôn trong PR của mình.
PR chỉ sửa chữ, không đổi phiếu, màn, route hay blocker thì chỉ cần lệnh thoát mã 0.
