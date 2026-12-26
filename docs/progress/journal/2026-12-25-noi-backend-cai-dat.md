# 2026-12-25 · Nối backend các màn Cài đặt (TASK-101, 102, 103)

Việc: Sang yêu cầu "nối backend các màn cài đặt". Đợt này viết phiếu, chưa code.

## Quyết định
Ghi nhận: Sang chốt 25/12/2026.
1. "Còn 2 công tắc" → RD-39e chỉ còn "Thay đổi trong chuyến" và "Người theo dõi và bài mới", đọc và lưu trên staging. Bốn loại còn lại ẩn, ghi handoff. Test cũ của công tắc bị ẩn đổi theo Type B.
2. "Ẩn và ghi handoff" → gỡ tám dòng không có API ở RD-39, RD-47.
3. "3 phiếu, đủ quy trình" → TASK-101, 102, 103 qua `/task-review`, PR ở travel-spec chờ duyệt, rồi mới code. Treo hard rule #4 (`00-authority` §C) cho việc viết ba phiếu trong một phiên.
4. Ghi nhận: Sang duyệt ba phiếu 25/12/2026 ("duyệt, mở PR cho nhánh app/docs/phieu-101-103"), gồm test Type B ở §10 và giả định ở §11 (câu phụ mới của hai công tắc). PR phiếu: travel-spec #141.

## Hiện trạng đối chiếu staging (`/v3/api-docs`, 25/12)

| Phần | Staging | App |
|---|---|---|
| Hồ sơ du lịch, tên, email, gửi lại email xác minh, xoá tài khoản | Có | Đã nối |
| Đăng xuất | `POST /account/sign-out` | Chưa nối: chỉ dọn trạng thái trên máy → TASK-015 (B-07). Bản đầu ghi nhầm là đã nối |
| Người đã chặn | `GET /community/me/blocks`, `PUT`, `DELETE /community/blocks/{accountId}` | Đọc bộ nhớ máy → TASK-101 |
| Loại thông báo | `GET`, `PATCH /notification/settings`, hai công tắc | Lưu trên máy → TASK-102 |
| Chính sách, điều khoản | `GET /account/legal`; hai trang trả 200 | Chữ mẫu, `example.com` → TASK-103 |
| Tám dòng khác | Không có | Gỡ ở TASK-103 |

## Ghi thêm khi viết phiếu
- Hai trong tám dòng đã là Won't từ 15/12: "Nhập mã giới thiệu" (F-14) và "Hiện trang cá nhân trên Google" (F-79). Gỡ hẳn, không đưa vào handoff.
- Staging chỉ đẩy "phương án AI xong" cho `tripChanges`, nên câu phụ "Khi có người sửa lịch, ghi chi tiêu" không đúng. Phiếu 102 đổi câu phụ (A1, Sang duyệt 25/12).
- Danh sách chặn thật chưa có người chặn từ RD-08 vì tab Khám phá còn dùng dữ liệu mẫu (B-17).
- App chưa nhận thông báo đẩy (FCM chờ ADR-AP), nên hai công tắc mới chỉ lưu lựa chọn.

## Còn mở
- RD-39 còn dòng chưa đúng PRD: "Ngôn ngữ" (trái AC-TK-11.3), "Tự động dịch bài viết", "Gửi báo cáo lỗi", "Vị trí", "Dùng khi mất mạng" chỉ ghi lựa chọn trên máy. Cần phiếu riêng (TASK-103 Q1).
- Trường cũ của `LaunchStore` dọn cùng B-16.

## Task-review
- Lần 1 (25/12, tự chấm, không chấm độc lập): cả ba PASS. Đã sửa trong lúc chấm: 102 sót test "Quyền riêng tư, Người đã chặn mở đúng màn"; 101 thiếu câu lỗi `COMMUNITY_PROFILE_NOT_FOUND`.
- Ngân sách: 101 có 19 tệp, 3 endpoint, 4 FR · 102 có 21 tệp, 2 endpoint, 4 FR · 103 có 12 tệp, 1 endpoint, 4 FR. Làm nối tiếp 101 → 102 → 103 vì chung tệp.

