/* AD-09 Góp ý và báo lỗi (F-15, F-85). Người dùng gửi từ Cài đặt (RD-39n): loại Góp ý hoặc Báo lỗi, nội dung tối đa 1000 ký tự.
 * App tự gửi kèm thông tin máy để dò lỗi: phiên bản app, máy, Android, màn đang mở. Không gửi vị trí.
 * App không có kênh trả lời: quản trị viên đọc rồi đánh dấu đã xử lý; người gửi không nhận thông báo */
const KIND09 = ['Góp ý', 'Báo lỗi'];
const fb09 = (id, k, n, h, t, dev, x = {}) => ({ id, k, n, h, t, dev, done: 0, ...x });
STATE.fb = () => ({ tab: 0, k: -1, sel: 'f1', l: [
  fb09('f1', 1, 'Ngọc Hân', 1, 'Mình bấm Lưu chuyến xong quay lại thì chuyến biến mất, phải tắt app mở lại mới thấy. Bị 2 lần rồi.', ['1.0.3 (42)', 'Samsung Galaxy A54', 'Android 14', 'Chi tiết chuyến']),
  fb09('f2', 0, 'Quốc Bảo', 3, 'Mong có thêm chế độ tối, buổi tối xem lịch trình hơi chói mắt.', ['1.0.3 (42)', 'Xiaomi Redmi Note 13', 'Android 14', 'Cài đặt']),
  fb09('f3', 1, 'Thu Trang', 5, 'Quét hoá đơn tiếng Anh ra sai số tiền, 1,250,000 mà đọc thành 1.250 đ.', ['1.0.2 (40)', 'OPPO Reno10', 'Android 13', 'Thêm chi tiêu']),
  fb09('f4', 0, 'Minh Đức', 20, 'Lịch trình AI gợi ý hay, nhưng muốn chọn được nhịp đi chậm hơn cho nhà có người già.', ['1.0.3 (42)', 'Google Pixel 7', 'Android 15', 'Phương án lịch trình']),
  fb09('f5', 1, 'Lan Chi', 30, 'Bản đồ không hiện tuyến đường ở Hội An, chỉ có các điểm.', ['1.0.3 (42)', 'Samsung Galaxy S23', 'Android 14', 'Bản đồ chuyến']),
  fb09('f6', 0, 'Hoàng Nam', 52, 'Ứng dụng dễ dùng. Cảm ơn team!', ['1.0.2 (40)', 'Vivo Y36', 'Android 13', 'Cài đặt'], { done: 1, by: 'Thanh Tâm', at: '13/12' }),
  fb09('f7', 1, 'Bảo Ngọc', 75, 'Đổi ngôn ngữ sang tiếng Anh xong vài nút vẫn còn tiếng Việt.', ['1.0.1 (37)', 'Samsung Galaxy A34', 'Android 14', 'Cài đặt'], { done: 1, by: 'Minh Khoa', at: '12/12' }),
] });
const list09 = S => S.fb.l.filter(x => !!x.done === !!S.fb.tab && (S.fb.k < 0 || x.k === S.fb.k));
const tag09 = x => `<span class="tag ${x.k ? 'hid' : ''}">${KIND09[x.k]}</span>`;

SCREEN.feedback = S => {
  const f = S.fb, rows = list09(S), x = rows.find(y => y.id === f.sel) || rows[0];
  const item = y => `<button type="button" class="it09" aria-current="${y === x}" ${a('pick09', y.id)}><span class="tp09"><b>${esc(y.n)}</b>${tag09(y)}<em>${ago02(y.h)}</em></span><span class="tx09">${esc(y.t)}</span></button>`;
  const pane = x ? `<section class="card03 dt09"><span class="ct"><i class="no av04">${ini03(x.n)}</i><span><b>${esc(x.n)}</b>${KIND09[x.k]} · ${ago02(x.h)}</span></span>
<p class="msg09">${esc(x.t)}</p>
<h2>Thông tin máy</h2><dl class="kv05">${['Phiên bản app', 'Máy', 'Hệ điều hành', 'Màn đang mở'].map((t, i) => `<dt>${t}</dt><dd>${esc(x.dev[i])}</dd>`).join('')}</dl>
<div class="ac09">${x.done ? `<p class="foot">${I('check-circle', 1)}Đã xử lý ${x.at} · ${x.by}</p><button type="button" class="btn text" ${a('done09', x.id)}>Mở lại</button>` : `<button type="button" class="btn primary" ${a('done09', x.id)}>${I('check')}Đánh dấu đã xử lý</button>`}</div></section>` : '';
  return shell(S, 'feedback', `<header class="hd"><h1>Góp ý và báo lỗi</h1><p>Người dùng gửi từ Cài đặt trong app. Báo lỗi có kèm thông tin máy để dò lỗi. App không có kênh trả lời, đọc xong thì đánh dấu đã xử lý.</p></header>
<div class="adtabs" role="tablist">${['Chưa xử lý', 'Đã xử lý'].map((t, i) => `<button type="button" role="tab" aria-selected="${i === f.tab}" ${a('tab09', i)}>${t} <em>${f.l.filter(y => !!y.done === !!i).length}</em></button>`).join('')}</div>
<div class="chips">${['Tất cả', ...KIND09].map((t, i) => `<button type="button" class="chip" aria-pressed="${i - 1 === f.k}" ${a('kind09', i - 1)}>${t}</button>`).join('')}</div>
${rows.length ? `<div class="g09"><div class="ls09">${rows.map(item).join('')}</div>${pane}</div>`
    : `<div class="empty">${LaCa.nv('chibi', 'hi', 'mc still')}<b>${f.tab ? 'Chưa có mục nào đã xử lý' : 'Đã đọc hết'}</b><p>${f.tab ? 'Mục đánh dấu đã xử lý sẽ nằm ở đây.' : 'Góp ý và báo lỗi mới sẽ hiện ở đây.'}</p></div>`}`);
};

Object.assign(ACT, {
  tab09(app, i) { app.S.fb.tab = i; app.S.fb.sel = ''; app.draw(); },
  kind09(app, k) { app.S.fb.k = k; app.S.fb.sel = ''; app.draw(); },
  pick09(app, id) { app.S.fb.sel = id; app.draw(); },
  done09(app, id) {
    const f = app.S.fb, x = f.l.find(y => y.id === id), rows = list09(app.S), i = rows.indexOf(x), old = { done: x.done, by: x.by, at: x.at, sel: f.sel };
    Object.assign(x, x.done ? { done: 0 } : { done: 1, by: 'Thanh Tâm', at: 'Hôm nay' });
    f.sel = (rows[i + 1] || rows[i - 1] || {}).id || '';
    app.draw();
    app.toast(x.done ? `Đã chuyển ${KIND09[x.k].toLowerCase()} của ${x.n} sang Đã xử lý` : `Đã mở lại ${KIND09[x.k].toLowerCase()} của ${x.n}`, () => { Object.assign(x, old); f.sel = old.sel; });
  },
});
MAN.push(['09', 'Góp ý và báo lỗi', 'feedback', [
  ['', 'Chưa xử lý, đang xem một báo lỗi'],
  ['b', 'Đang xem một góp ý', app => ACT.pick09(app, 'f2')],
  ['c', 'Lọc Báo lỗi', app => ACT.kind09(app, 1)],
  ['d', 'Đánh dấu đã xử lý', app => ACT.done09(app, 'f1')],
  ['e', 'Đã xử lý', app => ACT.tab09(app, 1)],
]]);
