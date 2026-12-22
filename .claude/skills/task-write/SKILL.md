---
name: task-write
description: Dùng khi user gõ /task-write TASK-NNN — cân ngân sách, tách nếu quá to, rồi viết lại task thành FRS đầy đủ.
---
<!-- AUTHORED LOCALLY 2026-07-09 · rev v2 2026-08-10 (ngân sách + Chain + Parallel có bằng chứng) — KHÔNG thuộc KNOWLEDGE v1.7 generator; đề xuất merge vào template repo official (xem ../nexlab-reference/specflow-generator/knowledge/specflow-task-skills-v2-proposal.md). -->
# Skill: task-write
> Mục đích: nâng 1 task card ngắn (Description + AC + Test + Files) thành **FRS đầy đủ**, nhất quán với PRD/architecture/TEST_PLAN/design/contract của hệ — và **giữ task đủ nhỏ để chạy song song**.

## Đối tượng đọc (viết cho cả 2)
- **BA/PM review**: tầng nghiệp vụ đọc hiểu được, không cần biết code.
- **Claude Code /implement-task**: tầng kỹ thuật (endpoint/field/error code/ADR/Files) đủ để code không phải tự chế.

## Chọn cỡ trước (rule 11)
- Ngưỡng và dấu hiệu L: chỉ theo rule 11.
- **Cỡ S** → không viết phiếu, báo user và dừng skill.
- **Cỡ M** → dùng **Chế độ gọn** ngay dưới; **không chạy Bước 0**, cổng 5 "vẫn trong ngưỡng M" thay cho nó; bỏ Template FRS 12 mục và `/task-review`.
- **Cỡ L** → chạy đủ phần còn lại của skill này (từ Bước 0).

## Chế độ gọn (cỡ M) — phiếu ≤6 KB
1. Đọc phiếu cũ, **giữ nguyên AC và Test Cases đã có** (hard rule #3). Giữ nguyên mà phiếu vượt 6 KB ⇒ nâng cỡ L.
2. Chỉ grep đúng đoạn cần trong PRD, contract, design page; không đọc nguyên file.
3. Viết 6 mục, mỗi mục ngắn. Contract và design chỉ **dẫn chiếu** (`file §mục`), không chép lại field:
   ```
   # TASK-NNN: <tiêu đề>
   **Cỡ**: M · **Nhóm việc** · **Dependencies** (loại + lý do) · **Parallel** (kèm kết quả task-collision.sh)
   ## 1. Phạm vi          — làm gì · không làm gì (≤5 dòng)
   ## 2. Truy vết         — 1 bảng: FR/F · design page · contract endpoint (file §mục)
   ## 3. AC (EARS)        — WHEN … THE SYSTEM SHALL … (≤8 dòng, có 4 trạng thái nếu có màn)
   ## 4. Test cases       — ≥3 (có màn: ≥4, mỗi trạng thái một case), mỗi case 1 dòng: tình huống → kết quả mong đợi
   ## 5. Files            — đường dẫn đầy đủ từ gốc repo, `path — tạo mới|sửa`
   ## 6. Câu hỏi mở       — field contract thiếu, giả định (trống thì ghi "không")
   ```
4. **Tự soát 5 cổng** (thay `/task-review`). Ghi 5 dòng PASS/FAIL vào journal `docs/progress/journal/YYYY-MM-DD-task-NNN.md` (phiên implement đọc ở đây, hard rule #7), không ghi vào phiếu:
   1) truy vết có thật, gồm design page + export có thật nếu có màn (rule 08) · 2) field/endpoint/mã lỗi có trong contract · 3) AC kiểm được, đủ 4 trạng thái nếu có màn · 4) Files đầy đủ + kết quả `task-collision.sh` · 5) vẫn trong ngưỡng M, không có dấu hiệu L.
   FAIL cổng 2 hoặc 5 ⇒ nâng cỡ L.
5. Trình user duyệt → commit `spec(TASK-NNN)`.

