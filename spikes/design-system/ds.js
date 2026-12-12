/* Trang design system: component mẫu + dữ liệu hiển thị. Số tiền, giờ, quán là dữ liệu minh hoạ. */
const $ = s => document.querySelector(s), $$ = s => [...document.querySelectorAll(s)];
const FILL = new Set(['error', 'warning', 'info', 'star']), BOLD = new Set(['check', 'back', 'close', 'add', 'remove', 'more']);
/* Icon thao tác chỉ dùng nét, bản hai màu thành ô vàng khó đọc */
const LINE = new Set([...BOLD, 'arrowUp', 'arrowDown', 'arrowRight', 'refresh', 'openInNew', 'copy']);
const I = (n, c = '') => icon(n, FILL.has(n) ? 'f' : BOLD.has(n) || c === 's' ? 'b' : 'r', c), DUO = n => icon(n, 'd', 'duo');
const HATD = 'M54 20C62 35 74 44 87 49C90 50.500 89 54 86 54H22C19 54 18 50.500 21 49C34 44 46 35 54 20Z';
const HAT = `<svg class="hat" viewBox="17 18 74 38" aria-hidden="true"><path d="${HATD}"/></svg>`;
const ph = n => `background-image:url(../mockups/photos/${n}.jpg)`;
const est = '<span class="est">ước tính</span>';
const aimark = (t = 'AI đề xuất') => `<span class="aimark"><i>${HAT}</i>${t}</span>`;
const chosen = `<span class="aimark">${I('check')}Bạn đã chọn</span>`;
const btn = (t, v = 'primary', o = '') => `<button type="button" class="btn ${v}" ${o}>${t}</button>`;

