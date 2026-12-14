# Hỏi ba điều, để người dùng quyết

Màn "Biểu mẫu chuyến đi" nên là **một màn ngắn với ba câu hỏi bắt buộc (đi đâu, khi nào, bao nhiêu tiền), phần còn lại để riêng và ghi rõ "Không bắt buộc"**. Không nên làm kiểu trò chuyện, cũng không cần chia thành nhiều bước. Trong chín đối thủ có dữ liệu, mẫu gần với app của mình nhất là Polarsteps và Trip.com: điền ít, thấy hết lựa chọn trên một chỗ, rồi bấm một nút để AI làm. Điểm khác lớn nhất là ngân sách: **không thấy đối thủ nào có ô nhập tổng ngân sách ở màn tạo chuyến**, nên phải tự thiết kế ô này và nói rõ vì sao hỏi. Người dùng đối thủ bực nhất khi mất dữ liệu, bị hỏi nhiều và chờ mà không biết gì, vì vậy màn chờ 60 giây quan trọng ngang với biểu mẫu. Bản vẽ SCR-APP-12 hiện tại đã đi đúng hướng, cần sửa vài chỗ nhỏ nêu ở phần áp dụng. Giới hạn cần nhớ: **không xem được bản app Android gốc của đối thủ nào**, chưa thấy thử nghiệm công khai nào làm riêng cho màn tạo chuyến, và chưa có nghiên cứu thiết kế nào làm trên người dùng Việt Nam.

## Báo cáo dựa trên chín đối thủ, không phải mười

