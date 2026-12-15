/* AD-07 Danh mục sự kiện. Quản trị viên nhập và sửa sự kiện hiện ở lớp Sự kiện của bản đồ và trang sự kiện trong app (RD-25).
 * Lịch có năm kiểu: chưa công bố, một ngày, từ ngày đến ngày, hằng tuần, hằng tháng theo âm lịch. Giờ và phí để trống thì app hiện "chưa xác định".
 * Sự kiện đã qua ngày kết thúc tự rời app và nằm ở tab Đã kết thúc */
const KIND07 = ['Biểu diễn', 'Lễ hội', 'Ngắm cảnh', 'Ẩm thực', 'Âm nhạc', 'Triển lãm'];
const SK07 = [['tba', 'Chưa công bố'], ['day', 'Một ngày'], ['range', 'Từ ngày đến ngày'], ['week', 'Hằng tuần'], ['moon', 'Hằng tháng âm lịch']];
const WD07 = ['Thứ hai', 'Thứ ba', 'Thứ tư', 'Thứ năm', 'Thứ sáu', 'Thứ bảy', 'Chủ nhật'];
const TODAY07 = '2026-12-15';
/* n tên · k loại · c điểm đến · at nơi tổ chức · org ban tổ chức · web link · ph ảnh · sk kiểu lịch · d1 d2 ngày (yyyy-mm-dd) · wd các thứ (0 là thứ hai) · md ngày âm
 * t1 t2 giờ · all cả ngày · fk phí: free, paid, unk · fee số tiền · sum tóm tắt · txt mô tả · tip mẹo · go số người tham gia · at2 cập nhật · off đã ẩn */
const ev07 = x => ({ org: '', web: '', d1: '', d2: '', wd: [], md: '', t1: '', t2: '', all: false, fk: 'unk', fee: '', sum: '', txt: '', tip: '', go: 0, ...x });
STATE.ev = () => ({ tab: 0, f: null, er: {}, l: [
  ev07({ id: 'e1', n: 'Cầu Rồng phun lửa', k: 'Biểu diễn', c: 'Đà Nẵng', at: 'Cầu Rồng', org: 'Ban quản lý cầu Rồng', ph: ['danang'], sk: 'week', wd: [5, 6], t1: '21:00', t2: '21:15', fk: 'free', sum: 'Đầu rồng phun lửa rồi phun nước, ngay trên sông Hàn.', tip: 'Tới sớm 30 phút để có chỗ đứng gần đầu rồng', go: 128, at2: '12/12' }),
  ev07({ id: 'e2', n: 'Đêm phố cổ thả đèn hoa đăng', k: 'Lễ hội', c: 'Hội An', at: 'Phố cổ', ph: ['hoianst', 'hoian'], sk: 'moon', md: '14', t1: '18:00', t2: '21:30', sum: 'Phố cổ tắt bớt đèn điện, thắp đèn lồng và thả hoa đăng trên sông Hoài.', tip: 'Đẹp nhất sau 19:00, khi phố tắt bớt đèn điện', go: 76, at2: '10/12' }),
  ev07({ id: 'e3', n: 'Không gian đèn lồng sông Hoài', k: 'Triển lãm', c: 'Hội An', at: 'Chùa Cầu', org: 'Trung tâm Văn hoá Hội An', web: 'https://vanhoahoian.vn/den-long', ph: ['hoian'], sk: 'range', d1: '2026-12-07', d2: '2027-02-20', all: true, fk: 'free', go: 213, at2: '06/12' }),
  ev07({ id: 'e4', n: 'Ngắm bình minh trên Hải đăng', k: 'Ngắm cảnh', c: 'Vũng Tàu', at: 'Hải đăng', ph: ['haidang'], sk: 'week', wd: [5, 6], t1: '05:30', t2: '06:30', go: 19, at2: '02/12' }),
  ev07({ id: 'e5', n: 'Tuần lễ ẩm thực biển', k: 'Ẩm thực', c: 'Vũng Tàu', at: 'Bãi Sau', ph: ['banhkhot'], sk: 'tba', sum: 'Các quầy món biển và bánh khọt bên Bãi Sau.', at2: '01/12' }),
  ev07({ id: 'e6', n: 'Đêm nhạc bên sông Hương', k: 'Âm nhạc', c: 'Huế', at: 'Đại Nội', ph: ['hue'], sk: 'tba', go: 8, at2: '28/11' }),
  ev07({ id: 'e7', n: 'Đêm pháo hoa bên sông Hàn', k: 'Lễ hội', c: 'Đà Nẵng', at: 'Bờ sông Hàn', ph: ['danang'], sk: 'range', d1: '2026-06-01', d2: '2026-07-12', t1: '20:00', t2: '22:00', fk: 'paid', fee: '300000', go: 540, at2: '15/05' }),
] });
const dmy07 = s => s ? s.split('-').reverse().join('/') : '';
const end07 = x => x.sk === 'day' ? x.d1 : x.sk === 'range' ? x.d2 : '';
const over07 = x => !!end07(x) && end07(x) < TODAY07;
const when07 = x => ({ tba: 'chưa xác định', day: dmy07(x.d1), range: `${dmy07(x.d1)} – ${dmy07(x.d2)}`, week: `${x.wd.map(i => WD07[i]).join(', ')} hằng tuần`, moon: `Ngày ${x.md} âm lịch hằng tháng` })[x.sk];
const time07 = x => x.all ? 'Cả ngày' : x.t1 ? `${x.t1}${x.t2 ? '–' + x.t2 : ''}` : 'chưa xác định';
const fee07 = x => x.fk === 'free' ? 'Miễn phí' : x.fk === 'paid' && x.fee ? (+x.fee).toLocaleString('vi-VN') + ' đ' : 'chưa xác định';
const tab07 = (x, i) => i === 2 ? !!x.off : !x.off && over07(x) === (i === 1);

