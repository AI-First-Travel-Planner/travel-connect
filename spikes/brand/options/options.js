// Phương án logo, tên, navbar, chuyển động. Spike, không merge.
const $ = (s, r = document) => r.querySelector(s), $$ = (s, r = document) => [...r.querySelectorAll(s)];
const calm = matchMedia('(prefers-reduced-motion:reduce)');
const SPRING = getComputedStyle(document.documentElement).getPropertyValue('--spring').trim();

/* ---------- Logo: hình trong khung 100x100 ---------- */
const S = (d, c, w = 15, t = 0) => `<path class="draw" pathLength="1" style="--d:${t}" d="${d}" fill="none" stroke="${c}" stroke-width="${w}" stroke-linecap="round" stroke-linejoin="round"/>`;
const MARK = {
  veo: (m, a) => S('M18 42L41 76L70 33', m, 16) + `<circle class="pop" cx="82" cy="17" r="10" fill="${a}"/>`,
  re: (m, a) => S('M30 82V54A22 22 0 0 1 52 32H76', m, 16) + S('M62 14L80 32L62 50', a, 16, 450),
  nhe: (m, a, f) => `<g class="pop" style="--d:0"><path fill="${m}" d="M50 95C38 80 23 69 23 48V40H77V48C77 69 62 80 50 95Z"/></g><circle class="pop" style="--d:420" cx="40" cy="56" r="3.800" fill="${f}"/><circle class="pop" style="--d:480" cx="60" cy="56" r="3.800" fill="${f}"/>` + S('M41 65Q50 74 59 65', f, 4, 560) + `<g class="drop" style="transform-box:fill-box;transform-origin:center"><path fill="${a}" d="M50 7C58 23 72 34 91 40C95 41.500 94 47 89 47H11C6 47 5 41.500 9 40C28 34 42 23 50 7Z"/></g>`
};
/* Chữ tự vẽ bằng nét tròn đầu, cao chữ 40 đến 90 */
const L = {
  v: [42, x => `M${x} 40L${x + 21} 90L${x + 42} 40`], o: [50, x => `M${x} 65a25 25 0 1 0 50 0a25 25 0 1 0 -50 0`],
  e: [50, x => `M${x} 65H${x + 50}A25 25 0 1 0 ${x + 42.7} 82.700`], r: [25, x => `M${x} 90V40M${x} 65A25 25 0 0 1 ${x + 25} 40`],
  d: [60, x => `M${x} 65a25 25 0 1 0 50 0a25 25 0 1 0 -50 0M${x + 50} 90V12M${x + 28} 25H${x + 60}`], i: [0, x => `M${x} 90V40`],
  n: [50, x => `M${x} 90V40M${x} 65A25 25 0 0 1 ${x + 50} 65V90`], h: [50, x => `M${x} 90V12M${x} 65A25 25 0 0 1 ${x + 50} 65V90`], ' ': [8, () => ''],
  a: [50, x => `M${x} 65a25 25 0 1 0 50 0a25 25 0 1 0 -50 0M${x + 50} 90V40`], l: [0, x => `M${x} 90V12`],
  t: [28, x => `M${x + 11} 20V76A14 14 0 0 0 ${x + 25} 90H${x + 28}M${x} 40H${x + 28}`], c: [43, x => `M${x + 42.7} 47.300A25 25 0 1 0 ${x + 42.7} 82.700`]
};
const word = (txt, marks, m, a, cls = '', label = '') => {
  let x = 9, out = '', n = 0, pos = [];
  for (const c of txt) { const [w, f] = L[c]; if (f(x)) out += S(f(x), m, 15, 90 * n++); pos.push([x, w]); x += w + 25; }
  marks.forEach(([i, f]) => { const [px, w] = pos[i]; out += f(px + w / 2, a); });
  return `<svg class="${cls}" viewBox="0 -2 ${x - 16} 102" role="img" aria-label="${label}">${out}</svg>`;
};
const huyen = (c, a) => S(`M${c - 13} 9L${c + 7} 18`, a, 12, 420), sac = (c, a) => S(`M${c - 5} 18L${c + 14} 8`, a, 12, 620), nga = (c, a) => S(`M${c - 20} 17Q${c - 11} 5 ${c} 12T${c + 20} 8`, a, 11, 380), cham = (c, a) => `<circle class="pop" style="--d:420" cx="${c}" cy="17" r="8.500" fill="${a}"/>`;
const B = {
  tc: { name: 'Travel Connect', bg: '#0862D2', fg: '#fff', m: '#fff', a: '#FFC22E', f: '#0B2E5E', t: 'travel connect', mk: [], why: 'Tên đã chọn. Ghim bản đồ đội nón lá giữ nguyên, phần chữ vẽ lại.' },
  veo: { name: 'Vèo', bg: '#0862D2', fg: '#fff', m: '#fff', a: '#FFC22E', f: '#0B2E5E', t: 'veo', mk: [[1, huyen]], why: 'Vèo một cái là có lịch. Chữ V cũng là dấu tích: AI đề xuất, bạn chốt.' },
  re: { name: 'Rẽ', bg: '#FFC22E', fg: '#0B2E5E', m: '#0B2E5E', a: '#0862D2', f: '#0B2E5E', t: 're', mk: [[1, nga]], why: 'Rẽ vào nơi bạn thích. Chữ r là mũi tên rẽ phải trên biển chỉ đường.' },
  nhe: { name: 'Đi Nhé', bg: '#0B2E5E', fg: '#fff', m: '#fff', a: '#FFC22E', f: '#0B2E5E', t: 'di nhe', mk: [[1, cham], [5, sac]], why: 'Lời rủ, không phải lệnh. Ghim bản đồ đội nón lá thành nhân vật đồng hành.' }
};
const two = k => k === 'tc' ? `<span class="w2">${['travel', 'connect'].map(t => word(t, [], B.tc.m, B.tc.a, '', t)).join('')}</span>` : wm(k, 'w');
const mark = (k, o = {}) => { const b = B[k]; return `<svg class="${o.cls || ''}" viewBox="0 0 100 100" aria-hidden="true">${MARK[k === 'tc' ? 'nhe' : k](o.m || b.m, o.a || b.a, o.f || b.f)}</svg>`; };
const onWhite = k => k === 'nhe' || k === 'tc' ? { m: '#0862D2', a: '#FFC22E', f: '#fff' } : k === 're' ? { m: '#0862D2', a: '#FFC22E' } : { m: '#0862D2', a: '#FFC22E' };
const wm = (k, cls) => word(B[k].t, B[k].mk, B[k].m, B[k].a, cls, B[k].name);
const replay = el => { el.classList.remove('play'); void el.getBoundingClientRect(); el.classList.add('play'); };