/* ---------- Component ---------- */
const NI = [['Trang chủ', 'home'], ['Khám phá', 'explore'], 0, ['Hành trình', 'luggage'], ['Tài khoản', 'person']];
const nav = (k = 0) => `<nav class="bottomnav" style="--i:${k}" aria-label="Điều hướng chính"><span class="bg" aria-hidden="true"><i></i><span><svg viewBox="0 0 120 60"><path d="M0 0H11.16A12 12 0 0 1 23.12 11.02A37 37 0 0 0 96.88 11.02A12 12 0 0 1 108.84 0H120V60H0Z"/></svg><i></i></span><i></i></span><span class="ind"></span>${NI.map((x, i) => x ? `<button type="button" ${i === k ? 'aria-current="page"' : ''}>${navIcon(x[1])}${x[0]}</button>` : `<button type="button" class="ai" aria-label="Tạo với AI"><span class="aidisc">${mascot('hi', 'inv still')}</span></button>`).join('')}</nav>`;
/* Ba kiểu AppBar: appbar cho màn con, big cho màn cấp đầu, photobar cho màn của một chuyến đi */
const ttl = (t, s = '') => `<div class="ttl"><b>${t}</b>${s && `<small>${s}</small>`}</div>`;
const backBtn = `<button type="button" class="iconbtn" aria-label="Quay lại">${I('back')}</button>`, moreBtn = `<button type="button" class="iconbtn" aria-label="Thêm thao tác">${I('more')}</button>`;
const appbar = (t, sub = '', right = '') => `<div class="appbar" data-at="4">${backBtn}${ttl(t, sub)}${right}</div>`;
const big = (t, s = '') => `<div class="appbar top" data-at="40" aria-hidden="true">${ttl(t)}</div><div class="bighead">${s && `<p>${s}</p>`}<h3>${t}</h3></div>`;
const photobar = (p, t, s, right = '') => `<div class="appbar photo" data-at="130">${backBtn}<div class="ttl" aria-hidden="true"><b>${t}</b></div>${right}</div><div class="photohead" style="${ph(p)}"><div><h3>${t}</h3><p>${s}</p></div></div>`;
document.addEventListener('scroll', e => {
  const b = e.target.querySelector(':scope > .appbar'); if (!b) return;
  const on = e.target.scrollTop > +b.dataset.at; b.classList.toggle('on', on);
  if (b.matches('.photo')) e.target.parentNode.querySelector(':scope > .sbar')?.classList.toggle('w', !on);
}, true);
const bigbar = big('Còn 6 ngày nữa lên đường', 'Xin chào Minh Anh');
const st = { draft: ['', 'edit', 'Nháp'], planned: ['planned', 'check', 'Đã có lịch'], going: ['going', 'pin', 'Đang đi'], past: ['', 'schedule', 'Đã qua'], gen: ['planned', 'refresh', 'Đang tạo'], fail: ['fail', 'error', 'Tạo chưa thành công'] };
const status = k => `<span class="status ${st[k][0]}">${I(st[k][1])}${st[k][2]}</span>`;
const trip = (p, t, d, s) => `<article class="trip"><div class="ph" style="${ph(p)}">${status(s)}</div><div class="bd"><h3 class="t-title-md">${t}</h3><p class="t-body-sm sec">${d}</p></div></article>`;
const act = (n, a, b, name, desc, thumb, extra = '', ai = '') => `<div class="act ${ai}"><div class="tm">${a}<small>${b}</small></div><div class="ln"><b>${n}</b></div><div class="bx"><div><h4 class="t-title-md">${name}</h4><p class="t-body-sm sec">${desc}</p>${extra}</div>${thumb}</div></div>`;
const th = p => `<span class="thumb" style="${ph(p)}"></span>`, thi = i => `<span class="thumb">${DUO(i)}</span>`;
const leg = (i, t, ai = '') => `<div class="leg ${ai}"><span></span><span class="ln"></span><span>${I(i, 's')}${t}</span></div>`;
const warn = t => `<p class="warnline">${I('warning')}<span>${t}</span></p>`;
const dayList = (ai = '') => `<div class="day">${act(1, '08:00', '09:00', 'Quán bánh khọt', 'Bữa sáng', thi('restaurant'), `<p class="t-body-sm">120.000 đ ${est}</p>`, ai)}${leg('car', '9 phút, 2,1 km', ai)}${act(2, '09:30', '11:00', 'Hải đăng Vũng Tàu', 'Ngắm toàn cảnh thành phố từ núi Nhỏ', thi('landscape'), warn('chưa rõ giờ mở cửa, kiểm trước khi đi'), ai)}${leg('walk', '12 phút ' + est, ai)}${act(3, '15:30', '17:30', 'Bãi Trước', 'Đi dạo và ngắm hoàng hôn', th('vungtau'), '', ai)}</div>`;
const plan = (n, m, r, w, sel, over) => `<article class="${sel ? 'decided' : 'proposal'} plan ${over ? 'over' : ''}"><div class="row">${sel ? chosen : aimark()}<span class="t-body-sm sec">${n}</span></div><p class="t-money">${m} đ</p><div class="budget ${over ? 'over' : ''}" role="img" aria-label="${over ? 'Vượt ngân sách' : 'Dùng ' + w + '% ngân sách'}"><i style="width:${Math.min(w, 100)}%"></i></div>${over ? warn('Vượt ngân sách 350.000 đ') : ''}<p class="reason">${r}</p></article>`;
const P = [['Tiết kiệm', '2.850.000', 'Ưu tiên quán bình dân và điểm miễn phí.', 57], ['Vừa', '3.900.000', 'Gần biển, ít di chuyển, ba bữa đồ địa phương.', 78], ['Thoải mái', '4.760.000', 'Nơi ở sát biển, lịch thưa hơn.', 95]];
const msgs = `<div class="gap"><p class="msg me">Mình đi Vũng Tàu 3 ngày, hai người, thích biển và đồ ăn địa phương, khoảng 5 triệu.</p><div class="msg ai">${aimark('AI')}<p style="margin-top:8px">Mình cần thêm ngày đi. Bạn muốn đi ngày nào?</p></div><div class="chips"><button type="button" class="chip">Cuối tuần này</button><button type="button" class="chip">${I('calendar', 's')}Chọn ngày</button></div></div>`;
const composer = `<div class="composer"><div class="fbox"><textarea rows="1" aria-label="Nhập yêu cầu" placeholder="Bạn muốn đi đâu?"></textarea></div><button type="button" class="iconbtn" aria-label="Gửi">${I('send')}</button></div>`;
const ROUTE = 'M20 80C70 10 110 110 160 60S250 20 280 50';
const gen = `<div class="gen"><svg class="route" viewBox="0 0 300 110" aria-hidden="true"><path d="${ROUTE}" fill="none" stroke="var(--color-primary)" stroke-width="3" stroke-dasharray="2 9" stroke-linecap="round"/><circle cx="20" cy="80" r="7" fill="var(--color-primary)"/><circle cx="280" cy="50" r="7" fill="#fff" stroke="var(--color-primary)" stroke-width="3"/><g class="walk">${mascot('think', '', 'x="-27" y="-52" width="54" height="54"')}</g></svg><h3 class="t-title-lg">AI đang xếp lịch trình</h3><p class="t-body-sm sec">Thường xong trong 60 giây. Bạn có thể rời màn này, lịch vẫn được tạo tiếp.</p><div class="progress" role="progressbar" aria-label="Tiến độ" aria-valuenow="55" aria-valuemin="0" aria-valuemax="100"><i style="width:55%"></i></div></div>`;
const cost = `<div class="cost"><p class="t-body-sm sec">Chi phí ước tính cả chuyến</p><p class="t-money">3.900.000 đ</p><div class="stack" style="margin:8px 0" aria-hidden="true"><i style="width:46%;background:var(--color-map-day-1)"></i><i style="width:45%;background:var(--color-map-day-3)"></i><i style="width:9%;background:var(--color-map-day-4)"></i></div>${[['hotel', 'Nơi ở', '1.800.000', '', 1], ['restaurant', 'Ăn uống', '1.740.000', est, 3], ['ticket', 'Vé', '360.000', '', 4]].map(r => `<div class="r"><span style="color:var(--color-map-day-${r[4]})">${I(r[0], 's')}<span style="color:var(--color-text-primary)">${r[1]}</span>${r[3]}</span><b>${r[2]} đ</b></div>`).join('')}</div>`;
const map = h => `<div class="mapbox" style="height:${h}px"><svg class="m" viewBox="0 0 400 260" preserveAspectRatio="xMidYMin slice" role="img" aria-label="Bản đồ mẫu: ba điểm đánh số, nối bằng đường tuyến"><path fill="#F7F9FB" d="M70 0C60 50 120 70 110 120S60 190 120 220S230 230 240 260H400V0Z"/><path fill="#DDF0E0" d="M130 110C160 80 200 110 190 150S130 170 130 110Z"/><g fill="none" stroke="#DCE4EC" stroke-width="7"><path d="M400 60C300 70 210 60 130 30M260 0C250 90 290 160 270 260M400 170C320 180 240 170 170 200"/></g><path fill="none" stroke="var(--color-map-day-1)" stroke-width="5" stroke-linecap="round" d="M138 34C170 50 200 62 262 62C254 100 270 130 274 176"/>${[[138, 34], [262, 62], [274, 176]].map((p, i) => `<g transform="translate(${p})"><circle r="15" fill="var(--color-map-day-1)" stroke="#fff" stroke-width="3"/><text y="5" text-anchor="middle" fill="#fff" font-size="14" font-weight="700">${i + 1}</text></g>`).join('')}</svg></div>`;
const state = k => ({
  loading: `<div class="gap" style="padding:16px" role="img" aria-label="Đang tải"><div class="skel" style="height:110px;border-radius:20px"></div><div class="skel" style="width:70%"></div><div class="skel" style="width:45%"></div></div>`,
  empty: `<div class="state">${mascot('hi')}<h3 class="t-title-md">Bạn chưa có chuyến đi nào</h3>${btn('Tạo chuyến đi')}</div>`,
  error: `<div class="state">${mascot('oops')}<p>Đã có lỗi xảy ra. Vui lòng thử lại.</p><p class="src">Mã tham chiếu: {correlationId}</p>${btn('Thử lại', 'secondary')}</div>`,
  offline: `<div class="state">${mascot('sleep')}<p>Không có kết nối mạng. Kiểm tra kết nối rồi thử lại.</p>${btn('Thử lại', 'secondary')}</div>`
})[k];
const tf = (l, v, c, h, u, id) => `<div class="field ${c}"><label for="${id}">${l}</label><div class="fbox"><input id="${id}" value="${v}" ${c === 'disabled' ? 'disabled' : ''} ${c === 'error' ? 'aria-invalid="true"' : ''}>${u ? `<span class="unit">${u}</span>` : ''}</div>${h ? `<p class="help">${c === 'error' ? I('error', 's') : ''}${h}</p>` : ''}</div>`;
const dayTabs = `<div class="daytabs" data-tabs role="tablist" aria-label="Ngày">${['T6, 18/12', 'T7, 19/12', 'CN, 20/12'].map((x, i) => `<button type="button" role="tab" aria-selected="${!i}">Ngày ${i + 1}<small>${x}</small></button>`).join('')}</div>`;
const tabs = `<div class="tabs" data-tabs role="tablist" aria-label="Phần của lịch trình">${['Theo ngày', 'Bản đồ', 'Chi phí'].map((x, i) => `<button type="button" role="tab" aria-selected="${!i}">${x}</button>`).join('')}</div>`;