SCREEN.events = S => {
  const { tab, l } = S.ev, rows = l.filter(x => tab07(x, tab));
  const row = x => `<tr ${a('edit07', x.id)} tabindex="0"><td><span class="ct"><i style="background-image:url(photos/${x.ph[0]}.jpg)"></i><span><b>${esc(x.n)}</b>${esc(x.at)}, ${x.c}</span></span></td><td>${x.k}</td><td>${when07(x)}</td><td>${time07(x)}</td><td>${fee07(x)}</td><td class="num"><b>${x.go}</b></td></tr>`;
  return shell(S, 'events', `<header class="hd hd06"><div><h1>Sự kiện</h1><p>Sự kiện hiện ở lớp Sự kiện của bản đồ và trang sự kiện trong app. Người dùng tham gia, lưu hoặc thêm vào chuyến đúng ngày diễn ra.</p></div><button type="button" class="btn primary" ${a('edit07', '')}>${I('plus')}Thêm sự kiện</button></header>
<div class="adtabs" role="tablist">${['Đang hiện', 'Đã kết thúc', 'Đã ẩn'].map((t, i) => `<button type="button" role="tab" aria-selected="${i === tab}" ${a('tab07', i)}>${t} <em>${l.filter(x => tab07(x, i)).length}</em></button>`).join('')}</div>
${rows.length ? `<table class="tb tb05"><thead><tr><th>Sự kiện</th><th>Loại</th><th>Lịch</th><th>Giờ</th><th>Phí</th><th class="num">Người tham gia</th></tr></thead><tbody>${rows.map(row).join('')}</tbody></table>`
    : `<div class="empty">${LaCa.nv('chibi', 'hi', 'mc still')}<b>${['Chưa có sự kiện nào', 'Chưa có sự kiện nào kết thúc', 'Chưa có sự kiện nào bị ẩn'][tab]}</b><p>${['Thêm sự kiện để người dùng thấy trên bản đồ.', 'Sự kiện qua ngày kết thúc sẽ tự nằm ở đây.', 'Sự kiện ẩn khỏi app sẽ nằm ở đây.'][tab]}</p></div>`}`);
};

