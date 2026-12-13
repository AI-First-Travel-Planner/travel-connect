/* PROTOTYPE, bỏ sau khi duyệt luồng. Câu hỏi: đi hết từng luồng thuận bằng các khung đã vẽ thì có mạch lạc không?
 * Không vẽ lại màn nào: hiện từng khung của screens.js, thêm đường đi giữa các khung. Trạng thái chỉ ở bộ nhớ, tải lại trang là về đầu.
 * Mỗi luồng: khung mở đầu, rồi Trang chủ, lịch trình, chi phí, danh sách chuyến, tài khoản đang dùng. Đổi luồng bằng địa chỉ: ?luong=1 tới ?luong=7 */
(() => {
const JOBS = [
  ['01', { home: '51b', trip: '20', cost: '22', list: '11b', me: '42c' }], // 1. Người mới tạo chuyến đầu tiên
  ['51b', { home: '51b', trip: '20', cost: '22', list: '11b', me: '42' }], // 2. Nhờ trợ lý AI lên lịch
  ['51', { home: '51', trip: '20m', cost: '22', list: '11', me: '42' }], // 3. Chỉnh lịch trước chuyến đi
  ['51e', { home: '51e', trip: '33f', cost: '23', list: '11c', me: '42' }], // 4. Đang đi và ghi chi tiêu
  ['49', { home: '51', trip: '49', cost: '23', list: '11k', me: '42' }], // 5. Vào chuyến của bạn bè và chia tiền
  ['52e', { home: '51', trip: '20', cost: '22', list: '11k', me: '42' }], // 6. Khám phá và đăng lên Cộng đồng
  ['51', { home: '51', trip: '20', cost: '22', list: '11', me: '42' }] // 7. Hồ sơ và tài khoản
];
const $ = q => document.querySelector(q), [first, use] = JOBS[new URLSearchParams(location.search).get('luong') - 1] || JOBS[0];
let at = '', past = [], wait = 0;
const board = $('#board'), toast = document.createElement('div');
toast.id = 'toast'; toast.hidden = true; toast.setAttribute('role', 'status'); document.body.append(toast);

/* Trò chuyện mẫu nói về Đà Lạt, các màn sau là Vũng Tàu: đổi chữ ở đây cho một mạch, không đổi mockup */
document.querySelectorAll('#scr-app-15 .shot').forEach(f => { f.innerHTML = f.innerHTML.replaceAll('Đà Lạt', 'Vũng Tàu').replaceAll('25/12/2026', '18/12/2026').replaceAll('27/12/2026', '20/12/2026'); });
document.querySelectorAll('#scr-app-05 .shot:not([id]),#scr-app-53 .shot:not([id])').forEach(f => f.querySelectorAll('input').forEach(i => { if (i.type === 'email') i.value = 'minhanh@example.com'; if (i.type === 'password') i.value = 'dulich2026'; }));

const frame = c => /\d$/.test(c) ? $(`#scr-app-${c}>.shot:not([id])`) : $(`#scr-app-${c}`), view = () => frame(at).querySelector('.view');
const say = t => { toast.textContent = t; toast.hidden = false; clearTimeout(say.t); say.t = setTimeout(() => { toast.hidden = true; }, 3200); };
const show = c => {
  const f = frame(c); if (f.querySelector('.todo')) return say(`Màn này chưa vẽ (SCR-APP-${c}).`), false;
  clearTimeout(wait); wait = 0; if (at) frame(at).classList.remove('on'); at = c; f.classList.add('on');
  toEnd(); chatEnd(); seeNow(); const v = view();
  if (c === '01') later('02', 2400); if (c === '15c') later('15d', 1600); if (c === '16') v.querySelector('.whero').click();
  if (c === '28') { const s = S28[v.dataset.s], n = I20[frame(use.trip).querySelector('.view').dataset.s].sub.match(/(\d+) người/); if (n) { s.n = s.old.n = +n[1]; put28(v); } }
  return true;
};
const go = c => { const was = at; if (c !== at && show(c)) past.push(was); }, swap = c => c !== at && show(c), root = c => { past = []; if (c !== at) show(c); };
const home = () => root(use.home), later = (c, ms) => { clearTimeout(wait); wait = setTimeout(() => { wait = 0; swap(c); }, ms); }, goBack = () => past.length ? show(past.pop()) : home();

/* Đường đi: khung · bộ chọn · chữ trên nút (rỗng là nút nào cũng được) · mở gì */
const trip = () => go(use.trip), form = () => go('12'), tick = (yes, no) => () => view().querySelector('.agree input').checked ? yes() : no();
const WAYS = [
  [/^02$/, '.primary', '', () => swap('03')], [/^03$/, '.primary', '', () => swap('04')], [/^04$/, '.primary', '', () => root('05')],
  [/^05/, 'button', /^Đăng nhập/, () => { Object.assign(use, { home: '51', list: '11', me: '42' }); home(); }], [/^05/, 'button', /^Tạo tài khoản/, () => go('53')], [/^05/, 'button', /^Quên/, () => go('54')], [/^(05|53)/, '.google', '', () => go('10')],
  [/^53/, '.primary', '', tick(() => go('55'), () => swap('53f'))], [/^53/, 'button', /^Đăng nhập/, () => root('05')], [/^10/, '.go-on', '', tick(home, () => {})], [/^54$/, '.primary', '', () => swap('54b')], [/^54b/, '.primary', '', () => root('05')], [/^55/, '.primary,.text', '', home],
  [/./, '.bottomnav button', '', b => [home, () => root('52e'), form, () => root(use.list), () => root(use.me)][[...b.parentElement.querySelectorAll('button')].indexOf(b)]()],
  [/^51/, 'button.asst,.ask', '', () => go('15')], [/^51/, '[data-go="4"]', '', () => root(use.me)], [/^51/, '.pend', '', () => go('16')], [/^51/, '.tl-trip,.drop .primary', '', trip], [/^51/, 'button', /^Lịch hôm nay/, trip], [/^51/, 'button', /^Xem bản đồ/, () => go('21')],
  [/^51/, 'button', /^Xem tất cả/, () => root(use.list)], [/^51/, 'button', /^Chọn phương án/, () => go('19')], [/^51/, '.idea,.kinds button,.camp .go,.track button', '', form],
  [/^52/, '.q', '', () => go('52b')], [/^52/, 'button', /^Xem bản đồ/, () => go('52g')], [/^52/, 'button', /^Lên lịch đi/, form], [/^52/, 'button', /^Đã lưu/, () => go('36')], [/^52/, 'button', /^Cộng đồng/, () => go('37')], [/^52/, 'button', /^(Vào cửa|Mở tới|Di tích|Ăn uống \d|Biển, thiên)|^Xem tất cả/, () => go('52h')],
  [/^11/, '.open', /Vũng Tàu/, trip], [/^11/, '.jsaved', '', () => go('36')], [/^11/, 'button', /^Tạo chuyến/, form],
  [/^12/, '[data-go]', /^Đang gửi/, () => later('16', 900)],
  [/^15/, 'button', /^Điền biểu mẫu/, form], [/^15/, '.tries button', /Hội An/, () => swap('15f')], [/^15/, '.tries button', /3 ngày/, () => swap('15c')], [/^15d/, '.pickday', '', () => swap('15e')], [/^15e/, '.brief .primary', '', () => go('16')], [/^15f/, '.chip', /^Lên lịch/, form],
  [/^16/, '.wbody button', '', () => { use.home = '51d'; home(); }],
  [/^19/, '.foot19 .primary', '', () => { const v = view(), k = at19(v), c = C19[v.dataset.c].list[k], p = frame('20b').querySelector('.view'); I20[p.dataset.s].sub = `Lịch ${k + 1}, ${dong(c[0])} ước tính`; draw20(p); go('20b'); }],
  [/^20b/, '.pre20 .primary', '', () => { Object.assign(use, { home: '51', list: '11', me: '42' }); past = [use.home]; show(use.trip); }], [/^20b/, '.pre20 .text', '', goBack],
  [/^(20|33f|49)/, '.acts20 button', /^Tạo lại lịch/, () => go('16')], [/^28/, '[data-go=save]', '', () => { if (view().querySelector('.a28')) return; const n = S28[view().dataset.s].n, p = frame(use.trip).querySelector('.view'), h = I20[p.dataset.s]; h.sub = h.sub.replace(/\d+ người/, `${n} người`); draw20(p); clearTimeout(wait); wait = setTimeout(() => { wait = 0; goBack(); }, 1500); }], [/^28/, '[data-go=keep]', '', () => goBack()], [/^28/, '[data-go=new]', '', () => go('16')], [/^33/, '.text', /^Để sau/, goBack],
  [/^42/, '.arow', /^Đăng nhập và/, () => go('45')], [/^42/, '.arow', /^Dữ liệu/, () => go('46')], [/^42/, 'button', /^Điều khoản/, () => go('09')], [/^42/, 'button', /^Thông tin ứng dụng/, () => go('43')], [/^42/, '.jdlg .destructive', '', () => root('05')], [/^42/, '[data-tile42=trip]', '', () => go(use.list)], [/^42/, '[data-tile42=keep]', '', () => go('36')], [/^42/, '.go42 .btn', '', () => go('12')],
  [/^49/, 'button', /^Để sau/, home]
];
const label = b => (b.getAttribute('aria-label') || b.textContent).replace(/\s+/g, ' ').trim();
/* Nút có sẵn trong mockup đưa tới một cụm khung bằng scrollIntoView: ở đây thì mở khung đó */
document.querySelectorAll('.col').forEach(c => { c.scrollIntoView = () => { const n = c.id.slice(8), tab = { 20: use.trip, 21: '21', 22: use.cost }[n]; tab ? swap(tab) : go(n === '33' ? '33b' : n); }; });
/* Chụp khung trước khi nút chạy; chạy xong mà khung không đổi và không có đường đi thì là nút chưa nối, riêng Quay lại thì về màn trước */
let was = null;
window.addEventListener('click', e => {
  const b = e.target.closest?.('#board button,#board a,#board input'); was = null; if (!b) return;
  const a = b.matches('a[href^="#scr-app-"]') && b.hash.slice(9); if (a) { e.preventDefault(); e.stopPropagation(); return go(a); }
  was = { at, b, t: label(b), html: frame(at).innerHTML, ways: WAYS.filter(([f, sel]) => f.test(at) && b.matches(sel)) };
}, true);
window.addEventListener('click', () => {
  const w = was; was = null; if (!w) return;
  if (at === w.at) {
    const way = w.ways.find(([, , t]) => !t || t.test(w.t) || (w.b.isConnected ? t.test(label(w.b)) : t.test(label(view().querySelector('[data-go]') || w.b))));
    if (way) way[3](w.b);
    else if (frame(at).innerHTML === w.html && !w.b.matches('[type=submit],form button:not([type]),input,a,.splash,[aria-selected=true],[aria-pressed=true],[aria-checked=true],.pinx,.pin21,.card21,[data-z],[data-fit]')) /^Quay lại/.test(w.t) ? goBack() : say('Nút này chưa nối trong prototype.');
  }
});
document.addEventListener('submit', e => { if (at.startsWith('15')) { e.preventDefault(); swap('15c'); } });
/* Chờ tạo lịch xong thì tự mở So sánh */
setInterval(() => { if (at === '16' && !wait && /^Đang mở/.test(view().querySelector('.wnote').textContent)) later('19', 900); }, 300);

/* Trên máy tính: khung máy co theo chiều cao cửa sổ. Trên điện thoại: phủ kín màn hình */
const fit = () => { const slim = innerWidth <= 500; document.body.classList.toggle('slim', slim); board.style.zoom = slim ? innerWidth / 360 : Math.min(1, (innerHeight - 64) / 780); board.style.setProperty('--h', `${slim ? innerHeight * 360 / innerWidth : 780}px`); }; addEventListener('resize', fit); fit();
addEventListener('load', () => show(first));
})();