/* ---------- Navbar ---------- */
const IC = {
  trip: '<g class="bag"><path class="handle" d="M9 8V5.500A1.500 1.500 0 0 1 10.500 4h3A1.500 1.500 0 0 1 15 5.500V8"/><rect class="f" x="3" y="8" width="18" height="12.500" rx="3.500"/></g>',
  feed: '<g class="p1"><circle class="f" cx="9" cy="8.500" r="3.300"/><path class="f" d="M3 19.500c0-3.300 2.700-5.300 6-5.300s6 2 6 5.300z"/></g><g class="p2"><path d="M15.800 5.400a3.300 3.300 0 0 1 0 6.200M18 14.700c1.900.7 3 2.400 3 4.800"/></g>',
  save: '<path class="mark f" d="M7.500 3.500h9A2 2 0 0 1 18.500 5.500V20.500L12 16.500L5.500 20.500V5.500A2 2 0 0 1 7.500 3.500z"/>',
  me: '<g class="head"><circle class="f" cx="12" cy="7.800" r="3.800"/></g><path class="body f" d="M4.500 20.500c0-4 3.300-6.300 7.500-6.300s7.500 2.300 7.500 6.300z"/>'
};
const TABS = [['trip', 'Chuyến đi'], ['feed', 'Cộng đồng'], ['ai', 'Tạo với AI'], ['save', 'Đã lưu'], ['me', 'Tài khoản']];
const NAV = { n1: ['Đảo nổi', 'Thanh nổi bo tròn, nền xanh trượt theo mục đang chọn. Đủ nhãn.'], n2: ['Ôm nút', 'Thanh lượn cong ôm nút AI nổi lên trên. Vạch vàng chạy theo. Đủ nhãn.'], n3: ['Bung nhãn', 'Thanh tối gọn nhất. Chỉ mục đang chọn hiện nhãn, nên người mới khó đoán hơn.'] };
const navHTML = (n, k) => {
  const c = n === 'n3' ? { m: '#0B2E5E', a: '#0862D2', f: '#FFC22E' } : { m: '#fff', a: '#FFC22E', f: '#0862D2' };
  return `<nav class="nav ${n}" style="--i:0" aria-label="${NAV[n][0]}">${n === 'n2' ? '<span class="bg"><i></i><svg viewBox="0 0 120 84"><path d="M0 0C16 0 20 5 24 15C30 32 43 41 60 41C77 41 90 32 96 15C100 5 104 0 120 0V84H0Z"/></svg><i></i></span>' : ''}<span class="ind"></span>${TABS.map(([id, t], i) => id === 'ai'
    ? `<button type="button" class="ai" data-i="${i}" aria-label="${t}"><span class="orb">${mark(k, c)}</span>${n === 'n2' ? t : ''}</button>`
    : `<button type="button" data-i="${i}" ${n === 'n3' ? `aria-label="${t}"` : ''} ${i ? '' : 'aria-current="page"'}><svg class="ic" viewBox="0 0 24 24" aria-hidden="true">${IC[id]}</svg>${n === 'n3' ? `<b>${t}</b>` : t}</button>`).join('')}</nav>`;
};
const setTab = (nav, i) => {
  nav.style.setProperty('--i', i); $('.ind', nav).style.opacity = i === 2 ? 0 : 1;
  $$('button', nav).forEach((b, j) => { b.classList.remove('go'); if (j === i) { b.setAttribute('aria-current', 'page'); void b.offsetWidth; b.classList.add('go'); if (i === 2) replay($('.orb', b)); } else b.removeAttribute('aria-current'); });
};

