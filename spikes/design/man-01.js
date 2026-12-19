/* RD-01 Trang chủ: kể một câu, AI lên lịch trình. Chuyến của bạn và bản nháp chỉ hiện khi có */
/* Mỗi ngày 5 lượt lên lịch bằng AI; huỷ hoặc AI lỗi thì không tính */
const MAX01 = 5;
STATE.home = () => ({ q: '', d: '', n: '', b: '', mine: true, left: MAX01 });
const PICK = { d: ['Mấy ngày', ['1 ngày', '2 ngày', '3 ngày', '4 ngày', '5 ngày', '1 tuần']], n: ['Mấy người', ['Một mình', '2 người', 'Nhóm bạn', 'Cả nhà']], b: ['Ngân sách', []] };
const IDEAS = [['Đà Lạt', '3 ngày, 2 người', 'dalat', 'Đà Lạt, thích cà phê và đi bộ', '3 ngày', '2 người'], ['Hội An', '2 ngày, một mình', 'hoianst', 'Hội An, đi chậm, ăn món địa phương', '2 ngày', 'Một mình'], ['Vũng Tàu', '2 ngày, cả nhà', 'vungtau', 'Vũng Tàu, có trẻ nhỏ, gần biển', '2 ngày', 'Cả nhà'], ['Huế', '3 ngày, nhóm bạn', 'hue', 'Huế, xem di tích và ăn vặt', '3 ngày', 'Nhóm bạn']];
const PLANS = ['t1', 's1', 's2'];
const sec = (t, body) => `<section><h2 class="sec">${t}</h2>${body}</section>`;
/* Chuyến vừa tạo nằm trên cùng; nhiều nhất hai dòng, còn lại xem ở Chuyến đi của tôi */
const rows01 = (S, own) => keys11(S).filter(k => !live11(S).includes(k) && !gone11(S.jobs[k])).reverse().slice(0, 2).filter(k => isNaN(k) !== !!own).map(k => jobRow(S.jobs[k], k)).join('');
SCREEN.home = S => {
  const h = S.home;
  return `<div class="scroll home" data-k="main"><header class="top"><svg class="way" viewBox="0 0 360 230" aria-hidden="true"><path d="M-10 196C60 150 96 214 168 176S236 60 372 84"/></svg>
<div class="me"><button type="button" ${a('go', 'me', 'Tài khoản')}>${ava('me')}<span>Chào ${esc(S.me36.n)}</span></button>${ib('bell', 'Thông báo', a('go', 'noti', 'Thông báo'))}</div><h1>Bạn muốn<br>đi đâu?</h1><button type="button" class="ask28" ${a('ask28')}>${LaCa.lc('vali', 'mc')}<span>Hỏi La Cà</span></button></header>
<div class="cmp">${h.left ? `<textarea rows="2" aria-label="Kể chuyến đi bạn muốn" placeholder="Ví dụ: Đà Lạt, thích cà phê">${esc(h.q)}</textarea>
<div class="pk">${Object.entries(PICK).map(([k, [t]]) => `<button type="button" class="${h[k] ? 'on' : ''}" aria-haspopup="dialog" ${a('pick', k)}>${k === 'b' && h.b ? money(h.b) : h[k] || t}</button>`).join('')}</div>
<button type="button" class="btn primary block send" ${h.q.trim() ? '' : 'disabled'} ${a('plan')}>${I('sparkle', 1)}Lên lịch với AI</button>` : `<div class="out28 o01" role="status">${mascot('sleep')}<span><b>Hết lượt lên lịch hôm nay</b>Ngày mai bạn lên lịch tiếp với AI. Bạn vẫn tự tạo chuyến và xếp lịch được.</span></div><button type="button" class="btn tonal block send" ${a('blank31')}>${I('plus')}Tự tạo chuyến</button>`}</div>
${keys11(S).length ? `<section>${head63('Chuyến của bạn', '', 'trips', 'Chuyến đi của tôi')}${rows01(S, 1)}${live11(S).map(k => now11(S, k)).join('')}${rows01(S, 0)}</section>` : ''}
${sec('Thử một ý tưởng', `<div class="rail" data-k="ideas">${IDEAS.map(([n, t, p], i) => `<button type="button" class="idea" ${IMG(p)} ${a('idea', i)}><span><b>${n}</b>${t}</span></button>`).join('')}</div>`)}
${sec('Lịch trình mọi người đã đi', `<div class="rail" data-k="plans">${PLANS.filter(id => ok10(S, id)).map(id => { const x = SH10[id], [d, k] = num10(x); return `<article class="plan"><button type="button" ${a('see10', id)}><i ${IMG(x.pics[0])}></i><b>${x.title}</b><span>${d} ngày · ${k} điểm dừng</span><span class="by">${ava(x.who[0], x.who[1])}${x.who[2]}</span></button><button type="button" class="btn tonal block" ${a('use10', id)}>Dùng lịch này</button></article>`; }).join('')}</div>`)}</div>${NAV(0)}`;
};
/* Đầu trang nền xanh thì giờ và pin màu trắng, cuộn qua thì đổi lại */
SCREEN.home.after = app => app.el.classList.toggle('blue', app.el.querySelector('.home').scrollTop < 190);
SCREEN.home.scroll = (app, e) => { if (e.matches('.home')) SCREEN.home.after(app); };
/* Ô số tiền ở sheet ngân sách dùng chung cách nhập với RD-31 và RD-57 */
SCREEN.home.input = (app, e) => {
  if (e.matches('.mn57')) return SCREEN.stop.input(app, e);
  app.S.home.q = e.value; app.el.querySelector('.send').disabled = !e.value.trim();
};
/* Ngân sách là số tiền cả chuyến (FL-04, Sang chốt 17/12); tuỳ ý theo FR-AI-16, bỏ trống thì hiện "chưa xác định" */
OVER.bud01 = S => form57('Ngân sách cả chuyến', 'Nhập tổng số tiền cho cả chuyến. Bỏ trống nếu bạn chưa biết.', cash(S.home.b) + `<div class="opt">${[1, 3, 5, 10, 20].map(n => `<button type="button" class="chip" ${a('cash01', n * 1e6)}>${n} triệu</button>`).join('')}</div>`, 'setb01', 'Xong');
OVER.pick = (S, k) => `<section class="osheet" role="dialog" aria-label="${PICK[k][0]}"><div class="sh"><b>${PICK[k][0]}</b>${ib('x', 'Đóng', a('close'))}</div><div class="opt">${PICK[k][1].map(v => `<button type="button" class="chip" aria-pressed="${S.home[k] === v}" ${a('pset', k, v)}>${v}</button>`).join('')}</div></section>`;
Object.assign(ACT, {
  pick(app, k) { if (k === 'b') { form(app, 'bud01'); app.el.querySelector('.f57 .primary').disabled = !app.S.home.b; } else app.open('pick', k); },
  cash01(app, n) { const e = app.el.querySelector('.mn57'); e.value = n; SCREEN.home.input(app, e); },
  setb01(app) { app.S.home.b = cash57(app); app.close(); app.draw(); },
  pset(app, k, v) { const h = app.S.home; h[k] = h[k] === v ? '' : v; app.close(); app.draw(); },
  idea(app, i) { [, , , app.S.home.q, app.S.home.d, app.S.home.n] = IDEAS[i]; app.draw(); app.el.querySelector('.home').scrollTo({ top: 0, behavior: 'smooth' }); },
});
const tap = (app, s) => app.el.querySelector(s).click();
MAN.push(['01', 'Trang chủ', 'home', [
  ['', 'Đã có chuyến đi'],
  ['s', 'Người mới, chưa có chuyến', app => { app.S.home.mine = false; app.draw(); }],
  ['t', 'Chọn số ngày', app => { ACT.idea(app, 0); tap(app, '[data-a*=pick]'); }],
  ['v', 'Nhập ngân sách', app => { ACT.idea(app, 0); ACT.pick(app, 'b'); ACT.cash01(app, 3e6); }],
  ['u', 'Hết lượt lên lịch hôm nay', app => { app.S.home.left = 0; app.draw(); }],
]]);
