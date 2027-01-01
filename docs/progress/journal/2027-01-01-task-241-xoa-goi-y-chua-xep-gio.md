# 01/01/2027 · TASK-241 xoá gợi ý chưa xếp giờ ở RD-63

- Ghi nhận: Sang giao 01/01/2027: "mỗi cái 1 session, làm nhanh, test ít thôi". Sau đó Sang chốt ở phiên điều phối (chuyển lời sang phiên này): "bo phieu het, code luon cho nhanh" → không viết phiếu FRS, không `/task-review`; treo hard rule #1 theo `00-authority` §A.
- Cỡ M: một màn, một endpoint có sẵn, không chạm contract. F-27, một phần J33.
- Nguồn: `itinerary-api.md` §2.12, §3.5 (spec ghim `8c56277`), CASC-E-044; đối chiếu `travel-backend` `origin/main` `ItineraryAddService.removeSuggestion`.

## AC
1. Khi lịch có gợi ý kèm `id` và người dùng sửa được lịch, RD-63 phải cho vuốt từng gợi ý sang trái để xoá, có hỏi lại.
2. Khi người dùng xác nhận xoá, app phải gửi `DELETE …/unscheduled-suggestions/{id}?version={Itinerary.version đang giữ}` và vẽ lại theo lịch máy chủ trả về.
3. Nếu máy chủ trả `409 ITINERARY_VERSION_CONFLICT` thì app phải giữ dòng, báo lịch đã đổi kèm "Tải lại", không tự gửi lại.
4. Nếu lỗi khác thì app phải đọc lại lịch: gợi ý không còn thì coi là đã xoá, còn thì giữ dòng và báo lỗi.
5. Nếu dòng không có `id` thì app không được hiện chỗ xoá và không được lấy `place.id` thay vào.
6. Tấm RD-18 giữ như cũ.

## Quyết định
- Ghi nhận: Sang chốt 01/01/2027 (trả lời câu hỏi trong phiên): chỗ xoá là "Vuốt ngang để xoá"; xác nhận là "Hỏi lại, không có Hoàn tác". Spec RD-63 lúc code chưa có chỗ xoá gợi ý; đã thêm ở travel-spec #320 (merge `5f00dbe`), `specs/` ghim bản này.
- Không có Hoàn tác vì contract không có route đưa gợi ý về như cũ: `POST` §2.11 bắt buộc `date`, đổi `reason` thành `user_added`, nơi tự gõ hoặc ghim thành nơi mới.
- Trình đọc màn hình không vuốt được nên dòng có thêm thao tác "Xoá".
- `removeSuggestion` nằm trong `ItinerarySaveRepository` và dùng chung chốt "đang lưu" của `SavedItineraryController`, nên không chạy song song với lần sửa khác.
- Backend hiện dùng `place.id` làm mã dòng; app vẫn đọc `id`, không suy ra (§3.5).
- J33 còn: cất nơi chưa có giờ, cảnh báo khi chọn phương án cũ, trang chi tiết cho nơi tự thêm.

## Kiểm
- Viết 3 ca ở `unscheduled_section_test.dart` (xoá được và Huỷ, lỗi máy chủ, `409`). Chưa chạy test (rule 05). Coverage: chưa đo.
- Chưa thử trên staging và máy thật.
- Review: APPROVE, bốn góp ý nhỏ. Chưa có test cho: dòng không có `id`; lỗi nhưng đọc lại thấy đã xoá; mapper đọc `id`; đường dẫn và `version` của `DELETE`.
- `node scripts/dashboard/build.mjs --check`: mã 0 sau khi gộp `main`.
- Ghi nhận: Sang chốt "mở PR luôn đi, khỏi chờ build". Lúc mở PR, `flutter analyze` chưa chạy xong, build debug chưa chạy.
- Ghi nhận: Sang chốt "merge" (01/01/2027), không chờ `flutter analyze`. Lúc merge: chưa có kết quả analyze, chưa build debug, chưa chạy test trên bản đã gộp `main`.
