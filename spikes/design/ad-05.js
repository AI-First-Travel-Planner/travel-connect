/* AD-05 Đóng góp địa điểm. Ba loại người dùng gửi từ app: địa điểm mới (RD-42), đề xuất sửa và báo đóng cửa (RD-06).
 * Mở từng mục để duyệt. Chưa nhận thì chọn lý do; người gửi thấy đúng câu đó ở Đóng góp của tôi. Xử lý xong thì mục rời hàng chờ, lịch sử xem ở Nhật ký thao tác */
const TAB05 = ['Địa điểm mới', 'Đề xuất sửa', 'Báo đóng cửa'];
/* Lý do chưa nhận, viết thành câu gửi người dùng */
const NO05 = [
  ['Link không còn mở được nên chưa xác minh được nơi này.', 'Nơi này đã có trong ứng dụng.', 'Chưa đủ thông tin để xác minh nơi này.', 'Đánh giá hoặc ảnh chưa phù hợp quy tắc cộng đồng.'],
  ['Thông tin hiện tại vẫn đúng.', 'Chưa đủ căn cứ để sửa thông tin này.'],
];
/* t: loại · n: tên nơi · by: người gửi · got: số đóng góp đã nhận trước đây · h: gửi cách đây mấy giờ
 * Địa điểm mới: k loại, ad địa chỉ đọc từ link, pin nơi ghim, link, ph ảnh, txt đánh giá, s sao, dup nơi có thể trùng
 * Đề xuất sửa: f mục, old giá trị hiện tại, nw giá trị đề xuất · Báo đóng cửa: rs các lựa chọn và số lượt */
STATE.pc = () => ({ tab: 0, l: [
  { id: 'p1', t: 0, n: 'Ốc Bà Bảy', k: 'Ăn uống', ad: '45 Nguyễn Văn Thoại, Sơn Trà, Đà Nẵng', link: 'maps.app.goo.gl/OcBaBay', ph: ['banhkhot'], txt: 'Ốc tươi, nước chấm ngon. Nên tới trước 18 giờ.', s: 4, by: 'Minh Anh', got: 3, h: 3 },
  { id: 'p2', t: 0, n: 'Cà phê Hẻm Gác', k: null, pin: 'Ghim trên bản đồ, gần chợ Đà Lạt', ph: ['dalat'], txt: '', by: 'Quốc Huy', got: 0, h: 26, dup: 'Cà phê Gác Đà Lạt, cách 80 m' },
  { id: 'p3', t: 1, n: 'Mì Quảng Bà Mua', f: 'Giờ mở cửa', old: '06:00–21:00', nw: '06:30–21:30, nghỉ thứ Hai', txt: 'Quán đổi giờ từ đầu tháng 12, có dán giấy ở cửa.', ph: ['miquang'], by: 'Thu Hà', got: 5, h: 8 },
  { id: 'p4', t: 1, n: 'Chùa Linh Ứng', f: 'Giá', old: 'chưa xác định', nw: 'Miễn phí vào cửa', txt: '', ph: ['sontra'], by: 'Nam Phong', got: 1, h: 30 },
  { id: 'p5', t: 2, n: 'Quán chay Liên Hoa', rs: [['Đóng cửa hẳn', 2], ['Tạm đóng cửa', 1]], ph: ['hue'], by: '3 người báo', h: 12 },
] });
const find05 = (S, id) => S.pc.l.find(x => x.id === id);
const pic05 = x => `<i style="background-image:url(photos/${x.ph[0]}.jpg)"></i>`;