/* ---------- Màn trong điện thoại ---------- */
const img = n => `background-image:url(../../mockups/photos/${n}.jpg)`;
const soon = (ic, h, p) => `<div class="empty"><svg viewBox="0 0 24 24" aria-hidden="true">${IC[ic]}</svg><h3>${h}</h3><p>${p}</p></div>`;
const VIEW = [
  () => `<h3>Chuyến đi của bạn</h3><button type="button" class="trip" data-open="vungtau|Vũng Tàu cuối tuần"><i style="${img('vungtau')}"></i><div><b>Vũng Tàu cuối tuần</b><span>T6, 18/12/2026 đến CN, 20/12/2026</span></div></button><button type="button" class="trip" data-open="danang|Đà Nẵng"><i style="${img('danang')}"></i><div><b>Đà Nẵng</b><span>Chưa chọn phương án</span></div></button>`,
  () => soon('feed', 'Cộng đồng sắp mở', 'Nơi xem lịch trình người khác chia sẻ. Có ở bản sau.'),
  () => `<h3>Bạn muốn đi đâu?</h3><div class="ask">Vũng Tàu, 3 ngày, 2 người, 5.000.000 đ</div><div class="chips">${['Biển', 'Ẩm thực', 'Lịch sử', 'Thiên nhiên'].map((c, i) => `<button type="button" aria-pressed="${i < 2}">${c}</button>`).join('')}</div><button type="button" class="btn" data-gen>Tạo lịch trình</button>`,
  () => soon('save', 'Chưa lưu nơi nào', 'Lưu địa điểm bạn thích để đưa vào chuyến sau. Có ở bản sau.'),
  () => '<h3>Tài khoản</h3><div class="list"><div>Thông báo</div><div>Điều khoản và chính sách</div><div>Thông tin ứng dụng</div><div>Đăng xuất</div></div>'
];
const GEN = () => `<div class="gen"><svg viewBox="0 0 320 150" aria-hidden="true"><path class="draw" pathLength="1" d="M20 120C70 30 110 140 160 80S250 10 300 50" fill="none" stroke="#0862D2" stroke-width="6" stroke-linecap="round"/>${[[20, 120, 0], [92, 88, 500], [160, 80, 950], [232, 35, 1400]].map(([x, y, d]) => `<circle class="pop" style="--d:${d}" cx="${x}" cy="${y}" r="9" fill="#fff" stroke="#0862D2" stroke-width="5"/>`).join('')}<circle class="pop" style="--d:1900" cx="300" cy="50" r="15" fill="#FFC22E"/></svg><h3>AI đang xếp lịch trình</h3><p>Đang chọn nơi hợp với bạn</p></div>`;
const PLANS = () => `<h3>Chọn một phương án</h3><div class="plans">${[['Tiết kiệm', '2.850.000 đ', 'Ưu tiên quán bình dân và điểm miễn phí'], ['Vừa', '3.900.000 đ', 'Gần biển, ít di chuyển'], ['Thoải mái', '4.760.000 đ', 'Nơi ở sát biển, lịch thưa hơn']].map(([a, b, c], i) => `<button type="button" class="plan" aria-pressed="false" style="--n:${i}"><svg aria-hidden="true"><rect class="da" x="1" y="1" width="99.400%" height="98%" rx="23"/><rect class="so" pathLength="1" x="1.500" y="1.500" width="99%" height="97%" rx="23"/></svg><span>${a}</span><b>${b}</b><span>${c}</span></button>`).join('')}</div><button type="button" class="btn" data-use hidden>Dùng phương án này</button>`;

