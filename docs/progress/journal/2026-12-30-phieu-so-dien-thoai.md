# 30/12/2026 · Phiếu đăng nhập bằng số điện thoại, email liên hệ

Ghi nhận: Sang chốt nguyên văn "lam cho anh 1. Đăng nhập bằng số điện thoại 2. Email liên hệ". Câu này đóng mục chờ Sang quyết trên dashboard và Mục 12 câu 3 của `TECH-ARCHITECTURE.md`. Không treo luật nào: cỡ L, viết phiếu trước khi code.

## Sang chọn

- Tách phiếu: "3 phiếu, làm lần lượt". TASK-173 đăng ký, đăng nhập bằng số; TASK-174 quên mật khẩu bằng số; TASK-175 email liên hệ.
- Firebase SMS: "Chưa rõ, cần hướng dẫn" ⇒ `docs/progress/HUONG-DAN-FIREBASE-SMS.md`, B-38.
- Duyệt phiếu: "duyệt phiếu TASK-173 và TASK-174, mở PR đi" ⇒ travel-spec PR #239, đã merge; ghim `specs` tại `b4c2efb`.
- "đã merge #239, mở PR travel-connect rồi code TASK-173 đi" ⇒ code cùng phiên, treo hard rule #4 (`00-authority` §C).
- Số lần gửi mã: "đồng ý, dùng giới hạn của Firebase" ⇒ 5 SMS mỗi số trong 4 giờ, thay mức 5 lần/số/ngày; sửa ADR-E06 P3, ghi `DECISIONS.md` ở travel-spec.
- `/task-review` độc lập lượt một: cả hai phiếu NEEDS-FIX, 23 điểm; lượt hai còn 15 điểm nhỏ; đã sửa, lượt ba PASS.

## Đã kiểm

- Staging có đủ 6 route trong OpenAPI. `POST /account/sessions` với số sai định dạng trả `422 ACCOUNT_PHONE_NOT_SUPPORTED`.
- Chưa thử: gửi mã SMS, tạo tài khoản, đăng nhập đúng, email liên hệ.
- Giá SMS tới Việt Nam nay là 0,13 USD; ADR-E06 ghi 0,12 (giá xem ngày 16/12).

## Còn mở

- **B-39, chặn TASK-175.** Tài liệu Firebase ghi phiên hết hiệu lực khi đổi email; phiếu Backend TASK-045 ghi đổi email không thu hồi phiên. Nếu Firebase đúng thì người dùng bị đăng xuất sau khi thêm email liên hệ, và contract cần trả thêm `customToken`. Cần một tài khoản số thử trên staging để kiểm.
- **Chờ Sang xem ở PR:** F-91, F-92 mức Should, cột Hợp đồng ghi `Cần CR`; phiếu CR với khách chưa lập.