SCREEN.places = S => {
  const { tab, l } = S.pc, rows = l.filter(x => x.t === tab);
  const head = [
    '<th>Địa điểm</th><th>Loại</th><th>Người gửi</th><th>Gửi lúc</th>',
    '<th>Địa điểm</th><th>Mục sửa</th><th>Đề xuất</th><th>Người gửi</th><th>Gửi lúc</th>',
    '<th>Địa điểm</th><th>Báo nhiều nhất</th><th class="num">Lượt báo</th><th>Báo lần đầu</th>'][tab];
  const row = x => `<tr ${a('open', 'place05', 'Chi tiết đóng góp', x.id)} tabindex="0"><td><span class="ct">${pic05(x)}<span><b>${esc(x.n)}</b>${x.t ? '' : x.ad || x.pin}</span></span></td>${[
    () => `<td>${x.k || 'chưa xác định'}${x.dup ? ' <span class="tag hid">Có thể trùng</span>' : ''}</td><td>${x.by}</td><td>${ago02(x.h)}</td>`,
    () => `<td>${x.f}</td><td>${esc(x.nw)}</td><td>${x.by}</td><td>${ago02(x.h)}</td>`,
    () => `<td>${x.rs[0][0]}</td><td class="num"><b>${x.rs.reduce((s, r) => s + r[1], 0)}</b></td><td>${ago02(x.h)}</td>`][x.t]()}</tr>`;
  return shell(S, 'places', `<header class="hd"><h1>Đóng góp địa điểm</h1><p>Địa điểm mới, đề xuất sửa và báo đóng cửa do người dùng gửi. Duyệt xong thì người gửi nhận thông báo.</p></header>
<div class="adtabs" role="tablist">${TAB05.map((t, i) => { const n = l.filter(x => x.t === i).length; return `<button type="button" role="tab" aria-selected="${i === tab}" ${a('tab05', i)}>${t}${n ? ` <em>${n}</em>` : ''}</button>`; }).join('')}</div>
${rows.length ? `<table class="tb tb05"><thead><tr>${head}</tr></thead><tbody>${rows.map(row).join('')}</tbody></table>`
    : `<div class="empty">${LaCa.nv('chibi', 'happy', 'mc still')}<b>Không còn mục nào chờ duyệt</b><p>${TAB05[tab]} người dùng gửi sẽ hiện ở đây.</p></div>`}`);
};

/* Chi tiết: nội dung gửi bên trái, người gửi và việc xử lý bên phải */
SCREEN.place05 = (S, id) => {
  const x = find05(S, id), btn = (c, ic, t, act) => `<button type="button" class="btn ${c} block" ${act}>${ic ? I(ic) : ''}${t}</button>`;
  const body = [
    () => `<section class="card03"><h2>Địa điểm được gửi</h2><div class="post03">${pic05(x)}</div>
<dl class="kv05"><dt>Tên</dt><dd>${esc(x.n)}</dd><dt>Loại</dt><dd>${x.k || 'chưa xác định'}</dd><dt>${x.link ? 'Địa chỉ' : 'Vị trí'}</dt><dd>${x.ad || x.pin}</dd>${x.link ? `<dt>Link</dt><dd><a class="lk05" href="#" onclick="return false">${I('link-simple')}${x.link}${I('arrow-square-out')}</a></dd>` : ''}</dl>
${x.dup ? `<p class="warn03">${I('warning', 1)}Có thể trùng với nơi đã có: ${x.dup}</p>` : ''}</section>
<section class="card03"><h2>Đánh giá kèm theo</h2>${x.txt ? `<p class="star05">${I('star', 1)}${x.s}</p><blockquote class="q03">${esc(x.txt)}</blockquote>` : '<p class="foot">Người gửi không viết đánh giá.</p>'}<p class="foot">Đánh giá và ảnh hiện công khai sau khi địa điểm được duyệt.</p></section>`,
    () => `<section class="card03"><h2>Đề xuất sửa: ${x.f}</h2><p class="at03">${I('map-pin')}${esc(x.n)}</p>
<div class="ba05"><div><small>Hiện tại</small><b>${esc(x.old)}</b></div>${I('arrow-right')}<div class="nw05"><small>Đề xuất</small><b>${esc(x.nw)}</b></div></div>
${x.txt ? `<blockquote class="q03">${esc(x.txt)}</blockquote>` : '<p class="foot">Người gửi không ghi thêm.</p>'}</section>`,
    () => { const top = Math.max(...x.rs.map(r => r[1])); return `<section class="card03"><h2>Báo đóng cửa <em>${x.rs.reduce((s, r) => s + r[1], 0)} lượt</em></h2><p class="at03">${I('map-pin')}${esc(x.n)}</p><div class="post03">${pic05(x)}</div>
<ul class="rs03">${x.rs.map(([t, n]) => `<li><span>${t}</span><i><b style="width:${n / top * 100}%"></b></i><span class="num">${n}</span></li>`).join('')}</ul></section>`; },
  ][x.t]();
  const act = [
    () => btn('primary', 'seal-check', 'Duyệt, đưa lên ứng dụng', a('ok05', id)) + btn('text', '', 'Chưa nhận', a('ask05', id)),
    () => btn('primary', 'check', `Áp dụng: sửa ${x.f.toLowerCase()}`, a('ok05', id)) + btn('text', '', 'Chưa nhận', a('ask05', id)),
    () => btn('primary', 'clock', 'Đánh dấu tạm đóng cửa', a('shut05', id, 0)) + btn('tonal', '', 'Đóng cửa hẳn, gỡ khỏi gợi ý', a('shut05', id, 1)) + btn('text', '', 'Vẫn hoạt động, giữ nguyên', a('shut05', id, 2)),
  ][x.t]();
  return shell(S, 'places', `<header class="hd hd03">${ib('arrow-left', 'Quay lại', a('back'))}<div><h1>${esc(x.n)}</h1><p>${TAB05[x.t]} · gửi ${ago02(x.h)}</p></div></header>
<div class="g03"><div>${body}</div><div>
${x.t < 2 ? `<section class="card03 who03"><h2>Người gửi</h2><p class="pf03"><span class="av">${ini03(x.by)}</span><span><b>${esc(x.by)}</b>${x.got ? `${x.got} đóng góp đã được nhận` : 'Lần đầu đóng góp'}</span></p></section>` : ''}
<section class="card03 act03"><h2>Xử lý</h2>${act}<p class="foot">${x.t < 2 ? 'Xử lý xong, người gửi nhận thông báo kết quả.' : 'Xử lý xong, người báo nhận thông báo kết quả.'}</p></section></div></div>`);
};

