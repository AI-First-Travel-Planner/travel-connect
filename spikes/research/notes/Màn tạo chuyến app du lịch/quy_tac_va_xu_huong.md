# Quy tắc thiết kế có bằng chứng và xu hướng 2025-2026 cho màn tạo chuyến trên Android

Nhãn độ mạnh bằng chứng:
- **[A]** nghiên cứu có số liệu (ghi rõ nếu nhỏ, cũ, hoặc do hãng tự công bố)
- **[B]** hướng dẫn chính thức (W3C, Android, GOV.UK)
- **[C]** ý kiến chuyên gia hoặc kiểm thử định tính
- **[D]** bài xu hướng, blog nhà cung cấp

"→" là hệ quả cho màn này, do người ghi suy ra từ nguồn, không phải lời của nguồn.

## 1. Một trang, nhiều bước, accordion hay hội thoại

### Takeaway
Không có bằng chứng chắc chắn rằng kiểu nào luôn thắng. Số trường phải điền và chất lượng từng control ảnh hưởng nhiều hơn số bước. Với 3 mục bắt buộc và vài mục tuỳ chọn, hướng hợp nhất là một màn cuộn ngắn, phần tuỳ chọn thu gọn, có tóm tắt. Đây là suy luận, chưa có thử nghiệm trực tiếp cho biểu mẫu lập chuyến đi.

