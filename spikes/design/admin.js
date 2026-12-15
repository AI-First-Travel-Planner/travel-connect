/* Bộ chạy của trang quản trị (workspace AD, web máy tính). Giống bộ chạy app: mỗi khung là một trang riêng, dữ liệu minh hoạ nằm trong bộ nhớ. Thêm ?man=02b để chỉ mở một khung */
const I = (n, w = 0, c = '') => { if (!PH[n]) throw new Error('Thiếu biểu tượng ' + n); return `<svg class="i ${c}" viewBox="0 0 256 256" fill="currentColor" aria-hidden="true">${PH[n][w]}</svg>`; };
const a = (...x) => `data-a='${JSON.stringify(x)}'`;
const ib = (n, label, act, c = '') => `<button type="button" class="iconbtn ${c}" aria-label="${label}" ${act}>${I(n)}</button>`;
const esc = t => String(t).replace(/[&<>"]/g, c => `&#${c.charCodeAt(0)};`);
const SCREEN = {}, OVER = {}, STATE = {}, MAN = [];

/* Menu bên trái: [màn, tên, biểu tượng]. Màn chưa vẽ thì bấm sẽ báo */
const MENU = [['reports', 'Báo cáo', 'flag'], ['locked', 'Tài khoản bị khoá', 'lock-simple'], ['places', 'Đóng góp địa điểm', 'map-pin-plus'], ['tours', 'Tour', 'ticket'], ['events', 'Sự kiện', 'confetti'], ['quota', 'Hạn mức AI', 'sparkle'], ['feedback', 'Góp ý và báo lỗi', 'chat-text'], ['audit', 'Nhật ký thao tác', 'list-bullets']];
STATE.me = () => ({ n: 'Thanh Tâm', m: 'tam@example.com' });
const shell = (S, on, body) => `<div class="ad"><aside><div class="brand"><i class="lg">${LaCa.dau('chibi')}</i><span><b>Travel Connect</b>Operation Portal</span></div><nav aria-label="Operation Portal">${MENU.map(([n, t, ic]) => `<button type="button" ${n === on ? 'aria-current="page"' : ''} ${a('go', n, t)}>${I(ic, n === on ? 1 : 0)}<span>${t}</span>${n === 'reports' && S.rep?.l.some(x => !x.done) ? `<em>${S.rep.l.filter(x => !x.done).length}</em>` : ''}</button>`).join('')}</nav><div class="who"><span class="av">${S.me.n.split(' ').map(w => w[0]).join('')}</span><span><b>${S.me.n}</b>${S.me.m}</span>${ib('sign-out', 'Đăng xuất', a('out'))}</div></aside><section class="main">${body}</section></div>`;

const ACT = {
  go(app, n, t) { if (!SCREEN[n]) return app.toast(`${t}: màn này chưa vẽ`); app.stack = [{ n }]; app.draw(); },
  open(app, n, t, s) { if (!SCREEN[n]) return app.toast(`${t}: màn này chưa vẽ`); app.stack.push({ n, s }); app.draw(); },
  back(app) { if (app.stack.length > 1) app.stack.pop(); app.draw(); },
  close(app) { app.close(); },
  out(app) { app.stack = [{ n: 'login' }]; app.S.au = STATE.au(); app.draw(); },
  undo(app) { app.undo?.(); app.clear(); app.draw(); },
};

function App(el, first) {
  const app = { el, S: {}, stack: [{ n: first }], over: null, quiet: true };
  for (const k in STATE) app.S[k] = STATE[k]();
  el.innerHTML = '<div class="lay"></div><div class="lov"></div><div class="lto" role="status"></div>';
  const [lay, lov, lto] = el.children;
  let timer;
  app.top = () => app.stack.at(-1);
  app.draw = () => { lay.innerHTML = SCREEN[app.top().n](app.S, app.top().s); SCREEN[app.top().n].after?.(app); };
  app.open = (n, p) => { app.over = { n }; lov.innerHTML = `<div class="scrim" ${a('close')}></div>` + OVER[n](app.S, p); lay.inert = true; if (!app.quiet) lov.querySelector('button')?.focus(); };
  app.close = () => { if (!app.over) return; app.over = null; lov.innerHTML = ''; lay.inert = false; };
  app.toast = (t, undo) => {
    clearTimeout(timer); app.undo = undo;
    lto.innerHTML = `<div class="snackbar"><span>${t}</span>${undo ? `<button type="button" ${a('undo')}>Hoàn tác</button>` : ''}</div>`;
    timer = setTimeout(() => { lto.innerHTML = ''; }, undo ? 5000 : 2800);
  };
  app.clear = () => { clearTimeout(timer); lto.innerHTML = ''; };
  el.addEventListener('click', e => { const b = e.target.closest('[data-a]'); if (!b) return; const [f, ...x] = JSON.parse(b.dataset.a); ACT[f](app, ...x, b); });
  el.addEventListener('input', e => SCREEN[app.top().n].input?.(app, e.target));
  el.addEventListener('keydown', e => { if (e.key === 'Escape') app.close(); if (e.key === 'Enter' && e.target.matches('tr[data-a]')) e.target.click(); });
  app.draw();
  return app;
}

/* MAN: [mã, tên màn, màn đầu, [[hậu tố, trạng thái, hàm]]]. Bảng khung thu nhỏ một nửa; mở một khung thì đúng cỡ 1440 × 900 */
const start = () => document.fonts.ready.then(() => {
  const only = new URLSearchParams(location.search).get('man'), board = document.getElementById('board');
  const shots = MAN.flatMap(([c, n, s, l]) => l.map(([x, t, f]) => ({ c: c + x, n, s, t, f })));
  const run = (el, { s, f }) => { const app = App(el, s); f?.(app); app.quiet = false; return app; };
  const one = shots.find(s => s.c === only);
  if (one) { document.body.className = 'solo'; board.innerHTML = '<div class="view"></div>'; run(board.firstChild, one); return; }
  board.innerHTML = `<header class="top"><h1>Operation Portal</h1><p>Web máy tính, 1440 × 900. Chạm mã khung để mở đúng cỡ.</p></header>` + MAN.map(([c, n, , l]) => `<section class="man" id="ad-${c}"><h2><small>AD-${c}</small>${n}</h2><div>${l.map(([x, t]) => `<figure id="AD-${c}${x}"><figcaption><a href="?man=${c}${x}">AD-${c}${x}</a>${t}</figcaption><div class="fit"><div class="view"></div></div></figure>`).join('')}</div></section>`).join('');
  shots.forEach(s => run(document.querySelector(`#AD-${s.c} .view`), s));
  const to = location.hash && document.getElementById(location.hash.slice(1));
  if (to) to.scrollIntoView(); else scrollTo(0, 0);
});