/* Danh mục: [tên, nhóm, mốc, html, ghi chú dùng] */
const C = [
  ['Button', 'act', 'M1', `<div class="rowx">${btn('Chọn phương án này')}${btn('Tạo lại', 'tonal')}${btn('Quay lại so sánh', 'secondary')}${btn('Bỏ qua', 'text')}${btn('Xoá chuyến', 'destructive')}</div><div class="rowx">${btn('Nhấn giữ', 'primary is-pressed')}${btn('Đang focus', 'primary is-focus')}${btn('<span class="spin"></span>Đang lưu…', 'primary busy', 'aria-busy="true"')}${btn('Không bấm được', 'primary', 'disabled')}</div>`, 'Mỗi màn một nút chính. Nút đỏ chỉ dùng cho việc xoá.'],
  ['IconButton', 'act', 'M1', `<div class="rowx"><button type="button" class="iconbtn" aria-label="Thêm thao tác">${I('more')}</button><button type="button" class="iconbtn is-focus" aria-label="Lưu địa điểm">${I('bookmark')}</button><span style="${ph('vungtau')};background-size:cover;border-radius:12px;padding:12px;line-height:0"><button type="button" class="iconbtn on-photo" aria-label="Quay lại">${I('back')}</button></span></div>`, 'Trên ảnh luôn có nền trắng.'],
  ['TextField', 'inp', 'M1', `<div class="g2">${tf('Tên hiển thị', 'Minh Anh', '', '', '', 'f1')}${tf('Ghi chú', 'Mang theo áo mưa', 'focus', '', '', 'f2')}${tf('Số điện thoại', '09012', 'error', 'Nhập đủ 10 số.', '', 'f3')}${tf('Điểm đến', 'Vũng Tàu', 'disabled', 'Không đổi được khi chuyến đã có lịch.', '', 'f4')}</div>`, 'Thường, đang nhập, lỗi, khoá. Lỗi nằm ngay dưới trường, kèm icon.'],
  ['MoneyField', 'inp', 'M1', tf('Ngân sách cả chuyến', '5.000.000', '', '', 'đ', 'f5'), 'Tự chèn dấu chấm khi gõ.'],
  ['OtpField', 'inp', 'M1', `<div class="otp" role="group" aria-label="Mã OTP 6 số">${[4, 1, 9, '', '', ''].map((x, i) => `<input inputmode="numeric" maxlength="1" value="${x}" aria-label="Số thứ ${i + 1}">`).join('')}</div><p class="help">Gửi lại mã sau 0:42</p>`, 'Dán cả mã một lần được.'],
  ['DateRangePicker', 'inp', 'M1', `<div data-dates></div>`, 'Bấm thử. Chọn ngày đi xong, lịch chuyển sang ngày về. Trong app, lịch mở từ dưới lên. Ngày đã qua không chọn được; đi về trong ngày thì bấm cùng một ngày hai lần.'],
  ['TimeField', 'inp', 'M1', `<div class="gap">${[['Giờ bắt đầu mỗi ngày', '07:00', 'f6'], ['Giờ kết thúc mỗi ngày', '21:00', 'f7']].map(x => `<div class="field"><label for="${x[2]}">${x[0]}</label><div class="fbox">${I('schedule')}<input id="${x[2]}" value="${x[1]}"></div></div>`).join('')}</div>`, 'Bấm mở bảng chọn giờ của Material.'],
  ['NumberStepper', 'inp', 'M1', `<div class="stepper"><span class="t-label">Số người</span><div><button type="button" class="iconbtn" data-step="-1" aria-label="Bớt một người">${I('remove')}</button><output>2</output><button type="button" class="iconbtn" data-step="1" aria-label="Thêm một người">${I('add')}</button></div></div>`, 'Không điền sẵn số người khi tạo chuyến mới.'],
  ['ChipGroup', 'inp', 'M1', `<div class="chips" data-toggle>${['Biển', 'Ẩm thực', 'Lịch sử', 'Thiên nhiên'].map((x, i) => `<button type="button" class="chip" aria-pressed="${i < 2}">${i < 2 ? I('check', 's') : ''}${x}</button>`).join('')}</div>`, 'Đang chọn có cả viền đậm và dấu tích.'],
  ['DestinationCard', 'inp', 'M1', `<div class="dest" data-radio>${[['vungtau', 'Vũng Tàu'], ['danang', 'Đà Nẵng'], ['hcm', 'TP.HCM']].map((x, i) => `<button type="button" aria-pressed="${!i}" style="${ph(x[0])}"><span>${x[1]}</span></button>`).join('')}</div>`, 'M1 chỉ mở Vũng Tàu, M2 đủ sáu điểm đến.'],
  ['Checkbox', 'inp', 'M1', `<label class="check"><input type="checkbox" checked><span>Tôi đồng ý với Điều khoản sử dụng và Chính sách quyền riêng tư</span></label>`, 'Trong app, ô đồng ý không bao giờ tích sẵn.'],
  ['Switch', 'inp', 'M3', `<label class="switchrow"><span>Nhắc lịch trước 30 phút</span><input type="checkbox" class="switch" role="switch" checked></label><label class="switchrow"><span>Theo dõi vị trí khi đang mở app</span><input type="checkbox" class="switch" role="switch"></label>`, 'Mặc định tắt. Bật lần đầu mới xin quyền.'],
  ['SearchField', 'inp', 'M1', `<div class="fbox">${I('search')}<input aria-label="Tìm địa điểm" placeholder="Tìm trong Vũng Tàu"></div>`, 'Dùng ở Chọn địa điểm và trang quản trị.'],
  ['RatingInput', 'inp', 'M3', `<div class="stars" data-stars role="group" aria-label="Chấm sao">${[1, 2, 3, 4, 5].map(i => `<button type="button" class="iconbtn ${i < 5 ? 'on' : ''}" aria-label="${i} sao">${I('star')}</button>`).join('')}</div>`, 'Chỉ mình người dùng thấy.'],
  ['AppBar', 'nav', 'M1', `<div class="bars">${[['Màn cấp đầu', bigbar], ['Màn con', appbar('Chọn một phương án', 'Vũng Tàu, 3 ngày, 2 người')], ['Màn của chuyến đi', photobar('vungtau', 'Vũng Tàu cuối tuần', 'T6, 18/12/2026 đến CN, 20/12/2026', moreBtn)]].map(([n, x], i) => `<div><div class="scr" tabindex="0" role="region" aria-label="${n}, cuộn thử">${x}<div class="${i === 2 ? 'over ' : ''}fill"><i></i><i></i><i></i><i></i></div></div><b>${n}</b></div>`).join('')}</div>`, 'Cuộn thử từng khung. Thanh hoà vào nền, khi cuộn mới có nền trắng và tên màn. Màu xanh để dành cho nút bấm. Nơi chưa có ảnh thì dùng kiểu màn con.'],
  ['BottomNav', 'nav', 'M1', `<div style="padding-top:34px">${nav()}</div>`, 'Năm mục từ M1, AI ở giữa. Nền xanh nhạt trượt theo mục đang chọn. Khe quanh nút AI đều 7. Từ M3 nút AI mở phần trò chuyện.'],
  ['DayTabs', 'nav', 'M1', dayTabs, 'Trượt ngang khi chuyến dài hơn màn.'],
  ['Tabs', 'nav', 'M1', tabs, 'M3 thêm tab Chi tiêu.'],
  ['ListRow', 'nav', 'M1', `<button type="button" class="listrow">${I('info')}<span>Thông tin ứng dụng</span>${I('arrowRight')}</button><button type="button" class="listrow">${I('hotel')}<span>Trang đặt chỗ của khách sạn</span>${I('openInNew', 's')}</button>`, 'Mở ra ngoài app thì có icon mũi tên ra.'],
  ['Banner', 'fb', 'M1', `<div class="gap"><div class="banner">${I('info')}<div>Dữ liệu địa điểm cập nhật hằng tháng.</div></div><div class="banner warning">${I('warning')}<div>Lịch trình chưa khớp với ngày đi mới.<br><button type="button" class="linkbtn">Tạo lại lịch trình</button></div></div><div class="banner error">${I('error')}<div>Không tạo được lịch trình vì mất mạng. Thông tin bạn nhập vẫn còn.</div></div><div class="banner success">${I('check')}<div>Đã liên kết tài khoản Google.</div></div></div>`, 'Cảnh báo không chặn người dùng.'],
  ['Snackbar', 'fb', 'M1', `<div class="snackbar"><span>Chưa lưu được thay đổi.</span><button type="button">Thử lại</button></div>`, 'Nằm trên thanh điều hướng.'],
  ['Dialog', 'fb', 'M1', `<div class="dialog"><h3 class="t-title-lg">Xoá chuyến đi này?</h3><p class="t-body">Lịch trình và ghi chú của chuyến Vũng Tàu sẽ mất. Không khôi phục được.</p><div class="acts">${btn('Giữ lại', 'text')}${btn('Xoá chuyến', 'destructive')}</div></div>`, 'Nút nói đúng việc sẽ xảy ra.'],
  ['BottomSheet', 'fb', 'M1', `<div class="sheet"><h3 class="t-title-lg">Đổi phương tiện</h3>${[['car', 'Ô tô', '9 phút'], ['walk', 'Đi bộ', '28 phút']].map(x => `<button type="button" class="listrow">${I(x[0])}<span>${x[1]}</span><span class="sec t-body-sm" style="flex:none">${x[2]}</span></button>`).join('')}</div>`, 'Cho panel và việc sửa nhanh.'],
  ['StateView', 'fb', 'M1', `<div class="states">${['loading', 'empty', 'error', 'offline'].map(k => `<div>${state(k)}</div>`).join('')}</div>`, 'Màn nào lấy dữ liệu từ máy chủ cũng có đủ bốn trạng thái.'],
  ['TripCard', 'tr', 'M1', `<div class="g2">${trip('vungtau', 'Vũng Tàu cuối tuần', 'T6, 18/12/2026 đến CN, 20/12/2026, 2 người', 'planned')}${trip('danang', 'Đà Nẵng', 'Chưa chọn phương án', 'draft')}</div>`, 'Ảnh lấy theo điểm đến.'],
  ['TripStatus', 'tr', 'M1', `<div class="rowx">${Object.keys(st).map(status).join('')}</div>`, 'Bốn trạng thái của chuyến, thêm hai trạng thái của lần tạo.'],
  ['ActivityRow', 'tr', 'M1', dayList(), 'Nét liền vì đây là lịch đã chọn. Cảnh báo nằm ngay trong dòng.'],
  ['LegRow', 'tr', 'M1', `<div>${leg('car', '9 phút, 2,1 km')}${leg('walk', '12 phút ' + est)}</div>`, 'Không lấy được tuyến thì gắn "ước tính" và không vẽ đường trên bản đồ.'],
  ['PlaceRow', 'tr', 'M1', `<div class="gap"><div class="place">${th('vungtau')}<div><h4 class="t-title-md">Bãi Trước</h4><p class="t-body-sm sec">Biển, 1,2 km</p></div>${btn('Thêm', 'tonal', 'aria-label="Thêm Bãi Trước vào lịch"')}</div><div class="place">${thi('landscape')}<div><h4 class="t-title-md">Địa điểm chưa có ảnh</h4><p class="t-body-sm sec">Khung mặc định theo loại</p></div></div></div>`, 'Thiếu ảnh thì hiện icon loại địa điểm, không để trống.'],
  ['PlaceDetail', 'tr', 'M1', `<div class="sheet"><div style="height:140px;border-radius:12px;background-size:cover;background-position:center;${ph('vungtau')}"></div><p class="src" style="margin:6px 0 12px">Ảnh: NDTK08, CC BY 4.0</p><h3 class="t-title-lg">Bãi Trước</h3><p class="t-body sec" style="margin:4px 0 12px">Bãi biển ngay trung tâm, hợp đi dạo buổi chiều.</p><div class="cost"><div class="r"><span>${I('schedule', 's')}Giờ mở cửa</span><span>chưa rõ giờ mở cửa</span></div><div class="r"><span>${I('ticket', 's')}Vé</span><b>0 đ</b></div></div><p class="src" style="margin:8px 0 12px">Nguồn: OpenStreetMap, cập nhật 01/12/2026</p>${btn('Mở trang chính thức ' + I('openInNew', 's'), 'secondary block')}</div>`, 'Luôn ghi nguồn và tác giả ảnh. 0 đ chỉ khi nguồn xác nhận miễn phí.'],
  ['CostSummary', 'tr', 'M1', cost, 'Ba nhóm: vé, ăn uống, nơi ở. Chỉ khoản ước tính mới gắn nhãn.'],
  ['MapView', 'tr', 'M1', map(260), 'Ghim đánh số, màu theo ngày. Hình mẫu, app dùng MapLibre với nền OSM.'],
  ['WeatherDay', 'tr', 'M3', `<div class="rowx"><span class="weather">${I('sun')}T6, nắng, 29°</span><span class="weather">${I('cloud')}T7, mưa, 26°</span></div><div class="proposal" style="margin-top:12px">${aimark()}<p style="margin:8px 0">Chiều T7 có mưa. Đổi Bãi Trước sang một hoạt động trong nhà?</p><div class="rowx">${btn('Xem hoạt động thay thế', 'tonal')}${btn('Giữ nguyên', 'text')}</div></div>`, 'App chỉ gợi ý, không tự đổi lịch.'],
  ['ExpenseRow', 'tr', 'M3', `<div class="cost"><div class="r"><span><span class="avatar">MA</span>Ăn tối, Minh Anh trả</span><b>480.000 đ</b></div><div class="r"><span><span class="avatar">TH</span>Vé, Thu Hà trả</span><b>100.000 đ</b></div></div><div class="budget" style="margin-top:12px"><i style="width:42%"></i></div><p class="t-body-sm sec" style="margin-top:6px">Đã chi 2.100.000 đ trên 5.000.000 đ</p>`, 'Vượt ngân sách thì thanh đổi màu kèm dòng cảnh báo.'],
  ['Members', 'tr', 'M3', `<div class="rowx" style="justify-content:space-between"><div class="avatars"><span class="avatar">MA</span><span class="avatar">TH</span><span class="avatar">QB</span></div>${btn(I('share', 's') + 'Gửi lời mời', 'tonal')}</div>`, 'Thành viên là tài khoản đã tham gia chuyến.'],
  ['PostCard', 'tr', 'M3', `<article class="trip"><div class="ph" style="${ph('mykhe')}"></div><div class="bd"><h3 class="t-title-md">3 ngày ở Đà Nẵng cùng gia đình</h3><p class="t-body-sm sec">Thu Hà, 3 ngày</p><div class="rowx" style="justify-content:space-between">${btn('Xem lịch trình', 'tonal')}<button type="button" class="iconbtn" aria-label="Báo cáo bài đăng">${I('flag')}</button></div></div></article>`, 'Bài của người dùng không mang dấu AI.'],
  ['AiMark', 'ai', 'M1', `<div class="rowx">${aimark()}<span class="aidisc" style="margin:0">${HAT}</span></div>`, 'Chỉ gắn cho đề xuất đang chờ bạn quyết.'],
  ['Mascot', 'ai', 'M1', `<div class="moods">${[['hi', 'Chào'], ['think', 'Đang nghĩ'], ['happy', 'Xong việc'], ['oops', 'Có lỗi'], ['sleep', 'Mất mạng']].map(x => `<button type="button" data-mood>${mascot(x[0])}${x[1]}</button>`).join('')}</div>`, 'Bấm để xem lại. Chỉ lặp khi đang chờ AI, còn lại chạy một lần rồi đứng yên.'],
  ['PlanCard', 'ai', 'M1', `<div data-plans class="gap">${P.map((p, i) => plan(...p, i === 1)).join('')}</div>`, 'Nét đứt là đề xuất, nét liền là đã chọn. Bấm thử một thẻ.'],
  ['PlanOverBudget', 'ai', 'M1', plan('Gần ngân sách nhất', '5.350.000', 'Không có lịch nào trong 5.000.000 đ, đây là lịch gần nhất.', 107, 0, 1), 'Khi không có lịch nào vừa ngân sách.'],
  ['GeneratingProgress', 'ai', 'M1', gen, 'Nhân vật nhún nhảy đi dọc tuyến đường. Máy tắt hiệu ứng thì đứng yên.'],
  ['GenerationLimit', 'ai', 'M1', `<div class="limit"><div class="ticks" aria-hidden="true">${Array(10).fill().map((_, i) => `<i class="${i > 6 ? 'used' : ''}"></i>`).join('')}</div><span>Còn 7 trên 10 lần tạo hôm nay</span></div>`, 'Hiện trước khi bấm tạo, không đợi hết lượt mới báo.'],
  ['DecisionBar', 'ai', 'M1', `<div class="delta"><span>So sánh</span><span class="sec">Hiện tại</span><b>Lịch mới</b><span>Chi phí</span><span class="sec">3.900.000 đ</span><b>3.420.000 đ</b><span>Di chuyển</span><span class="sec">2 giờ 10</span><b>1 giờ 35</b></div><div class="decidebar" style="margin:12px -16px -16px">${btn('Giữ lịch hiện tại', 'secondary')}${btn('Dùng lịch mới')}</div>`, 'Hai nút ngang cỡ: giữ lịch cũ là lựa chọn bình thường.'],
  ['OptimizeOptions', 'ai', 'M2', `<div class="chips" data-radio><button type="button" class="chip" aria-pressed="false">${I('wallet', 's')}Rẻ hơn</button><button type="button" class="chip" aria-pressed="true">${I('pin', 's')}Gần hơn</button></div>`, 'Hai hướng tối ưu theo FL2-44.'],
  ['ReportContent', 'ai', 'M2', `<fieldset class="radios"><legend class="t-title-md">Báo cáo lịch trình</legend>${['Địa điểm không tồn tại hoặc đóng cửa', 'Giờ hoặc giá sai', 'Lịch trình khó thực hiện', 'Nội dung không phù hợp', 'Khác'].map((x, i) => `<label class="check"><input type="radio" name="rp" ${i == 1 ? 'checked' : ''}><span>${x}</span></label>`).join('')}</fieldset>`, 'Năm lý do cố định theo FL2-54.'],
  ['ChatMessage', 'ai', 'M3', msgs, 'AI hỏi lại khi thiếu thông tin, không tự đoán.'],
  ['Composer', 'ai', 'M3', composer, 'Ô nhập giãn theo nội dung, tối đa bốn dòng.'],
  ['AdminTable', 'qt', 'M1', `<div class="clip"><div class="qt"><aside><b style="padding:0 12px 12px">Quản trị</b>${['Địa điểm', 'Phường, xã', 'Giá trị mặc định', 'Báo cáo nội dung AI'].map((x, i) => `<a href="#cmp-AdminTable" ${i ? '' : 'aria-current="page"'}>${x}</a>`).join('')}</aside><div class="qm"><p class="t-title-lg" style="margin-bottom:12px">Địa điểm, Vũng Tàu</p><div class="fbox" style="min-height:40px;margin-bottom:12px">${I('search', 's')}<input aria-label="Tìm theo tên" placeholder="Tìm theo tên" style="padding:6px 0"></div><table><thead><tr><th>Tên</th><th>Loại</th><th>Trạng thái</th><th>Thao tác</th></tr></thead><tbody>${[['Hải đăng Vũng Tàu', 'Tham quan', 'planned', 'Đã duyệt', 'Loại bỏ'], ['Bãi Trước', 'Biển', 'planned', 'Đã duyệt', 'Loại bỏ'], ['Quán chưa đủ trường', 'Ăn uống', '', 'Chưa duyệt', ''], ['Điểm đã đóng cửa', 'Tham quan', 'fail', 'Đã loại bỏ', 'Khôi phục']].map(r => `<tr><td><b>${r[0]}</b></td><td>${r[1]}</td><td><span class="status ${r[2]}">${r[3]}</span></td><td>${r[4] ? btn(r[4], 'secondary') : ''}</td></tr>`).join('')}</tbody></table></div></div></div>`, 'Dày hơn app: chữ 14, nút cao 36. Chỉ chạy trên máy tính.']
];
const G = { act: 'Hành động', inp: 'Nhập liệu', nav: 'Điều hướng', fb: 'Phản hồi', tr: 'Chuyến đi', ai: 'AI', qt: 'Quản trị' };
const wide = new Set(['AppBar', 'Mascot', 'Button', 'TextField', 'StateView', 'TripCard', 'AdminTable']);
$('#components').innerHTML = Object.entries(G).map(([k, t]) => `<div class="cgroup" id="c-${k}"><h3>${t}</h3><div class="cgrid">${C.filter(c => c[1] === k).map(c => `<figure class="${wide.has(c[0]) ? 'wide' : ''}" id="cmp-${c[0]}"><figcaption><b>${c[0]}</b><span>${c[2]}</span></figcaption><div class="ui demo">${c[3]}</div><p>${c[4]}</p></figure>`).join('')}</div></div>`).join('');

