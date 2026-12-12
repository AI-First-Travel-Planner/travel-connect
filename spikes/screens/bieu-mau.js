/* SCR-APP-12 Biểu mẫu chuyến đi: bốn bước, mỗi bước một câu hỏi. Nạp sau screens.js: điền vào các khung .view.v12 và gắn xử lý. Field theo TripInput của trip-api. */
{
const { PL, PIC, NAME, shot, list, search } = Places, LIKE = Object.fromEntries(T12.like), PROV = Object.fromEntries(PL.map(p => [p[0], p[2]]));
const ZONE = [['b', 'Miền Bắc', 'hanoi'], ['t', 'Miền Trung', 'hoian'], ['y', 'Tây Nguyên', 'dalat'], ['n', 'Miền Nam', 'hatien']];
const MONEY = [3, 5, 10, 20], ASK = ['Bạn muốn đi đâu?', 'Bạn đi ngày nào?', 'Mấy người, chi bao nhiêu?', 'Bạn thích gì?'];
const vnd = n => n.toLocaleString('vi-VN').replace(/,/g, '.'), WD = ['CN', 'T2', 'T3', 'T4', 'T5', 'T6', 'T7'];
const dm = d => `${WD[d.getDay()]}, ${String(d.getDate()).padStart(2, '0')}/${String(d.getMonth() + 1).padStart(2, '0')}`;
const days = s => s.a && s.b ? Math.round((s.b - s.a) / 864e5) + 1 : 0;
const over = s => days(s) > 0 && s.d.length > days(s);
/* Câu nhắc của từng bước, rỗng là đi tiếp được */
const need = (s, i = s.at) => [s.d.length ? '' : 'Chọn một nơi để đi tiếp', !days(s) ? (s.a ? 'Chọn thêm ngày về' : 'Chọn ngày đi và ngày về') : over(s) ? `${s.d.length} nơi cần ít nhất ${s.d.length} ngày, đang có ${days(s)}` : '', s.m ? '' : 'Nhập hoặc chọn số tiền', ''][i];
const each = s => s.m && s.n && days(s) ? `Khoảng ${vnd(Math.floor(s.m / s.n / days(s) / 1000) * 1000)} đ mỗi người mỗi ngày` : 'Tiền cho cả chuyến, mọi người cộng lại';
const err = s => `<p class="er" role="alert">${s.miss ? need(s) : ''}</p>`;
const hero = s => `<div class="hero"><i class="pics" ${pic(s.d.find(k => PIC[k]) || 'palms')}></i><div class="nav"><button type="button" class="hback" data-back aria-label="Quay lại">${icon('back')}</button><span class="road" role="img" aria-label="Bước ${s.at + 1} trên 4">${mascot(s.miss && need(s) ? 'oops' : s.at === 3 ? 'happy' : 'hi', '', `style="left:${s.at / 3 * 100}%"`)}${[0, 1, 2, 3].map(i => `<u class="${i <= s.at ? 'on' : ''}" style="left:${i / 3 * 100}%"></u>`).join('')}</span></div><h3>${ASK[s.at]}</h3></div>`;
const step = [
  s => `${s.d.length ? `<ul class="got">${s.d.map(k => `<li>${shot(k)}<span><b>${NAME[k]}</b>${PROV[k]}</span><button type="button" data-off="${k}" aria-label="Bỏ ${NAME[k]}">${icon('close')}</button></li>`).join('')}</ul>` : ''}
${s.d.length < 5 ? `<button type="button" class="find ${s.miss && !s.d.length ? 'bad' : ''}" data-find>${icon(s.d.length ? 'add' : 'search')}${s.d.length ? 'Thêm nơi khác' : 'Gõ tên nơi muốn đến'}</button>` : '<p class="tip">Một chuyến đi tối đa 5 nơi.</p>'}${err(s)}
${s.d.length ? '' : `<h4>Hoặc xem theo vùng</h4><div class="zone">${ZONE.map(([k, t, p]) => `<button type="button" data-z="${k}" ${pic(p)}><span>${t}</span></button>`).join('')}</div>`}`,
  s => `${err(s)}<div class="slot"></div>`,
  s => `<section class="box"><h4>Số người</h4><div class="ppl" role="group" aria-label="Số người">${[1, 2, 3, 4, 5].map(n => `<button type="button" data-p="${n}" aria-pressed="${n === 5 ? s.n > 4 : s.n === n}" aria-label="${n === 5 ? 'Từ 5 người' : `${n} người`}">${n === 5 ? '5+' : n}</button>`).join('')}</div>${s.n > 4 ? `<div class="more"><button type="button" class="st" data-n="-1" aria-label="Bớt một người">${icon('remove', 'b')}</button><output aria-live="polite">${s.n} người</output><button type="button" class="st" data-n="1" aria-label="Thêm một người" ${s.n > 19 ? 'disabled' : ''}>${icon('add', 'b')}</button></div>` : s.n ? '' : '<p class="tip">Chưa chọn thì tạm tính 1 người.</p>'}</section>
<section class="box"><h4 id="mny${s.id}">Ngân sách cả chuyến</h4><label class="mny ${s.miss && !s.m ? 'bad' : ''}"><input inputmode="numeric" autocomplete="off" aria-labelledby="mny${s.id}" placeholder="Nhập số tiền" value="${s.m ? vnd(s.m) : ''}"><span>đ</span></label><div class="cash" role="group" aria-label="Chọn nhanh số tiền">${MONEY.map(n => `<button type="button" data-m="${n}" aria-pressed="${s.m === n * 1e6}">${n} triệu</button>`).join('')}</div>${s.miss && !s.m ? err(s) : `<p class="tip each" aria-live="polite">${each(s)}</p>`}</section>`,
  s => `<p class="tip free">Chọn bao nhiêu cũng được, hoặc bỏ qua.</p><div class="lkg">${T12.like.map(([k, t]) => `<button type="button" data-l="${k}" aria-pressed="${s.l.includes(k)}"><i>${icon(k, 'd', 'duo')}</i>${t}</button>`).join('')}</div>
<button type="button" class="line" data-like aria-haspopup="dialog"><i>${icon('schedule', 'd', 'duo')}</i><span><b>Giờ giấc và đi lại</b>${[...s.go, s.h1 && `đi ${s.h1}`, s.h2 && `về ${s.h2}`].filter(Boolean).join(', ') || 'Không bắt buộc'}</span>${icon('arrowRight', 'b')}</button>
<button type="button" class="line" data-to="0"><i>${icon('calendar', 'd', 'duo')}</i><span><b>${s.d.map(k => NAME[k]).join(', ')}</b>${dm(s.a)} đến ${dm(s.b)}<br>${s.n || 'Tạm tính 1'} người, ${vnd(s.m)} đ</span><em>Sửa</em></button>`
];
const hour = (k, t, a, b, s) => `<label>${t}<select data-h="${k}"><option value="">Chưa chọn</option>${Array.from({ length: (b - a) * 2 + 1 }, (_, i) => `${String(a + (i >> 1)).padStart(2, '0')}:${i % 2 ? '30' : '00'}`).map(x => `<option ${s[k] === x ? 'selected' : ''}>${x}</option>`).join('')}</select></label>`;
const chips = (l, s, g) => `<div class="ch">${l.map(t => `<button type="button" data-g="${g}" aria-pressed="${s.go[g] === t}">${t}</button>`).join('')}</div>`;
const sheet = s => s.open ? `<div class="dim" data-x></div><div class="sheet low lk" tabindex="-1" style="outline:0" role="dialog" aria-modal="true" aria-label="Giờ giấc và đi lại"><h3>Giờ giấc và đi lại</h3><p>Không bắt buộc, chọn mục nào bạn đã chắc.</p><div class="hh">${hour('h1', 'Ngày đầu đi lúc', 5, 22, s)}${hour('h2', 'Ngày cuối về lúc', 5, 23, s)}</div><h4>Đi lại ở nơi đến</h4>${chips(T12.local, s, 0)}${s.d.length > 1 ? `<h4>Đi giữa các nơi</h4>${chips(T12.inter, s, 1)}` : ''}<div class="dn"><button type="button" class="btn primary block" data-x>Xong</button></div></div>` : '';
const view = s => `${hero(s)}<div class="body">${step[s.at](s)}</div><div class="ft"><button type="button" class="btn primary block" data-go>${s.busy ? 'Đang gửi…' : s.at === 3 ? 'Tạo lịch trình' : 'Tiếp tục'}</button></div>${sheet(s)}${search({ ...s, one: 1 })}`;
const D = (a, b) => ({ a: new Date(2026, 11, a), b: new Date(2026, 11, b) });
/* Khoá là mã khung: '' là SCR-APP-12, b là SCR-APP-12b… Tên khung ở TRIP trong screens.js; h đã bỏ, không dùng lại */
const FULL = { d: ['vungtau'], ...D(18, 20), m: 5e6, n: 2 };
const SHOTS = { _: {}, b: { ...FULL, at: 3, l: ['beach', 'restaurant'] }, c: { d: ['vungtau'], at: 1 }, d: { d: ['hue', 'danang', 'hoian'] }, e: { ...FULL, at: 3, l: ['beach', 'restaurant'], open: 1 }, f: { miss: 1 }, g: { d: ['hue', 'danang', 'hoian'], ...D(18, 19), at: 1, miss: 1 }, i: { find: 1, r: 't' }, j: { find: 1, q: 'phu' }, k: { find: 1, q: 'Bangkok' }, l: { d: ['phuquoc'] }, m: { d: ['vungtau'], ...D(18, 20), at: 2 }, n: { ...FULL, n: 6, m: 1e7, at: 2 }, o: { ...FULL, at: 1 }, p: { d: ['vungtau'] } };
/* Xếp khung theo thứ tự người dùng đi qua, mã giữ nguyên */
const ORDER = '_ijpdlcomnbefgk';
document.querySelectorAll('.view.v12').forEach((v, id) => {
  const fig = v.closest('.shot'); fig.parentElement.append(...[...fig.parentElement.children].sort((x, y) => ORDER.indexOf(x.querySelector('.view').dataset.i) - ORDER.indexOf(y.querySelector('.view').dataset.i)));
});
document.querySelectorAll('.view.v12').forEach((v, id) => {
  v.innerHTML = `${sysbar}<div class="root"></div>${homebar}`;
  const s = { id, at: 0, d: [], a: null, b: null, m: 0, n: 0, l: [], go: [], h1: '', h2: '', open: 0, find: 0, q: '', r: '', miss: 0, busy: false, ...structuredClone(SHOTS[v.dataset.i]) }, root = v.querySelector('.root'), cal = document.createElement('div'), $ = q => root.querySelector(q);
  const draw = (f, keep = true) => {
    const was = $('.road .mc')?.style.left, img = $('.pics')?.style.backgroundImage, top = keep && $('.body')?.scrollTop || 0, open = !!$('.sr');
    root.innerHTML = view(s); $('.slot')?.append(cal); $('.body').scrollTop = top;
    if (keep) $('.body').classList.add('calm'); if (img === $('.pics').style.backgroundImage) $('.pics').style.animation = 'none'; if (open && s.find) $('.sr').style.animation = 'none';
    const m = $('.road .mc'), to = m.style.left; if (was && was !== to) { m.style.left = was; m.getBoundingClientRect(); m.style.left = to; }
    if (f) $(f)?.focus({ preventScroll: true });
  };
  const go = at => { s.at = at; s.miss = 0; draw('h3', false); };
  mountDates(cal, { from: s.a, to: s.b });
  cal.addEventListener('dates', () => { const [a, b] = [...cal.querySelectorAll('.dr-f span')].map(x => x.textContent.split('/')).map(x => x.length === 3 ? new Date(+x[2], +x[1] - 1, +x[0]) : null); s.a = a; s.b = b; s.miss = over(s) ? 1 : 0; if (s.at === 1) $('.er').textContent = s.miss ? need(s) : ''; });
  v.addEventListener('click', e => {
    const b = e.target.closest('button,[data-x]'); if (!b || !root.contains(b) || cal.contains(b)) return; const x = b.dataset;
    if (x.d) { if (!s.d.includes(x.d)) s.d.push(x.d); s.find = 0; s.miss = 0; draw('[data-go]'); }
    else if (x.off) { s.d = s.d.filter(k => k !== x.off); draw('.find'); }
    else if ('find' in x) { s.find = 1; s.q = s.r = ''; draw('.sr input'); }
    else if (x.z) { s.find = 1; s.q = ''; s.r = x.z; draw(`[data-r="${x.z}"]`); }
    else if ('shut' in x) { s.find = 0; draw('.find'); }
    else if ('r' in x) { s.r = x.r; draw(`[data-r="${x.r}"]`); $('.sl').scrollTop = 0; }
    else if ('back' in x) { if (s.at) go(s.at - 1); }
    else if (x.to) go(+x.to);
    else if (x.p) { s.n = s.n === +x.p ? 0 : +x.p; draw(`[data-p="${x.p}"]`); }
    else if (x.n) { s.n = Math.min(20, s.n + +x.n); draw(s.n > 4 ? `[data-n="${x.n}"]` : '[data-p="4"]'); }
    else if (x.m) { s.m = x.m * 1e6; s.miss = 0; draw(`[data-m="${x.m}"]`); }
    else if (x.g) { s.go[x.g] = s.go[x.g] === b.textContent ? undefined : b.textContent; const t = $('.lk').scrollTop; draw(`[data-g="${x.g}"]`); $('.lk').style.animation = 'none'; $('.lk').scrollTop = t; }
    else if (x.l) { const i = s.l.indexOf(x.l); if (i >= 0) s.l.splice(i, 1); else s.l.push(x.l); draw(`[data-l="${x.l}"]`); }
    else if ('like' in x) { s.open = 1; draw('.lk'); }
    else if ('x' in x) { s.open = 0; draw('[data-like]'); }
    else if ('go' in x && !s.busy) {
      if (need(s)) { s.miss = 1; return draw(['.find', '.dr-f', '.mny input'][s.at]); }
      if (s.at < 3) return go(s.at + 1);
      s.busy = true; draw(); setTimeout(() => { s.busy = false; draw(); }, 1500);
    }
  });
  v.addEventListener('input', e => {
    if (e.target.closest('.sr')) { s.q = e.target.value.trim(); $('.rg').hidden = !!s.q; $('.sl').innerHTML = list({ ...s, one: 1 }); $('.sl').scrollTop = 0; return; }
    if (!e.target.closest('.mny')) return;
    s.m = Math.min(999999999, +e.target.value.replace(/\D/g, '')); e.target.value = s.m ? vnd(s.m) : '';
    root.querySelectorAll('[data-m]').forEach(b => b.setAttribute('aria-pressed', s.m === b.dataset.m * 1e6));
    if (s.miss) { s.miss = 0; draw('.mny input'); const i = $('.mny input'); i.setSelectionRange(i.value.length, i.value.length); } else $('.each').textContent = each(s);
  });
  v.addEventListener('change', e => { const k = e.target.dataset.h; if (k) s[k] = e.target.value; });
  v.addEventListener('keydown', e => { if (e.key !== 'Escape') return; if (s.find) { s.find = 0; draw('.find'); } else if (s.open) { s.open = 0; draw('[data-like]'); } });
  draw();
});
}