const st = { logo: 'tc', nav: 'n2', tab: 0 }; let timer;
const phone = $('#phone');
const swap = (html, dir) => {
  const old = $('.view', phone), v = document.createElement('div'); v.className = 'view'; v.innerHTML = html; phone.prepend(v);
  if (!old) return; if (calm.matches) return old.remove();
  v.animate([{ opacity: 0, transform: `translateX(${dir * 56}px)` }, { opacity: 1, transform: 'none' }], { duration: 420, easing: 'cubic-bezier(.2,.9,.25,1)' });
  old.style.pointerEvents = 'none'; old.animate([{ opacity: 1 }, { opacity: 0, transform: `translateX(${dir * -36}px)` }], { duration: 180, easing: 'ease-in', fill: 'forwards' }).onfinish = () => old.remove();
};
const go = i => { if (i === st.tab && i !== 2) { setTab($('.nav', phone), i); return; } clearTimeout(timer); const d = Math.sign(i - st.tab) || 1; st.tab = i; setTab($('.nav', phone), i); swap(VIEW[i](), d); };
const splash = () => {
  clearTimeout(timer); $('.detail', phone)?.remove(); st.tab = 0; const b = B[st.logo];
  phone.innerHTML = `<div class="view">${VIEW[0]()}</div>${navHTML(st.nav, st.logo)}<div class="splash play" style="--bg:${b.bg}">${mark(st.logo, { cls: 'm' })}${two(st.logo)}</div>`;
  const s = $('.splash', phone);
  timer = setTimeout(() => { if (calm.matches) return s.remove(); s.animate([{ clipPath: 'circle(130% at 50% 45%)' }, { clipPath: 'circle(0% at 50% 94%)' }], { duration: 620, easing: 'cubic-bezier(.6,0,.2,1)', fill: 'forwards' }).onfinish = () => s.remove(); }, 1700);
};
const open = c => {
  const [p, t] = c.dataset.open.split('|'), r = c.getBoundingClientRect(), f = phone.getBoundingClientRect(), d = document.createElement('div');
  d.className = 'detail'; d.innerHTML = `<div class="hero" style="${img(p)}"></div><button type="button" class="back" aria-label="Quay lại"><svg width="24" viewBox="0 0 24 24"><path d="M20 11H7.830l5.590-5.590L12 4l-8 8 8 8 1.410-1.410L7.830 13H20v-2z"/></svg></button><div class="in"><h3>${t}</h3><ol class="stops">${[['08:00', 'Quán bánh khọt'], ['09:30', 'Hải đăng'], ['15:30', 'Đi dạo biển']].map(([h, n], i) => `<li style="--n:${i}"><i>${i + 1}</i><div><b>${n}</b><span>${h}</span></div></li>`).join('')}</ol></div>`;
  const from = `inset(${Math.max(0, r.top - f.top - 8)}px ${f.right - r.right - 8}px ${Math.max(0, f.bottom - r.bottom - 8)}px ${r.left - f.left - 8}px round 24px)`;
  phone.append(d); $('.back', d).focus({ preventScroll: true });
  const run = rev => d.animate([{ clipPath: from, opacity: rev ? 0 : 1 }, { clipPath: 'inset(0px 0px 0px 0px round 40px)', opacity: 1 }], { duration: rev ? 320 : 520, easing: 'cubic-bezier(.2,.9,.25,1)', direction: rev ? 'reverse' : 'normal', fill: 'both' });
  if (!calm.matches) run(false);
  $('.back', d).onclick = () => { if (calm.matches) d.remove(); else run(true).onfinish = () => d.remove(); c.focus({ preventScroll: true }); };
};
phone.addEventListener('click', e => {
  const b = e.target.closest('button'); if (!b) return;
  if (b.closest('.nav')) return go(+b.dataset.i);
  if (b.dataset.open) return open(b);
  if (b.closest('.chips')) return b.setAttribute('aria-pressed', b.getAttribute('aria-pressed') !== 'true');
  if ('gen' in b.dataset) { swap(GEN(), 1); timer = setTimeout(() => swap(PLANS(), 1), calm.matches ? 600 : 2900); return; }
  if (b.classList.contains('plan')) { b.parentElement.classList.add('has'); $$('.plan', b.parentElement).forEach(p => p.setAttribute('aria-pressed', p === b)); $('[data-use]', phone).hidden = false; return; }
  if ('use' in b.dataset) go(0);
});

