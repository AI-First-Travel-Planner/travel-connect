---
version: v0.1-draft
status: draft
provider: afp-backend
consumers: [afp-app]
source: PRD v0.8 · FR-NN-89 · R-12.5 · AC-NN-89.1, 89.2, AC-KP-72.4
calls_ai: no
---
# realtime.md — Đồng bộ tức thì qua WebSocket (nhóm E, phần 12)

> Contract giữa app Android và Backend cho **kết nối thời gian thực**: tin nhắn mới, thay đổi chuyến chung, thông báo mới đến ngay khi app đang mở; rớt kết nối thì **bù** bằng các endpoint thường, không mất tin, không trùng tin. Màn: không có màn riêng; dùng ở RD-03 (chat), trang chuyến chung, chuông thông báo.
> Đây là kênh **báo có thay đổi**, không phải nguồn dữ liệu duy nhất: nguồn chân lý luôn là các endpoint thường ([chat.md](chat.md) §2.4, [itinerary.md](itinerary.md), [collab.md](collab.md), [notification.md](notification.md)). Khi app ở nền hoặc đã đóng, tin và thay đổi đến bằng thông báo đẩy FCM ([notification.md](notification.md) §2.6), không dùng kết nối này. Quy ước chung: [trip.md](trip.md) §1.2. Cách viết: [_TEMPLATE.md](_TEMPLATE.md).
> **Contract này không gọi AI.**

## 1. Phạm vi

### 1.1 Chức năng và phần việc

| FR | Tên | Phần máy chủ làm (qua API này) | Phần app tự làm, không qua API |
|---|---|---|---|
| FR-NN-89 | Đồng bộ tức thì | Cấp vé nối (§2.1); phát sự kiện qua WebSocket (§3.2); đóng kết nối khi hết hạn | Mở kết nối khi app ở màn đầu (foreground) và đóng khi ra nền; nối lại; **bù** sau khi nối lại; ghép sự kiện vào màn |

### 1.2 Quy ước áp dụng cho file này

- **Đường dẫn:** `§2.1` là `POST /api/app/v1/realtime/tickets` (HTTP thường). Kết nối WebSocket là `wss://<host>/api/app/v1/realtime/socket?ticket=<vé>`. Header, envelope, kiểu dữ liệu của HTTP: [trip.md](trip.md) §1.2.
- **Không đặt token đăng nhập vào URL** (token không được log, rule 04). Thay vào đó app xin **vé nối** dùng một lần (§2.1) bằng Bearer, rồi nối bằng vé; vé sống 30 giây và đổi được một lần.
- **Một tài khoản có tối đa 5 kết nối** (nhiều máy); mỗi máy một kết nối. Máy nối lần hai thì kết nối cũ của **máy đó** bị đóng (mã `4409`).
- **Chỉ khi app ở foreground.** App nối khi vào foreground và đóng khi ra nền, để tiết kiệm pin và không giữ kết nối khi người dùng không nhìn (NFR-06). Ở nền, FCM thay thế.
- **Giao hàng "tối đa một lần, có thể mất"**: sự kiện có thể rơi khi mạng chập chờn. Vì vậy mọi sự kiện đều có đường **bù** (§1.2 quy tắc "bù sau khi nối lại"); app **không bao giờ** coi sự kiện là bằng chứng duy nhất.
- **Bù sau khi nối lại** (AC-NN-89.2): sau mỗi lần nối (kể cả lần đầu) app, cho mọi thứ đang mở trên màn:
  - chat: [chat.md](chat.md) §2.4 với `since = syncSeq` lớn nhất đã có, ghép theo `id`;
  - chuyến chung đang mở: tải lại tài nguyên liên quan (§3.2 `trip.changed`), so `version`;
  - số thông báo chưa đọc: [notification.md](notification.md) §2.4.
  Nhờ ghép theo `id` và so `version` nên **không trùng, không mất**.
- **Nối lại có lùi dần:** 1, 2, 4, 8, 16, 30 giây (tối đa 30), cộng ngẫu nhiên ±20%; về ngay 1 giây khi app vừa trở lại foreground; ngừng thử khi không có mạng và nối lại khi mạng về.
- **Quyền riêng tư:** sự kiện **không mang nội dung nhạy cảm** ngoài những gì đã hiện được cho thành viên: tin nhắn đầy đủ chỉ có ở sự kiện chat của người đã là thành viên; sự kiện thay đổi chuyến chỉ báo "tài nguyên nào đổi" để app tải lại bằng endpoint có kiểm quyền.
- **Không log nội dung khung** ở Backend và app.