/* Chưa nhận: chọn một lý do, người gửi thấy đúng câu này */
OVER.ask05 = (S, id) => {
  const x = find05(S, id);
  return `<section class="dlg" role="dialog" aria-label="Lý do chưa nhận"><h2>Lý do chưa nhận</h2><p>${esc(x.by)} sẽ thấy câu này ở Đóng góp của tôi.</p><div class="rd05" role="radiogroup">${NO05[x.t].map((t, i) => `<label><input type="radio" name="no05" value="${i}" ${i ? '' : 'checked'}>${t}</label>`).join('')}</div><div class="row03"><button type="button" class="btn text" ${a('close')}>Huỷ</button><button type="button" class="btn primary" ${a('no05', id)}>Gửi lý do</button></div></section>`;
};

const done05 = (app, id, msg) => {
  const l = app.S.pc.l, i = l.findIndex(x => x.id === id), x = l[i];
  l.splice(i, 1); app.close(); app.stack = [{ n: 'places' }]; app.draw();
  app.toast(msg, () => l.splice(i, 0, x));
};
Object.assign(ACT, {
  tab05(app, i) { app.S.pc.tab = i; app.draw(); },
  ask05(app, id) { app.open('ask05', id); },
  ok05(app, id) { const x = find05(app.S, id); done05(app, id, x.t ? `Đã sửa ${x.f.toLowerCase()} của ${x.n}. Đã báo cho ${x.by}` : `Đã đưa ${x.n} lên ứng dụng. Đã báo cho ${x.by}`); },
  no05(app, id) { done05(app, id, `Đã gửi lý do chưa nhận cho ${find05(app.S, id).by}`); },
  shut05(app, id, k) { const x = find05(app.S, id); done05(app, id, `${['Đã đánh dấu tạm đóng cửa', 'Đã gỡ khỏi gợi ý', 'Đã giữ nguyên'][k]}: ${x.n}. Đã báo cho người báo`); },
});
MAN.push(['05', 'Đóng góp địa điểm', 'places', [
  ['', 'Địa điểm mới chờ duyệt'],
  ['b', 'Chi tiết địa điểm mới', app => ACT.open(app, 'place05', '', 'p1')],
  ['c', 'Chưa nhận: chọn lý do', app => { ACT.open(app, 'place05', '', 'p2'); ACT.ask05(app, 'p2'); }],
  ['d', 'Đề xuất sửa giờ mở cửa', app => { ACT.tab05(app, 1); ACT.open(app, 'place05', '', 'p3'); }],
  ['e', 'Báo đóng cửa', app => { ACT.tab05(app, 2); ACT.open(app, 'place05', '', 'p5'); }],
  ['f', 'Duyệt xong, về hàng chờ', app => { ACT.open(app, 'place05', '', 'p1'); ACT.ok05(app, 'p1'); }],
]]);