## Bước 0 — Ngân sách & Tách (cỡ L: CHẠY TRƯỚC, không bỏ qua)

> Task to là thứ đắt nhất: nó chiếm trọn một session dài, đụng nhiều file, và chặn mọi task khác cùng vùng. Ngân sách dưới đây tồn tại để việc song song là **thuộc tính có sẵn**, không phải thứ dán nhãn sau.

**Ngân sách 1 task** (chuẩn SpecFlow `M ≤16h` là trần tuyệt đối; đây là ngân sách siết của repo):

| Chiều | Trần |
|---|---|
| Công | **≤8h** (`Complexity` XS/S/M — L bị cấm) |
| File chạm (§12) | **≤24** |
| FR-T{NNN}-k | **≤6** |
| Endpoint API | **≤3** |
| Màn hình | **≤2** |

Ước từ card + PRD TRƯỚC khi soạn. Vượt **≥1 trần** → **KHÔNG viết FRS vào một file**. DỪNG, trình phương án tách, chờ user approve rồi mới viết N file (đây là spec change — gate `new-spec`, rule 01).

### Cắt thế nào (theo thứ tự ưu tiên)
1. **Vertical slice theo endpoint / theo màn** — mặc định. Mỗi task = 1 endpoint (hoặc 1 màn) + DTO + test của chính nó ⇒ §12 rời nhau ⇒ `Parallel: yes` có thật.
2. **Theo ranh giới file** khi không cắt được theo endpoint: chia sao cho §12 của các task con giao nhau = ∅.
3. **Nền dùng chung tách thành task đầu chain** (`blocks` các task còn lại) — chỉ khi phần nền thật sự dùng lại ≥2 nơi. Task nền phải nhỏ và tự đứng được, KHÔNG ôm luôn endpoint/màn đầu tiên.

### Hai kiểu cắt SAI (từ chối, cắt lại)
- **Cắt theo tầng** ("task chỉ repository", "task chỉ DTO", "task chỉ test"): phá trace `FR↔TASK` 2 chiều, và không task nào giao được giá trị đo được. Tầng là chiều dọc của MỘT task, không phải ranh giới giữa các task.
- **Cắt để lách gate** (split-attack): mỗi task con BẮT BUỘC tự trace ≥1 FR/US và tự có ≥3 Test Case. Không đạt = cắt sai, gộp lại.

### Trước khi ghi một dependency, thử gỡ nó
1. **contract** chưa có? → contract đã pin version chưa? Pin rồi thì **mock-first** gỡ được: ghi `TASK-X (contract, đã pin vN → chạy bằng mock)` và giữ `Parallel: yes`.
2. **file** đụng chung? → đổi ranh giới task (tách file, thêm file mới) cho hết đụng. Gỡ được thì không còn là dep.
3. **data** (chờ seed/migration)? → tách seed thành task đầu chain.
4. Chỉ khi không gỡ được mới ghi `blocks` — thứ tự cứng, chấp nhận mất song song.

## Grammar header (BẮT BUỘC với task mới hoặc task đang viết lại)

```
# TASK-NNN: <tiêu đề>
**Complexity**: XS|S|M · **Nhóm việc**: {Nền|Luồng AI|Must còn lại|Hoàn thiện|GĐ2|GĐ3} · **Estimate**: ~Nh · **Session**: 1 Claude Code session
**Chain**: none | CH-{NNN}-{slug} ({i}/{n})
**Dependencies**: none | TASK-XXX (blocks|contract|file|data) — <lý do 1 dòng>[ · TASK-YYY (…) — … ]
**Parallel**: yes — <§12 rời hoàn toàn mọi task cùng nhóm việc, đã kiểm bằng lệnh> | no — <file trùng + TASK trùng>
```