$$('[data-dates]').forEach(x => mountDates(x, { from: new Date(2026, 11, 18), to: new Date(2026, 11, 20) }));

/* ---------- Màn mẫu ---------- */
const phone = (t, b, foot = '') => `<figure class="ph0"><div class="phone ui"><div class="sbar${b.includes("photohead") ? " w" : ""}" aria-hidden="true">09:30<i></i></div><div class="scr">${b}</div>${foot}</div><figcaption>${t}</figcaption></figure>`;
const pad = x => `<div class="pad">${x}</div>`;
$('#screens').innerHTML = [
  phone('Trang chủ, M1, màn mới', bigbar + pad(trip('vungtau', 'Vũng Tàu cuối tuần', 'T6, 18/12/2026 đến CN, 20/12/2026, 2 người', 'planned') + `<h3 class="t-title-md" style="margin:4px 0 0">Ngày 1 bắt đầu với</h3>` + act(1, '08:00', '09:00', 'Quán bánh khọt', 'Bữa sáng', `<span class="thumb">${DUO('restaurant')}</span>`)), nav(0)),
  phone('Khám phá, M1, màn mới', big('Khám phá Vũng Tàu') + pad(`<div class="rowx">${['Tham quan', 'Ăn uống', 'Lưu trú'].map((x, i) => `<button type="button" class="chip" aria-pressed="${!i}">${x}</button>`).join('')}</div>${[['vungtau', 'Hải đăng Vũng Tàu', 'Ngắm toàn cảnh từ núi Nhỏ'], ['', 'Bãi Trước', 'Đi dạo và ngắm hoàng hôn']].map(x => `<article class="trip">${x[0] ? `<div class="ph" style="${ph(x[0])}"></div>` : ''}<div class="bd"><h3 class="t-title-md">${x[1]}</h3><p class="t-body-sm sec">${x[2]}</p></div></article>`).join('')}<div><h3 class="t-title-md">Sắp mở</h3><p class="t-body-sm sec">Hà Tiên, Nha Trang, TP.HCM, Đà Nẵng, Huế</p></div>`), nav(1)),
  phone('Hành trình, M1', big('Hành trình của bạn') + pad(trip('vungtau', 'Vũng Tàu cuối tuần', 'T6, 18/12/2026 đến CN, 20/12/2026, 2 người', 'planned') + trip('vungtau', 'Vũng Tàu cùng gia đình', 'Chưa chọn phương án', 'draft')), nav(3)),
  phone('Chờ tạo lịch trình, M1', appbar('Vũng Tàu', 'T6, 18/12/2026 đến CN, 20/12/2026') + pad(`<div style="padding:56px 0 24px">${gen}</div><div class="banner">${I('info')}<div>Dựa trên thông tin bạn nhập: 3 ngày, 2 người, 5.000.000 đ, thích biển và ẩm thực.</div></div>`)),
  phone('So sánh phương án, M1', appbar('Chọn một phương án', 'Vũng Tàu, 3 ngày, 2 người') + pad(P.map(p => plan(...p)).join(''))),
  phone('Xem trước một phương án, M1', appbar('Phương án vừa', 'Vũng Tàu, 3 ngày, 2 người') + pad(`<div class="rowx" style="justify-content:space-between">${aimark()}<span class="t-money">3.900.000 đ</span></div>${dayTabs}${dayList('ai')}`), `<div class="decidebar">${btn('Quay lại so sánh', 'secondary')}${btn('Chọn phương án này')}</div>`),
  phone('Lịch trình đã chọn, M1', photobar('vungtau', 'Vũng Tàu cuối tuần', 'T6, 18/12/2026 đến CN, 20/12/2026, 2 người', moreBtn) + `<div class="over">${tabs}${pad(dayTabs + dayList() + `<h3 class="t-title-md" style="margin:4px 0 0">Ngày 2 bắt đầu với</h3>` + act(1, '07:30', '08:30', 'Quán cà phê gần biển', 'Bữa sáng', `<span class="thumb">${DUO('restaurant')}</span>`) + `<h3 class="t-title-md" style="margin:4px 0 0">Ngày 3 bắt đầu với</h3>` + act(1, '08:00', '09:00', 'Bãi Sau', 'Tắm biển buổi sáng', `<span class="thumb">${DUO('landscape')}</span>`))}</div>`),
  phone('Trò chuyện với AI, M3', appbar('Trò chuyện với AI') + pad(msgs + `<p class="msg me">Cuối tuần này</p><div class="proposal">${aimark()}<p style="margin:8px 0 12px">Vũng Tàu, 3 ngày, từ T6, 18/12/2026. Mình có ba phương án trong 5.000.000 đ.</p>${btn('Xem ba phương án', 'primary block')}</div>`), `<div style="padding:8px 12px 12px;background:var(--color-surface)">${composer}</div>`)
].join('');

