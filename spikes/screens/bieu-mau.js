/* SCR-APP-12, 13, 14. Biểu mẫu chuyến đi: bốn bước, mỗi bước một câu hỏi. Nạp sau screens.js: điền vào các khung .view.v12 và gắn xử lý. Field theo TripInput của trip-api. */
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
${s.d.length < 5 ? `<button type="button" class="find ${s.miss && !s.d.length ? 'bad' : ''}" data-find>${icon(s.d.length ? 'add' : 'search')}${s.d.length ? 'Thêm nơi khác' : 'Gõ tên nơi muốn đến'}</button>` : '<p class="tip">Một chuyến đi tối đa 5 nơi.</p>'}${s.d.length > 1 ? `<button type="button" class="btn text swap" data-od>${icon('arrowUp', 'b')}${icon('arrowDown', 'b')}Đổi thứ tự đi</button>` : ''}${err(s)}
${s.d.length ? '' : `<h4>Hoặc xem theo vùng</h4><div class="zone">${ZONE.map(([k, t, p]) => `<button type="button" data-z="${k}" ${pic(p)}><span>${t}</span></button>`).join('')}</div>`}`,
  s => `${err(s)}<div class="slot"></div>`,
  s => `<section class="box"><h4>Số người</h4><div class="ppl" role="group" aria-label="Số người">${[1, 2, 3, 4, 5].map(n => `<button type="button" data-p="${n}" aria-pressed="${n === 5 ? s.n > 4 : s.n === n}" aria-label="${n === 5 ? 'Từ 5 người' : `${n} người`}">${n === 5 ? '5+' : n}</button>`).join('')}</div>${s.n > 4 ? `<div class="more"><button type="button" class="st" data-n="-1" aria-label="Bớt một người">${icon('remove', 'b')}</button><output aria-live="polite">${s.n} người</output><button type="button" class="st" data-n="1" aria-label="Thêm một người" ${s.n > 19 ? 'disabled' : ''}>${icon('add', 'b')}</button></div>` : s.n ? '' : '<p class="tip">Chưa chọn thì tạm tính 1 người.</p>'}</section>
<section class="box"><h4 id="mny${s.id}">Ngân sách cả chuyến</h4><label class="mny ${s.miss && !s.m ? 'bad' : ''}"><input inputmode="numeric" autocomplete="off" aria-labelledby="mny${s.id}" placeholder="Nhập số tiền" value="${s.m ? vnd(s.m) : ''}"><span>đ</span></label><div class="cash" role="group" aria-label="Chọn nhanh số tiền">${MONEY.map(n => `<button type="button" data-m="${n}" aria-pressed="${s.m === n * 1e6}">${n} triệu</button>`).join('')}</div>${s.miss && !s.m ? err(s) : `<p class="tip each" aria-live="polite">${each(s)}</p>`}</section>`,
  s => `<p class="tip free">Chọn bao nhiêu cũng được, hoặc bỏ qua.</p><div class="lkg">${T12.like.map(([k, t]) => `<button type="button" data-l="${k}" aria-pressed="${s.l.includes(k)}"><i>${icon(k, 'd', 'duo')}</i>${t}</button>`).join('')}</div>
