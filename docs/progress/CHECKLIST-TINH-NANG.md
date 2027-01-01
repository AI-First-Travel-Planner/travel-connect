# Checklist tính năng — afp-app

> Lập ngày 27/12/2026 trên nhánh `app/feat/task-109`, đối chiếu `origin/main` (`d82a863`).
> Nguồn danh sách: `docs/rd-spec/FEATURE-LIST.md` (FL v1.8, mã F-01 đến F-92). Nguồn trạng thái: commit `feat(TASK-…)` trên `main`, `docs/progress/BLOCKERS.md`, các phiếu ở `specs/afp-app/docs/specs/tasks/`, code trong `lib/`.
> Cách đọc: `[x]` = phần cốt lõi đã vào `main` (còn thiếu gì thì ghi cuối dòng). `[ ]` = chưa xong hoặc mới xong một phần (ghi rõ phần đã có).
> Phiếu đóng, viết mới hay đổi tình trạng thì sửa dòng tương ứng trong cùng PR, theo rule 13. Cập nhật gần nhất: 30/12/2026, `main` `1f544241`.

## Tóm tắt

Đếm trên 78 mã thuộc app (92 mã trừ 4 mã Won't, 6 mã Admin và 4 mã Backend hoặc hạ tầng, xem hai mục cuối): xem dòng "Tổng" ở cuối file.

---

## 1. Tài khoản và hồ sơ (FL-01 đến FL-15)

- [x] **F-01** Đăng ký, đăng nhập email, từ 18 tuổi, đồng ý điều khoản · Must · TASK-011, 103
- [x] **F-02** Đăng nhập Google · Must · ADR-E06 · `firebase_identity_client.dart`
- [x] **F-03** Xác minh email, banner nhắc ở danh sách chuyến và Cài đặt · Should · TASK-012, 018
- [x] **F-04** Quên mật khẩu, đặt mật khẩu mới · Must · TASK-012
- [x] **F-05** Khoá 15 phút sau 5 lần sai, phiên hết hạn thì về đăng nhập · Must · TASK-011
- [x] **F-06** Hướng dẫn lần đầu 3 trang, xem lại từ Cài đặt · Should · RD-70
- [x] **F-07** Hồ sơ du lịch, chuyến mới lấy mặc định từ hồ sơ · Must · TASK-014
- [x] **F-08** Xoá tài khoản 2 bước, đăng xuất sau khi xoá · Must · RD-74 (`account_delete_screen.dart`) · số chuyến sẽ xoá đọc từ máy chủ (TASK-176), SP-40 đạt trên máy thật 30/12 · chỉ đếm chuyến mình làm trưởng nhóm theo `myRole` (TASK-230), chưa thử lại trên máy thật · "Chuyển cho người đi cùng" chờ Backend (B-41)
- [x] **F-09** Đăng xuất · Must · TASK-015 · còn thử tay với tài khoản thật (BLOCKERS B-07)
- [ ] **F-10** Quyền riêng tư · Must · Đã có: mở chính sách và điều khoản thật (TASK-103), danh sách người đã chặn (TASK-101), quyền vị trí lúc dùng app (TASK-160). Chưa có: công tắc gửi báo cáo lỗi (`firebase_crashlytics` chưa ghim trong `pubspec.yaml`)
- [ ] **F-11** Tiền tệ hiển thị, giao diện tối · Could · Giao diện tối đã có (`ThemeMode`); tiền tệ hiện mờ ở Cài đặt (31/12), nguồn tỷ giá chờ OQ-09
- [x] **F-12** Chọn loại thông báo · Should · TASK-102 · staging chưa có đủ công tắc (B-19) · quyền máy ở RD-39 (AC-TK-12.2, 12.3): TASK-155 xong mã, chưa thử tay trên máy Android 13+ (TC-T155-14)
- [ ] **F-13** Dùng khi mất mạng: tải trước, hàng đợi, chọn bản khi xung đột · Should · Chờ ADR-AP (kho lưu cục bộ)
- [ ] **F-15** Góp ý và báo lỗi · Should · Chờ staging (B-19)
- [x] **F-91** Đăng ký, đăng nhập, đặt lại mật khẩu bằng số điện thoại · Should · đăng ký, đăng nhập (TASK-173), đặt lại mật khẩu, số ở Cài đặt (TASK-174) đã vào `main` · chưa thử SMS thật trên máy (B-38)
- [x] **F-92** Email liên hệ cho tài khoản số điện thoại · Should · thêm, đổi, gỡ, gửi lại thư xác minh ở Cài đặt, giữ phiên sau khi đổi (TASK-175) · chưa thử máy thật (SP-45)

## 2. Lên lịch bằng AI (FL-16 đến FL-23)

- [ ] **F-16** Kể một câu rồi lên lịch · Must · câu kể ở RD-01 gửi vào trò chuyện La Cà RD-28 (Sang chốt 31/12), chưa tạo chuyến; `POST /trip/trips/from-narrative` staging chưa có (B-14)
- [x] **F-17** Tự điền thông tin chuyến, 1 đến 5 điểm đến, giờ đi và về, hỏi số người · Must · TASK-020, 025, 099, 100 · ảnh điểm đến từ máy chủ, có ghi công: TASK-180
- [x] **F-18** So thứ tự điểm đến với thứ tự AI đề xuất · Should · TASK-083 · số phút từng chặng đã nối 31/12
- [x] **F-19** Chờ AI lên lịch, quá 60 giây thì dừng cho thử lại · Must · TASK-021, 082, 084, 098 · ảnh nơi đến từ máy chủ, có ghi công: TASK-182 · không làm nút Huỷ (Sang chốt 24/12)
- [x] **F-20** So sánh 3 phương án, chọn thì bỏ phương án còn lại · Must · TASK-022, 085, 097 · ảnh điểm đến từ máy chủ, có ghi công: TASK-181 · tên theo nhịp đi: TASK-156 đã vào `main` (#191), ca staging đạt (B-30 đã đóng) · nhãn vượt ngân sách chưa có phiếu
- [x] **F-21** Báo phương án không phù hợp kèm lý do · Should · TASK-022
- [ ] **F-22** Lên lịch lại với điều muốn đổi, giữ hoạt động cố định · Must · Mới gửi được lượt mới (TASK-085); chưa có ô "điều muốn đổi" và chưa giữ hoạt động cố định (contract chưa có field)
- [x] **F-23** Sửa chuyến đã có lịch · Must · TASK-026

## 3. Lịch trình (FL-24 đến FL-39)

- [x] **F-24** Xem lịch từng ngày · Must · TASK-051, 052 · ảnh bìa từ máy chủ, có ghi công: TASK-181
- [x] **F-25** Sửa hoạt động: thêm, xoá, đổi giờ, chuyển ngày, cố định, hoàn tác · Must · TASK-028, 032, 120, 142 · còn: đổi thứ tự chờ CQ-IT-03, menu giữ lâu RD-63i chưa có phiếu
- [ ] **F-26** Quản lý ngày: thêm, chuyển, xoá ngày · Should · Chưa có phiếu
- [ ] **F-27** Gợi ý chưa xếp giờ, kéo vào ngày · Must · Xem nơi chưa xếp giờ và đưa vào ngày xong (TASK-088, #168); xoá gợi ý xong mã (TASK-241), chờ thử staging; cất nơi chưa có giờ vào gợi ý (AC-LT-27.1) chưa có phiếu
- [x] **F-28** Dự phòng, ghi chú, ngân sách từng hoạt động · Could · TASK-029, nối staging 31/12; ca staging chưa chạy, cần token mới
- [x] **F-29** Đổi quán ăn hoặc chỗ ở trong 3 lựa chọn · Should · Đổi, xoá quán của bữa ở RD-63 kèm Hoàn tác (xoá: 31/12, chờ thử staging); đổi quán tự thêm vào giờ cụ thể ở RD-63 (31/12, chờ thử staging); xem (TASK-096) và đổi (TASK-166) chỗ ở từ RD-63, RD-18 kèm Hoàn tác, chờ thử staging (TC-T166-13) · khoảng cách tới chỗ ở còn "chưa xác định" (CQ-IT-05)
- [ ] **F-30** Thêm vào lịch · Must · Đã có: tìm nơi, quán, chỗ ở (TASK-032), nhập thủ công (TASK-033; staging vừa có route, chờ thử, B-20). Xem tour ở chip Tour và khi tìm (TASK-034). Chưa có: ghim vị trí (TASK-107), thêm tour vào lịch (chờ backend)
- [ ] **F-31** Chặng di chuyển, đổi phương tiện, báo trễ · Must · Xem chặng, báo trễ xong ở RD-63 (TASK-030); đổi phương tiện chờ backend (B-31)
- [ ] **F-32** Thêm chặng tự nhập (bay, xe khách, tàu) · Should · Chờ backend (B-31); có route thì viết phiếu từ Phụ lục A của TASK-030
- [x] **F-33** Chi phí ước tính · Must · TASK-095, 097 · chi tiết từng khoản chờ backend (B-18)
- [x] **F-34** Tối ưu lịch trình · Should · TASK-123 (Sắp lại điểm dừng, Hoàn tác) · Gần hơn, Rẻ hơn chờ backend (B-25)
- [x] **F-35** Bản đồ chuyến đi · Must · TASK-031, 086 đã vào `main` (#114); thẻ nổi gọn, dải ảnh, chuyển động, địa chỉ thật ở tấm dưới và che URL ảnh ký đã vào `main` (TASK-143, 145, 146, 147; #184); danh sách chặng, nơi không định vị được xong (TASK-087); kiểm trên máy thật, Data safety chờ B-26; mở từ chuyến được chia sẻ xong mã, chưa có tuyến, chờ SP-66 (TASK-221)
- [ ] **F-36** Tour: danh sách, chi tiết, thêm vào lịch · Could · danh sách, chi tiết nối staging xong mã (TASK-034), đang là tour mẫu, hiện cả ở prod (B-48), test phần thay đổi đạt 01/01, chưa thử staging; thêm vào lịch chờ backend
- [ ] **F-37** Trợ lý La Cà · Should · hỏi đáp (TASK-121), đề xuất sửa lịch Đồng ý, Giữ nguyên (TASK-122), Hoàn tác (TASK-124), lên lịch qua chat rồi mở màn tạo chuyến điền sẵn (TASK-210), thanh Tạo chuyến (TASK-211), mở lại tin cũ theo chuyến (TASK-208), các dòng La Cà theo chuyến ở Trò chuyện (TASK-209, dev và staging) xong; gửi ảnh, xoá riêng một cuộc chờ backend (B-24); chính sách quyền riêng tư phải ghi tin theo chuyến trước khi phát hành (B-45)
- [ ] **F-38** Ghi nhớ sở thích của La Cà · Could · Chưa có phiếu

## 4. Chuyến đi và đi cùng nhau (FL-40 đến FL-57)

- [x] **F-40** Danh sách chuyến theo Đang đi, Sắp đi, Đã đi · Must · TASK-004, 019
- [x] **F-41** Quản lý và xoá chuyến có nói rõ hậu quả · Must · Xoá chuyến (TASK-004, 019), màn Quản lý chuyến đi RD-11d (TASK-163), chưa thử trên máy thật
- [ ] **F-42** Đổi ảnh bìa chuyến · Could · Chưa có phiếu
- [ ] **F-43** Ghi chú và việc cần làm của chuyến · Could · Chưa có phiếu, chờ backend (B-35)
- [ ] **F-44** Kỷ niệm: ảnh, tiêu đề, lời kể · Could · Xem ảnh từ bài check-in gắn chuyến ở RD-63 xong mã (TASK-238), chờ thử staging; tải ảnh thẳng, tiêu đề, lời kể chờ backend (B-35)
- [ ] **F-45** Đi cùng nhau: thành viên, mời, xin vào bằng mã, rời chuyến · Should · nối staging (`collab-api` v0.1) ở TASK-230 (vai trò, rời chuyến), 231 (thành viên, chuyển quyền), 232 (mời, mã, duyệt), 233 (nhập mã, lời mời của tôi), thay TASK-037; sửa sót ở BUG-063; chưa thử với staging và trên máy thật; mời từ RD-08, mở app bằng link mời chưa có phiếu
- [ ] **F-46** Bình chọn · Could · TASK-038 (chưa code), chờ backend (B-27)
- [ ] **F-47** Nhật ký thay đổi, hai người cùng sửa · Should · TASK-039 (chưa code); nhật ký thay đổi chờ backend
- [ ] **F-48** Chia sẻ chuyến 3 mức, đăng lên Khám phá · Should · TASK-049: RD-14 Riêng tư, Chỉ link (chép, gửi, đổi link), Người xem thấy gì qua staging; cờ `SHARE_LEVELS_ENABLED` tắt ở prod. TASK-050: Công khai, đăng lên Khám phá, sửa, gỡ bài. Mở được từ RD-11, menu RD-63 và thẻ chuyến ở RD-36 (TASK-172). TASK-179: Xem bài đăng, menu trên bài của mình ở Khám phá, SP-43 đạt trên máy thật 30/12, ca TC-T179-15 cần token chưa chạy. Mở chuyến từ link: TASK-195 xong, TC-T195-18, 24 đạt trên máy thật 31/12, trang chờ đã có, SP-53 chưa chạy (B-42); dán link ở Chuyến đi của tôi xong mã (TASK-235), chờ SP-77
- [x] **F-49** Xuất lịch trình PDF, gửi qua ứng dụng khác · Could · TASK-041
- [ ] **F-50** Lịch trình xin visa tiếng Anh · Could · TASK-042 (chưa code)
- [x] **F-51** Nhìn lại chuyến: phim trên bản đồ, xuất video · Could · TASK-043, 044 xong mã; chưa thử bằng chuyến thật và trên máy thật (SP-51, SP-52); phim theo video mẫu: TASK-222, 223, 224 xong mã, chờ SP-67, 68, 69; phim chuyến được chia sẻ xong mã, chờ SP-66 (TASK-221)
- [ ] **F-52** Hôm nay trên đường: nơi kế tiếp, thời tiết, cảnh báo trễ · Should · TASK-035, 036 (chưa code; package vị trí đã ghim, chờ backend)
- [ ] **F-53** Nhắc 30 phút trước hoạt động · Should · Nền thông báo đẩy đã có (ADR-AP-02, TASK-153, 154); chờ backend gửi nhắc (F-90), chưa có phiếu
- [x] **F-54** Chi tiêu: ghi, sửa, xoá, ngân sách, cảnh báo 80% và 100% · Should · TASK-226: xem tab, ghi khoản chi, ghi từ RD-57 nối staging, SP-71 chưa chạy; TASK-227: sửa, xoá, gắn nơi xong mã, SP-72 chưa chạy; TASK-228: đặt ngân sách, ẩn nút theo vai trò xong mã; TASK-229: ghi nhanh từ menu nút giữa, nút cộng của lịch xong mã; thay TASK-045, 046; ghi từ check-in chờ phiếu (B-10)
- [ ] **F-55** Chia tiền nhóm · Could · TASK-047 (chưa code), chờ backend
- [ ] **F-56** Ví: chi tiêu mọi chuyến · Could · TASK-048 (chưa code), chờ backend (B-08)
- [ ] **F-57** Quét hoá đơn · Could · TASK-040 (chưa code; package chọn ảnh đã ghim, chờ backend)

## 5. Khám phá, cộng đồng, hồ sơ công khai (FL-58 đến FL-79)

- [x] **F-58** Chi tiết địa điểm, nơi gần đó · Must · TASK-114, 119, 138 (ảnh, ghi công ảnh, liên kết ngoài) · bản đồ nhỏ đang ẩn (B-23), staging thiếu ảnh 1/85 nơi, chưa xem trên máy thật (B-36)
- [ ] **F-59** Lưu địa điểm, lưu bài, lưu lịch trình, danh sách Đã lưu · Should · Lưu chuyến đã nối staging (TASK-109); lưu địa điểm, danh sách Đã lưu (thẻ Địa điểm, Lịch trình) đã nối staging (TASK-148); lưu bài check-in từ RD-60, RD-09 đã nối (TASK-188), thẻ Bài viết ở Đã lưu chưa có phiếu; lưu sự kiện chưa có trong contract, thẻ giữ trống
- [ ] **F-60** Chấm sao, viết đánh giá địa điểm · Could · Điểm của người dùng app, chấm sao, viết, sửa, xoá đánh giá đã nối staging (TASK-184), SP-47 chưa kiểm trên máy thật; "Có trong {n} lịch trình" đã nối staging (TASK-185), SP-48 chưa kiểm trên máy thật; đánh giá của mọi người, báo cáo người viết đã nối staging (TASK-186; B-21 chặn lên Google Play), SP-49 chưa kiểm trên máy thật
- [ ] **F-61** Bảng tin Khám phá 3 tab · Should · Giao diện TASK-090; Dành cho bạn, Bạn bè đã nối staging (TASK-109); tab nơi đang ở: nền vị trí (TASK-160), bài ở thành phố của chuyến đang đi và nút Bật vị trí (TASK-161) xong; bảng tin theo toạ độ TASK-162 chờ CR-018
- [ ] **F-62** Check-in · Should · chain CH-188: TASK-188 (đọc bài ở RD-60, RD-09, lưu bài), TASK-189 (thẻ Check-in ở RD-08, RD-36) xong, chờ SP-55; TASK-190 (chụp, chọn, tải ảnh), TASK-191 (chọn nơi, vị trí chính xác), TASK-192 (viết, đăng, lối vào ở menu nút giữa và RD-36) xong, chờ SP-56; TASK-193 (sửa, xoá, đổi người xem) xong, chờ SP-57; TASK-194 (bộ lọc, khung ảnh) xong, chờ SP-58; bản đồ nhỏ có chấm vị trí ở bước chọn nơi (TASK-225) xong mã, chưa chạy test, chờ SP-70 và hạn mức Vietmap (B-47); ảnh của nơi ở bước chọn nơi và viết bài (TASK-192) xong mã, chưa chạy test, chờ thử trên staging; gắn chuyến lúc đăng, gắn và gỡ ở menu bài, tiền vào Chi tiêu (TASK-237) xong mã, chưa chạy test, chờ thử trên staging; nơi ghim, tự gõ tên, Hoàn tác xoá bài chờ backend (B-43)
- [ ] **F-63** Bình luận, trả lời, thích, xoá · Should · Giao diện TASK-091; bình luận đã nối staging (TASK-110; B-21 chặn lên Google Play); bài check-in thật ở RD-09 (TASK-188); gửi bài cho nhiều người xong mã ở dev, staging (TASK-240), chưa thử trên máy thật; gửi cho nhóm, chép link chưa làm; thêm nơi vào chuyến chờ backend
- [ ] **F-64** Xem chuyến được chia sẻ, chép chuyến · Should · Giao diện TASK-093; xem chuyến, chép chuyến rồi mở lịch đã nối staging (TASK-113); ẩn và báo cáo đã nối (TASK-112); mở từ link chia sẻ xong (TASK-195), TC-T195-18, 24 đạt trên máy thật 31/12, SP-53 chưa chạy (trang chờ đã có, B-42); dán link để mở xong mã (TASK-235), chờ SP-77; nút Video, Bản đồ mở màn thật (TASK-221), chờ SP-66; bài của mình mở đúng lịch trình, chia sẻ, ba chấm xong mã (TASK-236), chờ SP-78; Nhờ AI chỉnh báo bản sau
- [ ] **F-65** Tìm tổng hợp · Should · TASK-125 đã code: UI trên dữ liệu mẫu ở dev và staging, prod mở màn chờ; staging chưa có route tìm
- [ ] **F-66** Bản đồ khám phá 7 lớp · Could · ba lớp Đề xuất, Tham quan, Ăn uống (TASK-133), đổi thành phố, lưu nơi, thẻ Đang đi, ảnh bìa (TASK-134), bốn lớp Bạn bè, Lịch trình, Sự kiện, Tour & vé (TASK-164; Sự kiện là dữ liệu mẫu, Tour & vé đọc `tour-api` ở TASK-034; hai lớp này chỉ có ở dev, staging) đã code; còn TASK-165
- [ ] **F-67** Sự kiện · Could · RD-25 chưa có phiếu, đã có kế hoạch UI trên dữ liệu mẫu (journal 27/12)
- [x] **F-68** Trang cá nhân · Should · TASK-016, 027, 167 (công tắc Hồ sơ công khai, SP-33 đạt trên máy thật 30/12) · ảnh đại diện: TASK-169 đổi, bỏ, TASK-170 Trang chủ và cộng đồng, TASK-171 Thông báo (SP-34, SP-35, SP-36 đạt trên máy thật 30/12) · chuyến đi, bản đồ đã tới, mức ai xem được: TASK-172 đã vào `main` (#249), đọc `GET trip/trips` và `GET community/me/shares`, SP-37 đạt trên máy thật 30/12, ca tự động TC-T172-14 phần cần token chưa chạy; thẻ Check-in: nút tạo TASK-192, bài thật TASK-189 xong, chờ SP-55 · xin quyền máy ảnh TASK-177, SP-41 đạt trên máy thật 30/12; xin quyền xem ảnh, lưới ảnh trong app TASK-178, SP-42 đạt trên máy thật 30/12, còn khai quyền ảnh trước khi lên Play (B-40)
- [ ] **F-69** Theo dõi, bỏ theo dõi · Should · Giao diện TASK-092; theo dõi ở RD-08 đã nối staging (TASK-111); danh sách người theo dõi, đang theo dõi ở RD-36 đã nối (TASK-183), SP-46 đạt trên máy thật 30/12, ca tự động TC-T183-20 cần token chưa chạy; tìm bạn bè ở RD-03 theo một phần tên hiển thị, tên người dùng đã nối (TASK-187, 01/01), chưa thử lại SP-50 trên máy thật, ca tự động TC-T187-22 cần token chưa chạy
- [ ] **F-70** Trang người khác · Should · Giao diện TASK-092; hồ sơ, chuyến đã nối staging (TASK-111), thẻ Check-in đã nối (TASK-189), chờ SP-55; bản đồ thành phố đã tới xong (TASK-168), chưa thử trên máy thật; chuyến đi cùng, mời chờ backend
- [x] **F-71** Ẩn, chặn, báo cáo · Should · Đã đọc danh sách người đã chặn (TASK-101); ẩn bài, ẩn người, chặn, báo cáo đã nối staging (TASK-112), chưa thử trên máy thật
- [ ] **F-72** Trò chuyện nhóm của chuyến · Could · RD-03: thẻ Nhóm còn trống (TASK-135, 196); mở nhóm từ Quản lý chuyến đi xong mã ở dev, staging (TASK-234); trả lời, thả tim, thu hồi, sao chép tin dùng chung với F-73 (TASK-197); cuộc nhóm trong danh sách ở 137 chưa viết phiếu; staging chưa có bình chọn (B-27); tin tức thì xong mã ở dev, staging (TASK-199), SP-60 chưa chạy
- [ ] **F-73** Nhắn riêng giữa hai người · Could · RD-03: danh sách, tìm, nhắn tin mới nối staging ở dev, staging (TASK-196), SP-59 và TC-T196-23 chưa chạy; cuộc trò chuyện riêng mở từ RD-08 (đọc, gửi chữ) nối staging ở dev, staging (TASK-136), SP-54 và TC-T136-33 chưa chạy; trả lời, thả tim, thu hồi, sao chép tin xong mã ở dev, staging (TASK-197), SP-76 và TC-T197-28 chưa chạy, hoàn tác thu hồi và báo cáo tin chờ Backend (B-27); tắt, bật lại thông báo một cuộc xong mã ở dev, staging (TASK-239), chưa thử trên máy thật; gửi một nơi, một bài cho nhiều người từ RD-06, RD-09, RD-10, RD-60 xong mã ở dev, staging (TASK-240), chưa thử trên máy thật; nhảy tới đúng tin tìm được, gửi kèm trong cuộc chưa viết phiếu; tin tức thì xong mã ở dev, staging (TASK-199), SP-60 chưa chạy
- [ ] **F-74** Đóng góp địa điểm · Could · RD-42 chưa có phiếu, đã có kế hoạch UI trên dữ liệu mẫu (journal 27/12); staging chưa có (B-19)
- [ ] **F-75** Đề xuất sửa thông tin nơi, báo đóng cửa · Could · Chưa có phiếu
- [ ] **F-76** Hộp thông báo trong app · Should · Hộp RD-05 nối staging (TASK-149), số chưa đọc ở chuông Trang chủ (TASK-150) xong, SP-34 đạt trên máy thật 30/12; thẻ Lời mời, Yêu cầu xong mã (TASK-233), chưa thử trên máy thật
- [x] **F-77** Thông báo đẩy (FCM) · Should · TASK-153 (đăng ký thiết bị), TASK-154 (chạm mở RD-05), TASK-152 (hiện thông báo lúc app đang mở), SP-27 đạt trên máy thật 30/12; chưa thử các bước ngoài SP-27 ở TC-T152-9, TC-T153-12, TC-T154-8 (gửi lặp, hai thông báo cùng lúc, gỡ app, trạng thái đã đọc ở máy chủ); quyền ở RD-39 (AC-TK-12.2, 12.3) xong mã ở TASK-155, chưa thử tay TC-T155-14
- [ ] **F-78** Tự dịch bài · Could · Chưa có phiếu

## 6. Việc kỹ thuật và phát hành Google Play

- [x] Khung app Flutter, Riverpod, client `dio`, `StateView` 4 trạng thái, l10n tiếng Việt · TASK-002, 003
- [x] Bản thử nội bộ lên Firebase App Distribution (staging) · journal `2026-12-22-cd-app-distribution.md`
- [ ] Crashlytics kèm mapping R8 và symbol Dart · ADR-E09 · chưa ghim package
- [x] Nền cộng đồng: model, dữ liệu mẫu, trạng thái dùng chung · TASK-089, 094, 108 · bài mẫu còn chạy tới khi nối xong (B-17)
- [x] Bản đồ hiển thị (Vietmap) · TASK-031 đã vào `main` (#114) · kiểm trên máy thật chờ B-26
- [ ] Chặn build staging, prod khi thiếu cấu hình Firebase · TASK-118 chưa code
- [ ] Soi merged manifest, khai Data safety · ADR-E10 · kết quả spike ADR-E01 còn thiếu (B-05)
- [ ] Ký bằng Play App Signing, build AAB prod · ADR-E10
- [ ] Tài khoản Play Console và tối thiểu 12 người thử để mở closed testing · BLOCKERS B-02
- [ ] Dọn file dữ liệu giả còn trong `lib/` · BLOCKERS B-16
- [ ] Coverage ≥70% toàn hệ, ≥85% luồng tạo chuyến và xoá tài khoản · đo ở CI

## 7. Đã bỏ (Won't), không làm

- ~~F-14~~ Nhập mã giới thiệu · ~~F-39~~ Hạn mức AI theo ngày · ~~F-79~~ Trang cá nhân hiện trên Google · ~~F-84~~ Đặt hạn mức AI theo loại

## 8. Ngoài app Android này (Admin web, Backend, hạ tầng)

- F-80 Xử lý báo cáo · F-81 Khoá, mở khoá tài khoản · F-82 Duyệt đóng góp địa điểm · F-83 Nhập danh mục tour, sự kiện · F-85 Xem góp ý · F-86 Nhật ký quản trị
- F-87 Xử lý ảnh tải lên (lõi phía app: TASK-151, ảnh đại diện đang dùng từ TASK-169) · F-88 Danh mục điểm đến nạp dần · F-89 Đồng bộ WebSocket (phía app: TASK-199 xong mã ở dev, staging, SP-60 chưa chạy) · F-90 Bộ lập lịch nhắc và thông báo đẩy

## 9. Màn hình theo danh mục 41 màn (`spikes/design/DANH-MUC.md`)

> Cột Code: `[x]` đã có giao diện trong `lib/`, `[ ]` chưa có (hoặc chỉ có màn chờ, thông báo "sẽ làm sau").
> Cột API: **Đủ** = đọc và ghi qua `travel-backend` staging cho phần màn cần (có `remote_*` trong `lib/core/di/data_overrides.dart`) · **Một phần** = đã nối một số thao tác, còn lại chờ backend hoặc chưa làm · **Mẫu** = có giao diện nhưng chạy trên dữ liệu mẫu hoặc chưa có API · **Không cần** = chạy trên máy · — = chưa code.
> Đối chiếu code ngày 30/12/2026 trên `origin/main` (`1f544241`); thay cho bản 22/12 ở `docs/progress/MAN-CHUA-CODE.md`.

### Lên lịch bằng AI

| Màn | Tên | Code | API | Ghi chú |
|---|---|---|---|---|
| RD-01 | Trang chủ | [x] | Một phần | Danh sách chuyến, ghim chuyến gần ngày đi (31/12, chưa có việc kế tiếp trong ngày), số chưa đọc ở chuông (TASK-150) nối; "kể một câu" gửi vào La Cà RD-28, tạo chuyến chờ `from-narrative` (B-14); mục "Lịch trình mọi người đã đi" nối `community/feed` (31/12), chưa có tên lịch, ảnh bìa |
| RD-31 | Thông tin chuyến | [x] | Đủ | Tạo, sửa, điểm đến, thứ tự điểm đến (TASK-020, 025, 026, 083), ảnh điểm đến từ máy chủ (TASK-180), điền sẵn từ La Cà (TASK-210, 211) |
| RD-61 | AI đang lên lịch trình | [x] | Đủ | `plan-jobs` (TASK-021); ảnh nơi đến từ máy chủ (TASK-182); không có nút Huỷ (Sang chốt 24/12) |
| RD-62 | So sánh 3 phương án | [x] | Đủ | Xem, báo, chọn (TASK-022); "Lên lịch lại" mới gửi lượt mới; tên theo nhịp đi TASK-156 (#191); ảnh điểm đến từ máy chủ (TASK-181) |
| RD-63 | Lịch từng ngày, tuỳ chỉnh | [x] | Một phần | Đọc và ghi `PUT activities` nối; ảnh bìa từ máy chủ (TASK-181); sửa trong RD-57 (TASK-120); dải gợi ý quanh nơi cuối ngày và chuyến công khai (`nearby`, `destinations/{id}/places`, `feed?destinationId`); thay nơi, đổi hoặc xoá quán từng bữa, đổi quán có giờ, đổi chỗ ở qua `PUT activities`; đưa nơi chưa xếp giờ vào ngày (TASK-088), xoá gợi ý xong mã (TASK-241); quản lý ngày chưa có phiếu; tab Chi tiêu nối staging (TASK-226); xem Kỷ niệm từ bài check-in xong mã (TASK-238), chờ thử staging; tab Ghi chú chờ B-35 |
| RD-64 | Chi phí ước tính | [x] | Đủ | TASK-095; chi tiết từng khoản chờ B-18 |
| RD-65 | Tối ưu lịch trình | [x] | Một phần | Sắp lại điểm dừng: xem trước `optimizations`, áp dụng `PUT activities`, Hoàn tác (TASK-123); Gần hơn, Rẻ hơn chờ B-25 |
| RD-28 | Trợ lý AI | [x] | Một phần | Hỏi đáp nối staging (TASK-121); đề xuất sửa lịch, Đồng ý, Giữ nguyên (TASK-122); Hoàn tác (TASK-124); lên lịch qua chat (TASK-210); thanh Tạo chuyến (TASK-211); mở lại tin cũ theo chuyến (TASK-208); ảnh trên thẻ nơi đi (BUG-062); gửi ảnh chờ B-24 |

### Chuyến đi

| Màn | Tên | Code | API | Ghi chú |
|---|---|---|---|---|
| RD-11 | Chuyến đi của tôi | [x] | Một phần | Danh sách, xoá (TASK-004, 019), màn Quản lý chuyến đi RD-11d (TASK-163); đổi ảnh bìa, F-43 chưa có; F-44 mới xem được ảnh (TASK-238); vai trò trong chuyến, nhập mã tham gia, rời chuyến xong mã (TASK-230, 233); dán link chia sẻ để mở chuyến, lối vào ở màn rỗng xong mã (TASK-235) |
| RD-57 | Chi tiết hoạt động | [x] | Một phần | Đọc, đổi giờ, ngày, xoá, cố định trên lịch thật (TASK-051, 120); ảnh bìa ở thẻ địa điểm (TASK-142), staging thiếu ảnh 1/85 nơi, chưa xem trên máy thật (B-36); mục Chi tiêu nối staging (TASK-226); dự phòng, ghi chú, ngân sách đã nối (TASK-029), ca staging chưa chạy |
| RD-58 | Di chuyển giữa hai nơi | [x] | Một phần | Tấm xem chặng đọc `Day.legs[]` thật, báo trễ (TASK-030); đổi phương tiện, chặng tự nhập chờ backend (B-31) |
| RD-18 | Thêm vào lịch | [x] | Một phần | Tìm nơi nối (TASK-032); đổi chỗ ở nối (TASK-166); nhập thủ công chờ thử route (B-20); xem tour ở chip Tour và khi tìm (TASK-034); ghim vị trí, thêm tour vào lịch chưa làm |
| RD-19 | Tour | [x] | Một phần | Danh sách, tìm theo tên, chi tiết nối staging, đang là tour mẫu (TASK-034); lối vào ở RD-63, 18, 02; chưa thử staging và máy thật; thêm vào lịch, điểm đánh giá chờ backend |
| RD-56 | Bản đồ chuyến đi | [x] | Một phần | Bản đồ Vietmap, ghim, tuyến theo ngày (TASK-031, 086); giao diện mới, địa chỉ thật, dải ảnh, chuyển động (TASK-143, 145, 147; #184); danh sách chặng, nơi không định vị được (TASK-087); kiểm trên máy thật chờ B-26; mở từ RD-10 xong mã, chưa có tuyến (TASK-221) |
| RD-66 | Hôm nay trên đường đi | [ ] | — | TASK-035, 036 chưa code |
| RD-13 | Đi cùng nhau | [x] | Một phần | Thành viên, lời mời, mã tham gia, vai trò, chuyển quyền, rời chuyến xong mã (TASK-230 đến 232), chưa thử với staging và trên máy thật; bình chọn, nhật ký chờ backend (B-27) |
| RD-22 | Chi tiêu | [x] | Một phần | Xem theo ngày, theo nhóm, cảnh báo ngân sách, ghi khoản chi nối staging (TASK-226), SP-71 chưa chạy; sửa, xoá, gắn nơi (TASK-227), SP-72 chưa chạy; đặt ngân sách, ẩn nút theo vai trò (TASK-228); ghi nhanh từ menu nút giữa, nút cộng của lịch (TASK-229); chuyến chỉ có trong máy giữ bản rút gọn; chia tiền, Ví chờ backend |
| RD-54 | Quét hoá đơn | [ ] | — | TASK-040 chưa code |
| RD-14 | Chia sẻ chuyến đi | [x] | Một phần | Ba mức, link, đăng, sửa, gỡ bài (TASK-049, 050); Xem bài đăng, menu trên bài của mình (TASK-179), SP-43 đạt trên máy thật 30/12; prod ẩn Chỉ link, Công khai |
| RD-16 | Xuất lịch trình | [x] | Không cần | PDF dựng trên máy từ lịch đã đọc (TASK-041); xin visa (TASK-042) chưa |
| RD-15 | Nhìn lại chuyến đi | [x] | Một phần | Phim trên bản đồ, rỗng, lối vào ở RD-11d (TASK-043); tuỳ chọn phim, xuất video MP4 trên máy (TASK-044); chưa thử máy thật; mở từ RD-10 xong mã (TASK-221); camera nghiêng, tối theo giờ, tốc độ 0.5x 1x 1.5x (TASK-222); ảnh nơi, thẻ nơi, địa chỉ và phương tiện trong video (TASK-223); bìa, thẻ kết, tên và ảnh đại diện (TASK-224) |

### Khám phá và cộng đồng

| Màn | Tên | Code | API | Ghi chú |
|---|---|---|---|---|
| RD-60 | Khám phá | [x] | Một phần | Bảng tin, thích, lưu (TASK-109), bình luận (TASK-110) đã nối staging; ẩn, báo cáo đã nối (TASK-112); menu trên bài của mình (TASK-179); tab đầu theo chuyến đang đi xong (TASK-161), theo vị trí TASK-162 chờ B-29; bài check-in thật (TASK-188); ảnh điểm đến cho chuyến chia sẻ (BUG-052) |
| RD-04 | Tìm | [x] | Mẫu | UI trên dữ liệu mẫu ở dev, staging (TASK-125); prod mở màn chờ; chờ domain search |
| RD-02 | Bản đồ khám phá | [x] | Một phần | Lớp Đề xuất, Tham quan, Ăn uống nối staging (TASK-133); đổi thành phố, lưu nơi, thẻ Đang đi, ảnh bìa (TASK-134); Bạn bè, Lịch trình đọc bảng tin, Sự kiện dùng mẫu, Tour & vé đọc `tour-api` (TASK-034), hai lớp này prod ẩn (TASK-164); vị trí ở TASK-165 |
| RD-06 | Chi tiết địa điểm | [x] | Đủ | TASK-114, 138, 184 (chấm sao, viết đánh giá), 185 (lịch trình công khai có ghé), 186 (đánh giá của mọi người), 240 (gửi cho nhiều người, dev và staging); bản đồ nhỏ đang ẩn (B-23), staging thiếu ảnh 1/85 nơi, chưa xem trên máy thật (B-36) |
| RD-25 | Sự kiện | [ ] | — | Chưa có phiếu |
| RD-09 | Bài đăng và bình luận | [x] | Một phần | Đọc bài, thích, lưu (TASK-109), bình luận (TASK-110) đã nối staging; báo cáo đã nối (TASK-112); bài check-in thật, lưu bài (TASK-188); menu bài của mình (TASK-193), chờ SP-57; gắn, gỡ chuyến (TASK-237) xong mã; gửi bài cho nhiều người xong mã ở dev, staging (TASK-240), chưa thử trên máy thật; gửi cho nhóm, chép link chưa làm; thêm nơi chờ backend |
| RD-10 | Chuyến được chia sẻ | [x] | Một phần | Xem chuyến, tên nơi, chép chuyến rồi mở lịch đã nối staging (TASK-113); cổng bình luận (TASK-110); ẩn, báo cáo (TASK-112); mở từ link chia sẻ xong (TASK-195), đạt trên máy thật 31/12, SP-53 chưa chạy (B-42); ảnh theo điểm đến (BUG-053), ảnh từng nơi trong lịch (BUG-064); nút Video, Bản đồ mở màn thật (TASK-221), chờ SP-66; bài của mình mở đúng lịch trình, chia sẻ, ba chấm xong mã (TASK-236), chờ SP-78; Nhờ AI chỉnh báo bản sau |
| RD-50 | Check-in | [x] | Một phần | Ảnh (TASK-190), chọn nơi (TASK-191), viết và đăng (TASK-192) đã nối staging, chờ SP-56; sửa, xoá, đổi người xem (TASK-193) đã nối, chờ SP-57; bộ lọc, khung ảnh (TASK-194) xong, chờ SP-58; bản đồ nhỏ có chấm vị trí ở bước chọn nơi (TASK-225) xong mã, chưa chạy test, chờ SP-70 và hạn mức Vietmap (B-47); ảnh của nơi ở bước chọn nơi và viết bài (TASK-192) xong mã, chưa chạy test, chờ thử trên staging; gắn chuyến lúc đăng, gắn và gỡ ở menu bài (TASK-237) xong mã, chưa chạy test, chờ thử trên staging; nơi ghim, tự gõ tên, Hoàn tác xoá bài chờ backend (B-43) |
| RD-08 | Trang người khác | [x] | Một phần | Hồ sơ, chuyến, theo dõi đã nối staging (TASK-111); ẩn, chặn, báo cáo đã nối (TASK-112); bản đồ thành phố đã tới xong (TASK-168); thẻ Check-in đã nối (TASK-189), chờ SP-55; ảnh thẻ chuyến theo điểm đến (BUG-053); mời vào chuyến từ trang này chưa có phiếu; chuyến đi cùng chờ backend |
| RD-03 | Cộng đồng, trò chuyện | [x] | Một phần | Danh sách, tìm, nhắn tin mới nối staging ở dev, staging (TASK-196); prod là màn chờ; tìm bạn bè theo một phần tên nối staging ở cả ba bản (TASK-187), chưa thử lại SP-50 trên máy thật; cuộc trò chuyện riêng nối staging ở dev, staging (TASK-136); thao tác trên tin xong mã ở dev, staging (TASK-197), SP-76 chưa chạy; tắt thông báo một cuộc xong mã ở dev, staging (TASK-239), chưa thử trên máy thật; tin tức thì xong mã ở dev, staging (TASK-199), SP-60 chưa chạy; các dòng La Cà theo chuyến nối staging ở dev, staging (TASK-209), SP-63 chưa chạy |
| RD-42 | Đóng góp địa điểm | [ ] | — | Chưa có phiếu; staging chưa có (B-19) |

### Tài khoản

| Màn | Tên | Code | API | Ghi chú |
|---|---|---|---|---|
| RD-70 | Hướng dẫn lần đầu | [x] | Không cần | Cờ đã xem lưu trên máy |
| RD-71 | Đăng ký, đăng nhập | [x] | Một phần | Firebase + backend, Google, khoá 15 phút (TASK-011); số điện thoại xong mã (TASK-173), chưa thử SMS trên máy thật (B-38) |
| RD-72 | Xác minh email, đặt lại mật khẩu | [x] | Một phần | TASK-012, 018; quên mật khẩu bằng số xong mã (TASK-174), chưa thử SMS trên máy thật (B-38) |
| RD-36 | Trang cá nhân | [x] | Một phần | Người theo dõi, đang theo dõi TASK-183, SP-46 đạt trên máy thật 30/12, ca tự động TC-T183-20 cần token chưa chạy. Thẻ Check-in: nút tạo TASK-192, bài thật TASK-189 xong, chờ SP-55. Chuyến đi, bản đồ đã tới, mức ai xem được TASK-172 (#249), SP-37 đạt trên máy thật 30/12, ca tự động TC-T172-14 phần cần token chưa chạy. TASK-016; công tắc Hồ sơ công khai TASK-167, SP-33 đạt trên máy thật 30/12; ảnh đại diện: TASK-169 đổi, bỏ, TASK-170 Trang chủ và cộng đồng, TASK-171 Thông báo (SP-34, SP-35, SP-36 đạt trên máy thật 30/12); xin quyền máy ảnh TASK-177, SP-41 đạt trên máy thật 30/12; lưới ảnh trong app TASK-178, SP-42 đạt trên máy thật 30/12, còn khai quyền ảnh trước khi lên Play (B-40) |
| RD-73 | Hồ sơ du lịch | [x] | Đủ | TASK-014 |
| RD-05 | Thông báo | [x] | Một phần | Danh sách, đọc một, đọc hết nối staging (TASK-149), số chưa đọc ở chuông (TASK-150), SP-34 đạt trên máy thật 30/12; thông báo đẩy (TASK-152, 153, 154), SP-27 đạt trên máy thật 30/12; Lời mời, Yêu cầu xong mã (TASK-233), chưa thử trên máy thật |
| RD-39 | Cài đặt | [x] | Một phần | Đăng xuất, loại thông báo, chính sách nối; quyền thông báo của máy (TASK-155); lời mời và yêu cầu mở thẻ ở RD-05 (TASK-233); tiền tệ, tự dịch, dùng khi mất mạng, đóng góp, góp ý hiện mờ (31/12, B-19); số điện thoại dạng che đã nối (TASK-174), email liên hệ đã nối (TASK-175, chưa thử máy thật SP-45) |
| RD-47 | Quyền riêng tư | [x] | Một phần | Người đã chặn, loại thông báo, chính sách nối; quyền vị trí thật, gỡ công tắc báo trễ nền (TASK-160); công tắc báo cáo lỗi chưa |
| RD-74 | Xoá tài khoản | [x] | Một phần | `DELETE /account/me` qua `AuthRepository`. Số chuyến sẽ xoá đọc `GET trip/trips` (TASK-176), SP-40 đạt trên máy thật 30/12; chỉ đếm chuyến mình làm trưởng nhóm (TASK-230). "Chuyển cho người đi cùng" chờ B-41 |

### Tổng 41 màn

- **Đã code: 37 màn** · **Chưa code: 4 màn** (RD-66, 54, 25, 42).
- Trong 37 màn đã code: **Đủ 6** (RD-31, 61, 62, 64, 06, 73) · **Một phần 27** (RD-01, 63, 65, 28, 11, 57, 58, 18, 56, 60, 02, 09, 10, 08, 39, 47, 14, 05, 36, 50, 71, 72, 74, 13, 15, 03, 19) · **Mẫu hoặc chưa có API 2** (RD-22, 04) · **Không cần API 2** (RD-16, 70).
- Chưa nối được vì backend thiếu: xem BLOCKERS B-08, B-13, B-14, B-18, B-19, B-24, B-25, B-27, B-29, B-31, B-35, B-41, B-43.

## Đang làm

Xem trang "Phiếu và bug" của dashboard (`node scripts/dashboard/build.mjs --open`), trạng thái lấy từ git.

## Tổng

**34 / 78 mã F đã xong** (44%). Chưa xong 44 mã, trong đó nhiều mã đã có giao diện trên dữ liệu mẫu hoặc làm một phần (ghi ở từng dòng). Mục 6 (kỹ thuật, phát hành) không tính vào số này.
