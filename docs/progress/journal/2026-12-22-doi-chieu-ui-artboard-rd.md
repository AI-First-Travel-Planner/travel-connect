# 2026-12-22 · Đối chiếu giao diện Flutter với artboard RD

Yêu cầu “rà lại code từng màn ở frontend xem có giống với artboard chưa chỉ về UI/UX còn về tính năng hay khác trường gì đó thì không làm, ví dụ như màu sắc button bị sai”. Phạm vi là phần giao diện đã có ở nhánh hiện tại, theo [MASTER](../../../specs/afp-design/app/MASTER.md), [page spec](../../../specs/afp-design/app/pages/README.md) và [ảnh export](../../../specs/afp-design/app/exports/screens/). Các sai lệch về tính năng, trường và dữ liệu thuộc phạm vi phiếu riêng.

## Tiêu chí nghiệm thu

- Khi dùng giao diện sáng, các màu chính, nền, chữ và trạng thái đang có dùng giá trị tương ứng trong MASTER §3.1.
- Khi hiển thị nút dùng chung ở trạng thái bình thường, đang xử lý hoặc vô hiệu, nền, chữ, icon và vòng tải phản ánh biến thể trong artboard. Nút đang xử lý và nút bị vô hiệu vẫn chặn thao tác như trước.
- Khi hiển thị nút dùng chung, góc bo là 16dp (`radius.md` 16 cho nút theo MASTER §3.3, token app `AppRadius.lg`).
- Khi nút dùng chung bị vô hiệu, mọi biến thể kể cả nút chữ có nền `surfaceVariant` và chữ `textMuted` (`specs/afp-design/app/prototype/design-system/components.css:29`, `.btn:disabled`).
- Khi RD-11 hiện nút nổi tạo chuyến, nút có nền chủ đạo, dấu cộng tương phản và hình tròn như ảnh export.
- Khi RD-31 hiện thứ tự điểm đến, huy hiệu dùng nền chủ đạo và số tương phản. Khi RD-72 hiện màn kiểm tra hộp thư hoặc RD-22 hiện thanh chi tiêu, vòng biểu tượng và rãnh tiến độ dùng nền xanh nhạt như artboard.
- Khi RD-70 hiện chữ nhấn và đường hành trình đang sáng, dùng vàng sáng theo artboard trên nền ảnh tối, kể cả khi mở lại từ Cài đặt đang dùng giao diện tối.
- Khi đối chiếu từng màn đã có UI, ghi vị trí và sai lệch về trình bày quan sát được từ mã và artboard. Giữ nguyên luồng, biểu mẫu, quy tắc và dữ liệu.

Rà soát phạm vi L4 · **PASS**. Màu lấy từ bảng token hiện hành trong MASTER và vai trò tương ứng trong prototype. Chú thích nhận diện và cấu trúc bảng màu theo TASK-001 vẫn được duy trì.

## Đối chiếu từng màn

Đối chiếu mã Flutter với ảnh export của bộ RD ở commit `1ab44e7` của `travel-spec`. Các nhận xét dựa trên mã, ảnh mẫu của màn chính và các khung tương ứng với màn phụ có mã riêng. Chưa đo độ khớp bằng ảnh chụp ứng dụng trên Android cho toàn bộ trạng thái.

