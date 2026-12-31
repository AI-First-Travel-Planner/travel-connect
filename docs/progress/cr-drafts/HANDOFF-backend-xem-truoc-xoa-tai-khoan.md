# HANDOFF backend · Đếm chuyến trước khi xoá tài khoản (RD-74)

> Trạng thái: Sang duyệt 31/12/2026, đã gửi ở travel-backend #210. B-41. Phần dưới đường kẻ là nguyên văn issue lúc gửi.
> Tiêu đề: `(backend) Xoá tài khoản RD-74: đếm chuyến sẽ giao cho người đi cùng, GET account/me/deletion-preview` · nhãn `enhancement`

---

Kiểm OpenAPI staging `/v3/api-docs` và `travel-backend` `origin/main` `0e4e8de` ngày 31/12/2026: `DELETE /account/me` đã tự giao chuyến cho Người sửa vào sớm nhất (PR #203), nhưng chưa có route nào cho app biết trước chuyến nào được giao, chuyến nào mất.

> Nguồn: F-08 · FR-TK-08, AC-TK-08.1 · nháp [account.md](https://github.com/AI-First-Travel-Planner/travel-connect/blob/main/docs/rd-spec/api-contracts/account.md) §2.13 · [collab-api.md](https://github.com/AI-First-Travel-Planner/travel-spec/blob/main/afp-ecosystem/api-contracts/collab-api.md) v0.1 §1.3 · [account-api.md](https://github.com/AI-First-Travel-Planner/travel-spec/blob/main/afp-ecosystem/api-contracts/account-api.md) v1.3.1 §2.9.

## Tóm tắt
Màn Xoá tài khoản (RD-74) phải nói rõ trước khi người dùng xác nhận: bao nhiêu chuyến chuyển cho người đi cùng, chuyến nào người đi cùng cũng mất. Xoá rồi thì không khôi phục được, nên con số phải đúng.

App không tự đếm gọn được. `GET /trip/trips` có `myRole` và `memberCount`, nhưng `memberCount` tính cả người chỉ có tên và không cho biết chuyến có Người sửa hay không. Muốn biết thì app phải đọc hết danh sách rồi gọi `members` cho từng chuyến.

## Đề xuất

`GET /api/app/v1/account/me/deletion-preview`, không tham số:

```json
{ "success": true, "data": { "tripsToTransfer": 2, "sharedTripsToDelete": 1, "ownTripsToDelete": 3 } }
```

| Field | Đếm chuyến mình là Trưởng nhóm và | App dùng để |
|---|---|---|
| `tripsToTransfer` | Có Người sửa | Ghi số ở mục "Chuyển cho người đi cùng" |
| `sharedTripsToDelete` | Có Người xem, không có Người sửa | Hiện câu "Người đi cùng cũng mất chuyến đó" khi lớn hơn 0 |
| `ownTripsToDelete` | Không có ai khác có tài khoản | Cộng với `sharedTripsToDelete` thành số chuyến sẽ xoá |

Cả ba luôn có mặt, không có thì là `0`.

## Quy tắc cần giữ
- Cùng điều kiện chọn người nhận với lúc xoá thật (`TripMemberService.beforeAccountRowDeleted`), để số báo trước khớp với việc xảy ra.
- Người chỉ có tên không tính là người đi cùng: chuyến chỉ có họ thì nằm ở `ownTripsToDelete`.
- Chuyến của người khác mà mình là thành viên không đếm (AC-TK-08.1).
- Số có thể đổi trước khi người dùng bấm xoá. `DELETE /account/me` tính lại lúc xoá, không nhận số từ app.
- Chỉ trả số đếm, không trả tên chuyến hay người đi cùng.
- `DELETE /account/me` giữ nguyên.

## Backend xong khi
- [ ] Contract đã thêm ở `travel-spec` (`account-api.md`, `registry.md`, `CASC-E`).
- [ ] Tài khoản có đủ bốn loại chuyến (có Người sửa, chỉ có Người xem, chỉ có người có tên, đi một mình) thì ba số đúng như bảng trên.
- [ ] Là thành viên ở chuyến của người khác thì ba số không đổi.
- [ ] Gọi route này rồi xoá tài khoản: số chuyến được giao và số chuyến mất khớp với số đã trả.
- [ ] Tài khoản chưa có chuyến nào thì trả ba số `0`.

## Khi nào cần
Trước khi app mở màn Đi cùng nhau (RD-13) cho người dùng. Hiện app chưa có chỗ vào chuyến của người khác nên chưa gấp.

## Khi chưa có
App đếm chuyến mình là Trưởng nhóm theo `myRole`, ghi tất cả là sẽ xoá và không có mục "Chuyển cho người đi cùng". Lên staging thì báo sha ở issue này để app đối chiếu và nối.
