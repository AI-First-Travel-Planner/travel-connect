# HANDOFF backend · Giờ nhận phòng trong lịch trình (RD-63)

> Trạng thái: **Sang duyệt 31/12/2026**, đã gửi: travel-backend issue #211. Đối chiếu `travel-backend` `896ee44`, `itinerary-api.md` v0.19.
> Nguồn: CR-016 §5.2, §5.8, §5.10 mục 3 · AC-BE-23.16 · BRULE-ATP-53 · journal `../journal/2026-12-31-rd-63-nhan-phong.md`.

## Tóm tắt
Cần hai việc, theo thứ tự:
1. Sửa luật xếp giờ nhận phòng: xong trước 17:00. Làm trước khi bật `PLANNER_DAY_SPREAD`.
2. Trả giờ đó ra API bằng `Day.timeline` như CR-016 §5.8 (additive).

Sang chốt 31/12/2026: app lấy giờ của Backend khi nằm trong 14:00–17:00; chưa có hoặc ngoài khung thì app tự xếp và ghi "dự kiến".

## 1. Nhận phòng đang có thể rơi vào buổi tối
`DayAnchors.of` (dòng 98) chừa quãng nhận phòng 60 phút trong 14:00 tới **cuối khung ngày** (22:00). `DaySpreader` không có điểm phạt cho nhận phòng muộn, nên ngày đông nơi thường dồn mốc này ra sau nơi tham quan cuối.

Chạy thử `DayAnchors` và `DaySpreader` với ngày mẫu tự dựng (không phải chuyến thật): ngày 1 của chuyến 3 ngày, nơi mở 08:00–21:00, mỗi nơi 45–150 phút.

| Số ngày mẫu | Hiện tại | Xong trước 17:00 |
|---|---|---|
| 3 nơi: nhận phòng từ 17:45 | 143/375 | 0 |
| 4 nơi: nhận phòng từ 17:45 | 491/625 | 0 |
| 4 nơi: không còn mốc nhận phòng | 2 | 21 |
| 4 nơi: không còn mốc cà phê | 18 | 83 |
| 4 nơi: nơi cuối xong, trung bình | 17:52 | 18:31 |

Ví dụ 4 nơi, mỗi nơi 90 phút: hiện nay 18:15 nhận phòng, 20:00 ăn tối. Sau khi sửa: 15:30 nhận phòng, 18:45 ăn tối.

**Đề xuất:** cận trên của mốc là 17:00. Ngày chuyển điểm đến tới sau 15:30 thì nhận phòng lúc tới (CR-016 §5.2). Cách đã thử:

```java
room.add(anchors, Kind.CHECK_IN, 60, at(14, 0), Math.min(end, Math.max(at(17, 0), start + 90)));
```

- Nhánh "tới muộn" chưa chạy thử.
- `DayAnchorsTest.tc23` đang mong khoảng 14:00–21:00, phải đổi theo. Cần người có quyền duyệt giá trị mới.
- AC-BE-23.16 cần thêm "xong trước 17:00, trừ ngày tới muộn".
- Đo lại bằng EVAL-01 trước khi bật cờ.

## 2. Trả giờ ra API
`PlanPipeline.spreadDays` chỉ dùng `result.day()`; `result.anchors()` có sẵn giờ từng mốc nhưng không được giữ. Contract v0.19 cũng ghi chưa trả các quãng này.

App cần, theo CR-016 §5.8, ở cả phương án và lịch đã lưu:

| Field của mục `kind = check_in` | App dùng để |
|---|---|
| `startTime`, `endTime` | Ghi giờ nhận phòng |
| `isDefaultTime` | Giữ câu "Giờ nhận phòng thường từ 14:00, hỏi lại khách sạn" |
| `place` | Tên chỗ ở; `null` khi chưa có gợi ý |

- Sau khi người dùng sửa lịch, đổi chỗ ở: dựng lại lúc đọc như CR-016 §5.8.
- Lịch lưu trước bản này: `timeline` rỗng, app tự xếp như hiện nay.
- Mốc ăn trưa, cà phê, ăn tối đi cùng `timeline` thì app cũng thôi tự tính giờ ăn.

## Câu hỏi cho Backend
- **Ngày tới muộn:** nhận phòng lúc 18:00 là đúng nhưng nằm ngoài khung 14:00–17:00, app sẽ bỏ giờ này và tự xếp sớm hơn giờ tới. Đề xuất Backend trả giờ tới nơi của ngày chuyển điểm đến để app phân biệt được.