| Màn | Kết quả về UI/UX | Mã Flutter |
|---|---|---|
| RD-01 · Trang chủ | Bố cục có vùng chào và La Cà trên nền xanh, thẻ nhập nổi, các chip và nút chính. Nền vùng chào và nút khi khả dụng nhận màu xanh từ bảng màu sáng. | [Trang chủ](../../../lib/features/trip_create/presentation/home_screen.dart) |
| RD-31 · Thông tin chuyến | Đã có dải ảnh điểm đến, nhóm thông tin và thanh hành động. Huy hiệu thứ tự đổi sang nền xanh chữ trắng. Thẻ ảnh hiện bo 8dp, ảnh mẫu bo 24dp. | [Form và `_DestinationCard`](../../../lib/features/trip_create/presentation/trip_info_screen.dart) |
| RD-61 · AI đang lên lịch trình | Lệch rõ nhất về hình ảnh. Artboard có bầu trời xanh, cảnh quan, La Cà và dải chân xanh đậm. Flutter dùng nền chuyển sắc sáng, tiêu đề chữ thường và bố cục quả cầu với khối thông tin riêng. | [Màn chờ](../../../lib/features/itinerary_options/presentation/planning_screen.dart) |
| RD-62 · So sánh phương án | Thẻ mở rộng và hai nút ngang đã có. Nút phụ nhận nền xanh nhạt. Vùng ảnh bìa trong artboard đang là nền chuyển sắc phẳng trong Flutter. | [Màn so sánh](../../../lib/features/itinerary_options/presentation/options_screen.dart) |
| RD-63 · Lịch từng ngày, tùy chỉnh | Đã có ảnh bìa, tab và danh sách theo ngày. Mục đang chọn và nút phụ dùng bảng màu cập nhật. Vẫn cần so ảnh Android để xác nhận mật độ từng dòng lịch với mẫu. | [Trang chuyến đi](../../../lib/features/itinerary/presentation/itinerary_screen.dart), [Lịch theo ngày](../../../lib/features/itinerary/presentation/day_plan_view.dart) |
| RD-11 · Chuyến đi của tôi | Đã có thẻ ảnh cho chuyến đang đi và thẻ vé cho các nhóm khác. Nút tạo chuyến hiện có dùng hình tròn, nền xanh, dấu cộng trắng theo ảnh mẫu. | [Danh sách chuyến](../../../lib/features/trips/presentation/trips_screen.dart) |
| RD-70 · Hướng dẫn lần đầu | Đã có ảnh phủ màn, đường hành trình và nút tròn. Nút tiếp dùng xanh chủ đạo. Chữ nhấn, nét và chấm hành trình đang sáng dùng vàng sáng theo mẫu. Khi mở lại từ Cài đặt tối, ảnh vẫn có lớp phủ xanh đậm và chữ trắng. | [Hướng dẫn](../../../lib/features/onboarding/presentation/intro_screen.dart), [Đường hành trình](../../../lib/features/onboarding/presentation/widgets/intro_route.dart) |
| RD-71 · Đăng ký, đăng nhập | Đã có ảnh ở đầu màn chào, nút Google viền và CTA email. CTA nhận xanh chủ đạo. Viền nút Google trong Flutter đậm hơn đường viền nhạt ở ảnh mẫu. | [Màn xác thực](../../../lib/features/auth/presentation/auth_screen.dart), [Nút Google](../../../lib/features/auth/presentation/widgets/google_button.dart) |
| RD-72 · Xác minh email, đặt lại mật khẩu | Đã có bố cục biểu tượng tròn, nội dung giữa màn và nút dưới. CTA nhận xanh chủ đạo, vòng tròn biểu tượng ở màn trạng thái nhận nền xanh nhạt. | [Xác minh](../../../lib/features/auth/presentation/verify_email_screen.dart), [Đặt lại](../../../lib/features/auth/presentation/forgot_password_screen.dart), [Bố cục dùng chung](../../../lib/features/auth/presentation/widgets/auth_status.dart) |
| RD-36 · Trang cá nhân | Đã có khối giới thiệu, nút sửa, bản đồ và tab. Nút “Sửa hồ sơ” nhận màu tonal xanh nhạt theo artboard. | [Trang cá nhân](../../../lib/features/profile/presentation/me_screen.dart) |
| RD-73 · Hồ sơ du lịch | Đã có lưới sở thích hai cột, thẻ ảnh và nút lưu dưới màn. Nút lưu tắt hiện chữ tối trên nền nhạt. Ô phong cách đang chọn trong Flutter dùng nền `surfaceVariant`, trong khi artboard dùng nền `primaryContainer`. | [Hồ sơ du lịch](../../../lib/features/profile/presentation/profile_screen.dart) |
| RD-05 · Thông báo | Đã có tab, nhóm theo thời gian và dấu chưa đọc. Huy hiệu số và dấu chưa đọc dùng xanh chủ đạo. Vòng avatar chữ trong Flutter dùng một màu chung, trong khi artboard minh họa nhiều màu. | [Thông báo](../../../lib/features/notifications/presentation/notifications_screen.dart) |
| RD-39 · Cài đặt | Đã có thông tin tài khoản và các nhóm thiết lập. Icon của nhiều dòng thường dùng `textSecondary` xám, trong khi ảnh mẫu dùng icon xanh. Các nhóm thẻ dùng `AppRadius.md` hiện là 8dp. | [Cài đặt](../../../lib/features/profile/presentation/settings_screen.dart) |
| RD-47 · Quyền riêng tư | Đã có các nhóm công tắc, quyền thiết bị và văn bản. Nhóm thẻ Flutter dùng bán kính 8dp, nhỏ hơn góc bo trong ảnh mẫu. | [Quyền riêng tư](../../../lib/features/profile/presentation/privacy_screen.dart) |
| RD-74 · Xoá tài khoản | Đã có khối dữ liệu, cảnh báo và nút đỏ. Nhóm thẻ dữ liệu dùng bán kính 8dp, nhỏ hơn góc bo trong ảnh mẫu. | [Xoá tài khoản](../../../lib/features/profile/presentation/account_delete_screen.dart) |
| RD-22 · Chi tiêu, phần đã có | Đối chiếu khối tổng chi và thanh tiến độ đang có trong tab. Rãnh đổi sang xanh nhạt, vạch ở mức thông thường nhận xanh chủ đạo. | [Tab chi tiêu](../../../lib/features/itinerary/presentation/itinerary_screen.dart) |
| RD-14 · Chia sẻ chuyến đi, phần đã có | Ba lựa chọn mức xem trong Flutter xếp dọc và có dấu chọn. Artboard xếp ba ô ngang, có viền xanh ở ô đang chọn. | [Tấm chọn quyền xem](../../../lib/features/profile/presentation/sheets/privacy_sheet.dart) |

