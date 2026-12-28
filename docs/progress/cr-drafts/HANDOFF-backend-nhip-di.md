# HANDOFF backend · Nhịp đi của phương án (RD-62)

> Trạng thái: **Sang duyệt 28/12/2026** (CR-015 S1–S5). Đối chiếu `travel-backend` `origin/main` `0334072` và nhánh `backend/feat/task-138-ba-nhip-di` ngày 28/12/2026, spec ghim `faced10` (đã gồm PR travel-spec #168).
> Nguồn: CR-015 · `itinerary-api.md` v0.14 §2.4, §3.2 · CASC-E-038 · phiếu backend TASK-138 → TASK-140.
> Contract: **không sửa thêm**. v0.14 đã đủ field; handoff này chỉ chốt các điểm còn chờ và điều App cần kiểm trên staging.

## Tóm tắt
App cần `pace` ở mỗi phương án để RD-62 hiện "Khám phá nhiều / Vừa phải / Thong thả" thay cho "Phương án 1, 2, 3". Đặc tả đã có đủ ở TASK-140; Backend làm theo phiếu, không cần yêu cầu mới.

## Hiện trạng (28/12/2026)
- `main`: `GET …/plan-jobs/{jobId}/options` trả `id`, `jobId`, `rank`, `kind` + bản chụp; **không có `pace`**. `rank` còn theo `PlanRanker` (trong ngân sách trước, tổng đã biết cao hơn trước).
- TASK-138: đang ở nhánh, 7 commit, chưa merge. TASK-139, TASK-140: chưa có nhánh.

## Đã chốt (Sang, 28/12/2026)
1. **S1:** duyệt phương án B. Ba phương án là ba nhịp đi; ngân sách là thông tin trên từng phương án, không quyết định thứ tự. Không dùng nhãn Tiết kiệm, Cân bằng, Thoải mái.
2. **S2:** trần số nơi mỗi ngày 4 / 3 / 2 và bảng ngày ngắn ở CR-015 §5.1.
3. **S3:** `rank` đổi nghĩa thành thứ tự theo nhịp: `packed` → `balanced` → `relaxed`, thiếu nhịp thì dồn lên. **App ACK CASC-E-038** (xem "Việc phía app" mục 1).
4. **S4:** chỉ dựng được 1–2 nhịp thì trả đúng 1–2 phương án, không gắn nhãn nhịp chưa đạt.
5. **S5:** mục tiêu giảm ngày hết lịch sớm chỉ áp cho Khám phá nhiều và Vừa phải; Thong thả chỉ ghi số.

## App đọc gì (chỉ nhắc lại contract v0.14 §3.2)
| `pace` | App hiện |
|---|---|
| `packed` | Khám phá nhiều |
| `balanced` | Vừa phải |
| `relaxed` | Thong thả |
| `null`, thiếu khoá, giá trị lạ | Phương án {rank} |

- `kind = alternative` ⇒ `pace = null`.
- Phương án tạo trước v0.14 ⇒ `"pace": null` (có khoá), giữ `rank` đã lưu (TASK-140 FR-T140-3).

## Backend xong khi
- [ ] TASK-138, 139, 140 merge vào `main` và lên staging.
- [ ] Tạo lượt mới cho chuyến 1 ngày: `GET …/options` trả 3 phương án `valid`, `pace` lần lượt `packed`, `balanced`, `relaxed`, `rank` 1, 2, 3.
- [ ] Lượt chỉ dựng được 2 nhịp: 2 phương án, `rank` 1, 2 liên tục, `pace` là hai nhịp thật.
- [ ] Lượt không có phương án hợp lệ: 1 phương án `kind = alternative`, `pace = null`.
- [ ] Phương án của lượt cũ (tạo trước khi lên staging): `"pace": null`, `rank` không đổi.
- [ ] OpenAPI staging `/v3/api-docs` có `pace` trong schema phương án.

Backend thấy điểm nào không làm được thì báo ở issue trước khi merge TASK-140.

## Việc phía app
1. **ACK CASC-E-038:** ghi vào `afp-ecosystem/progress/CASCADE-ALERTS.md` và `DECISIONS.md` qua PR travel-spec (submodule ở repo app chỉ đọc). App hiện chỉ sắp theo `rank` và bỏ qua field lạ, nên bản đang chạy không hỏng khi `rank` đổi nghĩa.
2. **Phiếu app cho RD-62** (cỡ chọn theo rule 11 khi viết): thêm `pace` vào `PlanOptionDto`; đổi tên thẻ ở `plan_option_mapper.dart` (đang cố định `'Phương án $rank'`); câu ngân sách theo CR-015 §5.6: còn khoản chưa có giá mà chưa vượt ⇒ "Phần đã tính nằm trong ngân sách". Đọc `rd-62-so-sanh-3-phuong-an.md`, `plan-compare.md` (đã sửa trong PR #168).
3. Viết được phiếu và code bằng mock theo contract ngay, không chờ staging (rule 09). Ca staging chờ mục "Backend xong khi".
