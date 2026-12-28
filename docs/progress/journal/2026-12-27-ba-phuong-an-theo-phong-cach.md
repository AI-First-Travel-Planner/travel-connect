# 2026-12-27 — Ba phương án theo phong cách Tiết kiệm · Cân bằng · Thoải mái

> **Đã thay 28/12/2026:** Sang chốt theo CR-015 (nhịp đi: Khám phá nhiều → Vừa phải → Thong thả). Xem `2026-12-28-nhip-di-cr-015.md`; đừng làm theo hướng dưới đây.

## Bối cảnh

Màn RD-62 "Bạn thích lịch nào" (chuyến Hội An, ngân sách 5.000.000 đ): ba phương án đều "Ước tính chưa đủ", chưa gồm ăn uống, nơi ở, vé tham quan, di chuyển; thứ hạng theo `PlanRanker` (travel-backend `origin/main` c0e521b) là tổng đã biết cao nhất trước, nên phương án 1 chỉ là phương án tìm được nhiều giá nhất. Đọc mã Backend thấy: `PlanCostInputs` gán mọi chặng nội thành `UNKNOWN`; `DiningChoices` không xét giá, không loại quán bar ở bữa trưa; `data/places/hoi_an.json` có giá ở 1/9 nơi ở, 8/23 quán, 8/29 điểm tham quan.

## Lời chốt (Sang, nguyên văn câu trả lời)

- "tôi muốn 3 phương án theo kiểu tiết kiệm, vừa phải, thoải mái tức là vừa chi phí vừa lịch hoạt động dày hay ít"
- Nhịp độ: "tiết kiệm thì chi phí thấp, lịch thưa, còn thoải mái thì chi phí cao, lịch dày nhiều hoạt động ăn uống thoải mái"
- Nhãn mức giữa: "Cân bằng" (khớp enum `balanced` ở `account.md` §TravelStyle; chip Trang chủ "Vừa phải" phải đổi theo)
- Thứ tự trên RD-62: cố định Tiết kiệm → Cân bằng → Thoải mái, gắn nhãn "Gợi ý cho bạn" cho một phương án

## Luật bị treo

Không. Đây là hướng cho CR: đổi BRULE-ATP-17, 37, 47 và OBJ-ATP-20 (BRD), `itinerary-api.md` §3.2, §3.7 (contract, cần bump + `CASC-E`), prompt `plan-options`, `PlanRanker`, `DiningChoices` (Backend), design RD-62. Chưa code.

## Việc tiếp

- Viết bản nháp CR + handoff Backend trong `cr-drafts/` khi Sang yêu cầu.
- Việc cỡ S tách riêng: chip Trang chủ "Vừa phải" → "Cân bằng".
