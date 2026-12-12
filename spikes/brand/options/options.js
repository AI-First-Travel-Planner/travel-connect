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
const IC = { home: 'home', find: 'explore', trip: 'luggage', me: 'person' };
const TABS = [['home', 'Trang chủ'], ['find', 'Khám phá'], ['ai', 'Tạo với AI'], ['trip', 'Hành trình'], ['me', 'Tài khoản']];
const NAV = { n1: ['Đảo nổi', 'Thanh nổi bo tròn, nền xanh trượt theo mục đang chọn. Đủ nhãn.'], n2: ['Ôm nút', 'Thanh lượn cong ôm nút AI nổi lên trên. Nền xanh nhạt trượt theo mục đang chọn. Nút AI không có chữ.'], n3: ['Bung nhãn', 'Thanh tối gọn nhất. Chỉ mục đang chọn hiện nhãn, nên người mới khó đoán hơn.'] };
const navHTML = (n, k) => {
  const c = n === 'n3' ? { m: '#0B2E5E', a: '#0862D2', f: '#FFC22E' } : { m: '#fff', a: '#FFC22E', f: '#0862D2' };
  return `<nav class="nav ${n}" style="--i:0" aria-label="${NAV[n][0]}">${n === 'n2' ? '<span class="bg"><i></i><svg viewBox="0 0 120 84"><path d="M0 0H11.16A12 12 0 0 1 23.12 11.02A37 37 0 0 0 96.88 11.02A12 12 0 0 1 108.84 0H120V84H0Z"/></svg><i></i></span>' : ''}<span class="ind"></span>${TABS.map(([id, t], i) => id === 'ai'
    ? `<button type="button" class="ai" data-i="${i}" aria-label="${t}"><span class="orb">${k === 'tc' ? mascot('hi', n === 'n3' ? 'still' : 'inv still') : mark(k, c)}</span></button>`
    : `<button type="button" data-i="${i}" ${n === 'n3' ? `aria-label="${t}"` : ''} ${i ? '' : 'aria-current="page"'}>${navIcon(IC[id])}${n === 'n3' ? `<b>${t}</b>` : t}</button>`).join('')}</nav>`;
};
const setTab = (nav, i) => {
  nav.style.setProperty('--i', i); $('.ind', nav).style.opacity = i === 2 ? 0 : 1;
  $$('button', nav).forEach((b, j) => { b.classList.remove('go'); if (j === i) { b.setAttribute('aria-current', 'page'); void b.offsetWidth; b.classList.add('go'); if (i === 2) { replay($('.orb', b)); const mc = $('.mc', b); if (mc) replayMascot(mc); } } else b.removeAttribute('aria-current'); });
};

/* ---------- Màn trong điện thoại ---------- */
const img = n => `background-image:url(../../mockups/photos/${n}.jpg)`;
const PLACES = [['Tham quan', 'landscape', 'Hải đăng Vũng Tàu', 'Ngắm toàn cảnh từ núi Nhỏ'], ['Tham quan', 'sun', 'Bãi Trước', 'Đi dạo và ngắm hoàng hôn'], ['Ăn uống', 'restaurant', 'Quán bánh khọt', 'Bữa sáng, món địa phương'], ['Lưu trú', 'hotel', 'Khách sạn gần Bãi Sau', 'Đi bộ ra biển']];
const VIEW = [
  () => `<p class="hi">Xin chào Minh Anh</p><h3>Còn 6 ngày nữa lên đường</h3><button type="button" class="trip" data-open="vungtau|Vũng Tàu cuối tuần"><i style="${img('vungtau')}"></i><div><b>Vũng Tàu cuối tuần</b><span>T6, 18/12/2026 đến CN, 20/12/2026</span></div></button><h4>Ngày 1 bắt đầu với</h4><div class="list"><div class="pl">${icon('restaurant', 'd', 'duo')}<span><b>Quán bánh khọt</b>08:00, bữa sáng</span></div></div>`,
  () => `<h3>Khám phá Vũng Tàu</h3><div class="chips one">${['Tất cả', 'Tham quan', 'Ăn uống', 'Lưu trú'].map((c, i) => `<button type="button" data-f="${i ? c : ''}" aria-pressed="${!i}">${c}</button>`).join('')}</div><div class="list">${PLACES.map(([g, i, n, d]) => `<div class="pl" data-g="${g}">${icon(i, 'd', 'duo')}<span><b>${n}</b>${d}</span></div>`).join('')}</div><h4>Sắp mở</h4><p class="soon">Hà Tiên, Nha Trang, TP.HCM, Đà Nẵng, Huế</p>`,
  () => `<h3>Bạn muốn đi đâu?</h3><div class="ask">Vũng Tàu, 2 người, 5.000.000 đ</div><div data-dates></div><div class="chips">${['Biển', 'Ẩm thực', 'Lịch sử', 'Thiên nhiên'].map((c, i) => `<button type="button" aria-pressed="${i < 2}">${c}</button>`).join('')}</div><button type="button" class="btn" data-gen>Tạo lịch trình</button>`,
  () => `<h3>Hành trình của bạn</h3><button type="button" class="trip" data-open="vungtau|Vũng Tàu cuối tuần"><i style="${img('vungtau')}"></i><div><b>Vũng Tàu cuối tuần</b><span>T6, 18/12/2026 đến CN, 20/12/2026</span></div></button><button type="button" class="trip" data-plans><div><b>Vũng Tàu cùng gia đình</b><span>Chưa chọn phương án</span></div></button>`,
  () => '<h3>Tài khoản</h3><div class="list"><div>Thông tin ứng dụng</div><div>Đăng xuất</div></div>'
];
const GEN = () => `<div class="gen"><svg viewBox="0 0 320 150" aria-hidden="true"><path d="M20 120C70 30 110 140 160 80S250 10 300 50" fill="none" stroke="#0862D2" stroke-width="4" stroke-linecap="round" stroke-dasharray="1 10"/>${[[20, 120, 0], [92, 88, 500], [160, 80, 950], [232, 35, 1400]].map(([x, y, d]) => `<circle class="pop" style="--d:${d}" cx="${x}" cy="${y}" r="9" fill="#fff" stroke="#0862D2" stroke-width="5"/>`).join('')}<circle class="pop" style="--d:1800" cx="300" cy="50" r="9" fill="#FFC22E"/><g class="walker">${mascot('think', '', 'x="-32" y="-61" width="64" height="64"')}</g></svg><h3>AI đang xếp lịch trình</h3><p>Bạn có thể rời màn này, lịch vẫn được tạo tiếp.</p></div>`;
const PLANS = () => `<h3>Chọn một phương án</h3><div class="plans">${[['Tiết kiệm', '2.850.000 đ', 'Ưu tiên quán bình dân và điểm miễn phí'], ['Vừa', '3.900.000 đ', 'Gần biển, ít di chuyển'], ['Thoải mái', '4.760.000 đ', 'Nơi ở sát biển, lịch thưa hơn']].map(([a, b, c], i) => `<button type="button" class="plan" aria-pressed="false" style="--n:${i}"><svg aria-hidden="true"><rect class="da" x="1" y="1" width="99.400%" height="98%" rx="23"/><rect class="so" pathLength="1" x="1.500" y="1.500" width="99%" height="97%" rx="23"/></svg><span>${a}</span><b>${b}</b><span>${c}</span></button>`).join('')}</div><button type="button" class="btn" data-use hidden>Dùng phương án này</button>`;

