/* AD-04 Tài khoản bị khoá. Danh sách tài khoản đang khoá, xem báo cáo dẫn đến khoá, mở khoá.
 * Tài khoản khoá ở AD-03 cũng hiện ở đây. Mở khoá thì tài khoản đăng nhập lại được và nhận email báo; nội dung đã ẩn vì báo cáo vẫn ẩn.
 * Người bị khoá gửi yêu cầu xem lại qua email (RD-71), không qua trang này */
/* n: tên tài khoản · why: lý do khoá · by: ai khoá · at: lúc khoá · rep: báo cáo dẫn đến khoá (mở được AD-03) · hid: số nội dung đang ẩn vì khoá */
STATE.lock = () => ({ off: [], l: [
  { id: 'k1', n: 'Lan Chi', why: 'Nội dung xúc phạm hoặc phản cảm', by: 'Minh Khôi', at: '12/12 15:40', hid: 14 },
  { id: 'k2', n: 'review.sieu.re', why: 'Quảng cáo, làm phiền', by: 'Thanh Tâm', at: '08/12 11:02', hid: 31 },
] });
/* Danh sách đang khoá: tài khoản sẵn có cộng tài khoản vừa khoá từ báo cáo, trừ tài khoản đã mở khoá */
const list04 = S => [
  ...S.rep.l.filter(x => /khoá/.test(x.out || '')).map(x => ({ id: 'k-' + x.id, n: x.by, why: x.why, by: x.who, at: x.at, rep: x.id, hid: 6 })),
  ...S.lock.l,
].filter(x => !S.lock.off.includes(x.id));
const find04 = (S, id) => list04(S).find(x => x.id === id);

SCREEN.locked = S => {
  const l = list04(S);
  const row = x => `<tr data-q="${esc(x.n.toLowerCase())}"><td><span class="ct"><i class="no av04">${ini03(x.n)}</i><span><b>${esc(x.n)}</b>${x.hid} nội dung đang ẩn vì khoá</span></span></td><td>${x.why}</td><td>${x.by}</td><td>${x.at}</td><td class="go04">${x.rep ? `<button type="button" class="btn text" ${a('open', 'report', 'Chi tiết báo cáo', x.rep)}>Xem báo cáo</button>` : ''}<button type="button" class="btn tonal" ${a('ask04', x.id)}>Mở khoá</button></td></tr>`;
  return shell(S, 'locked', `<header class="hd"><h1>Tài khoản bị khoá</h1><p>Tài khoản bị khoá không đăng nhập được, nội dung của họ ẩn với mọi người. Người bị khoá gửi yêu cầu xem lại qua email hỗ trợ.</p></header>
${l.length ? `<label class="find04">${I('magnifying-glass')}<input class="in" type="search" placeholder="Tìm theo tên tài khoản" aria-label="Tìm theo tên tài khoản"></label>
<table class="tb tb04"><thead><tr><th>Tài khoản</th><th>Lý do khoá</th><th>Người khoá</th><th>Lúc khoá</th><th></th></tr></thead><tbody>${l.map(row).join('')}</tbody></table><p class="none04" hidden>Không có tài khoản nào khớp tên này.</p>`
    : `<div class="empty">${LaCa.nv('chibi', 'happy', 'mc still')}<b>Không có tài khoản nào bị khoá</b><p>Tài khoản bị khoá từ báo cáo sẽ hiện ở đây.</p></div>`}`);
};
/* Tìm theo tên: lọc ngay trên bảng, không vẽ lại để ô tìm giữ con trỏ */
SCREEN.locked.input = (app, el) => {
  if (!el.matches('.find04 input')) return;
  const q = el.value.trim().toLowerCase(), rows = [...app.el.querySelectorAll('.tb04 tbody tr')];
  rows.forEach(r => { r.hidden = !r.dataset.q.includes(q); });
  app.el.querySelector('.none04').hidden = rows.some(r => !r.hidden);
};

OVER.ask04 = (S, id) => {
  const x = find04(S, id);
  return `<section class="dlg" role="alertdialog" aria-label="Mở khoá tài khoản ${esc(x.n)}?"><h2>Mở khoá tài khoản ${esc(x.n)}?</h2><p>${esc(x.n)} đăng nhập lại được và nhận email báo tài khoản đã mở khoá. Bài, bình luận và lịch trình chia sẻ hiện lại với mọi người, trừ nội dung đã bị ẩn vì báo cáo.</p><div class="row03"><button type="button" class="btn text" ${a('close')}>Huỷ</button><button type="button" class="btn primary" ${a('do04', id)}>Mở khoá</button></div></section>`;
};
Object.assign(ACT, {
  ask04(app, id) { app.open('ask04', id); },
  do04(app, id) {
    const n = find04(app.S, id).n, off = app.S.lock.off;
    off.push(id); app.close(); app.draw();
    app.toast(`Đã mở khoá ${n}. Đã gửi email báo cho người dùng`, () => off.splice(off.indexOf(id), 1));
  },
});
MAN.push(['04', 'Tài khoản bị khoá', 'locked', [
  ['', 'Đang khoá: có tài khoản khoá từ báo cáo'],
  ['b', 'Xác nhận mở khoá', app => ACT.ask04(app, 'k1')],
  ['c', 'Mở khoá xong', app => ACT.do04(app, 'k1')],
  ['d', 'Không có tài khoản nào bị khoá', app => { app.S.lock.off.push(...list04(app.S).map(x => x.id)); app.draw(); }],
]]);
