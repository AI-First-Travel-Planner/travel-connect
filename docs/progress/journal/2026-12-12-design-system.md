# 2026-12-12 · spike/mockups · Design system đề xuất 1.0

- Ghi nhận: **Sang yêu cầu** "từ FL tôi muốn gen-design-spec, trước đó tạo 1 trang design system […] Mục tiêu phải có design system để làm mốc chủ t duyệt rồi mới tiếp tục làm", hướng du lịch, AI-First ⇒ dựng `spikes/design-system/`. **Chưa gen design spec nào; chờ duyệt.**
- Luật bị treo, chỉ trong spike: MASTER v0.3 §3 "Chờ brand: không bịa mã màu".
- Nền: Feature List v1.2 (65 màn: APP 50, WEB 4, QT 11). Bản này còn là nháp chờ ký và khác spec trên `main` (27 màn GĐ1, đăng nhập email) mà Backend đang theo.
- Gồm: nguyên tắc, ngôn ngữ AI, nhận diện, token (màu, chữ, khoảng cách, bo góc, độ nổi, chuyển động), icon, ảnh, 47 component, 6 màn mẫu, web và quản trị, câu chữ, trợ năng, bảng 65 màn → component.
- Ngôn ngữ AI: nón lá vàng + nét đứt = AI đề xuất; nét liền = người dùng đã chọn.

## Chờ Sang duyệt

1. Ngôn ngữ AI.
2. Bộ token. Duyệt xong mới ghi vào `MASTER.md` bằng `design(...)` và phát `CASC-E`.
3. Thanh điều hướng: M1, M2 ba mục; M3 năm mục; AI ở giữa. Mọi tài liệu hiện ghi hai mục (CR-004) ⇒ cần CR.
4. Lấy Feature List v1.2 làm nền dù chưa ký.
5. Không làm chế độ tối.
6. Còn thiếu: ảnh Hà Tiên, Nha Trang, Huế; tên app chính thức; tra trùng nhãn hiệu cho logo.

## Đã kiểm

- 65/65 mã màn, tên, mốc khớp Feature List v1.2.
- Trình duyệt ở 1440, 768, 360: trang không tràn ngang, không lỗi console. Các cặp màu trong bảng đều đạt mức tối thiểu.
- Cỡ chữ 130%: không tràn ở 1440 và 768. Ở 360, khung mẫu hẹp hơn máy thật nên thanh điều hướng năm mục tràn 3px và bảng so sánh của `DecisionBar` tràn 20px ⇒ đo lại khi dựng màn.
- Chưa thử trên máy thật và với trình đọc màn hình.

## Phản hồi của Sang cùng ngày

- Ghi nhận: **Sang chốt** (1) design spec dựa trên Feature List v1.2 dù chưa ký; (2) thanh điều hướng **5 mục ngay từ M1**, AI ở giữa, khác tài liệu ⇒ cần CR; (3) không làm chế độ tối bây giờ.
- Ghi nhận: **Sang chưa duyệt hình ảnh**, yêu cầu "đổi bộ logo đẹp và đặt ên app hay hơn ngoài ra animation chuyển động đẹp hơn, và thanh bottom nav hiệu ứng icon đẹp , bo góc hay làm sao đó đẹp bắt trend thiết kế". Luật treo như trên, chỉ trong spike.
- Làm: `spikes/brand/options/` gồm 3 tên kèm logo (Vèo, Rẽ, Đi Nhé), 3 thanh điều hướng (Đảo nổi, Ôm nút, Bung nhãn), điện thoại chạy thử để ghép và xem chuyển động. Chờ Sang chọn, chưa áp vào design system.
- Tên: mới tra web sơ bộ, chưa thấy app du lịch trùng tên; chưa tra nhãn hiệu và chưa tra trực tiếp trên Google Play.
- Còn mở: ở M1, hai mục Cộng đồng và Đã lưu chưa có chức năng (Feature List để ở M3). Trong bản thử đang hiện màn báo "có ở bản sau".
- Chưa đo: thanh điều hướng 5 mục ở cỡ chữ 130%; độ mượt trên máy thật.

## Chốt tên, logo, thanh điều hướng

- Ghi nhận: **Sang chốt** logo của phương án "Đi Nhé" (ghim đội nón lá có mặt cười), thanh **Ôm nút**, và tên app **Travel Connect** ("Đặt tên Travel Connect"). Trả lời một phần DQ-18; tên nhà phát triển và email liên hệ vẫn mở. Cần ghi vào MASTER §11 ở repo spec khi design system được duyệt.
- Làm: design system lên bản đề xuất 1.1 (logo, tên, thanh 5 mục, bo góc 8/16/24, token `motion.spring`, điện thoại chạy thử). Bộ file `spikes/brand/logo/` thay bằng logo mới; mockup cũ nhận logo mới theo, chữ "AI Travel Planner" trong mockup chưa đổi.
- Còn mở: Cộng đồng và Đã lưu ở M1 (tạm hiện "có ở bản sau"); tra trùng nhãn hiệu cho tên Travel Connect; CR cho thanh 5 mục.
- Kiểm trên trình duyệt: không tràn trang ở 1440 và 360, cỡ chữ 130% nhãn thanh điều hướng xuống hai dòng, không lỗi console. Chưa thử trên máy thật.

## So sánh bộ icon

