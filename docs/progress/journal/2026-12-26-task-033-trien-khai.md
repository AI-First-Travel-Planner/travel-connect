# 2026-12-26 — TASK-033 · Nhập thủ công ở RD-18 (cỡ L, triển khai)

- Làm: tấm "Nhập thủ công" (RD-18g) thay chỗ nội dung tìm trong cùng tấm trượt; lưu bằng `POST …/itinerary/activities` (`source = manual`, `custom.coordinates = null`), qua `CustomActivityRepository` mới. Dòng "Ghim vị trí trên bản đồ" ẩn, để TASK-107.
- Khoá nhận dạng chung `PlaceKey` (nơi có sẵn theo `placeId`, nơi tự nhập theo tên đã gộp khoảng trắng) thay `String placeId` ở `UnclearSave`, `AddChoice`, `sheetClosed`, `ItineraryNotice.untold`, `_queries`, `_recheck`.
- Một chốt "đang lưu" và một chỗ ghi bản ghi chưa rõ cho cả `PUT` và `POST` (`SavedItineraryController._write`). `Idempotency-Key` sinh khi tạo thân mới, giữ nguyên khi "Thử lại". `409 COMMON_IDEMPOTENCY_IN_PROGRESS` tính là chưa rõ kết quả, giữ bản ghi.
- Quyết định nhỏ: danh sách tìm nằm trong `IndexedStack` để "Quay lại tìm kiếm" không gọi tìm lần nữa. Nút "Nhập thủ công" ở hai trạng thái rỗng dùng `StateView.empty(actionLabel)`, và `AppButton` thường ở "Loại chưa có dữ liệu" (câu cũ giữ nguyên).
- Type B đã được Sang duyệt 26/12 (§10.1): TC-26 của TASK-032 đổi dòng "Nhập thủ công" từ báo chưa hỗ trợ sang mở tấm; bỏ chuỗi `placeManualUnsupported`.
- Không thêm package, không đổi contract. Route `POST` chưa có ở staging (B-20): ca staging TC-26 đỏ cho tới khi backend làm; PR chưa được merge tới lúc đó (Sang chốt 26/12).
- Sau commit đỏ chỉnh hai chỗ ở test, không đổi giá trị kỳ vọng: TC-24 đọc `recentPlaceSearchesProvider` rỗng (chữ "zzz" trùng hoạt động mới trên RD-63); finder trạng thái rỗng theo `AppButton`. Reviewer APPROVE 26/12.
- Chưa làm: ảnh máy thật RD-18g cạnh export. Rủi ro biết: hết giờ chờ rồi "Thử lại" bị 422 về tên thì bản ghi chưa rõ cũ còn lại và có thể báo "Chưa rõ" nhầm; vào lại "Nhập thủ công" sau "Quay lại tìm kiếm" thì tên gõ dở bị điền lại.
- Kiểm 26/12: `flutter analyze` sạch · toàn suite +1997 xanh (36 bỏ qua) · coverage 94,3% toàn hệ, các file mới của task 100% hoặc 99% (sheet 381/383) · `flutter build apk --flavor dev --debug` và `check-android.sh devDebug` đạt.
