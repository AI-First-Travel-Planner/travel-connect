/* AD-06 Danh mục tour. Quản trị viên nhập và sửa tour hiện ở mục Tour của app (RD-19). App không bán: chỉ dẫn tới trang nhà cung cấp nếu có link.
 * Bắt buộc: tên, điểm đến, nhà cung cấp, ít nhất một ảnh. Giá và thời lượng để trống thì app hiện "chưa xác định", không hiện 0 */
const CITY06 = ['Đà Nẵng', 'Hội An', 'Huế', 'Đà Lạt', 'Nha Trang', 'Vũng Tàu'];
/* n tên · c điểm đến · pv nhà cung cấp · web link trang nhà cung cấp · v giá mỗi khách (đồng) · len phút · ph ảnh, ảnh đầu là ảnh bìa · hi điểm nổi bật · txt mô tả · has đã gồm · not chưa gồm · at cập nhật · off đã ẩn */
STATE.tr = () => ({ tab: 0, f: null, er: {}, l: [
  { id: 'u1', n: 'Bán đảo Sơn Trà nửa ngày', c: 'Đà Nẵng', pv: 'Sơn Trà Travel', web: 'https://sontratravel.vn/ban-dao-nua-ngay', v: 455000, len: 240, ph: ['sontra', 'mykhe', 'danang'], hi: 'Lên đỉnh Bàn Cờ nhìn toàn cảnh thành phố và vịnh\nGhé chùa Linh Ứng và tượng Phật Bà cao 67 m\nĐi đường ven biển, dừng chụp ảnh ở ba điểm', txt: 'Xe đón buổi sáng, chạy vòng quanh bán đảo rồi về lại trung tâm trước giờ trưa. Nhịp đi nhẹ, hợp với người lớn tuổi và trẻ nhỏ.', has: 'Xe đưa đón, hướng dẫn viên, nước uống', not: 'Bữa trưa', at: '10/12' },
  { id: 'u2', n: 'Phố cổ lúc lên đèn', c: 'Hội An', pv: 'Hoài River Tours', web: 'https://hoairiver.vn/pho-co', v: 135000, len: null, ph: ['hoianst', 'hoian'], hi: '', txt: '', has: 'Hướng dẫn viên, vé thuyền, hoa đăng', not: 'Vé tham quan phố cổ', at: '08/12' },
  { id: 'u3', n: 'Đà Nẵng trong một ngày', c: 'Đà Nẵng', pv: 'Sơn Trà Travel', web: 'https://sontratravel.vn/mot-ngay', v: 425000, len: 480, ph: ['danang'], hi: '', txt: '', has: '', not: '', at: '08/12' },
  { id: 'u4', n: 'Hải đăng lúc mặt trời mọc', c: 'Vũng Tàu', pv: 'Vũng Tàu Xanh', web: 'https://vungtauxanh.vn/hai-dang', v: 180000, len: 150, ph: ['haidang', 'nhinhaidang'], hi: '', txt: '', has: '', not: '', at: '02/12' },
  { id: 'u5', n: 'Chèo thuyền quanh Hòn Bà', c: 'Vũng Tàu', pv: 'CLB chèo Bãi Sau', web: '', v: 350000, len: 180, ph: ['honba', 'baisau'], hi: '', txt: '', has: '', not: '', at: '28/11' },
  { id: 'u6', n: 'Lặn ngắm san hô Hòn Mun', c: 'Nha Trang', pv: 'Biển Xanh Diving', web: 'https://bienxanh.vn/hon-mun', v: null, len: 300, ph: ['nhatrang'], hi: '', txt: '', has: '', not: '', at: '20/11', off: 1 },
] });
const vnd06 = v => v == null ? 'chưa xác định' : v.toLocaleString('vi-VN') + ' đ';
const len06 = m => m == null ? 'chưa xác định' : m % 60 ? `${Math.floor(m / 60)} giờ ${m % 60} phút` : `${m / 60} giờ`;
const new06 = () => ({ id: '', n: '', c: '', pv: '', web: '', v: null, len: null, ph: [], hi: '', txt: '', has: '', not: '' });