const DONE = () => `<div class="done"><div class="who">${cheer()}${mascot('happy')}</div><h3>Lịch trình đã sẵn sàng</h3><button type="button" class="btn" data-home>Xem chuyến đi</button></div>`;

const st = { logo: 'tc', nav: 'n2', tab: 0 }; let timer, dates;
const phone = $('#phone');
const swap = (html, dir) => {
  const old = $('.view', phone), v = document.createElement('div'); v.className = 'view'; v.innerHTML = html; phone.prepend(v); const dt = $('[data-dates]', v); dates = dt && mountDates(dt, { host: phone });
  if (!old) return; if (calm.matches) return old.remove();
  v.animate([{ opacity: 0, transform: `translateX(${dir * 24}px)` }, { opacity: 1, transform: 'none' }], { duration: 220, easing: 'cubic-bezier(.2,.9,.25,1)' });
  old.style.pointerEvents = 'none'; old.animate([{ opacity: 1 }, { opacity: 0, transform: `translateX(${dir * -16}px)` }], { duration: 120, easing: 'ease-in', fill: 'forwards' }).onfinish = () => old.remove();
};
const go = i => { if (i === st.tab && i !== 2 && !$('.gen,.plans,.done', phone)) { setTab($('.nav', phone), i); return; } clearTimeout(timer); $('.dr-sheet', phone)?.remove(); const d = Math.sign(i - st.tab) || 1; st.tab = i; setTab($('.nav', phone), i); swap(VIEW[i](), d); };
const splash = () => {
  clearTimeout(timer); $('.detail', phone)?.remove(); st.tab = 0; const b = B[st.logo];
  phone.innerHTML = `<div class="view">${VIEW[0]()}</div>${navHTML(st.nav, st.logo)}<div class="splash play" style="--bg:${b.bg}">${st.logo === 'tc' ? mascot('hi', 'inv') : mark(st.logo, { cls: 'm' })}${two(st.logo)}</div>`;
  const s = $('.splash', phone);
  const bye = () => { clearTimeout(timer); if (s.dataset.bye) return; s.dataset.bye = 1; if (calm.matches) return s.remove(); s.animate([{ clipPath: 'circle(130% at 50% 45%)' }, { clipPath: 'circle(0% at 50% 94%)' }], { duration: 380, easing: 'cubic-bezier(.5,0,.2,1)', fill: 'forwards' }).onfinish = () => s.remove(); };
  s.onclick = bye; timer = setTimeout(bye, 1150);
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
  if ('plans' in b.dataset) return swap(PLANS(), 1);
  if ('f' in b.dataset) { $$('.one button', phone).forEach(x => x.setAttribute('aria-pressed', x === b)); $$('[data-g]', phone).forEach(x => { x.hidden = !!b.dataset.f && x.dataset.g !== b.dataset.f; }); return; }
  if (b.closest('.chips')) return b.setAttribute('aria-pressed', b.getAttribute('aria-pressed') !== 'true');
  if ('gen' in b.dataset) { if (dates && !dates.valid()) return; swap(GEN(), 1); timer = setTimeout(() => swap(PLANS(), 1), calm.matches ? 600 : 2900); return; }
  if (b.classList.contains('plan')) { b.parentElement.classList.add('has'); $$('.plan', b.parentElement).forEach(p => p.setAttribute('aria-pressed', p === b)); $('[data-use]', phone).hidden = false; return; }
  if ('use' in b.dataset) return swap(DONE(), 1);
  if ('home' in b.dataset) go(3);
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
