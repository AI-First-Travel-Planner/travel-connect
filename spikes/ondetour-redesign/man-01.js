/* RD-01 Trang chủ: kể một câu, AI lên lịch trình. Chuyến của bạn và bản nháp chỉ hiện khi có */
STATE.home = () => ({ q: '', d: '', n: '', b: '', mine: true });
const PICK = { d: ['Mấy ngày', ['1 ngày', '2 ngày', '3 ngày', '4 ngày', '5 ngày', '1 tuần']], n: ['Mấy người', ['Một mình', '2 người', 'Nhóm bạn', 'Cả nhà']], b: ['Ngân sách', ['Tiết kiệm', 'Vừa phải', 'Thoải mái']] };
const IDEAS = [['Đà Lạt', '3 ngày, 2 người', 'dalat', 'Đà Lạt, thích cà phê và đi bộ', '3 ngày', '2 người'], ['Hội An', '2 ngày, một mình', 'hoianst', 'Hội An, đi chậm, ăn món địa phương', '2 ngày', 'Một mình'], ['Vũng Tàu', '2 ngày, cả nhà', 'vungtau', 'Vũng Tàu, có trẻ nhỏ, gần biển', '2 ngày', 'Cả nhà'], ['Huế', '3 ngày, nhóm bạn', 'hue', 'Huế, xem di tích và ăn vặt', '3 ngày', 'Nhóm bạn']];
const PLANS = [['Đà Nẵng, Hội An', '3 ngày · 21 điểm dừng', 'mykhe', 'MA', 'b', 'Minh Anh'], ['Nha Trang nghỉ biển', '4 ngày · 16 điểm dừng', 'nhatrang', 'QH', 'a', 'Quốc Huy'], ['Hà Nội cuối tuần', '2 ngày · 12 điểm dừng', 'hanoi', 'TH', 'c', 'Thu Hà']];
const sec = (t, body) => `<section><h2 class="sec">${t}</h2>${body}</section>`;
SCREEN.home = S => {
  const h = S.home;
  return `<div class="scroll home" data-k="main"><header class="top"><svg class="way" viewBox="0 0 360 230" aria-hidden="true"><path d="M-10 196C60 150 96 214 168 176S236 60 372 84"/></svg>
<div class="me"><button type="button" ${a('go', 'me', 'Tài khoản')}>${ava('me')}<span>Chào Hoài An</span></button>${ib('bell', 'Thông báo', a('go', 'noti', 'Thông báo'))}</div><h1>Bạn muốn<br>đi đâu?</h1>${mascot('hi', 'still inv')}</header>
<div class="cmp"><textarea rows="2" aria-label="Kể chuyến đi bạn muốn" placeholder="Ví dụ: Đà Lạt, thích cà phê">${esc(h.q)}</textarea>
<div class="pk">${Object.entries(PICK).map(([k, [t]]) => `<button type="button" class="${h[k] ? 'on' : ''}" aria-haspopup="dialog" ${a('pick', k)}>${h[k] || t}</button>`).join('')}</div>
<button type="button" class="btn primary block send" ${h.q.trim() ? '' : 'disabled'} ${a('plan')}>${I('sparkle', 1)}Lên lịch với AI</button></div>
${h.mine || S.jobs.length ? sec('Chuyến của bạn', S.jobs.map(jobRow).reverse().join('') + (h.mine ? `<button type="button" class="tk" ${a('go', 'trip', 'Chuyến đi Đà Nẵng')}><span class="im" ${IMG('danang')}></span><span class="bd"><em>Ngày 2/3</em><b>Đà Nẵng</b>14:00 Bảo tàng Chăm</span></button>
<button type="button" class="mini" ${a('go', 'draft', 'Bản nháp Huế')}><i ${IMG('hue')}></i><span><b>Huế, 3 ngày</b>Bản nháp, có 2 phương án</span>${I('caret-right')}</button>` : '')) : ''}
${sec('Thử một ý tưởng', `<div class="rail" data-k="ideas">${IDEAS.map(([n, t, p], i) => `<button type="button" class="idea" ${IMG(p)} ${a('idea', i)}><span><b>${n}</b>${t}</span></button>`).join('')}</div>`)}
${sec('Lịch trình mọi người đã đi', `<div class="rail" data-k="plans">${PLANS.map(([n, t, p, w, c, who]) => `<article class="plan"><button type="button" ${a('go', 'shared', 'Lịch trình ' + n)}><i ${IMG(p)}></i><b>${n}</b><span>${t}</span><span class="by">${ava(w, c)}${who}</span></button><button type="button" class="btn tonal block" ${a('go', 'use', 'Chỉnh lịch với AI')}>Dùng lịch này</button></article>`).join('')}</div>`)}</div>${NAV(0)}`;
};
/* Đầu trang nền xanh thì giờ và pin màu trắng, cuộn qua thì đổi lại */
SCREEN.home.after = app => app.el.classList.toggle('blue', app.el.querySelector('.home').scrollTop < 190);
SCREEN.home.scroll = (app, e) => { if (e.matches('.home')) SCREEN.home.after(app); };
SCREEN.home.input = (app, e) => { app.S.home.q = e.value; app.el.querySelector('.send').disabled = !e.value.trim(); };
OVER.pick = (S, k) => `<section class="osheet" role="dialog" aria-label="${PICK[k][0]}"><div class="sh"><b>${PICK[k][0]}</b>${ib('x', 'Đóng', a('close'))}</div><div class="opt">${PICK[k][1].map(v => `<button type="button" class="chip" aria-pressed="${S.home[k] === v}" ${a('pset', k, v)}>${v}</button>`).join('')}</div></section>`;
Object.assign(ACT, {
  pick(app, k) { app.open('pick', k); },
  pset(app, k, v) { const h = app.S.home; h[k] = h[k] === v ? '' : v; app.close(); app.draw(); },
  idea(app, i) { [, , , app.S.home.q, app.S.home.d, app.S.home.n] = IDEAS[i]; app.draw(); app.el.querySelector('.home').scrollTo({ top: 0, behavior: 'smooth' }); },
});
const tap = (app, s) => app.el.querySelector(s).click();
MAN.push(['01', 'Trang chủ', 'home', [
  ['', 'Đã có chuyến đi'],
  ['s', 'Người mới, chưa có chuyến', app => { app.S.home.mine = false; app.draw(); }],
  ['t', 'Chọn số ngày', app => { ACT.idea(app, 0); tap(app, '[data-a*=pick]'); }],
]]);