/* Trường nhập: lỗi hiện ngay dưới trường */
const fd07 = (S, k, label, el, hint = '') => `<label class="fd06"><small>${label}</small>${el}${S.ev.er[k] ? `<span class="bad06">${I('warning-circle', 1)}${S.ev.er[k]}</span>` : hint ? `<span class="ht06">${hint}</span>` : ''}</label>`;
const in07 = (S, k, ph = '', more = '') => `<input class="in" data-f="${k}" value="${esc(S.ev.f[k] ?? '')}" placeholder="${ph}" ${S.ev.er[k] ? 'aria-invalid="true"' : ''} ${more}>`;
const tx07 = (S, k, ph, r = 2) => `<textarea class="in" data-f="${k}" rows="${r}" placeholder="${ph}">${esc(S.ev.f[k])}</textarea>`;
const sel07 = (S, k, ph, opts) => `<select class="in" data-f="${k}" ${S.ev.er[k] ? 'aria-invalid="true"' : ''}><option value="">${ph}</option>${opts.map(o => `<option ${o === S.ev.f[k] ? 'selected' : ''}>${o}</option>`).join('')}</select>`;
/* Phần lịch đổi theo kiểu lịch đang chọn */
const sch07 = S => {
  const f = S.ev.f;
  return {
    tba: () => '<p class="ht06">App hiện "Ngày: chưa xác định". Người dùng vẫn lưu được để theo dõi.</p>',
    day: () => fd07(S, 'd1', 'Ngày diễn ra', in07(S, 'd1', '', 'type="date"')),
    range: () => `<div class="two06">${fd07(S, 'd1', 'Từ ngày', in07(S, 'd1', '', 'type="date"'))}${fd07(S, 'd2', 'Đến ngày', in07(S, 'd2', '', 'type="date"'))}</div>`,
    week: () => `<div class="fd06"><small>Các thứ trong tuần</small><div class="chips">${WD07.map((t, i) => `<button type="button" class="chip" aria-pressed="${f.wd.includes(i)}" ${a('wd07', i)}>${t}</button>`).join('')}</div>${S.ev.er.wd ? `<span class="bad06">${I('warning-circle', 1)}${S.ev.er.wd}</span>` : ''}</div>`,
    moon: () => fd07(S, 'md', 'Ngày âm lịch trong tháng', in07(S, 'md', 'Ví dụ: 14', 'inputmode="numeric" maxlength="2"'), 'App tự đổi sang ngày dương lịch của từng tháng.'),
  }[f.sk]();
};
SCREEN.event07 = S => {
  const f = S.ev.f, old = S.ev.l.find(x => x.id === f.id);
  return shell(S, 'events', `<header class="hd hd03">${ib('arrow-left', 'Quay lại', a('back'))}<div><h1>${old ? esc(old.n) : 'Thêm sự kiện'}</h1><p>${old ? `${old.off ? 'Đang ẩn khỏi app' : over07(old) ? 'Đã kết thúc' : 'Đang hiện trong app'} · ${old.go} người tham gia · cập nhật ${old.at2}` : 'Sự kiện hiện trong app ngay sau khi lưu.'}</p></div></header>
<div class="g03 g06"><div>
<section class="card03"><h2>Thông tin chính</h2>
${fd07(S, 'n', 'Tên sự kiện', in07(S, 'n', 'Ví dụ: Cầu Rồng phun lửa', 'maxlength="80"'))}
<div class="two06">${fd07(S, 'k', 'Loại', sel07(S, 'k', 'Chọn loại', KIND07))}${fd07(S, 'c', 'Điểm đến', sel07(S, 'c', 'Chọn điểm đến', CITY06))}</div>
<div class="two06">${fd07(S, 'at', 'Nơi tổ chức', in07(S, 'at', 'Ví dụ: Cầu Rồng'))}${fd07(S, 'org', 'Ban tổ chức', in07(S, 'org', 'Không bắt buộc'))}</div>
${fd07(S, 'web', 'Link trang ban tổ chức', in07(S, 'web', 'https://…', 'type="url"'), 'Không bắt buộc. Có link thì app hiện nút mở trang ban tổ chức.')}</section>
<section class="card03"><h2>Lịch diễn ra</h2>
<div class="chips" role="radiogroup" aria-label="Kiểu lịch">${SK07.map(([k, t]) => `<button type="button" class="chip" role="radio" aria-checked="${k === f.sk}" aria-pressed="${k === f.sk}" ${a('sk07', k)}>${t}</button>`).join('')}</div>
${sch07(S)}
${f.sk === 'tba' ? '' : `<div class="two06">${fd07(S, 't1', 'Giờ bắt đầu', in07(S, 't1', '', `type="time" ${f.all ? 'disabled' : ''}`))}${fd07(S, 't2', 'Giờ kết thúc', in07(S, 't2', '', `type="time" ${f.all ? 'disabled' : ''}`), 'Để trống nếu chưa rõ.')}</div>
<label class="ck03"><input type="checkbox" data-f="all" ${f.all ? 'checked' : ''}>Diễn ra cả ngày</label>`}</section>
<section class="card03"><h2>Phí tham gia</h2><div class="rd05 row07" role="radiogroup">${[['free', 'Miễn phí'], ['paid', 'Có phí'], ['unk', 'Chưa rõ']].map(([k, t]) => `<label><input type="radio" name="fk07" data-f="fk" value="${k}" ${k === f.fk ? 'checked' : ''}>${t}</label>`).join('')}</div>
${f.fk === 'paid' ? fd07(S, 'fee', 'Giá vé mỗi người (đồng)', in07(S, 'fee', 'Ví dụ: 300000', 'inputmode="numeric"')) : f.fk === 'unk' ? '<p class="ht06">App hiện "Phí: chưa xác định".</p>' : ''}</section>
<section class="card03"><h2>Nội dung</h2>
${fd07(S, 'sum', 'Tóm tắt một câu', in07(S, 'sum', 'Hiện dưới tên sự kiện', 'maxlength="120"'))}
${fd07(S, 'txt', 'Mô tả', tx07(S, 'txt', 'Sự kiện diễn ra thế nào, cần biết gì', 4))}
${fd07(S, 'tip', 'Mẹo cho người tham gia', in07(S, 'tip', 'Không bắt buộc'))}</section>
</div><div>
<section class="card03"><h2>Ảnh <em>${f.ph.length}/5</em></h2><div class="ph06">${f.ph.map((p, i) => `<span style="background-image:url(photos/${p}.jpg)">${i ? '' : '<b>Ảnh bìa</b>'}${ib('x', `Bỏ ảnh ${i + 1}`, a('unpic07', i))}</span>`).join('')}${f.ph.length < 5 ? `<button type="button" ${a('pic07')}>${I('image')}Thêm ảnh</button>` : ''}</div>${S.ev.er.ph ? `<span class="bad06">${I('warning-circle', 1)}${S.ev.er.ph}</span>` : '<p class="foot">Ảnh đầu tiên là ảnh bìa trên bản đồ và danh sách.</p>'}</section>
<section class="card03 act03"><h2>Lưu</h2><button type="button" class="btn primary block" ${a('save07')}>${old ? 'Lưu thay đổi' : 'Lưu và hiện trong app'}</button>
${old ? `<button type="button" class="btn text block ${old.off ? '' : 'red03'}" ${a('hide07', old.id)}>${old.off ? 'Hiện lại trong app' : 'Ẩn khỏi app'}</button>` : `<button type="button" class="btn text block" ${a('back')}>Huỷ</button>`}
${old?.go ? `<p class="foot">Đổi ngày hoặc giờ thì ${old.go} người đã tham gia nhận thông báo. Ẩn sự kiện thì sự kiện vẫn nằm trong chuyến của họ.</p>` : ''}</section></div></div>`);
};
/* Gõ hoặc chọn: ghi vào bản nháp. Đổi phí hoặc cả ngày thì vẽ lại vì phần dưới đổi theo */
SCREEN.event07.input = (app, el) => {
  const k = el.dataset.f; if (!k) return;
  app.S.ev.f[k] = el.type === 'checkbox' ? el.checked : el.value;
  if (k === 'fk' || k === 'all') app.draw();
};