- **`Chain`** = chuỗi task anh em có quan hệ, tên theo mã task gốc + slug, kèm thứ tự `(i/n)`: `CH-049-cms-editor (2/3)`. Đây là chỗ thể hiện quan hệ "1.1 / 1.2" — **KHÔNG** đổi mã file thành `TASK-049.1` (vỡ `feat(TASK-NNN)` commitlint rule 06, branch `feat/task-049`, và mọi grep `TASK-\d{3}` đang chạy). Mọi thành viên cùng chain phải tham chiếu chéo nhau, `n` khớp nhau.
- **4 loại quan hệ** trong `Dependencies` — bắt buộc ghi loại, vì mỗi loại gỡ một kiểu: `blocks` (thứ tự cứng) · `contract` (gỡ bằng mock) · `file` (gỡ bằng đổi ranh giới) · `data` (gỡ bằng tách seed). Dep chéo hệ ghi kèm hệ: `TASK-012 (afp-app) (contract) — …`.
- **`Parallel` CẤM để trần `yes`/`no`** — phải kèm mệnh đề chứng minh. `yes` chỉ hợp lệ khi (a) không còn dep `blocks`/`data` chưa xong VÀ (b) §12 giao ∅ với mọi task cùng `Nhóm việc`.
- Task cũ chưa theo grammar này: chỉ nâng cấp header khi đang viết lại chính task đó — KHÔNG sửa dạo hàng loạt.

## Protocol
1. Đọc `specs/afp-app/docs/specs/tasks/TASK-NNN.md` hiện có. **GIỮ NGUYÊN, KHÔNG đổi**: mọi **Acceptance Criteria (EARS)** và **Test Cases** đã có (giá trị kỳ vọng bất khả xâm phạm — hard rule 3). Chỉ được **BỔ SUNG**, không sửa/xoá giá trị cũ. Header: giữ tiêu đề + mã task; các trường metadata được **nâng cấp theo grammar trên** (thêm `Chain`, thêm loại quan hệ, thêm mệnh đề `Parallel`) — nâng cấp là thêm thông tin, không phải đổi giá trị.
2. **Chạy Bước 0** (ngân sách + tách + gỡ dep). Vượt trần → dừng ở đây, không sang bước 3.
3. Đối chiếu nguồn (CHỈ dùng dữ kiện có thật — không tự chế):
   - `specs/afp-app/docs/specs/PRD.md` — FR / US / NFR IDs + AC bổ sung + scope in/out.
   - `specs/afp-app/docs/specs/architecture.md` — ADR liên quan, luồng dữ liệu.
   - `specs/afp-app/docs/specs/TEST_PLAN.md` — map smoke path (SP-*) + automation layer.
   - `specs/afp-ecosystem/prd/PRD-GDn.md` — feature chi tiết `F-GDn-xx` + AC; `specs/Docs-BA/BRD-ai-travel-planner.md` — mã BR/FR/BRULE/AC gốc.
   - `specs/afp-ecosystem/api-contracts/*.md` + `registry.md` (rule 09) — endpoint/field/error code.
   - **rules** — `.claude/rules/03-structure.md` (feature-first, luật lớp) + `04-conventions.md` (dữ liệu thiếu, 4 trạng thái) + `08-design-spec.md` (luật cứng UI).
   - **design** — `specs/afp-design/app/MASTER.md` + `specs/afp-design/app/pages/{page}.md` + `specs/afp-design/app/exports/` (rule 08): màn, component, token, 4 trạng thái.
