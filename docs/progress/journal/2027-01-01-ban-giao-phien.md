# 01/01/2027: bàn giao các phiên đang chạy sang máy khác

> Ghi nhận: Sang chốt bàn giao toàn bộ các phiên, đưa lên GitHub để máy khác chạy tiếp, tạm ngưng các phiên ở máy cũ vì hết pin.
> Chi tiết từng việc nằm ở thân PR và journal trên nhánh của việc đó. File này chỉ cho biết làm gì trước, chỗ nào dễ vướng.

## Dựng máy mới

```bash
git clone --recurse-submodules https://github.com/AI-First-Travel-Planner/travel-connect.git
cd travel-connect
fvm install && flutter pub get --enforce-lockfile
```

Ba thứ không có trên GitHub, phải chép tay từ máy cũ, không commit:

| Tệp | Thiếu thì sao |
|---|---|
| `config/vietmap.local.json` | Bản đồ báo "Không tải được bản đồ." |
| `android/key.properties` | Bản release ký bằng khoá debug, không phát hành được |
| Tệp khoá ký mà `key.properties` trỏ tới | Như trên |

Mỗi việc một phiên riêng, mở đúng nhánh trong bảng dưới. Sang dặn: không chạy `flutter test` cho các việc này, không tự merge.

## Việc cần làm tiếp

| Thứ tự | Việc | PR app | PR spec | Đang ở đâu | Bước kế tiếp |
|---|---|---|---|---|---|
| 1 | TASK-192, ảnh nơi ở Check-in (RD-50) | #397 `app/feat/task-192-anh-noi` | chưa có | Xong mã, review APPROVE | Sang thử staging rồi merge; sửa `rd-50-check-in.md`, `TASK-192.md` ở travel-spec theo cuối journal của nhánh |
| 2 | TASK-187, tìm bạn theo một phần tên (RD-03) | #396 `app/feat/task-187-tim-theo-ten` | không thấy PR đang mở | Xong mã, review APPROVE; ba điểm sửa sau review chưa review lại | Review lại phần sửa, Sang thử staging rồi merge |
| 3 | TASK-034, tour quanh điểm đến (RD-19) | #400 nháp `app/feat/noi-tour-rd-19` | không thấy PR đang mở | Có mã; review lượt 1 REQUEST CHANGES, đã sửa ở `9a4db233`, `5dc8d301` | Chạy `flutter analyze`, build debug dev, dashboard `--check`; review lại hai commit cuối |
| 4 | TASK-197, trả lời, thả tim, thu hồi, sao chép tin (RD-03) | #398 nháp `app/feat/task-197` | #314 | Phiếu PASS, chưa có mã | Merge #314, ghim `specs/`, rồi `/implement-task TASK-197` |
| 5 | TASK-175, email liên hệ của tài khoản số điện thoại (RD-39) | #399 nháp `app/feat/task-175` | #315 nháp | Phiếu đã sửa sau hai lượt NEEDS-FIX, chưa chấm lại; chưa có mã | `/task-review TASK-175` |
| 6 | TASK-236, bài của mình ở RD-10 | #401 nháp `app/feat/task-236` | #316 nháp | Phiếu đã sửa 7 điểm sau NEEDS-FIX, chưa chấm lại; chưa có mã | `/task-review TASK-236` |
| 7 | TASK-235, dán link mở chuyến (RD-11) | #403 nháp `app/feat/task-235` | #317 nháp | Phiếu đã viết, chưa chạy `/task-review`; chưa có mã | `/task-review TASK-235` |

Phiếu chưa PASS thì chưa được code (rule 11).

## Chỗ dễ vướng

- **Trùng số `SP-76`**: ba nhánh spec `app/spec/task-197`, `app/spec/task-235`, `app/spec/task-236` cùng thêm `SP-76` cho ba ca khác nhau. Ghi nhận: Sang chốt 01/01/2027 "đồng ý, giữ SP-76 cho 197, đổi 235 và 236" → TASK-197 giữ `SP-76`, TASK-235 đổi thành `SP-77`, TASK-236 đổi thành `SP-78`; sửa cả `TEST_PLAN.md` và phiếu ở nhánh spec của từng việc.
- **#396 và #397** cùng sửa `debug_log_redactor_test.dart`: PR vào sau giữ cả hai đoạn.
- **#396, #400 và TASK-236** có thể đụng nhau ở hai file `community_navigator.dart`: PR vào sau gộp `main` trước.
- `specs/` ở nhánh app của TASK-197, TASK-235, TASK-236 chưa ghim commit mới vì PR spec chưa merge. Merge PR spec trước, ghim sau.

## Chờ Sang chốt

| Việc | Câu hỏi | Chặn |
|---|---|---|
| TASK-034 | Bản prod có hiện tour mẫu không? Ô tìm và chip điểm đến ở RD-19 chưa có trong design, giữ hay bỏ? Có chấp nhận commit `7a796c6a` gộp test và mã không? | Merge #400 |
| TASK-197 | "Thu hồi" xoá hẳn tin ở cả hai phía, không hỏi lại, chưa có "Hoàn tác" (§11 A2), có duyệt không? | Nên chốt trước khi code |
| TASK-175 | Gặp `403 ACCOUNT_NOT_REGISTERED` thì về trang chào hay mở thẳng ô đăng nhập (§11 Q3)? | Không |
| TASK-187 | Đổi câu "Kiểm tra lại tên người dùng rồi tìm lại." thành "Kiểm tra lại tên rồi tìm lại." không? | Không |

## PR cũ còn mở, không thuộc các phiên trên

- #391: ghi sổ bản staging 42, 44, 45, không xung đột.
- #301: kết quả SP-43 trên máy thật, đang xung đột với `main`. Journal TASK-179 trên `main` vẫn ghi SP-43 chưa làm, nên cần gỡ xung đột rồi gộp.
- #292: ghim spec `c6216ac`, đang xung đột. Bản ghim của `main` (`b6ea455`) đã gồm commit này; chỉ còn ba dòng journal cần xem trước khi đóng.
- travel-spec #312 (TASK-230, nhánh `backend/`): đang xung đột với `main`.

## Còn ở máy cũ, không cần chuyển

- `C:/tc-build/chi-tieu`: 35 file chưa commit, bản làm dở của Chi tiêu RD-22. `main` đã có Chi tiêu theo TASK-226 đến 229 và BUG-065, nên không đẩy bản này. Chưa so từng dòng; thư mục vẫn giữ nguyên.
- `C:/tc-build/tim-nguoi`: hai phần của nhánh này là TASK-187 (#396) và TASK-192 (#397).
- Các nhánh `bug-037-038`, `bug-055-057-la-ca`, `task-112`, `task-138`, `task-227`, `task-228`, `chay-ca-bo-khi-build-giao` còn commit cục bộ chưa đẩy. Việc tương ứng đã vào `main` qua commit khác; chưa so từng dòng, nhánh vẫn giữ nguyên.
- Ba stash ở travel-connect và hai stash ở travel-spec: giữ nguyên.