Object.assign(ACT, {
  tab07(app, i) { app.S.ev.tab = i; app.draw(); },
  edit07(app, id) { const x = app.S.ev.l.find(y => y.id === id); Object.assign(app.S.ev, { f: x ? { ...x, ph: [...x.ph], wd: [...x.wd] } : ev07({ id: '', n: '', k: '', c: '', at: '', ph: [], sk: 'day' }), er: {} }); app.stack.push({ n: 'event07' }); app.draw(); },
  sk07(app, k) { app.S.ev.f.sk = k; app.S.ev.er = {}; app.draw(); },
  wd07(app, i) { const w = app.S.ev.f.wd, j = w.indexOf(i); if (j < 0) w.push(i); else w.splice(j, 1); w.sort(); app.draw(); },
  pic07(app) { const f = app.S.ev.f, pool = ['danang', 'hoian', 'hue', 'dalat', 'nhatrang', 'vungtau', 'mykhe'].filter(p => !f.ph.includes(p)); f.ph.push(pool[0]); delete app.S.ev.er.ph; app.draw(); },
  unpic07(app, i) { app.S.ev.f.ph.splice(i, 1); app.draw(); },
  save07(app) {
    const { ev } = app.S, f = ev.f, er = {};
    if (!f.n.trim()) er.n = 'Nhập tên sự kiện';
    if (!f.k) er.k = 'Chọn loại';
    if (!f.c) er.c = 'Chọn điểm đến';
    if (!f.at.trim()) er.at = 'Nhập nơi tổ chức';
    if (f.web.trim() && !/^https?:\/\/\S+\.\S+/.test(f.web.trim())) er.web = 'Link phải bắt đầu bằng https://';
    if (['day', 'range'].includes(f.sk) && !f.d1) er.d1 = 'Chọn ngày';
    if (f.sk === 'range' && !f.d2) er.d2 = 'Chọn ngày kết thúc';
    if (f.sk === 'range' && f.d1 && f.d2 && f.d2 < f.d1) er.d2 = 'Ngày kết thúc phải sau ngày bắt đầu';
    if (f.sk === 'week' && !f.wd.length) er.wd = 'Chọn ít nhất một thứ';
    if (f.sk === 'moon' && !(+f.md >= 1 && +f.md <= 30)) er.md = 'Nhập ngày từ 1 đến 30';
    if (!f.all && f.t1 && f.t2 && f.t2 <= f.t1) er.t2 = 'Giờ kết thúc phải sau giờ bắt đầu';
    if (f.fk === 'paid' && !String(f.fee).replace(/\D/g, '')) er.fee = 'Nhập giá vé, hoặc chọn Chưa rõ';
    if (!f.ph.length) er.ph = 'Thêm ít nhất một ảnh';
    ev.er = er;
    if (Object.keys(er).length) { app.draw(); if (!app.quiet) app.el.querySelector('[aria-invalid=true]')?.focus(); return; }
    const x = { ...f, n: f.n.trim(), fee: String(f.fee).replace(/\D/g, ''), at2: 'Hôm nay' }, i = ev.l.findIndex(y => y.id === f.id);
    if (i < 0) { x.id = 'e' + (ev.l.length + 1); ev.l.unshift(x); } else ev.l[i] = x;
    app.stack = [{ n: 'events' }]; ev.tab = x.off ? 2 : over07(x) ? 1 : 0; app.draw();
    app.toast(i < 0 ? `Đã thêm ${x.n}. Sự kiện đã hiện trong app` : 'Đã lưu thay đổi');
  },
  hide07(app, id) {
    const x = app.S.ev.l.find(y => y.id === id); x.off = x.off ? 0 : 1;
    app.stack = [{ n: 'events' }]; app.draw();
    app.toast(x.off ? `Đã ẩn ${x.n} khỏi app` : `Đã hiện lại ${x.n} trong app`, () => { x.off = x.off ? 0 : 1; });
  },
});
MAN.push(['07', 'Danh mục sự kiện', 'events', [
  ['', 'Sự kiện đang hiện'],
  ['b', 'Sửa sự kiện hằng tuần', app => ACT.edit07(app, 'e1')],
  ['c', 'Sửa sự kiện theo âm lịch, phí chưa rõ', app => ACT.edit07(app, 'e2')],
  ['d', 'Thêm sự kiện: lưu khi còn thiếu', app => { ACT.edit07(app, ''); Object.assign(app.S.ev.f, { n: 'Chợ phiên đêm Đà Lạt', sk: 'range', d1: '2026-12-20', d2: '2026-12-18' }); ACT.save07(app); }],
  ['e', 'Sự kiện đã kết thúc', app => ACT.tab07(app, 1)],
]]);