/* ---------- Trang chọn ---------- */
const now = () => { $('#now').textContent = `${B[st.logo].name} với thanh ${NAV[st.nav][0]}`; $$('.logo').forEach(x => x.setAttribute('aria-checked', x.dataset.k === st.logo)); $$('.navpick').forEach(x => x.setAttribute('aria-checked', x.dataset.n === st.nav)); };
const drawNavs = () => { $('#navs').innerHTML = Object.entries(NAV).map(([n, [t, d]]) => `<div class="navwrap"><div class="stage">${navHTML(n, st.logo)}</div><button type="button" role="radio" class="navpick" data-n="${n}"><b>${t}</b><span>${d}</span><span class="tick">Đang xem</span></button></div>`).join(''); };
$('#logos').innerHTML = Object.entries(B).map(([k, b]) => `<button type="button" role="radio" class="logo play" data-k="${k}" style="--bg:${b.bg};--fg:${b.fg}">${mark(k, { cls: 'big' })}<span class="tx">${wm(k, 'wm')}<p>${b.why}</p></span><span class="icon">${mark(k, onWhite(k))}</span><span class="tick">Đang xem</span></button>`).join('');
$('#logos').onclick = e => { const b = e.target.closest('.logo'); if (!b) return; st.logo = b.dataset.k; replay(b); drawNavs(); now(); splash(); };
$('#navs').onclick = e => { const b = e.target.closest('.navpick'); if (b) { st.nav = b.dataset.n; now(); const n = $('.nav', phone); n.outerHTML = navHTML(st.nav, st.logo); setTab($('.nav', phone), st.tab); return; } const t = e.target.closest('.nav button'); if (t) setTab(t.closest('.nav'), +t.dataset.i); };
if (location.hash === '#chon') document.body.classList.add('only');
$('#again').onclick = splash;
drawNavs(); now(); splash();