SCREEN.tours = S => {
  const { tab, l } = S.tr, rows = l.filter(x => !!x.off === !!tab);
  const row = x => `<tr ${a('edit06', x.id)} tabindex="0"><td><span class="ct"><i style="background-image:url(photos/${x.ph[0]}.jpg)"></i><span><b>${esc(x.n)}</b>${esc(x.pv)}</span></span></td><td>${x.c}</td><td class="num">${vnd06(x.v)}</td><td>${len06(x.len)}</td><td>${x.web ? 'Có' : '<span class="tag">Không có</span>'}</td><td>${x.at}</td></tr>`;
  return shell(S, 'tours', `<header class="hd hd06"><div><h1>Tour</h1><p>Tour hiện ở mục Tour quanh điểm đến trong app. App không bán tour, chỉ dẫn người dùng tới trang nhà cung cấp.</p></div><button type="button" class="btn primary" ${a('edit06', '')}>${I('plus')}Thêm tour</button></header>
<div class="adtabs" role="tablist">${['Đang hiện', 'Đã ẩn'].map((t, i) => `<button type="button" role="tab" aria-selected="${i === tab}" ${a('tab06', i)}>${t} <em>${l.filter(x => !!x.off === !!i).length}</em></button>`).join('')}</div>
${rows.length ? `<table class="tb tb05"><thead><tr><th>Tour</th><th>Điểm đến</th><th class="num">Giá mỗi khách</th><th>Thời lượng</th><th>Trang nhà cung cấp</th><th>Cập nhật</th></tr></thead><tbody>${rows.map(row).join('')}</tbody></table>`
    : `<div class="empty">${LaCa.nv('chibi', 'hi', 'mc still')}<b>${tab ? 'Chưa có tour nào bị ẩn' : 'Chưa có tour nào'}</b><p>${tab ? 'Tour ẩn khỏi app sẽ nằm ở đây.' : 'Thêm tour để người dùng thấy ở mục Tour.'}</p></div>`}`);
};

/* Trang nhập và sửa: các trường bên trái, ảnh và việc lưu bên phải */
const fd06 = (S, k, label, el, hint = '') => `<label class="fd06"><small>${label}</small>${el}${S.tr.er[k] ? `<span class="bad06">${I('warning-circle', 1)}${S.tr.er[k]}</span>` : hint ? `<span class="ht06">${hint}</span>` : ''}</label>`;
const in06 = (S, k, ph = '', more = '') => `<input class="in" data-f="${k}" value="${esc(S.tr.f[k] ?? '')}" placeholder="${ph}" ${S.tr.er[k] ? 'aria-invalid="true"' : ''} ${more}>`;
const tx06 = (S, k, ph, r = 3) => `<textarea class="in" data-f="${k}" rows="${r}" placeholder="${ph}">${esc(S.tr.f[k])}</textarea>`;
SCREEN.tour06 = S => {
  const f = S.tr.f, old = S.tr.l.find(x => x.id === f.id);
  return shell(S, 'tours', `<header class="hd hd03">${ib('arrow-left', 'Quay lại', a('back'))}<div><h1>${old ? esc(old.n) : 'Thêm tour'}</h1><p>${old ? `${old.off ? 'Đang ẩn khỏi app' : 'Đang hiện trong app'} · cập nhật ${old.at}` : 'Tour hiện trong app ngay sau khi lưu.'}</p></div></header>
<div class="g03 g06"><div>
<section class="card03"><h2>Thông tin chính</h2>
${fd06(S, 'n', 'Tên tour', in06(S, 'n', 'Ví dụ: Bán đảo Sơn Trà nửa ngày', 'maxlength="80"'))}
<div class="two06">${fd06(S, 'c', 'Điểm đến', `<select class="in" data-f="c" ${S.tr.er.c ? 'aria-invalid="true"' : ''}><option value="">Chọn điểm đến</option>${CITY06.map(c => `<option ${c === f.c ? 'selected' : ''}>${c}</option>`).join('')}</select>`)}
${fd06(S, 'pv', 'Nhà cung cấp', in06(S, 'pv', 'Tên công ty hoặc người tổ chức'))}</div>
${fd06(S, 'web', 'Link trang nhà cung cấp', in06(S, 'web', 'https://…', 'type="url"'), 'Không bắt buộc. Có link thì app hiện nút "Xem trên trang nhà cung cấp".')}</section>
<section class="card03"><h2>Giá và thời lượng</h2><div class="two06">
${fd06(S, 'v', 'Giá mỗi khách (đồng)', in06(S, 'v', 'Ví dụ: 455000', 'inputmode="numeric"'), 'Để trống nếu chưa biết, app hiện "chưa xác định".')}
${fd06(S, 'len', 'Thời lượng (phút)', in06(S, 'len', 'Ví dụ: 240', 'inputmode="numeric"'), 'Để trống nếu nhà cung cấp chưa ghi.')}</div></section>
<section class="card03"><h2>Nội dung</h2>
${fd06(S, 'hi', 'Điểm nổi bật', tx06(S, 'hi', 'Mỗi dòng một điểm, tối đa 5 dòng'))}
${fd06(S, 'txt', 'Mô tả', tx06(S, 'txt', 'Tour đi thế nào, hợp với ai', 4))}
<div class="two06">${fd06(S, 'has', 'Giá đã gồm', tx06(S, 'has', 'Ví dụ: xe đưa đón, hướng dẫn viên', 2))}${fd06(S, 'not', 'Giá chưa gồm', tx06(S, 'not', 'Ví dụ: bữa trưa', 2))}</div></section>
</div><div>
<section class="card03"><h2>Ảnh <em>${f.ph.length}/5</em></h2><div class="ph06">${f.ph.map((p, i) => `<span style="background-image:url(photos/${p}.jpg)">${i ? '' : '<b>Ảnh bìa</b>'}${ib('x', `Bỏ ảnh ${i + 1}`, a('unpic06', i))}</span>`).join('')}${f.ph.length < 5 ? `<button type="button" ${a('pic06')}>${I('image')}Thêm ảnh</button>` : ''}</div>${S.tr.er.ph ? `<span class="bad06">${I('warning-circle', 1)}${S.tr.er.ph}</span>` : '<p class="foot">Ảnh đầu tiên là ảnh bìa trong danh sách tour.</p>'}</section>
<section class="card03 act03"><h2>Lưu</h2><button type="button" class="btn primary block" ${a('save06')}>${old ? 'Lưu thay đổi' : 'Lưu và hiện trong app'}</button>
${old ? `<button type="button" class="btn text block ${old.off ? '' : 'red03'}" ${a('hide06', old.id)}>${old.off ? 'Hiện lại trong app' : 'Ẩn khỏi app'}</button>` : `<button type="button" class="btn text block" ${a('back')}>Huỷ</button>`}
${old ? '<p class="foot">Người đã thêm tour này vào lịch vẫn giữ trong lịch của họ khi tour bị ẩn.</p>' : ''}</section></div></div>`);
};
/* Gõ hoặc chọn: ghi vào bản nháp, không vẽ lại để giữ con trỏ */
SCREEN.tour06.input = (app, el) => { const k = el.dataset.f; if (k) app.S.tr.f[k] = el.value; };