## TASK-101 · Người đã chặn (RD-47e)
- RD-47e đọc `GET /community/me/blocks` (20 người một trang), bỏ chặn bằng `DELETE`, hoàn tác bằng `PUT`. Không còn đọc `AppState`.
- Dòng chỉ mất khi máy chủ xác nhận. Mỗi lúc một thao tác; hoàn tác đợi thao tác đang chạy xong rồi đọc lại danh sách.
- `COMMUNITY_PROFILE_NOT_FOUND` khi bỏ chặn: bỏ dòng, không có Hoàn tác.
- Test cũ "e: bỏ chặn từng người" đổi theo Type B đã duyệt (phiếu §10).
- `build_runner` 2.17.2 lỗi ở bước biên dịch AOT trên máy này, phải thêm `--force-jit`. Dùng `--build-filter` khi chưa có `.dart_tool/build` thì nó xoá các tệp sinh khác; đã khôi phục từ git.
- Review lần 1: cần sửa. Đã sửa cả 6 góp ý, có test tái hiện: Thử lại hiện đang tải; hoàn tác sau khi rời rồi mở lại màn; trang cũ không ghi đè; báo bỏ chặn không đợi trang sau; lọc trùng trang đầu; context của dòng.
- Review lần 2: APPROVE. Kiểm sau rebase lên e249319: `flutter test --coverage` 1758 xanh, 31 bỏ qua; coverage toàn hệ 94,2%, tạo chuyến đi 96,4%, hồ sơ 93,8%; `flutter analyze` sạch. Spec ghim c063a82.

## TASK-102 · Loại thông báo (RD-39e), 26/12
- RD-39e đọc `GET`, lưu `PATCH /notification/settings`, còn hai công tắc. Công tắc máy chủ không trả thì ẩn. Không còn màn nào đọc `LaunchStore.pushKinds` (dọn ở B-16).
- Mỗi lúc một lần lưu, đang lưu thì khoá cả hai. Lỗi thì về như cũ, có "Thử lại"; câu báo gắn với màn, rời màn là mất.
- Rời màn khi đang lưu rồi mở lại vẫn thấy lựa chọn đang lưu. Hết phiên thì đọc lại: nghe `communitySessionProvider` ở `core`, vì `app.dart` ngoài phạm vi phiếu.
- Nhãn "Đang bật", "Đang tắt" ở RD-47 theo cùng nguồn; chưa đọc được thì không có nhãn.
- Test cũ đổi theo Type B đã duyệt (phiếu §10). Đã bỏ tám chuỗi của bốn công tắc ẩn.
- Kiểm: `flutter test --coverage` chạy hai phần, 1225 + 722 ca xanh; coverage toàn hệ 94,3%, tạo chuyến đi 96,5%, hồ sơ 93,8%; `flutter analyze` sạch. Staging: ca không token xanh; ca có token (TC-14) chưa chạy vì chưa có token tài khoản thử.
- `flutter build apk --flavor dev --debug` đạt, `check-android.sh devDebug` đạt. Review (9988567): APPROVE, 3 góp ý nhẹ, chưa sửa. Chờ Sang chốt: rời màn khi đang lưu mà lưu lỗi thì công tắc về như cũ, không có câu báo.

## TASK-103 · Văn bản pháp lý và gỡ dòng chưa có máy chủ, 26/12
- Ghi nhận: Sang gọi `/implement-task TASK-103` trong cùng phiên với TASK-102 → làm tiếp, treo hard rule #4 (`00-authority` §C).
- Ghi nhận: Sang chốt 26/12 hai điểm ngoài phiếu: (1) Type B cho ca "Cài đặt: liên kết chính sách và điều khoản mở đúng màn", "Đổi như ca g, h"; (2) "Cho sửa tệp này": `auth_legal_documents.dart` thêm tham số tuỳ chọn `onBusy` để "Thử lại" cũng có vòng chờ. Màn đăng ký không truyền nên không đổi.
- Bốn lối ở RD-39, RD-47 mở địa chỉ từ `GET /account/legal` bằng `AuthLegalDocuments`, qua `legalDocumentsProvider`. Rời màn thì bỏ lượt đang chờ và đóng câu báo có "Thử lại".
- Gỡ tám dòng, hai tấm trượt, màn "La Cà đang nhớ", `text_page_screen.dart` và các chuỗi chỉ dùng cho phần đó. `LaunchStore` giữ nguyên (B-16).
- Ngoài §12: `test/app/sign_out_test.dart`, `test/app/account_scope_test.dart` chỉ đổi cách chờ, giữ kỳ vọng. Màn Cài đặt ngắn lại nên vòng chờ của "Gửi lại email" còn sát mép màn, `pumpAndSettle` không dừng.
- Kiểm tại `93056a7` (đã rebase lên `6d88df2`): test chạy hai phần, 1256 + 718 ca xanh, không gồm `test/staging`; coverage toàn hệ 94,2%, tạo chuyến đi 96,5%, hồ sơ 93,3%; `flutter analyze` sạch; build debug `dev` và `check-android.sh devDebug` đạt.
- Review: APPROVE ở lần 3 (`93056a7`). Đã sửa ba lỗi về câu báo, đều có test tái hiện: mất câu lỗi khi tấm trượt che màn; rời màn đóng nhầm câu của việc khác; câu "Thử lại" sót lại khi có câu báo khác xen vào.
- Chưa làm: thử Custom Tab trên máy thật (SP-21), TalkBack. `rd-47-quyen-rieng-tu.md` còn tả các dòng đã gỡ, cần PR spec riêng.