/* ---------- Nền tảng ---------- */
const rgb = n => { const d = document.createElement('i'); d.style.color = `var(${n})`; document.body.append(d); const m = getComputedStyle(d).color.match(/\d+/g).slice(0, 3).map(Number); d.remove(); return m; };
const hex = n => '#' + rgb(n).map(x => x.toString(16).padStart(2, '0')).join('').toUpperCase();
const lum = a => { const f = a.map(v => { v /= 255; return v <= .04045 ? v / 12.92 : ((v + .055) / 1.055) ** 2.4; }); return .2126 * f[0] + .7152 * f[1] + .0722 * f[2]; };
const ratio = (a, b) => { const [x, y] = [lum(rgb('--color-' + a)), lum(rgb('--color-' + b))].sort((p, q) => q - p); return (x + .05) / (y + .05); };
const ROLES = [['primary', 'on-primary', 'Nút chính, mục đang chọn'], ['primary-container', 'on-primary-container', 'Nền nhấn nhẹ'], ['ai', 'on-ai', 'Nón lá, lớp trong của icon'], ['background', 'text-primary', 'Nền màn'], ['surface', 'text-primary', 'Thẻ, tấm trượt'], ['surface-variant', 'text-secondary', 'Khối phụ'], ['warning-container', 'on-warning-container', 'Cảnh báo, "ước tính"'], ['error-container', 'on-error-container', 'Nền báo lỗi'], ['error', 'on-error', 'Nút xoá'], ['success-container', 'on-success-container', 'Đang đi, đã xong']];
$('#roles').innerHTML = ROLES.map(([a, b, u]) => { const r = ratio(a, b); return `<div class="role" style="background:var(--color-${a});color:var(--color-${b})"><b>${a}</b><span>${hex('--color-' + a)}</span><p>${u}</p><em>${r.toFixed(1).replace('.', ',')}:1 ${r >= 4.5 ? 'đạt AA' : 'KHÔNG ĐẠT'}</em></div>`; }).join('');
const SC = { 'Xanh biển': ['blue-50', 'blue-100', 'blue-300', 'blue-500', 'blue-600', 'blue-700', 'blue-900'], 'Vàng nón lá': ['sun-100', 'sun-400', 'sun-700'], 'Mực': ['ink-50', 'ink-100', 'ink-200', 'ink-500', 'ink-600', 'ink-700', 'ink-900'] };
$('#scales').innerHTML = Object.entries(SC).map(([n, a]) => `<div class="scale"><b>${n}</b><div>${a.map(t => `<span style="background:var(--${t});color:${lum(rgb('--' + t)) > .2 ? '#0F2137' : '#fff'}">${t}<br>${hex('--' + t)}</span>`).join('')}</div></div>`).join('');
$('#days').innerHTML = [1, 2, 3, 4, 5, 6, 7].map(i => `<span style="background:var(--color-map-day-${i})">Ngày ${i}</span>`).join('');
const PAIRS = [['text-secondary', 'background', 4.5], ['text-muted', 'surface-variant', 4.5], ['primary', 'surface', 4.5], ['primary', 'background', 4.5], ['on-primary-container', 'primary-container', 4.5], ['warning', 'surface', 4.5], ['warning', 'background', 4.5], ['error', 'surface', 4.5], ['border', 'surface', 3], ['border', 'background', 3], ['ai', 'primary', 3], ['focus', 'background', 3], ...[1, 2, 3, 4, 5, 6, 7].map(i => ['on-primary', 'map-day-' + i, 4.5])];
window.CONTRAST = [...ROLES.map(([a, b]) => [a, b, 4.5]), ...PAIRS].map(([a, b, m]) => ({ pair: a + ' / ' + b, r: +ratio(a, b).toFixed(2), min: m, ok: ratio(a, b) >= m }));
$('#contrast').innerHTML = PAIRS.slice(0, 12).map(([a, b, m]) => { const r = ratio(a, b); return `<tr><td>${a} trên ${b}</td><td>${r.toFixed(2).replace('.', ',')}:1</td><td>${String(m).replace('.', ',')}:1</td><td>${r >= m ? 'Đạt' : 'Không đạt'}</td></tr>`; }).join('');
const TY = [['display', '30 / 36', '700', 'Đi đâu cuối tuần này?'], ['title.lg', '22 / 28', '700', 'Lịch trình Vũng Tàu'], ['title.md', '16 / 24', '700', 'Hải đăng Vũng Tàu'], ['body', '16 / 24', '400', 'Ngắm toàn cảnh thành phố từ núi Nhỏ.'], ['body.sm', '14 / 20', '400', 'T6, 18/12/2026 đến CN, 20/12/2026'], ['label', '14 / 20', '600', 'Chọn phương án này'], ['caption', '12 / 16', '500', 'Nguồn: OpenStreetMap'], ['money', '18 / 24', '700', '3.900.000 đ']];
$('#type').innerHTML = TY.map(t => `<div><code>type.${t[0]}</code><span>${t[1]}, đậm ${t[2]}</span><div class="ui"><p class="t-${t[0].replace('.', '-')}">${t[3]}</p></div></div>`).join('');
$('#space').innerHTML = [4, 8, 12, 16, 24, 32, 48].map((v, i) => `<div><i style="width:${v}px;height:${v}px"></i><code>space.${i + 1}</code><span>${v}</span></div>`).join('');
$('#radius').innerHTML = [['sm', '8', 'Nhãn'], ['md', '16', 'Nút, trường, ảnh nhỏ'], ['lg', '24', 'Thẻ, hộp thoại, tấm trượt'], ['full', 'Tròn', 'Nút icon, nút AI']].map(r => `<div><i style="border-radius:var(--radius-${r[0]})"></i><code>radius.${r[0]}</code><span>${r[1]}: ${r[2]}</span></div>`).join('');
$('#elev').innerHTML = [['card', 'Thẻ'], ['sheet', 'Tấm trượt, thanh quyết định'], ['dialog', 'Hộp thoại']].map(r => `<div><i style="box-shadow:var(--elevation-${r[0]})"></i><code>elevation.${r[0]}</code><span>${r[1]}</span></div>`).join('');
$('#icons').innerHTML = Object.keys(ICON).map(k => `<span>${LINE.has(k) ? icon(k, 'b') : DUO(k)}<small>${k}</small></span>`).join('');