const num06 = t => { const s = String(t ?? '').replace(/\D/g, ''); return s ? +s : null; };
Object.assign(ACT, {
  tab06(app, i) { app.S.tr.tab = i; app.draw(); },
  edit06(app, id) { const x = app.S.tr.l.find(y => y.id === id); Object.assign(app.S.tr, { f: x ? { ...x, ph: [...x.ph] } : new06(), er: {} }); app.stack.push({ n: 'tour06' }); app.draw(); },
  pic06(app) { const f = app.S.tr.f, pool = ['danang', 'mykhe', 'sontra', 'hoian', 'hue', 'dalat', 'nhatrang', 'vungtau'].filter(p => !f.ph.includes(p)); f.ph.push(pool[0]); delete app.S.tr.er.ph; app.draw(); },
  unpic06(app, i) { app.S.tr.f.ph.splice(i, 1); app.draw(); },
  save06(app) {
    const { tr } = app.S, f = tr.f, er = {};
    if (!f.n.trim()) er.n = 'Nhập tên tour';
    if (!f.c) er.c = 'Chọn điểm đến';
    if (!f.pv.trim()) er.pv = 'Nhập nhà cung cấp';
    if (f.web.trim() && !/^https?:\/\/\S+\.\S+/.test(f.web.trim())) er.web = 'Link phải bắt đầu bằng https://';
    if (!f.ph.length) er.ph = 'Thêm ít nhất một ảnh';
    tr.er = er;
    if (Object.keys(er).length) { app.draw(); if (!app.quiet) app.el.querySelector('[aria-invalid=true]')?.focus(); return; }
    const x = { ...f, n: f.n.trim(), v: num06(f.v), len: num06(f.len), at: 'Hôm nay' }, i = tr.l.findIndex(y => y.id === f.id);
    if (i < 0) { x.id = 'u' + (tr.l.length + 1); tr.l.unshift(x); } else tr.l[i] = x;
    app.stack = [{ n: 'tours' }]; tr.tab = x.off ? 1 : 0; app.draw();
    app.toast(i < 0 ? `Đã thêm ${x.n}. Tour đã hiện trong app` : 'Đã lưu thay đổi');
  },
  hide06(app, id) {
    const x = app.S.tr.l.find(y => y.id === id); x.off = x.off ? 0 : 1;
    app.stack = [{ n: 'tours' }]; app.draw();
    app.toast(x.off ? `Đã ẩn ${x.n} khỏi app` : `Đã hiện lại ${x.n} trong app`, () => { x.off = x.off ? 0 : 1; });
  },
});
MAN.push(['06', 'Danh mục tour', 'tours', [
  ['', 'Tour đang hiện'],
  ['b', 'Sửa tour', app => ACT.edit06(app, 'u1')],
  ['c', 'Thêm tour: lưu khi còn thiếu', app => { ACT.edit06(app, ''); app.S.tr.f.n = 'Ẩm thực đêm chợ Đà Lạt'; ACT.save06(app); }],
  ['d', 'Lưu xong, về danh sách', app => { ACT.edit06(app, 'u2'); ACT.save06(app); }],
  ['e', 'Tour đã ẩn', app => ACT.tab06(app, 1)],
]]);
