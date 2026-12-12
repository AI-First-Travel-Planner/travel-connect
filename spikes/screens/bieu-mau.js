/* SCR-APP-12 Biểu mẫu chuyến đi. Nạp sau screens.js: điền vào các khung .view.v12 và gắn xử lý. Field theo TripInput của trip-api. */
{
const { PL, PIC, NAME, shot, list, search } = Places, LIKE = Object.fromEntries(T12.like);
const rowOf = s => { const base = PL.filter(p => p[5]).map(p => p[0]), out = s.d.filter(k => !base.includes(k) || s.far.includes(k)); return [...out, ...base.filter(k => !out.includes(k))]; };
const vnd = n => n.toLocaleString('vi-VN').replace(/,/g, '.'), WD = ['CN', 'T2', 'T3', 'T4', 'T5', 'T6', 'T7'];
const dm = d => `${WD[d.getDay()]}, ${String(d.getDate()).padStart(2, '0')}/${String(d.getMonth() + 1).padStart(2, '0')}`;
const days = s => s.a && s.b ? Math.round((s.b - s.a) / 864e5) + 1 : 0;
const each = s => s.m && s.n && days(s) ? `Khoảng ${vnd(Math.floor(s.m / s.n / days(s) / 1000) * 1000)} đ mỗi người mỗi ngày` : 'Tính cho cả chuyến, mọi người cộng lại';
const over = s => days(s) > 0 && s.d.length > days(s);
const ok = s => [s.d.length > 0 && !over(s), days(s) > 0, s.m > 0], filled = s => ok(s).filter(Boolean).length;
const road = s => { const n = filled(s); return `<span class="road">${mascot(n === 3 ? 'happy' : 'hi', '', `style="left:${[4, 34, 66, 100][n]}%"`)}<u></u></span>`; };
const hero = s => `<div class="hero"><div class="pics">${(s.d.length ? (s.d.some(k => PIC[k]) ? s.d.filter(k => PIC[k]) : s.d.slice(0, 1)) : ['palms']).map(shot).join('')}</div><h3 class="${s.d.length > 2 ? 'long' : ''}">${s.d.length ? s.d.map(k => NAME[k]).join(', ') : 'Chuyến này đi đâu?'}</h3><button type="button" class="find ${s.miss && !s.d.length ? 'bad' : ''}" data-find>${icon('search')}${s.d.length ? 'Thêm nơi khác' : s.miss ? 'Chọn ít nhất một nơi' : 'Tìm nơi bất kỳ ở Việt Nam'}</button>
<div class="picks" role="group" aria-label="Điểm đến">${rowOf(s).map(k => { const i = s.d.indexOf(k); return `<button type="button" data-d="${k}" aria-pressed="${i >= 0}">${shot(k)}${NAME[k]}${i >= 0 ? `<em>${i + 1}</em>` : ''}</button>`; }).join('')}<button type="button" class="all" data-find><i>${icon('search', 'b')}</i>Tất cả</button></div></div>`;
const tix = s => `<div class="tix ${s.miss ? 'miss' : ''}"><button type="button" class="t1" data-cal aria-label="Chọn ngày đi và ngày về">${road(s)}<span class="ends"><span class="${s.a ? '' : 'no'}">Ngày đi<b>${s.a ? dm(s.a) : 'Chọn ngày'}</b></span><span class="${s.b ? '' : 'no'}">Ngày về<b>${s.b ? dm(s.b) : 'Chọn ngày'}</b></span></span>${over(s) ? `<p class="er" role="alert">${s.d.length} nơi cần ít nhất ${s.d.length} ngày, đang có ${days(s)}</p>` : ''}</button>
<div class="t2"><label><span class="lb">Ngân sách cả chuyến</span><span class="mny"><input inputmode="numeric" autocomplete="off" placeholder="Nhập số tiền" value="${s.m ? vnd(s.m) : ''}"><span>đ</span></span></label><p class="each" aria-live="polite">${each(s)}</p>
<div class="rw"><span>Mấy người${s.n ? '' : '<small>Không bắt buộc</small>'}</span><button type="button" class="st" data-n="-1" aria-label="Bớt một người" ${s.n ? '' : 'disabled'}>${icon('remove', 'b')}</button><output aria-live="polite" aria-label="${s.n ? `${s.n} người` : 'Chưa chọn'}">${s.n || '–'}</output><button type="button" class="st" data-n="1" aria-label="Thêm một người" ${s.n > 19 ? 'disabled' : ''}>${icon('add', 'b')}</button></div>
<button type="button" class="rw" data-like aria-haspopup="dialog"><span>Thêm lựa chọn<small>${[...s.l.map(k => LIKE[k]), ...s.go, s.h1 && `đi ${s.h1}`, s.h2 && `về ${s.h2}`].filter(Boolean).join(', ') || 'Sở thích, giờ đi, giờ về, phương tiện'}</small></span>${s.l.length ? `<span class="ics" style="flex:none">${s.l.slice(0, 3).map(k => `<i>${icon(k, 'd', 'duo')}</i>`).join('')}</span>` : ''}${icon('arrowRight', 'b')}</button></div></div>`;
const hour = (k, t, a, b, s) => `<label>${t}<select data-h="${k}"><option value="">Chưa chọn</option>${Array.from({ length: (b - a) * 2 + 1 }, (_, i) => `${String(a + (i >> 1)).padStart(2, '0')}:${i % 2 ? '30' : '00'}`).map(x => `<option ${s[k] === x ? 'selected' : ''}>${x}</option>`).join('')}</select></label>`;
const chips = (l, s, g) => `<div class="ch">${l.map(t => `<button type="button" data-g="${g}" aria-pressed="${s.go[g] === t}">${t}</button>`).join('')}</div>`;
const askBox = s => s.ask ? `<div class="dim" data-no></div><div class="dialog dlg" tabindex="-1" style="outline:0" role="alertdialog" aria-label="Đi mấy người?"><h3>Đi mấy người?</h3><p>Để tính chi phí cho đúng. Bỏ qua thì tạm tính 1 người.</p><div class="rw"><button type="button" class="st" data-n="-1" aria-label="Bớt một người" ${s.n ? '' : 'disabled'}>${icon('remove', 'b')}</button><output aria-live="polite">${s.n || '–'}</output><button type="button" class="st" data-n="1" aria-label="Thêm một người" ${s.n > 19 ? 'disabled' : ''}>${icon('add', 'b')}</button></div><div class="acts"><button type="button" class="btn text" data-send="skip">Bỏ qua</button><button type="button" class="btn primary" data-send="1" ${s.n ? '' : 'disabled'}>Tạo lịch trình</button></div></div>` : '';
const sheet = s => s.open ? `<div class="dim" data-x></div><div class="sheet low lk" tabindex="-1" style="outline:0" role="dialog" aria-modal="true" aria-label="Thêm lựa chọn"><h3>Bạn thích kiểu đi nào?</h3><p>Mọi mục ở đây không bắt buộc. Bỏ trống thì dùng sở thích đã lưu.</p><div class="lkg">${T12.like.map(([k, t]) => `<button type="button" data-l="${k}" aria-pressed="${s.l.includes(k)}"><i>${icon(k, 'd', 'duo')}</i>${t}</button>`).join('')}</div><h4>Giờ đi, giờ về</h4><div class="hh">${hour('h1', 'Ngày đầu đi lúc', 5, 22, s)}${hour('h2', 'Ngày cuối về lúc', 5, 23, s)}</div><h4>Đi lại ở nơi đến</h4>${chips(T12.local, s, 0)}${s.d.length > 1 ? `<h4>Đi giữa các nơi</h4>${chips(T12.inter, s, 1)}` : ''}<div class="dn"><button type="button" class="btn primary block" data-x>Xong</button></div></div>` : '';
const view = s => `<div class="body">${hero(s)}${tix(s)}</div><button type="button" class="hback" aria-label="Quay lại">${icon('back')}</button><div class="ft"><button type="button" class="btn primary block" data-go>${s.busy ? 'Đang gửi…' : 'Tạo lịch trình'}</button></div>${sheet(s)}${askBox(s)}${search(s)}`;
/* Năm nơi đầu hàng ảnh luôn thấy ngay; nơi khác khi được chọn từ ô tìm thì lên đầu hàng */
const near = k => PL.findIndex(p => p[0] === k) < 5;
const D = (a, b) => ({ a: new Date(2026, 11, a), b: new Date(2026, 11, b) });
/* Khoá là mã khung: '' là SCR-APP-12, b là SCR-APP-12b… Tên khung ở TRIP trong screens.js */
const SHOTS = {_: {}, b: { d: ['vungtau'], ...D(18, 20), m: 5e6, n: 2, l: ['beach', 'restaurant'] }, i: { d: ['vungtau'], find: 1 }, j: { d: ['vungtau'], find: 1, q: 'phu' }, k: { find: 1, q: 'Bangkok' }, l: { d: ['phuquoc'] }, d: { d: ['hue', 'danang', 'hoian'], ...D(18, 22), m: 12e6, n: 2, l: ['culture'] }, c: { d: ['dalat'], cal: 1 }, e: { d: ['dalat'], ...D(25, 27), m: 6e6, n: 4, l: ['nature', 'camera'], open: 1 }, f: { miss: 1 }, g: { d: ['hanoi', 'danang', 'hoian'], ...D(18, 19), m: 5e6, n: 2 }, h: { d: ['vungtau'], ...D(18, 20), m: 5e6, ask: 1 }};
document.querySelectorAll('.view.v12').forEach(v => {
  v.innerHTML = `${sysbar}<div class="root"></div><div class="cal" hidden></div>${homebar}`;
  const s = { d: [], a: null, b: null, m: 0, n: 0, l: [], go: [], h1: '', h2: '', ask: 0, open: 0, find: 0, q: '', r: '', full: 0, miss: 0, busy: false, far: [], ...structuredClone(SHOTS[v.dataset.i]) }, root = v.querySelector('.root'), hid = v.querySelector('.cal'), $ = q => root.querySelector(q);
  const draw = (f) => { const top = $('.body')?.scrollTop || 0, lt = $('.sl')?.scrollTop || 0, rl = $('.rg')?.scrollLeft || 0, pl = s.find ? 0 : $('.picks')?.scrollLeft || 0, open = !!$('.sr'), at = $('.road .mc')?.style.left, was = [...root.querySelectorAll('.pics i')].map(x => x.style.backgroundImage).join(); root.innerHTML = view(s); $('.body').scrollTop = top; $('.picks').scrollLeft = pl; if (open && s.find) { $('.sr').style.animation = 'none'; $('.sl').scrollTop = lt; $('.rg').scrollLeft = rl; } if (was === [...root.querySelectorAll('.pics i')].map(x => x.style.backgroundImage).join()) root.querySelectorAll('.pics i').forEach(x => x.style.animation = 'none');
    const m = $('.road .mc'), to = m.style.left; if (at && at !== to) { m.style.left = at; m.getBoundingClientRect(); m.style.left = to; } if (f) $(f)?.focus({ preventScroll: true }); };
  mountDates(hid, { host: v, from: s.a, to: s.b });
  hid.addEventListener('dates', () => { const [a, b] = [...hid.querySelectorAll('.dr-f span')].map(x => x.textContent.split('/')).map(x => x.length === 3 ? new Date(+x[2], +x[1] - 1, +x[0]) : null); s.a = a; s.b = b; draw(); });
  const send = () => { s.busy = true; draw(); setTimeout(() => { s.busy = false; draw(); }, 1500); };
  const cal = () => hid.querySelector('[data-side=from]').click();
  v.addEventListener('click', e => {
    const b = e.target.closest('button,[data-x]'); if (!b || !root.contains(b)) return; const x = b.dataset;
    if (x.d) { const i = s.d.indexOf(x.d); if (i >= 0) { s.d.splice(i, 1); s.far = s.far.filter(k => k !== x.d); } else if (s.d.length < 5) { s.d.push(x.d); if (s.find && !near(x.d)) s.far.push(x.d); } s.full = i < 0 && !s.d.includes(x.d); draw(`${s.find ? '.sl' : '.picks'} [data-d="${x.d}"]`); if (s.full && !s.find) $('.find').lastChild.textContent = 'Tối đa 5 nơi, chạm lại để bỏ'; }
    else if ('find' in x) { s.find = 1; s.q = ''; s.r = ''; s.full = 0; draw('.sr input'); }
    else if ('shut' in x) { s.find = 0; s.full = 0; draw('.find'); }
    else if ('r' in x) { s.r = x.r; draw(`[data-r="${x.r}"]`); $('.sl').scrollTop = 0; }
    else if ('cal' in x) cal();
    else if (x.n) { s.n = Math.max(0, Math.min(20, s.n + +x.n)); draw(`${s.ask ? '.dlg ' : ''}[data-n="${x.n}"]`); }
    else if (x.g) { s.go[x.g] = s.go[x.g] === b.textContent ? undefined : b.textContent; const t = $('.lk').scrollTop; draw(`[data-g="${x.g}"]`); $('.lk').style.animation = 'none'; $('.lk').scrollTop = t; }
    else if ('no' in x) { s.ask = 0; draw('[data-go]'); }
    else if (x.send) { if (x.send === 'skip') s.n = 0; s.ask = 0; send(); }
    else if (x.l) { const i = s.l.indexOf(x.l); if (i >= 0) s.l.splice(i, 1); else s.l.push(x.l); draw(`[data-l="${x.l}"]`); $('.lk').style.animation = 'none'; }
    else if ('like' in x) { s.open = 1; draw('.lk'); }
    else if ('x' in x) { s.open = 0; draw('[data-like]'); }
    else if ('go' in x && !s.busy) { if (filled(s) < 3) { s.miss = 1; draw(); const i = ok(s).indexOf(false); $(i === 2 ? '.mny input' : i === 1 || over(s) ? '.t1' : '.find').focus(); return; } s.miss = 0; if (!s.n) { s.ask = 1; return draw('.dlg'); } send(); }
  });
  v.addEventListener('input', e => { if (e.target.closest('.sr')) { s.q = e.target.value.trim(); $('.rg').hidden = !!s.q; $('.sl').innerHTML = list(s); $('.sl').scrollTop = 0; return; } if (!e.target.closest('.mny')) return; const was = filled(s); s.m = Math.min(999999999, +e.target.value.replace(/\D/g, '')); e.target.value = s.m ? vnd(s.m) : ''; $('.each').textContent = each(s); if (was !== filled(s)) { const t = document.createElement('div'); t.innerHTML = road(s); const m = $('.road .mc'); m.style.left = t.querySelector('.mc').style.left; } });
  v.addEventListener('change', e => { const k = e.target.dataset.h; if (k) s[k] = e.target.value; });
  v.addEventListener('keydown', e => { if (e.key === 'Escape' && s.ask) { s.ask = 0; return draw('[data-go]'); } if (e.key === 'Escape' && s.find) { s.find = 0; draw('.find'); } else if (e.key === 'Escape' && s.open) { s.open = 0; draw('[data-like]'); } });
  s.far = s.d.filter(k => !near(k)); draw(); if (s.cal) { cal(); document.activeElement.blur(); }
});
}