### 1.3 Thuật ngữ

| Từ | Nghĩa trong file này |
|---|---|
| Vé nối (`ticket`) | Chuỗi dùng một lần, 30 giây, để mở WebSocket mà không đưa token vào URL |
| Khung (`frame`) | Một thông điệp JSON qua WebSocket |
| Bù | Tải phần đã lỡ bằng endpoint thường sau khi nối lại |

### 1.4 Luồng gọi

| Bước | Ai | Việc |
|---|---|---|
| 1 | App | Vào foreground, có phiên → §2.1 xin vé |
| 2 | App | Nối `wss://…/socket?ticket=` |
| 3 | Backend | Gửi khung `hello` |
| 4 | App | Bù (§1.2) |
| 5 | Backend | Đẩy khung sự kiện khi có thay đổi |
| 6 | App | Mỗi 25 giây gửi `ping`; không thấy `pong` trong 10 giây thì đóng và nối lại |
| 7 | App | Ra nền → đóng (mã `1000`) |

## 2. Endpoint

### 2.1 `POST /api/app/v1/realtime/tickets` — xin vé nối

- **Mục đích:** lấy vé dùng một lần để mở WebSocket.
- **Phủ:** AC-NN-89.1.
- **Màn gọi và luồng:** không có màn; app gọi mỗi lần cần nối.
- **Auth:** Bearer.
- **Header:** `Authorization`. Không cần `Idempotency-Key` (mỗi lần cấp vé mới).
- **Request:** thân `{}`.
- **Response `200`:**

```json
{ "success": true, "data": { "ticket": "rt_01HZX2F7K9Q4M8N3V6B1C5D0AB", "expiresInSeconds": 30, "url": "wss://api.example.test/api/app/v1/realtime/socket" } }
```

- **Quy tắc nghiệp vụ:** vé gắn với tài khoản và thiết bị gọi; dùng được **một lần**, sau 30 giây hoặc sau khi dùng thì hết hạn; dùng lại hoặc hết hạn thì máy chủ đóng kết nối ngay với mã `4401`. Tài khoản bị khoá hoặc đã xoá: `403 ACCOUNT_SUSPENDED` như mọi endpoint.
- **Lỗi:** `AUTH_*` chung · `COMMON_RATE_LIMITED` 429 (quá 20 vé mỗi phút).
- **Gọi lại và đồng thời:** gọi nhiều lần cho ra nhiều vé độc lập.
- **Dữ liệu và quyền riêng tư:** vé là bí mật ngắn hạn; không ghi log giá trị vé.
- **Khác GĐ1:** **endpoint mới**. Hiện trạng Backend (24ed059): chưa có WebSocket. Cần CR; cần quyết định kiến trúc (ADR) cho giao thức; app cần thêm một thư viện WebSocket (xem CQ-E22).

## 3. Giao thức WebSocket

### 3.1 Khung chung

Mọi khung là một đối tượng JSON mã hoá UTF-8, tối đa 16 KB.

```json
{ "type": "chat.message.created", "id": "01900000-0000-7000-8000-0000000e9001", "data": { … } }
```

| Field | Kiểu | Mô tả |
|---|---|---|
| `type` | string | Loại khung |
| `id` | UUIDv7 | Mã khung, để app bỏ khung trùng nếu có |
| `data` | object | Nội dung theo loại |

**App → Backend:** chỉ có `{ "type": "ping" }`. Mọi khung khác bị bỏ qua (không đóng kết nối), vì mọi hành động đi qua endpoint thường.

**Backend → App:**

| `type` | Khi nào | `data` |
|---|---|---|
| `hello` | Ngay sau khi nối | `{ "serverTime": "…", "heartbeatSeconds": 25 }` |
| `pong` | Đáp `ping` | `{}` |
| `chat.message.created` | Có tin mới trong cuộc mình là thành viên | `{ "conversationId", "message": ChatMessage }` ([chat.md](chat.md) §3.2) |
| `chat.message.updated` | Tin đổi: thu hồi, thả tim, La Cà trả lời xong, trạng thái `failed` | `{ "conversationId", "message": ChatMessage }` |
| `chat.conversation.changed` | Cuộc đổi: có người vào, ra, đổi tên chuyến, tắt thông báo ở máy khác, đã đọc ở máy khác | `{ "conversationId", "reason": "members" \| "title" \| "muted" \| "read" }` |
| `trip.changed` | Chuyến chung có thay đổi từ người khác | `{ "tripId", "resource", "version", "actorAccountId" }` |
| `notification.created` | Có thông báo mới trong hộp | `{ "notificationId", "unreadCount" }` |
| `plan.job.updated` | Lượt AI tạo lịch đổi trạng thái | `{ "tripId", "jobId", "status" }` ([plan.md](plan.md) §3.1) |
| `session.ending` | Máy chủ sắp đóng kết nối do khởi động lại | `{ "reconnectAfterSeconds": 5 }` |
| `resync` | Backend không chắc đã phát đủ (vd quá tải, mất hàng đợi) | `{ "scope": "all" }` |