Sai lệch dùng chung còn thấy khi đọc mã. MASTER quy định Be Vietnam Pro và bán kính 8/16/24dp. Ứng dụng vẫn dùng phông hệ thống và bộ bán kính 4/8/16dp theo test TASK-001. Thành phần có token riêng cần được đối chiếu theo từng vai trò nếu chỉnh tiếp.

### Màn phụ trong các mã RD đã có

| Khung | Đối chiếu giao diện | Mã Flutter |
|---|---|---|
| RD-05 · Lời nhắc trên màn khoá | Bố cục mô phỏng có nền phủ ảnh, giờ lớn và thẻ nhắc nổi. Mã này nằm cùng màn Thông báo. | [LockReminderScreen](../../../lib/features/notifications/presentation/notifications_screen.dart#L829) |
| RD-31c · Chọn điểm đến | Ô tìm, dải nơi đã chọn và CTA dưới màn có trong cả hai bản. Dòng kết quả dùng khung icon khi thiếu ảnh, trong khi ảnh mẫu minh họa bằng ảnh thu nhỏ. | [WhereScreen](../../../lib/features/trip_create/presentation/trip_info_screen.dart#L756) |
| RD-31f/g · Thứ tự điểm đến | Có nhóm chọn thứ tự và nút xác nhận. Flutter đặt hai lựa chọn trong một nền chung, mẫu tách thành hai ô và viền xanh ở ô đang chọn. | [DestinationOrderScreen](../../../lib/features/trip_create/presentation/trip_info_screen.dart#L901) |
| RD-36k · Bản đồ lớn | Có bản đồ phủ nền, tiêu đề nổi ở trên và hai nút thu phóng ở góc dưới như khung mẫu. | [BigMapScreen](../../../lib/features/profile/presentation/big_map_screen.dart) |
| RD-36m/n · Đã lưu | Có thanh bốn tab gạch chân, danh sách địa điểm và lưới lịch trình hai cột. | [SavedScreen](../../../lib/features/profile/presentation/saved_screen.dart) |
| RD-39b/c · Chọn ngôn ngữ và tiền tệ | Mẫu đặt các chip lựa chọn ngay bên dưới dòng cài đặt. Flutter trình bày trong tấm trượt riêng. | [Các tấm Cài đặt](../../../lib/features/profile/presentation/sheets/settings_sheets.dart) |
| RD-39e · Tuỳ chọn thông báo | Có các cụm công tắc chia theo nội dung như ảnh mẫu. | [NotificationsSettingsScreen](../../../lib/features/profile/presentation/notifications_settings_screen.dart) |
| RD-39f/k · Dùng khi mất mạng và phần cần mạng | Có thẻ công tắc, danh sách chuyến trên máy và màn nhắc La Cà riêng với hai nút. Hai màn dùng chung bảng màu mới. | [OfflineScreen và OfflineNeedsNetworkScreen](../../../lib/features/profile/presentation/offline_screen.dart) |
| RD-47c · La Cà đang nhớ | Mẫu mở danh sách trong tấm trượt trên Quyền riêng tư. Flutter dùng một màn riêng có thanh trên. | [AiMemoryScreen](../../../lib/features/profile/presentation/privacy_screen.dart#L277) |
| RD-47e/f · Người đã chặn | Có danh sách nhóm và trạng thái rỗng với La Cà. Nút “Bỏ chặn” trong Flutter là nút viền, còn ảnh mẫu dùng nền xanh nhạt. | [BlockedPeopleScreen](../../../lib/features/profile/presentation/blocked_people_screen.dart) |
| RD-47g/h · Chính sách và điều khoản | Trang chữ có thanh tiêu đề và các mục có thể mở rộng. Nội dung trong Flutter nằm trên nền xanh nhạt của app, ảnh mẫu dùng nền trắng. | [TextPageScreen](../../../lib/features/profile/presentation/text_page_screen.dart) |
| RD-63e · Xem phương án trước khi chọn | Có lịch từng ngày và cặp nút ở đáy. Flutter có thêm thanh tiêu đề Material phía trên ảnh bìa. | [DetailScreen](../../../lib/features/itinerary/presentation/detail_screen.dart) |

Các tab đang dùng [PlaceholderScreen](../../../lib/app/shell/placeholder_screen.dart) xuất hiện dưới dạng màn báo chờ. Mã RD tương ứng được ghi trong [danh sách màn chưa code](../MAN-CHUA-CODE.md).

## Kiểm thử

- Đối chiếu trực tiếp 19 màu với MASTER. `flutter analyze --no-pub` sạch sau lượt sửa cuối. `git diff --check` sạch trên các tệp thay đổi.
- Kiểm thử hồi quy ghi nhận 15 ca nút sai màu hoặc dáng trước khi sửa và 16 ca đạt sau lượt sửa đầu.
- Lượt `flutter test --coverage` đầu có 619 ca đạt, 11 ca bỏ qua và một ca RD-05 báo nhầm. `dark.onPrimary` hợp lệ cho huy hiệu có cùng mã `#0F2137` với `light.textPrimary`. Bộ phát hiện màu thêm `light.onPrimary` vào tập màu sáng và kiểm trực tiếp màu chữ trên huy hiệu. Sau review PR, chữ huy hiệu được bỏ khỏi vòng dò theo widget thay vì bỏ màu `#0F2137` khỏi tập dò, để chữ dùng nhầm `light.textPrimary` ở giao diện tối vẫn bị bắt.
- Báo cáo coverage của lượt toàn repo đạt các ngưỡng. Toàn hệ 91,5%, tạo chuyến đi 97,3%, hồ sơ và xoá tài khoản 93,6%.
- Lượt kiểm tra sau khi sửa đạt **52/52** ở bốn bộ kiểm thử nút dùng chung, Thông báo, Hướng dẫn và trợ năng Hướng dẫn. Lượt này gồm ca RD-05 từng báo nhầm và ca RD-70 mới ở giao diện tối.
- Review độc lập lần cuối · **APPROVE**. Lớp phủ ảnh RD-70 và chữ trên ảnh dùng màu cố định theo artboard khi mở từ Cài đặt tối.
