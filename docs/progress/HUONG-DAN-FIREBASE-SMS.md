# Bật gửi mã SMS trên Firebase

> Cho người có quyền Owner hoặc Editor của dự án Firebase `ai-planner-g14`. Gỡ B-38 (BLOCKERS), cần trước khi thử SP-38, SP-39 trên máy thật.
> Tên mục theo tài liệu Firebase đọc ngày 30/12/2026; giao diện Console có thể đổi chỗ vài mục.

## Kiểm nhanh: đã bật chưa?

Mở [console.firebase.google.com](https://console.firebase.google.com), chọn dự án `ai-planner-g14`, vào **Security → Authentication → Sign-in method**.

- Dòng **Phone** ghi "Enabled": sang bước 2.
- Không có, hoặc ghi "Disabled": làm từ bước 1.

## Các bước

**1. Bật đăng nhập bằng số.** Sign-in method → **Phone** → gạt **Enable** → **Save**.

**2. Thêm số thử.** Cũng trong mục Phone, mở **Phone numbers for testing**, thêm một số giả và một mã 6 số tự đặt. Tối đa 10 số.
- Số thử không gửi SMS thật, không tốn tiền, không tính vào hạn mức.
- Dùng số không thuộc về ai. Không ghi số và mã này vào mã nguồn, phiếu hay PR.
- Chỉ cần bước 1 và 2 là thử được phần lớn luồng. Bước 3 đến 5 cần cho SMS thật.

**3. Cho phép gửi tới Việt Nam.** Authentication → **Settings** → **SMS region policy** → chọn **Allow**, thêm **Vietnam (+84)** → **Save**. Dự án mới mặc định không gửi tới nước nào. Chỉ thêm Việt Nam, để người khác không lợi dụng gửi SMS ra nước ngoài.

**4. Kiểm gói trả phí.** Dự án phải ở gói **Blaze** (Console ghi tên gói ở góc dưới thanh bên trái). Gói miễn phí Spark không gửi được SMS thật.
- Giá tới Việt Nam: 0,13 USD mỗi SMS; 10 SMS đầu mỗi ngày không tính tiền.
- Nên đặt cảnh báo ngân sách ở Google Cloud Console → Billing → Budgets & alerts.

**5. Khai dấu vân tay của app.** Biểu tượng bánh răng → **Project settings → General → Your apps**. Mỗi app Android cần cả SHA-1 và SHA-256.

| App | Gói | SHA-1 trong file cấu hình đang có trên máy |
|---|---|---|
| Dev | `vn.travelconnect.app.dev` | Có 1 |
| Staging | `vn.travelconnect.app.staging` | Có 1 |
| Production | `vn.travelconnect.app` | Chưa có |

File cấu hình không ghi SHA-256, nên phải nhìn trên Console. Lấy cả hai giá trị bằng lệnh sau, tại thư mục gốc của repo, cần JDK 17:

```bash
cd android && ./gradlew signingReport
```

Chép dòng `SHA1` và `SHA-256` của đúng bản vào **Add fingerprint**. Khi app lên Google Play, thêm cả dấu vân tay của khoá Play giữ, lấy ở mục App signing trên Play Console.

Khai xong thì tải lại `google-services.json`, đặt vào `android/app/`. Không commit file này.

## Kiểm lại

Sau khi có bản app của TASK-173: đăng ký bằng số thử, nhập mã đã đặt ở bước 2, phải vào được Trang chủ. Sau đó thử một lần bằng số thật để chắc SMS tới máy.

| App báo | Xem lại |
|---|---|
| "Chưa gửi được mã. Vui lòng thử lại sau." | Bước 1, 3, 4, 5 |
| "Bạn đã yêu cầu quá nhiều mã. Vui lòng thử lại sau." | [Hạn mức của Firebase](https://firebase.google.com/docs/auth/limits): 5 SMS mỗi số trong 4 giờ. Dùng số thử |
| Trình duyệt mở ra rồi đóng lại | Bình thường với bản cài ngoài Google Play: Firebase kiểm máy bằng reCAPTCHA |

Backend không cần làm gì thêm: thiếu biến `PHONE_SIGN_IN_HMAC_KEY` thì máy chủ không khởi động được ở chế độ Firebase thật, mà staging đang chạy.

## Nguồn

[Phone auth trên Android](https://firebase.google.com/docs/auth/android/phone-auth) · [Giới hạn](https://firebase.google.com/docs/auth/limits) · [Giá Identity Platform](https://cloud.google.com/identity-platform/pricing)