- `trip.changed.resource` ∈ `itinerary` · `members` · `polls` · `notes` · `memories` · `expenses` · `settings` · `share`. App nhận thì **tải lại** tài nguyên đó bằng endpoint thường nếu đang mở màn liên quan; không có nội dung trong khung. Người làm thay đổi **không** nhận khung của chính mình (tránh tải lại vô ích), nhưng máy khác của cùng người nhận.
- `chat.message.created` mang **đủ tin** để vẽ ngay; tin mà người nhận không được xem (chặn trong nhóm) mang `hiddenByBlock = true` như [chat.md](chat.md) §1.2.
- `resync`: app **bù mọi thứ đang mở** (§1.2).

### 3.2 Đóng kết nối

| Mã đóng | Nghĩa | App làm gì |
|---|---|---|
| `1000` | Đóng bình thường (app ra nền) | Không nối lại |
| `1001` | Máy chủ khởi động lại | Nối lại sau 5 giây |
| `4401` | Vé sai hoặc hết hạn, hoặc phiên hết hạn | Làm mới token, xin vé mới, nối lại |
| `4403` | Tài khoản bị khoá hoặc đã xoá | Đăng xuất, báo như `ACCOUNT_SUSPENDED` |
| `4408` | Im lặng quá 60 giây (không `ping`) | Nối lại |
| `4409` | Máy này nối thêm một kết nối khác | Không nối lại kết nối cũ |
| `4429` | Quá nhiều kết nối của tài khoản | Chờ rồi nối lại |

### 3.3 Mô hình HTTP

`Ticket`: `{ ticket, expiresInSeconds, url }`.

### 3.4 Dữ liệu và quyền riêng tư

Khung chat mang nội dung tin (PII) nên **kết nối bắt buộc `wss`** (TLS); không dùng `ws`. Backend không lưu khung đã phát ngoài dữ liệu gốc của chúng. App không ghi log khung.

## 4. Mã lỗi

Mã chung: README §1.3. Không có mã riêng của HTTP; lỗi nối nằm ở mã đóng (§3.2).

## 5. Mock

Bearer `mock:user-a`.

| Đầu vào | Kết quả |
|---|---|
| §2.1 | Vé; nối bằng vé trong 30 giây: `hello` |
| Nối bằng vé đã dùng | Đóng `4401` |
| Sau `hello` mock gửi `chat.message.created` mỗi 10 giây | Tin mẫu |
| Gửi `ping` | `pong` |
| Im lặng 60 giây | Đóng `4408` |
| Mock `mock:suspended` §2.1 | `403 ACCOUNT_SUSPENDED` |
| Mock gửi `resync` | App bù toàn bộ |

## 6. Changelog

| Phiên bản | Ngày | Thay đổi | CASC-E |
|---|---|---|---|
| v0.1-draft | 17/12/2026 | Khởi tạo nhóm E phần 12: vé nối, giao thức khung, mã đóng, bù sau khi nối lại. Nguồn: PRD v0.8 FR-NN-89. Chờ duyệt | Chưa. Endpoint và giao thức mới; cần ADR |

## 7. Câu hỏi mở của file này

| Mã | Câu hỏi | Chặn | Tạm |
|---|---|---|---|
| CQ-E22 | App cần thêm thư viện WebSocket (`web_socket_channel`, BSD-3, do đội Dart duy trì) ngoài danh sách `02-tech-stack.md`: cần Sang gật (rule 00 §C: ghim phiên bản, thêm dòng ở `02-tech-stack.md`, nêu license, bảo trì) và ADR giao thức ở Backend | §2.1, §3 | **Đã chốt 17/12/2026:** dùng WebSocket + vé nối 30 giây. Chưa làm: ghim phiên bản `web_socket_channel` và thêm dòng ở `02-tech-stack.md` (đã thêm dòng chờ ghim), ADR giao thức ở Backend |