Danh sách ban đầu có mười mục. Klook chặn truy cập. Traveloka chỉ xem được ô tìm khách sạn; tính năng "Trợ lý lập lịch trình" có tên trong [menu của Traveloka](https://www.traveloka.com/vi-vn/hotel) nhưng không mở được. Vì vậy mục Traveloka/Klook không có dữ liệu về lập kế hoạch. Đây là thiếu sót đáng tiếc, vì tính năng của Traveloka có lẽ là đối thủ tiếng Việt gần nhất. Nên cài app đó lên điện thoại Android và xem tay.

Với chín đối thủ còn lại, dữ liệu đến từ trang web, ảnh giới thiệu trên App Store, ảnh chụp bản iPhone và bài viết. Bản Android thật có thể khác. Thông tin được xem hoặc đọc ngày 12/12/2026.

| Đối thủ | Nguồn xem được | Độ chắc |
|---|---|---|
| Wanderlog | Dùng thử trang web cỡ điện thoại | Cao |
| Airbnb, Booking.com | Xem trang web tiếng Việt cỡ điện thoại | Cao cho ô tìm kiếm. Phần AI chỉ đọc bài viết |
| Trip.com | Dùng thử một lần trên web máy tính | Khá. Chưa thấy trong app |
| Polarsteps | Ảnh chụp bản iPhone, không thấy phần cuối màn | Khá. Một số chi tiết chỉ đọc đoạn trích tìm kiếm |
| Layla | Trang chủ web và ảnh iPhone | Trung bình |
| Google | Bài của hãng và một bài dùng thử | Trung bình |
| Mindtrip | Bài của hãng, ảnh quảng cáo, đánh giá | Yếu. Hãng ghi [bản Android "sắp có"](https://mindtrip.ai/what-mindtrip-does) |
| Tripadvisor | Bài dùng thử năm 2024; bản hiện tại chỉ đọc đoạn trích | Yếu và cũ |

## Đối thủ hỏi rất ít và gần như không hỏi tiền

Các app này chia thành ba kiểu. Kiểu nào hợp tuỳ vào việc app trả lại thứ gì sau khi bấm nút.

**Kiểu thứ nhất là biểu mẫu ngắn.** [Wanderlog](https://wanderlog.com/plan/create) chỉ bắt buộc điểm đến; ngày đi ghi rõ là không bắt buộc. Họ hỏi ít được vì kết quả chỉ là một kế hoạch trống để người dùng tự điền. [Polarsteps](https://screensdesign.com/showcase/polarsteps) dùng một màn cuộn gồm điểm đến, chiều đi, kiểu di chuyển và nút "Generate itinerary" cố định ở đáy. [Trip.com](https://www.trip.com/webapp/tripmap/tripplanner?source=seo_H5_homepage) gom còn điểm đến và số ngày, phần sở thích thu gọn; cạnh nút AI là nút "Tự tạo". [Booking.com](https://www.booking.com/index.vi.html) xếp ba dòng trong một khung. [Airbnb](https://www.airbnb.com.vn/) xếp ba thẻ Địa điểm, Thời gian, Khách; mỗi lúc mở một thẻ, thẻ xong thu lại thành một dòng có ghi giá trị đã chọn.

**Kiểu thứ hai là hỏi lần lượt.** Bản Tripadvisor năm 2024 có [bốn câu](https://ca.news.yahoo.com/tried-tripadvisors-free-ai-tool-123101378.html): đi đâu, khi nào, với ai, thích gì. Chưa xác minh được bản này còn dùng hay không.

**Kiểu thứ ba là trò chuyện.** [Layla](https://media.screensdesign.com/avs-pp-640/08923c5af259455ea017757e0ef8e548.webp) thêm thẻ ảnh, nút trả lời nhanh và thanh tiến độ để người dùng đỡ lạc. Mindtrip và [Google](https://blog.google/products-and-platforms/products/search/summer-travel-tips-google-search-ai/) cho mô tả chuyến đi bằng lời. Riêng CEO Airbnb nói [khung chat không hợp làm giao diện du lịch](https://techcrunch.com/2026/05/20/airbnb-gets-into-hotels-expands-ai-for-host-onboarding-and-customer-support/).

| Việc | Cách làm đáng học |
|---|---|
| Chọn nhiều nơi | Trip.com, Polarsteps: mỗi nơi là một thẻ nhỏ, bỏ được bằng dấu × |
| Gợi ý số ngày | Trip.com ghi "Suggested: 4 days" cho Đà Nẵng |
| Số khách | Airbnb dùng nút trừ, cộng |
| Tiền | Airbnb để giá ở bộ lọc sau khi có kết quả; Trip.com chỉ hỏi hạng chỗ ở; Wanderlog để trong kế hoạch |
| Bỏ qua câu không bắt buộc | Polarsteps chọn sẵn "Không ưu tiên"; Wanderlog ghi "(optional)" |
| Báo thiếu | Wanderlog để nút luôn bấm được, hiện chữ đỏ ngay dưới ô thiếu |

Đánh giá của người dùng cho thấy nơi đối thủ đang yếu. Người dùng Layla than app [quên thông tin giữa cuộc trò chuyện, có người mất cả lịch trình](https://itunes.apple.com/us/rss/customerreviews/page=1/id=6758730467/sortby=mostrecent/json). Người dùng Mindtrip kể app [chờ rất lâu rồi báo lỗi, mở lại thì thấy kết quả đã có](https://itunes.apple.com/us/rss/customerreviews/page=1/id=6503107567/sortby=mostrecent/json). Wanderlog bị chê vì [câu hỏi và mẹo bật lên liên tục](https://play.google.com/store/apps/details?id=com.wanderlog.android&hl=en&gl=US). Một người dùng Polarsteps chê [quá nhiều lần bấm](https://itunes.apple.com/us/rss/customerreviews/page=1/id=947925763/sortby=mostrecent/json). Đây là ý kiến lẻ, không phải thống kê, nhưng đều chỉ về một hướng: hỏi ít và giữ thông tin luôn nhìn thấy được.

## Xu hướng 2025-2026: ảnh thật thắng hiệu ứng

**Ảnh nơi chốn đáng theo nhất**, vì ở đây ảnh chính là thứ người dùng đang chọn. Ảnh chỉ để trang trí thì [hiếm khi có ích](https://blog.adobe.com/en/publish/2017/06/08/best-practices-for-hero-images). Vì vậy ảnh nên nằm ở sáu thẻ điểm đến, không nằm sau ô nhập tiền hay ngày.

**Một nút chính thật nổi cũng đáng theo.** Google công bố rằng phong cách Material 3 Expressive giúp mắt tìm ra nút chính [nhanh hơn tới 4 lần](https://design.google/library/expressive-material-design-google-research). Cũng nghiên cứu đó cho thấy bố cục ảnh xếp tự do trông hiện đại hơn nhưng khó dùng hơn, và bỏ chữ khỏi nút làm app khó dùng hơn. Đây là số do hãng tự công bố, không có bên độc lập kiểm chứng.

**Airbnb cho thấy cách tạo cá tính có chừng mực.** Họ dồn sự vui mắt vào [vài biểu tượng nổi khối](https://www.itsnicethat.com/articles/airbnb-app-redesign-140525), còn ô nhập giữ nền trắng, chữ đen. Bộ biểu tượng đó mất khoảng hai năm. Với app mình, sáu ảnh điểm đến đẹp và đồng đều rẻ hơn mà hợp nội dung hơn.

**Hai thứ nên tránh là nền kính mờ và gắn ký hiệu lấp lánh AI khắp nơi.** Kính mờ làm [chữ khó đọc](https://www.nngroup.com/articles/liquid-glass/) và là ngôn ngữ thiết kế của iPhone. Ký hiệu AI dày đặc [gây nhiễu chứ không tạo mới lạ](https://www.nngroup.com/articles/state-of-ux-2026/). Kiểu ô to ô nhỏ (bento) cũng không hợp phần điểm đến, vì ô to ngầm nói rằng nơi đó tốt hơn.

**AI trong du lịch đang chuyển sang "điền gọn, sửa kỹ".** Trip.com và Google trả kết quả dạng kế hoạch có bản đồ, từng ngày, rồi cho sửa tiếp. Phần khác biệt nằm ở kết quả và quyền sửa. Điều này khớp nguyên tắc "AI đề xuất, người dùng quyết định".

Người Việt khá cởi mở với hướng này. Trong khảo sát của Agoda, [81% định dùng AI cho chuyến tới, nhưng chỉ 28% tin thông tin AI đưa ra, còn 59% trung lập](https://e.vnexpress.net/news/travel/vietnamese-travelers-lead-asia-in-readiness-to-use-ai-for-travel-planning-agoda-5044210.html). Họ sẽ thử, nhưng app phải tự chứng minh. Nói thẳng phần "chưa gồm" hay "ước tính chưa đủ" vì thế là lợi thế.

## Bảy quy tắc có căn cứ nhất

**Đếm số ô, đừng đếm số bước.** Nghiên cứu trang thanh toán của Baymard cho thấy [số ô ảnh hưởng tới người dùng nhiều hơn số bước](https://baymard.com/blog/checkout-flow-average-form-fields). Một hãng phân tích biểu mẫu kết luận [không kiểu nào luôn thắng](https://zuko.io/blog/single-page-or-multi-step-form); một màn hợp với 2-5 ô. App mình có ba quyết định bắt buộc nên một màn là đủ.

**Dùng nút chọn cho việc rõ ràng, không dùng chat.** Điểm đến, ngày, tiền đều có câu trả lời cụ thể. [Amadeus](https://amadeus.com/en/engineering-blog/articles/ai-chatbot-travel-chat-generated-ui-decisional-ux) khuyên chỉ dùng trò chuyện khi người dùng còn mơ hồ. Một thử nghiệm nhỏ với 36 người [không thấy chat đáng tin hơn giao diện thường](https://wp.unil.ch/persuasivelab/files/2026/03/wild-interaction-matters.pdf); nguồn này chỉ đọc được đoạn trích.

**Ghi chữ cho cả hai loại ô.** Khi chỉ đánh dấu ô không bắt buộc, [32% người dùng vẫn gặp lỗi bỏ sót](https://baymard.com/blog/required-optional-form-fields). Hướng dẫn của chính phủ Anh thì chỉ ghi phần không bắt buộc, nên hai nguồn chưa thống nhất. Ghi cả hai là cách an toàn.

**Nút gửi luôn sáng và bấm được.** Nút mờ [khó đọc và gây khó hiểu](https://design-system.service.gov.uk/components/button/). Bấm khi còn thiếu thì đưa tới đúng chỗ thiếu. Báo lỗi sau khi người dùng nhập xong ô đó, và [xoá lỗi ngay khi đã đúng](https://baymard.com/blog/inline-form-validation).

**Tiền thì gõ số, không kéo thanh.** Thanh kéo [chỉ hợp khi gần đúng là đủ](https://www.nngroup.com/articles/gui-slider-controls/). Nút gợi ý mức tiền cũng không vô hại: nghiên cứu về quyên góp cho thấy [mức đặt sẵn kéo lệch lựa chọn và làm một số người bỏ](https://www.iza.org/publications/dp/8680). Chuyện này chưa được thử với ngân sách du lịch.

**Không cần thanh phần trăm cho biểu mẫu ngắn.** Tổng hợp 32 thử nghiệm khảo sát cho thấy [thanh chạy đều không làm giảm bỏ dở](https://research.google/pubs/where-am-i-a-meta-analysis-of-experiments-on-the-effects-of-progress-indicators-for-web-surveys/). Câu "Còn thiếu: ngân sách" có ích hơn.

**Khi chờ lâu, cho thấy việc thật đang làm.** Trên một trang du lịch giả lập, khi phải chờ 60 giây, [63% vẫn chọn dịch vụ chậm nếu thấy nó đang làm gì; không thấy thì chỉ 23%](https://pubsonline.informs.org/doi/10.1287/mnsc.1110.1376). Nghiên cứu này từ năm 2011 và làm trên web. Nó cũng cảnh báo: khoe công sức rồi đưa kết quả dở thì bị chấm thấp hơn. Còn cố tình làm chậm thì vô ích, vì dữ liệu chat AI gần đây cho thấy [trả lời chậm không được điểm cộng](https://arxiv.org/abs/2611.33050).

## Áp dụng: giữ khung hiện tại, sửa sáu chỗ

Bản vẽ SCR-APP-12 đã có ba mục bắt buộc và nút tạo trong một màn, sáu ảnh điểm đến hiện hết, phần tuỳ chọn ở tấm trượt. Khung này khớp với bằng chứng nên **giữ nguyên, không vẽ lại từ đầu**. Nhận xét dưới đây dựa trên đặc tả và mã bản vẽ, chưa phải trên máy Android thật.

| Khối | Nên làm | So với bản vẽ hiện tại |
|---|---|---|
| Đi đâu | Sáu ảnh bằng nhau, đánh số theo thứ tự đi, hiện "Đã chọn 2/5" | **Sửa 1:** chạm nơi thứ sáu đang không có phản hồi. Hiện câu "Chọn tối đa 5 điểm đến." đã có trong đặc tả |
| Khi nào | Lịch tháng, khoá ngày đã qua và ngày quá 14, hiện số ngày | Giữ. Nếu số nơi nhiều hơn số ngày thì báo ngay tại điểm đến |
| Ngân sách | Ô gõ số tự tách hàng nghìn, nói rõ "cho cả chuyến" | **Sửa 2:** thêm dòng đọc lại "5 triệu đồng cho cả chuyến" và một câu lý do, ví dụ "Để xếp phương án vừa túi tiền lên trước" |
| Số người | Nút trừ, cộng, bắt đầu ở "Chưa chọn" | **Sửa 3:** cho gõ số hoặc nhấn giữ, vì đoàn 20 người đang phải bấm 20 lần |
| Thêm lựa chọn | Sở thích, giờ, phương tiện ở tấm trượt; đóng lại thì hiện những gì đã chọn | **Sửa 4:** ghi "Không bắt buộc" cho mục này và "Cần có" cho ba mục chính |
| Nút "Tạo lịch trình" | Một nút nổi nhất, cố định ở đáy | **Sửa 5:** nút đang được vẽ mờ khi còn thiếu. Để sáng luôn; chỉ khoá sau khi bấm để tránh gửi hai lần |

Có một chỗ bản vẽ đúng hơn lời khuyên chung. Nhiều nguồn khuyên điền sẵn giá trị hay gặp, như Booking.com để sẵn 2 người lớn. Ở đây không nên: app có luật phân biệt điều người dùng tự nhập với điều hệ thống tạm tính. "Chưa chọn", rồi hỏi lại một lần khi bấm tạo, trung thực hơn. Hộp hỏi này phải có "Bỏ qua" và nói rõ sẽ tạm tính 1 người, đúng như bản vẽ.

**Sửa 6 là màn chờ.** Đặc tả hiện chỉ có vòng tiến trình chung, trong khi máy chủ đã định báo bốn giai đoạn thật: đọc yêu cầu, lấy dữ liệu địa điểm, tạo phương án, kiểm tra và tính chi phí. Nên hiện bốn dòng này và đánh dấu dần, theo cách [Trip.com](https://www.trip.com/webapp/tripmap/tripplanner?source=seo_H5_homepage) hiện khung từng ngày sau khoảng 2 giây rồi đánh dấu việc đã xong. Phía trên để tóm tắt chuyến đi. Phía dưới giữ câu "Thường mất dưới một phút. Bạn có thể rời màn này". Không bịa bước, không chạy phần trăm giả. Ba phương án hiện được trả về cùng lúc, nên chưa thể cho xem trước từng cái.

Về tính thu hút, chỉ nên đầu tư vào ba khoảnh khắc: ảnh phản hồi khi chạm chọn, nút tạo khi đã đủ thông tin, và lúc phương án đầu tiên hiện ra. Đây là suy luận từ nghiên cứu cho thấy người ta nhớ một trải nghiệm chủ yếu qua [lúc cao trào và lúc kết thúc](https://ideas.repec.org/a/eee/jobhdp/v170y2022ics0749597822000334.html). Phần nhập tiền giữ yên tĩnh. Không có đối thủ nào được thấy đưa ba phương án cạnh nhau, nên màn so sánh là chỗ tạo khác biệt thật nhưng cũng không có mẫu để chép.

### Bốn việc cần chủ sản phẩm quyết

| Câu hỏi | Đề xuất | Vì sao |
|---|---|---|
| Có nút "Huỷ" khi chờ không? | Có | Nguồn về chờ lâu khuyên [cho dừng](https://www.nngroup.com/articles/progress-indicators/). Việc này (DX-03) đang chờ duyệt nên chưa được vẽ như đã chốt |
| Có nút mức tiền nhanh không? | Chưa thêm ở bản đầu | Dễ kéo lệch ngân sách và chưa có số liệu người Việt để chọn mức |
| Có "ngày linh hoạt" không? | Để giai đoạn sau | Airbnb, Booking.com, Trip.com đều có, nhưng máy chủ hiện chưa nhận loại dữ liệu này |
| Có ô "Muốn AI lưu ý thêm gì?" không? | Để giai đoạn sau | Polarsteps, Trip.com có ô ghi chú; máy chủ hiện chưa nhận. Nên thêm nếu người thử hay hỏi |

## Những chỗ bằng chứng còn yếu

Phần lớn số liệu về biểu mẫu đến từ trang mua hàng và khảo sát ở Mỹ, châu Âu. Áp sang app du lịch Việt Nam là suy luận. Nghiên cứu về báo lỗi, nút mờ và thanh kéo chủ yếu là ý kiến chuyên gia hoặc thử nghiệm nhỏ. Con số "chia nhiều bước tăng 86%" hay gặp trên mạng không rõ cách đo nên không dùng ở đây. Các số của Google, Baymard và Agoda do chính hãng công bố.

Không tìm thấy nghiên cứu nào về cách người Việt nhập số tiền có nhiều số 0, cũng như về việc chờ AI 60 giây trên điện thoại. Cũng chưa xác minh được đối thủ nào có màn "xem lại trước khi tạo".

## Kết luận

Ngân sách là điểm mạnh và cũng là rủi ro lớn nhất của màn này. Đối thủ tránh hỏi tiền nên người dùng chưa quen. Nếu một người chưa biết nên để bao nhiêu, họ có thể dừng ngay tại ô đó. Không tài liệu nào trả lời được việc này, phải thử với người thật.

Trước khi viết mã, nên cho 5-8 người Việt dùng bản vẽ trên máy Android và quan sát bốn điều: họ mất bao lâu, có dừng ở ô ngân sách không, có mở "Thêm lựa chọn" không, và có chịu chờ hết một phút không. Nếu nhiều người dừng ở ô tiền, hãy thêm gợi ý cách ước lượng trước khi nghĩ tới nút mức nhanh. Cùng buổi đó, mở "Trợ lý lập lịch trình" của Traveloka trên điện thoại để lấp khoảng trống lớn nhất của báo cáo này.
