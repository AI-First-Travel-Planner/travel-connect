# 2026-12-26 · TASK-097 — RD-63e, RD-64 chi phí, chỗ ở và quán ăn của phương án đang xem

- Việc: `PlanOptionDto` đọc thêm `days[].destinationId`, `days[].diningOptions[]`, `lodgingOptions[]`, `costEstimate.categories[]`, `budgetVnd`. `CostEstimateDto` cũ bị xoá, dùng DTO chung của TASK-095. Mapper dùng lại `stayChoices`, `lodgingByDestination`, `toDomain` của `core/shared`, không chép mã.
- `PlanOption.costEstimate` mới (số lúc tạo phương án); `PlanDay.dining`, `lodging` điền từ phương án, ngày cuối `lodging = null`. Số trên thẻ RD-62 (`estimatedCost`) giữ nguyên.
- RD-63e: nút `receipt_long_outlined` "Chi phí ước tính" ở thanh trên (`DayPlanView.onCostEstimate`), chỉ có khi phương án có chi phí; mở `OptionCostEstimateScreen`, chỉ xem, không gọi mạng. MASTER không quy định icon, chọn theo hình export RD-63e.
- AC-05 giữ nhờ luật `serverBacked` của TASK-096: `ItineraryScreen(trip:)` không truyền cờ nên không hiện quán và "Đêm"; TC-06 khoá luật này.
- `build_runner` ghi lại 24 tệp sinh mã ngoài phiếu: đã hoàn lại, chỉ giữ `plan_option_dto.freezed.dart`, `.g.dart`.
- Kiểm 26/12: `flutter analyze` sạch; test chia ba phần (máy thiếu RAM), 1.914 đạt, 0 đỏ; TC-01 → 06 xanh, các ca cũ của TASK-022 giữ nguyên giá trị.
- Coverage (gộp lcov theo dòng): toàn hệ 94,3%, tạo chuyến đi 96,5%, hồ sơ và xoá tài khoản 93,9%, `itinerary_options` 96,1% (đo tay vì `check-coverage.sh` không đo riêng); `plan_option_mapper.dart`, `plan_option_dto.dart` 100%.
- Build dev debug sạch, `check-android.sh devDebug` đạt. Chưa thử tay trên staging và chưa chụp máy thật RD-63e, RD-64 (SP-16, cần phương án có quán và chỗ ở).
- Review (26/12): APPROVE. Góp ý 2 đã làm: test nhánh phương án không kèm chi phí thì ẩn nút. Góp ý 1 để ngỏ: `CostEstimateDto` chung bắt buộc `budgetVnd` (contract §3.8 có field này), DTO cũ của phương án thì không; bản chụp phương án cũ mà thiếu field sẽ làm hỏng cả danh sách RD-62. Ghi nhận: Sang chốt 26/12 "bắt buộc" → giữ `budgetVnd` bắt buộc ở DTO chung, không đổi gì; không treo luật nào.
- Đóng 26/12: PR #110 đã merge (`833e73a`, cùng PR #109 của TASK-102). Kiểm trên `main` đã gộp: `flutter analyze` sạch; `test/features/itinerary_options` + `test/features/itinerary` 468 đạt, 0 đỏ; build dev debug sạch, `check-android.sh devDebug` đạt. Chưa chạy lại toàn bộ suite và chưa build release sau khi gộp.
- Còn mở: thử tay trên staging và ảnh máy thật RD-63e, RD-64 (SP-16); dòng SP-16 của TEST_PLAN (thêm bước xem chi phí trước khi chọn phương án) nằm ở `specs/`, cần PR travel-spec. Hai commit sau lượt review (`d24f9e7` test, `cd9fefc` journal) chưa qua `reviewer` lại.