### Cited Findings
- [A, hãng nghiên cứu tự công bố, 2024] Số trường ảnh hưởng tới khả năng dùng của checkout nhiều hơn hẳn số bước. Trung bình 5,1 bước và 11,3 trường; phần lớn site chỉ cần 8 trường; 17% người dùng từng bỏ vì checkout phức tạp. — [Baymard 2024](https://baymard.com/blog/checkout-flow-average-form-fields) → Đếm trường, không đếm bước: chỉ điểm đến, ngày, ngân sách hiện là mục phải làm.
- [C, 2023] Accordion đã xong mà chỉ còn tiêu đề buộc người dùng mở lại để soát; nên thu thành **tóm tắt có dữ liệu đã nhập**. Nút Back phải về bước trước, không thoát cả luồng. Bài chỉ nêu quan sát định tính, không có số. — [Baymard 2023](https://baymard.com/blog/accordion-checkout-usability) → Mục đã điền thu lại phải hiện "Đà Lạt, Huế", "12-15/03 · 4 ngày"; Back hệ thống đóng lịch hoặc bottom sheet trước, không làm mất dữ liệu.
- [D, cập nhật 10/2026] Dữ liệu của một hãng phân tích form: "không kiểu nào luôn chuyển đổi tốt hơn". Một bước hợp 2-5 trường, một loại thông tin; nhiều bước hợp từ 6 trường, chia được nhóm chủ đề, người dùng có động lực. Sửa lỗi mất dữ liệu khi bấm Back cho tới 10% chuyển đổi. — [Zuko](https://zuko.io/blog/single-page-or-multi-step-form)
- [D, số liệu yếu] Một thử nghiệm giữ nguyên trường, tách 1 trang thành 3 bước: tổng tỷ lệ thoát tăng từ khoảng 8% lên khoảng 10%, chuyển đổi ròng không đổi; trên di động nhanh hơn khoảng 16 giây nhưng thoát nhiều hơn ở điểm chuyển. Không công bố cỡ mẫu chính xác hay ý nghĩa thống kê. — [A. Li](https://www.atticusli.com/blog/posts/the-form-chunking-illusion/) → Tách bước mà không bỏ trường thì đừng kỳ vọng lợi ích.
- [D] Con số "nhiều bước tăng 86%" hay được dẫn là của HubSpot, dẫn lại qua bên thứ ba; không thấy phương pháp. — [Zuko](https://zuko.io/blog/single-page-or-multi-step-form) → Không dùng làm căn cứ.
- [B] GOV.UK: bắt đầu bằng một câu hỏi mỗi trang; được gộp câu liên quan khi nghiên cứu người dùng ủng hộ. Chỉ thêm chỉ báo tiến độ nếu thử bản không có mà vẫn khó; một dịch vụ bỏ chỉ báo 12 bước mà tỷ lệ và thời gian hoàn thành không xấu đi. — [GOV.UK question pages](https://design-system.service.gov.uk/patterns/question-pages/) → Hướng dẫn này viết cho dịch vụ công; với form ngắn, áp "một việc mỗi nhóm" thay vì một trang mỗi câu.
- [A, nhỏ, luận văn 2026] 36 người, mỗi người lập lịch trình một ngày bằng cả chatbot và GUI trên cùng backend: không khác biệt có ý nghĩa về tin cậy (p = .62) và cảm giác kiểm soát (p = .44). — [ĐH Lausanne](https://wp.unil.ch/persuasivelab/files/2026/03/wild-interaction-matters.pdf) (đọc qua trích đoạn tìm kiếm, PDF quá lớn để mở) → Không có lý do về tin cậy để đổi biểu mẫu thành chat.
- [A thứ cấp] Nghiên cứu đặt vé 2021 với sinh viên: chatbot tốn công suy nghĩ hơn giao diện quen; hài lòng với chatbot cao hơn ở việc mở, hài lòng với giao diện quen cao hơn ở việc đóng. Khảo sát nội bộ nhỏ (N=30) của hãng: 13% thích chatbot hơn website. Khuyến nghị: hội thoại cho việc mơ hồ, UI xác định khi ý định và ràng buộc đã rõ. — [Amadeus 09/2026](https://amadeus.com/en/engineering-blog/articles/ai-chatbot-travel-chat-generated-ui-decisional-ux) → Điểm đến, ngày, tiền, số người đều là ràng buộc rõ: dùng control, không dùng chat.
- [C] Accordion trên màn nhỏ giảm cuộn và cho thấy toàn cảnh nội dung ([NN/g](https://www.nngroup.com/articles/accordions-complex-content/)), nhưng cũng có thể gây mất phương hướng ([NN/g video](https://www.nngroup.com/videos/accordions-on-mobile/)). (đọc qua trích đoạn) → Chỉ thu gọn phần tuỳ chọn; không giấu mục bắt buộc.

| Kiểu | Thắng khi | Với màn này |
|---|---|---|
| Một màn cuộn | 2-5 trường, cần thấy toàn cảnh | Hợp nhất cho 3 mục bắt buộc |
| Nhiều bước | Từ 6 trường, nhóm rõ, động lực cao | Chỉ đáng nếu mỗi bước có nội dung giàu (ảnh điểm đến, lịch) và lưu trạng thái |
| Accordion | Nhiều nhóm, nhiều người chỉ cần vài nhóm | Hợp cho phần tuỳ chọn, kèm tóm tắt |
| Hội thoại | Ý định mơ hồ, khám phá | Chỉ làm đường phụ |

### Inferences
- Phương án cân bằng: một màn với ba khối lớn (Đi đâu, Khi nào, Ngân sách), một hàng thu gọn "Thêm chi tiết (không bắt buộc)", thanh đáy có tóm tắt và nút gửi. Chọn ngày và nhập tiền mở bottom sheet.
- Nếu chọn nhiều bước thì tối đa 3 bước, vì chỉ có 3 quyết định bắt buộc.

### Gaps
- Không tìm thấy thử nghiệm ngẫu nhiên có bình duyệt so ba kiểu trên di động, cũng không có thử nghiệm công khai cho form lập chuyến đi.
- Ngưỡng 5-6 trường là kinh nghiệm nhà cung cấp, không phải ngưỡng đã chứng minh.

## 2. Bắt buộc và tuỳ chọn, nút gửi, kiểm lỗi, mặc định, tóm tắt, tiến độ

### Takeaway
Ghi rõ cả mục bắt buộc lẫn tuỳ chọn, giữ nút gửi bấm được và chỉ ra chỗ thiếu, kiểm lỗi sau khi người dùng xong trường rồi xoá lỗi ngay khi đã đúng. Không điền sẵn vẫn ổn nếu trạng thái trống nói rõ "chưa chọn" và có lối tắt một chạm.

### Cited Findings
- [A, hãng, 2018, có bổ sung số 2021] Khi chỉ đánh dấu trường tuỳ chọn, 32% người dùng gặp lỗi kiểm tra; 75% người dùng di động gặp vấn đề nặng trên site không đánh dấu rõ cả hai loại; chỉ 14% site đánh dấu cả hai. Câu chung "mọi trường đều bắt buộc" thường bị bỏ qua. — [Baymard](https://baymard.com/blog/required-optional-form-fields)
- [B] GOV.UK trái một phần: ghi "(optional)" ở mục tuỳ chọn, **không** dùng dấu sao cho mục bắt buộc. — [GOV.UK](https://design-system.service.gov.uk/patterns/question-pages/) → Dùng chữ, không dùng dấu sao: "Cần có" ở ba khối chính, "Không bắt buộc" ở khối phụ. Thoả cả hai nguồn.
- [B] Nút vô hiệu tương phản kém và gây khó hiểu; tránh nếu có thể, chỉ dùng khi nghiên cứu cho thấy dễ hiểu hơn. — [GOV.UK button](https://design-system.service.gov.uk/components/button/)
- [C] Nút vô hiệu không nói thiếu gì, thường không nhận focus, trên di động hay nằm ngoài màn. Thay bằng: để bấm được, báo số lỗi và đưa tới lỗi đầu. Chấp nhận vô hiệu sau khi bấm để chống gửi đôi. — [Smashing 2021](https://www.smashingmagazine.com/2021/08/frustrating-design-patterns-disabled-buttons/) → Nút luôn bấm được; thiếu dữ liệu thì cuộn tới khối thiếu, hiện lỗi bằng chữ, đọc cho TalkBack. Sau khi gửi thì khoá và đổi nhãn "Đang gửi".
- [A, N=22, 2009, nhỏ và cũ] Kiểm lỗi tại chỗ: thành công +22%, lỗi -22%, hài lòng +31%, thời gian -42%, số lần mắt dừng -47%. Kiểm trước hoặc trong lúc gõ cho kết quả kém hơn kiểm sau khi rời trường. — [A List Apart](https://alistapart.com/article/inline-validation-in-web-forms/); cỡ mẫu theo [nguồn phụ](https://formtitan.com/OptimizationTips/Online-Form-Inline-Validation)
- [C, 2024] Báo lỗi sớm làm người dùng ngắt và tưởng mình sai; lỗi phải biến mất ngay khi giá trị hợp lệ; xác nhận tích cực cho cảm giác tiến triển. — [Baymard](https://baymard.com/blog/inline-form-validation) → Không báo "ngân sách quá thấp" khi mới gõ "5"; kiểm khi đóng bàn phím. Khối đã đủ hiện dấu tích kèm giá trị.
- [A] Nudge sau khi chỉnh thiên lệch công bố: tổng thể d ≈ 0,04 [0,00-0,14]; nhóm "cấu trúc" (gồm mặc định) 0,12 [0,00-0,43], chưa ngã ngũ; nhóm "thông tin" 0,00. — [Maier và cs., PNAS 2022](https://pmc.ncbi.nlm.nih.gov/articles/PMC9351501/) → Đừng hứa hiệu quả lớn từ nhắc nhở hay câu chữ thúc đẩy.
- [C] Đừng bắt nhập lại dữ liệu đã có trong luồng. — [NN/g date input](https://www.nngroup.com/articles/date-input/) → Quay lại từ màn chờ hoặc màn kết quả phải còn nguyên mọi lựa chọn.
- [A] Meta-analysis 32 thử nghiệm: thanh tiến độ đều **không** giảm bỏ cuộc đáng kể; kiểu nhanh lúc đầu chậm về cuối giảm bỏ cuộc, kiểu ngược lại tăng; khi có thưởng nhỏ, thanh đều còn làm tăng bỏ cuộc. — [Villar, Callegaro, Yang 2013](https://research.google/pubs/where-am-i-a-meta-analysis-of-experiments-on-the-effects-of-progress-indicators-for-web-surveys/) → Form ngắn không cần thanh phần trăm. Nếu muốn phản hồi: "Còn thiếu: ngân sách".

### Inferences
- Quy tắc "không điền sẵn" va với lời khuyên dùng mặc định thông minh. Cách dung hoà: lối tắt phải chạm mới có giá trị ("Cuối tuần này", "5.000.000 ₫"), và nêu giả định khi bỏ trống ("Chưa chọn số người: AI chưa tính theo đầu người"). Câu chữ cụ thể phải khớp hành vi thật của Backend.
- Tóm tắt sát nút gửi dùng được ba việc: soát lỗi, cho biết AI sẽ dùng gì, cho thấy tiến triển mà không cần thanh phần trăm.
- Đặt placeholder kiểu "VD 5.000.000" dễ bị nhầm là giá trị đã điền; nên để gợi ý ngoài ô.

### Gaps
- Số liệu kiểm lỗi tại chỗ chưa thấy bản lặp lại độc lập. Không có thử nghiệm định lượng trực tiếp về nút vô hiệu.

## 3. Ngày, ngày linh hoạt, tiền, stepper, thẻ ảnh

### Takeaway
Lịch tháng cho khoảng ngày gần, ô gõ số cho tiền (mức nhanh chỉ là lối tắt), stepper kèm ô gõ cho số người. Thanh trượt không hợp cho ngân sách bắt buộc.

### Cited Findings
**Ngày**
- [C, 2017] Lịch hợp sự kiện trong vòng khoảng một năm và hợp chọn khoảng; giữ khoảng hiển thị ổn định khi đã chọn ngày đi; vô hiệu cặp vô lý (ngày về trước ngày đi, ngày đã qua); gắn nhãn hôm nay; tránh ba dropdown ngày/tháng/năm; luôn cho gõ. — [NN/g](https://www.nngroup.com/articles/date-input/) → Lịch cuộn dọc theo tháng, hiện rõ đang chờ "ngày đi" hay "ngày về"; chọn ngày đi xong thì mờ các ngày vượt 14 ngày kèm câu "Tối đa 14 ngày"; chân sheet hiện "4 ngày 3 đêm".
- [C, 2015] Trong kiểm thử, gộp sáu dropdown ngày thành một date picker cho kết quả tốt hơn nhiều; loại control quyết định nhiều hơn số trường. — [L. Wroblewski](https://www.lukew.com/ff/entry.asp?1950)
- [D, ảnh rò rỉ] Một sàn đặt phòng lớn thử lịch có thêm tab linh hoạt theo tháng và biên ngày; bản gộp cả hai được ghi là đã triển khai 07/2023, không công bố số. — [GoodUI](https://goodui.org/leaks/booking-a-b-c-d-tests-and-detects-a-better-calendar-widget/) → Ngày linh hoạt là mẫu phổ biến, chưa có số công khai. Cần Backend hỗ trợ; không tự thêm nếu contract chưa có.

**Tiền**
- [C] Thanh trượt chỉ dùng khi giá trị gần đúng là đủ; dải rộng khó chỉnh; dễ lệch khi nhấc ngón; ngón tay che nhãn. — [NN/g sliders](https://www.nngroup.com/articles/gui-slider-controls/)
- [C] Stepper không hợp đại lượng liên tục như giá tiền. — [NN/g steppers](https://www.nngroup.com/articles/input-steppers/)
- [A, khảo sát 2024] Trái chiều: ô gõ gây thiên về số tròn và kém chính xác hơn thanh trượt ở câu hỏi có đáp án. — [YouGov](https://yougov.com/en-us/articles/50633-comparing-slider-scales-to-textboxes-for-survey-responses) → Bối cảnh khảo sát trên thang cố định, khác với nhập ngân sách; số tròn cũng không hại ở đây. Vẫn chọn ô gõ.
- [B] Thao tác kéo phải có cách khác bằng một lần chạm (WCAG 2.2 SC 2.5.7, mức AA). — [W3C](https://w3c.github.io/wcag/understanding/dragging-movements.html) → Nếu vẫn dùng thanh trượt thì phải có ô gõ.
- [A] Mức gợi ý **có** làm lệch lựa chọn: thử nghiệm thực địa trên nền tảng quyên góp cho thấy mức mặc định tác động mạnh tới từng lựa chọn nhưng tổng tiền không đổi; mức 50 € còn khiến một số người bỏ. — [IZA DP 8680](https://www.iza.org/publications/dp/8680) Hơn 400.000 người: mốc cao thu nhiều tiền hơn, mốc thấp thu nhiều người hơn. — [Stanford GSB](https://www.gsb.stanford.edu/faculty-research/publications/choosing-right-default-donation-amounts-each-donor-balance-multiple) → Nút mức nhanh không trung tính. Không tô sẵn mức nào, không gắn "phổ biến nhất" nếu không có số, trải đủ mức thấp, luôn kèm ô tự nhập.
- [D] Định dạng phân cách sai locale từng làm hỏng giá trị khi sửa: 13.000,00 bị nạp thành 13. — [Báo lỗi một app tài chính](https://feedback.lunchmoney.app/mobile-app/p/amount-field-rejects-space-separated-values) → Lưu số nguyên VND, định dạng "5.000.000 ₫" lúc gõ, giữ vị trí con trỏ, bàn phím số, kèm dòng đọc lại "5 triệu đồng · cho cả chuyến".

**Số người**
- [C] Stepper hợp giá trị rời rạc, chỉnh ít quanh một giá trị thường gặp; nút lớn, đặt ngang, có dấu cộng trừ; mờ nút khi chạm biên; kèm ô gõ và nhấn giữ. Nguồn khuyên đặt mặc định là giá trị hay gặp. — [NN/g steppers](https://www.nngroup.com/articles/input-steppers/); [Wroblewski](https://www.lukew.com/ff/entry.asp?1950) cũng thấy người dùng thích stepper cho số khách. → Ngược quy tắc không điền sẵn: hiện "Chưa chọn", chạm cộng lần đầu thành 1. Đi tới 20 bằng stepper mất 20 chạm, nên có ô gõ hoặc nhấn giữ. Phải có đường quay về "chưa chọn".

**Chọn điểm đến bằng ảnh**
- [A] Choice overload: 50 thử nghiệm, N=5.036, hiệu ứng trung bình gần 0 ([Scheibehenne 2010](https://abcwest.cogs.indiana.edu/pmwiki/pdf/scheibehenne.options.2010.pdf)); meta-analysis 2015 (99 quan sát, N=7.202) cho rằng có hiệu ứng khi tính độ phức tạp, độ khó, sở thích mơ hồ, mục tiêu ([Chernev 2015](https://www.kellogg.northwestern.edu/academics-research/research/detail/2015/when-product-assortment-leads-to-choice-overload-a-conceptual/)). → Sáu điểm đến hiện hết, không giấu sau tìm kiếm hay "xem thêm".
- [C] Chữ trên ảnh: tối thiểu 4,5:1, chữ lớn 3:1; ví dụ lớp đen 30% không đạt, 50% đạt mức 3:1; kiểm với ảnh xấu nhất. — [NN/g](https://www.nngroup.com/articles/text-over-images/) → Tên đặt dưới ảnh là chắc nhất; nếu đè lên ảnh thì có lớp tối ở đáy và đo từng ảnh trong sáu ảnh.
- [B] Vùng chạm tối thiểu 48x48dp; tương phản 4,5:1 cho chữ dưới 18sp và 3:1 cho chữ lớn. — [Android](https://developer.android.com/guide/topics/ui/accessibility/apps) → Cả thẻ là vùng chạm; trạng thái chọn gồm dấu tích, viền và chữ, không chỉ đổi màu.
- [B] Nút nhóm của Compose hỗ trợ chọn một, chọn nhiều, bắt buộc chọn; nút nối (connected) thay segmented button. — [Android](https://developer.android.com/develop/ui/compose/components/button-group)
- [B] Android 14 cho cỡ chữ tới 200% theo đường cong phi tuyến; Flutter khuyên thử ở 200%. — [Flutter docs](https://docs.flutter.dev/release/breaking-changes/android-14-nonlinear-text-scaling-migration) → Mức 130% là mức tối thiểu của dự án; tránh chiều cao cố định cho thẻ, chip, thanh đáy. Ở cỡ lớn, lưới ảnh 3 cột chuyển 2 cột, nhãn được xuống dòng.

### Inferences
- Sáu thẻ, lưới 2x3 hoặc 3x2, tỷ lệ ảnh bằng nhau, đếm "Đã chọn 2/5". Đủ 5 thì thẻ thứ sáu vẫn chạm được và giải thích giới hạn, thay vì mờ câm.
- Nếu thứ tự chọn không có nghĩa thì đừng đánh số 1, 2, 3: người dùng sẽ tưởng đó là thứ tự tham quan.

### Gaps
- Không có nghiên cứu công khai về nhập tiền VND (số chữ số 0 lớn) hay về mức nhanh trong ngân sách du lịch. Bằng chứng về mốc tiền đến từ quyên góp, chỉ là ngoại suy.
- Không tìm được số của hãng du lịch về tỷ lệ dùng ngày linh hoạt.

## 4. Thiết kế cảm xúc và hiệu ứng tâm lý

### Takeaway
Peak-end và tính minh bạch khi chờ có cơ sở khá. Goal-gradient và endowed progress có nghiên cứu gốc tốt nhưng ở thẻ tích điểm nhiều ngày, không phải form hai phút. Phần lớn nudge còn lại gần như mất tác dụng sau chỉnh thiên lệch.

### Cited Findings

| Hiệu ứng | Bằng chứng | Áp dụng hợp lệ | Thành dark pattern khi |
|---|---|---|---|
| Peak-end | [A, mạnh] 174 hiệu ứng, r = 0,581 [0,487-0,661], ngang điểm trung bình toàn trải nghiệm; thời lượng gần như không ảnh hưởng — [Alaybek 2022](https://ideas.repec.org/a/eee/jobhdp/v170y2022ics0749597822000334.html) | Đầu tư vào khoảnh khắc gửi và lúc hiện phương án đầu tiên | Kết thúc lấp lánh để che phần thiếu dữ liệu |
| Goal-gradient | [A, 2006] Thẻ cà phê: mua nhanh hơn khi gần thưởng; thẻ 12 ô có sẵn 2 dấu hoàn thành nhanh hơn thẻ 10 ô — [Kivetz và cs.](https://business.columbia.edu/faculty/research/goal-gradient-hypothesis-resurrected-purchase-acceleration-illusionary-goal) | Nói còn đúng một mục nữa | Thanh tiến độ giả |
| Endowed progress | [A, 2006] Rửa xe: 34% so với 19% hoàn thành; hiệu ứng phụ thuộc lý do được tặng và đơn vị tiến độ — [tổng hợp](https://www.coglode.com/nuggets/endowed-progress-effect), [Wharton](https://knowledge.wharton.upenn.edu/?p=5630) | Chỉ tính việc người dùng đã làm thật (đã chọn điểm đến từ màn trước) | "Đã xong 20%" khi chưa làm gì |
| Labour illusion | [A, 2011] xem mục 7 | Hiện việc thật đang làm | Cố tình trì hoãn, bước bịa |
| Aesthetic-usability | [A, nhiều nghiên cứu nhỏ] Thẩm mỹ nâng cảm nhận dễ dùng ([Tractinsky 2000](https://mycourses.aalto.fi/pluginfile.php/1645430/mod_folder/content/0/Tractinsky%20%282000%29.pdf)); với ứng dụng điện thoại, N=281, có ảnh hưởng tới cảm nhận và cả số câu trả lời đúng ([Frontiers 2023](https://www.frontiersin.org/journals/psychology/articles/10.3389/fpsyg.2023.1113842/full)) | Chăm ảnh và chữ | Dùng lời khen đẹp để bỏ qua lỗi dùng: phải đo thao tác, không chỉ hỏi ý kiến |
| Nudge chung | [A] Gần 0 sau chỉnh — [Maier 2022](https://pmc.ncbi.nlm.nih.gov/articles/PMC9351501/) | Giảm ma sát thật | Khan hiếm giả, ép xấu hổ |

- [A] Rà soát 642 website và app đăng ký dịch vụ năm 2024: khoảng 76% dùng ít nhất một dark pattern, gần 67% dùng từ hai. — [FTC/ICPEN](https://ftc.gov/news-events/news/press-releases/2024/07/ftc-icpen-gpen-announce-results-review-use-dark-patterns-affecting-subscription-services-privacy) (không riêng du lịch)
- [C, 01/2026] Gắn ký hiệu lấp lánh AI khắp nơi là nhiễu, không phải mới lạ; niềm tin dựa vào minh bạch, quyền kiểm soát, nhất quán, có hỗ trợ khi hỏng. — [NN/g State of UX 2026](https://www.nngroup.com/articles/state-of-ux-2026/)

### Inferences
- Ba khoảnh khắc đáng đầu tư: ảnh phản hồi khi chọn điểm đến; nút gửi khi đủ dữ liệu; lúc phương án đầu tiên hiện ra. Các phần còn lại giữ yên.
- Ba câu dễ chịu mà trung thực: "Còn thiếu ngân sách", "Đã đủ để lập lịch trình", "Bạn vẫn sửa được sau khi AI đề xuất".

### Gaps
- Không tìm thấy bản lặp lại đăng ký trước (thành công hay thất bại) cho endowed progress. Không được nói là "đã thất bại khi lặp lại", chỉ là "chưa thấy".
- Meta-analysis peak-end đo đánh giá hồi tưởng, không đo tỷ lệ quay lại app. Chưa đọc toàn văn phần kiểm tra thiên lệch công bố.

## 5. Material 3 Expressive (2025)

### Takeaway
Google công bố kết quả mạnh về **tìm thấy nút chính nhanh hơn**, nhờ kích thước, màu, hình, gom nhóm. Áp dụng có chừng cho form: một nút chính thật nổi, nhóm rõ, vài hình bo lớn. Đây là nghiên cứu nội bộ của hãng, không bình duyệt.

### Cited Findings
- [A, hãng tự công bố] 46 nghiên cứu, hơn 18.000 người, khoảng 3 năm; mắt tìm ra thành phần chính nhanh tới 4 lần trên 10 app; người trên 45 tuổi tìm nhanh ngang người trẻ; nhóm 18-24 ưa tới 87%; cảm nhận hiện đại +34%. — [Google Design](https://design.google/library/expressive-material-design-google-research)
- [A, cùng nguồn] Giới hạn do chính Google nêu: một bản playlist với ảnh sắp tự do trông hiện đại nhưng điểm dễ dùng **giảm**; bỏ nhãn chữ khỏi hành động làm giảm dễ dùng; một thiểu số đáng kể thích bản dịu hơn; ứng dụng ngân hàng là ví dụ có thể không hợp. — [Google Design](https://design.google/library/expressive-material-design-google-research) → Ảnh điểm đến theo lưới đều, không xếp lệch; mọi biểu tượng có nhãn; khối ngân sách giữ nghiêm, không hoạt ảnh thừa.
- [B] Bộ 35 hình trang trí có chuyển dạng sẵn. — [Google codelab](https://codelabs.developers.google.com/codelabs/mdc-102-objc) "Hero moment" là tầng biểu cảm cao nhất, gắn khoảnh khắc riêng của sản phẩm (tài liệu Wear OS). — [Android](https://developer.android.com/design/ui/wear/guides/get-started/levels-expression)
- [B/D] Loading indicator kiểu mới dành cho chờ **dưới 5 giây**; lâu hơn dùng thanh tiến độ thẳng hoặc tròn. — [9to5Google dẫn hướng dẫn M3](https://9to5google.com/2025/05/16/material-3-expressive-loading-indicator/) Bản lượn sóng có loại xác định và không xác định. — [Android](https://developer.android.com/develop/ui/compose/components/progress) → Không dùng hình biến dạng lặp cho chờ 60 giây.
- [Sự kiện kỹ thuật] Flutter lõi **chưa** có M3 Expressive; việc mới chuyển sang gói tách riêng, đang làm tới 12/2026. — [flutter#168813](https://github.com/flutter/flutter/issues/168813) → Hình dạng, nhóm nút nối, chuyển động lò xo phải tự dựng bằng widget thường, hoặc dùng gói cộng đồng (cần duyệt dependency). Thiết kế đừng phụ thuộc vào thành phần có sẵn.

### Inferences

| Chiến thuật | Dùng cho form | Không dùng |
|---|---|---|
| Kích thước | Nút gửi cao 56dp trở lên, rộng hết màn, luôn thấy | Nhiều nút lớn cạnh tranh |
| Màu | Màu chính chỉ cho nút gửi và trạng thái đã chọn | Tô mọi khối |
| Hình | Bo góc đổi khi thẻ được chọn | Hình lạ cho ô nhập |
| Gom nhóm | Mỗi quyết định một khối nền | Khung lồng khung |
| Chữ lớn | Câu hỏi khối, số tiền, khoảng ngày | Nhãn phụ; phải xuống dòng ở 130% |
| Chuyển động | Phản hồi chọn và gửi, ngắn | Lặp liên tục; phải tắt theo cài đặt hệ thống |

### Gaps
- Các trang m3.material.io không đọc được bằng công cụ, nên chưa xác minh số lượng "hero moment" khuyến nghị và thông số chữ nhấn mạnh. Google không công bố kết quả riêng cho form nhập liệu.

## 6. Xu hướng hình ảnh 2025-2026 và cái giá

### Takeaway
Ảnh lớn của nơi chốn là xu hướng đáng theo nhất vì ảnh ở đây chính là nội dung lựa chọn. Kính mờ là xu hướng rủi ro nhất. Bento và biểu tượng 3D chỉ có bằng chứng thẩm mỹ.

### Cited Findings
- **Kính mờ (Liquid Glass)** [C, 10/2025]: chữ trên nền rối khó đọc, hoạt ảnh vô mục đích, vùng chạm sát nhau, control ẩn hiện khó đoán; "ưu tiên phô diễn hơn dễ dùng". — [NN/g](https://www.nngroup.com/articles/liquid-glass/) Bật Reduce Transparency và tăng tương phản loại bỏ phần lớn độ trong. — [MacRumors](https://www.macrumors.com/2025/09/17/ios-26-liquid-glass-critiques/) → Đây cũng là ngôn ngữ iOS; trên Android dùng nền đặc cho thanh đáy và ô nhập.
- **Biểu tượng 3D, giao diện có chiều sâu** [D]: một app du lịch lớn làm lại 05/2025 với biểu tượng 3D vui, hoạt ảnh mượt, góc mềm; đội nội bộ dựng bộ biểu tượng trong khoảng hai năm. — [It's Nice That](https://www.itsnicethat.com/articles/airbnb-app-redesign-140525) → Chi phí sản xuất cao. Một bộ không đồng đều trông rẻ hơn biểu tượng phẳng. Nếu dùng, giới hạn ở chip sở thích, luôn có nhãn.
- **Ảnh lớn** [C]: ảnh thuần trang trí hiếm khi thêm giá trị, thường có hại hơn có lợi. — [Adobe](https://blog.adobe.com/en/publish/2017/06/08/best-practices-for-hero-images) Mắt bị ảnh trang trí hút rồi coi như vật cản. — [NN/g zigzag](https://nngroup.com/articles/zigzag-page-layout) → Ảnh chỉ đặt ở chỗ để chọn hoặc xác nhận điểm đến, không làm nền cho ô nhập.
- **Bento** [D]: chỉ có bài của nhà cung cấp; một bài cho là hợp khi có 4-8 mục quan trọng không đều nhau. — [SaaSFrame 2026](https://www.saasframe.io/blog/designing-bento-grids-that-actually-work-a-2026-practical-guide) → Sáu điểm đến ngang hàng, ô to nhỏ sẽ ngầm thiên vị. Dùng lưới đều; bento hợp phần tóm tắt hơn.
- **Generative UI** [C, 2024]: bài dự báo, không có dữ liệu; rủi ro là giao diện đổi liên tục và mất tính đoán trước. — [NN/g](https://www.nngroup.com/articles/generative-ui/) [A] Nghiên cứu giao diện sinh ra cho thấy dạng giao diện hơn dạng chat ở việc có cấu trúc, nhiều thông tin. — [arXiv 2508.19227](https://arxiv.org/html/2508.19227v2) → Áp dụng ở màn kết quả, không ở form. Form cần ổn định.
- **Chat kết hợp UI** [sự kiện]: bản Canvas du lịch của một máy tìm kiếm lớn (11/2025) nhận mô tả bằng lời, trả kế hoạch ở khung bên cạnh với ảnh, đánh giá, so sánh khách sạn, rồi cho hỏi tiếp để chỉnh. — [Google](https://blog.google/products/search/agentic-plans-booking-travel-canvas-ai-mode/) → Xu hướng là đầu ra có cấu trúc và chỉnh bằng lời sau, không phải bỏ control đầu vào.
- **Khác biệt hoá** [C, 2026]: bề mặt UI ngày càng ít tạo khác biệt vì ai cũng làm được giao diện tươm tất. — [NN/g](https://www.nngroup.com/articles/state-of-ux-2026/)

| Xu hướng | Quyết định đề xuất | Cái giá về tiếp cận |
|---|---|---|
| Ảnh nơi chốn lớn | Dùng, ở khối điểm đến và tóm tắt | Đo tương phản từng ảnh, có mô tả ảnh, chờ tải |
| Chữ lớn, khối màu M3E | Dùng có chừng | Vỡ dòng ở 130% |
| Biểu tượng 3D | Tuỳ chọn, ít | Khó hiểu nếu thiếu nhãn, nặng tệp |
| Bento | Chỉ cho tóm tắt | Thứ tự đọc của TalkBack |
| Kính mờ | Không | Tương phản không kiểm soát được |
| Ký hiệu lấp lánh AI | Tối đa một chỗ | Nhiễu |

### Inferences
- Cái khác biệt nên đến từ nội dung riêng (ảnh thật sáu điểm đến, cách nói rõ phần "chưa xác định") hơn là hiệu ứng bề mặt.

### Gaps
- Không có nghiên cứu độc lập về bento hay biểu tượng 3D đối với tốc độ, độ chính xác. Chưa xác minh được định dạng hoạt ảnh riêng của app du lịch nói trên.

## 7. UX riêng cho AI: đầu vào lai, minh bạch, chờ tới 60 giây, quyền kiểm soát

### Takeaway
Control có cấu trúc là đường chính, một ô ghi chú ngắn là đường phụ. Trước khi gửi, hiện đúng những gì AI sẽ dùng và phần nào bỏ trống. Khi chờ, hiện bước thật, ước tính rộng, cho huỷ và cho rời màn. Chờ 60 giây không phải lợi thế, chỉ là thứ làm dịu được.

### Cited Findings
**Đầu vào lai**
- [C, 08/2024, kiểm thử định tính] Control quanh ô nhập giúp khám phá tính năng, đặt ràng buộc, bớt gõ, vượt rào cản diễn đạt. Lỗi hay gặp: biểu tượng không nhãn (không người nào hiểu biểu tượng đũa thần), tên mơ hồ, gom lẫn nhiều việc. — [NN/g prompt controls](https://www.nngroup.com/articles/prompt-controls-genai/) → Nhãn thường: "Muốn AI lưu ý thêm gì?". Không đặt tên tính năng hoa mỹ.
- [A] Thử nghiệm thực địa lập lịch trình: AI giọng nhiệt tình khiến người dùng viết prompt dài hơn; cả giọng nhiệt tình và trung tính đều bán được nhiều gói hơn nhóm đối chứng. — [arXiv 2509.14259](https://arxiv.org/abs/2509.14259) → Giọng điệu có tác dụng thật; dùng câu hỏi thân thiện, tránh dùng để thúc mua.

**Minh bạch và kiểm soát**
- [B/A] Bộ 18 hướng dẫn tương tác người-AI, được 49 người làm thiết kế kiểm với 20 sản phẩm; chia theo bốn lúc: ban đầu, đang dùng, khi sai, theo thời gian. — [Microsoft](https://www.microsoft.com/en-us/research/publication/guidelines-for-human-ai-interaction/), [HAX](https://www.microsoft.com/en-us/haxtoolkit/ai-guidelines/) → Form lo phần "ban đầu": nói rõ sẽ nhận tối đa 3 phương án, mất tới khoảng 1 phút, có thể sửa tay.

**Chờ**
- [A, 2011, đọc toàn văn] Website du lịch giả lập. Thử nghiệm 1: N=266, chờ 10-60 giây, hiện danh sách hãng bay đang tìm làm tăng giá trị cảm nhận. Thử nghiệm 2: N=118, chọn dịch vụ chậm có minh bạch thay vì có ngay: 62% ở 30 giây, 63% ở 60 giây; không minh bạch chỉ 42% và 23%. — [Buell & Norton](https://pubsonline.informs.org/doi/10.1287/mnsc.1110.1376), [bản PDF](https://quartz-digitalbrain.pages.dev/The-labor-illusion.pdf)
- [A, cùng bài] **Điều kiện biên**: ở thử nghiệm 5 (hẹn hò), kết quả xấu thì minh bạch làm đánh giá **thấp đi**; chờ 30 giây bị chấm thấp hơn 15 giây (2,84 so với 3,21). → Hiện công sức rồi trả phương án dở còn tệ hơn im lặng. Khi ngân sách không đủ, báo sớm và nói rõ lý do.
- [A, 2026, N=240] Chờ chữ đầu 2, 9, 20 giây: 9 và 20 giây được coi là "cân nhắc" hơn 2 giây; hữu ích cao hơn có ý nghĩa chỉ ở 9 giây; hành vi không đổi. Không thử trên 20 giây. — [arXiv 2604.06183](https://arxiv.org/html/2604.06183)
- [A, 2026, dữ liệu thật] Cùng một văn bản thắng 57% phiếu khi hiện dần, 29% khi hiện ngay. Nhưng trả lời chậm hơn **không** được điểm cộng, và khiến người dùng ít hỏi tiếp hơn (324.029 cuộc trò chuyện; 4.378.514 lượt trả lời). — [arXiv 2611.33050](https://arxiv.org/abs/2611.33050) → Đừng trì hoãn giả. Hiện phương án ngay khi xong từng cái nếu Backend cho phép.
- [C] Từ 10 giây trở lên dùng chỉ báo xác định, không dùng vòng quay; ưu tiên đếm bước; ước tính rộng tay; nói đang làm gì; cho dừng; đừng kẹt ở phần trăm cuối. Một nghiên cứu được dẫn: có thanh động thì chịu chờ lâu khoảng gấp 3 so với không có gì. — [NN/g progress](https://www.nngroup.com/articles/progress-indicators/)
- **Mâu thuẫn nguồn**: NN/g khuyên thanh chạy chậm lúc đầu rồi nhanh dần; [Villar 2013](https://research.google/pubs/where-am-i-a-meta-analysis-of-experiments-on-the-effects-of-progress-indicators-for-web-surveys/) thấy kiểu nhanh lúc đầu giảm bỏ cuộc (bối cảnh khảo sát, người dùng phải làm việc, không phải chờ thụ động). → Tránh cả hai bằng cách dùng bước thật thay cho đường cong phần trăm.

### Inferences
- Cấu trúc màn chờ: tóm tắt yêu cầu đã gửi, danh sách bước, "Thường mất tới khoảng 1 phút", nút "Huỷ", câu "Bạn có thể rời màn này, mở lại chuyến đi để xem". Bước chỉ được hiện nếu trạng thái công việc từ máy chủ thật sự có; nếu contract chỉ có đang chờ/đang chạy/xong thì mô tả chung, không bịa bước.
- Khối xem trước khi gửi: "AI sẽ dùng: Đà Lạt, Huế · 12-15/03 · 8.000.000 ₫" và "Chưa cho biết: số người, sở thích". Chạm từng mục để sửa. Nhãn thiếu dùng đúng chữ trong design spec.
- Huỷ hoặc lỗi phải trả về form còn nguyên dữ liệu.

### Gaps
- Không có nghiên cứu đo trực tiếp chờ AI 60 giây trên di động; số 30-60 giây là từ website giả lập năm 2011.
- Chưa đọc được nguyên văn 18 hướng dẫn HAX bằng công cụ, nên không trích tên từng mục.

## 8. Danh sách quy tắc áp thẳng vào màn

### Takeaway
Hai mươi quy tắc gom từ các mục trên, xếp theo mức chắc chắn. Nguồn đã nêu ở mục tương ứng.

### Cited Findings

| # | Quy tắc | Bằng chứng | Mục |
|---|---|---|---|
| 1 | Vùng chạm từ 48dp, chữ 4,5:1, chữ lớn 3:1 — [Android](https://developer.android.com/guide/topics/ui/accessibility/apps) | B | 3 |
| 2 | Mọi thao tác kéo có cách chạm thay thế — [W3C](https://w3c.github.io/wcag/understanding/dragging-movements.html) | B | 3 |
| 3 | Nút gửi luôn bấm được; thiếu thì đưa tới chỗ thiếu — [GOV.UK](https://design-system.service.gov.uk/components/button/) | B, C | 2 |
| 4 | Ghi chữ cho cả bắt buộc và không bắt buộc — [Baymard](https://baymard.com/blog/required-optional-form-fields) | A (hãng) | 2 |
| 5 | Chỉ 3 quyết định bắt buộc ở lớp đầu — [Baymard](https://baymard.com/blog/checkout-flow-average-form-fields) | A (hãng) | 1 |
| 6 | Mục thu gọn phải hiện giá trị đã nhập — [Baymard](https://baymard.com/blog/accordion-checkout-usability) | C | 1 |
| 7 | Kiểm lỗi sau khi rời trường, xoá lỗi ngay khi đúng — [Baymard](https://baymard.com/blog/inline-form-validation) | A nhỏ, C | 2 |
| 8 | Không thanh phần trăm cho form ngắn — [Villar 2013](https://research.google/pubs/where-am-i-a-meta-analysis-of-experiments-on-the-effects-of-progress-indicators-for-web-surveys/) | A | 2 |
| 9 | Lịch tháng, khoá ngày vô lý, hiện số ngày — [NN/g](https://www.nngroup.com/articles/date-input/) | C | 3 |
| 10 | Ngân sách bằng ô gõ; không thanh trượt làm đường chính — [NN/g](https://www.nngroup.com/articles/gui-slider-controls/) | C, có nguồn trái chiều | 3 |
| 11 | Mức nhanh không tô sẵn, không gắn nhãn phổ biến — [IZA](https://www.iza.org/publications/dp/8680) | A (ngoại suy) | 3 |
| 12 | Stepper ngang, có ô gõ, bắt đầu ở "Chưa chọn" — [NN/g](https://www.nngroup.com/articles/input-steppers/) | C, trừ phần bắt đầu trống là ràng buộc dự án | 3 |
| 13 | Sáu thẻ ảnh đều nhau, hiện hết, tên dễ đọc — [NN/g](https://www.nngroup.com/articles/text-over-images/) | A, C | 3 |
| 14 | Một nút chính nổi nhất màn — [Google](https://design.google/library/expressive-material-design-google-research) | A (hãng) | 5 |
| 15 | Biểu tượng luôn kèm nhãn — [Google](https://design.google/library/expressive-material-design-google-research), [NN/g](https://www.nngroup.com/articles/prompt-controls-genai/) | A (hãng), C | 5, 7 |
| 16 | Không kính mờ sau chữ và ô nhập — [NN/g](https://www.nngroup.com/articles/liquid-glass/) | C | 6 |
| 17 | Control là chính, ô chữ tự do là phụ — [Amadeus](https://amadeus.com/en/engineering-blog/articles/ai-chatbot-travel-chat-generated-ui-decisional-ux) | A thứ cấp, C | 1, 7 |
| 18 | Tóm tắt điều AI sẽ dùng và điều còn trống, sát nút gửi — [NN/g](https://www.nngroup.com/articles/state-of-ux-2026/) (minh bạch nói chung) | Suy luận | 7 |
| 19 | Chờ trên 10 giây: bước thật, ước tính, huỷ được — [NN/g](https://www.nngroup.com/articles/progress-indicators/) | C, A 2011 | 7 |
| 20 | Không tiến độ giả, không trì hoãn giả — [arXiv 2611.33050](https://arxiv.org/abs/2611.33050) | A | 4, 7 |

### Inferences
- Thứ tự khối đề xuất: điểm đến (ảnh, dễ và vui), ngày, ngân sách, phần không bắt buộc. Lời khuyên "bắt đầu bằng câu dễ" đến từ [Zuko](https://zuko.io/blog/single-page-or-multi-step-form), mức D.
- Điều nên tự đo vì không nguồn nào trả lời được: thời gian hoàn thành, tỷ lệ bỏ ở ô ngân sách, tỷ lệ mở phần không bắt buộc, tỷ lệ huỷ khi chờ. Kiểm thử trực tiếp 5-8 người là đủ để tìm lỗi lớn (kinh nghiệm chung, không trích nguồn). GĐ1 không thu analytics nên dùng kiểm thử có người quan sát.

### Gaps
- Không có nguồn nào riêng cho người dùng Việt Nam; mọi số liệu trên đến từ Mỹ, châu Âu hoặc mẫu toàn cầu của hãng.
- Các nguồn ghi "đọc qua trích đoạn" chưa được kiểm lại bằng toàn văn.