- Ghi nhận: **Sang hỏi** "có bộ icon nào hiện đại và đẹp hơn không" ⇒ dựng `spikes/brand/icons/`: Solar (CC BY 4.0, phải ghi nguồn), Phosphor (MIT), Hugeicons (MIT), Material Symbols bo tròn (Apache 2.0). Đề xuất Phosphor hai màu. Chờ Sang chọn, chưa áp vào design system.
- Nếu chọn Solar hoặc Phosphor hai màu: vàng không còn dành riêng cho AI ⇒ sửa quy tắc màu trong design system; dấu AI vẫn là nón lá và nét đứt.
- Khi dựng app: cần duyệt thêm dependency hoặc nhúng riêng các icon cần dùng (hard rule #5).

## Chốt icon Phosphor, chuyển động thân thiện hơn

- Ghi nhận: **Sang chốt** "Phosphor, chuyển động animation thân thiện người dùng hơn" ⇒ design system lên bản đề xuất 1.2. Luật treo như trên, chỉ trong spike.
- Icon: 44 icon Phosphor 2.1 (MIT) nhúng trong `icons.js`. Nét thường cho phần lớn màn, nét đậm cho cỡ nhỏ và icon thao tác, hai màu cho mục đang chọn và icon lớn. Vàng thành màu nhấn chung; AI nhận ra bằng nón lá, nét đứt và chữ.
- Chuyển động: nảy tối đa 5%; màn mở app khoảng 1,5 giây, chạm để bỏ qua; đổi tab 220 ms; chỉ lặp khi chờ AI; máy tắt hiệu ứng thì đứng yên.
- Thêm component `Mascot` (chào, đang nghĩ, xong việc, có lỗi, mất mạng), dùng ở nút AI, màn rỗng, lỗi, mất mạng, chờ AI. Tổng 47 component.
- Tuyến đường lúc chờ AI đổi sang nét đứt cho đúng quy tắc: nét liền chỉ khi người dùng đã chọn.
- Chưa thử trên máy thật và với trình đọc màn hình. Khi dựng app vẫn cần duyệt dependency hoặc nhúng icon (hard rule #5).

## Bỏ chữ ở nút AI trên thanh điều hướng

- Ghi nhận: **Sang chốt** "ở thanh nav bỏ chữ Tạo với AI". Nút giữa chỉ còn nhân vật nón lá, có viền vàng khi đang chọn; tên "Tạo với AI" giữ cho trình đọc màn hình. Bốn mục còn lại vẫn có chữ.

## Căn lại thanh điều hướng

- Ghi nhận: **Sang yêu cầu** "căn chỉnh lại nav đẹp hơn nhìn clear hơn".
- Khe cong vẽ lại theo cung tròn đồng tâm với nút AI, hở đều 7. Nút AI 60, hạ thấp để bớt khoảng trống bên dưới. Thanh cao 78, icon 26, chữ 12.
- Mục đang chọn: nền xanh nhạt cao 32, rộng tối đa 54, trượt theo, thay vạch vàng nhỏ. Icon và chữ của mục chưa chọn đậm màu hơn.
- Bóng đổ nhẹ lại, thêm viền mảnh để tách thanh khỏi nội dung.
- Ở cỡ chữ 130%, nhãn dài xuống hai dòng, không bị cắt.

## Đổi mục trên thanh điều hướng

- Ghi nhận: **Sang chốt** "sửa thành Trang chủ Khám phá Hành trình Tài khoản", nút AI vẫn ở giữa. Thay bộ Chuyến đi, Cộng đồng, Đã lưu, Tài khoản.
- Trang chủ (màn mới): chuyến sắp tới, đếm ngày, hoạt động đầu tiên; chưa có chuyến thì dùng màn rỗng kèm nút tạo chuyến.
- Khám phá (màn mới): địa điểm theo nhóm của nơi đã mở. M1 chỉ có Vũng Tàu, năm nơi còn lại mở ở M2 (FL2-42). Cộng đồng (SCR-APP-37) và Địa điểm đã lưu (SCR-APP-36) ở M3 đề xuất nằm trong mục này.
- Hành trình: là Danh sách chuyến đi (SCR-APP-11). Tài khoản: là Cài đặt (SCR-APP-42).
- Hai màn mới, và việc màn đầu tiên sau đăng nhập đổi từ Danh sách chuyến đi sang Trang chủ, đều khác Feature List v1.2 (mục 2 Sitemap) ⇒ ghi vào cùng phiếu CR của thanh 5 mục.
- Nguồn Feature List v1.2 là bản nháp ở repo `travel-spec`, nhánh `ba/docs-ba-rewrite`. Bản trong submodule `specs/` là v2.3 cũ (28/10/2026), không dùng làm nền.

## Ngày đi và ngày về chọn trên lịch

- Ghi nhận: **Sang chốt** "ngày về là dạng chọn calendar". BRD FR-ATP2-11 và BRULE-ATP2-10 đang ghi "ngày về (hoặc số ngày)" ⇒ giao diện dùng lịch, không có ô nhập số ngày; cần cập nhật hai mã này khi làm CR.
- Thay `DateTimeField` bằng hai component: `DateRangePicker` (một lịch cho cả ngày đi và ngày về) và `TimeField` (khung giờ mỗi ngày). Tổng 48 component.
- Cách dùng: ô để trống ban đầu, chọn ngày đi xong lịch chuyển sang ngày về, ngày đã qua bị khoá, chuyến trong ngày được phép, thiếu ngày thì báo ngay tại ô. Tuần bắt đầu từ thứ Hai.
- Còn mở: chưa tìm thấy giới hạn số ngày tối đa của một chuyến trong BRD v1.3, nên lịch chưa chặn chuyến dài.

## Làm lại AppBar

- Ghi nhận: **Sang yêu cầu** "AppBar quá xấu hãy tìm hiểu" ⇒ bỏ khối xanh đặc chữ trắng. Bản mới chờ Sang xem.
- Ba kiểu: màn cấp đầu (tên lớn trên nền, cuộn thì thu thành thanh nhỏ), màn con (nút quay lại tròn, tên màn, một dòng ngữ cảnh), màn của chuyến đi (ảnh nơi đến tràn sau thanh trạng thái, cuộn thì thu lại).
- Căn cứ: app bar của Material 3 dùng màu surface và đổi sang surface container khi cuộn (tài liệu SAP Fiori Android, nguồn thứ cấp, chưa đọc được trang gốc m3.material.io); target SDK 35 trở lên thì nội dung tràn sau thanh trạng thái (developer.android.com).
- Khác Material: khi cuộn dùng nền trắng kèm viền mảnh, không dùng surface container.
- Ảnh đầu trang cần lớp phủ tối để chữ trắng đọc được; nơi chưa có ảnh thì dùng kiểu màn con.

## Làm lại bốn màn cấp đầu

- Ghi nhận: **Sang yêu cầu** "sửa màn cấp đầu theo các app du lịch hiện tại, hiện tại bị thô, có thêm avatar, hình ảnh và đề xuất chỉnh sửa thêm". Bản mới chờ Sang xem.
- Trang chủ: lời chào kèm avatar, ô hỏi AI, thẻ chuyến sắp đi có ảnh lớn và số ngày còn lại, dải địa điểm nên ghé.
- Khám phá: ô tìm (gõ không dấu cũng ra), nhóm địa điểm bằng icon, lưới ảnh, dải điểm đến sắp mở.
- Hành trình: chuyến sắp đi là thẻ lớn, bản nháp và chuyến đã qua là dòng nhỏ. Tài khoản: thêm màn mẫu, có ảnh bìa, avatar, số chuyến.
- Mã dùng chung ở `spikes/design-system/top.js` và `top.css`, điện thoại chạy thử cũng dùng. Thêm component Avatar, AskBar, PlaceTile; TripCard làm lại.
- Avatar M1 là hình vẽ mặc định; đổi ảnh thuộc FL2-46 (M2).
- Thêm 9 ảnh Wikimedia Commons, tác giả và giấy phép ở `spikes/mockups/photos/CREDITS.md`.
- Cần thêm vào CR: số chuyến ở Tài khoản, ô tìm và nhóm địa điểm ở Khám phá, dải địa điểm nên ghé ở Trang chủ. Feature List v1.2 chưa có các phần này.

## Bốn đề xuất và phiếu CR

- Ghi nhận: **Sang chốt** "làm cả 4 đề xuất, đồng ý đưa vào CR". Bản vẽ chờ Sang xem.
- Trang chủ có ba dạng: người mới (ảnh lớn, một nút), sắp đi, đang đi (điểm tiếp theo, giờ, thời gian di chuyển theo lịch, không dùng GPS).
- Biểu mẫu chuyến đi: chọn điểm đến bằng ảnh, số người và ngân sách tách riêng, không điền sẵn, thiếu ô nào báo ngay tại ô đó. Phần không bắt buộc gom vào "Thêm lựa chọn".
- Chọn phương án: mỗi thẻ có ba ảnh và ba tên địa điểm.
- Bản chạy thử: biểu mẫu và chọn phương án là màn con, có nút quay lại, ẩn thanh điều hướng.
- Đã kiểm trên Chrome: không lỗi console, không tràn ngang ở 360 px với chữ 130%, nút từ 48 px, chạy hết luồng tạo chuyến. Chưa kiểm trên máy Android thật.
- Phiếu CR nháp: `docs/progress/cr-drafts/CR-NHAP-trang-chu-kham-pha-thanh-dieu-huong.md`, chưa cấp mã, sẽ chuyển sang `travel-spec` bằng nhánh riêng.
- Còn mở: duyệt design system, số ngày tối đa của một chuyến (đề xuất 7 ngày ở M1), chọn phương án A, B hay C của phiếu.

## Duyệt design system, rồi sửa theo backend

- Ghi nhận: **Sang chốt** "duyệt design system, tối đa 7 ngày, viết desgin toàn bộ M3 luôn chứ không theo giai đoạn nữa".
- Ghi nhận: **Sang chốt** "sửa theo backend" ⇒ design spec theo contract đã ký và `travel-backend` `main` 25b341f. Mục "tối đa 7 ngày" thay bằng 14 ngày. Không sửa mã backend.
- Ghi nhận: **Sang chốt** "design từng màn tôi duyệt mới thiết kế màn tiếp theo làm lại" ⇒ bỏ `spikes/screens/index.html` bộ 52 màn, làm lại một artboard chia theo cụm luồng, bắt đầu từ SCR-APP-01.
- Design system: lịch 14 ngày; biểu mẫu chọn 1 đến 5 trong sáu điểm đến, số người không bắt buộc, tám sở thích; phương án đánh số 1, 2, 3, không tên mức, không lý do; sáu nhóm chi phí; địa điểm hiện khung theo loại, không có ảnh; báo cáo bằng một ô chữ. Rút `GenerationLimit`. `OtpField` chỉ còn cho trang web xoá tài khoản. Còn 50 component.
- Tách phần dùng chung của `ds.js` sang `parts.js` để artboard dùng lại. Sửa lỗi lớp `.over` làm thẻ vượt ngân sách lệch lên.
- Spec 53 màn: rút 06, 07; thêm 53 Đăng ký, 54 Quên mật khẩu, 55 Xác minh email. Bảng lệch BRD ở `MASTER.md` §12, nhánh `design/app-toan-bo-m1-m3` của `travel-spec`.
- Dữ liệu địa điểm: 329 nơi, 43 nơi có giá, 189 nơi có giờ mở cửa, 0 nơi có điểm đánh giá ⇒ "Ước tính chưa đủ" và "chưa xác định" là trạng thái thường gặp.
- Đã kiểm trên Chrome: không lỗi script, không tràn ngang, tương phản đạt, lịch từ 18/12 khoá sau 31/12, 4 điểm đến cho chuyến 3 ngày thì nút tạo mờ. Repo không khai báo lệnh kiểm nào. Chưa kiểm trên máy Android thật.

## Artboard màn app, SCR-APP-01 Splash

- `spikes/screens/index.html`: một artboard, tám cụm luồng, 53 màn có mã và tên. Chỉ SCR-APP-01 đã thiết kế, các màn khác là khung trống.
- Splash: nhân vật đứng giữa màn trên tuyến đường nét đứt, nón nảy một nhịp, tên hiện sau; cả chuỗi 1 giây. Có trạng thái chờ quá 3 giây. Máy tắt hiệu ứng thì đứng yên.
- Chờ Sang duyệt rồi mới sang SCR-APP-02.
- Ghi nhận: **Sang duyệt** SCR-APP-01 ("duyệt Splash, làm tiếp Hướng dẫn 1").
- SCR-APP-02: ảnh Vũng Tàu, bốn thông tin người dùng kể là bốn chặng trên tuyến nét đứt, nhân vật ở cuối tuyến. Đã thử chữ 130%, không tràn. Chờ Sang duyệt.
- Ghi nhận: **Sang chốt** "bỏ button Bỏ qua" ⇒ bỏ ở cả ba màn hướng dẫn 02, 03, 04, đã sửa spec. Người dùng đi hết ba màn mới tới Đăng nhập.
- Ghi nhận: **Sang duyệt** SCR-APP-02 ("duyệt Hướng dẫn 1, làm tiếp Hướng dẫn 2").
- SCR-APP-03: ba thẻ phương án nét đứt trên tuyến đường, nền xanh. Tiêu đề đổi thành "AI đề xuất, bạn so sánh" vì backend trả tối đa ba phương án, có thể ít hơn. Chờ Sang duyệt.
- Ghi nhận: **Sang** phản hồi "mấy cái phương án hiện tại nhìn thô" ⇒ SCR-APP-03 đổi ba ô giống nhau thành chồng thẻ xếp lớp: thẻ trước mở lịch từng ngày và chi phí, hai thẻ sau lộ tên và chi phí. Chỉ thẻ trước có viền nét đứt, cả ba giữ nón lá. Chữ trong hình minh hoạ giữ cỡ cố định; tiêu đề và câu mô tả vẫn phóng theo cỡ chữ hệ thống. Sửa nón vẫn nảy khi máy tắt hiệu ứng (cả SCR-APP-01, 02). Chờ Sang duyệt.
- Ghi nhận: **Sang duyệt** SCR-APP-03 ("duyệt Hướng dẫn 2, làm tiếp Hướng dẫn 3").
- SCR-APP-04: lịch Ngày 1 nền liền, không nón lá, dòng giữa nhấc lên đang đổi giờ 11:30 thành 12:00. Không vẽ kéo thả vì SCR-APP-20 đổi thứ tự bằng cách đổi giờ. Đã thử trên Chrome: chữ 130% không tràn, tắt hiệu ứng thì đứng yên. Chưa kiểm trên máy Android thật. Chờ Sang duyệt.
- Ghi nhận: **Sang duyệt** SCR-APP-04 ("duyệt Hướng dẫn 3, làm tiếp Đăng nhập").
- SCR-APP-05: ảnh Hội An, biểu mẫu email và mật khẩu, nút Google theo mẫu sáng của Google, mười khung gồm màn chính và chín trạng thái (đủ trạng thái trong spec, thêm khung đang gõ có bàn phím). Ảnh co lại khi có dải thông báo, bàn phím hoặc chữ lớn. Nhân vật nhắm mắt khi gõ mật khẩu, bối rối khi lỗi. Đã thử trên Chrome: chữ 130% không tràn, nút từ 48 px, tắt hiệu ứng thì đứng yên. Chưa kiểm trên máy Android thật. Chờ Sang duyệt.
- Ghi nhận: **Sang duyệt** SCR-APP-05 ("duyệt Đăng nhập, làm tiếp Đăng ký").
- SCR-APP-53: chín khung gồm màn chính và tám trạng thái. Ô đồng ý không đánh dấu sẵn. Thêm vào spec: dòng "Đã có tài khoản?" cuối màn và câu báo khi không tải được điều khoản (spec cũ chỉ ghi "Thử lại"). Sửa design system: ô đang nhập không còn hai khung viền lồng nhau. Đã thử trên Chrome: cỡ chữ thường vừa màn, chữ 130% thì cuộn dọc và không tràn ngang, tắt hiệu ứng thì đứng yên. Chưa kiểm trên máy Android thật. Chờ Sang duyệt.
- Ghi nhận: **Sang duyệt** SCR-APP-53 ("duyệt Đăng ký, làm tiếp Quên mật khẩu").
- SCR-APP-54: mười hai khung gồm màn chính và mười một trạng thái. Tài khoản chỉ dùng Google hoặc email chưa xác minh thì nút chính đổi sang việc người dùng nên làm. Thêm vào spec: "Đã gửi lại email." và lỗi email sai định dạng. Đã thử trên Chrome: chữ 130% không tràn, nút từ 48 px, tắt hiệu ứng thì đứng yên. Chưa kiểm trên máy Android thật. Chờ Sang duyệt.
- Ghi nhận: **Sang chốt** "bỏ mấy màn lỗi mạng này kia đi không cần tạo đâu, tiếp tục" ⇒ duyệt SCR-APP-54; bỏ khung mất mạng, lỗi hệ thống, gửi quá nhiều, sai nhiều lần khỏi mockup 05, 53, 54 và không vẽ ở các màn sau. Design spec vẫn giữ chữ của các trạng thái này để lúc code dùng (rule 04 cần đủ bốn trạng thái màn hình).
- SCR-APP-55: bốn khung (chính, đang tải, chưa xác minh, vừa gửi lại). Vào từ Đăng ký thì không có nút quay lại, dùng "Để sau"; mở từ Tài khoản thì có. Đã thử trên Chrome, chữ 130%: khung có dải nhắc phải cuộn dọc, các khung khác vừa màn. Chưa kiểm trên máy Android thật. Chờ Sang duyệt.
- Ghi nhận: **Sang duyệt** SCR-APP-55 ("duyệt Xác minh email, làm tiếp Đồng ý điều khoản").
- SCR-APP-08: bốn khung (chính, đang tải, chưa đánh dấu, điều khoản vừa đổi). Nhân vật cách lá cờ một bước. Ô đồng ý dùng chung mã với Đăng ký. Đã thử trên Chrome: chữ 130% không tràn ngang, tắt hiệu ứng thì đứng yên. Chưa kiểm trên máy Android thật. Chờ Sang duyệt.
- Ghi nhận: **Sang chốt** "APP-08 không hợp lý bỏ" ⇒ gỡ SCR-APP-08 khỏi artboard. Còn mở: `POST /account/me` vẫn bắt buộc có đồng ý điều khoản (account-api.md, `403 ACCOUNT_NOT_REGISTERED`), nên cần chốt nơi người vào bằng Google lần đầu đồng ý. Chưa sửa design spec cho tới khi chốt.
- Ghi nhận: **Sang chốt** "cách 1" ⇒ người vào bằng Google lần đầu được đưa sang SCR-APP-53, chỉ còn ô đồng ý và nút "Tạo tài khoản". Design spec đã rút SCR-APP-08, còn 52 màn.
- SCR-APP-09: ba khung (Điều khoản, Quyền riêng tư, đang tải), đổi tab và mục lục bấm được. Nội dung trong khung là văn bản mẫu để xem bố cục, bản thật chờ chủ dự án duyệt. Đã thử trên Chrome: chữ 130% không tràn ngang. Chưa kiểm trên máy Android thật. Chờ Sang duyệt.
- Ghi nhận: **Sang duyệt** SCR-APP-53 bản có Google và SCR-APP-09 ("duyệt, làm tiếp Đồng ý lại điều khoản").
- SCR-APP-10: ba khung (chính, đang tải, không có danh sách ý đã đổi). Ý đã đổi và ngày hiệu lực là chữ mẫu. Backend chưa có phần này. Đã thử trên Chrome: chữ 130% cuộn dọc, không tràn ngang, tắt hiệu ứng thì đứng yên. Chưa kiểm trên máy Android thật. Chờ Sang duyệt. Đây là màn cuối của cụm Bắt đầu.
- Ghi nhận: **Sang chốt** "bỏ cái màn đó đi thay bằng 1 bàn điều khoản chính sách khi người dùng sử dụng đăng nhập bằng google thì sẽ vào màn này và cuộn ở dưới màn sẽ có ô tick đồng ý điều khoản và đi tiếp" ⇒ bỏ màn Đồng ý lại điều khoản và bỏ khung Google ở SCR-APP-53 (thay "cách 1"). SCR-APP-10 thành Điều khoản khi vào bằng Google.
- SCR-APP-10 bản mới: bốn khung (chính, cuộn tới cuối đã đánh dấu, chưa đánh dấu, đang tải). Nội dung điều khoản là chữ mẫu. Đã thử trên Chrome: nút "Cuộn xuống để đồng ý" chạy đúng, chữ 130% không tràn ngang, tắt hiệu ứng thì đứng yên. Chưa kiểm trên máy Android thật. Đề xuất, chưa chốt: khi điều khoản đổi (FR-ATP2-86, M2) thì mở lại màn này cho người đã có tài khoản. Chờ Sang duyệt.
- Ghi nhận: **Sang chốt** "bỏ email ở đầu và button ghim ở cuối" ⇒ SCR-APP-10 bỏ dòng email Google ở đầu trang và nút nổi "Cuộn xuống để đồng ý". Ô đồng ý và nút "Đồng ý và tiếp tục" vẫn ở cuối nội dung. Đã thử trên Chrome: chữ 130% không tràn ngang. Chờ Sang duyệt.
- Ghi nhận: **Sang chốt** "tôi muốn không cần cuộn vẫn thấy button" ⇒ SCR-APP-10 ghim nút "Đồng ý và tiếp tục" ở đáy màn. Ô đồng ý vẫn ở cuối nội dung; bấm nút khi chưa đánh dấu thì tự cuộn tới ô đó và báo. Đã thử trên Chrome: chữ 130% không tràn ngang, nút vẫn thấy, tắt hiệu ứng thì đứng yên. Đính chính: lần thử chữ 130% ở dòng ngay trên (bỏ dòng email) chưa phóng được chữ, lần này đã đo lại đúng. Chưa kiểm trên máy Android thật. Chờ Sang duyệt.
- Ghi nhận: **Sang duyệt** SCR-APP-10 ("duyệt, làm tiếp Trang chủ").
- SCR-APP-51: tám khung (sắp đi, cuộn xuống, người mới, có phương án chờ chọn, AI đang xếp lịch, đang đi, hết lịch hôm nay, đang tải). Dựng từ phần Trang chủ trong design system. Sửa so với bản mẫu: ảnh trên thẻ "Đang đi" không còn mang tên một địa điểm khác; bản nháp không ghi số phương án vì `TripSummary` không trả về. Thêm vào spec: khung "Hôm nay đã xong" có điểm đầu tiên của ngày mai. Chưa vẽ khung chỉ có chuyến đã qua (như người mới, nút "Tạo chuyến mới"). Đã thử trên Chrome: chữ 130% không tràn ngang, nút từ 48 px, tắt hiệu ứng thì đứng yên. Chưa kiểm trên máy Android thật. Chờ Sang duyệt.
- Ghi nhận: **Sang chốt** "bỏ màn cuộn xuống" ⇒ gỡ khung "Cuộn xuống" khỏi SCR-APP-51, còn bảy khung. Khung chính vẫn cuộn được. Các màn sau không vẽ khung chỉ để xem vị trí cuộn. Chờ Sang duyệt.
- Ghi nhận: **Sang chốt** "mỗi màn đều phải có mã kể cả màn người mới và tất cả các màn còn lại cũng vậy" ⇒ mọi khung có mã: khung chính giữ mã màn (SCR-APP-51), các khung sau là 51b, 51c… Áp cho cả các màn đã duyệt và các màn sau. Mã đã đặt không dùng lại. Bảng mã ghi trong design spec từng màn.
- Ghi nhận: **Sang** phản hồi SCR-APP-51b chỉ hiện Vũng Tàu trong khi app phục vụ du lịch Việt Nam ⇒ đổi thành đủ sáu điểm đến dọc một tuyến đường từ Bắc vào Nam, tiêu đề "Bạn muốn đi đâu?". Bấm một nơi thì mở Biểu mẫu chuyến đi với nơi đó đã chọn. Bỏ ảnh lớn một điểm đến, nút "Tạo chuyến đầu tiên" và dải nơi tham quan ở dạng người mới. Phạm vi vẫn là sáu điểm đến theo `GET /destinations`. Đã thử trên Chrome: chữ 130% không tràn ngang, tắt hiệu ứng thì đứng yên. Chưa kiểm trên máy Android thật. Chờ Sang duyệt.
- Ghi nhận: **Sang chốt** ("ok") ba mục cho Trang chủ người mới SCR-APP-51b: Hỏi AI, Lịch trình gợi ý, Điểm đến ⇒ vẽ lại. Không có Tin tức, Nơi nổi bật, Cộng đồng, thời tiết. Lịch trình gợi ý là ý tưởng đặt sẵn trong app (nơi đi, số ngày, sở thích), bấm thì mở biểu mẫu đã điền sẵn; lịch mẫu từng ngày cần backend thêm. Đã thử trên Chrome: chữ 130% không tràn ngang, nút từ 48 px. Chưa kiểm trên máy Android thật. Chờ Sang duyệt.
- Ghi nhận: **Sang chốt** "bỏ cái sáu điểm đến thay vì cái khác và chỗ Hỏi đáp AI thì nên để search box" ⇒ SCR-APP-51b: ô hỏi AI thành ô tìm "Tìm nơi bạn muốn đi"; mục Sáu điểm đến thay bằng "Bạn thích kiểu đi nào?" với tám nhóm sở thích của backend (`Interest`). Thêm khung SCR-APP-51h (đang gõ tìm, có bàn phím và kết quả). Ô tìm chỉ lọc điểm đến và gợi ý có sẵn; hỏi đáp tự do với AI chờ backend (M3). Thêm bảy icon Phosphor (MIT). Đã thử trên Chrome: chữ 130% không tràn ngang ở 51b, nút từ 48 px. Chưa kiểm trên máy Android thật. Chờ Sang duyệt.
- Ghi nhận: **Sang chốt** "đổi cái avt sang trái để bên phải là icon thông báo" ⇒ đầu màn cấp đầu: avatar bên trái cạnh lời chào, nút chuông bên phải, tiêu đề lớn ở dòng dưới; áp cho mọi khung SCR-APP-51 và mẫu dùng chung của Khám phá, Hành trình. Ô tìm đổi chữ thành "Tìm nơi muốn đi" để không bị cắt ở chữ 130%. Còn mở (DQ-31): chuông mở màn nào, vì chưa có màn Thông báo trong danh sách màn và backend. Đã thử trên Chrome: chữ 130% không tràn ngang, nút từ 48 px. Chưa kiểm trên máy Android thật. Chờ Sang duyệt.
- Ghi nhận: **Sang chốt** "thêm tên user vào" ⇒ đầu Trang chủ có tên người dùng dưới lời chào, cạnh avatar. Tên trong mockup là tên mẫu. Còn mở (DQ-30): `GET /account/me` chưa trả tên và Đăng ký bằng email chưa hỏi tên; chưa có tên thì chỉ hiện lời chào. SCR-APP-51f đổi dòng trên thành "Chào buổi tối". Chưa kiểm trên máy Android thật. Chờ Sang duyệt.
- Ghi nhận: **Sang chốt** "đổi bạn thích đi kiểu nào lên trên lịch trình gợi ý, tôi muốn thêm 1 banner chạy được" ⇒ SCR-APP-51b: ô tìm, banner, Bạn thích kiểu đi nào?, Lịch trình gợi ý. Banner ba tấm đặt sẵn trong app, tự chuyển 5 giây một tấm, có nút dừng, vuốt được. Thêm icon dừng và chạy (Phosphor, MIT). Đã thử trên Chrome: chạy tám lượt đều vòng lại đúng, nút dừng và chạy lại đúng, tắt hiệu ứng thì không tự chạy, chữ 130% không tràn ngang, nút từ 48 px. Chưa kiểm trên máy Android thật. Chờ Sang duyệt.
- Ghi nhận: **Sang chốt** "bỏ mấy cái cuối tuần ở đà lạt, chỉnh sửa cái box search nó có thể dạng dropdown được luôn nếu user đã có lịch trình" ⇒ bỏ hàng gợi ý bấm nhanh ở SCR-APP-51b. Ô tìm có ở mọi dạng Trang chủ, thay ô hỏi AI ở SCR-APP-51. Người đã có chuyến thì ô có mũi tên, bấm thì sổ xuống "Chuyến của bạn" (tối đa ba) và "Tạo chuyến mới". Thêm khung SCR-APP-51i (danh sách đang mở). Đã thử trên Chrome: mở, đóng bằng mũi tên, phím Esc, chạm ra ngoài đều đúng; chữ 130% không tràn ngang, nút từ 48 px. Chưa kiểm trên máy Android thật. Chờ Sang duyệt.
- Ghi nhận: **Sang chốt** "màn 51b, search box quá xấu nó có thể bấm vào là vào trợ lý AI tư vấn lên lịch và hỏi đáp địa điểm" ⇒ SCR-APP-51b bỏ ô tìm, thay bằng thẻ Trợ lý AI có hai lối tắt "Lên lịch trình" và "Hỏi địa điểm", dẫn tới SCR-APP-15. Rút khung SCR-APP-51h (trang tìm của người mới), mã không dùng lại. Banner thay tấm nói về AI bằng Hà Nội để khỏi lặp. Còn mở (DQ-32): BRD mới có chatbot sửa lịch trình, hỏi đáp địa điểm cần phiếu CR và backend; trong lúc chờ mở Biểu mẫu chuyến đi và Khám phá. Đã thử trên Chrome: chữ 130% không tràn ngang, nút từ 48 px, tắt hiệu ứng thì đứng yên. Chưa kiểm trên máy Android thật. Chờ Sang duyệt.
- Ghi nhận: **Sang chốt** (kèm ảnh mẫu một app khác) "cái chỗ trợ lý AI nó kiểu kiểu như vậy nhưng tôi muốn nó đẹp hơn" ⇒ thẻ Trợ lý AI ở SCR-APP-51b vẽ lại: nền xanh có núi và đường bay, nhân vật nón lá nhô khỏi mép thẻ, ô nhập trắng, nút vàng. Cả thẻ là một nút; bỏ hai lối tắt "Lên lịch trình", "Hỏi địa điểm", ý của chúng đưa vào dòng phụ. Không có nút micro như ảnh mẫu vì phải xin quyền ghi âm, bàn phím đã có sẵn. Đã thử trên Chrome: chữ 130% không tràn ngang, tắt hiệu ứng thì đứng yên. Chưa kiểm trên máy Android thật. Chờ Sang duyệt.
- Ghi nhận: **Sang** phản hồi thẻ Trợ lý AI "to quá xấu rồi" ⇒ SCR-APP-51b thu thẻ từ 148 còn 88, bỏ núi, đường bay, ghim và nút vàng; nhân vật nhỏ trong khung tròn, ô trong mờ có mũi tên. Đã thử trên Chrome: chữ 130% không tràn ngang. Chưa kiểm trên máy Android thật. Chờ Sang duyệt.
- Ghi nhận: **Sang** phản hồi thẻ Trợ lý AI "còn to, hãy làm nó đẹp hơn" ⇒ SCR-APP-51b đổi thành thanh một hàng cao 64, bỏ ô lồng trong thẻ, nhân vật trong khung tròn trắng. Đã thử trên Chrome: chữ 130% không tràn ngang. Chưa kiểm trên máy Android thật. Chờ Sang duyệt.
- Ghi nhận: **Sang chốt** "tôi vẫn chọn hiện tại, lấy màn 51b làm chuẩn, cập nhật các màn trang chủ" ⇒ giữ thanh Trợ lý AI màu xanh ở SCR-APP-51b, không dùng các kiểu đã vẽ thử (ô hỏi nền trắng, bong bóng, nền trong suốt). Khung 51, 51c đến 51g, 51i theo bố cục 51b: thanh Trợ lý AI, thẻ ảnh lớn, "Bạn thích kiểu đi nào?", "Lịch trình gợi ý"; ảnh chuyến cao bằng banner. Ô tìm ở Trang chủ bỏ, danh sách chuyến sổ xuống chuyển sang nút "3 chuyến" cạnh tiêu đề "Chuyến của bạn". Bỏ dải "Nơi tham quan". Đã thử trên Chrome: mở, đóng danh sách bằng nút, phím Esc, chạm ra ngoài đều đúng; chữ 130% không tràn ngang, nút từ 48 px. Chưa kiểm trên máy Android thật. Chờ Sang duyệt.
- Ghi nhận: **Sang chốt** "chỗ trợ lý AI tôi muốn có thể dropdown ra cái lịch trình sắp tới của user có thể bấm theo dõi lịch trình" ⇒ thanh Trợ lý AI có nút "Lịch" khi chuyến đã có lịch (SCR-APP-51, 51e, 51f): sổ xuống tối đa ba điểm của ngày gần nhất và nút "Theo dõi lịch trình" mở SCR-APP-20. Người mới, chưa chọn phương án, AI đang xếp lịch thì giữ mũi tên. Bỏ danh sách "3 chuyến" để khỏi có hai chỗ sổ xuống sát nhau, thay bằng "Xem tất cả" mở Hành trình; rút khung SCR-APP-51i, mã không dùng lại. Thêm khung SCR-APP-51j, 51k. Đã thử trên Chrome: mở, đóng bằng nút, phím Esc, chạm ra ngoài đều đúng; chữ 130% không tràn ngang, nút từ 48 px. Chưa kiểm trên máy Android thật. Chờ Sang duyệt.
- Ghi nhận: **Sang chốt** "bỏ chữ lịch đi, và ở màn 51 bỏ luôn cái Đà Nẵng Hội An" ⇒ nút trên thanh Trợ lý AI chỉ còn mũi tên xuống trong khung tròn 48; trình đọc màn hình vẫn đọc "Lịch sắp tới". SCR-APP-51 và 51j bỏ dòng bản nháp, xem bản nháp ở Hành trình. Chưa kiểm trên máy Android thật. Chờ Sang duyệt.
- Ghi nhận: **Sang chốt** ("ok") tiêu đề Trang chủ chỉ còn hai câu ⇒ "Bạn muốn đi đâu?" cố định cho SCR-APP-51, 51b, 51c, 51d, 51j; lúc đang đi (51e, 51f, 51k) là "Ngày {n} ở {điểm đến}". Bỏ "Sắp đi … rồi!", "Làm tiếp chuyến nhé", "Đang lên lịch cho bạn", "Hôm nay đã xong" vì lặp lại thẻ chuyến. Chưa kiểm trên máy Android thật. Chờ Sang duyệt.
- Ghi nhận: **Sang chốt** "ở màn 51e chào buổi sáng/tối chứ không ghi ngày và bỏ mấy cái lịch trình sau đó, muốn xem thì trang khác" ⇒ SCR-APP-51e, 51k: dòng trên tên người dùng là lời chào theo buổi, bỏ mục "Sau đó". Xem các điểm còn lại bằng "Lịch hôm nay" hoặc mũi tên trên thanh Trợ lý AI. Chưa kiểm trên máy Android thật. Chờ Sang duyệt.
- Ghi nhận: **Sang chốt** ("tại vì tôi chạy chiến dịch marketing", rồi "ok") ⇒ SCR-APP-51, 51c, 51d, 51j có banner chiến dịch cao 96 dưới thẻ chuyến, đứng yên, đóng được, chỉ hiện khi đang có chiến dịch; 51e, 51f, 51k không hiện. SCR-APP-51b thêm tấm chiến dịch đứng đầu banner. Chữ và ảnh là mẫu. Còn mở (DQ-33): nội dung từ máy chủ và màn quản trị cần phiếu CR; giai đoạn 1 không thu analytics nên chưa đo được lượt xem, lượt bấm. Chưa kiểm trên máy Android thật. Chờ Sang duyệt.
- Ghi nhận: **Sang duyệt** Trang chủ SCR-APP-51, mọi khung ("duyệt, làm tiếp SCR-APP-15").
- SCR-APP-15 Trò chuyện với AI: tám khung (mở đầu, đang gõ, AI đang trả lời, AI hỏi mục còn thiếu, đủ thông tin chờ tạo, hỏi địa điểm, nơi chưa có trong app, mở tuỳ chọn câu trả lời). Tên trên thanh là "Trợ lý AI" cho khớp Trang chủ. Đổi so với spec cũ: tin người dùng nền xanh đậm theo design system đã duyệt; vào màn không tự bật bàn phím để thấy đủ ba câu gợi ý; hỏi ngày thì mở lịch. Không vẽ khung lỗi và mất mạng. Câu trả lời của AI là chữ mẫu. Còn mở: DQ-32 (hỏi đáp địa điểm cần CR và backend), DQ-34 (có lưu cuộc trò chuyện cũ không). Đã thử trên Chrome: chữ 130% không tràn ngang, nút từ 48 px, mở và đóng tuỳ chọn đúng, tắt hiệu ứng thì đứng yên. Chưa kiểm trên máy Android thật. Chờ Sang duyệt.
- Ghi nhận: **Sang duyệt** SCR-APP-15 ("duyệt, làm tiếp SCR-APP-52").
- SCR-APP-52 Khám phá: năm khung (chính, đang gõ tìm, không tìm thấy, đang tải, khi có Đã lưu và Cộng đồng). Đổi so với spec cũ: lưới hai cột thành danh sách một cột có giờ hôm nay và giá, vì địa điểm không có ảnh và bộ dữ liệu của backend chưa nơi nào có đánh giá; tên màn cùng hàng với avatar. Địa điểm trong hình lấy từ bộ dữ liệu của backend. Còn mở: DQ-35 (thứ tự khi chưa có đánh giá). Đã thử trên Chrome: gõ không dấu ra đúng, đổi điểm đến giữ từ khoá và loại, chữ 130% không tràn ngang, nút từ 48 px. Chưa kiểm trên máy Android thật. Chờ Sang duyệt.
- Ghi nhận: **Sang chốt** "research và thiết kế lại cái khám phá này có thể khác đi về tính năng" ⇒ SCR-APP-52 bản danh sách chưa duyệt, vẽ ba hướng ở `spikes/screens/kham-pha.html`: A cẩm nang điểm đến, B bản đồ trước, C chọn nơi thích rồi AI xếp lịch. Căn cứ: bản cũ là danh bạ địa điểm, xem xong không đưa vào chuyến được; Polarsteps và Roadtrippers có nút thêm vào chuyến ngay ở Khám phá, Tripadvisor đổi danh sách thành bản đồ. Thêm vào lịch đã lưu dùng được `PUT …/activities` đang có; hướng C cần backend nhận danh sách nơi muốn ghé khi tạo chuyến. Đề xuất A, có nút mở bản đồ. Bản đồ trong hình là hình minh hoạ. Chờ Sang chọn.
- Ghi nhận: **Sang chốt** "chọn A kèm bản đồ của B" ⇒ SCR-APP-52 vẽ lại thành cẩm nang từng điểm đến, có bản đồ: mười khung (chính, đang gõ tìm, không tìm thấy, đang tải, khi có Đã lưu và Cộng đồng, thêm vào chuyến, bản đồ, mở một nhóm, chưa có chuyến tới nơi đó, đã thêm). Mã 52 đến 52e giữ nghĩa cũ. Thêm vào chuyến dùng `PUT …/activities` đang có; nhóm "Vào cửa miễn phí", "Mở tới tối" (đóng cửa từ 21:00) do app tự gom vì API địa điểm không lọc được theo giá, giờ. Số nơi lấy từ bộ dữ liệu của backend; bản đồ là hình minh hoạ. Đã thử trên Chrome: chữ 130% không tràn ngang, nút từ 48 px, thêm vào ngày khác, đổi điểm đến, đóng tấm trượt bằng Esc, chạm ghim thì thẻ chạy theo. Chưa kiểm trên máy Android thật. Chờ Sang duyệt.
- Ghi nhận: **Sang duyệt** SCR-APP-52 ("duyệt, làm tiếp SCR-APP-11").
- SCR-APP-11 Hành trình: mười một khung (chính, chưa có chuyến nào, đang đi, AI đang xếp lịch, lịch chưa khớp, bản nháp đã quá ngày đi, mở tuỳ chọn, hỏi lại trước khi xoá, đã xoá, đang tải, khi có Đã lưu và chuyến nhóm). Đổi so với spec cũ: chuyến gần nhất là tấm vé có tuyến đường theo số ngày đã đi; bản nháp ghi đúng việc cần làm tiếp; thêm bản nháp đã quá ngày đi; nút "Tạo chuyến" ở đầu màn. Chỉ dùng trường `TripSummary` đang có. App phải tải hết chuyến rồi mới chia nhóm vì API xếp theo lần sửa gần nhất. Đã thử trên Chrome: chữ 130%, nút từ 48 px, xoá từng chuyến tới khi trống, đóng bằng Esc, tắt hiệu ứng thì đứng yên. Chưa kiểm trên máy Android thật. Chờ Sang duyệt.
- Ghi nhận: **Sang chốt** "thay vì làm section như vậy thì hãy làm 1 toggle button cho 3 trạng thái nháp sắp tới đã qua, bỏ cái tạo chuyến đi xấu quá" ⇒ SCR-APP-11: bỏ chia mục, dùng nút gạt Nháp, Sắp tới, Đã qua (mở vào Sắp tới, chuyến đang đi nằm ở Sắp tới, Nháp có số chuyến); bỏ nút "Tạo chuyến" ở đầu màn, chỉ còn ở màn trống. Thêm ba khung 11l Nháp, 11m Đã qua, 11n Chưa có chuyến sắp tới. Đã thử trên Chrome: chữ 130%, nút từ 48 px, gạt qua lại, xoá trong từng trạng thái. Chưa kiểm trên máy Android thật. Chờ Sang duyệt.
- Đã thử thêm hai ô "Nhờ AI lên lịch", "Tự tạo chuyến đi" vào SCR-APP-11. Ghi nhận: **Sang chốt** "xấu bỏ đi, làm tiếp màn khác" ⇒ bỏ hai ô, SCR-APP-11 giữ bản nút gạt ba trạng thái; tạo chuyến bằng nút AI ở thanh đáy. Làm tiếp SCR-APP-42.
- SCR-APP-42 Tài khoản: sáu khung (chính, email chưa xác minh, người mới chưa có tên, hỏi lại khi đăng xuất, đang tải, khi có Nhắc lịch và Vị trí). Đổi so với spec cũ: "Đã lập {n} chuyến" thành mục "Nơi đã đi" trên sáu điểm đến, app tự tính từ các chuyến đã qua, không cần API mới. Đã thử trên Chrome: chữ 130%, nút từ 48 px, mở và đóng hộp thoại đăng xuất, bật công tắc. Chưa kiểm trên máy Android thật. Chờ Sang duyệt.
- Ghi nhận: **Sang chốt** "button đăng xuất button đỏ vào, cả màu của button đăng xuất khi xác nhận cũng đỏ, ngoài ra tôi thấy 4 cái section Hồ sơ du lịch, ... không hợp lý" và "về các thông báo như nhắc lịch hay xin quyền truy cập nên thêm 1 section đi Quyền truy cập" ⇒ SCR-APP-42: hai nút "Đăng xuất" nền đỏ. Bốn dòng cũ chia lại: Hồ sơ du lịch thành thẻ "Sở thích du lịch" hiện sẵn lựa chọn; mục "Quyền truy cập" có Thông báo, Vị trí; mục "Tài khoản" có "Đăng nhập và mật khẩu", "Dữ liệu và quyền riêng tư"; Điều khoản và Thông tin ứng dụng thành liên kết nhỏ cuối màn. Rút khung 42f, mã không dùng lại; thêm 42g Giải thích trước khi xin quyền, 42h Máy đang chặn quyền. Nhắc lịch chưa có ở backend, chưa có thì ẩn dòng. Đã thử trên Chrome: chữ 130%, nút từ 48 px, bật tắt công tắc, "Để sau", Esc, hộp thoại đăng xuất. Chưa kiểm trên máy Android thật. Chờ Sang duyệt.
- Ghi nhận: **Sang duyệt** SCR-APP-42 ("duyệt, làm tiếp SCR-APP-12").
- SCR-APP-12 Biểu mẫu chuyến đi: tám khung (chính, đã điền đủ, chọn ngày, đi nhiều nơi, thêm lựa chọn, bấm tạo khi còn thiếu, nhiều nơi hơn số ngày, hỏi số người). Đổi so với spec cũ: sáu điểm đến xếp lưới ba cột thay cho hàng cuộn ngang; "Thêm lựa chọn" mở tấm trượt thay cho gấp mở tại chỗ, nhờ vậy ba mục bắt buộc và nút tạo nằm gọn trong một màn. Mọi ô đều khớp `TripInput`. `form.js` của design system thêm tham số `quiet` cho `valid()` để dựng khung lỗi mà trang không tự cuộn. Đã thử trên Chrome: điền từ đầu tới lúc gửi, báo ô thiếu, hỏi số người, đóng tấm trượt bằng Esc, chữ 130% không tràn ngang, nút từ 48 px. Chưa kiểm trên máy Android thật. Chờ Sang duyệt.
- Ghi nhận: **Sang chốt** "research 10 đối thủ du lịch học cách họ design màn lên plan và bắt trend hiện đại" và "xong thì vẽ 3 hướng cho tôi chọn" ⇒ SCR-APP-12 bản đầu chưa duyệt, vẽ ba hướng ở `spikes/screens/bieu-mau.html`: A mở từng thẻ (Airbnb), B chạm trên bản đồ (Trip.com, Polarsteps), C kể một câu (Layla, Mindtrip). Cả ba chỉ dùng field của `TripInput`. Có dữ liệu của chín đối thủ (Klook chặn truy cập, Traveloka không mở được phần lập lịch), chưa xem được app Android gốc của đối thủ nào. Đã thử trên Chrome: điền đủ, bấm tạo khi còn thiếu, chữ 130%, nút từ 48 px, giảm chuyển động. Chưa kiểm trên máy Android thật. Chờ Sang chọn.
- Ghi nhận: **Sang chốt** "mỗi lần tạo ra 1 màn là commit" ⇒ mỗi màn mockup xong là một commit riêng, ngày commit là ngày thật.
- Lối vào Trợ lý AI ở SCR-APP-51b: ba kiểu G (không khung), H (ba nút viền mảnh), I (kính mờ trên nền trời) ở `spikes/screens/tro-ly.html`, mỗi kiểu có ba việc Tư vấn, Lên lịch, Địa điểm. Thêm icon `chat`. Chờ Sang chọn.
- Ghi nhận: **Sang chốt** "quá xấu, cải thiện ui/ux" ⇒ bỏ ba hướng A, B, C của SCR-APP-12. Vẽ lại ở `spikes/screens/bieu-mau.html` theo ngôn ngữ các màn đã duyệt: ảnh lớn của nơi đến, sáu nơi là ảnh tròn, biểu mẫu là tấm vé có đường chấm, nhân vật đi một chặng sau mỗi mục bắt buộc. Tám khung, chưa gắn mã, chưa thay SCR-APP-12 trong `index.html`. Chưa vẽ: giờ đi, giờ về, phương tiện (`departureTime`, `returnTime`, `preferredTransport`, `intercityTransport`). Đã thử trên Chrome: điền đủ, bấm tạo khi còn thiếu, chữ 130%, nút từ 48 px, giảm chuyển động. Chưa kiểm trên máy Android thật. Chờ Sang duyệt.
- Ghi nhận: **Sang chốt** "tôi có thể chọn đi ở đâu trên Việt Nam không chỉ ở 6 điểm này sửa luôn spec" ⇒ SCR-APP-12 có ô "Tìm nơi bất kỳ ở Việt Nam" mở màn Tìm nơi đến (tìm không dấu, theo tên tỉnh mới và cũ, lọc theo vùng). Bản vẽ ở `spikes/screens/bieu-mau.html` gắn mã 12 đến 12l, 12 khung; thêm giờ đi, giờ về, phương tiện và hộp "Đi mấy người?". SCR-APP-42 mục Nơi đã đi chỉ hiện nơi đã đi, bỏ "trên 6". Design spec sửa theo (MASTER v1.4); BRD, PRD-GD1, contract và dữ liệu địa điểm chờ chọn phương án ở CR-006 của `travel-spec`. Backend hiện mới có dữ liệu 6 nơi. Đã thử trên Chrome: sáu kiểu từ khoá, tối đa 5 nơi, điền tới lúc gửi, chữ 130%, nút từ 48 px, giảm chuyển động. Chưa kiểm trên máy Android thật. SCR-APP-12 chưa duyệt.
- Ghi nhận: **Sang chốt** "đang thiết kế mockup UI nên chưa quan tâm, tôi muốn có thể chọn tất cả. Bỏ mấy chỗ nào mà địa điểm 6 đi" ⇒ phần dữ liệu ở CR-006 để sau. Bản tấm vé thay SCR-APP-12 cũ trong `index.html` (`bieu-mau.js`, `bieu-mau.css`, danh sách 58 nơi đủ 34 tỉnh, thành phố ở `noi-den.js`). Hàng ảnh tròn cuộn ngang, cuối hàng là "Tất cả". SCR-APP-52 có nút "Nơi khác" mở cùng màn Tìm nơi đến, thêm khung 52k, 52l. Bỏ khung 15g Nơi chưa có trong app, mã không dùng lại. Trang design system bỏ biểu mẫu cũ (`form.js`, `form.css`). Đã thử trên Chrome: tìm theo tên tỉnh cũ, lọc vùng, đổi nơi ở Khám phá, chữ 130%, nút từ 48 px, không lỗi script. Chưa kiểm trên máy Android thật.
- Ghi nhận: **Sang chốt** "các màn tạo chuyển khó dùng tôi cần dễ dùng và thân thiện hơn bỏ mấy cái Hà nội đà nẵng đi" ⇒ SCR-APP-12 bỏ bản tấm vé một màn, vẽ lại thành bốn bước, mỗi bước một câu hỏi: đi đâu, ngày nào, mấy người và bao nhiêu tiền, thích gì. Bỏ hàng ảnh tròn các thành phố, thay bằng ô gõ tên và bốn vùng; chọn một nơi là quay về ngay. Lịch mở sẵn trên màn; số người và ngân sách có nút chọn nhanh; bước cuối có thẻ xem lại. Bỏ khung 12h Hỏi số người, mã không dùng lại; thêm 12m, 12n, 12o, 12p. Tìm nơi đến xếp theo chữ cái, nơi chưa có ảnh dùng biểu tượng ghim, áp cho cả SCR-APP-52k. Khác đề xuất "một màn là đủ" của báo cáo nghiên cứu, theo phản hồi của Sang. Design spec sửa theo (MASTER v1.5). Đã thử trên Chrome: đi hết bốn bước tới lúc gửi, bấm tiếp khi còn thiếu, nhiều nơi hơn số ngày, quay lại, chữ 130%, nút từ 48 px, giảm chuyển động. Chưa kiểm trên máy Android thật. Chờ Sang duyệt.
- Ghi nhận: **Sang duyệt** SCR-APP-12 bản bốn bước ("duyệt, làm tiếp SCR-APP-13").
- SCR-APP-13 Thứ tự điểm đến: bảy khung (chính, có thứ tự nhanh hơn, đã đổi sang thứ tự nhanh hơn, chưa có thời gian đi lại, đang kéo đổi chỗ, đi năm nơi, đang tính). Tấm trượt mở từ nút mới "Đổi thứ tự đi" ở bước 1 của SCR-APP-12 khi có từ 2 nơi (từ M3). Danh sách kéo được hoặc bấm mũi tên; chọn phương tiện thì hiện thứ tự nhanh hơn và nút "Đổi", theo `GET /routing/destination-order`. Đổi so với spec cũ: danh sách đứng trước, phương tiện và đề xuất đứng sau. Thêm icon `plane`, `train`, `bus` (Phosphor, MIT). Giờ đi lại trong mockup là số mẫu. Đã thử trên Chrome: kéo, mũi tên, bốn phương tiện, đổi, dùng, Esc, chữ 130%, nút từ 48 px, giảm chuyển động. Chưa kiểm trên máy Android thật. Chờ Sang duyệt.
- Ghi nhận: **Sang duyệt** SCR-APP-13 ("duyệt, làm tiếp SCR-APP-14").
- SCR-APP-14 Nơi ở đã đặt: mười hai khung (14 đến 14l). Mở từ dòng mới "Nơi ở đã đặt" ở bước 4 của SCR-APP-12. Tìm theo tên, không thấy thì nhập địa chỉ và kiểm ghim trên bản đồ, rồi nhập tiền phòng (bắt buộc, FR-ATP2-15, 52). Khác spec cũ: chia thành từng bước ngắn thay cho một tấm dài; thêm dòng cho biết ngân sách còn lại; nhiều điểm đến thì mỗi nơi một nơi ở (BRD chưa nói rõ, là hướng đề xuất của mockup). Backend chưa nhận nơi ở. Tên nơi ở trong mockup là tên mẫu. Đã thử trên Chrome: tìm, nhập địa chỉ đúng và sai, thiếu giá, giá vượt ngân sách, sửa, bỏ, nhiều nơi, Esc, chữ 130%, nút từ 48 px. Chưa kiểm trên máy Android thật. Chờ Sang duyệt.
- Ghi nhận: **Sang duyệt** SCR-APP-14, gồm cách mỗi điểm đến một nơi ở ("duyệt, làm tiếp SCR-APP-16"). BRD và contract chưa có phần này, cần bổ sung khi backend làm nơi ở đã đặt.
- SCR-APP-16 Chờ tạo lịch trình: sáu khung (chính, đang xếp lịch, lâu hơn 40 giây, đã xong, tạo lại lịch đã có, chuyến đi vừa được đổi). Nhân vật đi qua bốn chặng trên ảnh nơi đến, đúng bốn `stage` của `PlanJob`, không có phần trăm giả. Khác spec cũ: bỏ thanh tiến độ, thay bằng đường bốn chặng và bốn dòng đánh dấu; thêm trạng thái đã xong, tạo lại, chuyến vừa đổi. Không có nút Huỷ vì DX-03 chưa chốt. Không vẽ khung mất mạng. Đã thử trên Chrome: chạy hết bốn chặng, xem lại, chữ 130%, giảm chuyển động. Chưa kiểm trên máy Android thật. Chờ Sang duyệt.
- Ghi nhận: **Sang duyệt** SCR-APP-16 ("duyệt, làm tiếp SCR-APP-17").
- SCR-APP-17 Lỗi tạo lịch trình: năm khung (AI lỗi, chờ quá lâu, không có phương án phù hợp, nơi đến chưa đủ dữ liệu, tạo lại bị lỗi và lịch cũ còn nguyên). Cùng khung với SCR-APP-16. Khác spec cũ: nút "Sửa thông tin" chung đổi thành ba dòng thông tin có "Đổi", mở đúng bước của biểu mẫu; mục nên đổi có nền vàng. Câu báo viết ngắn lại theo mã lỗi, không hiện nguyên văn `messageVi`. Không vẽ khung mất mạng và khung "Lỗi khác" (chỉ khác câu chữ, ghi trong spec). Đã thử trên Chrome: thử lại gửi một lần, chữ 130%, nút từ 48 px. Chưa kiểm trên máy Android thật. Chờ Sang duyệt.
- Ghi nhận: **Sang duyệt** SCR-APP-17 ("duyệt, làm tiếp SCR-APP-18").
- SCR-APP-18 Giới hạn tạo lịch trình: năm khung (có đồng hồ đếm ngược, chưa biết phải chờ bao lâu, hết giờ chờ, chuyến đã có lịch, khi có giới hạn 10 lần mỗi ngày). Đổi câu "Bạn thao tác quá nhanh" thành "Nghỉ tay một chút nhé". Bốn khung đầu theo `COMMON_RATE_LIMITED` và `Retry-After`; khung 18e theo FR-ATP2-27, backend chưa làm. Đã thử trên Chrome: đếm từ 00:45 về 0 rồi đổi nội dung, chữ 130%, nút từ 48 px. Chưa kiểm trên máy Android thật. Chờ Sang duyệt.