4. Điền **Template FRS 12 mục** (bên dưới), giữ đúng thứ tự + header.
5. Guardrails khi soạn:
   - KHÔNG tự chế endpoint/field/error code ngoài contract (rule 09) → thiếu/mâu thuẫn → ghi vào mục **11. Giả định & Câu hỏi mở** (hoặc escalation), tuyệt đối không bịa.
   - **Mục 5 chỉ TRÍCH endpoint App tiêu thụ** từ contract (method · path · field dùng tới); không thêm field.
   - **Task có màn** (rule 08): §4 trỏ đúng design page + export; §10 có ≥1 case kiểm 4 trạng thái.
   - **Field FE cần nhưng contract pin CHƯA có** → KHÔNG tự thêm field vào FRS; ghi ở mục **11. Giả định & Câu hỏi mở** + escalation rule 09 (đổi contract = cascade PR ecosystem). FRS chỉ TRÍCH field đã có trong contract.
   - KHÔNG đổi giá trị kỳ vọng trong AC/Test Cases (rule 03) — chỉ thêm case/AC mới nếu FRS hé lộ khoảng trống.
   - KHÔNG quyết định kiến trúc mới (rule 06) — bám ADR đã có; phát sinh → DỪNG, nêu 2 option.
   - Chuỗi nghiệp vụ viết để BA/PM hiểu; chi tiết kỹ thuật gom ở mục 5/7/12.
6. **Tính đụng độ file — bằng lệnh, không phỏng đoán.** §12 phải ghi đường dẫn ĐẦY ĐỦ từ gốc repo (ghi tắt `env.ts` thay vì đường dẫn đầy đủ từ gốc hệ = collision lọt lưới). Sau khi viết xong §12:
   ```bash
   bash .claude/skills/_shared/task-collision.sh "<giá trị Nhóm việc>" TASK-NNN
   ```
   - Ra "không có" → ghi `Parallel: yes — §12 rời hoàn toàn (đã kiểm bằng task-collision.sh)`.
   - Ra danh sách → hoặc đổi ranh giới task cho hết trùng, hoặc ghi `Parallel: no — đụng <file> với <TASK>`. Cấm ghi `yes` rồi giải thích sau.
7. Đây là **thay đổi SPEC** → theo gate new-spec: draft → CHỜ approve → commit `spec:(TASK-NNN)`. Không ghi đè/không commit khi chưa được duyệt (rule 01: no spec, no code).
8. Chạy `/task-review TASK-NNN` để tự kiểm trước khi trình duyệt — verdict phải **PASS** (không còn gap route/contract/FE/ngân sách/song song) mới đủ điều kiện `/implement-task`.

## Template FRS 12 mục
```
# TASK-NNN: <tiêu đề>            ← giữ mã + tiêu đề; metadata theo §Grammar header
**Complexity** · **Nhóm việc** · **Estimate** · **Session**
**Chain** · **Dependencies** (có loại quan hệ) · **Parallel** (có mệnh đề chứng minh)

## 1. Mục đích & Phạm vi        — giao gì; ranh giới in/out-of-scope ở cấp task
## 2. Truy vết                   — bảng: FR · US+Journey · NFR · ADR · design page(s) · contract CONSUME (pin) · consumer(s) từ cột Consumers · **Chain** (task anh em + vai trò từng cái)
## 3. Yêu cầu chức năng          — đánh số FR-T{NNN}-k (≤6), diễn giải hành vi chi tiết
## 4. Giao diện & Trạng thái     — màn/bước + design page ref + 4 trạng thái chuẩn (loading/empty/error/offline)
## 5. Giao diện tích hợp & Dữ liệu — endpoint (path theo `_conventions.md` §2); task chạm API BẮT BUỘC: REQUEST từng field (tên·kiểu·required|optional·ràng buộc/enum) + RESPONSE interface (tên·kiểu·nullable, bọc envelope {success,data}) — TRÍCH contract (không copy nguyên, không thêm field ngoài)
## 5b. Data model & Migration   — App: chỉ khi chạm lưu cục bộ (FL-22 offline); task không chạm ghi "n/a + lý do"
- **Module sở hữu** (rule 03) — module không đọc thẳng bảng của module khác.
- **Model/bảng** (đề xuất đủ để viết schema ngay): field + kiểu + nullable, khoá, index/unique; enum lưu dạng chuỗi + validate ở biên; dữ liệu ngoài có `source` + thời điểm lấy (FL-31: gắn nhãn ước tính).
- **Diff với schema THẬT** trong mã nguồn — model nào đã có (chỉ thêm cột additive + nullable), model nào mới.
- **Migration**: tên + lệnh theo `05-commands.md`, forward-only; seed idempotent nếu cần.
- ⚠️ File schema dùng chung là file **cả nhóm việc cùng đụng** — ≥2 task cùng sửa ⇒ dep loại `file`: gộp phần schema về task đầu chain, hoặc xếp lượt và ghi `Parallel: no`.
## 6. Quy tắc nghiệp vụ & Biên   — rule + edge case (TTL, idempotency, merge 409, cache-label, emergency-first...)
## 7. Xử lý lỗi                  — bảng error_code (UPPER_SNAKE) → HTTP status · messageVi · messageEn · UX (đúng mã contract)
## 8. NFR liên quan             — chỉ NFR chạm tới + ngưỡng cụ thể
## 9. Acceptance Criteria (EARS) — GIỮ NGUYÊN mục cũ, chỉ thêm (WHEN … THE SYSTEM SHALL …)
## 10. Test Cases               — GIỮ NGUYÊN mục cũ, thêm case + map SP-* TEST_PLAN (≥3 case, task này tự đứng được)
## 11. Giả định & Câu hỏi mở    — carry 🟡A## / 🔴Q## / EB-## liên quan; contract thiếu / field FE thiếu ghi ở đây
## 12. Files to Create/Modify   — đường dẫn ĐẦY ĐỦ từ gốc repo, mỗi dòng `path — tạo mới|sửa`, KHÔNG glob/ghi tắt (đây là dữ liệu tính đụng độ, không phải văn mô tả)
```