/* ---------- Phủ 65 màn theo Feature List v1.2 ---------- */
const S = `APP-01|Splash|M1|Logo
APP-02|Hướng dẫn 1|M1|Button AiMark
APP-03|Hướng dẫn 2|M1|Button PlanCard
APP-04|Hướng dẫn 3|M1|Button ActivityRow
APP-05|Đăng nhập|M1|Logo Button Banner
APP-06|Số điện thoại|M1|AppBar TextField Button
APP-07|Mã OTP|M1|AppBar OtpField Button
APP-08|Tạo tài khoản|M1|TextField Checkbox Button
APP-09|Điều khoản và chính sách|M1|AppBar Tabs StateView
APP-10|Đồng ý lại điều khoản|M2|Checkbox Button
APP-11|Danh sách chuyến đi|M1|AppBar TripCard TripStatus BottomNav StateView Dialog
APP-12|Biểu mẫu chuyến đi|M1|DestinationCard DateRangePicker TimeField NumberStepper MoneyField ChipGroup TextField GenerationLimit
APP-13|Thứ tự điểm đến|M3|BottomSheet ListRow AiMark Button
APP-14|Nơi ở đã đặt|M1|BottomSheet SearchField PlaceRow
APP-15|Trò chuyện với AI|M3|ChatMessage Composer ReportContent GenerationLimit
APP-16|Chờ tạo lịch trình|M1|GeneratingProgress Banner
APP-17|Lỗi tạo lịch trình|M1|StateView Banner Button
APP-18|Giới hạn tạo lịch trình|M1|Dialog GenerationLimit
APP-19|So sánh phương án|M1|PlanCard PlanOverBudget DecisionBar
APP-20|Lịch trình|M1|Tabs DayTabs ActivityRow LegRow DecisionBar Banner WeatherDay
APP-21|Bản đồ|M1|MapView DayTabs StateView
APP-22|Chi phí|M1|CostSummary DayTabs
APP-23|Chi tiêu|M3|ExpenseRow Button StateView
APP-24|Chi tiết hoạt động|M1|PlaceDetail RatingInput Button
APP-25|Sửa hoạt động|M1|BottomSheet TimeField TextField Banner
APP-26|Chọn địa điểm|M1|SearchField ChipGroup PlaceRow StateView
APP-27|Chặng di chuyển|M1|BottomSheet ListRow LegRow
APP-28|Đổi thông tin chuyến|M1|Dialog Banner
APP-29|Tối ưu lịch trình|M2|OptimizeOptions DecisionBar GenerationLimit
APP-30|Báo cáo nội dung|M2|ReportContent TextField Button
APP-31|Hoạt động thay thế|M3|WeatherDay PlaceRow
APP-32|Thay địa điểm|M3|PlaceRow Banner Button
APP-33|Gợi ý gần đây|M3|PlaceRow StateView
APP-34|Thành viên chuyến đi|M3|Members ListRow Dialog
APP-35|Chia chi phí|M3|ExpenseRow Members
APP-36|Địa điểm đã lưu|M3|PlaceRow BottomNav StateView
APP-37|Cộng đồng|M3|PostCard SearchField BottomNav StateView
APP-38|Bài đăng|M3|PostCard ActivityRow
APP-39|Đăng chuyến đi|M3|TextField TripCard Checkbox Button
APP-40|Điều khoản đăng bài|M3|Dialog Checkbox
APP-41|Báo cáo bài đăng|M3|ReportContent
APP-42|Cài đặt|M1|ListRow Switch BottomNav Dialog
APP-43|Thông tin ứng dụng|M1|ListRow AppBar
APP-44|Hồ sơ|M2|TextField ChipGroup Button
APP-45|Liên kết tài khoản|M2|ListRow Banner
APP-46|Quyền riêng tư|M2|Switch ListRow
APP-47|Xoá tài khoản|M2|Dialog Button
APP-48|Lỗi chung|M1|StateView
APP-49|Lời mời chuyến đi|M3|TripCard Members Button
APP-50|Khoản chi|M3|MoneyField ChipGroup Button Dialog
WEB-01|Chính sách quyền riêng tư|M2|WebPage
WEB-02|Xoá tài khoản qua web|M2|WebPage TextField Banner Button
WEB-03|Xác minh OTP|M2|WebPage OtpField Button
WEB-04|Kết quả xoá tài khoản|M2|WebPage Banner
QT-01|Đăng nhập quản trị|M1|TextField Button Banner
QT-02|Đổi mật khẩu|M1|TextField Button
QT-03|Tổng quan điểm đến|M1|AdminTable
QT-04|Danh sách địa điểm|M1|AdminTable SearchField
QT-05|Chi tiết địa điểm|M1|AdminTable PlaceDetail Dialog
QT-06|Phường, xã|M1|AdminTable
QT-07|Bảng giá trị mặc định|M1|AdminTable MoneyField
QT-08|Báo cáo nội dung AI|M2|AdminTable
QT-09|Chi tiết báo cáo|M2|AdminTable Button
QT-10|Kiểm duyệt cộng đồng|M3|AdminTable
QT-11|Chi tiết bài đăng|M3|AdminTable PostCard Dialog`.split('\n').map(l => l.split('|'));
const link = n => n === 'Logo' ? 'brand' : n === 'WebPage' ? 'web' : 'cmp-' + n;
$('#cover').innerHTML = S.map(s => `<tr data-m="${s[2]}"><td>SCR-${s[0]}</td><td>${s[1]}</td><td>${s[2]}</td><td>${s[3].split(' ').map(n => `<a href="#${link(n)}">${n}</a>`).join(', ')}</td></tr>`).join('');
$('#ncomp').textContent = C.length;

