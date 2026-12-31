# HANDOFF backend · Chính sách quyền riêng tư chưa khớp với app

> Trạng thái: Sang duyệt 31/12/2026, đã gửi ở travel-backend #212. B-45. Phần dưới đường kẻ là nguyên văn issue lúc gửi.
> Tiêu đề: `(backend) Chính sách quyền riêng tư: sửa phần xoá tài khoản, vị trí và độ tuổi cho đúng với app` · nhãn `documentation`

---

Đọc `/legal/privacy.html` trên staging ngày 31/12/2026 (v2, hiệu lực 31/12/2026) và đối chiếu với mã Backend `origin/main` `0e4e8de`, contract đã ký và app. Có ba chỗ chính sách nói khác với việc đang xảy ra.

> Nguồn: FR-TK-08, AC-TK-08.1, BR-04, NFR-15 · F-01 · [chat-api.md](https://github.com/AI-First-Travel-Planner/travel-spec/blob/main/afp-ecosystem/api-contracts/chat-api.md) §3.5 · [expense-api.md](https://github.com/AI-First-Travel-Planner/travel-spec/blob/main/afp-ecosystem/api-contracts/expense-api.md) §3.2 · [collab-api.md](https://github.com/AI-First-Travel-Planner/travel-spec/blob/main/afp-ecosystem/api-contracts/collab-api.md) §1.3 · [community-api.md](https://github.com/AI-First-Travel-Planner/travel-spec/blob/main/afp-ecosystem/api-contracts/community-api.md) §2.12 · tệp `src/main/resources/static/legal/privacy.html`.

## Tóm tắt

| # | Chính sách v2 ghi | Thực tế |
|---|---|---|
| 1 | Mục 5: xoá tài khoản thì toàn bộ dữ liệu ở mục 1 bị xoá ngay | Tin nhắn chữ và khoản chi trong chuyến vẫn còn thì giữ lại, bỏ tên. Chuyến có Người sửa thì chuyển cho người đó |
| 2 | Mục 1: không thu thập vị trí GPS của thiết bị | Check-in gửi vị trí chính xác lên máy chủ khi người dùng cho phép |
| 3 | Mục 6: không dành cho người dưới 16 tuổi | App bắt xác nhận đủ 18 tuổi khi đăng ký; `TravelProfileValidator` đặt `MIN_AGE = 18` |

Cần sửa trước khi nộp Google Play. Mục 2 nên sửa sớm vì bản thử đã có check-in.

## 1. Xoá tài khoản (mục 5, và bảng ở mục 1)

Dữ liệu còn lại sau khi xoá, theo khoá ngoại `ON DELETE SET NULL` và contract:

| Dữ liệu | Còn tới khi | Người khác thấy |
|---|---|---|
| Tin nhắn chữ, cả nhắn riêng và nhóm của chuyến (ảnh trong tin thì xoá) | Nhắn riêng: người kia cũng xoá tài khoản. Nhóm: chuyến bị xoá | "Người dùng đã xoá" |
| Khoản chi đã ghi ở chuyến vẫn còn | Khoản chi hoặc chuyến bị xoá | "Người dùng đã xoá" |
| Chuyến mình là Trưởng nhóm và có Người sửa | Người nhận xoá chuyến | Chuyến của Người sửa vào sớm nhất |

Đề xuất thay câu đầu của ý "Xoá tài khoản" ở mục 5:

> Khi xoá, tài khoản đăng nhập và dữ liệu của bạn, gồm cả nội dung cộng đồng và mã thiết bị nhận thông báo, bị xoá ngay khỏi hệ thống đang chạy, trừ các phần sau. Riêng tệp ảnh được xoá khỏi kho ảnh Cloudinary trong vòng 7 ngày.
> - Tin nhắn chữ bạn đã gửi vẫn còn với người nhận, không còn tên bạn.
> - Trong chuyến đi có người khác mà chuyến vẫn còn, khoản chi bạn đã ghi được giữ cho cả nhóm, không còn tên bạn.
> - Chuyến bạn làm Trưởng nhóm được chuyển cho Người sửa vào chuyến sớm nhất. Không có Người sửa thì chuyến bị xoá, người đi cùng cũng mất chuyến.

Bảng ở mục 1 cũng chưa có tin nhắn giữa người dùng và khoản chi, cần thêm hai dòng này để mục 5 nhắc tới được.

Khi có ghi chú và việc cần làm của chuyến (#209) thì thêm vào ý thứ hai, cùng lúc với bản lên staging.

## 2. Vị trí (mục 1, mục 2)

App gửi `location` ở `POST /community/checkin/place-suggestions` và `POST /community/posts`, chỉ khi người dùng cho phép và app đang mở. Máy chủ dùng để gợi ý nơi gần và tính dấu "Đã xác thực", không lưu và không ghi log.

Đề xuất bỏ "vị trí GPS của thiết bị" khỏi câu "không thu thập", và thêm một dòng vào bảng mục 1:

| Loại | Ví dụ | Mục đích |
|---|---|---|
| Vị trí của thiết bị | toạ độ lúc bạn check-in, chỉ khi bạn cho phép và đang mở ứng dụng | Gợi ý nơi gần bạn, xác thực bạn đang ở nơi check-in. Chỉ dùng tại thời điểm đó, không lưu lại |

Câu về vị trí gắn trong ảnh giữ nguyên.

**Chưa thêm vội:** khi app có bản đồ nhỏ ở check-in (TASK-225) hoặc nút "Về vị trí của tôi" ở bản đồ khám phá (TASK-165), Vietmap sẽ biết khu vực người dùng đang đứng. Lúc đó cần bổ sung dòng Vietmap ở mục 2; app sẽ báo ở issue này trước khi phát hành.

## 3. Độ tuổi (mục 6)

Đề xuất: "Ứng dụng không dành cho người dưới 18 tuổi."

## Cần trả lời
1. Bản sao lưu và nhật ký hệ thống có được xoá trong tối đa 30 ngày không? Màn Xoá tài khoản (RD-74) đang ghi như vậy (NFR-15), chính sách chưa nhắc. Đúng thì ghi thêm vào mục 5; không đúng thì báo để app sửa màn.
2. Tài khoản đã có sẵn có phải đồng ý lại với bản mới không? Mục 7 ghi "yêu cầu đồng ý lại nếu cần", nhưng Backend chỉ kiểm phiên bản khi tạo tài khoản.

## Backend xong khi
- [ ] `/legal/privacy.html` trên staging lên phiên bản mới, có ngày hiệu lực mới.
- [ ] Mục 5 nêu đủ ba phần được giữ hoặc chuyển ở trên; bảng mục 1 có tin nhắn và khoản chi.
- [ ] Mục 1 có vị trí của thiết bị, không còn câu "không thu thập vị trí GPS của thiết bị".
- [ ] Mục 6 ghi 18 tuổi.
- [ ] Đã trả lời hai câu ở trên.

Lên staging thì báo sha ở issue này. App dùng bản đó để khai Data safety trên Play Console.