<button type="button" class="line" data-like aria-haspopup="dialog"><i>${icon('schedule', 'd', 'duo')}</i><span><b>Giờ giấc và đi lại</b>${[...s.go, s.h1 && `đi ${s.h1}`, s.h2 && `về ${s.h2}`].filter(Boolean).join(', ') || 'Không bắt buộc'}</span>${icon('arrowRight', 'b')}</button>
<button type="button" class="line" data-ht aria-haspopup="dialog"><i>${icon('hotel', 'd', 'duo')}</i><span><b>Nơi ở đã đặt</b>${kept(s).length ? `${kept(s).length > 1 ? `${kept(s).length} nơi` : s.stay[kept(s)[0]].pick[0]}<br>${vnd(paid(s))} đ` : 'Không bắt buộc'}</span>${icon('arrowRight', 'b')}</button>
<button type="button" class="line" data-to="0"><i>${icon('calendar', 'd', 'duo')}</i><span><b>${s.d.map(k => NAME[k]).join(', ')}</b>${dm(s.a)} đến ${dm(s.b)}<br>${s.n || 'Tạm tính 1'} người, ${vnd(s.m)} đ</span><em>Sửa</em></button>`
];
const hour = (k, t, a, b, s) => `<label>${t}<select data-h="${k}"><option value="">Chưa chọn</option>${Array.from({ length: (b - a) * 2 + 1 }, (_, i) => `${String(a + (i >> 1)).padStart(2, '0')}:${i % 2 ? '30' : '00'}`).map(x => `<option ${s[k] === x ? 'selected' : ''}>${x}</option>`).join('')}</select></label>`;
const chips = (l, s, g) => `<div class="ch">${l.map(t => `<button type="button" data-g="${g}" aria-pressed="${s.go[g] === t}">${t}</button>`).join('')}</div>`;
const sheet = s => s.open ? `<div class="dim" data-x></div><div class="sheet low lk" tabindex="-1" style="outline:0" role="dialog" aria-modal="true" aria-label="Giờ giấc và đi lại"><h3>Giờ giấc và đi lại</h3><p>Không bắt buộc, chọn mục nào bạn đã chắc.</p><div class="hh">${hour('h1', 'Ngày đầu đi lúc', 5, 22, s)}${hour('h2', 'Ngày cuối về lúc', 5, 23, s)}</div><h4>Đi lại ở nơi đến</h4>${chips(T12.local, s, 0)}${s.d.length > 1 ? `<h4>Đi giữa các nơi</h4>${chips(T12.inter, s, 1)}` : ''}<div class="dn"><button type="button" class="btn primary block" data-x>Xong</button></div></div>` : '';
const view = s => `${hero(s)}<div class="body">${step[s.at](s)}</div><div class="ft"><button type="button" class="btn primary block" data-go>${s.busy ? 'Đang gửi…' : s.at === 3 ? 'Tạo lịch trình' : 'Tiếp tục'}</button></div>${sheet(s)}${order(s)}${stay(s)}${search({ ...s, one: 1 })}`;
/* SCR-APP-13. Thời gian mẫu theo phút giữa hai nơi; cặp nào không có thì cả thứ tự là "chưa xác định", như GET /routing/destination-order */
const GO = [['plane', 'Máy bay'], ['train', 'Tàu hoả'], ['bus', 'Xe khách'], ['car', 'Ô tô cá nhân']];
const LEG = { 'Xe khách': { 'danang-hoian': 60, 'danang-hue': 150, 'hoian-hue': 195 }, 'Ô tô cá nhân': { 'danang-hoian': 45, 'danang-hue': 120, 'hoian-hue': 165 }, 'Tàu hoả': { 'danang-hue': 150 } };
const total = (o, by) => o.slice(1).reduce((t, k, i) => t + (LEG[by]?.[[o[i], k].sort().join('-')] ?? NaN), 0);
const perms = l => l.length < 2 ? [l] : l.flatMap((k, i) => perms(l.filter((_, j) => j !== i)).map(r => [k, ...r]));
const best = (o, by) => perms(o).reduce((m, p) => total(p, by) < total(m, by) ? p : m, o);
const hm = n => [n >= 60 && `${Math.floor(n / 60)} giờ`, n % 60 && `${n % 60} phút`].filter(Boolean).join(' ');
const names = o => o.map(k => NAME[k]).join(', ');
const hint = s => {
  const by = s.by, now = by && total(s.ord, by), top = now ? best(s.ord, by) : s.ord;
  if (!by) return `<p>Chọn phương tiện để xem thứ tự nào đi nhanh nhất.</p>`;
  if (s.wait) return `<div role="status" aria-label="Đang tính thời gian đi lại">${bone('72%', 20)}${bone('48%', 16)}</div>`;
  if (!now) return `<p><b>Thời gian đi lại: chưa xác định</b>Bạn vẫn tự sắp được thứ tự.</p>`;
  if (now === total(top, by)) return `<i class="ok">${icon('check', 'b')}</i><p><b>Thứ tự này nhanh nhất</b>Ước tính ${hm(now)} đi lại</p>`;
  return `<p><b>Nhanh hơn ${hm(now - total(top, by))}</b>${names(top)}<br>Ước tính ${hm(total(top, by))} đi lại</p><button type="button" class="btn tonal" data-sug>Đổi</button>`;
};
const order = s => s.ord ? `<div class="dim" data-oc></div><div class="sheet low lk od" tabindex="-1" style="outline:0" role="dialog" aria-modal="true" aria-label="Thứ tự điểm đến"><h3>Đi nơi nào trước?</h3><p>Kéo, hoặc bấm mũi tên để đổi chỗ.</p>
<ol>${s.ord.map((k, i) => `<li data-k="${k}"><span class="mv">${shot(k)}<em>${i + 1}</em><span><b>${NAME[k]}</b>${PROV[k]}</span></span><button type="button" data-mv="-1" aria-label="Chuyển ${NAME[k]} lên" ${i ? '' : 'disabled'}>${icon('arrowUp', 'b')}</button><button type="button" data-mv="1" aria-label="Chuyển ${NAME[k]} xuống" ${i < s.ord.length - 1 ? '' : 'disabled'}>${icon('arrowDown', 'b')}</button></li>`).join('')}</ol>
<h4>Đi giữa các nơi bằng gì?</h4><div class="lkg">${GO.map(([k, t]) => `<button type="button" data-by="${t}" aria-pressed="${s.by === t}"><i>${icon(k, 'd', 'duo')}</i>${t}</button>`).join('')}</div><div class="tipbox" aria-live="polite">${hint(s)}</div><div class="dn"><button type="button" class="btn primary block" data-use>Dùng thứ tự này</button></div></div>` : '';
/* SCR-APP-14. Tên nơi ở là tên mẫu, không phải cơ sở có thật. s.hb là chỗ đang đứng: list, find, addr, price; s.stay là nơi ở đã lưu theo từng điểm đến */
const HOTEL = [['Khách sạn Sóng Xanh', '12 Trần Phú'], ['Khách sạn Song Ngư', '48 Hạ Long'], ['Homestay Nhà Bên Biển', '5 Phan Chu Trinh'], ['Căn hộ Gió Khơi', '160 Thuỳ Vân'], ['Nhà nghỉ Hoa Giấy', '27 Lê Hồng Phong']];
const bare = t => t.normalize('NFD').replace(/[\u0300-\u036f]/g, '').replace(/đ/gi, 'd').toLowerCase();
const clean = t => t.replace(/[<>&"]/g, '');
const kept = s => s.d.filter(k => s.stay[k]), paid = s => kept(s).reduce((t, k) => t + s.stay[k].m, 0);
const byHand = `<button type="button" class="hand" data-w="addr"><i>${icon('pin', 'd', 'duo')}</i><span><b>Nhập địa chỉ</b>Khi không thấy tên nơi ở</span>${icon('arrowRight', 'b')}</button>`;
const stays = h => { const q = bare(h.q), l = q.length < 2 ? [] : HOTEL.filter(x => bare(x.join(' ')).includes(q)); return `${q.length < 2 ? `<div class="none">${mascot('hi')}<b>Bạn ở đâu tại ${NAME[h.k]}?</b>Gõ tên khách sạn, homestay hoặc căn hộ đã đặt.</div>` : l.length ? l.map(x => `<button type="button" data-w="pick" data-v="${HOTEL.indexOf(x)}"><i>${icon('hotel', 'd', 'duo')}</i><span><b>${x[0]}</b>${x[1]}, ${NAME[h.k]}</span>${icon('arrowRight', 'b')}</button>`).join('') : `<div class="none">${mascot('think')}<b>Không thấy “${clean(h.q)}”</b>Nhập địa chỉ, app sẽ tìm vị trí trên bản đồ.</div>`}${byHand}`; };
const who = h => `<div class="who"><i>${icon(h.pick[2] ? 'pin' : 'hotel', 'd', 'duo')}</i><span><b>${h.pick[0]}</b>${h.pick[2] ? '' : `${h.pick[1]}, `}${NAME[h.k]}</span><button type="button" class="btn text" data-w="find">Đổi</button></div>`;
const rest = (s, h) => { const n = s.m - paid(s) + (s.stay[h.k]?.m || 0) - h.m; return !h.m ? 'Tiền phòng tính vào ngân sách cả chuyến' : n < 0 ? `Cao hơn ngân sách cả chuyến ${vnd(-n)} đ` : `Còn ${vnd(n)} đ cho ăn uống, vé và việc khác`; };
const panel = (t, b) => `<div class="dim" data-w="shut"></div><div class="sheet low lk hb" tabindex="-1" style="outline:0" role="dialog" aria-modal="true" aria-label="${t}"><h3>${t}</h3>${b}</div>`;
const stay = s => {
  const h = s.hb; if (!h) return '';
  if (h.at === 'find') return `<div class="sr hs" role="dialog" aria-modal="true" aria-label="Tìm nơi ở"><div class="top"><button type="button" class="hback" data-w="back" aria-label="Quay lại">${icon('back')}</button><label>${icon('search')}<input type="text" autocomplete="off" enterkeyhint="search" aria-label="Tên nơi ở" placeholder="Tên nơi ở" value="${clean(h.q)}"></label></div><div class="sl" aria-live="polite">${stays(h)}</div></div>`;
  if (h.at === 'list') return panel('Bạn đã đặt nơi ở chưa?', `<p>Nơi nào đặt rồi thì thêm vào, chưa đặt thì để trống.</p><div class="each3">${s.d.map(k => { const y = s.stay[k]; return `<button type="button" data-w="one" data-v="${k}">${shot(k)}<span><b>${NAME[k]}</b>${y ? `${y.pick[0]}<br>${vnd(y.m)} đ` : 'Chưa có nơi ở'}</span><em>${y ? 'Sửa' : 'Thêm'}</em></button>`; }).join('')}</div><div class="dn"><button type="button" class="btn primary block" data-w="shut">Xong</button></div>`);
  if (h.at === 'addr') return panel('Nơi ở nằm ở đâu?', `<p>Nhập số nhà, tên đường, phường.</p><label class="txt ${h.miss ? 'bad' : ''}"><input type="text" autocomplete="off" enterkeyhint="search" aria-label="Địa chỉ nơi ở" placeholder="Vd 12 Trần Phú, phường 5" value="${clean(h.a)}"></label>${h.miss ? '<p class="er" role="alert">Chưa tìm được vị trí. Thử thêm tên đường và phường.</p>' : ''}${h.ok ? `<div class="mini" role="img" aria-label="Vị trí nơi ở trên bản đồ">${sea}<i>${mascot('hi')}</i><small>© Mapbox © OpenStreetMap</small></div><p class="tip">Ghim chưa đúng chỗ thì sửa địa chỉ rồi tìm lại.</p>` : ''}<div class="dn"><button type="button" class="btn primary block" data-w="${h.ok ? 'here' : 'seek'}">${h.wait ? 'Đang tìm…' : h.ok ? 'Đúng chỗ này' : 'Tìm vị trí'}</button></div>`);
  return panel('Tiền phòng bao nhiêu?', `${who(h)}<h4 id="hm${s.id}">${s.d.length > 1 ? `Tổng tiền phòng ở ${NAME[h.k]}` : 'Tổng tiền phòng cả chuyến'}</h4><label class="mny ${h.miss ? 'bad' : ''}"><input inputmode="numeric" autocomplete="off" aria-labelledby="hm${s.id}" placeholder="Nhập số tiền" value="${h.m ? vnd(h.m) : ''}"><span>đ</span></label>${h.miss ? '<p class="er" role="alert">Nhập giá nơi ở để tính vào ngân sách.</p>' : `<p class="tip rest ${rest(s, h).startsWith('Cao') ? 'warn' : ''}" aria-live="polite">${rest(s, h)}</p>`}<div class="dn"><button type="button" class="btn primary block" data-w="save">Lưu nơi ở</button>${s.stay[h.k] ? '<button type="button" class="btn text block" data-w="drop">Bỏ nơi ở này</button>' : ''}</div>`);
};
const D = (a, b) => ({ a: new Date(2026, 11, a), b: new Date(2026, 11, b) });
/* Khoá là mã khung: '' là SCR-APP-12, b là SCR-APP-12b… Tên khung ở TRIP trong screens.js; h đã bỏ, không dùng lại */
const FULL = { d: ['vungtau'], ...D(18, 20), m: 5e6, n: 2 };
const SHOTS = { _: {}, b: { ...FULL, at: 3, l: ['beach', 'restaurant'] }, c: { d: ['vungtau'], at: 1 }, d: { d: ['hue', 'danang', 'hoian'] }, e: { ...FULL, at: 3, l: ['beach', 'restaurant'], open: 1 }, f: { miss: 1 }, g: { d: ['hue', 'danang', 'hoian'], ...D(18, 19), at: 1, miss: 1 }, i: { find: 1, r: 't' }, j: { find: 1, q: 'phu' }, k: { find: 1, q: 'Bangkok' }, l: { d: ['phuquoc'] }, m: { d: ['vungtau'], ...D(18, 20), at: 2 }, n: { ...FULL, n: 6, m: 1e7, at: 2 }, o: { ...FULL, at: 1 }, p: { d: ['vungtau'] } };
SHOTS[18] = { ...FULL, at: 3, l: ['beach', 'restaurant'] };
const THREE = ['hoian', 'hue', 'danang'], CAR = 'Ô tô cá nhân';
Object.assign(SHOTS, { 13: { d: THREE, ord: THREE }, '13b': { d: THREE, ord: THREE, by: CAR }, '13c': { d: THREE, ord: ['hoian', 'danang', 'hue'], by: CAR }, '13d': { d: THREE, ord: THREE, by: 'Máy bay' }, '13e': { d: THREE, ord: THREE, lift: 1 }, '13f': { d: ['hanoi', 'ninhbinh', 'hue', 'danang', 'hoian'], ord: ['hanoi', 'ninhbinh', 'hue', 'danang', 'hoian'] }, '13g': { d: THREE, ord: THREE, by: CAR, wait: 1 } });
const H = x => ({ ...FULL, at: 3, l: ['beach', 'restaurant'], hb: { at: 'price', k: 'vungtau', q: '', a: '', m: 0, pick: HOTEL[0], ...x } }), BOOK = { pick: HOTEL[0], m: 18e5 };
Object.assign(SHOTS, { 14: H({ at: 'find' }), '14b': H({ at: 'find', q: 'song' }), '14c': H(), '14d': { ...H({ m: 18e5 }), stay: { vungtau: BOOK } }, '14e': H({ miss: 1 }), '14f': H({ at: 'addr' }), '14g': H({ at: 'addr', a: '12 Trần Phú, phường 5', ok: 1 }), '14h': H({ at: 'addr', a: 'gần biển', miss: 1 }), '14i': { ...H({ at: 'list' }), d: ['hue', 'danang', 'hoian'], ...D(18, 22), m: 12e6, stay: { hue: { pick: HOTEL[4], m: 9e5 } } }, '14j': { ...H(), hb: null, stay: { vungtau: BOOK } }, '14k': H({ m: 62e5 }), '14l': H({ at: 'find', q: 'nha chi Lan' }) });
/* Xếp khung theo thứ tự người dùng đi qua, mã giữ nguyên */
const ORDER = '_ijpdlcomnbefgk';
document.querySelectorAll('.view.v12').forEach((v, id) => {
  const fig = v.closest('.shot'); fig.parentElement.append(...[...fig.parentElement.children].sort((x, y) => ORDER.indexOf(x.querySelector('.view').dataset.i) - ORDER.indexOf(y.querySelector('.view').dataset.i)));
});
document.querySelectorAll('.view.v12').forEach((v, id) => {
  v.innerHTML = `${sysbar}<div class="root"></div>${homebar}${v.innerHTML}`;
  const s = { id, at: 0, d: [], a: null, b: null, m: 0, n: 0, l: [], go: [], h1: '', h2: '', open: 0, find: 0, q: '', r: '', stay: {}, hb: null, ord: null, by: '', wait: 0, miss: 0, busy: false, ...structuredClone(SHOTS[v.dataset.i]) }, root = v.querySelector('.root'), cal = document.createElement('div'), $ = q => root.querySelector(q);
  const draw = (f, keep = true) => {
    const was = $('.road .mc')?.style.left, img = $('.pics')?.style.backgroundImage, top = keep && $('.body')?.scrollTop || 0, open = !!$('.sr');
    root.innerHTML = view(s); $('.slot')?.append(cal); $('.body').scrollTop = top;
    if (keep) $('.body').classList.add('calm'); if (img === $('.pics').style.backgroundImage) $('.pics').style.animation = 'none'; if (open && s.find) $('.sr').style.animation = 'none';
    const m = $('.road .mc'), to = m.style.left; if (was && was !== to) { m.style.left = was; m.getBoundingClientRect(); m.style.left = to; }
    if (f) $(f)?.focus({ preventScroll: true });
  };
  /* Tấm thứ tự: vẽ lại thì giữ chỗ cuộn, các dòng trượt từ chỗ cũ sang chỗ mới */
  const rows = () => [...root.querySelectorAll('.od li')];
  const redo = f => { const at = Object.fromEntries(rows().map(l => [l.dataset.k, l.getBoundingClientRect().top])), t = $('.od').scrollTop; draw(f); $('.od').style.animation = 'none'; $('.od').scrollTop = t; if (!matchMedia('(prefers-reduced-motion:reduce)').matches) rows().forEach(l => { const y = at[l.dataset.k] - l.getBoundingClientRect().top; if (y) l.animate([{ transform: `translateY(${y}px)` }, { transform: 'none' }], { duration: 260, easing: 'cubic-bezier(.2,0,0,1)' }); }); };
  const calc = f => { clearTimeout(s.t); s.wait = !!s.by; redo(f); if (s.by) s.t = setTimeout(() => { s.wait = 0; if (s.ord) $('.tipbox').innerHTML = hint(s); }, 600); };
  const shift = (i, j) => { s.ord.splice(j, 0, ...s.ord.splice(i, 1)); };
  /* Nơi ở: một điểm đến thì vào thẳng ô tìm hoặc giá đã lưu, nhiều điểm đến thì chọn nơi trước */
  const room = k => { const y = s.stay[k]; s.hb = { at: y ? 'price' : 'find', k, q: '', a: '', m: y?.m || 0, pick: y?.pick }; };
  const still = f => { draw(f); const p = $('.hb,.hs'); if (p) p.style.animation = 'none'; };
  const out = () => { s.hb = s.d.length > 1 && s.hb.at !== 'list' ? { at: 'list' } : null; draw(s.hb ? '.hb' : '[data-ht]'); };
  const stayDo = (w, x) => {
    const h = s.hb;
    if (w === 'shut') return out();
    if (w === 'back') return s.stay[h.k] && h.pick ? (h.at = 'price', draw('.hb')) : out();
    if (w === 'one') { room(x); return draw(s.hb.at === 'find' ? '.hs input' : '.hb'); }
    if (w === 'find') { h.at = 'find'; return draw('.hs input'); }
    if (w === 'pick') { h.pick = HOTEL[x]; h.at = 'price'; h.miss = 0; return draw('.hb .mny input'); }
    if (w === 'addr') { h.at = 'addr'; h.ok = h.miss = 0; return draw('.txt input'); }
    if (w === 'seek') { if (h.wait) return; h.wait = 1; h.miss = 0; still(); s.t = setTimeout(() => { if (s.hb !== h || h.at !== 'addr') return; h.wait = 0; h.ok = /\d+\s+\S+\s+\S+/.test(h.a); h.miss = !h.ok; still(h.ok ? '[data-w=here]' : '.txt input'); }, 900); return; }
    if (w === 'here') { h.pick = [clean(h.a), '', 1]; h.at = 'price'; h.miss = 0; return draw('.hb .mny input'); }
    if (w === 'save') { if (!h.m) { h.miss = 1; return still('.hb .mny input'); } s.stay[h.k] = { pick: h.pick, m: h.m }; return out(); }
    if (w === 'drop') { delete s.stay[h.k]; return out(); }
  };
  const go = at => { s.at = at; s.miss = 0; draw('h3', false); };
  mountDates(cal, { from: s.a, to: s.b });
  cal.addEventListener('dates', () => { const [a, b] = [...cal.querySelectorAll('.dr-f span')].map(x => x.textContent.split('/')).map(x => x.length === 3 ? new Date(+x[2], +x[1] - 1, +x[0]) : null); s.a = a; s.b = b; s.miss = over(s) ? 1 : 0; if (s.at === 1) $('.er').textContent = s.miss ? need(s) : ''; });
  v.addEventListener('click', e => {
    const b = e.target.closest('button,[data-x],[data-oc],[data-w]'); if (!b || !root.contains(b) || cal.contains(b)) return; const x = b.dataset;
    if (x.w) return stayDo(x.w, x.v);
    if ('ht' in x) { if (s.d.length > 1) s.hb = { at: 'list' }; else room(s.d[0]); draw(s.hb.at === 'find' ? '.hs input' : '.hb'); }
    else if (x.d) { if (!s.d.includes(x.d)) s.d.push(x.d); s.find = 0; s.miss = 0; draw('[data-go]'); }
    else if (x.off) { s.d = s.d.filter(k => k !== x.off); draw('.find'); }
    else if ('find' in x) { s.find = 1; s.q = s.r = ''; draw('.sr input'); }
    else if (x.z) { s.find = 1; s.q = ''; s.r = x.z; draw(`[data-r="${x.z}"]`); }
    else if ('shut' in x) { s.find = 0; draw('.find'); }
    else if ('r' in x) { s.r = x.r; draw(`[data-r="${x.r}"]`); $('.sl').scrollTop = 0; }
    else if ('od' in x) { s.ord = [...s.d]; s.by = s.go[1] || ''; s.wait = 0; draw('.od'); }
    else if ('oc' in x) { s.ord = null; draw('[data-od]'); }
    else if (x.mv) { const k = b.parentElement.dataset.k, i = s.ord.indexOf(k), j = i + +x.mv; shift(i, j); calc(`[data-k="${k}"] [data-mv="${j === 0 ? 1 : j === s.ord.length - 1 ? -1 : x.mv}"]`); }
    else if (x.by) { s.by = s.by === x.by ? '' : x.by; calc(`[data-by="${x.by}"]`); $('.od').scrollTop = 1e4; }
    else if ('sug' in x) { s.ord = best(s.ord, s.by); redo('[data-use]'); }
    else if ('use' in x) { s.d = s.ord; s.go[1] = s.by || undefined; s.ord = null; draw('[data-go]'); }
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
  v.addEventListener('pointerdown', e => {
    const h = e.target.closest('.mv'); if (!h || e.button) return; e.preventDefault();
    const l = h.parentElement, all = rows(), i = all.indexOf(l), H = all[1].offsetTop - all[0].offsetTop, y0 = e.clientY; let j = i;
    l.classList.add('lift'); h.setPointerCapture(e.pointerId);
    const move = m => { const y = Math.max(-i * H, Math.min((all.length - 1 - i) * H, m.clientY - y0)); j = i + Math.round(y / H); l.style.transform = `translateY(${y}px)`; all.forEach((o, n) => { if (o !== l) o.style.transform = n > i && n <= j ? `translateY(${-H}px)` : n < i && n >= j ? `translateY(${H}px)` : ''; }); };
    const end = () => { h.removeEventListener('pointermove', move); if (j !== i) { shift(i, j); calc(); } else redo(); };
    h.addEventListener('pointermove', move); h.addEventListener('pointerup', end, { once: true }); h.addEventListener('pointercancel', () => { j = i; end(); }, { once: true });
  });
  v.addEventListener('input', e => {
    const h = s.hb, end = q => { const i = $(q); i.setSelectionRange(i.value.length, i.value.length); };
    if (e.target.closest('.hs')) { h.q = e.target.value.trim(); $('.sl').innerHTML = stays(h); $('.sl').scrollTop = 0; return; }
    if (e.target.closest('.txt')) { h.a = e.target.value; if (h.ok || h.miss) { h.ok = h.miss = 0; still('.txt input'); end('.txt input'); } return; }
    if (e.target.closest('.hb')) { h.m = Math.min(999999999, +e.target.value.replace(/\D/g, '')); h.miss = 0; still('.hb .mny input'); return end('.hb .mny input'); }
    if (e.target.closest('.sr')) { s.q = e.target.value.trim(); $('.rg').hidden = !!s.q; $('.sl').innerHTML = list({ ...s, one: 1 }); $('.sl').scrollTop = 0; return; }
    if (!e.target.closest('.mny')) return;
    s.m = Math.min(999999999, +e.target.value.replace(/\D/g, '')); e.target.value = s.m ? vnd(s.m) : '';
    root.querySelectorAll('[data-m]').forEach(b => b.setAttribute('aria-pressed', s.m === b.dataset.m * 1e6));
    if (s.miss) { s.miss = 0; draw('.mny input'); const i = $('.mny input'); i.setSelectionRange(i.value.length, i.value.length); } else $('.each').textContent = each(s);
  });
  v.addEventListener('change', e => { const k = e.target.dataset.h; if (k) s[k] = e.target.value; });
  v.addEventListener('keydown', e => { if (e.key === 'Enter' && e.target.closest('.txt')) return stayDo('seek'); if (e.key !== 'Escape') return; if (s.hb) out(); else if (s.ord) { s.ord = null; draw('[data-od]'); } else if (s.find) { s.find = 0; draw('.find'); } else if (s.open) { s.open = 0; draw('[data-like]'); } });
  draw(); if (s.lift) { const [a, b] = rows(); b.classList.add('lift'); b.style.transform = 'translateY(-46px)'; a.style.transform = `translateY(${b.offsetTop - a.offsetTop}px)`; }
});
}