/* ---------- Tương tác trang ---------- */
const pick = p => [...p.parentElement.children].forEach(x => { const on = x === p; x.className = (on ? 'decided' : 'proposal') + ' plan'; x.setAttribute('aria-pressed', on); x.querySelector('.aimark').outerHTML = on ? chosen : aimark(); });
$$('[data-plans] .plan').forEach(p => { p.tabIndex = 0; p.setAttribute('role', 'button'); p.setAttribute('aria-pressed', p.classList.contains('decided')); p.addEventListener('keydown', e => { if (e.key === 'Enter' || e.key === ' ') { e.preventDefault(); pick(p); } }); });
document.addEventListener('click', e => {
  const b = e.target.closest('button');
  if (!b) { const p = e.target.closest('[data-plans] .plan'); if (p) pick(p); return; }
  const bn = b.closest('.bottomnav'); if (bn) { const all = [...bn.querySelectorAll('button')], k = all.indexOf(b); bn.style.setProperty('--i', k); bn.querySelector('.ind').style.opacity = k === 2 ? 0 : 1; all.forEach(x => { x.classList.remove('go'); x.removeAttribute('aria-current'); }); b.setAttribute('aria-current', 'page'); void b.offsetWidth; b.classList.add('go'); if (k === 2) replayMascot(b.querySelector('.mc')); }
  if ('mood' in b.dataset) replayMascot(b.querySelector('.mc'));
  if (b.dataset.step) { const o = b.parentElement.querySelector('output'); o.textContent = Math.max(1, Math.min(20, +o.textContent + +b.dataset.step)); }
  if (b.closest('[data-toggle]')) { const on = b.getAttribute('aria-pressed') !== 'true'; b.setAttribute('aria-pressed', on); const c = b.querySelector('svg'); if (on) b.insertAdjacentHTML('afterbegin', I('check', 's')); else if (c) c.remove(); }
  const rd = b.closest('[data-radio]'); if (rd) [...rd.children].forEach(x => x.setAttribute('aria-pressed', x === b));
  const tb = b.closest('[data-tabs]'); if (tb) [...tb.children].forEach(x => x.setAttribute('aria-selected', x === b));
  const sr = b.closest('[data-stars]'); if (sr) { const k = [...sr.children].indexOf(b); [...sr.children].forEach((x, i) => x.classList.toggle('on', i <= k)); }
  if (b.dataset.m) { $$('#cover tr').forEach(r => r.hidden = b.dataset.m !== 'all' && r.dataset.m !== b.dataset.m); $$('.filters button').forEach(x => x.setAttribute('aria-pressed', x === b)); }
});
$('#scale').onchange = e => document.body.classList.toggle('scale-130', e.target.checked);
$('#heroBtn').onclick = e => { const on = $('#hero').classList.toggle('chosen'); e.target.textContent = on ? 'Xem lại đề xuất' : 'Chọn phương án này'; $('#heroTxt').textContent = on ? 'Nét liền: bạn đã chốt' : 'Nét đứt: AI đề xuất'; };
const io = new IntersectionObserver(es => es.forEach(e => { if (e.isIntersecting) $$('.side a').forEach(a => a.hash === '#' + e.target.id ? a.setAttribute('aria-current', 'true') : a.removeAttribute('aria-current')); }), { rootMargin: '-10% 0px -80% 0px' });
$$('section[id]').forEach(s => io.observe(s));
