/* AD-10 Nhật ký thao tác (F-86). Ghi mọi thao tác của quản trị viên ở AD-01 tới AD-09, kể cả đăng nhập. Chỉ đọc: không ai sửa hay xoá được dòng nhật ký.
 * Hoàn tác trong 5 giây vẫn ghi: dòng gốc gắn nhãn "Đã hoàn tác". Thao tác có đổi giá trị thì ghi trước và sau */
const AREA10 = [['report', 'Báo cáo', 'flag', 'reports'], ['lock', 'Tài khoản', 'lock-simple', 'locked'], ['place', 'Đóng góp địa điểm', 'map-pin-plus', 'places'], ['tour', 'Tour', 'ticket', 'tours'], ['event', 'Sự kiện', 'confetti', 'events'], ['quota', 'Hạn mức AI', 'sparkle', 'quota'], ['fb', 'Góp ý và báo lỗi', 'chat-text', 'feedback'], ['in', 'Đăng nhập', 'sign-out', '']];
const ADM10 = ['Thanh Tâm', 'Minh Khoa'];
const lg10 = (d, t, by, k, s, x = '', un = 0) => ({ d, t, by, k, s, x, un });
STATE.log = () => ({ k: '', who: '', l: [
  lg10('Hôm nay', '14:32', 'Thanh Tâm', 'quota', 'Đổi hạn mức Trợ lý La Cà', 'Trước: 30 câu mỗi ngày · Sau: 40 câu mỗi ngày'),
  lg10('Hôm nay', '14:10', 'Thanh Tâm', 'report', 'Ẩn bình luận của Hải Yến', 'Lý do báo: Lừa đảo · 4 người báo, đã báo kết quả cho cả 4'),
  lg10('Hôm nay', '11:05', 'Minh Khoa', 'lock', 'Khoá tài khoản review.sieu.re', 'Từ báo cáo: Spam, quảng cáo · đăng xuất mọi máy, ẩn 12 nội dung'),
  lg10('Hôm nay', '10:52', 'Minh Khoa', 'lock', 'Mở khoá tài khoản Lan Chi', '', 1),
  lg10('Hôm nay', '10:48', 'Minh Khoa', 'place', 'Nhận địa điểm mới Cà phê Đồi Mây', 'Người gửi: Quốc Bảo · Đà Lạt'),
  lg10('Hôm nay', '10:41', 'Minh Khoa', 'place', 'Chưa nhận đề xuất sửa Chợ Hàn', 'Lý do gửi người dùng: Thông tin đề xuất chưa đúng với thực tế'),
  lg10('Hôm nay', '09:02', 'Thanh Tâm', 'in', 'Đăng nhập', 'Chrome trên Windows · có mã 6 số'),
  lg10('Hôm qua', '17:20', 'Thanh Tâm', 'event', 'Sửa giờ Cầu Rồng phun lửa', 'Trước: 21:00–21:10 · Sau: 21:00–21:15 · đã báo 128 người tham gia'),
  lg10('Hôm qua', '16:05', 'Minh Khoa', 'tour', 'Ẩn tour Lặn ngắm san hô Hòn Mun', ''),
  lg10('Hôm qua', '15:30', 'Thanh Tâm', 'fb', 'Đánh dấu đã xử lý góp ý của Hoàng Nam', ''),
  lg10('13/12', '10:15', 'Thanh Tâm', 'event', 'Thêm sự kiện Không gian đèn lồng sông Hoài', 'Hội An · 07/12/2026 – 20/02/2027'),
] });
const area10 = k => AREA10.find(x => x[0] === k);

SCREEN.audit = S => {
  const g = S.log, rows = g.l.filter(x => (!g.k || x.k === g.k) && (!g.who || x.by === g.who)), days = [...new Set(rows.map(x => x.d))];
  const row = x => { const ar = area10(x.k); return `<li class="r10"><time>${x.t}</time><i class="no av04">${ini03(x.by)}</i><div><p><b>${x.by}</b> ${x.s.charAt(0).toLowerCase() + x.s.slice(1)}${x.un ? ' <span class="tag">Đã hoàn tác</span>' : ''}</p>${x.x ? `<small>${x.x}</small>` : ''}</div><span class="ar10">${I(ar[2])}${ar[1]}</span>${ar[3] ? `<button type="button" class="btn text" ${a('go', ar[3], ar[1])}>Mở</button>` : '<span></span>'}</li>`; };
  return shell(S, 'audit', `<header class="hd"><h1>Nhật ký thao tác</h1><p>Mọi thao tác của quản trị viên, kể cả đăng nhập. Nhật ký chỉ để xem, không ai sửa hay xoá được. Hoàn tác vẫn được ghi.</p></header>
<div class="f10"><div class="chips">${[['', 'Tất cả'], ...AREA10].map(([k, t]) => `<button type="button" class="chip" aria-pressed="${k === g.k}" ${a('k10', k)}>${t}</button>`).join('')}</div>
<label class="fd06"><small>Người làm</small><select class="in" data-f="who" aria-label="Người làm"><option value="">Mọi quản trị viên</option>${ADM10.map(n => `<option ${n === g.who ? 'selected' : ''}>${n}</option>`).join('')}</select></label></div>
${rows.length ? days.map(d => `<section class="d10"><h2>${d}</h2><ul class="card03 ul10">${rows.filter(x => x.d === d).map(row).join('')}</ul></section>`).join('')
    : `<div class="empty">${LaCa.nv('chibi', 'hi', 'mc still')}<b>Không có thao tác nào khớp bộ lọc</b><p>Đổi khu vực hoặc người làm để xem thêm.</p><button type="button" class="btn tonal" ${a('k10', '', 1)}>Bỏ lọc</button></div>`}`);
};
SCREEN.audit.input = (app, el) => { if (el.dataset.f === 'who') { app.S.log.who = el.value; app.draw(); } };

Object.assign(ACT, {
  k10(app, k, all) { app.S.log.k = k; if (all === 1) app.S.log.who = ''; app.draw(); },
});
MAN.push(['10', 'Nhật ký thao tác', 'audit', [
  ['', 'Mọi thao tác'],
  ['b', 'Lọc khu vực Tài khoản', app => ACT.k10(app, 'lock')],
  ['c', 'Lọc người làm Minh Khoa', app => { app.S.log.who = 'Minh Khoa'; app.draw(); }],
  ['d', 'Không có thao tác khớp bộ lọc', app => { app.S.log.who = 'Thanh Tâm'; ACT.k10(app, 'tour'); }],
]]);
