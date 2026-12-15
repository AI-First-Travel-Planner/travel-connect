/* AD-03 Chi tiết báo cáo. Xem nội dung bị báo đúng như người dùng thấy, các lý do kèm số lượt, rồi chọn một việc: ẩn nội dung, giữ nguyên hoặc khoá tài khoản.
 * Tin nhắn chỉ hiện đúng tin bị báo, không mở cả cuộc trò chuyện. Xử lý xong thì người báo nhận thông báo, người bị báo không biết ai báo */
/* Thêm cho từng báo cáo: rs: các lý do và số lượt · at: nơi đăng · since: tham gia · hid: số nội dung từng bị ẩn. Báo cáo không có ở đây thì chỉ hiện lý do nhiều nhất */
const D03 = {
  r1: { rs: [['Quảng cáo, làm phiền', 6], ['Thông tin sai về địa điểm', 1]], at: 'Bà Nà Hills, Đà Nẵng', since: '11/2026', hid: 2, cap: 'Giảm 50% tour Bà Nà, nhắn Zalo 09xx để đặt. Số lượng có hạn, chỉ trong tuần này!' },
  r5: { rs: [['Không ghi lý do', 1]], at: 'Nhóm chuyến Đà Lạt · 14:32 hôm nay', since: '06/2026', hid: 0, cap: 'Ai chưa chuyển tiền phòng thì chuyển gấp đi, không thì tự lo chỗ ngủ nhé.' },
  r8: { rs: [['Quảng cáo, làm phiền', 5]], at: 'Bình luận trong bài "Bãi Sau lúc sáu giờ sáng"', since: '12/2026', hid: 3, cap: 'Vào link này nhận quà …' },
};
const OUT03 = { hide: 'Đã ẩn', keep: 'Giữ nguyên', lock: 'Khoá tài khoản', both: 'Đã ẩn, khoá tài khoản' };
const find03 = (S, id) => S.rep.l.find(x => x.id === id);
const more03 = x => ({ rs: [[x.why, x.n]], at: '', since: '—', hid: 0, cap: x.t, ...D03[x.id] });
const ini03 = n => n.split(/[ .-]/).filter(Boolean).map(w => w[0]).join('').slice(0, 2).toUpperCase();

/* Nội dung bị báo, vẽ theo loại */
const view03 = (x, d) => {
  if (x.k === 3) return `<div class="msg03"><span class="av">${ini03(x.by)}</span><div><small>${esc(x.by)}</small><p>${esc(d.cap)}</p></div></div><p class="note03">${I('info')}Chỉ hiện tin nhắn bị báo, không mở cả cuộc trò chuyện.</p>`;
  if (x.k === 4) return `<div class="msg03"><span class="av">${I('user')}</span><div><small>Tài khoản bị báo</small><p><b>${esc(x.by)}</b> ${esc(x.t)}</p></div></div>`;
  if (x.k === 2) return `<blockquote class="q03">${esc(d.cap)}</blockquote>`;
  return `<div class="post03">${x.ph ? `<i style="background-image:url(photos/${x.ph}.jpg)"></i>` : ''}<p>${esc(d.cap)}</p></div>`;
};

SCREEN.report = (S, id) => {
  const x = find03(S, id), d = more03(x), top = Math.max(...d.rs.map(r => r[1]));
  const act = x.done
    ? `<section class="card03"><h2>Kết quả</h2><p><span class="tag ${/khoá|ẩn/i.test(x.out) ? 'hid' : ''}">${x.out}</span></p><p>${x.who} · ${x.at}</p><p class="foot">Người báo đã nhận thông báo kết quả.</p></section>`
    : `<section class="card03 act03"><h2>Xử lý</h2>
<button type="button" class="btn primary block" ${a('ask03', 'hide', id)}>${I('eye-slash')}Ẩn nội dung</button>
<button type="button" class="btn tonal block" ${a('keep03', id)}>${I('check')}Giữ nguyên</button>
<button type="button" class="btn text block red03" ${a('ask03', 'lock', id)}>${I('lock-simple')}Khoá tài khoản</button>
<p class="foot">Xử lý xong, ${x.n} người báo nhận thông báo. Người đăng không biết ai báo.</p></section>`;
  return shell(S, 'reports', `<header class="hd hd03">${ib('arrow-left', 'Về hàng báo cáo', a('back'))}<div><h1>Chi tiết báo cáo</h1><p>${KIND02[x.k]} · báo lần đầu ${ago02(x.h)}</p></div></header>
<div class="g03"><div>
<section class="card03"><h2>Nội dung bị báo</h2>${d.at ? `<p class="at03">${I(x.k === 2 || x.k === 3 ? 'chat-circle' : 'map-pin')}${esc(d.at)}</p>` : ''}${view03(x, d)}</section>
<section class="card03"><h2>Lý do báo <em>${x.n} lượt</em></h2><ul class="rs03">${d.rs.map(([t, n]) => `<li><span>${t}</span><i><b style="width:${n / top * 100}%"></b></i><span class="num">${n}</span></li>`).join('')}</ul></section>
</div><div>
<section class="card03 who03"><h2>${['Người đăng', 'Người đăng', 'Người viết', 'Người gửi', 'Tài khoản'][x.k]}</h2><p class="pf03"><span class="av">${x.k === 4 ? I('user') : ini03(x.by)}</span><span><b>${esc(x.by)}</b>Tham gia ${d.since}</span></p><p class="${d.hid ? 'warn03' : ''}">${d.hid ? `${I('warning', 1)}Đã bị ẩn ${d.hid} nội dung trước đây` : 'Chưa bị ẩn nội dung nào'}</p></section>
${act}</div></div>`);
};