## Gates
- **Ngân sách**: ≤8h · ≤24 file · ≤6 FR-T · ≤3 endpoint · ≤2 màn. Vượt ≥1 → phải tách thành chain + chờ approve, KHÔNG viết 1 file FRS.
- **Header theo grammar**: có `Chain` · `Dependencies` ghi loại quan hệ + lý do · `Parallel` có mệnh đề chứng minh (đã chạy `task-collision.sh`).
- Mỗi task con của chain tự trace ≥1 FR/US + tự có ≥3 Test Case (chống cắt-theo-tầng và cắt-để-lách).
- §12 đường dẫn đầy đủ, không ghi tắt (nếu không, gate song song vô hiệu).
- Giữ nguyên AC EARS + Test Cases (chỉ bổ sung) · không field/endpoint/error code ngoài contract (thiếu → Câu hỏi mở).
- **Mục 5 chỉ trích endpoint/field có trong contract** · mục 4 trỏ design page có thật (rule 08) + đủ 4 trạng thái.
- **Field FE cần mà contract chưa có → escalate (rule 09), KHÔNG tự thêm** — ghi mục 11, không bịa.
- **Task chạm lưu trữ → mục 5b bắt buộc** (module sở hữu + model + diff schema THẬT + migration); task không chạm ghi "n/a + lý do".
- **Task có AI → ≥1 eval case ở mục 10** (rule 07).
- **Task chạm API → mục 5 phải đủ** REQUEST (field·kiểu·required/optional) + RESPONSE interface (field·kiểu·nullable) + mục 7 error_code·HTTP status·messageVi/messageEn — TRÍCH contract, thiếu → Câu hỏi mở.
- Đủ 12 mục (+ 5b khi chạm DB) · mọi FR trong scope task được truy vết · không quyết định kiến trúc mới.
- Spec gate: draft → approve → `spec:(TASK-NNN)` (không code trước spec commit).

## Outputs
- `specs/afp-app/docs/specs/tasks/TASK-NNN.md` viết lại đủ 12 mục — hoặc (khi vượt ngân sách) **phương án tách + N task con trong 1 chain**, chờ approve.
- Kết quả `task-collision.sh` dán kèm làm bằng chứng cho `Parallel`.
- (sau approve) commit `spec:(TASK-NNN)` · kết quả `/task-review` kèm theo (phải PASS mới cho implement).
