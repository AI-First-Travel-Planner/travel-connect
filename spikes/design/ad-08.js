/* AD-08 Hạn mức AI. Mỗi loại AI có số lượt mỗi người dùng được dùng trong một ngày (F-39, F-84).
 * Mặc định 5 lượt lên lịch · 30 câu trợ lý · 10 lượt quét hoá đơn (journal mục 8). Lượt tính lại lúc 00:00 giờ Việt Nam; AI lỗi thì không trừ lượt.
 * Đổi hạn mức áp dụng ngay: lượt đã dùng hôm nay vẫn tính, người đã dùng nhiều hơn mức mới hết lượt tới 00:00 */
const MAX08 = 100;
STATE.q8 = () => ({ d: '', er: '', l: [
  { k: 'plan', n: 'Lên lịch với AI', ic: 'sparkle', u: 'lượt', v: 5, d: 'Mỗi lần AI tạo phương án lịch trình, kể cả lên lịch lại.', all: 1284, out: 96, by: 'Thanh Tâm', at: '10/12' },
  { k: 'chat', n: 'Trợ lý La Cà', ic: 'chats-circle', u: 'câu', v: 30, d: 'Mỗi câu hỏi gửi La Cà, kể cả câu hỏi kèm ảnh.', all: 2310, out: 41, by: 'Minh Khoa', at: '02/12' },
  { k: 'scan', n: 'Quét hoá đơn', ic: 'receipt', u: 'lượt', v: 10, d: 'Mỗi ảnh hoá đơn AI đọc số tiền. Hết lượt thì ảnh vẫn đính kèm được, người dùng tự nhập số tiền.', all: 417, out: 3, by: 'Thanh Tâm', at: '28/11' },
] });
const num08 = n => n.toLocaleString('vi-VN');
const pct08 = x => x.all ? Math.round(x.out * 100 / x.all) : 0;

SCREEN.quota = S => shell(S, 'quota', `<header class="hd"><h1>Hạn mức AI</h1><p>Số lượt mỗi người dùng được dùng AI trong một ngày. Lượt tính lại lúc 00:00 giờ Việt Nam. AI lỗi thì không trừ lượt.</p></header>
<div class="g08">${S.q8.l.map(x => `<section class="card03 q08"><div class="top08"><span class="ic08">${I(x.ic)}</span><button type="button" class="btn tonal" aria-label="Sửa hạn mức ${x.n}" ${a('ask08', x.k)}>${I('pencil-simple')}Sửa</button></div><h2>${x.n}</h2><p class="foot">${x.d}</p>
<p class="big08"><b>${x.v}</b>${x.u} mỗi người mỗi ngày</p>
<p class="st08">Hôm qua <b>${num08(x.out)}</b> trong ${num08(x.all)} người dùng hết lượt <em>(${pct08(x)}%)</em></p>
<p class="ft08">${I('clock')}Sửa lần cuối ${x.at} · ${x.by}</p></section>`).join('')}</div>`);

OVER.ask08 = (S, k) => {
  const x = S.q8.l.find(y => y.k === k), er = S.q8.er;
  return `<section class="dlg" role="dialog" aria-label="Sửa hạn mức ${x.n}"><h2>Sửa hạn mức ${x.n}</h2>
<label class="fd06"><small>Số ${x.u} mỗi người mỗi ngày</small><span class="in08"><input class="in" data-f="q8" inputmode="numeric" maxlength="3" value="${esc(S.q8.d)}" ${er ? 'aria-invalid="true"' : ''}><em>${x.u}</em></span>${er ? `<span class="bad06">${I('warning-circle', 1)}${er}</span>` : `<span class="ht06">Từ 1 đến ${MAX08}. Hiện tại ${x.v} ${x.u}.</span>`}</label>
<p>Áp dụng ngay cho mọi người dùng. Lượt đã dùng hôm nay vẫn tính: ai đã dùng nhiều hơn mức mới thì hết lượt tới 00:00.</p>
<div class="row03"><button type="button" class="btn text" ${a('close')}>Huỷ</button><button type="button" class="btn primary" ${a('save08', k)}>Lưu</button></div></section>`;
};

Object.assign(ACT, {
  ask08(app, k) { const q = app.S.q8; q.d = String(q.l.find(y => y.k === k).v); q.er = ''; app.open('ask08', k); },
  save08(app, k, b) {
    const q = app.S.q8, x = q.l.find(y => y.k === k), s = (b?.closest('.dlg')?.querySelector('input')?.value ?? q.d).trim(), v = +s;
    q.d = s;
    q.er = !/^\d+$/.test(s) || v < 1 || v > MAX08 ? `Nhập số từ 1 đến ${MAX08}` : v === x.v ? `Hạn mức đang là ${v} ${x.u}` : '';
    if (q.er) return app.open('ask08', k);
    const old = { v: x.v, by: x.by, at: x.at };
    Object.assign(x, { v, by: 'Thanh Tâm', at: 'Hôm nay' });
    app.close(); app.draw();
    app.toast(`Đã đổi ${x.n} từ ${old.v} thành ${v} ${x.u} mỗi ngày`, () => Object.assign(x, old));
  },
});
MAN.push(['08', 'Hạn mức AI', 'quota', [
  ['', 'Hạn mức ba loại AI'],
  ['b', 'Sửa hạn mức lên lịch', app => ACT.ask08(app, 'plan')],
  ['c', 'Nhập số ngoài khoảng', app => { ACT.ask08(app, 'plan'); app.S.q8.d = '0'; ACT.save08(app, 'plan'); }],
  ['d', 'Đổi hạn mức xong', app => { ACT.ask08(app, 'plan'); app.S.q8.d = '8'; ACT.save08(app, 'plan'); }],
]]);