/* Hộp thoại xác nhận: ẩn nội dung, khoá tài khoản (mặc định ẩn luôn nội dung này) */
OVER.ask03 = (S, [k, id]) => {
  const x = find03(S, id);
  if (k === 'hide') return `<section class="dlg" role="alertdialog" aria-label="Ẩn nội dung này?"><h2>Ẩn nội dung này?</h2><p>Nội dung không còn hiện với ai. ${esc(x.by)} nhận thông báo nội dung bị ẩn vì vi phạm quy tắc cộng đồng.</p><div class="row03"><button type="button" class="btn text" ${a('close')}>Huỷ</button><button type="button" class="btn primary" ${a('do03', 'hide', id)}>Ẩn nội dung</button></div></section>`;
  return `<section class="dlg" role="alertdialog" aria-label="Khoá tài khoản ${esc(x.by)}?"><h2>Khoá tài khoản ${esc(x.by)}?</h2><p>Tài khoản bị đăng xuất trên mọi máy và không đăng nhập lại được. Bài, bình luận và lịch trình chia sẻ của tài khoản này ẩn với mọi người. Mở khoá được ở mục Tài khoản bị khoá.</p><label class="ck03"><input type="checkbox" checked data-k="also">Ẩn luôn nội dung bị báo này</label><div class="row03"><button type="button" class="btn text" ${a('close')}>Huỷ</button><button type="button" class="btn destructive" ${a('do03', 'lock', id)}>Khoá tài khoản</button></div></section>`;
};

const done03 = (app, id, k) => {
  const x = find03(app.S, id), was = { ...x };
  Object.assign(x, { done: 1, out: OUT03[k], who: app.S.me.n, at: 'Hôm nay 10:12' });
  app.close(); app.stack = [{ n: 'reports' }]; app.draw();
  app.toast(`${k === 'keep' ? 'Đã giữ nguyên' : k === 'hide' ? 'Đã ẩn nội dung' : 'Đã khoá tài khoản'}. Đã báo kết quả cho ${x.n} người báo`, () => { for (const f of ['done', 'out', 'who', 'at']) delete x[f]; Object.assign(x, was); });
};
Object.assign(ACT, {
  ask03(app, k, id) { app.open('ask03', [k, id]); },
  keep03(app, id) { done03(app, id, 'keep'); },
  do03(app, k, id) { done03(app, id, k === 'hide' ? 'hide' : app.el.querySelector('[data-k=also]')?.checked === false ? 'lock' : 'both'); },
});
MAN.push(['03', 'Chi tiết báo cáo', 'reports', [
  ['', 'Bài check-in bị báo 7 lượt', app => ACT.open(app, 'report', '', 'r1')],
  ['b', 'Xác nhận ẩn nội dung', app => { ACT.open(app, 'report', '', 'r1'); ACT.ask03(app, 'hide', 'r1'); }],
  ['c', 'Xác nhận khoá tài khoản', app => { ACT.open(app, 'report', '', 'r1'); ACT.ask03(app, 'lock', 'r1'); }],
  ['d', 'Xử lý xong, về hàng báo cáo', app => { ACT.open(app, 'report', '', 'r1'); ACT.do03(app, 'hide', 'r1'); }],
  ['e', 'Tin nhắn bị báo: chỉ hiện đúng tin đó', app => ACT.open(app, 'report', '', 'r5')],
  ['f', 'Báo cáo đã xử lý', app => { ACT.tab02(app, 1); ACT.open(app, 'report', '', 'r8'); }],
]]);
