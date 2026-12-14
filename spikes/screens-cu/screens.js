/* Artboard màn app. Mỗi lần chỉ thiết kế một màn, chủ dự án duyệt rồi mới sang màn kế tiếp. Mã và tên màn theo design spec. */
const FLOWS = [
  ['Bắt đầu', [['01', 'Splash'], ['02', 'Hướng dẫn 1'], ['03', 'Hướng dẫn 2'], ['04', 'Hướng dẫn 3'], ['05', 'Đăng nhập'], ['53', 'Đăng ký'], ['54', 'Quên mật khẩu'], ['55', 'Xác minh email'], ['09', 'Điều khoản và chính sách'], ['10', 'Điều khoản khi vào bằng Google']]],
  ['Bốn màn chính', [['51', 'Trang chủ'], ['52', 'Khám phá'], ['11', 'Hành trình (Danh sách chuyến đi)'], ['42', 'Tài khoản']]],
  ['Tạo chuyến', [['12', 'Biểu mẫu chuyến đi'], ['13', 'Thứ tự điểm đến'], ['14', 'Nơi ở đã đặt'], ['16', 'Chờ tạo lịch trình'], ['17', 'Lỗi tạo lịch trình'], ['18', 'Giới hạn tạo lịch trình'], ['19', 'So sánh phương án']]],
  ['Chuyến đi', [['20', 'Lịch trình'], ['21', 'Bản đồ'], ['22', 'Chi phí'], ['24', 'Chi tiết hoạt động'], ['25', 'Sửa hoạt động'], ['26', 'Chọn địa điểm'], ['27', 'Chặng di chuyển'], ['28', 'Đổi thông tin chuyến'], ['30', 'Báo cáo nội dung']]],
  ['Chỉnh lịch với AI', [['15', 'Trò chuyện với AI'], ['29', 'Tối ưu lịch trình'], ['31', 'Hoạt động thay thế'], ['32', 'Thay địa điểm'], ['33', 'Gợi ý gần đây']]],
  ['Đi cùng nhau', [['34', 'Thành viên chuyến đi'], ['49', 'Lời mời chuyến đi'], ['23', 'Chi tiêu'], ['50', 'Khoản chi'], ['35', 'Chia chi phí']]],
  ['Cộng đồng', [['36', 'Địa điểm đã lưu'], ['37', 'Cộng đồng'], ['38', 'Bài đăng'], ['39', 'Đăng chuyến đi'], ['56', 'Một nơi vừa ghé'], ['40', 'Điều khoản đăng bài'], ['41', 'Báo cáo bài đăng']]],
  ['Tài khoản và lỗi', [['45', 'Liên kết tài khoản'], ['46', 'Quyền riêng tư'], ['47', 'Xoá tài khoản'], ['43', 'Thông tin ứng dụng'], ['48', 'Lỗi chung']]]
];
/* Chữ Travel Connect, lấy từ brand/logo/horizontal-on-blue.svg */
const WORD = `<svg class="word" viewBox="106 14 537 84" role="img" aria-label="Travel Connect"><g transform="translate(114 22) scale(.62)"><path d="M20 20V76A14 14 0 0 0 34 90H37M9 40H37" fill="none" stroke="#fff" stroke-width="15" stroke-linecap="round" stroke-linejoin="round"/><path d="M62 90V40M62 65A25 25 0 0 1 87 40" fill="none" stroke="#fff" stroke-width="15" stroke-linecap="round" stroke-linejoin="round"/><path d="M112 65a25 25 0 1 0 50 0a25 25 0 1 0 -50 0M162 90V40" fill="none" stroke="#fff" stroke-width="15" stroke-linecap="round" stroke-linejoin="round"/><path d="M187 40L208 90L229 40" fill="none" stroke="#fff" stroke-width="15" stroke-linecap="round" stroke-linejoin="round"/><path d="M254 65H304A25 25 0 1 0 296.7 82.7" fill="none" stroke="#fff" stroke-width="15" stroke-linecap="round" stroke-linejoin="round"/><path d="M329 90V12" fill="none" stroke="#fff" stroke-width="15" stroke-linecap="round" stroke-linejoin="round"/><g transform="translate(370 0)"><path d="M51.7 47.300A25 25 0 1 0 51.7 82.7" fill="none" stroke="#fff" stroke-width="15" stroke-linecap="round" stroke-linejoin="round"/><path d="M77 65a25 25 0 1 0 50 0a25 25 0 1 0 -50 0" fill="none" stroke="#fff" stroke-width="15" stroke-linecap="round" stroke-linejoin="round"/><path d="M152 90V40M152 65A25 25 0 0 1 202 65V90" fill="none" stroke="#fff" stroke-width="15" stroke-linecap="round" stroke-linejoin="round"/><path d="M227 90V40M227 65A25 25 0 0 1 277 65V90" fill="none" stroke="#fff" stroke-width="15" stroke-linecap="round" stroke-linejoin="round"/><path d="M302 65H352A25 25 0 1 0 344.7 82.7" fill="none" stroke="#fff" stroke-width="15" stroke-linecap="round" stroke-linejoin="round"/><path d="M419.7 47.300A25 25 0 1 0 419.7 82.7" fill="none" stroke="#fff" stroke-width="15" stroke-linecap="round" stroke-linejoin="round"/><path d="M456 20V76A14 14 0 0 0 470 90H473M445 40H473" fill="none" stroke="#fff" stroke-width="15" stroke-linecap="round" stroke-linejoin="round"/></g></g></svg>`;
const SYS = '<span class="sys" aria-hidden="true">09:30<i></i></span>', HOME = '<span class="home" aria-hidden="true"></span>';

/* SCR-APP-01: tuyến đường nét đứt màu nón đi ngang màn, ghim đứng trên tuyến */
const ROUTE = 'M-12 150C60 96 168 132 150 206S24 262 40 356S110 466 180 455S292 362 372 402';
const splash = (slow = false) => `${SYS}<svg class="sky" viewBox="0 0 360 780" aria-hidden="true"><defs><mask id="m${+slow}" maskUnits="userSpaceOnUse" x="-20" y="0" width="400" height="780"><path class="draw" pathLength="1" d="${ROUTE}" fill="none" stroke="#fff" stroke-width="12"/></mask></defs><path fill="var(--blue-700)" opacity=".45" d="M0 664C60 640 120 640 180 664S300 688 360 664V780H0Z"/><path fill="var(--blue-700)" d="M0 712C60 692 120 692 180 712S300 732 360 712V780H0Z"/><path mask="url(#m${+slow})" d="${ROUTE}" fill="none" stroke="var(--sun-400)" stroke-width="5" stroke-linecap="round" stroke-dasharray="2 13"/></svg>${mascot('hi')}${WORD}${slow ? '<span class="spin" role="status" aria-label="Đang tải"></span>' : ''}${HOME}`;

/* SCR-APP-02, 03, 04 chung khung: hình minh hoạ nửa trên, mép sóng, chữ, ba chấm, nút chính */
const intro = (n, art, title, text) => `${SYS}<div class="art" data-replay>${art}<svg class="edge" viewBox="0 0 360 48" preserveAspectRatio="none" aria-hidden="true"><path d="M0 24C60 0 120 0 180 24S300 48 360 24V49H0Z"/></svg></div><div class="say"><h3 class="t-display">${title}</h3><p>${text}</p></div><div class="foot"><div class="dots" role="img" aria-label="Màn ${n} trên 3">${[1, 2, 3].map(i => `<i ${i === n ? 'class="on"' : ''}></i>`).join('')}</div><button type="button" class="btn primary block">${n < 3 ? 'Tiếp' : 'Bắt đầu'}</button></div><span class="home dark" aria-hidden="true"></span>`;
/* Bốn điều người dùng kể là bốn chặng trên tuyến đường, nhân vật đứng ở cuối */
const TELL = [['pin', 'Vũng Tàu', 24, 100], ['calendar', '18/12 đến 20/12', 148, 164], ['person', '2 người', 36, 232], ['wallet', '5.000.000 đ', 176, 292]];
const TELLR = 'M76 118C150 112 226 136 226 182S112 206 82 250S176 296 236 310S214 396 94 410';
const art1 = `<div class="photo" style="background-image:url(../mockups-cu/photos/vungtau.jpg)"></div><svg class="sky" viewBox="0 0 360 456" aria-hidden="true"><defs><mask id="t1" maskUnits="userSpaceOnUse" x="0" y="0" width="360" height="456"><path class="draw" pathLength="1" d="${TELLR}" fill="none" stroke="#fff" stroke-width="12"/></mask></defs><path mask="url(#t1)" d="${TELLR}" fill="none" stroke="var(--sun-400)" stroke-width="5" stroke-linecap="round" stroke-dasharray="2 13"/></svg>${TELL.map(([i, s, x, y], k) => `<span class="tell" style="left:${x}px;top:${y}px;--k:${k}">${icon(i, 'b')}${s}</span>`).join('')}${mascot('hi')}`;

/* Ba phương án là một chồng thẻ: thẻ trước mở lịch từng ngày, hai thẻ sau lộ tên và chi phí để so sánh; chỉ để xem, không bấm được */
const PLAN3 = [['Phương án 1', '3.960.000 đ', ['Hải đăng, Bãi Trước', 'Bãi Sau, Hòn Bà', 'Tượng Chúa Kitô']], ['Phương án 2', '2.850.000 đ'], ['Phương án 3', '4.760.000 đ']];
const PLANR = 'M-12 84C20 60 30 120 60 150M290 270C350 320 330 372 270 372S170 420 94 410';
const HAT = '<i class="hatdisc"><svg viewBox="17 18 74 38" aria-hidden="true"><path fill="var(--sun-400)" d="M54 20C62 35 74 44 87 49C90 50.500 89 54 86 54H22C19 54 18 50.500 21 49C34 44 46 35 54 20Z"/></svg></i>';
const art2 = `<svg class="sky" viewBox="0 0 360 456" aria-hidden="true"><defs><mask id="t2" maskUnits="userSpaceOnUse" x="-12" y="0" width="372" height="456"><path class="draw" pathLength="1" d="${PLANR}" fill="none" stroke="#fff" stroke-width="12"/></mask></defs><path mask="url(#t2)" d="${PLANR}" fill="none" stroke="var(--sun-400)" stroke-width="5" stroke-linecap="round" stroke-dasharray="2 13"/></svg>${PLAN3.map(([n, m, days], k) => `<div class="offer o${k}" style="--k:${k}"><p>${HAT}${n}<b>${m}</b></p>${days ? `<ol>${days.map((d, i) => `<li><span>Ngày ${i + 1}</span>${d}</li>`).join('')}</ol>` : ''}</div>`).join('')}${mascot('happy', 'inv')}`;

/* Lịch đã chọn: cùng chỗ với thẻ trước của Hướng dẫn 2 nhưng nền liền, không nón lá. Dòng giữa đang được đổi giờ. App đổi giờ chứ không kéo thả (SCR-APP-20) */
const DAY1 = [['08:30', 'landscape', 'Hải đăng', 'Tham quan'], ['12:00', 'restaurant', 'Quán bánh khọt', 'Ăn uống', '11:30'], ['15:30', 'landscape', 'Bãi Trước', 'Tham quan']];
const DAYR = 'M-12 84C20 60 30 120 60 150M290 270C350 320 330 372 270 372S170 420 94 410';
const art3 = `<svg class="sky" viewBox="0 0 360 456" aria-hidden="true"><defs><mask id="t3" maskUnits="userSpaceOnUse" x="-12" y="0" width="372" height="456"><path class="draw" pathLength="1" d="${DAYR}" fill="none" stroke="#fff" stroke-width="12"/></mask></defs><path mask="url(#t3)" d="${DAYR}" fill="none" stroke="var(--sun-400)" stroke-width="5" stroke-linecap="round" stroke-dasharray="2 13"/></svg><div class="dayc"><p><i class="okdisc">${icon('check', 'b')}</i>Ngày 1<span>T6, 18/12</span></p>${DAY1.map(([t, i, n, d, old]) => `<div class="stop ${old ? 'edit' : ''}"><time>${old ? `<s>${old}</s>` : ''}${t}</time><i class="ic">${icon(i, 'd')}</i><div><b>${n}</b>${d}</div>${old ? `<i class="pen">${icon('edit', 'b')}</i>` : ''}</div>`).join('')}</div>${mascot('hi', 'inv')}`;

/* SCR-APP-05. Nhân vật phản ứng theo trạng thái: nhắm mắt khi gõ mật khẩu, bối rối khi lỗi */
const GLOGO = '<svg class="g" viewBox="0 0 48 48" aria-hidden="true"><path fill="#EA4335" d="M24 9.5c3.540 0 6.710 1.220 9.210 3.600l6.850-6.850C35.900 2.380 30.470 0 24 0 14.620 0 6.510 5.380 2.560 13.220l7.980 6.190C12.430 13.720 17.740 9.500 24 9.500z"/><path fill="#4285F4" d="M46.980 24.550c0-1.570-.15-3.090-.38-4.550H24v9.020h12.940c-.58 2.960-2.260 5.480-4.780 7.180l7.730 6c4.510-4.180 7.090-10.360 7.090-17.650z"/><path fill="#FBBC05" d="M10.530 28.590c-.48-1.450-.76-2.990-.76-4.590s.27-3.140.76-4.590l-7.980-6.190C.92 16.460 0 20.120 0 24c0 3.880.92 7.540 2.560 10.780l7.970-6.190z"/><path fill="#34A853" d="M24 48c6.480 0 11.930-2.130 15.890-5.810l-7.730-6c-2.150 1.450-4.920 2.300-8.160 2.300-6.260 0-11.570-4.220-13.470-9.910l-7.980 6.190C6.510 42.620 14.620 48 24 48z"/></svg>';
const field = (id, label, type, value, { c = '', err = '', help = '', off = '' } = {}) => `<div class="field ${err ? 'error' : c}"><label for="${id}">${label}</label><div class="fbox"><input id="${id}" type="${type}" value="${value}" ${off} ${err ? `aria-invalid="true" aria-describedby="${id}e"` : ''}>${type === 'password' ? `<button type="button" class="seen" aria-label="Hiện mật khẩu" ${off}>${icon('eye')}</button>` : ''}</div>${err ? `<p class="help" id="${id}e">${icon('error', 'r', 's')}<span>${err}</span></p>` : help ? `<p class="help">${help}</p>` : ''}</div>`;
const bar = (kind, ic, text, shut = false) => `<div class="banner ${kind}" role="status">${icon(ic)}<div>${text}</div>${shut ? `<button type="button" class="seen" aria-label="Đóng thông báo">${icon('close')}</button>` : ''}</div>`;
const KEYS = `<div class="keys" aria-hidden="true">${['1234567890', 'qwertyuiop', 'asdfghjkl', '⇧zxcvbnm⌫'].map(r => `<p>${[...r].map(k => `<i>${k}</i>`).join('')}</p>`).join('')}<p><i class="w">?123</i><i class="sp">Tiếng Việt</i><i class="w go">Xong</i></p></div>`;
let nLogin = 0;
const login = ({ mood = 'hi', top = '', email = '', emailOpt = {}, pass = '', passOpt = {}, busy = false, kb = false, snack = '' } = {}) => {
  const id = `l${++nLogin}`, off = busy ? 'disabled' : '';
  return `<div class="view ui login ${kb ? 'kb' : ''}">${SYS}<div class="hero"><svg class="edge" viewBox="0 0 360 48" preserveAspectRatio="none" aria-hidden="true"><path d="M0 24C60 0 120 0 180 24S300 48 360 24V49H0Z"/></svg><div class="brand">${WORD}<p>Lên kế hoạch chuyến đi trong vài phút</p></div>${mascot(mood, 'inv')}</div><div class="form">${top}${field(id + 'a', 'Email', 'email', email, { off, ...emailOpt })}${field(id + 'b', 'Mật khẩu', 'password', pass, { off, ...passOpt })}<button type="button" class="btn text forgot" ${off}>Quên mật khẩu?</button><button type="button" class="btn primary block ${busy ? 'busy' : ''}" ${busy ? 'aria-busy="true"' : ''}>${busy ? '<span class="spin"></span>Đang đăng nhập…' : 'Đăng nhập'}</button>${kb ? '' : `<p class="or">hoặc</p><button type="button" class="btn block google" ${off}>${GLOGO}Tiếp tục bằng Google</button><p class="new">Chưa có tài khoản?<button type="button" class="btn text" ${off}>Tạo tài khoản</button></p>`}</div>${snack ? `<div class="snackbar" role="status"><span>${snack}</span><button type="button">Thử lại</button></div>` : ''}${kb ? KEYS : ''}<span class="home dark" aria-hidden="true"></span></div>`;
};
const ME = 'ban@vidu.vn', PW = 'matkhau123';
const LOGIN = [
  ['', login()],
  ['Đang gõ mật khẩu', login({ mood: 'sleep', email: ME, pass: 'matkh', passOpt: { c: 'focus' }, kb: true })],
  ['Bỏ trống email', login({ emailOpt: { err: 'Nhập email của bạn.' } })],
  ['Đang tải', login({ mood: 'think', email: ME, pass: PW, busy: true })],
  ['Sai email hoặc mật khẩu', login({ mood: 'oops', email: ME, pass: PW, passOpt: { err: 'Email hoặc mật khẩu chưa đúng.' } })],
  ['Phiên hết hạn', login({ email: ME, top: bar('', 'info', 'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.') })],
  ['Sau khi xoá tài khoản', login({ top: bar('', 'info', 'Tài khoản của bạn đã được xoá.', true) })]
];

/* SCR-APP-53. Khung màn con: thanh trên có nút quay lại, tiêu đề lớn, tuyến đường dẫn tới nhân vật; thân cuộn được. Có bàn phím thì tiêu đề lên thanh trên */
const page = ({ title, mood = 'hi', kb = false, body, cls = '' }) => `<div class="view ui page ${cls} ${kb ? 'kb' : ''}"><span class="sys ink" aria-hidden="true">09:30<i></i></span><div class="appbar ${kb ? 'on' : ''}"><button type="button" class="iconbtn" aria-label="Quay lại">${icon('back')}</button><div class="ttl">${kb ? `<b>${title}</b>` : ''}</div>${kb ? mascot(mood) : ''}</div><div class="scroll">${kb ? '' : `<div class="lead"><h3 class="t-display">${title}</h3><svg class="path" viewBox="0 0 312 40" aria-hidden="true"><path d="M2 12C60 40 130 -4 190 16S250 38 268 30" fill="none" stroke="var(--sun-400)" stroke-width="5" stroke-linecap="round" stroke-dasharray="2 13"/></svg>${mascot(mood)}</div>`}${body}</div>${kb ? KEYS : ''}<span class="home dark" aria-hidden="true"></span></div>`;
/* Ô đồng ý, SCR-APP-53 */
const agreeBox = ({ id, agree = false, err = '', off = '' }) => `<div class="agree ${err ? 'error' : ''}"><label class="check"><input type="checkbox" ${agree ? 'checked' : ''} ${off} ${err ? `aria-invalid="true" aria-describedby="${id}c"` : ''}><span>Tôi đủ 18 tuổi, đồng ý <a href="#scr-app-09">Điều khoản sử dụng</a> và việc xử lý dữ liệu cá nhân theo <a href="#scr-app-09">Chính sách quyền riêng tư</a>.</span></label>${err ? `<p class="errline" id="${id}c">${icon('error', 'r', 's')}<span>${err}</span></p>` : ''}</div>`;
let nSign = 0;
const signup = ({ mood = 'hi', top = '', email = '', emailErr = '', pass = '', passOpt = {}, agree = false, agreeErr = '', busy = false, kb = false, lock = false } = {}) => {
  const id = `s${++nSign}`, off = busy ? 'disabled' : '';
  return page({ title: 'Tạo tài khoản', mood, kb, body: `<div class="form">${top}${field(id + 'a', 'Email', 'email', email, { off, err: emailErr })}${field(id + 'b', 'Mật khẩu', 'password', pass, { help: 'Ít nhất 8 ký tự.', off, ...passOpt })}${agreeBox({ id, agree, err: agreeErr, off })}<button type="button" class="btn primary block ${busy ? 'busy' : ''}" ${busy ? 'aria-busy="true"' : ''} ${lock ? 'disabled' : ''}>${busy ? '<span class="spin"></span>Đang tạo tài khoản…' : 'Tạo tài khoản'}</button>${kb ? '' : `<p class="or">hoặc</p><button type="button" class="btn block google" ${off}>${GLOGO}Tiếp tục bằng Google</button><p class="new">Đã có tài khoản?<button type="button" class="btn text" ${off}>Đăng nhập</button></p>`}</div>` });
};
const SIGNUP = [
  ['', signup()],
  ['Đang gõ mật khẩu', signup({ mood: 'sleep', email: ME, pass: 'matkhau', passOpt: { c: 'focus' }, kb: true })],
  ['Đang tải', signup({ mood: 'think', email: ME, pass: PW, agree: true, busy: true })],
  ['Lỗi nhập', signup({ mood: 'oops', email: 'ban@vidu', emailErr: 'Email không đúng định dạng.', pass: 'matkh', passOpt: { err: 'Mật khẩu cần ít nhất 8 ký tự.' }, agree: true })],
  ['Email đã có tài khoản', signup({ mood: 'oops', email: ME, emailErr: 'Email này đã có tài khoản. <button type="button" class="linkbtn">Đăng nhập</button>', pass: PW, agree: true })],
  ['Chưa đánh dấu', signup({ mood: 'oops', email: ME, pass: PW, agreeErr: 'Bạn cần xác nhận đủ 18 tuổi và đồng ý điều khoản để tạo tài khoản.' })],
  ['Điều khoản vừa đổi', signup({ email: ME, pass: PW, top: bar('warning', 'warning', 'Điều khoản đã được cập nhật, vui lòng xem lại.') })]
];

/* SCR-APP-54. Không gửi được vì lý do nào thì nút chính đổi sang đúng việc người dùng nên làm */
let nForgot = 0;
const forgot = ({ mood = 'hi', top = '', email = ME, opt = {}, busy = false, kb = false, act = '' } = {}) => page({ title: 'Đặt lại mật khẩu', mood, kb, body: `<div class="form"><p class="sub">Nhập email bạn đã dùng để tạo tài khoản.</p>${top}${field('q' + ++nForgot, 'Email', 'email', email, { off: busy ? 'disabled' : '', ...opt })}<div class="go1">${act || `<button type="button" class="btn primary block ${busy ? 'busy' : ''}" ${busy ? 'aria-busy="true"' : ''}>${busy ? '<span class="spin"></span>Đang gửi…' : 'Gửi liên kết'}</button>`}</div></div>` });
/* Lá thư bay theo tuyến đường tới nhân vật */
const letter = mood => `<div class="letter" data-replay><svg viewBox="0 0 312 200" aria-hidden="true"><path d="M4 150C50 90 78 176 122 132" fill="none" stroke="var(--sun-400)" stroke-width="5" stroke-linecap="round" stroke-dasharray="2 13"/><g class="env"><rect x="100" y="52" width="136" height="96" rx="14" fill="#fff" stroke="var(--blue-600)" stroke-width="4"/><path d="M106 62L160 104Q168 110 176 104L230 62" fill="none" stroke="var(--blue-600)" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"/></g></svg>${mascot(mood)}</div>`;
const mail = ({ mood = 'happy', back = true, msg, acts, top = '', snack = '', cls = '' }) => `<div class="view ui page sent play ${cls}"><span class="sys ink" aria-hidden="true">09:30<i></i></span><div class="appbar">${back ? `<button type="button" class="iconbtn" aria-label="Quay lại">${icon('back')}</button>` : ''}<div class="ttl"></div></div><div class="scroll">${letter(mood)}<div class="mailmsg"><h3 class="t-display">Kiểm tra hộp thư</h3>${msg}</div>${top ? `<div class="form note">${top}</div>` : ''}<div class="acts">${acts}</div></div>${snack ? `<div class="snackbar" role="status"><span>${snack}</span></div>` : ''}<span class="home dark" aria-hidden="true"></span></div>`;
const sent = (snack = '') => mail({ snack, msg: `<p class="to">${ME}</p><p>Không thấy thư? Xem mục thư rác.</p>`, acts: '<button type="button" class="btn primary block">Về Đăng nhập</button><button type="button" class="btn text block">Gửi lại</button>' });
const FORGOT = [
  ['', forgot()],
  ['Gửi xong', sent()],
  ['Đã gửi lại', sent('Đã gửi lại thư.')],
  ['Đang gõ email', forgot({ email: 'ban@vi', opt: { c: 'focus' }, kb: true })],
  ['Đang tải', forgot({ mood: 'think', busy: true })],
  ['Email sai định dạng', forgot({ mood: 'oops', email: 'ban@vidu', opt: { err: 'Email không đúng định dạng.' } })],
  ['Email chưa đăng ký', forgot({ mood: 'oops', opt: { err: 'Email này chưa có tài khoản. <button type="button" class="linkbtn">Tạo tài khoản</button>' } })],
  ['Chỉ dùng Google', forgot({ top: bar('', 'info', 'Tài khoản này đăng nhập bằng Google, không có mật khẩu.'), act: `<button type="button" class="btn block google">${GLOGO}Tiếp tục bằng Google</button>` })],
  ['Email chưa xác minh', forgot({ mood: 'oops', top: bar('warning', 'warning', 'Email này chưa được xác minh nên chưa đặt lại mật khẩu được.'), act: '<button type="button" class="btn primary block">Về Đăng nhập</button>' })]
];

/* SCR-APP-55. Vào từ Đăng ký nên không có nút quay lại; mở từ Tài khoản thì có */
const verify = ({ busy = false, ...o } = {}) => mail({ back: false, cls: 'three', msg: `<p>Chúng tôi đã gửi liên kết xác minh tới <b class="to">${ME}</b>.</p><p>Xác minh để đặt lại được mật khẩu khi quên.</p>`, acts: `<button type="button" class="btn primary block ${busy ? 'busy' : ''}" ${busy ? 'aria-busy="true"' : ''}>${busy ? '<span class="spin"></span>Đang kiểm tra…' : 'Tôi đã xác minh'}</button><button type="button" class="btn secondary block" ${busy ? 'disabled' : ''}>Gửi lại thư</button><button type="button" class="btn text block" ${busy ? 'disabled' : ''}>Để sau</button>`, ...o });
const VERIFY = [
  ['', verify()],
  ['Đang tải', verify({ mood: 'think', busy: true })],
  ['Chưa xác minh', verify({ mood: 'oops', top: bar('warning', 'warning', 'Chưa thấy xác minh. Mở liên kết trong thư rồi thử lại.') })],
  ['Vừa gửi lại', verify({ snack: 'Đã gửi lại thư.' })]
];

/* SCR-APP-09. Hai văn bản là trang web hiện ngay trong app. Chữ ở đây là văn bản mẫu để xem bố cục, bản thật do chủ dự án duyệt */
const LEGAL = [
  ['Điều khoản', 'Điều khoản sử dụng', [['Ai dùng được ứng dụng', 'Bạn cần đủ 18 tuổi và đồng ý với điều khoản này để tạo tài khoản.'], ['Lịch trình do AI đề xuất', '<strong>Lịch trình chỉ để tham khảo.</strong> Bạn là người chọn phương án và có thể sửa lịch bất cứ lúc nào. Hãy kiểm giờ mở cửa trước khi đi.'], ['Chi phí là ước tính', 'Số tiền trong ứng dụng là ước tính và có thể khác giá thực tế. Phần chưa có giá được ghi rõ là chưa gồm.'], ['Tài khoản của bạn', 'Giữ kín mật khẩu. Bạn có thể xoá tài khoản ngay trong ứng dụng.']]],
  ['Quyền riêng tư', 'Chính sách quyền riêng tư', [['Dữ liệu chúng tôi thu thập', 'Email, cách bạn đăng nhập, thông tin chuyến đi và những thay đổi bạn làm trên lịch trình.'], ['Vì sao cần dữ liệu này', 'Để bạn đăng nhập, để lập lịch trình, ước tính chi phí và lưu chuyến đi.'], ['Chia sẻ với bên xử lý', 'Dịch vụ AI chỉ nhận thông tin chuyến đi cần cho việc lập lịch, không nhận email của bạn.'], ['Xoá dữ liệu', 'Khi bạn xoá tài khoản, dữ liệu đang dùng được xoá ngay.']]]
];
let nLegal = 0;
const legal = (on = 0, wait = false) => {
  const id = `g${++nLegal}`;
  const text = ([, h, l], i) => `<article id="${id}p${i}" role="tabpanel" aria-labelledby="${id}t${i}" ${i === on ? '' : 'hidden'}><p class="ver">Phiên bản 2026-10-25</p><h3 class="t-title-lg">${h}</h3><details><summary>Mục lục${icon('arrowDown', 'r', 's')}</summary><ol>${l.map(([q], k) => `<li><a href="#${id}s${i}${k}">${q}</a></li>`).join('')}</ol></details>${l.map(([q, a], k) => `<section id="${id}s${i}${k}"><h4 class="t-title-md">${q}</h4><p>${a}</p></section>`).join('')}</article>`;
  return `<div class="view ui page legal"><span class="sys ink" aria-hidden="true">09:30<i></i></span><div class="appbar on"><button type="button" class="iconbtn" aria-label="Quay lại">${icon('back')}</button><div class="ttl"><b>Điều khoản và chính sách</b></div></div><div class="tabs" role="tablist" aria-label="Văn bản">${LEGAL.map(([n], i) => `<button type="button" role="tab" id="${id}t${i}" aria-controls="${id}p${i}" aria-selected="${i === on}">${n}</button>`).join('')}</div><div class="scroll" tabindex="0">${wait ? `<div class="wait" role="img" aria-label="Đang tải">${[40, 70, 0, 100, 100, 60, 0, 55, 100, 90].map(w => w ? `<div class="skel" style="width:${w}%"></div>` : '<br>').join('')}</div>` : LEGAL.map(text).join('')}</div><span class="home dark" aria-hidden="true"></span></div>`;
};

/* SCR-APP-10. Vào bằng Google lần đầu: đọc cả hai văn bản trên một trang cuộn, ô đồng ý ở cuối nội dung, nút đi tiếp ghim ở đáy màn nên luôn thấy */
let nG = 0;
const NEED = 'Bạn cần xác nhận đủ 18 tuổi và đồng ý điều khoản để tạo tài khoản.';
const gAgree = o => agreeBox(o).replace(/<a [^>]*>/g, '<b>').replace(/<\/a>/g, '</b>');
const gterms = ({ mood = 'hi', end = false, agree = false, err = '', busy = false } = {}) => {
  const id = `t${++nG}`, off = busy ? 'disabled' : '';
  return `<div class="view ui page legal gterms"><span class="sys ink" aria-hidden="true">09:30<i></i></span><div class="appbar on"><button type="button" class="iconbtn" aria-label="Quay lại Đăng nhập" ${off}>${icon('back')}</button><div class="ttl"><b>Điều khoản và chính sách</b></div></div><div class="scroll" tabindex="0" ${end ? 'data-end' : ''}>${LEGAL.map(([, h, l], i) => `<article><h3 class="t-title-lg">${h}</h3>${i ? '' : '<p class="ver">Phiên bản 2026-10-25</p>'}${l.map(([q, x]) => `<section><h4 class="t-title-md">${q}</h4><p>${x}</p></section>`).join('')}</article>`).join('')}<div class="sign">${mascot(mood)}${gAgree({ id, agree, err, off })}</div></div><div class="foot"><button type="button" class="btn primary block go-on ${busy ? 'busy' : ''}" ${busy ? 'aria-busy="true"' : ''}>${busy ? '<span class="spin"></span>Đang tạo tài khoản…' : 'Đồng ý và tiếp tục'}</button></div><span class="home dark" aria-hidden="true"></span></div>`;
};

/* SCR-APP-51. Bốn màn chính chung khung: thân cuộn được, thanh đáy nổi trên thân. Đầu màn, thẻ chuyến, dải địa điểm lấy từ design-system/top.js */
const TL = topScreens('../mockups-cu/photos/');
const NAVS = [['Trang chủ', 'home'], ['Khám phá', 'explore'], 0, ['Hành trình', 'luggage'], ['Tài khoản', 'person']];
const navbar = k => `<nav class="bottomnav" style="--i:${k}" aria-label="Điều hướng chính"><span class="bg" aria-hidden="true"><i></i><span><svg viewBox="0 0 120 60"><path d="M0 0H11.16A12 12 0 0 1 23.12 11.02A37 37 0 0 0 96.88 11.02A12 12 0 0 1 108.84 0H120V60H0Z"/></svg><i></i></span><i></i></span><span class="ind"></span>${NAVS.map((x, i) => x ? `<button type="button" ${i === k ? 'aria-current="page"' : ''}>${navIcon(x[1])}${x[0]}</button>` : `<button type="button" class="ai" aria-label="Tạo với AI"><span class="aidisc">${mascot('hi', 'inv still')}</span></button>`).join('')}</nav>`;
const main = (k, body, { at = '09:30' } = {}) => `<div class="view ui main"><span class="sys ink" aria-hidden="true">${at}<i></i></span><div class="roll">${body}</div>${navbar(k)}<span class="home dark" aria-hidden="true"></span></div>`;
const nb = t => t.replace(/ /g, '&nbsp;');
const pic = p => `style="background-image:url(../mockups-cu/photos/${p}.jpg)"`;
/* Nơi trong lịch không có ảnh từ backend: ảnh trên thẻ là ảnh điểm đến và không ghi tên nơi đó lên ảnh */
const spot = (ic, small, name, desc = '') => `<div class="tl-next"><i>${icon(ic, 'd', 'duo')}</i><span><small>${small}</small><b>${name}</b>${desc}</span></div>`;
/* SCR-APP-51b là bố cục chuẩn của Trang chủ: trợ lý AI, banner, Kiểu đi, Lịch trình gợi ý. Đã có chuyến thì thẻ chuyến đứng vào chỗ banner.
 * Ý tưởng là nội dung đặt sẵn trong app, không phải kết quả AI: không nón lá, không nét đứt, không ghi giá. Sở thích lấy từ tám nhóm của backend */
const IDEAS = [[['dalat'], 'Đà Lạt', 3, 'Thiên nhiên, chụp ảnh'], [['danang', 'hoian'], 'Đà Nẵng, Hội An', 4, 'Biển, ẩm thực'], [['hanoi'], 'Hà Nội', 2, 'Văn hoá, lịch sử'], [['vungtau'], 'Vũng Tàu', 2, 'Biển, nghỉ dưỡng'], [['hue'], 'Huế', 2, 'Văn hoá, ẩm thực'], [['nhatrang'], 'Nha Trang', 3, 'Biển, vui chơi']];
const ideas = `<div class="tl-sec"><h4>Lịch trình gợi ý</h4></div><div class="tl-rail">${IDEAS.map(([ps, n, d, t]) => `<button type="button" class="idea" aria-label="Dùng ý tưởng ${n} ${d} ngày, ${t}">${ps.map(p => `<i ${pic(p)}></i>`).join('')}<em>${d} ngày</em><span class="tl-cap"><b>${n}</b>${t}</span></button>`).join('')}</div>`;
/* CAMP là tấm chiến dịch mẫu, bản thật lấy từ máy chủ. Banner tự chạy 5 giây một tấm; vuốt, chạm hoặc bấm dừng thì thôi chạy. Nội dung đặt sẵn trong app, không phải quảng cáo */
const CAMP = ['', 'Tết này đi đâu?', 'Lên lịch sớm cho cả nhà'];
const PROMO = [CAMP, ['vungtau', 'Cuối tuần đi biển?', 'Vũng Tàu, 2 ngày'], ['hoian', 'Ăn gì ở Hội An?', 'Lên một chuyến ẩm thực'], ['hanoi', 'Hai ngày ở Hà Nội', 'Văn hoá, lịch sử']];
const promo = `<section class="promo lite" aria-roledescription="băng chuyền" aria-label="Gợi ý cho bạn"><div class="track">${PROMO.map(([p, t, d], k) => `<button type="button" ${p ? pic(p) : 'class="sun"'} aria-label="${k + 1} trên ${PROMO.length}: ${t} ${d}"><span><b>${t}</b>${d}</span>${p ? '' : mascot('happy')}</button>`).join('')}</div><div class="ctl"><span class="pg" aria-hidden="true">${PROMO.map((_, k) => `<i class="${k ? '' : 'on'}"></i>`).join('')}</span><button type="button" class="pp" aria-label="Dừng banner">${icon('pause', 'f')}</button></div></section>`;
/* Đã có chuyến: banner chiến dịch thấp, đứng yên, đóng được; chỉ có khi đang có chiến dịch, không hiện lúc đang đi */
const camp = `<div class="camp"><button type="button" class="go"><span><b>${CAMP[1]}</b>${CAMP[2]}</span>${mascot('happy')}</button><button type="button" class="off" aria-label="Đóng ${CAMP[1]}">${icon('close', 'b')}</button></div>`;
/* Tám nhóm sở thích của backend (`Interest`), bấm một nhóm thì biểu mẫu mở ra với nhóm đó đã chọn */
const KINDS = [['beach', 'Biển'], ['nature', 'Thiên nhiên'], ['restaurant', 'Ẩm thực'], ['culture', 'Văn hoá, lịch sử'], ['camera', 'Chụp ảnh'], ['shopping', 'Mua sắm'], ['fun', 'Vui chơi'], ['relax', 'Nghỉ dưỡng']];
const kinds = `<div class="tl-sec"><h4>Bạn thích kiểu đi nào?</h4></div><div class="kinds">${KINDS.map(([i, n]) => `<button type="button"><i>${icon(i, 'd', 'duo')}</i>${n}</button>`).join('')}</div>`;
/* Lối vào trợ lý AI (SCR-APP-15). Khi backend chưa có phần trò chuyện thì mở Biểu mẫu chuyến đi.
 * Có lịch sắp tới thì bên phải thanh là nút mũi tên xuống: sổ xuống các điểm của ngày gần nhất và nút vào Lịch trình */
const askAi = `<span class="face">${mascot('hi')}</span><span class="txt"><b>Hỏi trợ lý AI</b>Lên lịch, ${nb('tư vấn địa điểm')}</span>`;
const asst = `<div class="tl-pad"><button type="button" class="asst">${askAi}<span class="go">${icon('arrowRight', 'b')}</span></button></div>`;
const stops = l => `<ol class="after">${l.map(([t, n, d = '']) => `<li><time>${t}</time><i>${icon('landscape', 'd', 'duo')}</i><span><b>${n}</b>${d}</span></li>`).join('')}</ol>`;
const asstPlan = ([title, date, list], open = false) => `<div class="tl-pad combo ${open ? 'open' : ''}"><div class="asst"><button type="button" class="ask">${askAi}</button><button type="button" class="more" aria-expanded="${open}" aria-label="Lịch sắp tới">${icon('arrowDown', 'b')}</button></div><div class="drop"><p><b>${title}</b>${date}</p>${stops(list)}<button type="button" class="btn primary">Theo dõi lịch trình</button></div></div>`;
const PLAN = {
  soon: ['Vũng Tàu, ngày 1', 'T6, 18/12/2026, còn 6 ngày', [['08:30', 'Hải đăng Vũng Tàu'], ['10:30', 'Bạch Dinh'], ['15:30', 'Mũi Nghinh Phong']]],
  now: ['Hôm nay, ngày 2 ở Vũng Tàu', 'T7, 19/12/2026', [['10:30', 'Tượng Chúa Kitô Vua', 'Tiếp theo'], ['15:30', 'Công viên Bãi Trước'], ['18:00', 'Bãi Sau']]],
  next: ['Ngày mai, ngày 3 ở Vũng Tàu', 'CN, 20/12/2026', [['08:30', 'Hòn Bà'], ['10:30', 'Chợ Vũng Tàu']]]
};
const mine = `<div class="tl-sec"><h4>Chuyến của bạn</h4><button type="button">Xem tất cả</button></div>`;
/* Tên mẫu. Backend chưa có tên người dùng; chưa có tên thì chỉ hiện lời chào */
const USERNAME = 'Minh Anh';
/* Phần dưới giống nhau ở mọi dạng */
const more = kinds + ideas;
/* Tiêu đề chỉ có hai câu: cố định, hoặc ngày thứ mấy khi đang đi */
const ASK = 'Bạn muốn đi đâu?', DAY = `Ngày 2 ở ${nb('Vũng Tàu')}`;
const home = {
  soon: open => main(0, TL.head(ASK, 'Chào buổi sáng', USERNAME) + asstPlan(PLAN.soon, open) + mine + `<div class="tl-pad">${TL.hero(TL.first)}</div>` + camp + more),
  fresh: () => main(0, TL.head(ASK, 'Chào buổi sáng', USERNAME) + asst + promo + more),
  pick: () => main(0, TL.head(ASK, 'Chào buổi sáng', USERNAME) + asst + mine + `<div class="tl-pad"><article class="tl-trip pend"><span class="tl-ph" ${pic('danang')}><span class="tl-cap"><b>Đà Nẵng, Hội An</b>T7, 09/01/2027 đến T3, 12/01/2027</span></span><div class="tl-go"><p>${HAT}<span>AI đã đề xuất phương án cho chuyến này. Bạn xem rồi chọn một.</span></p><button type="button" class="btn primary">Chọn phương án</button></div></article></div>` + camp + more),
  making: () => main(0, TL.head(ASK, 'Chào buổi sáng', USERNAME) + asst + mine + `<div class="tl-pad"><button type="button" class="tl-trip pend"><span class="tl-ph" ${pic('danang')}><span class="tl-cap"><b>Đà Nẵng, Hội An</b>T7, 09/01/2027 đến T3, 12/01/2027</span></span><span class="cook">${mascot('think')}<span><b>AI đang xếp lịch</b>Bước 3 trên 4. Bạn cứ làm việc khác, lịch vẫn được tạo tiếp.</span><span class="steps" role="progressbar" aria-label="Tiến độ xếp lịch" aria-valuemin="0" aria-valuemax="4" aria-valuenow="3"><i></i><i></i><i class="now"></i><i></i></span></span></button></div>` + camp + more),
  going: open => main(0, TL.head(DAY, 'Chào buổi sáng', USERNAME) + asstPlan(PLAN.now, open) + mine + `<div class="tl-pad"><article class="tl-trip"><span class="tl-ph" ${pic('vungtau')}><em>Tiếp theo, 10:30</em></span>${spot('landscape', 'Tham quan, 10:30 đến 11:30', 'Tượng Chúa Kitô Vua')}<div class="tl-go flat"><p>${icon('car')}<span>9 phút, 2,1 km từ Hải đăng Vũng Tàu</span></p><p class="warn">${icon('warning', 'f')}<span>Chưa rõ giờ mở cửa, kiểm trước khi đi</span></p><div><button type="button" class="btn primary">Xem bản đồ</button><button type="button" class="btn tonal">Lịch hôm nay</button></div></div></article></div>` + more),
  done: () => main(0, TL.head(DAY, 'Chào buổi tối', USERNAME) + asstPlan(PLAN.next) + mine + `<div class="tl-pad"><article class="tl-trip"><span class="tl-ph" ${pic('vungtau')}><em>Ngày mai, 08:30</em></span>${spot('landscape', 'Điểm đầu tiên của ngày 3', 'Hòn Bà', 'Tham quan')}<div class="tl-go flat"><div><button type="button" class="btn primary">Xem lịch ngày mai</button></div></div></article></div>` + more, { at: '20:15' }),
  load: () => main(0, `${TL.bar()}<div class="tl-head"><p><span>Chào buổi sáng</span><span class="skel" style="width:88px;height:16px;margin-top:4px"></span></p><div class="skel" style="width:220px;height:30px;margin-top:8px"></div></div><div class="tl-pad" role="status" aria-label="Đang tải"><div class="skel" style="height:64px;border-radius:32px"></div><div class="skel" style="height:148px;border-radius:24px"></div></div><div class="tl-sec"><div class="skel" style="width:190px;height:20px"></div></div><div class="kinds">${'<span class="skel"></span>'.repeat(8)}</div><div class="tl-sec"><div class="skel" style="width:150px;height:20px"></div></div><div class="tl-rail">${'<div class="skel" style="width:220px;height:200px;border-radius:24px"></div>'.repeat(2)}</div>`)
};

/* SCR-APP-15. AI chỉ đọc lại điều người dùng nói: thẻ tóm tắt viền nét đứt, chưa bấm "Tạo lịch trình" thì chưa có chuyến nào.
 * Thiếu mục bắt buộc thì hỏi đúng mục đó; ngày chỉ chọn bằng lịch. Mỗi câu của AI có "..." để báo cáo */
const me = t => `<p class="msg me">${t}</p>`;
const ai = (t, { more = '', open = false } = {}) => `<div class="turn"><div class="msg ai"><div class="who"><span class="aimark">${HAT}Trợ lý AI</span><button type="button" class="iconbtn dot3" aria-label="Tuỳ chọn cho câu trả lời này" aria-expanded="${open}">${icon('more', 'b')}</button><div class="mmenu"><button type="button">${icon('copy')}Chép câu trả lời</button><button type="button">${icon('flag')}Báo cáo</button></div></div>${t}</div>${more}</div>`;
const composerBar = ({ text = '', busy = false } = {}) => `<div class="cbar"><div class="composer"><div class="fbox"><textarea rows="${text.length > 28 ? 2 : 1}" aria-label="Nhập tin nhắn" placeholder="Nhập tin nhắn">${text}</textarea></div>${busy ? '<button type="button" class="iconbtn halt" aria-label="Dừng trả lời"><i></i></button>' : `<button type="button" class="iconbtn ${text ? '' : 'idle'}" aria-label="Gửi" ${text ? '' : 'aria-disabled="true"'}>${icon('send', 'f')}</button>`}</div><p>AI có thể sai, bạn kiểm lại trước khi đi.</p></div>`;
const chat = (body, { kb = false, ...c } = {}) => `<div class="view ui page chat ${kb ? 'kb' : ''}"><span class="sys ink" aria-hidden="true">09:30<i></i></span><div class="appbar on"><button type="button" class="iconbtn" aria-label="Quay lại">${icon('back')}</button><div class="ttl"><b>Trợ lý AI</b></div><button type="button" class="btn text">Điền biểu mẫu</button></div><div class="scroll" role="log" aria-label="Cuộc trò chuyện">${body}</div>${composerBar(c)}${kb ? KEYS : ''}<span class="home dark" aria-hidden="true"></span></div>`;
const SAY = [['calendar', 'Đà Lạt 3 ngày, 2 người, 5 triệu'], ['restaurant', 'Ăn gì ở Hội An?'], ['beach', 'Đi biển với con nhỏ ở đâu?']];
const opening = `<div class="hello">${mascot('hi')}<h3 class="t-display">Bạn muốn đi đâu?</h3><p>Kể chuyến đi để AI lên lịch, hoặc hỏi về một địa điểm.</p></div><div class="tries">${SAY.map(([i, t]) => `<button type="button"><i>${icon(i, 'd', 'duo')}</i><span>${t}</span></button>`).join('')}</div>`;
const brief = `<div class="brief">${[['pin', 'Nơi đến', 'Đà Lạt'], ['calendar', 'Ngày', `T6, 25/12/2026 ${nb('đến CN, 27/12/2026')}`], ['group', 'Số người', '2 người'], ['wallet', 'Ngân sách cả chuyến', '5.000.000 đ']].map(([i, l, v]) => `<button type="button" aria-label="Sửa ${l}: ${v.replace(/&nbsp;/g, ' ')}">${icon(i, 'd', 'duo')}<span>${l}<b>${v}</b></span>${icon('edit')}</button>`).join('')}<button type="button" class="btn primary block">Tạo lịch trình</button></div>`;
const FOOD = [['Cao lầu', 'Sợi mì dày, thịt xá xíu, rau sống'], ['Cơm gà', 'Gà xé, rau răm, cơm nấu nước luộc gà'], ['Bánh mì', 'Ăn nhanh, hợp buổi sáng']];
const food = open => chat(me('Ăn gì ở Hội An?') + ai(`<p>Ba món nên thử ở Hội An:</p><ul class="foods">${FOOD.map(([n, d]) => `<li><b>${n}</b>${d}</li>`).join('')}</ul>`, { open, more: '<div class="chips"><button type="button" class="chip">Lên lịch đi Hội An</button><button type="button" class="chip">Quán nào gần phố cổ?</button></div>' }));
const ASKED = me(SAY[0][1]);
const CHAT = [
  ['', chat(opening)],
  ['Đang gõ', chat(opening, { kb: true, text: 'Hội An 4 ngày, thích chụp ảnh' })],
  ['AI đang trả lời', chat(ASKED + `<div class="msg ai wait" role="status"><span class="aimark">${HAT}Đang trả lời</span><span class="dot-wave" aria-hidden="true"><i></i><i></i><i></i></span></div>`, { busy: true })],
  ['AI hỏi mục còn thiếu', chat(ASKED + ai('<p>Đà Lạt 3 ngày, 2 người, 5 triệu. Bạn đi từ ngày nào?</p>', { more: `<button type="button" class="btn secondary pickday">${icon('calendar')}Chọn ngày</button>` }))],
  ['Đủ thông tin, chờ tạo', chat(ASKED + me('Đi T6, 25/12/2026') + ai('<p>Mình hiểu chuyến đi như sau. Chạm vào dòng cần sửa.</p>', { more: brief }))],
  ['Hỏi địa điểm', food()],
  null,
  ['Mở tuỳ chọn câu trả lời', food(true)]
];

/* SCR-APP-52: cẩm nang từng điểm đến, có bản đồ. Tên, sở thích, giờ, giá, thời lượng và số nơi lấy từ bộ dữ liệu địa điểm của backend, đứng ở T7 lúc 09:30.
 * Thiếu mục nào thì bỏ mục đó, không ghi số 0. Địa điểm không có ảnh.
 * Mỗi nơi: loại (a tham quan, d ăn uống, l nơi ở) · tên · icon · nhóm · giờ · giá (0 là miễn phí, thiếu là chưa biết) · số phút ghé · ngày đã có trong chuyến */
const SEE = {
  vungtau: ['Vũng Tàu', [['a', 'Hồ Mây Park', 'fun', 'Vui chơi', '+đến 22:00', 500000, 180], ['a', 'Bãi Dứa', 'beach', 'Biển', '', 0, 45], ['a', 'Hải đăng Vũng Tàu', 'culture', 'Văn hoá, lịch sử', '+đến 22:00', 0, 60, 1], ['d', 'Ông Già Cali - Hủ Tiếu Mực', 'restaurant', 'Ăn uống', '+đến 21:00'], ['a', 'Tượng Chúa Kitô Vua', 'culture', 'Văn hoá, lịch sử', '+đến 11:30', 0, 105, 2], ['a', 'Niết Bàn Tịnh Xá', 'culture', 'Văn hoá, lịch sử', '+đến 17:30', 0, 60], ['a', 'Công viên Bãi Trước', 'nature', 'Thiên nhiên', '', 0, 90, 2], ['a', 'Mũi Nghinh Phong', 'nature', 'Thiên nhiên', '', 0, 60, 1], ['a', 'Bạch Dinh', 'landscape', 'Tham quan', '+đến 17:00', 30000, 75, 1], ['a', 'Bãi tắm Thủy Tiên', 'landscape', 'Tham quan', ''], ['d', 'Emily’s Kitchen', 'restaurant', 'Ăn uống', '+đến 22:00'], ['l', 'Pullman Vung Tau', 'hotel', 'Nơi ở', '']], [43, 38, 6, 16, 27, 8]],
  hanoi: ['Hà Nội', [['a', 'Chùa Trấn Quốc', 'culture', 'Văn hoá, lịch sử', '', 0, 45], ['a', 'Hoàng thành Thăng Long', 'culture', 'Văn hoá, lịch sử', '', 70000, 150], ['a', 'Cầu Thê Húc', 'landscape', 'Tham quan', '', null, 30], ['d', 'Skyline Coffee', 'restaurant', 'Ăn uống', '+đến 23:00']], [20, 12, 3, 3, 14, 0]],
  danang: ['Đà Nẵng', [['a', 'Cầu Rồng', 'landscape', 'Tham quan', '', 0, 30], ['a', 'Chùa Linh Ứng Sơn Trà', 'culture', 'Văn hoá, lịch sử', '', 0, 60], ['a', 'Bảo tàng Đà Nẵng', 'culture', 'Văn hoá, lịch sử', '+đến 17:00', 50000, 90], ['d', 'Luk Lak', 'restaurant', 'Ăn uống', '+đến 22:30']], [30, 20, 5, 20, 13, 2]],
  hoian: ['Hội An', [['a', 'Chùa Cầu', 'landscape', 'Tham quan', '', null, 30], ['a', 'Làng mộc Kim Bồng', 'culture', 'Văn hoá, lịch sử', '', 35000, 120], ['a', 'Bảo tàng Hội An', 'culture', 'Văn hoá, lịch sử', '+đến 11:30', null, 60], ['d', 'Hoa Hiên', 'restaurant', 'Ăn uống', '+đến 21:30']], [27, 20, 0, 17, 16, 2]],
  dalat: ['Đà Lạt', [['a', 'Thác Datanla', 'landscape', 'Tham quan', '', null, 60], ['a', 'Dinh III Bảo Đại', 'culture', 'Văn hoá, lịch sử', '+đến 11:00', 60000, 60], ['a', 'Thiền viện Trúc Lâm Đà Lạt', 'landscape', 'Tham quan', '', 0, 90], ['d', 'Moto Laurie', 'restaurant', 'Ăn uống', '+đến 21:00']], [31, 20, 2, 20, 15, 6]],
  hcm: ['TP.HCM', [['a', 'Dinh Độc Lập', 'culture', 'Văn hoá, lịch sử', '+đến 18:00', 80000, 75], ['a', 'Chợ Bến Thành', 'culture', 'Văn hoá, lịch sử', '+đến 18:00', null, 60], ['a', 'Bảo tàng Chứng tích Chiến tranh', 'culture', 'Văn hoá, lịch sử', '+đến 17:30', 60000, 90], ['d', 'O Plant Based', 'restaurant', 'Ăn uống', '+đến 22:00']], [30, 20, 4, 24, 21, 3]],
  hue: ['Huế', [['a', 'Đại Nội Huế', 'culture', 'Văn hoá, lịch sử', ''], ['a', 'Chùa Thiên Mụ', 'culture', 'Văn hoá, lịch sử', ''], ['a', 'Lăng Khải Định', 'culture', 'Văn hoá, lịch sử', ''], ['a', 'Chợ Đông Ba', 'shopping', 'Mua sắm', '']]],
  nhatrang: ['Nha Trang', [['a', 'Tháp Bà Ponagar', 'culture', 'Văn hoá, lịch sử', ''], ['a', 'Hòn Chồng', 'nature', 'Thiên nhiên', ''], ['a', 'Viện Hải dương học', 'culture', 'Tham quan', ''], ['a', 'Chợ Đầm', 'shopping', 'Mua sắm', '']]],
  phuquoc: ['Phú Quốc', [['a', 'Bãi Sao', 'beach', 'Biển', ''], ['a', 'Dinh Cậu', 'culture', 'Văn hoá, lịch sử', ''], ['a', 'Nhà tù Phú Quốc', 'culture', 'Văn hoá, lịch sử', ''], ['a', 'Suối Tranh', 'nature', 'Thiên nhiên', '']]],
  sapa: ['Sa Pa', [['a', 'Fansipan', 'nature', 'Thiên nhiên', ''], ['a', 'Bản Cát Cát', 'culture', 'Văn hoá, lịch sử', ''], ['a', 'Thác Bạc', 'nature', 'Thiên nhiên', ''], ['a', 'Nhà thờ đá Sa Pa', 'culture', 'Văn hoá, lịch sử', '']]]
};
/* Nơi ngoài danh sách mẫu ở trên vẫn mở được, chỉ chưa có địa điểm minh hoạ */
const seeOf = d => SEE[d] || (SEE[d] = [Places.NAME[d], []]);
/* Nhóm gợi ý: app tự nhóm từ danh sách địa điểm; nhóm không có nơi nào thì không hiện */
const SETS = [['ticket', 'Vào cửa miễn phí', 2], ['schedule', 'Mở tới tối', 3], ['culture', 'Di tích, bảo tàng', 4], ['restaurant', 'Ăn uống', 1], ['nature', 'Biển, thiên nhiên', 5]];
const KIND = [['', 'explore', 'Tất cả'], ['a', 'landscape', 'Tham quan'], ['d', 'restaurant', 'Ăn uống'], ['l', 'hotel', 'Nơi ở']];
const span = m => `${m >= 60 ? `${Math.floor(m / 60)} giờ ` : ''}${m % 60 ? `${m % 60} phút` : ''}`.trim();
const cost = p => p === 0 ? 'Miễn phí' : p ? `${p.toLocaleString('vi-VN')} đ` : '';
const line = (h, p) => [h[0] === '+' ? `<em>Đang mở</em> ${h.slice(1)}` : h, cost(p)].filter(Boolean).map(x => `<span>${x}</span>`).join('');
const seeRow = ([, n, i, g, h, p, , day]) => `<li><button type="button" class="it"><i>${icon(i, 'd', 'duo')}</i><span><b>${n}</b>${g}${line(h, p) ? `<small>${line(h, p)}</small>` : ''}${day ? `<small class="had">Đã có ở ngày ${day}</small>` : ''}</span></button><button type="button" class="plus ${day ? 'had' : ''}" data-n="${n}" aria-label="${day ? `${n} đã có ở ngày ${day}, thêm lần nữa` : `Thêm ${n} vào chuyến`}">${icon(day ? 'check' : 'add', 'b')}</button></li>`;
const seeRows = l => `<ul class="see">${l.map(seeRow).join('')}</ul>`;
const seeList = (d, f = '', q = '') => {
  const l = SEE[d][1].filter(x => (!f || x[0] === f) && plain(x[1]).includes(plain(q.trim())));
  return l.length ? seeRows(l) : `<div class="none" role="status">${mascot('oops')}<p>Chưa có địa điểm nào khớp với “${q.trim().replace(/[<&]/g, '')}” ở ${nb(SEE[d][0])}.</p><button type="button" class="btn secondary wipe">Xoá từ khoá</button></div>`;
};
const ftop = (d, q, on) => `<div class="ftop"><button type="button" class="iconbtn" aria-label="Quay lại Khám phá">${icon('back')}</button><div class="fsearch ${on ? 'on' : ''}">${icon('search', 'r')}<input type="search" aria-label="Tìm địa điểm" placeholder="Tìm ở ${SEE[d][0]}" value="${q}"><button type="button" class="iconbtn wipe" aria-label="Xoá từ khoá" ${q ? '' : 'hidden'}>${icon('close', 'b')}</button></div></div>`;
const fcats = (on = '') => `<div class="tl-rail fcats" role="group" aria-label="Loại địa điểm">${KIND.map(([f, i, t]) => `<button type="button" class="chip" data-f="${f}" aria-pressed="${f === on}">${icon(i, 'd', 'duo')}${t}</button>`).join('')}</div>`;
const sysbar = `<span class="sys ink" aria-hidden="true">09:30<i></i></span>`, homebar = `<span class="home dark" aria-hidden="true"></span>`;
const finder = (q, kb) => `<div class="view ui main find sub" data-d="vungtau">${sysbar}${ftop('vungtau', q, kb)}<div class="roll">${fcats()}<div class="tl-pad flist">${seeList('vungtau', '', q)}</div></div>${kb ? KEYS : ''}${homebar}</div>`;
/* Bảng thêm vào chuyến. Chưa có lịch trình tới điểm đến này thì dẫn sang biểu mẫu. Giờ đến là khoảng trống đầu tiên đủ dài trong ngày, người dùng đổi được */
const FREE = { 1: ['12:00', 'Ngày 1 trống từ 11:45 đến 15:30'], 2: ['12:00', 'Ngày 2 trống từ 11:30 đến 15:30'], 3: ['13:00', 'Ngày 3 trống từ 12:30'] };
const addSheet = (d, n, day = 2) => {
  const [, , , , h, p, m] = SEE[d][1].find(x => x[1] === n), dn = SEE[d][0], has = d === 'vungtau';
  const facts = [m && `ghé khoảng ${span(m)}`, h[0] === '+' ? `mở ${h.slice(1)}` : '', p ? `${cost(p)} mỗi người` : cost(p).toLowerCase()].filter(Boolean).join(', ');
  return `<div class="dim"></div><div class="sheet low" role="dialog" aria-modal="true" aria-label="Thêm ${n} vào chuyến" data-n="${n}"><h3>${has ? 'Thêm ' : ''}${n}</h3>${facts ? `<p>${facts[0].toUpperCase() + facts.slice(1)}</p>` : ''}${has ? `${TL.row('vungtau', 'Chuyến Vũng Tàu', `T6, 18/12/2026 ${nb('đến CN, 20/12/2026')}`)}<div class="chips" role="group" aria-label="Ngày">${[1, 2, 3].map(x => `<button type="button" class="chip" data-day="${x}" aria-pressed="${x === day}">Ngày ${x}</button>`).join('')}</div><button type="button" class="when" aria-label="Đổi giờ đến, đang là ${FREE[day][0]}">${icon('schedule', 'd', 'duo')}<span>Giờ đến<small>${FREE[day][1]}</small></span><b>${FREE[day][0]}</b>${icon('edit')}</button><button type="button" class="btn primary block add">Thêm vào ngày ${day}</button>` : `<div class="nogo">${mascot('think')}<p>Bạn chưa có lịch trình đi ${nb(dn)}. Tạo chuyến trước, rồi thêm nơi này vào lịch.</p></div><button type="button" class="btn primary block">Lên lịch đi ${dn}</button>`}<button type="button" class="btn text block shut">Để sau</button></div>`;
};
const added = day => `<div class="snackbar fsnack" role="status"><span>Đã thêm vào ngày ${day}.</span><button type="button">Xem lịch</button></div>`;
const guide = (d, later) => {
  const [n, l, c] = seeOf(d), has = Places.PIC[d];
  return `<div class="cover ${has ? '' : 'bare'}" ${has ? pic(d) : ''}>${has ? '' : mascot('hi')}<h3>${n}</h3>${c ? `<p>${c[0]} nơi tham quan, ${c[1]} chỗ ăn uống</p>` : ''}<button type="button" class="btn primary">Lên lịch đi ${n}</button></div><div class="tl-rail other" role="group" aria-label="Điểm đến khác"><button type="button" class="any" aria-haspopup="dialog">${icon('search', 'b')}Nơi khác</button>${Places.PL.filter(([k, , , , , p]) => p && k !== d).map(([k, t]) => `<button type="button" data-d="${k}"><i ${pic(k)}></i>${t}</button>`).join('')}</div>${later ? `<div class="doors"><button type="button"><i>${icon('bookmark', 'd', 'duo')}</i>Đã lưu</button><button type="button"><i>${icon('group', 'd', 'duo')}</i>Cộng đồng</button></div>` : ''}${c ? `<div class="tl-sec"><h4>Chọn theo ý bạn</h4></div><div class="tl-rail sets">${SETS.filter(x => c[x[2]]).map(([i, t, k]) => `<button type="button">${icon(i, 'd', 'duo')}<span><b>${t}</b>${c[k]} nơi</span></button>`).join('')}</div>` : ''}${l.length ? `<div class="tl-sec"><h4>Nên ghé ở ${nb(n)}</h4><button type="button">Xem tất cả</button></div><div class="tl-pad">${seeRows(l.slice(0, 5))}</div>` : `<div class="none">${mascot('think')}<p>Địa điểm ở ${nb(n)} sẽ hiện ở đây.</p></div>`}`;
};
const bone = (w, h, r = 8) => `<span class="skel" style="width:${w};height:${h}px;border-radius:${r}px"></span>`;
const bones = `<div role="status" aria-label="Đang tải"><div class="cover wait">${bone('190px', 38)}${bone('230px', 18)}${bone('100%', 48, 16)}</div><div class="tl-rail other">${bone('112px', 48, 24).repeat(3)}</div><div class="tl-sec">${bone('160px', 20)}</div><div class="tl-rail sets">${bone('140px', 132, 24).repeat(3)}</div><div class="tl-sec">${bone('190px', 20)}</div><div class="tl-pad">${bone('100%', 200, 24)}</div></div>`;
const explore = ({ d = 'vungtau', load = false, later = false, sheet = '', snack = '' } = {}) => `<div class="view ui main find guide ${load ? 'plainbar' : ''}" data-d="${d}">${sysbar}<div class="topbar"><button type="button" class="q">${icon('search')}Tìm địa điểm</button><button type="button" class="r" aria-label="Xem bản đồ">${icon('map', 'd', 'duo')}</button></div><div class="roll">${load ? bones : guide(d, later)}</div>${navbar(1)}${homebar}${snack}${sheet}</div>`;
/* Vừa thêm xong thì dòng đó đổi thành đã có */
const asHad = (html, d, n, day) => { const x = SEE[d][1].find(y => y[1] === n); return html.replace(seeRow(x), seeRow([...Array.from({ length: 7 }, (_, k) => x[k]), day])); };
const FREELIST = SEE.vungtau[1].filter(x => x[5] === 0);
const setPage = `<div class="view ui page find sub" data-d="vungtau">${sysbar}<div class="appbar on"><button type="button" class="iconbtn" aria-label="Quay lại Khám phá">${icon('back')}</button><div class="ttl"><b>Vào cửa miễn phí</b><small>${FREELIST.length} nơi ở Vũng Tàu</small></div><button type="button" class="iconbtn" aria-label="Xem bản đồ">${icon('map', 'd', 'duo')}</button></div><div class="roll"><div class="tl-pad">${seeRows(FREELIST)}</div></div>${homebar}</div>`;
/* Bản đồ minh hoạ: ghim đặt theo toạ độ thật, đường bờ biển vẽ tay. Bản thật dùng Mapbox nên phải giữ dòng ghi nguồn */
const PINS = [['Hồ Mây Park', 10.3594711, 107.0676503], ['Bạch Dinh', 10.3508692, 107.0685578], ['Công viên Bãi Trước', 10.3416835, 107.0740903], ['Hải đăng Vũng Tàu', 10.3341108, 107.0776913], ['Niết Bàn Tịnh Xá', 10.3306953, 107.0770547], ['Bãi Dứa', 10.3269594, 107.0806191], ['Tượng Chúa Kitô Vua', 10.3265347, 107.0845192], ['Mũi Nghinh Phong', 10.3204661, 107.083721]];
const sea = `<svg class="sea" viewBox="0 0 360 560" aria-hidden="true"><path fill="#BFDDF8" d="M0-160h360v960H0z"/><path fill="#F3F6EF" stroke="#fff" stroke-width="3" d="M60-160C48 20 30 96 44 140C54 178 72 206 92 226C108 240 124 262 134 290C138 312 146 336 152 366C160 396 180 412 192 426C200 448 208 474 218 490C230 492 240 478 244 462C252 430 268 404 292 372C316 340 340 312 362 290V-160Z"/><path fill="#CFE6CF" d="M70 92C92 84 108 108 104 146C102 180 92 204 76 178C62 152 56 112 70 92ZM164 330C188 328 214 384 222 424C214 446 196 428 182 404C168 382 158 350 164 330Z"/><g fill="none" stroke="#fff" stroke-linecap="round"><path stroke-width="8" d="M136 270C170 262 250 250 360 190M128-160C124 80 134 190 142 276"/><path stroke-width="5" d="M142 276C150 330 170 400 214 470M214 470C236 420 290 350 360 270M200-160L214 258M280-160L292 226M130 110L360 84M134 190L360 140"/></g></svg>`;
const mapPage = (on = 0) => {
  const at = PINS.map(p => SEE.vungtau[1].find(x => x[1] === p[0]));
  return `<div class="view ui main find mapv" data-d="vungtau">${sea}${PINS.map(([n, a, o], k) => `<button type="button" class="pinx ${k === on ? 'on' : ''}" style="left:${Math.round((o - 107.0585) * 9000)}px;top:${Math.round((10.3625 - a) * 9146) + 165}px" aria-label="${n}"><i>${icon(at[k][2], 'd', 'duo')}</i></button>`).join('')}${sysbar}${ftop('vungtau', '', false)}${fcats('a')}<div class="low-map"><p class="credit">© Mapbox © OpenStreetMap</p><div class="tl-rail peek">${at.map(([, n, i, g, h, p, , day]) => `<article class="card"><i>${icon(i, 'd', 'duo')}</i><span><b>${n}</b>${g}${line(h, p) ? `<small>${line(h, p)}</small>` : ''}</span><button type="button" class="btn ${day ? 'tonal' : 'primary'} plus-in" data-n="${n}">${day ? `Đã có ở ngày ${day}` : 'Thêm vào chuyến'}</button></article>`).join('')}</div></div>${homebar}</div>`;
};

/* SCR-APP-11. Chỉ dùng những gì danh sách chuyến (`TripSummary`) trả về: điểm đến, ngày, số ngày, ngân sách, đã có lịch chưa, lịch có lệch không, AI đang làm tới đâu.
 * Chuyến đang đi hoặc sắp đi gần nhất là tấm vé; nhân vật đứng trên tuyến theo số ngày đã đi. Chuyến còn lại là dòng nhỏ.
 * Mỗi chuyến: mã · ảnh · tên · nhóm · ngày đi · ngày về · số ngày · ngân sách · nhãn · việc cần làm */
const TRIPS = {
  vt: [['vungtau'], 'Vũng Tàu', 'soon', 'T6, 18/12/2026', 'CN, 20/12/2026', 3, '5.000.000 đ', 'Còn 6 ngày'],
  dl: [['dalat'], 'Đà Lạt', 'soon', 'T6, 25/12/2026', 'CN, 27/12/2026', 3, '', 'Còn 13 ngày'],
  dn: [['danang', 'hoian'], 'Đà Nẵng, Hội An', 'draft', 'T7, 09/01/2027', 'T3, 12/01/2027', 4, '', '', 'Chọn phương án'],
  hn: [['hanoi'], 'Hà Nội', 'draft', 'T6, 26/02/2027', 'CN, 28/02/2027', 3, '', '', 'Tạo lịch trình'],
  old: [['hanoi'], 'Hà Nội', 'draft', 'T7, 28/11/2026', 'CN, 29/11/2026', 2, '', '', 'Chọn lại ngày'],
  hcm: [['hcm'], 'TP.HCM', 'past', 'T7, 10/10/2026', 'CN, 11/10/2026', 2],
  ha: [['hoian'], 'Hội An', 'past', 'T7, 12/09/2026', 'CN, 13/09/2026', 2]
};
/* Nút gạt ba trạng thái. Chuyến đang đi nằm ở Sắp tới. Số trên Nháp để người dùng không quên chuyến còn dở */
const TABS = [['draft', 'Nháp'], ['soon', 'Sắp tới'], ['past', 'Đã qua']];
const ddmm = (a, b) => `${a.slice(4, 9)} đến ${b.slice(4)}`;
const jdots = (id, n) => `<button type="button" class="jdots" data-id="${id}" aria-label="Tuỳ chọn cho chuyến ${n}">${icon('more', 'b')}</button>`;
/* at: vị trí nhân vật trên tuyến, từ 0 tới 1 */
const tix = (id, { at = 0, badge = '', warn = false } = {}) => {
  const [p, n, , a, b, d, m, t] = TRIPS[id];
  return `<article class="tix"><button type="button" class="open"><span class="tl-ph" ${pic(p[0])}><em>${badge || t}</em><span class="tl-cap"><b>${n}</b></span></span><span class="stub"><span class="way" style="--at:${at}" aria-hidden="true"><i></i>${mascot(at ? 'happy' : 'hi', 'still')}</span><span class="ends"><span><small>Ngày đi</small><b>${a}</b></span><span><small>Ngày về</small><b>${b}</b></span></span><span class="sum"><span>${d} ngày</span><span>Ngân sách ${nb(m)}</span></span>${warn ? `<span class="warn">${icon('warning', 'f')}<span>Lịch chưa khớp với thông tin chuyến</span></span>` : ''}</span></button>${jdots(id, n)}</article>`;
};
const jrow = (id, { ai, who, owner, note, left } = {}) => {
  const [p, n, g, a, b, , , t, todo] = TRIPS[id], hat = ai || todo === 'Chọn phương án';
  return `<article class="jrow ${hat ? 'pend' : ''} ${g}"><button type="button" class="open"><span class="jp">${p.map(x => `<i ${pic(x)}></i>`).join('')}</span><span class="jt"><b>${n}</b>${ddmm(a, b)}${owner ? `<small>${owner}</small>` : ''}${who || ''}${ai ? `<small class="ai">${HAT}AI đang xếp lịch<span class="dot-wave" aria-hidden="true"><i></i><i></i><i></i></span></small>` : todo ? `${note ? `<small class="late">${note}</small>` : ''}<small class="do">${hat ? HAT : ''}${todo}</small>` : t ? `<small class="left">${left || t}</small>` : ''}</span></button>${jdots(id, n)}</article>`;
};
/* Mỗi dạng: chuyến nào thuộc nhóm nào và chuyến nào là tấm vé */
const faces = k => `<span class="faces" role="img" aria-label="${k} người cùng đi">${'<i></i>'.repeat(Math.min(k, 3)).replace(/<i>/g, () => `<i>${AVATAR}`)}<span>${k} người</span></span>`;
const MODES = {
  soon: { soon: ['vt', 'dl'], draft: ['dn', 'hn'], past: ['hcm', 'ha'] },
  go: { tix: { at: .5, badge: 'Ngày 2 trên 3' }, soon: ['vt', 'dl'], draft: ['dn', 'hn'], past: ['hcm', 'ha'], row: { dl: { left: 'Còn 6 ngày' } } },
  making: { soon: ['vt'], draft: ['dn', 'hn'], past: ['hcm', 'ha'], row: { dn: { ai: true } } },
  warn: { tix: { warn: true }, soon: ['vt', 'dl'], draft: ['hn'], past: ['hcm', 'ha'] },
  late: { soon: ['vt'], draft: ['old'], past: ['hcm', 'ha'], row: { old: { note: 'Đã quá ngày đi' } } },
  none: { soon: [], draft: ['dn', 'hn'], past: ['hcm', 'ha'] },
  team: { soon: ['vt', 'dl'], draft: ['hn'], past: ['hcm'], saved: true, row: { dl: { owner: 'Chuyến của Thu Hà', who: faces(3) } } }
};
const jhead = (on, M, out) => `<header class="jhead"><h3>Hành trình</h3>${on ? `<div class="jseg" role="tablist" aria-label="Trạng thái chuyến" style="--k:${TABS.findIndex(t => t[0] === on)}"><i aria-hidden="true"></i>${TABS.map(([g, t]) => { const c = g === 'draft' && (M[g] || []).filter(x => !out.includes(x)).length; return `<button type="button" role="tab" data-g="${g}" aria-selected="${g === on}" ${c ? `aria-label="${t}, ${c} chuyến"` : ''}>${t}${c ? `<b aria-hidden="true">${c}</b>` : ''}</button>`; }).join('')}</div>` : ''}</header>`;
const jnone = `<div class="none jnone">${mascot('hi')}<div><h4>Chưa có chuyến nào</h4><p>Chọn nơi đến, ngày đi và ngân sách. AI đề xuất tối đa ba phương án.</p></div><button type="button" class="btn primary">Tạo chuyến</button></div>`;
/* Một trạng thái không có chuyến nào nhưng trạng thái khác thì có */
const jempty = (on, drafts) => `<div class="none jnone">${mascot('hi')}<div><h4>${{ draft: 'Không có bản nháp', soon: 'Chưa có chuyến sắp tới', past: 'Chưa có chuyến đã qua' }[on]}</h4>${on === 'soon' && drafts ? `<p>Bạn còn ${drafts} bản nháp làm dở.</p></div><button type="button" class="btn tonal jgo" data-g="draft">Xem bản nháp</button>` : '</div>'}</div>`;
const jbody = (m, out = [], on = 'soon') => {
  const M = MODES[m], of = g => (M[g] || []).filter(x => !out.includes(x)), ids = of(on);
  if (!TABS.some(([g]) => of(g).length)) return jhead() + jnone;
  return jhead(on, M, out) + (ids.length || (M.saved && on === 'soon') ? `<div class="jlist" role="tabpanel">${M.saved && on === 'soon' ? `<button type="button" class="tl-row jsaved"><i>${icon('bookmark', 'd', 'duo')}</i><span><b>Địa điểm đã lưu</b></span>${icon('arrowRight', 'r')}</button>` : ''}${ids.map((id, k) => on === 'soon' && !k ? tix(id, M.tix) : jrow(id, (M.row || {})[id])).join('')}</div>` : jempty(on, of('draft').length));
};
const jwrap = (body, { m = 'soon', on = 'soon', over = '' } = {}) => `<div class="view ui main trips" data-m="${m}" data-on="${on}" data-out="">${sysbar}<div class="roll">${body}</div>${navbar(3)}${homebar}${over}</div>`;
/* Chuyến đã qua không sửa được ngày nên chỉ còn Xoá. Chuyến của người khác (M3) thì chỉ còn Rời chuyến */
const jsheet = (id, leave) => {
  const [p, n, g, a, b] = TRIPS[id], it = (i, t, s, c) => `<button type="button" class="jact ${c}" data-id="${id}">${icon(i)}<span><b>${t}</b>${s}</span></button>`;
  return `<div class="dim"></div><div class="sheet low jmenu" role="dialog" aria-label="Tuỳ chọn cho chuyến ${n}"><h3>${n}</h3><p>${ddmm(a, b)}</p>${leave ? it('back', 'Rời chuyến', '', 'bad') : (g === 'past' ? '' : it('edit', 'Sửa thông tin', 'Nơi đến, ngày, số người, ngân sách', '')) + it('delete', 'Xoá chuyến', '', 'bad ask')}</div>`;
};
const jask = id => { const [, n, g] = TRIPS[id]; return `<div class="dim"></div><div class="dialog jdlg" role="alertdialog" aria-labelledby="jq-${id}"><h3 id="jq-${id}">Xoá chuyến ${nb(n)}?</h3><p>${g === 'draft' ? 'Thông tin bạn đã nhập' : 'Lịch trình của chuyến'} sẽ mất. Không lấy lại được.</p><div class="acts"><button type="button" class="btn text keep">Giữ lại</button><button type="button" class="btn destructive kill" data-id="${id}">Xoá chuyến</button></div></div>`; };
const jgone = id => `<div class="snackbar fsnack" role="status"><span>Đã xoá chuyến ${TRIPS[id][1]}.</span></div>`;
const jwait = `${jhead('soon', {}, [])}<div class="jlist" role="status" aria-label="Đang tải">${bone('100%', 284, 24)}${bone('100%', 92, 20)}</div>`;
const JOURNEY = [
  ['', jwrap(jbody('soon'))],
  ['Chưa có chuyến nào', jwrap(jhead() + jnone)],
  ['Đang đi', jwrap(jbody('go'), { m: 'go' })],
  ['Nháp, AI đang xếp lịch', jwrap(jbody('making', [], 'draft'), { m: 'making', on: 'draft' })],
  ['Lịch chưa khớp', jwrap(jbody('warn'), { m: 'warn' })],
  ['Nháp đã quá ngày đi', jwrap(jbody('late', [], 'draft'), { m: 'late', on: 'draft' })],
  ['Mở tuỳ chọn', jwrap(jbody('soon'), { over: jsheet('vt') })],
  ['Hỏi lại trước khi xoá', jwrap(jbody('soon'), { over: jask('vt') })],
  ['Đã xoá', jwrap(jbody('soon', ['hn'], 'draft'), { on: 'draft', over: jgone('hn') }).replace('data-out=""', 'data-out="hn"')],
  ['Đang tải', jwrap(jwait)],
  ['Khi có Đã lưu, chuyến nhóm', jwrap(jbody('team'), { m: 'team' })],
  ['Nháp', jwrap(jbody('soon', [], 'draft'), { on: 'draft' })],
  ['Đã qua', jwrap(jbody('soon', [], 'past'), { on: 'past' })],
  ['Chưa có chuyến sắp tới', jwrap(jbody('none'), { m: 'none' })]
];
/* SCR-APP-12. Biểu mẫu chuyến đi bốn bước: khung trống ở đây, nội dung và xử lý ở bieu-mau.js, danh sách nơi đến ở noi-den.js */
const T12 = {
  like: [['restaurant', 'Ẩm thực'], ['nature', 'Thiên nhiên'], ['beach', 'Biển'], ['culture', 'Văn hoá, lịch sử'], ['shopping', 'Mua sắm'], ['fun', 'Vui chơi'], ['camera', 'Chụp ảnh'], ['relax', 'Nghỉ dưỡng']],
  local: ['Đi bộ', 'Xe máy', 'Taxi, xe công nghệ', 'Ô tô cá nhân'], inter: ['Máy bay', 'Tàu hoả', 'Xe khách', 'Ô tô cá nhân']
};
const TRIP = ['', 'Bước 4, đã điền đủ', 'Bước 2, chọn ngày', 'Đi nhiều nơi', 'Giờ giấc và đi lại', 'Bấm tiếp khi chưa chọn nơi', 'Nhiều nơi hơn số ngày', null, 'Tìm nơi đến', 'Đang gõ tìm', 'Không tìm thấy', 'Nơi chưa có ảnh', 'Bước 3, số người và ngân sách', 'Đông hơn bốn người', 'Đã chọn ngày', 'Đã chọn một nơi'].map((n, i) => n === null ? null : [n, `<div class="view ui page v12" data-i="${i ? String.fromCharCode(97 + i) : '_'}"></div>`]);
/* SCR-APP-13. Thứ tự điểm đến: tấm trượt trên bước 1 của SCR-APP-12, nội dung và xử lý cũng ở bieu-mau.js */
const ROUND = ['', 'Có thứ tự nhanh hơn', 'Đã đổi sang thứ tự nhanh hơn', 'Chưa có thời gian đi lại', 'Đang kéo đổi chỗ', 'Đi năm nơi', 'Đang tính'].map((n, i) => [n, `<div class="view ui page v12" data-i="13${i ? String.fromCharCode(97 + i) : ''}"></div>`]);
/* SCR-APP-14. Nơi ở đã đặt: mở từ bước 4 của SCR-APP-12, nội dung và xử lý cũng ở bieu-mau.js */
const STAY = ['', 'Đang gõ tìm', 'Nhập giá', 'Đã nhập giá', 'Bấm lưu khi chưa nhập giá', 'Nhập địa chỉ', 'Đã thấy vị trí', 'Chưa tìm được vị trí', 'Đi nhiều nơi', 'Đã lưu nơi ở', 'Giá cao hơn ngân sách', 'Không có tên đang tìm'].map((n, i) => [n, `<div class="view ui page v12" data-i="14${i ? String.fromCharCode(97 + i) : ''}"></div>`]);
/* Hết SCR-APP-12, 13, 14 */
/* SCR-APP-42. Email, cách đăng nhập, trạng thái xác minh lấy từ `GET /account/me`. Vẽ lại theo trang cá nhân của OnDetour, Sang chốt 13/12: ba ô số, bản đồ nơi đã đi, bài check-in; cài đặt nằm sau nút bánh răng. Nơi đã đi tính từ các chuyến đã qua có lịch trình. Số người theo dõi và check-in backend chưa có. Tên người dùng chờ DQ-30 */
/* Bản đồ Việt Nam vẽ tay từ toạ độ, có Hoàng Sa, Trường Sa, Phú Quốc, Côn Đảo. Chỉ để nhìn tổng quan, không dùng dẫn đường. Hai ô màu là quanh nơi đã đi */
const LAND42 = 'M123.1 44.5Q126.0 45.3 123.7 47.2L115.5 53.7Q113.2 55.6 110.7 57.3L103.9 61.6Q101.4 63.3 100.3 66.0L98.6 70.4Q97.4 73.1 94.8 74.5L88.3 77.9Q85.6 79.3 84.8 82.2L82.5 90.9Q81.7 93.7 81.3 96.7L80.8 100.1Q80.3 103.0 81.9 105.5L84.0 108.7Q85.6 111.3 88.1 113.0L93.1 116.7Q95.5 118.5 96.3 121.4L97.6 125.9Q98.4 128.8 100.4 131.0L107.3 138.9Q109.3 141.1 111.5 143.1L117.8 148.5Q120.1 150.4 122.6 152.1L127.5 155.5Q129.9 157.2 131.1 158.6L131.7 159.3Q132.9 160.7 134.8 163.0L140.8 169.8Q142.7 172.0 143.6 174.9L146.4 183.6Q147.3 186.5 147.8 189.4L150.0 201.0Q150.6 204.0 150.8 207.0L151.4 214.4Q151.6 217.4 152.3 220.3L153.4 224.8Q154.1 227.7 153.1 230.5L150.6 237.2Q149.6 240.0 148.8 242.9L146.5 250.6Q145.7 253.4 143.3 255.2L135.3 261.3Q132.9 263.1 130.4 264.8L120.6 271.3Q118.1 273.0 115.3 274.0L110.7 275.5Q107.9 276.5 105.3 276.3L104.0 276.3Q101.4 276.1 101.0 279.1L100.4 284.4Q100.0 287.4 97.9 289.5L92.7 294.6Q90.6 296.7 87.9 298.2L78.4 303.5Q75.8 304.9 73.2 306.5L65.6 311.2Q63.0 312.8 63.1 309.8L63.5 296.6Q63.6 293.6 64.9 290.9L66.6 287.1Q67.9 284.3 65.6 282.4L59.4 277.4Q57.1 275.5 59.3 273.4L66.7 266.2Q68.9 264.1 71.9 264.3L80.7 264.6Q83.7 264.8 86.2 263.5L87.4 262.9Q90.0 261.7 88.4 259.1L85.2 253.9Q83.7 251.4 86.6 250.6L92.6 249.0Q95.5 248.3 97.9 246.5L103.9 241.9Q106.3 240.0 109.0 238.6L113.5 236.3Q116.1 234.9 116.4 231.9L117.8 216.2Q118.1 213.3 117.5 210.3L114.8 197.6Q114.2 194.7 114.9 191.8L118.3 179.1Q119.1 176.2 117.6 173.6L111.7 163.3Q110.2 160.7 108.2 158.5L100.5 150.5Q98.4 148.3 96.9 145.8L92.1 137.5Q90.6 135.0 88.8 132.6L81.5 122.9Q79.7 120.5 78.0 118.1L71.6 108.6Q69.9 106.1 67.3 104.6L59.7 100.4Q57.1 98.9 54.6 97.2L48.8 93.4Q46.3 91.7 48.0 89.2L49.5 87.0Q51.2 84.5 53.9 83.2L62.2 79.5Q65.0 78.3 63.2 75.9L56.9 67.3Q55.1 64.9 52.2 64.5L44.3 63.3Q41.3 62.8 38.5 62.0L33.4 60.6Q30.5 59.8 29.4 56.9L25.7 47.1Q24.6 44.3 22.8 41.9L13.7 30.2Q11.8 27.8 14.5 26.5L19.9 24.0Q22.6 22.7 25.6 22.7L32.4 22.7Q35.4 22.7 38.4 22.4L44.3 21.9Q47.2 21.6 50.0 20.4L60.3 15.7Q63.0 14.4 65.6 12.9L71.2 9.7Q73.8 8.2 76.2 10.1L82.3 14.7Q84.6 16.5 87.6 17.1L97.5 19.0Q100.4 19.6 99.9 22.5L98.9 28.0Q98.4 30.9 100.6 33.0L106.1 38.1Q108.3 40.2 111.2 41.0ZM46.5 276.1Q47.2 274.0 48.0 276.1L48.4 277.1Q49.2 279.2 48.6 280.7L48.3 281.4Q47.6 282.9 46.7 281.4L46.2 280.7Q45.3 279.2 46.1 277.1Z';
const line42 = d => `<svg class="i" viewBox="0 0 256 256" aria-hidden="true"><path d="${d}" fill="none" stroke="currentColor" stroke-width="18" stroke-linecap="round" stroke-linejoin="round"/></svg>`;
const GEAR42 = line42('M108 55L111 29L145 29L148 55L166 62L186 47L209 70L194 90L201 108L227 111L227 145L201 148L194 166L209 186L186 209L166 194L148 201L145 227L111 227L108 201L90 194L70 209L47 186L62 166L55 148L29 145L29 111L55 108L62 90L47 70L70 47L90 62ZM128 96a32 32 0 1 0 .01 0Z'), WIDE42 = line42('M160 48h48v48M96 208H48v-48M208 160v48h-48M48 96V48h48');
const GONE42 = [['Hội An', 'hoian', '09/2026', '3 ngày', '47.0%;top:46.7%'], ['TP.HCM', 'hcm', '10/2026', '2 ngày', '35.6%;top:76.9%']];
const vn42 = (n, at = -1, big = false) => `<div class="vn42"><svg viewBox="0 0 282 347" aria-hidden="true"><defs><clipPath id="c42"><path d="${LAND42}"/></clipPath></defs><path class="ld" d="${LAND42}"/>${n ? '<g clip-path="url(#c42)"><circle cx="100" cy="267" r="17"/><circle cx="128" cy="162" r="17"/></g>' : ''}<path class="is" d="M189.0 163.8h.01M196.9 148.3h.01M204.7 140.1h.01M211.6 142.2h.01M218.5 157.6h.01M199.8 155.6h.01M202.8 311.1h.01M222.5 291.5h.01M238.2 279.2h.01M251.0 260.6h.01M250.0 275.1h.01M224.4 318.3h.01M261.8 287.4h.01M216.5 268.9h.01M242.1 303.9h.01M98.4 310.5h.01"/><text x="207" y="124">Hoàng Sa</text><text x="232" y="243">Trường Sa</text></svg>${GONE42.slice(0, n).map(([t, p, , , xy], i) => big ? `<button type="button" class="pn42" style="left:${xy}" data-pin42="${i}" aria-pressed="${i === at}" aria-label="${t}"><i ${pic(p)}></i></button>` : `<span class="pn42" style="left:${xy}"><i ${pic(p)}></i></span>`).join('')}</div>`;
const arow = (i, t, s = '') => `<button type="button" class="arow"><i>${icon(i, 'd', 'duo')}</i><span><b>${t}</b>${s}</span>${icon('arrowRight', 'r')}</button>`;
/* Sở thích đang lưu hiện ngay trên thẻ, bấm mục nào sửa mục đó. SCR-APP-44 Hồ sơ đã gộp vào đây, mã không dùng lại */
const GO44 = { 'Đi bộ': ['walk', 'Đi bộ'], 'Xe máy': ['moto', 'Xe máy'], 'Taxi, xe công nghệ': ['car', 'Taxi'], 'Ô tô cá nhân': ['car', 'Ô tô'] };
const ME44 = { name: USERNAME, ph: '', like: ['beach', 'restaurant'], go: 'Ô tô cá nhân', way: 'Cân bằng', m: 5000000, age: 0 }, NEW44 = { name: '', ph: '', like: [], go: '', way: '', m: 0, age: 0 };
const esc42 = t => t.replace(/[&<>"]/g, c => `&#${c.charCodeAt(0)};`), S44 = [], face44 = s => `<span class="tl-avatar lg ph44" ${s.ph ? pic(s.ph) : ''}>${s.ph ? '' : AVATAR}</span>`;
const who44 = s => `<button type="button" class="fc44" data-low44="face" aria-label="Đổi ảnh">${face44(s)}<i>${icon('camera', 'b')}</i></button><button type="button" class="nm42 ${s.name ? '' : 'no'}" data-low44="name" aria-label="${s.name ? `${esc42(s.name)}, đổi tên` : 'Thêm tên của bạn'}"><h3>${s.name ? esc42(s.name) : 'Thêm tên của bạn'}</h3>${icon('edit')}</button>${s.n ? '<p class="fo42"><span><b>8</b> người theo dõi</span><span><b>3</b> đang theo dõi</span></p>' : ''}`;
const likes = s => {
  const t = s.like.map(k => T12.like.find(x => x[0] === k)).map(([k, t]) => `<span>${icon(k, 'd', 'duo')}${t}</span>`).join(''), row = (k, i, t, v) => `<button type="button" class="rw44" data-low44="${k}"><i>${icon(i, 'd', 'duo')}</i><span>${t}</span><b class="${v ? '' : 'no'}">${v || 'Thêm'}</b>${icon('arrowRight', 'b')}</button>`;
  return `<section class="acard titled my44"><h4>Cho chuyến sau</h4><p>Điền sẵn khi bạn tạo chuyến mới.</p><button type="button" class="likes" data-low44="like"><span class="lh"><b>Sở thích</b><span>${t ? 'Sửa' : 'Thêm'}</span></span>${t ? `<span class="lc">${t}</span>` : ''}</button>${row('go', s.go ? GO44[s.go][0] : 'car', 'Đi lại', s.go && GO44[s.go][1])}${row('way', 'luggage', 'Kiểu đi', s.way)}${row('m', 'wallet', 'Ngân sách', s.m ? dong(s.m) : '')}${row('age', 'person', 'Tuổi', s.age)}</section>`;
};
const asw = (i, t, s) => `<label class="arow"><i>${icon(i, 'd', 'duo')}</i><span><b>${t}</b>${s}</span><input type="checkbox" class="switch" role="switch" data-k="${i}" aria-label="${t}"></label>`;
/* Nhắc trước giờ đi: bật lần đầu thì app giải thích trước, rồi điện thoại mới hỏi quyền. Máy đang chặn thì dòng dẫn sang cài đặt máy */
const PERM = {
  bell: ['Nhắc bạn trước giờ đi?', 'App báo trước 30 phút để bạn kịp chuẩn bị. Tiếp theo, điện thoại sẽ hỏi quyền gửi thông báo.']
};
const pask = k => `<div class="dim"></div><div class="dialog jdlg" role="alertdialog" aria-labelledby="pq" data-ask="${k}"><i class="pico">${icon(k, 'd', 'duo')}</i><h3 id="pq">${PERM[k][0]}</h3><p>${PERM[k][1]}</p><div class="acts"><button type="button" class="btn text">Để sau</button><button type="button" class="btn primary">Tiếp tục</button></div></div>`;
const ablk = (i, t) => `<button type="button" class="arow"><i>${icon(i, 'd', 'duo')}</i><span><b>${t}</b>Đang chặn. Mở cài đặt máy</span>${icon('openInNew')}</button>`;
const perms = off => `<section class="acard">${off ? ablk('bell', 'Nhắc trước giờ đi') : asw('bell', 'Nhắc trước giờ đi', 'Báo trước 30 phút')}</section>`;
/* Trang cá nhân, rồi hai lớp phủ: Cài đặt (nút bánh răng) và Nơi đã đi (bấm bản đồ) */
const CHECK42 = [['Phố đi bộ Nguyễn Huệ', 'TP.HCM', 'hcm', 4, '10/2026'], ['Phố cổ Hội An', 'Hội An', 'hoianst', 5, '09/2026'], ['Mì Quảng Bếp Phố', 'Hội An', 'miquang', 4, '09/2026']];
const tiles42 = n => `<ul class="ti42">${[['luggage', n, 'Chuyến đi', 'trip'], ['camera', n && 3, 'Check-in', 'spot'], ['bookmark', n && 7, 'Đã lưu', 'keep']].map(([i, k, t, g]) => `<li><button type="button" data-tile42="${g}">${icon(i, 'd', 'duo')}<b>${k}</b>${t}</button></li>`).join('')}</ul>`;
/* Hai tab dưới bản đồ. Mỗi thẻ: ảnh, tên, dòng phụ, sao (chuyến đi thì không có) */
const list42 = s => `<div role="tablist" aria-label="Của bạn">${[['spot', 'Check-in', CHECK42.length], ['trip', 'Chuyến đi', s.n]].map(([k, t, c]) => `<button type="button" role="tab" aria-selected="${s.tab === k}" data-tab42="${k}">${t}<small>${c}</small></button>`).join('')}</div>
<ul role="tabpanel">${(s.tab === 'spot' ? CHECK42.map(([t, d, p, r, m]) => [p, t, `${d}, ${m}`, r]) : [...GONE42].reverse().map(([t, p, m, n]) => [p, t, `${m}, ${n}`])).map(([p, t, d, r]) => `<li><button type="button" class="cd42" ${pic(p)} aria-label="${t}, ${d}${r ? `, ${r} sao` : ''}"><span><b>${t}</b>${d}</span>${r ? `<em>${icon('star', 'f')}${r}</em>` : ''}</button></li>`).join('')}</ul>`;
const body42 = (s, load) => load ? `<div class="sk42" role="status" aria-label="Đang tải">${bone('100%', 104, 26)}${bone('100%', 400, 30)}</div>` : `${s.n ? tiles42(s.n) : ''}<section class="mp42" aria-label="Nơi đã đi">${s.n ? `<button type="button" class="op42" data-big42 aria-label="Đã đi 2 trên 34 tỉnh, thành. Xem bản đồ lớn"><span class="ct42"><b>2/34</b>tỉnh, thành đã đi</span><em>${WIDE42}</em>${vn42(s.n)}</button>` : `<div class="go42">${vn42(0)}<div><span class="ct42"><b>0/34</b>tỉnh, thành đã đi</span><p>Đi tới đâu, bản đồ sáng tới đó.</p></div><button type="button" class="btn primary block">Tạo chuyến đi</button></div>`}</section>
${s.n ? `<section class="ck42">${list42(s)}</section>` : ''}`;
const big42 = s => `<header class="hd36"><button type="button" class="c" data-shut42 aria-label="Quay lại">${icon('back')}</button><h3>Nơi đã đi</h3></header><div class="bm42">${vn42(s.n, s.at, true)}</div><div class="bt42">${s.at < 0 ? `<p class="ct42"><b>2/34</b>tỉnh, thành đã đi</p>` : `<p class="at42"><i ${pic(GONE42[s.at][1])}></i><span><b>${GONE42[s.at][0]}</b>${GONE42[s.at][2]}, ${GONE42[s.at][3]}</span></p>`}<button type="button" class="btn primary block" data-send42>${icon('share')}Chia sẻ bản đồ</button></div>`;
const acct = ({ named = true, n = 2, verify = false, load = false, off = false, end = false, set = false, big = false, over = '', me = {} } = {}) => { const s = { ...(named ? ME44 : NEW44), n, at: -1, tab: 'spot', low: '', val: '', miss: '', ...me }; S44.push(s); return `<div class="view ui main acct${end ? ' end' : ''}" data-h="${S44.length - 1}">${sysbar}<div class="roll"><button type="button" class="gr42" data-set42 aria-label="Cài đặt">${GEAR42}</button><header class="awho">${load ? `${bone('96px', 96, 48)}${bone('150px', 30)}${bone('210px', 20)}` : who44(s)}</header>
<div class="alist">${verify ? `<div class="banner warning averify" role="status">${icon('mail')}<div><b>Email chưa xác minh</b>Xác minh để đặt lại được mật khẩu khi quên.</div><button type="button" class="btn text">Xác minh</button></div>` : ''}${body42(s, load)}</div></div>${navbar(4)}
<div class="lv42" data-lv="big" ${big ? '' : 'hidden'}>${big42(s)}</div>
<div class="lv42" data-lv="set" ${set ? '' : 'hidden'}><header class="hd36"><button type="button" class="c" data-shut42 aria-label="Quay lại">${icon('back')}</button><h3>Cài đặt</h3></header><div class="sr42">${likes(s)}${perms(off)}<section class="acard titled"><h4>Tài khoản</h4>${arow('mail', 'Đăng nhập và mật khẩu', ME)}${arow('eyeOff', 'Dữ liệu và quyền riêng tư', 'Gồm xoá tài khoản')}</section><section class="acard">${arow('chat', 'Góp ý và báo lỗi', 'Gửi email cho Travel Connect')}</section><section class="acard"><button type="button" class="aout">Đăng xuất</button></section><div class="alinks"><button type="button">Điều khoản</button><button type="button">Thông tin ứng dụng</button></div></div></div>
${homebar}${over}<div class="l44">${lay44(s)}</div></div>`; };
const lay44 = s => `${s.snack ? `<div class="snackbar snack20" role="status"><span>${s.snack}</span></div>` : ''}${s.low ? low44(s) + homebar : ''}`;
const aask = `<div class="dim"></div><div class="dialog jdlg" role="alertdialog" aria-labelledby="aq"><h3 id="aq">Đăng xuất?</h3><p>Chuyến đi của bạn vẫn được giữ. Đăng nhập lại là thấy.</p><div class="acts"><button type="button" class="btn text">Ở lại</button><button type="button" class="btn destructive">Đăng xuất</button></div></div>`;
/* SCR-APP-16. Bốn chặng là bốn `stage` thật của lượt tạo, hỏi lại 2 giây một lần; không chạy phần trăm giả. step 4 là đã xong */
const STAGE = [['flag', 'Đọc yêu cầu', 'Nơi đến, ngày đi, ngân sách'], ['pin', 'Lấy địa điểm', 'Tham quan, quán ăn, nơi ở'], ['calendar', 'Xếp lịch', 'Chia việc cho từng ngày'], ['wallet', 'Kiểm tra và tính chi phí', 'Giờ mở cửa, quãng đường']];
const STOP = [[44, 132], [136, 64], [232, 112], [314, 44]], SEG = ['M44 132C90 132 92 64 136 64', 'M136 64C180 64 186 112 232 112', 'M232 112C276 112 274 44 314 44'];
const waiting = ({ step = 0, slow = false, again = false, run = false, over = '' } = {}) => {
  const end = step > 3, [x, y] = STOP[Math.min(step, 3)];
  return `<div class="view ui page wait16" data-step="${step}" ${run ? 'data-run' : ''}>${sysbar}<div class="whero"><i ${pic('vungtau')}></i><div class="trek" aria-hidden="true"><svg viewBox="0 0 360 170">${SEG.map((d, k) => `<path d="${d}" class="${k < step ? 'on' : ''}"/>`).join('')}${STOP.map(([a, b], k) => `<circle cx="${a}" cy="${b}" r="8" class="${k <= step ? 'on' : ''}"/>`).join('')}</svg><span style="left:${x}px;top:${y}px">${mascot(end ? 'happy' : 'think')}${end ? cheer() : ''}</span></div><h3>${end ? 'Xong rồi!' : again ? 'AI đang xếp lại lịch trình' : 'AI đang xếp lịch trình'}</h3><p>${end ? 'Có 3 phương án cho bạn chọn' : 'Vũng Tàu, 3 ngày, 2 người, 5.000.000 đ'}</p></div>
<div class="wbody"><ol>${STAGE.map(([i, t, d], k) => `<li class="${k < step ? 'did' : k === step ? 'now' : ''}" ${k === step ? 'aria-current="step"' : ''}><i>${k < step ? icon('check', 'b') : icon(i, 'd', 'duo')}</i><span><b>${t}</b>${k === step ? d : ''}</span>${k === step ? '<em aria-hidden="true"><u></u><u></u><u></u></em>' : ''}</li>`).join('')}</ol><p class="wnote" role="status">${end ? 'Đang mở các phương án…' : slow ? '<b>Sắp xong rồi.</b> App đang kiểm tra lại giờ và chi phí.' : again ? '<b>Lịch hiện tại vẫn còn nguyên</b> cho tới khi bạn chọn phương án mới.' : '<b>Thường mất dưới một phút.</b> Bạn rời màn này thì lịch vẫn được tạo tiếp.'}</p>${end ? '' : '<button type="button" class="btn tonal block">Về Trang chủ</button>'}</div>${homebar}${over}</div>`;
};
const wstop = `<div class="dim"></div><div class="dialog jdlg" role="alertdialog" aria-labelledby="wq"><h3 id="wq">Chuyến đi vừa được đổi</h3><p>App đã dừng lượt xếp lịch này vì thông tin không còn đúng. Xem lại chuyến rồi tạo lịch mới.</p><div class="acts"><button type="button" class="btn text">Để sau</button><button type="button" class="btn primary">Xem lại chuyến</button></div></div>`;
const WAIT = [['', waiting({ run: true })], ['Đang xếp lịch', waiting({ step: 2 })], ['Lâu hơn 40 giây', waiting({ step: 3, slow: true })], ['Đã xong', waiting({ step: 4 })], ['Tạo lại lịch đã có', waiting({ step: 1, again: true })], ['Chuyến đi vừa được đổi', waiting({ step: 1, over: wstop })]];
/* SCR-APP-17. Câu báo theo `failure.code`; lượt lỗi không trả `stage` nên không vẽ lỗi ở chặng nào. fix: các dòng nên sửa, bấm thì mở đúng bước của biểu mẫu */
const FAIL = {
  ai: ['Dịch vụ AI đang lỗi. Bạn thử lại sau ít phút nhé.'],
  slow: ['Lần này AI xếp lịch quá lâu. Bạn thử lại nhé.'],
  none: ['Chưa có phương án nào hợp với chuyến này. Bạn thử đổi ngày hoặc nơi đến nhé.', [0, 1]],
  place: ['Nơi đến này chưa đủ dữ liệu để xếp lịch. Bạn thử chọn nơi khác nhé.', [0]]
};
const failed = (k, { at = 'Vũng Tàu', img = 'vungtau', kept = false } = {}) => {
  const [say, fix = []] = FAIL[k], row = [['pin', 'Nơi đến', at], ['calendar', 'Ngày đi', 'T6, 18/12 đến CN, 20/12'], ['wallet', 'Số người, ngân sách', '2 người, 5.000.000 đ']];
  return `<div class="view ui page wait16 fail17">${sysbar}<div class="whero"><i ${pic(img)}></i><div class="trek" aria-hidden="true"><svg viewBox="0 0 360 170"><path class="on" d="M-10 118C50 60 110 150 180 112"/><path d="M180 112C250 76 300 140 370 70"/></svg><span style="left:180px;top:112px">${mascot('oops')}</span></div><h3>Chưa tạo được lịch trình</h3><p>${say.replace('. ', '.<br>')}</p></div>
<div class="wbody"><div class="keep"><h4>${fix.length ? 'Chạm vào mục muốn đổi' : 'Thông tin bạn nhập vẫn còn đủ'}</h4><div class="rows">${row.map(([i, t, d], n) => `<button type="button" class="${fix.includes(n) ? 'fix' : ''}"><i>${icon(i, 'd', 'duo')}</i><span>${t}<b>${d}</b></span><em>Đổi</em></button>`).join('')}</div>${kept ? `<p class="safe">${icon('check', 'b')}Lịch hiện tại vẫn còn nguyên.</p>` : ''}</div><div class="two"><button type="button" class="btn primary block" ${fix.length ? '' : 'data-again'}>${fix.length ? (fix.length > 1 ? 'Đổi ngày hoặc nơi đến' : 'Chọn nơi khác') : 'Thử lại'}</button>${kept ? '<button type="button" class="btn text block">Về lịch hiện tại</button>' : fix.length ? '<button type="button" class="btn text block" data-again>Vẫn thử lại</button>' : '<button type="button" class="btn text block">Về Trang chủ</button>'}</div></div>${homebar}</div>`;
};
const FAILS = [['', failed('ai')], ['Chờ quá lâu', failed('slow')], ['Không có phương án phù hợp', failed('none')], ['Nơi đến chưa đủ dữ liệu', failed('place', { at: 'Hà Tiên', img: 'hatien' })], ['Tạo lại bị lỗi, lịch cũ còn nguyên', failed('ai', { kept: true })]];
/* SCR-APP-18. Hộp thoại khi máy chủ trả COMMON_RATE_LIMITED. left: số giây còn phải chờ, lấy từ Retry-After; không có thì không ghi số. day: giới hạn 10 lần mỗi ngày của BRD, chờ backend */
const mmss = n => `${String(Math.floor(n / 60)).padStart(2, '0')}:${String(n % 60).padStart(2, '0')}`;
const LIM = {
  wait: ['sleep', 'Nghỉ tay một chút nhé', 'Bạn vừa tạo lịch nhiều lần liên tiếp. Thông tin chuyến đi vẫn được giữ.'],
  soon: ['sleep', 'Nghỉ tay một chút nhé', 'Bạn vừa tạo lịch nhiều lần liên tiếp. Thử lại sau ít phút, thông tin chuyến đi vẫn được giữ.'],
  ready: ['happy', 'Tạo tiếp được rồi', 'Thông tin chuyến đi vẫn còn đủ.'],
  day: ['sleep', 'Hôm nay đã đủ 10 lần tạo', 'Bạn tạo tiếp được từ 00:00 ngày mai, 13/12. Lần tạo bị lỗi không tính.']
};
const limitIn = (k, left, kept) => { const [m, t, d] = LIM[k]; return `<span class="lring ${k}"><svg viewBox="0 0 120 120" aria-hidden="true"><circle cx="60" cy="60" r="54"/>${k === 'wait' ? `<circle class="on" cx="60" cy="60" r="54" pathLength="60" style="stroke-dashoffset:${60 - Math.min(left, 60)}"/>` : ''}</svg>${mascot(m)}</span><h3>${t}</h3><p>${d}</p>${k === 'wait' ? `<p class="clock" role="timer" aria-label="Tạo tiếp được sau ${left} giây">${mmss(left)}</p>` : ''}<div class="acts">${k === 'ready' ? '<button type="button" class="btn primary block">Tạo lịch trình</button><button type="button" class="btn text block">Để sau</button>' : `<button type="button" class="btn primary block">Đã hiểu</button>${kept ? '<button type="button" class="btn text block">Sửa lịch bằng tay</button>' : ''}`}</div>`; };
const limit = (k, { left = 45, kept = false, run = false } = {}) => `<div class="dim"></div><div class="dialog lim18" role="alertdialog" aria-label="${LIM[k][1]}" ${run ? `data-left="${left}"` : ''}>${limitIn(k, left, kept)}</div>`;
const onForm = over => `<div class="view ui page v12" data-i="18">${over}</div>`;
const LIMITS = [['', onForm(limit('wait', { run: true }))], ['Chưa biết phải chờ bao lâu', onForm(limit('soon'))], ['Hết giờ chờ', onForm(limit('ready'))], ['Chuyến đã có lịch', failed('ai', { kept: true }).replace(/<\/div>$/, `${limit('wait', { left: 20, kept: true })}</div>`)], ['Khi có giới hạn 10 lần mỗi ngày', onForm(limit('day'))]];
/* SCR-APP-19. Theo PlanOption: thứ tự là `rank`; tổng tiền, vượt, thiếu ở `costEstimate`; số nơi và thời gian đi lại app tự đếm từ `days`. Mỗi lúc xem một lịch, ba nút giá ở trên để đổi. Không gắn nhãn "tốt nhất".
 * Mỗi phương án: tổng · ảnh nơi đầu tiên có ảnh (rỗng thì nền xanh) · ba nơi đầu · số nơi tham quan · đi lại · nơi ở · chưa gồm gì */
const PLANS = [[4600000, 'tuongchua', 'Tượng Chúa Kitô Vua, Hồ Mây Park, Bãi Sau', 9, '2 giờ 40', 'Khách sạn Sóng Xanh'], [3900000, 'nhinhaidang', 'Hải đăng, Bãi Trước, Bạch Dinh', 8, '1 giờ 50', 'Căn hộ Gió Khơi'], [3150000, 'honba', 'Bãi Sau, Hòn Bà, Hải đăng', 7, '2 giờ 10', 'Nhà nghỉ Hoa Giấy']];
const dong = n => `${n.toLocaleString('vi-VN').replace(/,/g, '.')} đ`, short = n => `${(n / 1e6).toLocaleString('vi-VN', { maximumFractionDigits: 2 })} triệu`;
const C19 = [];
const planTabs = (c, at) => c.list.length < 2 ? '' : `<div class="tabs19" role="tablist" aria-label="Các lịch AI gợi ý">${c.list.map(([sum], k) => `<button type="button" role="tab" data-k="${k}" aria-selected="${k === at}" class="${sum > c.budget ? 'over' : ''}">Lịch ${k + 1}<b>${short(sum)}</b></button>`).join('')}</div>`;
const planCard = (c, at, menu) => {
  const [sum, img, seen, n, move, bed, less] = c.list[at], gap = c.budget - sum;
  return `<article class="plan19" role="tabpanel" aria-label="Lịch ${at + 1}"><div class="pic19 ${img ? '' : 'no'}" ${img ? pic(img) : ''}>${img ? '' : mascot('hi')}<p>${seen}</p></div><button type="button" class="dots" aria-label="Tuỳ chọn cho lịch ${at + 1}" aria-expanded="${!!menu}">${icon('more', 'b')}</button>${menu ? menu19 : ''}
<div class="sum"><b>${dong(sum)} <i>ước tính</i></b><p class="${less || gap < 0 ? 'warn' : ''}">${less ? 'Ước tính chưa đủ' : gap < 0 ? `Vượt ngân sách ${dong(-gap)}` : `Còn ${dong(gap)} trong ngân sách`}</p>${less ? `<small>${less}</small>` : ''}</div>
<ul><li>${icon('pin', 'd', 'duo')}${n} nơi tham quan</li><li>${icon('car', 'd', 'duo')}${move ? `${move} đi lại` : 'Đi lại: chưa xác định'}</li><li>${icon('hotel', 'd', 'duo')}${bed}</li></ul></article>`;
};
const menu19 = `<div class="menu19" role="menu"><button type="button" role="menuitem">${icon('flag')}Báo không phù hợp</button></div>`;
const compare = ({ list = PLANS, trip = 'Vũng Tàu, 3 ngày, 2 người', budget = 5000000, at = 0, note = '', keep = 0, edit = false, menu = false, load = false, over = '' } = {}) => {
  const c = { list, budget }; C19.push(c);
  return `<div class="view ui page cmp19" data-c="${C19.length - 1}">${sysbar}<header><button type="button" class="hback" aria-label="Quay lại">${icon('back')}</button><div><h3>${note ? 'Lịch gần nhất với ý bạn' : 'Bạn thích lịch nào?'}</h3><p>${note || `AI gợi ý cho ${trip}`}</p></div></header>${load ? `<div class="box19" role="status" aria-label="Đang tải các lịch"><div class="tabs19">${bone('100%', 64, 20).repeat(3)}</div><div class="plan19 bones"><div class="pic19"></div><div>${bone('60%', 30)}${bone('80%', 18)}${bone('50%', 18)}${bone('70%', 18)}</div></div></div>` : `<div class="box19">${planTabs(c, at)}${planCard(c, at, menu)}</div>`}
<div class="foot19"><button type="button" class="btn primary block" ${load ? 'disabled' : ''}>Xem lịch này</button>${keep ? `<button type="button" class="btn text block">Giữ lịch hiện tại, ${dong(keep)}</button>` : edit ? '<button type="button" class="btn text block">Đổi thông tin chuyến đi</button>' : ''}</div>${homebar}${over}</div>`;
};
const FAR = 'Chưa gồm chi phí di chuyển liên tỉnh';
const COMPARE = [
  ['', compare()],
  ['Có lịch vượt ngân sách', compare({ list: [PLANS[1], PLANS[2], [5600000, ...PLANS[0].slice(1)]], at: 2 })],
  ['Chưa đủ chi phí, chưa chọn số người', compare({ list: [[9800000, 'hue', 'Đại Nội Huế, Bà Nà Hills, Phố cổ Hội An', 12, '', 'Khách sạn An Nhiên', FAR], [8400000, 'sontra', 'Bán đảo Sơn Trà, Bảo tàng Chăm, Chùa Cầu', 11, '', 'Homestay Vườn Cau', `Chưa gồm: vé tham quan. ${FAR}`], [7100000, 'mykhe', 'Biển Mỹ Khê, Đại Nội Huế, Chợ Hội An', 10, '', 'Nhà nghỉ Hoa Giấy', FAR]], trip: 'Huế, Đà Nẵng, Hội An, 5 ngày, tạm tính 1 người', budget: 12000000 })],
  ['Chỉ có lịch gần nhất', compare({ list: [PLANS[0]], note: 'Còn 2 hoạt động trùng giờ hoặc ngoài giờ mở cửa.', edit: true })],
  ['Tạo lại, vẫn giữ được lịch cũ', compare({ at: 1, keep: 3960000 })],
  ['Mở tuỳ chọn', compare({ menu: true })],
  ['Đang tải', compare({ load: true })],
  ['Các lịch không còn', compare({ over: '<div class="dim"></div><div class="dialog jdlg" role="alertdialog" aria-labelledby="pg"><h3 id="pg">Các lịch này không còn</h3><p>Chuyến đi đã đổi hoặc đã có lịch mới. Mở lại chuyến để xem bản mới nhất.</p><div class="acts"><button type="button" class="btn primary">Mở chuyến đi</button></div></div>' })],
  ['Nơi đến chưa có ảnh', compare({ list: [[6200000, '', 'Bãi Sao, Dinh Cậu, Suối Tranh', 8, '2 giờ 20', 'Homestay Vườn Tiêu'], [5400000, '', 'Nhà tù Phú Quốc, Bãi Sao, Dinh Cậu', 7, '1 giờ 55', 'Khách sạn An Nhiên']], trip: 'Phú Quốc, 3 ngày, 2 người', budget: 7000000 })]
];
/* SCR-APP-20. Theo Itinerary: `days[].activities`, `legs`, `diningOptions`, `lodgingOptions`, `unscheduledSuggestions`. Quán ăn, nơi ở, gợi ý chưa xếp giờ gấp thành một dòng, bấm mới mở.
 * Hoạt động: [giờ, tới giờ, tên, ảnh, icon, {warn, pin, st}] · chặng: [icon, thời gian, quãng đường] hoặc null khi chưa có dữ liệu · st: done đã qua, next sắp tới */
const DAY20 = [
  { d: 'T6, 18/12', a: [['08:30', '10:00', 'Hải đăng Vũng Tàu', 'haidang', 'camera'], ['10:30', '11:30', 'Bạch Dinh', '', 'culture'], ['15:30', '17:00', 'Mũi Nghinh Phong', 'nhinhaidang', 'landscape']], g: [['car', '12 phút', '3,2 km'], ['car', '14 phút', '4,1 km']] },
  { d: 'T7, 19/12', a: [['08:30', '09:45', 'Bãi Dứa', '', 'beach'], ['10:30', '11:30', 'Tượng Chúa Kitô Vua', 'tuongchua', 'culture'], ['15:30', '17:00', 'Công viên Bãi Trước', 'vungtau', 'landscape'], ['18:00', '19:30', 'Bãi Sau', 'baisau', 'beach']], g: [['walk', '10 phút', '800 m'], ['car', '9 phút', '2,1 km'], ['car', '11 phút', '3 km']] },
  { d: 'CN, 20/12', last: true, a: [['08:30', '10:00', 'Hòn Bà', 'honba', 'nature'], ['10:30', '11:30', 'Chợ Vũng Tàu', '', 'shopping']], g: [['car', '8 phút', '2,4 km']] }
];
const FOOD20 = [['Quán bánh khọt Sao Biển', 'Bánh khọt', '80.000 đ mỗi người', 'banhkhot'], ['Bếp Nhà Xưa', 'Cơm gia đình', '120.000 đ mỗi người', ''], ['Hải sản Gió Khơi', 'Hải sản', 'Giá chưa xác định', '']];
const BED20 = [['Khách sạn Sóng Xanh', '12 Trần Phú', '600.000 đ một phòng mỗi đêm', ''], ['Căn hộ Gió Khơi', '160 Thuỳ Vân', '450.000 đ một phòng mỗi đêm', ''], ['Nhà nghỉ Hoa Giấy', '27 Lê Hồng Phong', 'Giá chưa xác định', '']];
const LOOSE20 = [['Bảo tàng Vũ khí cổ', 'Tham quan', 'Chưa rõ cần bao lâu', ''], ['Đồi Con Heo', 'Chụp ảnh', 'Chưa rõ cần bao lâu', '']];
const FOLD = { food: ['restaurant', 'Ăn ở đâu trong ngày?', '3 quán gần nơi bạn đi', 'Quán đầu dùng để tính chi phí.', FOOD20, 'restaurant'], bed: ['hotel', 'Nơi ở', 'Khách sạn Sóng Xanh và 2 nơi khác', 'Nơi đầu dùng để tính chi phí.', BED20, 'hotel'], loose: ['star', 'Gợi ý chưa xếp giờ', '2 nơi có thể ghé thêm', 'Thêm vào ngày nào thì bạn tự đặt giờ.', LOOSE20, 'landscape'] };
const WARN20 = { gone: () => 'Có thể đã đóng cửa', over: n => `Trùng giờ với ${n}`, shut: () => 'Ngoài giờ mở cửa', ask: () => 'Chưa rõ giờ mở cửa, kiểm trước khi đi' };
const act20 = ([t, e, n, p, i, o = {}]) => `<li class="act20 ${o.st || ''}"><button type="button"><span class="th ${p ? '' : 'no'}" ${p ? pic(p) : ''}>${p ? '' : icon(i, 'd', 'duo')}${o.st === 'done' ? `<u>${icon('check', 'b')}</u>` : ''}</span><span class="tx"><time>${t} đến ${e}</time><b>${n}</b>${o.st === 'next' ? '<em>Tiếp theo</em>' : ''}${o.pin ? `<small>${icon('pin', 'f')}Cố định</small>` : ''}${o.warn ? `<small class="warn">${icon('warning', 'f')}${WARN20[o.warn[0]](o.warn[1])}</small>` : ''}</span></button></li>`;
const leg20 = (g, k) => `<li class="leg20">${g === 'calc' ? `<div>${icon('refresh')}Đang tính lại…</div>` : `<button type="button" data-leg="${k}" aria-haspopup="dialog">${g ? `${icon(g[0])}${g[1]}, ${g[2]}` : `${icon('car')}Thời gian đi lại: chưa xác định`}</button>`}</li>`;
const fold20 = k => `<button type="button" class="fold20" data-fold="${k}" aria-haspopup="dialog"><i>${icon(FOLD[k][0], 'd', 'duo')}</i><span><b>${FOLD[k][1]}</b>${FOLD[k][2]}</span>${icon('arrowRight', 'b')}</button>`;
const foldSheet = k => { const [, t, , d, l, i] = FOLD[k]; return `<div class="dim" data-shut></div><div class="sheet low sh20" role="dialog" aria-modal="true" aria-label="${t}" tabindex="-1"><h3>${t}</h3><p>${d}</p><ul>${l.map(([n, a, b, p], x) => `<li><button type="button"><span class="th ${p ? '' : 'no'}" ${p ? pic(p) : ''}>${p ? '' : icon(i, 'd', 'duo')}</span><span class="tx"><b>${n}</b>${a}<br>${b}${!x && k !== 'loose' ? '<em>Dùng để tính chi phí</em>' : ''}</span>${k === 'loose' ? `<i class="plus">${icon('add', 'b')}</i>` : ''}</button></li>`).join('')}</ul></div>`; };
const menuSheet = more => `<div class="dim" data-shut></div><div class="sheet low sh20 acts20" role="dialog" aria-modal="true" aria-label="Tuỳ chọn" tabindex="-1">${[more && ['wallet', 'Tối ưu lịch trình', 'Rẻ hơn hoặc gần hơn'], ['edit', 'Đổi thông tin chuyến đi', 'Nơi đến, ngày, số người, ngân sách'], ['refresh', 'Tạo lại lịch trình', 'Lịch này vẫn giữ tới khi bạn chọn lịch mới'], ['delete', 'Xoá chuyến đi', '', 1]].filter(Boolean).map(([i, t, d, red]) => `<button type="button" class="${red ? 'red' : ''}"><i>${icon(i, red ? 'r' : 'd', red ? '' : 'duo')}</i><span><b>${t}</b>${d}</span></button>`).join('')}</div>`;
/* SCR-APP-31. Vẽ trước theo FR-ATP2-96, backend chưa có. Nơi thay giữ nguyên ngày giờ của hoạt động cũ. Tên, giá, dự báo là mẫu: [tên, loại, chênh mỗi người, đi lại từ nơi trước, ảnh, icon] */
const SWAP31 = { rain: { ic: 'rain', day: 1, name: 'Công viên Bãi Trước', title: 'Chiều thứ Bảy có thể mưa', say: 'Công viên Bãi Trước, 15:30 đến 17:00, ở ngoài trời.', ask: 'Đổi sang nơi trong nhà nhé?', none: 'Chưa có nơi trong nhà hợp giờ này', src: 'Dự báo cập nhật lúc 07:00 hôm nay', list: [['Bảo tàng Vũ khí cổ', 'Bảo tàng', '+50.000 đ', '8 phút', '', 'culture'], ['Cà phê sách Gió Biển', 'Quán cà phê', '+45.000 đ', '6 phút', '', 'restaurant'], ['Rạp phim Sóng Xanh', 'Vui chơi', '+90.000 đ', '11 phút', '', 'fun']] },
  /* SCR-APP-32. Nơi bị gỡ khỏi dữ liệu (FR-ATP2-46), backend chưa có. Nơi thay cùng loại, ngày đó vẫn đạt điều kiện */
  dinh: { ic: 'warning', gone: true, day: 0, name: 'Bạch Dinh', title: 'Bạch Dinh có thể đã đóng cửa', say: 'Nơi này vừa được gỡ khỏi dữ liệu.', ask: 'Chọn nơi khác cho T6, 18/12, 10:30 đến 11:30 nhé.', none: 'Chưa có địa điểm thay phù hợp', list: [['Bảo tàng Vũ khí cổ', 'Bảo tàng', '+35.000 đ', '9 phút', '', 'culture'], ['Thích Ca Phật Đài', 'Văn hoá', '−15.000 đ', '8 phút', '', 'culture'], ['Niết Bàn Tịnh Xá', 'Văn hoá', '−15.000 đ', '6 phút', '', 'culture']] },
  mui: { ic: 'warning', gone: true, day: 0, name: 'Mũi Nghinh Phong', title: 'Mũi Nghinh Phong có thể đã đóng cửa', say: 'Nơi này vừa được gỡ khỏi dữ liệu.', ask: 'Chọn nơi khác cho T6, 18/12, 15:30 đến 17:00 nhé.', none: 'Chưa có địa điểm thay phù hợp', list: [['Bãi Vọng Nguyệt', 'Biển', '+0 đ', '10 phút', '', 'beach'], ['Đồi Con Heo', 'Chụp ảnh', '+0 đ', '12 phút', '', 'camera']] }
};
const gone20 = s => (s.gone || []).filter(k => s.days.some(d => d.a.some(a => a[2] === SWAP31[k].name)));
const I20 = [];
const itin20 = s => {
  const day = s.days[s.at], sky = ['Nắng, 31°', 'Ít mây, 30°', 'Mưa rào, 28°'];
  return `<div class="roll20"><div class="top20" ${pic(s.img)}><h3>${s.name}</h3><p>${s.sub}</p>${s.soon ? `<button type="button" class="pals" data-pals aria-haspopup="dialog"><span>${AVATAR}</span><span class="b">N</span>${s.mates === 3 ? '<span class="b" style="background:#CDEBD6">H</span>' : ''}<span class="c">T</span>Đi cùng ${s.mates || 2} người</button>` : ''}</div>
<div class="in20">${s.pre ? '' : `<div class="seg20" role="tablist" aria-label="Xem chuyến đi theo">${['Theo ngày', 'Bản đồ', 'Chi phí'].map((t, k) => `<button type="button" role="tab" aria-selected="${!k}">${t}</button>`).join('')}</div>`}${s.old ? `<div class="old20" role="status"><p><b>Lịch này lập theo thông tin cũ</b>${s.old}</p><button type="button" class="btn primary">Tạo lại</button></div>` : ''}${s.tip ? `<div class="old20" role="status"><p><b>AI đã tìm được lịch ${s.tip === 'near' ? 'gần' : 'rẻ'} hơn</b>${s.tip === 'near' ? 'Bớt 9 phút đi lại' : `Giảm ${dong(330000)}`}</p><button type="button" class="btn primary" data-tip="${s.tip}">Xem</button></div>` : ''}${gone20(s).length ? `<div class="old20 gone20" role="status"><i>${icon('warning', 'f')}</i><p><b>${gone20(s).length > 1 ? `${gone20(s).length} nơi có thể đã đóng cửa` : `${SWAP31[gone20(s)[0]].name} có thể đã đóng cửa`}</b>${gone20(s).length > 1 ? 'Xem từng nơi để thay' : `Ngày ${SWAP31[gone20(s)[0]].day + 1} trong lịch`}</p><button type="button" class="btn primary" data-swap31="${gone20(s)[0]}">Thay nơi</button></div>` : ''}
<div class="days20" role="tablist" aria-label="Các ngày">${s.days.map((x, k) => `<button type="button" role="tab" data-day="${k}" aria-selected="${k === s.at}">${s.today === k ? 'Hôm nay' : `Ngày ${k + 1}`}<b>${x.d}</b>${x.to ? `<small>${x.to}</small>` : ''}${s.soon ? `<small>${sky[k]}</small>` : ''}</button>`).join('')}</div>
${s.rain === s.at ? `<div class="old20 rain20" role="status"><i>${icon('rain', 'd', 'duo')}</i><p><b>Chiều T7 có thể mưa</b>${SWAP31.rain.name} ở ngoài trời</p><button type="button" class="btn primary" data-swap31="rain">Đổi nơi</button></div>` : ''}${day.a.length ? `<ol class="list20">${day.far ? `<li><button type="button" class="far20" data-leg="far" aria-haspopup="dialog"><i>${icon(day.far[0], 'd', 'duo')}</i><span><b>${day.far[1]}</b>${day.far[2]}</span>${icon('arrowRight', 'b')}</button></li>` : ''}${day.a.map((a, k) => act20(a) + (k < day.a.length - 1 ? leg20(day.g[k], k) : '')).join('')}</ol>` : `<div class="none20">${mascot('hi')}<b>Ngày này chưa có hoạt động</b></div>`}
${s.pre ? '' : `<button type="button" class="btn tonal block add20">${icon('add', 'b')}Thêm hoạt động</button>`}${day.a.length ? fold20('food') : ''}${day.last ? `${fold20('bed')}${fold20('loose')}<p class="check20">Hãy kiểm tra giờ mở cửa và giá trước khi đi.</p>` : ''}</div></div>
<div class="bar20"><button type="button" class="c" aria-label="Quay lại">${icon('back')}</button><b aria-hidden="true">${s.name}</b>${s.soon ? `<button type="button" class="c" aria-label="Chia sẻ">${icon('share')}</button>` : ''}${s.pre ? '' : `<button type="button" class="c" data-menu aria-label="Tuỳ chọn" aria-haspopup="dialog">${icon('more', 'b')}</button>`}</div>${s.pre ? `<div class="foot19 pre20"><button type="button" class="btn primary block">Chọn lịch này</button><button type="button" class="btn text block">Quay lại so sánh</button></div>` : ''}${s.near ? `<button type="button" class="near20">${icon('pin', 'd', 'duo')}Gần tôi</button>` : ''}${s.open === 'menu' ? menuSheet(s.soon) : s.open ? foldSheet(s.open) : ''}${s.snack ? `<div class="snackbar snack20" role="status"><span>${s.snack}</span>${s.undo ? '<button type="button" data-undo>Hoàn tác</button>' : ''}</div>` : ''}`;
};
const trip20 = (o = {}) => { const s = { at: 0, img: 'vungtau', name: 'Vũng Tàu', sub: 'T6, 18/12 đến CN, 20/12, 2 người', days: DAY20, ...o }; I20.push(s); return `<div class="view ui page it20 ${s.pre ? 'pre' : ''}" data-s="${I20.length - 1}"><div class="root20">${s.load ? `<div class="top20 wait" role="status" aria-label="Đang tải lịch trình"></div><div class="in20">${bone('100%', 52, 26)}<div class="days20">${bone('100%', 64, 20).repeat(3)}</div>${bone('100%', 88, 24).repeat(3)}</div>` : itin20(s)}</div>${sysbar}${homebar}${s.over || ''}</div>`; };
const mark = (d, o) => d.map((x, k) => k === o.day ? { ...x, a: x.a.map((a, n) => o[n] ? [...a.slice(0, 5), o[n]] : a) } : x);
const MANY = [{ d: 'T6, 18/12', to: 'Huế', a: [['09:00', '11:30', 'Đại Nội Huế', 'hue', 'culture']], g: [] }, { d: 'T7, 19/12', a: [['08:30', '10:00', 'Chùa Thiên Mụ', '', 'culture']], g: [] }, { d: 'CN, 20/12', to: 'Đà Nẵng', far: ['train', 'Tàu hoả, Huế tới Đà Nẵng', '2 giờ 30 phút, ước tính'], a: [['14:30', '16:30', 'Bảo tàng Điêu khắc Chăm', 'cham', 'culture'], ['17:00', '18:30', 'Biển Mỹ Khê', 'mykhe', 'beach']], g: [null] }, { d: 'T2, 21/12', to: 'Hội An', a: [['09:00', '11:00', 'Phố cổ Hội An', 'hoianst', 'culture']], g: [] }, { d: 'T3, 22/12', last: true, a: [['08:30', '10:00', 'Chùa Cầu', 'hoian', 'culture']], g: [] }];
const ITIN = [
  ['', trip20()],
  ['Xem trước, chưa chọn', trip20({ pre: true, sub: 'Lịch 1, 4.600.000 đ ước tính' })],
  ['Đang đi', trip20({ at: 1, today: 1, sub: 'Ngày 2 trên 3', days: mark(DAY20, { day: 1, 0: { st: 'done' }, 1: { st: 'next' } }) })],
  ['Có cảnh báo và hoạt động cố định', trip20({ days: [{ ...DAY20[0], a: [['08:30', '10:45', 'Hải đăng Vũng Tàu', 'haidang', 'camera', { pin: 1, warn: ['over', 'Bạch Dinh'] }], ['10:30', '11:30', 'Bạch Dinh', '', 'culture', { warn: ['ask'] }], ['18:30', '19:30', 'Mũi Nghinh Phong', 'nhinhaidang', 'landscape', { warn: ['shut'] }]] }, DAY20[1], DAY20[2]], snack: 'Đã lưu' })],
  ['Ngày trống', trip20({ at: 1, days: [DAY20[0], { ...DAY20[1], a: [] }, DAY20[2]] })],
  ['Ngày sang nơi khác', trip20({ at: 2, img: 'danang', name: 'Huế, Đà Nẵng, Hội An', sub: 'T6, 18/12 đến T3, 22/12, 2 người', days: MANY })],
  ['Lịch lập theo thông tin cũ', trip20({ old: 'Ngày về vừa đổi sang T2, 21/12.' })],
  ['Mở tuỳ chọn', trip20({ open: 'menu' })],
  ['Quán ăn trong ngày', trip20({ open: 'food' })],
  ['Ngày cuối', trip20({ at: 2 })],
  ['Đang tải', trip20({ load: true })],
  ['Vừa được sửa ở máy khác', trip20({ over: '<div class="dim"></div><div class="dialog jdlg" role="alertdialog" aria-labelledby="cf"><h3 id="cf">Lịch vừa được sửa ở máy khác</h3><p>Tải lại để xem bản mới nhất rồi sửa tiếp.</p><div class="acts"><button type="button" class="btn primary">Tải lại</button></div></div>' })],
  ['Khi có thời tiết, chia sẻ, đi cùng', trip20({ soon: true, sub: 'T6, 18/12 đến CN, 20/12, 3 người' })]
];
/* SCR-APP-21. Theo ItineraryMap: `points` là ghim, `segments` là tuyến (unavailable thì không vẽ), `unlocatable` là nơi chưa có vị trí.
 * Bản đồ minh hoạ dùng lại nền Vũng Tàu của SCR-APP-52; toạ độ và tuyến nằm trong khung 360 x 560 của nền đó. Bản thật vẽ bằng SDK bản đồ */
const AT21 = { 'Hải đăng Vũng Tàu': [173, 360], 'Bạch Dinh': [106, 208], 'Mũi Nghinh Phong': [225, 482], 'Bãi Dứa': [186, 424], 'Tượng Chúa Kitô Vua': [236, 429], 'Công viên Bãi Trước': [144, 290], 'Bãi Sau': [316, 272], 'Hòn Bà': [251, 464], 'Chợ Vũng Tàu': [207, 246] };
const WAY21 = [
  ['M173 360C160 346 148 310 142 276C138 250 130 226 106 208', 'M106 208C130 226 138 250 142 276C150 330 170 400 214 470L225 482'],
  ['M186 424C196 446 206 460 214 470C224 456 230 442 236 429', 'M236 429C230 442 224 456 214 470C172 404 152 336 144 290', 'M144 290C176 262 246 250 292 226C308 238 314 256 316 272'],
  ['M251 464C258 430 290 350 338 296C310 262 256 250 207 246']
];
const M21 = [];
const pts21 = s => s.days.flatMap((d, k) => s.at < 0 || s.at === k ? d.a.map((a, n) => ({ a, k, n, g: d.g[n], xy: s.lost && a[2] === s.lost ? null : AT21[a[2]] })) : []);
const fit21 = s => { const p = pts21(s).filter(x => x.xy).map(x => x.xy), X = p.map(q => q[0]), Y = p.map(q => q[1]), w = Math.max(...X) - Math.min(...X), h = Math.max(...Y) - Math.min(...Y), z = Math.min(1.9, 250 / (w || 1), 250 / (h || 1)); return { z, x: 180 - z * (Math.max(...X) + Math.min(...X)) / 2, y: 345 - z * (Math.max(...Y) + Math.min(...Y)) / 2 }; };
const pins21 = s => pts21(s).map((p, i) => p.xy ? `<button type="button" class="pin21 ${i === s.on ? 'on' : ''}" data-pin="${i}" style="--c:var(--color-map-day-${p.k + 1});left:${p.xy[0] * s.m.z + s.m.x}px;top:${p.xy[1] * s.m.z + s.m.y}px" aria-label="Ngày ${p.k + 1}, điểm ${p.n + 1}, ${p.a[2]}">${i === s.on ? mascot('hi') : ''}<i>${p.n + 1}</i></button>` : '').join('');
const base21 = s => `transform:translate(${s.m.x}px,${s.m.y}px) scale(${s.m.z})`;
const ways21 = s => s.days.map((d, k) => s.at >= 0 && s.at !== k || s.moved?.includes(k) ? '' : WAY21[k].map((w, n) => s.gap === `${k}-${n}` ? '' : `<path class="case" d="${w}"/><path d="${w}" style="stroke:var(--color-map-day-${k + 1})"/>`).join('')).join('');
const card21 = (p, i, s) => { const [t, e, n, ph, ic] = p.a, next = p.g && `${icon(p.g[0])}${s.gap === `${p.k}-${p.n}` ? `Tuyến tới điểm ${p.n + 2}: không có dữ liệu` : `${p.g[1]}, ${p.g[2]} tới điểm ${p.n + 2}`}`; return `<button type="button" class="card21" data-card="${i}"><span class="th ${ph ? '' : 'no'}" ${ph ? pic(ph) : ''}>${ph ? '' : icon(ic, 'd', 'duo')}</span><span class="tx"><time>${s.at < 0 ? `Ngày ${p.k + 1}, ` : ''}${t} đến ${e}</time><b>${p.n + 1}. ${n}</b>${!p.xy ? `<small class="warn">${icon('warning', 'f')}Chưa có vị trí</small>` : next ? `<small class="to">${next}</small>` : ''}</span></button>`; };
const lost21 = s => `<div class="dim" data-shut></div><div class="sheet low sh20" role="dialog" aria-modal="true" aria-label="Nơi chưa có vị trí" tabindex="-1"><h3>1 nơi chưa có vị trí</h3><p>Nơi này vẫn có trong lịch, chỉ chưa hiện được trên bản đồ.</p><ul>${pts21(s).filter(p => !p.xy).map(p => `<li><button type="button"><span class="th no">${icon(p.a[4], 'd', 'duo')}</span><span class="tx"><time>${p.a[0]} đến ${p.a[1]}</time><b>${p.a[2]}</b></span>${icon('arrowRight', 'b')}</button></li>`).join('')}</ul></div>`;
const map21 = s => `<div class="land21" data-land><div class="base21" style="${base21(s)}">${sea}<svg class="ways21" viewBox="0 0 360 560" aria-hidden="true"><path class="land" d="M359-700H900V-260C700-40 520 130 359 293Z"/>${s.load ? '' : ways21(s)}</svg></div><div class="pins21">${s.load ? '' : pins21(s)}</div></div>
<div class="top21"><button type="button" class="c" aria-label="Quay lại">${icon('back')}</button><div class="seg20" role="tablist" aria-label="Xem chuyến đi theo">${['Theo ngày', 'Bản đồ', 'Chi phí'].map((t, k) => `<button type="button" role="tab" aria-selected="${k === 1}">${t}</button>`).join('')}</div></div>
<div class="day21" role="tablist" aria-label="Các ngày">${['Tất cả', ...s.days.map((_, k) => `Ngày ${k + 1}`)].map((t, k) => `<button type="button" role="tab" data-day="${k - 1}" aria-selected="${s.at === k - 1}">${k ? `<i style="background:var(--color-map-day-${k})"></i>` : ''}${t}</button>`).join('')}</div>
<div class="foot21">${s.load ? `<p class="wait21" role="status">${mascot('think')}Đang mở bản đồ…</p>` : `<div class="tool21">${s.lost ? `<button type="button" class="lost21" data-lost>${icon('warning', 'f')}1 nơi chưa có vị trí</button>` : '<span class="cr21">© Mapbox © OpenStreetMap</span>'}<div><button type="button" data-z="1.3" aria-label="Phóng to">${icon('add', 'b')}</button><button type="button" data-z="0.77" aria-label="Thu nhỏ">${icon('remove', 'b')}</button><button type="button" data-fit aria-label="Xem toàn tuyến">${icon('map', 'd', 'duo')}</button></div></div>${s.lost ? '<span class="cr21">© Mapbox © OpenStreetMap</span>' : ''}<div class="rail21">${pts21(s).map((p, i) => card21(p, i, s)).join('')}</div>`}</div>${s.open ? lost21(s) : ''}`;
const trip21 = (o = {}) => { const s = { at: 0, on: 0, days: DAY20, ...o }; s.m = fit21(s); M21.push(s); return `<div class="view ui page map21" data-s="${M21.length - 1}"><div class="root21">${map21(s)}</div>${sysbar}${homebar}</div>`; };
const MAPS = [['', trip21()], ['Tất cả các ngày', trip21({ at: -1, on: 4 })], ['Có nơi chưa có vị trí', trip21({ at: 1, on: 1, lost: 'Bãi Sau', gap: '1-2' })], ['Danh sách nơi chưa có vị trí', trip21({ at: 1, on: 1, lost: 'Bãi Sau', gap: '1-2', open: true })], ['Đang mở bản đồ', trip21({ load: true })]];
/* SCR-APP-22. Theo CostEstimate: `categories` và `status`. part là `partial`; nhóm không áp dụng thì ẩn. Dự phòng = 10% các khoản đã biết, làm tròn lên 1.000 đ, nên các số cộng đúng bằng tổng */
const CAT22 = { lodging: ['hotel', 'Nơi ở', 'Tính theo nơi ở đầu tiên', 'Dữ liệu địa điểm, 20/10/2026'], dining: ['restaurant', 'Ăn uống', 'Tính theo quán đầu tiên mỗi ngày', 'Dữ liệu địa điểm, 20/10/2026'], tickets: ['ticket', 'Vé tham quan', 'Giá vé nhân số người', 'Dữ liệu địa điểm, 20/10/2026'], move: ['car', 'Di chuyển', 'Đi lại trong thành phố', 'Dịch vụ tuyến đường'], spare: ['wallet', 'Dự phòng', '10% các khoản đã biết', ''] };
const COST = { lodging: 1200000, dining: 1440000, move: 921000, tickets: 620000, spare: 419000 }, FARCOST = { lodging: 3600000, move: 2500000, dining: 1500000, tickets: 1309000, spare: 891000 };
const C22 = [];
const cost22 = s => {
  const sum = Object.values(s.cost).reduce((a, b) => a + b, 0), gap = s.budget - sum, over = gap < 0, part = s.lack.length > 0;
  return `<div class="top21">${'<button type="button" class="c" aria-label="Quay lại">'}${icon('back')}</button><div class="seg20" role="tablist" aria-label="Xem chuyến đi theo">${['Theo ngày', 'Bản đồ', 'Chi phí'].map((t, k) => `<button type="button" role="tab" aria-selected="${k === 2}">${t}</button>`).join('')}</div></div>
<div class="roll22">${s.one ? `<div class="one22" role="status"><p><b>Tạm tính 1 người</b>Nhập số người để tính cho đúng.</p><button type="button" class="btn primary">Nhập</button></div>` : ''}
<section class="sum22 ${over || part ? 'warn' : ''}"><svg viewBox="0 0 220 220" aria-hidden="true"><circle cx="110" cy="110" r="98"/><circle class="on" cx="110" cy="110" r="98" pathLength="100" style="--p:${100 - Math.min(100, sum / s.budget * 100)}"/></svg><div><span>Ước tính</span><b>${dong(sum)}</b><span>trên ${dong(s.budget)}</span></div></section>
<p class="say22 ${over || part ? 'warn' : ''}">${part ? `${icon('warning', 'f')}Ước tính chưa đủ` : over ? `${icon('warning', 'f')}Vượt ${dong(-gap)}` : `Còn lại ${dong(gap)}`}</p>${part && !over ? '<p class="sub22">Phần đã tính nằm trong ngân sách.</p>' : ''}
<ul class="cats22">${Object.entries(s.cost).map(([k, n]) => { const [i, t, d, src] = CAT22[k], on = s.open === k; return `<li class="${on ? 'on' : ''}"><button type="button" data-cat="${k}" aria-expanded="${on}"><i>${icon(i, 'd', 'duo')}</i><span>${t}${s.part === k ? '<small>Chưa đủ</small>' : ''}</span><b>${dong(n)}</b>${icon('arrowDown', 'b', 'chev')}</button>${on ? `<p>${d}${src ? `<br>Nguồn: ${src}` : ''}</p>` : ''}</li>`; }).join('')}</ul>
${part ? `<section class="lack22"><h4>Chưa gồm</h4><ul>${s.lack.map(([i, t]) => `<li>${icon(i, 'd', 'duo')}${t}</li>`).join('')}</ul></section>` : ''}</div><div class="foot22"><button type="button" class="btn ${over ? 'primary' : 'tonal'} block edit22">Sửa ngân sách</button></div>`;
};
const trip22 = (o = {}) => { const s = { cost: COST, budget: 5000000, lack: [], open: '', ...o }; C22.push(s); return `<div class="view ui page cost22" data-s="${C22.length - 1}"><div class="root22">${s.load ? `<div class="top21">${bone('52px', 52, 26)}${bone('100%', 52, 26)}</div><div class="roll22" role="status" aria-label="Đang tải chi phí"><div class="sum22">${bone('184px', 184, 92)}</div>${bone('180px', 26)}${bone('100%', 308, 24)}</div>` : cost22(s)}</div>${sysbar}${homebar}</div>`; };
const COSTS = [['', trip22()], ['Mở một khoản', trip22({ open: 'lodging' })], ['Vượt ngân sách', trip22({ budget: 4300000 })], ['Chưa đủ chi phí, chưa chọn số người', trip22({ cost: FARCOST, budget: 12000000, part: 'tickets', one: true, lack: [['ticket', 'Một số vé tham quan chưa có giá'], ['train', 'Chi phí di chuyển liên tỉnh']] })], ['Đang tải', trip22({ load: true })]];
/* SCR-APP-24. Theo Place: openingHours, visitDuration, price, dishes, rating, providerUrl; thiếu thì "chưa xác định", không hiện 0. Giờ, giá, đánh giá là số mẫu.
 * hrs: giờ của T2 đến CN, 0 là đóng cửa, null là chưa rõ. trip có thì là hoạt động trong lịch, không có thì là xem địa điểm */
const same7 = h => Array(7).fill(h), WEEK = ['Thứ Hai', 'Thứ Ba', 'Thứ Tư', 'Thứ Năm', 'Thứ Sáu', 'Thứ Bảy', 'Chủ nhật'];
const P24 = {
  'Hải đăng Vũng Tàu': { ph: 'haidang', ic: 'camera', tag: 'Tham quan, chụp ảnh', hrs: same7('07:00 đến 22:00'), cost: '10.000 đ mỗi người', dur: '1 giờ 30 phút', url: true, say: 'Ngọn hải đăng trên núi Nhỏ, đứng ở chân tháp nhìn được cả thành phố và hai bãi biển.', at: 'Núi Nhỏ, Vũng Tàu' },
  'Bạch Dinh': { ic: 'culture', tag: 'Văn hoá, lịch sử', hrs: [0, ...Array(6).fill('07:30 đến 17:00')], cost: '15.000 đ mỗi người', dur: '1 giờ' },
  'Mũi Nghinh Phong': { ph: 'nhinhaidang', ic: 'landscape', tag: 'Tham quan, thiên nhiên', hrs: null, cost: '', dur: '1 giờ 30 phút' },
  'Quán bánh khọt Sao Biển': { ph: 'banhkhot', ic: 'restaurant', tag: 'Quán ăn', hrs: same7('10:00 đến 14:00, 16:00 đến 21:00'), cost: '80.000 đ mỗi người một bữa', dishes: 'Bánh khọt, bánh xèo', star: ['4,6', '1.285'], url: true }
};
const D24 = [];
const sheet24 = s => {
  const p = P24[s.name] || { ph: s.ph, ic: s.ic || 'landscape', tag: s.tag || 'Tham quan', hrs: same7('07:00 đến 18:00'), cost: s.cost || '', dur: '1 giờ' }, wd = s.trip ? s.trip.wd : 4, h = p.hrs && p.hrs[wd];
  const line = (i, t, v, on, sub = '') => `<li class="${s.week && on ? 'on' : ''}">${on ? `<button type="button" data-week aria-expanded="${!!s.week}">` : '<div>'}<i>${icon(i, 'd', 'duo')}</i><span>${t}<b>${v}</b>${sub}</span>${on ? `${icon('arrowDown', 'b', 'chev')}</button>` : '</div>'}${on && s.week ? `<dl>${p.hrs.map((x, k) => `<div class="${k === wd ? 'now' : ''}"><dt>${WEEK[k]}</dt><dd>${x || 'Đóng cửa'}</dd></div>`).join('')}</dl>` : ''}</li>`;
  return `<div class="dim" data-close></div><div class="sheet low p24" role="dialog" aria-modal="true" aria-label="${s.name}" tabindex="-1"><div class="ph24 ${p.ph ? '' : 'no'}" ${p.ph ? pic(p.ph) : ''}>${p.ph ? '' : icon(p.ic, 'd', 'duo')}</div><div class="x24">${s.soon ? `<button type="button" aria-label="Lưu địa điểm">${icon('bookmark')}</button>` : ''}<button type="button" data-close aria-label="Đóng">${icon('close')}</button></div>
<div class="b24"><h3>${s.name}</h3><p>${p.tag}${p.star ? `<span class="star24">${icon('star', 'f')}${p.star[0]} (${p.star[1]} lượt)</span>` : ''}</p>${s.soon && p.say ? `<p class="say24">${p.say}</p>` : ''}
${s.trip ? `<div class="when24"><span>${s.trip.d}</span><b>${s.trip.t} đến ${s.trip.e}</b></div>` : ''}
<ul>${p.hrs ? line('schedule', s.trip ? 'Hôm đó mở cửa' : 'Hôm nay mở cửa', h || 'Đóng cửa', true) : line('schedule', 'Giờ mở cửa', 'Chưa xác định', false, '<small>Chưa rõ giờ mở cửa, kiểm trước khi đi</small>')}${line('ticket', p.ic === 'restaurant' ? 'Giá bữa ăn, ước tính' : 'Giá vé, ước tính', p.cost || 'Chưa xác định')}${p.dishes ? line('restaurant', 'Món', p.dishes) : line('flag', 'Thời gian tham quan', p.dur || 'Chưa xác định')}${s.soon && p.at ? line('pin', 'Địa chỉ', p.at) : ''}</ul>
${p.url ? `<button type="button" class="btn text out24">Mở trang của nơi này${icon('openInNew')}</button>` : ''}${s.soon ? `<div class="rate24"><b>Bạn đã đến đây chưa?</b><div role="radiogroup" aria-label="Chấm sao">${[1, 2, 3, 4, 5].map(n => `<button type="button" role="radio" aria-checked="${n === s.rate}" data-rate="${n}" aria-label="${n} sao" class="${n <= (s.rate || 0) ? 'on' : ''}">${icon('star', n <= (s.rate || 0) ? 'f' : 'r')}</button>`).join('')}</div></div>` : ''}<p class="src24">Nguồn: dữ liệu địa điểm, cập nhật 20/10/2026</p></div>
${s.pre ? '' : `<div class="f24">${s.trip ? `<button type="button" class="btn primary" data-edit>Sửa</button><button type="button" class="btn tonal" data-hold aria-pressed="${!!s.pin}">${icon('pin', s.pin ? 'f' : 'r')}${s.pin ? 'Đã cố định' : 'Cố định'}</button>` : `<button type="button" class="btn primary" ${s.none ? '' : 'data-edit'}>${s.none ? `Tạo chuyến ở ${s.none === true ? 'Vũng Tàu' : s.none}` : s.swap ? 'Dùng nơi này' : 'Thêm vào lịch'}</button>`}</div>`}</div>${s.note ? `<div class="snackbar snack24" role="status"><span>${s.note}</span></div>` : ''}`;
};
const open24 = s => { D24.push(s); return `<div class="o24" data-p="${D24.length - 1}">${sheet24(s)}</div>`; };
const when = (d, n) => ({ d: DAY20[d].d, wd: 4 + d, t: DAY20[d].a[n][0], e: DAY20[d].a[n][1] });
const PLACES24 = [
  ['', trip20({ over: open24({ name: 'Hải đăng Vũng Tàu', trip: when(0, 0) }) })],
  ['Xem giờ cả tuần', trip20({ over: open24({ name: 'Bạch Dinh', trip: when(0, 1), week: true }) })],
  ['Chưa rõ giờ và giá', trip20({ over: open24({ name: 'Mũi Nghinh Phong', trip: when(0, 2) }) })],
  ['Đã cố định', trip20({ over: open24({ name: 'Hải đăng Vũng Tàu', trip: when(0, 0), pin: true, note: 'Đã cố định. Tạo lại lịch vẫn giữ nguyên.' }) })],
  ['Xem một quán ăn', trip20({ over: open24({ name: 'Quán bánh khọt Sao Biển' }) })],
  ['Chưa có chuyến đi', explore({ sheet: open24({ name: 'Hải đăng Vũng Tàu', none: true }) })],
  ['Khi có lưu, chấm sao, mô tả', trip20({ over: open24({ name: 'Hải đăng Vũng Tàu', trip: when(0, 0), soon: true, rate: 4 }) })]
];
/* SCR-APP-25. Giờ đổi từng 15 phút; đổi giờ bắt đầu thì giờ kết thúc dời theo để giữ nguyên thời lượng. long null là nơi chưa có thời lượng, phải chọn.
 * Cảnh báo chỉ để biết, vẫn lưu được */
const toMin = t => +t.slice(0, 2) * 60 + +t.slice(3), toHm = n => `${String(Math.floor(n / 60)).padStart(2, '0')}:${String(n % 60).padStart(2, '0')}`;
const LONG = [30, 60, 90, 120, 180];
const clash25 = s => {
  const a = s.from, b = a + (s.long || 0), hit = s.days[s.at].a.find(x => x[2] !== s.name && a < toMin(x[1]) && b > toMin(x[0])), p = P24[s.name], h = p ? p.hrs && p.hrs[4 + s.at] : '07:00 đến 18:00';
  if (hit) return ['over', hit[2], `Trùng giờ với ${hit[2]} (${hit[0]} đến ${hit[1]}).`];
  if (p && !p.hrs) return ['ask', '', 'Chưa rõ giờ mở cửa, kiểm trước khi đi.'];
  if (h === 0) return ['shut', '', `${WEEK[4 + s.at]} nơi này đóng cửa.`];
  if (h && !h.split(', ').some(r => a >= toMin(r.slice(0, 5)) && b <= toMin(r.slice(-5)))) return ['shut', '', `Ngoài giờ mở cửa. Nơi này mở ${h}.`];
  return null;
};
const E25 = [];
const sheet25 = s => {
  const p = P24[s.name] || {}, ph = p.ph || s.ph, w = s.long ? clash25(s) : null;
  const tile = (k, t, v, lo, hi) => `<div class="t25"><span>${t}</span><div><button type="button" data-t="${k}" data-by="-15" aria-label="${t} sớm hơn 15 phút" ${lo ? 'disabled' : ''}>${icon('remove', 'b')}</button><output aria-live="polite">${v}</output><button type="button" data-t="${k}" data-by="15" aria-label="${t} muộn hơn 15 phút" ${hi ? 'disabled' : ''}>${icon('add', 'b')}</button></div></div>`;
  return `<div class="dim" data-close></div><div class="sheet low e25" role="dialog" aria-modal="true" aria-label="${s.add ? 'Thêm vào lịch' : 'Sửa hoạt động'}" tabindex="-1"><div class="who25"><span class="th ${ph ? '' : 'no'}" ${ph ? pic(ph) : ''}>${ph ? '' : icon(p.ic || s.ic || 'landscape', 'd', 'duo')}</span><span><b>${s.name}</b>${s.add ? '' : '<button type="button" class="btn text" data-swap>Đổi nơi khác</button>'}</span><button type="button" class="c" data-close aria-label="Đóng">${icon('close')}</button></div>
<h4>Ngày nào?</h4><div class="days20" role="radiogroup" aria-label="Ngày">${s.days.map((x, k) => `<button type="button" role="radio" data-d="${k}" aria-checked="${k === s.at}" aria-selected="${k === s.at}">Ngày ${k + 1}<b>${x.d}</b></button>`).join('')}</div>
${s.ask ? `<h4>Ở đây bao lâu?</h4><div class="long25" role="radiogroup" aria-label="Ở đây bao lâu">${LONG.map(n => `<button type="button" role="radio" data-long="${n}" aria-checked="${n === s.long}">${hm(n)}</button>`).join('')}</div>` : ''}
<h4>Mấy giờ?</h4>${tile('from', 'Bắt đầu', toHm(s.from), s.from <= 300, s.from + (s.long || 0) >= 1425)}${s.ask ? '' : tile('to', 'Kết thúc', toHm(s.from + s.long), s.long <= 15, s.from + s.long >= 1425)}
<p class="note25 ${w || s.miss ? 'warn' : ''}" role="status">${s.miss ? `${icon('warning', 'f')}<span>Chọn bạn muốn ở đây bao lâu.</span>` : w ? `${icon('warning', 'f')}<span>${w[2]} Vẫn lưu được.</span>` : s.long ? `<span>${s.ask ? `Kết thúc lúc ${toHm(s.from + s.long)}` : `Ở đây ${hm(s.long)}`}</span>` : ''}</p>
${s.add ? '' : `<label class="pin25"><span><b>Cố định hoạt động này</b>Tạo lại lịch vẫn giữ nguyên</span><input type="checkbox" class="switch" role="switch" ${s.pin ? 'checked' : ''}></label>`}
<div class="f25"><button type="button" class="btn primary block" data-save>${s.add ? 'Thêm vào lịch' : 'Lưu'}</button>${s.add ? '' : '<button type="button" class="btn text block red25" data-del>Xoá khỏi lịch</button>'}</div></div>`;
};
const hm = n => [n >= 60 && `${Math.floor(n / 60)} giờ`, n % 60 && `${n % 60} phút`].filter(Boolean).join(' ');
const open25 = o => { const s = { days: DAY20, at: 0, from: 510, long: 90, name: 'Hải đăng Vũng Tàu', ...o }; E25.push(s); return `<div class="o24 o25" data-e="${E25.length - 1}">${sheet25(s)}</div>`; };
const EDITS = [
  ['', trip20({ over: open25() })],
  ['Trùng giờ', trip20({ over: open25({ long: 135 }) })],
  ['Ngoài giờ mở cửa', trip20({ over: open25({ name: 'Bạch Dinh', from: 1020, long: 60 }) })],
  ['Thêm nơi chưa rõ cần bao lâu', trip20({ at: 2, over: open25({ name: 'Đồi Con Heo', ic: 'camera', add: true, ask: true, long: null, at: 2, from: 840 }) })],
  ['Vừa xoá', trip20({ days: [{ ...DAY20[0], a: DAY20[0].a.slice(1), g: DAY20[0].g.slice(1) }, DAY20[1], DAY20[2]], snack: 'Đã xoá Hải đăng Vũng Tàu', undo: true })],
  ['Vừa lưu, đang tính lại đường đi', trip20({ days: [{ ...DAY20[0], a: [['09:00', '10:15', ...DAY20[0].a[0].slice(2)], ...DAY20[0].a.slice(1)], g: ['calc', 'calc'] }, DAY20[1], DAY20[2]], snack: 'Đã lưu' })]
];
/* SCR-APP-26. Chỉ địa điểm của các điểm đến trong chuyến, theo thứ tự máy chủ trả về. Tên, giá là mẫu. Mỗi nơi: tên · a tham quan, d ăn uống, h nơi ở · loại · giá · ảnh · icon */
const PICK = {
  vungtau: ['Vũng Tàu', [['Hải đăng Vũng Tàu', 'a', 'Chụp ảnh', '10.000 đ mỗi người', 'haidang', 'camera'], ['Tượng Chúa Kitô Vua', 'a', 'Văn hoá, lịch sử', '', 'tuongchua', 'culture'], ['Bãi Sau', 'a', 'Biển', '', 'baisau', 'beach'], ['Hòn Bà', 'a', 'Thiên nhiên', '', 'honba', 'nature'], ['Quán bánh khọt Sao Biển', 'd', 'Quán ăn', '80.000 đ mỗi người', 'banhkhot', 'restaurant'], ['Công viên Bãi Trước', 'a', 'Tham quan', '', 'vungtau', 'landscape'], ['Bạch Dinh', 'a', 'Văn hoá, lịch sử', '15.000 đ mỗi người', '', 'culture'], ['Hồ Mây Park', 'a', 'Vui chơi', '500.000 đ mỗi người', '', 'fun'], ['Bãi Dứa', 'a', 'Biển', '', '', 'beach'], ['Bếp Nhà Xưa', 'd', 'Quán ăn', '120.000 đ mỗi người', '', 'restaurant'], ['Khách sạn Sóng Xanh', 'h', 'Nơi ở', '600.000 đ một phòng mỗi đêm', '', 'hotel'], ['Căn hộ Gió Khơi', 'h', 'Nơi ở', '450.000 đ một phòng mỗi đêm', '', 'hotel']], ['Bảo tàng Vũ khí cổ', 'Đồi Con Heo']],
  hue: ['Huế', [['Đại Nội Huế', 'a', 'Văn hoá, lịch sử', '', 'hue', 'culture'], ['Chùa Thiên Mụ', 'a', 'Văn hoá, lịch sử', '', '', 'culture']], []],
  danang: ['Đà Nẵng', [['Biển Mỹ Khê', 'a', 'Biển', '', 'mykhe', 'beach'], ['Bảo tàng Điêu khắc Chăm', 'a', 'Văn hoá, lịch sử', '60.000 đ mỗi người', 'cham', 'culture'], ['Bán đảo Sơn Trà', 'a', 'Thiên nhiên', '', 'sontra', 'nature'], ['Quán mì Quảng Bếp Nhà', 'd', 'Quán ăn', '50.000 đ mỗi người', 'miquang', 'restaurant'], ['Cầu Rồng', 'a', 'Tham quan', '', 'danang', 'landscape']], []],
  hoian: ['Hội An', [['Phố cổ Hội An', 'a', 'Văn hoá, lịch sử', '', 'hoianst', 'culture'], ['Chùa Cầu', 'a', 'Văn hoá, lịch sử', '', 'hoian', 'culture']], []]
};
const bare26 = t => t.normalize('NFD').replace(/[\u0300-\u036f]/g, '').replace(/đ/gi, 'd').toLowerCase();
const row26 = (s, [n, , g, c, p, i]) => { const d = s.days.findIndex(x => x.a.some(a => a[2] === n)); return `<li><button type="button" data-pick="${n}"><span class="th ${p ? '' : 'no'}" ${p ? pic(p) : ''}>${p ? '' : icon(i, 'd', 'duo')}</span><span class="tx"><b>${n}</b>${g}, ${c || 'giá chưa xác định'}${d >= 0 ? `<em>Đã có ở ngày ${d + 1}</em>` : ''}</span>${icon('arrowRight', 'b')}</button></li>`; };
const list26 = s => {
  const [, l, loose] = PICK[s.at], q = bare26(s.q.trim()), on = q.length >= 2, hit = l.filter(x => x[0] !== s.swap?.name && (!s.f || x[1] === s.f) && (!on || bare26(x[0] + ' ' + x[2]).includes(q)));
  if (!hit.length) return `<div class="none20">${mascot('think')}<b>Không thấy “${s.q.replace(/[<>&"]/g, '')}”</b><p>Thử tên khác, hoặc bỏ bớt chữ.</p></div>`;
  return `${!on && !s.f && loose.length && !s.swap ? `<h4>Gợi ý chưa xếp giờ</h4><ul>${LOOSE20.map(([n, g, why]) => `<li><button type="button" data-pick="${n}" data-loose><span class="th no">${icon('star', 'd', 'duo')}</span><span class="tx"><b>${n}</b>${g}, ${why.toLowerCase()}</span>${icon('arrowRight', 'b')}</button></li>`).join('')}</ul><h4>Các nơi ở ${PICK[s.at][0]}</h4>` : ''}<ul>${hit.map(x => row26(s, x)).join('')}</ul>`;
};
const page26 = s => `<div class="pk26" role="dialog" aria-modal="true" aria-label="${s.swap ? 'Đổi nơi khác' : 'Chọn địa điểm'}"><div class="top26"><button type="button" class="c" data-shut26 aria-label="Quay lại">${icon('back')}</button><label>${icon('search')}<input type="text" autocomplete="off" enterkeyhint="search" aria-label="Tìm địa điểm" placeholder="Tìm ở ${PICK[s.at][0]}" value="${s.q.replace(/"/g, '')}"></label></div>
${s.many ? `<div class="chips26" role="radiogroup" aria-label="Điểm đến">${s.many.map(k => `<button type="button" role="radio" data-at="${k}" aria-checked="${k === s.at}" class="sun">${PICK[k][0]}</button>`).join('')}</div>` : ''}<div class="chips26" role="radiogroup" aria-label="Loại địa điểm">${[['', 'Tất cả'], ['a', 'Tham quan'], ['d', 'Ăn uống'], ['h', 'Nơi ở']].map(([k, t]) => `<button type="button" role="radio" data-f="${k}" aria-checked="${k === s.f}">${t}</button>`).join('')}</div>
<div class="list26">${s.swap ? `<p class="swap26">Đổi <b>${s.swap.name}</b> sang nơi khác, giữ nguyên ngày giờ.</p>` : ''}<div class="hits26" aria-live="polite">${s.load ? Array.from({ length: 6 }, () => `<div class="bone26">${bone('72px', 72, 18)}<div>${bone('70%', 20)}${bone('45%', 16)}</div></div>`).join('') : list26(s)}</div></div></div>`;
const K26 = [];
const open26 = (o = {}) => { const s = { at: 'vungtau', f: '', q: '', days: DAY20, ...o }; K26.push(s); return `<div class="o26" data-k="${K26.length - 1}">${page26(s)}</div>`; };
const PICKS = [
  ['', trip20({ over: open26() })],
  ['Đang gõ tìm', trip20({ over: open26({ q: 'bai' }) })],
  ['Không tìm thấy', trip20({ over: open26({ q: 'thuỷ cung' }) })],
  ['Chuyến đi nhiều nơi', trip20({ at: 2, days: MANY, name: 'Huế, Đà Nẵng, Hội An', sub: 'T6, 18/12 đến T3, 22/12, 2 người', img: 'danang', over: open26({ at: 'danang', many: ['hue', 'danang', 'hoian'], days: MANY }) })],
  ['Đổi nơi khác', trip20({ over: open26({ swap: { name: 'Hải đăng Vũng Tàu' } }) })],
  ['Đang tải', trip20({ over: open26({ load: true }) })]
];
/* SCR-APP-27. Theo Leg: transportMode, duration, distance, cost; thiếu thì "Chưa xác định". Dư hay thiếu giờ app tự tính từ giờ hai hoạt động. Chi phí là số mẫu, 15.000 đ một km */
const RIDE = { car: 'Taxi, xe công nghệ', walk: 'Đi bộ', moto: 'Xe máy', train: 'Tàu hoả', plane: 'Máy bay', bus: 'Xe khách' };
const mins = t => { const m = t.match(/(?:(\d+) giờ)? ?(?:(\d+) phút)?/); return (+m[1] || 0) * 60 + (+m[2] || 0); };
const L27 = [];
const sheet27 = s => {
  const g = s.pick ? s.picks[s.pick] : s.g, need = g ? mins(g[1]) : 0, room = s.out && s.arr ? toMin(s.arr) - toMin(s.out) : 0, short = g && room && need > room, km = g && parseFloat(g[2].replace(',', '.')) * (/ m$/.test(g[2]) ? .001 : 1);
  return `<div class="dim" data-close></div><div class="sheet low g27" role="dialog" aria-modal="true" aria-label="Từ ${s.a} đến ${s.b}" tabindex="-1"><button type="button" class="c" data-close aria-label="Đóng">${icon('close')}</button>
<ol class="trip27"><li><i></i><span>${s.out ? `Rời lúc ${s.out}` : 'Từ'}<b>${s.a}</b></span></li><li class="mid27"><i>${icon(g ? g[0] : 'car', 'd', 'duo')}</i><span><b>${g ? g[1] : 'Chưa xác định'}</b>${g ? `${g[2] ? `${g[2]}, ` : ''}ước tính` : 'Chưa có thời gian và quãng đường'}</span></li><li><i></i><span>${s.arr ? `Bắt đầu lúc ${s.arr}` : 'Đến'}<b>${s.b}</b></span></li></ol>
${g && room ? `<p class="ok27 ${short ? 'warn' : ''}">${icon(short ? 'warning' : 'check', short ? 'f' : 'b')}<span>${short ? `Chỉ có ${hm(room)} giữa hai nơi, cần ${hm(need)}. Nên dời giờ một nơi.` : `Kịp giờ, dư ${hm(room - need) || '0 phút'}`}</span></p>` : ''}
${s.picks ? `<h4>Đi bằng gì?</h4><div class="by27" role="radiogroup" aria-label="Đi bằng gì">${Object.entries(s.picks).map(([k, x]) => `<button type="button" role="radio" data-ride="${k}" aria-checked="${k === s.pick}"><i>${icon(k, 'd', 'duo')}</i>${k === 'car' ? 'Ô tô' : RIDE[k]}<b>${x[1]}</b></button>`).join('')}</div>` : `<ul><li><i>${icon(g ? g[0] : 'car', 'd', 'duo')}</i><span>Đi bằng<b>${s.by === '' || !g && !s.by ? 'Chưa xác định' : s.by || RIDE[g[0]]}</b></span></li><li><i>${icon('wallet', 'd', 'duo')}</i><span>${s.far ? 'Chi phí' : 'Chi phí cho cả nhóm, ước tính'}<b>${s.far ? 'Chưa gồm chi phí di chuyển liên tỉnh' : !g ? 'Chưa xác định' : g[0] === 'walk' ? 'Không tốn tiền' : dong(Math.round(km * 15) * 1000)}</b></span></li></ul>`}
${s.picks ? `<div class="f27"><button type="button" class="btn primary block" data-close>Xong</button></div>` : `<button type="button" class="fold20 go27"><span><b>${s.far && !g ? 'Chọn phương tiện' : 'Đổi phương tiện của chuyến'}</b>Áp dụng khi tạo lại lịch trình</span>${icon('arrowRight', 'b')}</button><p class="src24">Nguồn: ${s.far ? 'bảng chặng liên tỉnh' : 'dịch vụ tuyến đường'}</p>`}</div>`;
};
const open27 = s => { L27.push(s); return `<div class="o24 o27" data-l="${L27.length - 1}">${sheet27(s)}</div>`; };
const A27 = { a: 'Hải đăng Vũng Tàu', b: 'Bạch Dinh', out: '10:00', arr: '10:30', g: DAY20[0].g[0] };
const LEGS27 = [
  ['', trip20({ over: open27(A27) })],
  ['Không kịp giờ', trip20({ over: open27({ ...A27, a: 'Bạch Dinh', b: 'Mũi Nghinh Phong', out: '11:30', arr: '11:40', g: DAY20[0].g[1] }) })],
  ['Chưa có thời gian đi lại', trip20({ at: 2, days: MANY, name: 'Huế, Đà Nẵng, Hội An', sub: 'T6, 18/12 đến T3, 22/12, 2 người', img: 'danang', over: open27({ a: 'Bảo tàng Điêu khắc Chăm', b: 'Biển Mỹ Khê', out: '16:30', arr: '17:00', g: null }) })],
  ['Sang thành phố khác', trip20({ at: 2, days: MANY, name: 'Huế, Đà Nẵng, Hội An', sub: 'T6, 18/12 đến T3, 22/12, 2 người', img: 'danang', over: open27({ a: 'Huế', b: 'Đà Nẵng', g: ['train', '2 giờ 30 phút', ''], far: true }) })],
  ['Chưa chọn phương tiện liên tỉnh', trip20({ at: 2, days: MANY, name: 'Huế, Đà Nẵng, Hội An', sub: 'T6, 18/12 đến T3, 22/12, 2 người', img: 'danang', over: open27({ a: 'Huế', b: 'Đà Nẵng', g: null, by: '', far: true }) })],
  ['Khi đổi được phương tiện từng chặng', trip20({ over: open27({ ...A27, pick: 'car', picks: { walk: ['walk', '42 phút', '3 km'], moto: ['moto', '10 phút', '3,2 km'], car: ['car', '12 phút', '3,2 km'] } }) })]
];
/* SCR-APP-28. Sửa từng mục của chuyến đã có lịch. Đổi ngày hoặc nơi đến thì lịch lệch (itineraryMismatch), app hỏi tạo lại; chỉ đổi số người, ngân sách thì tính lại chi phí, không hỏi */
const dm28 = d => `${['CN', 'T2', 'T3', 'T4', 'T5', 'T6', 'T7'][d.getDay()]}, ${String(d.getDate()).padStart(2, '0')}/${String(d.getMonth() + 1).padStart(2, '0')}`;
const OLD28 = { d: 'vungtau', a: new Date(2026, 11, 18), b: new Date(2026, 11, 20), n: 2, m: 5000000 };
const len28 = s => Math.round((s.b - s.a) / 864e5) + 1;
const diff28 = s => { const o = s.old, r = []; if (s.d !== o.d) r.push(['Nơi đến', Places.NAME[o.d], Places.NAME[s.d], 1]); if (+s.a !== +o.a) r.push(['Ngày đi', dm28(o.a), dm28(s.a), 1]); if (+s.b !== +o.b) r.push(['Ngày về', dm28(o.b), dm28(s.b), 1]); if (s.n !== o.n) r.push(['Số người', `${o.n} người`, `${s.n} người`]); if (s.m !== o.m) r.push(['Ngân sách', dong(o.m), dong(s.m)]); return r; };
const S28 = [];
const ask28 = s => { const r = diff28(s), days = len28(s) !== len28(s.old); return `<div class="dim" data-go="stay"></div><div class="sheet low a28" role="dialog" aria-modal="true" aria-label="Tạo lại lịch trình" tabindex="-1">${mascot(s.busy ? 'think' : 'hi')}<h3>${s.busy ? 'Dừng lượt xếp lịch đang chạy?' : 'Tạo lại lịch cho khớp nhé?'}</h3><p>${s.busy ? 'AI đang xếp lịch theo thông tin cũ. Lưu thì lượt này dừng, bạn tạo lại theo thông tin mới.' : days ? `Lịch hiện tại có ${len28(s.old)} ngày, chuyến mới có ${len28(s)} ngày.` : 'Lịch hiện tại không còn khớp với chuyến đi.'}</p>
<ul>${r.map(([t, a, b]) => `<li><span>${t}</span><div><s>${a}</s>${icon('arrowRight', 'b')}<b>${b}</b></div></li>`).join('')}</ul>${s.busy ? '' : `<p class="keep28">${icon('check', 'b')}<span>Hoạt động cố định hoặc đã sửa tay vẫn được giữ. Lịch cũ còn tới khi bạn chọn lịch mới.</span></p>`}
<button type="button" class="btn primary block" data-go="new">${s.busy ? 'Lưu và tạo lại' : 'Tạo lại lịch trình'}</button><button type="button" class="btn text block" data-go="${s.busy ? 'stay' : 'keep'}">${s.busy ? 'Quay lại' : 'Giữ lịch hiện tại'}</button></div>`; };
const few28 = s => `<div class="dim" data-go="shut"></div><div class="sheet low f28" role="dialog" aria-modal="true" aria-label="Số người, ngân sách" tabindex="-1"><h3>Mấy người, chi bao nhiêu?</h3><div class="t25"><span>Số người</span><div><button type="button" data-n="-1" aria-label="Bớt một người" ${s.n < 2 ? 'disabled' : ''}>${icon('remove', 'b')}</button><output aria-live="polite">${s.n}</output><button type="button" data-n="1" aria-label="Thêm một người" ${s.n > 19 ? 'disabled' : ''}>${icon('add', 'b')}</button></div></div><label class="m28"><span>Ngân sách cả chuyến</span><div><input inputmode="numeric" autocomplete="off" value="${s.m ? dong(s.m).slice(0, -2) : ''}" placeholder="Nhập số tiền"><em>đ</em></div></label><button type="button" class="btn primary block" data-go="shut">Xong</button></div>`;
const page28 = s => {
  const ch = diff28(s).map(x => x[0]), has = (...k) => ch.some(x => k.includes(x)), o = s.old;
  const row = (k, i, t, v, was) => `<button type="button" class="${was ? 'fix' : ''}" data-row="${k}"><i>${icon(i, 'd', 'duo')}</i><span>${t}<b>${v}</b>${was ? `<s>${was}</s>` : ''}</span><em>Đổi</em></button>`;
  return `<div class="h28" ${Places.PIC[s.d] ? pic(s.d) : ''}><button type="button" class="c" aria-label="Quay lại">${icon('back')}</button><h3>Đổi thông tin chuyến đi</h3></div><div class="b28"><div class="rows">${row('d', 'pin', 'Nơi đến', Places.NAME[s.d], has('Nơi đến') && Places.NAME[o.d])}${row('t', 'calendar', `Ngày đi, ngày về`, `${dm28(s.a)} đến ${dm28(s.b)}`, has('Ngày đi', 'Ngày về') && `${dm28(o.a)} đến ${dm28(o.b)}`)}${row('n', 'wallet', 'Số người, ngân sách', `${s.n} người, ${dong(s.m)}`, has('Số người', 'Ngân sách') && `${o.n} người, ${dong(o.m)}`)}${row('l', 'star', 'Sở thích, giờ giấc, đi lại', 'Biển, Ẩm thực')}</div><p>${has('Nơi đến', 'Ngày đi', 'Ngày về') ? 'Lưu xong, app sẽ hỏi bạn có tạo lại lịch không.' : has('Số người', 'Ngân sách') ? 'Lưu xong, app tính lại chi phí, lịch không đổi.' : 'Chạm vào mục muốn đổi.'}</p></div>
<div class="foot19"><button type="button" class="btn primary block" data-go="save">Lưu</button></div>${s.ask ? ask28(s) : ''}${s.few ? few28(s) : ''}${s.where ? Places.overlay(s.d) : ''}${s.said ? `<div class="snackbar snack20" role="status"><span>${s.said}</span></div>` : ''}`;
};
const trip28 = (o = {}) => { const s = { ...OLD28, old: OLD28, ...o }; S28.push(s); return `<div class="view ui page ed28" data-s="${S28.length - 1}"><div class="root28">${page28(s)}</div><div class="cal28" hidden></div>${sysbar}${homebar}</div>`; };
const later = { b: new Date(2026, 11, 22) };
const CHANGE = [
  ['', trip28()],
  ['Đã đổi ngày về', trip28(later)],
  ['Hỏi tạo lại lịch', trip28({ ...later, ask: true })],
  ['Đổi sang nơi khác', trip28({ d: 'dalat', ask: true })],
  ['Sửa số người, ngân sách', trip28({ n: 3, m: 7000000, few: true })],
  ['Chỉ đổi số người, ngân sách', trip20({ sub: 'T6, 18/12 đến CN, 20/12, 3 người', snack: 'Đã tính lại chi phí' })],
  ['AI đang xếp lịch dở', trip28({ ...later, ask: true, busy: true })]
];
/* SCR-APP-30. API chỉ nhận một ô lý do, không bắt buộc, tối đa 1.000 ký tự: app ghép các mục đã chọn với phần viết thêm. Độ dài tính trên cả câu đã ghép */
const WHY30 = [['schedule', 'Có nơi đã đóng cửa'], ['calendar', 'Lịch quá dày'], ['wallet', 'Giờ hoặc giá sai']], MAX30 = 1000;
const text30 = s => [...s.on.map(k => WHY30[k][1]), s.t.trim()].filter(Boolean).join('. ');
const R30 = [];
const sheet30 = s => { const n = text30(s).length, long = n > MAX30; return `<div class="dim" data-go30="shut"></div><div class="sheet low r30" role="dialog" aria-modal="true" aria-label="Báo lịch không phù hợp" tabindex="-1"><button type="button" class="c" data-go30="shut" aria-label="Đóng">${icon('close')}</button><h3>Có gì chưa ổn?</h3><p>Bỏ trống cũng gửi được.</p>
<div class="why30" role="group" aria-label="Lý do">${WHY30.map(([i, t], k) => `<button type="button" data-why="${k}" aria-pressed="${s.on.includes(k)}"><i>${icon(i, 'd', 'duo')}</i><span>${t}</span><u>${s.on.includes(k) ? icon('check', 'b') : ''}</u></button>`).join('')}</div>
<label class="txt30 ${long ? 'bad' : ''}"><span>Viết thêm</span><textarea rows="3" placeholder="Vd nơi này đang sửa chữa">${s.t.replace(/</g, '&lt;')}</textarea></label><p class="n30 ${long ? 'bad' : ''}" role="status">${long ? `Dài quá ${n - MAX30} ký tự, bạn rút gọn giúp nhé.` : s.t ? `${n} trên 1.000 ký tự` : ''}</p>
<div class="f30"><button type="button" class="btn primary block" data-go30="send">${s.busy ? 'Đang gửi…' : 'Gửi'}</button></div></div>`; };
const open30 = (o = {}) => { const s = { on: [], t: '', ...o }; R30.push(s); return `<div class="o24 o30" data-r="${R30.length - 1}">${sheet30(s)}</div>`; };
const note30 = t => `<div class="snackbar snack30" role="status"><span>${t}</span></div>`;
const REPORT = [
  ['', compare({ over: open30() })],
  ['Đã chọn và viết thêm', compare({ over: open30({ on: [0], t: 'Bạch Dinh đang sửa chữa, không vào được.' }) })],
  ['Viết quá dài', compare({ over: open30({ t: 'Bạch Dinh đang sửa chữa, không vào được. '.repeat(25) }) })],
  ['Đã gửi', compare({ over: note30('Cảm ơn bạn. Chúng tôi sẽ xem lại.') })],
  ['Đã báo lịch này rồi', compare({ over: note30('Bạn đã báo lịch này rồi.') })]
];
/* SCR-APP-29. Vẽ trước theo FR-ATP2-73, backend chưa có. Chi phí lấy từ COST (SCR-APP-22), thời gian đi lại cộng từ DAY20, nên khớp các màn khác.
 * Rẻ hơn: đổi nơi ở từ 600.000 sang 450.000 đ một đêm, 2 đêm, cộng 10% dự phòng. Gần hơn: dời Bãi Dứa từ ngày 2 sang ngày 1 */
const NEAR29 = [{ ...DAY20[0], a: [DAY20[0].a[1], ['08:30', '10:00', ...DAY20[0].a[0].slice(2)], ['14:00', '15:15', ...DAY20[1].a[0].slice(2)], DAY20[0].a[2]].sort((x, y) => x[0] < y[0] ? -1 : 1), g: [['car', '12 phút', '3,2 km'], ['car', '10 phút', '2,9 km'], ['walk', '5 phút', '400 m']] }, { ...DAY20[1], a: DAY20[1].a.slice(1), g: DAY20[1].g.slice(1) }, DAY20[2]];
const road29 = d => hm(d.flatMap(x => x.g).reduce((t, g) => t + mins(g[1]), 0));
const BEST29 = {
  cheap: { ic: 'wallet', name: 'Rẻ hơn', sub: 'Tổng chi phí thấp hơn', busy: 'AI đang tìm lịch rẻ hơn', win: `Rẻ hơn ${dong(330000)}`, cost: [4600000, 4270000], road: [road29(DAY20), road29(DAY20)], change: [['hotel', 'Nơi ở', 'Khách sạn Sóng Xanh', 'Căn hộ Gió Khơi']], days: DAY20 },
  near: { ic: 'car', name: 'Gần hơn', sub: 'Ít thời gian đi lại hơn', busy: 'AI đang tìm lịch gần hơn', win: `Bớt ${mins(road29(DAY20)) - mins(road29(NEAR29))} phút đi lại`, cost: [4600000, 4600000], road: [road29(DAY20), road29(NEAR29)], change: [['beach', 'Bãi Dứa', 'Ngày 2', 'Ngày 1']], days: NEAR29 }
};
const O29 = [];
const sheet29 = s => {
  const p = BEST29[s.k], other = s.k === 'cheap' ? 'near' : 'cheap', shut = `<button type="button" class="c" data-o="shut" aria-label="Đóng">${icon('close')}</button>`;
  const row = (i, t, [a, b], f = x => x) => `<li><i>${icon(i, 'd', 'duo')}</i><span>${t}${a === b ? `<b>${f(b)}</b><small>Không đổi</small>` : `<b>${f(b)}</b><s>${f(a)}</s>`}</span></li>`;
  const body = {
    ask: () => `${shut}<h3>Bạn muốn lịch thế nào?</h3><div class="pick29">${Object.entries(BEST29).map(([k, x]) => `<button type="button" data-o="go" data-v="${k}"><i>${icon(x.ic, 'd', 'duo')}</i><span><b>${x.name}</b>${x.sub}</span>${icon('arrowRight', 'b')}</button>`).join('')}</div><p class="keep28">${icon('check', 'b')}<span>Hoạt động cố định vẫn giữ nguyên. Lịch này không đổi tới khi bạn chọn lịch mới.</span></p>`,
    busy: () => `<div class="big29" role="status">${mascot('think')}<h3>${p.busy}</h3><p>Thường mất dưới một phút. Đóng lại thì AI vẫn tìm tiếp.</p></div><button type="button" class="btn tonal block" data-o="shut">Đóng</button>`,
    done: () => `${shut}<div class="big29">${mascot('happy')}<h3>${p.win}</h3></div><ul class="cmp29">${row('wallet', 'Chi phí, ước tính', p.cost, dong)}${row('car', 'Thời gian đi lại', p.road)}</ul><h4>1 chỗ thay đổi</h4><ul class="chg29">${p.change.map(([i, t, a, b]) => `<li><i>${icon(i, 'd', 'duo')}</i><span>${t}<div><s>${a}</s>${icon('arrowRight', 'b')}<b>${b}</b></div></span></li>`).join('')}</ul><button type="button" class="btn primary block" data-o="use">Dùng lịch mới</button><button type="button" class="btn text block" data-o="shut">Giữ lịch hiện tại</button>`,
    best: () => `<div class="big29">${mascot('happy')}<h3>Lịch của bạn đã ${s.k === 'cheap' ? 'rẻ' : 'gọn'} nhất</h3><p>AI không tìm được lịch nào ${p.name.toLowerCase()}.</p></div><button type="button" class="btn primary block" data-o="shut">Đã hiểu</button><button type="button" class="btn text block" data-o="go" data-v="${other}">Tìm lịch ${BEST29[other].name.toLowerCase()}</button>`,
    fail: () => `<div class="big29">${mascot('oops')}<h3>Chưa tìm được lịch mới</h3><p>AI đang gặp lỗi. Lịch của bạn không đổi.</p></div><button type="button" class="btn primary block" data-o="go" data-v="${s.k}">Thử lại</button><button type="button" class="btn text block" data-o="shut">Để sau</button>`
  }[s.at]();
  return `<div class="dim" data-o="shut"></div><div class="sheet low s29 ${s.at}" role="dialog" aria-modal="true" aria-label="Tối ưu lịch trình" tabindex="-1">${body}</div>`;
};
const open29 = (at = 'ask', k = 'cheap') => { O29.push({ at, k }); return `<div class="o24 o29" data-q="${O29.length - 1}">${sheet29(O29[O29.length - 1])}</div>`; };
const TUNE = [
  ['', trip20({ over: open29() })],
  ['AI đang tìm', trip20({ over: open29('busy') })],
  ['Có lịch rẻ hơn', trip20({ over: open29('done') })],
  ['Có lịch gần hơn', trip20({ over: open29('done', 'near') })],
  ['Lịch đã gọn nhất', trip20({ over: open29('best', 'near') })],
  ['Chưa tìm được', trip20({ over: open29('fail') })],
  ['Đã dùng lịch mới', trip20({ days: NEAR29, snack: 'Đã dùng lịch mới' })],
  ['Đóng tấm rồi AI mới tìm xong', trip20({ tip: 'cheap' })]
];
const N31 = [];
const sheet31 = s => { const c = SWAP31[s.k]; return `<div class="dim" data-w31="shut"></div><div class="sheet low s31" role="dialog" aria-modal="true" aria-label="${c.title}" tabindex="-1">${c.gone ? `<button type="button" class="c" data-w31="shut" aria-label="Đóng">${icon('close')}</button>` : ''}<div class="hd31 ${c.gone ? 'amber' : ''}"><i>${c.gone ? icon('warning', 'f') : icon(c.ic, 'd', 'duo')}</i><h3>${c.title}</h3><p>${c.say}${s.none ? '' : ` ${c.ask}`}</p></div>
${s.load ? `<div role="status" aria-label="Đang tìm nơi thay">${Array.from({ length: 3 }, () => `<div class="bone26">${bone('72px', 72, 18)}<div>${bone('70%', 20)}${bone('45%', 16)}</div></div>`).join('')}</div>` : s.none ? `<div class="no31">${c.none}.${c.gone ? '' : ' Lịch của bạn không đổi.'}</div>` : `<ul>${c.list.map(([n, g, m, r, p, i], k) => `<li><span class="th ${p ? '' : 'no'}" ${p ? pic(p) : ''}>${p ? '' : icon(i, 'd', 'duo')}</span><span class="tx"><b>${n}</b>${m === '+0 đ' ? 'Giá như cũ' : `${m} mỗi người`}<br>Đi ${r}</span><button type="button" class="btn tonal" data-w31="use" data-v="${k}" aria-label="Thay bằng ${n}">Thay</button></li>`).join('')}</ul>`}
${c.gone ? `<div class="two31"><button type="button" class="btn tonal" data-w31="edit">Tự sửa</button><button type="button" class="btn text red25" data-w31="del">Xoá khỏi lịch</button></div>` : `<button type="button" class="btn ${s.none ? 'primary' : 'text'} block" data-w31="shut">${s.none ? 'Đã hiểu' : 'Giữ lịch hiện tại'}</button>`}${c.src ? `<p class="src31">${c.src}</p>` : ''}</div>`; };
const open31 = (k = 'rain', o = {}) => { N31.push({ k, ...o }); return `<div class="o24 o31" data-n31="${N31.length - 1}">${sheet31(N31[N31.length - 1])}</div>`; };
const put31 = (days, k, v) => { const c = SWAP31[k], [n, , , r, p, i] = c.list[v]; return days.map((d, x) => { const t = d.a.findIndex(a => a[2] === c.name); return t < 0 ? d : { ...d, a: d.a.map((a, y) => y === t ? [a[0], a[1], n, p, i] : a), g: d.g.map((g, y) => y === t - 1 ? ['car', r, '2,4 km'] : y === t ? ['car', '9 phút', '2,6 km'] : g) }; }); };
const RAIN = [
  ['', trip20({ at: 1, rain: 1, over: open31() })],
  ['Dải báo mưa trong lịch', trip20({ at: 1, rain: 1 })],
  ['Đã thay', trip20({ at: 1, days: put31(DAY20, 'rain', 0), snack: 'Đã thay bằng Bảo tàng Vũ khí cổ', undo: true })],
  ['Chưa có nơi phù hợp', trip20({ at: 1, rain: 1, over: open31('rain', { none: true }) })],
  ['Đang tìm', trip20({ at: 1, rain: 1, over: open31('rain', { load: true }) })]
];
const LOST = mark(DAY20, { day: 0, 1: { warn: ['gone'] } }), LOST2 = mark(LOST, { day: 0, 2: { warn: ['gone'] }, 1: { warn: ['gone'] } });
const GONE = [
  ['', trip20({ days: LOST, gone: ['dinh'], over: open31('dinh') })],
  ['Dải báo trong lịch', trip20({ days: LOST, gone: ['dinh'] })],
  ['Nhiều nơi cùng lúc', trip20({ days: LOST2, gone: ['dinh', 'mui'] })],
  ['Chưa có nơi thay', trip20({ days: LOST, gone: ['dinh'], over: open31('dinh', { none: true }) })],
  ['Đã thay', trip20({ days: put31(DAY20, 'dinh', 1), snack: 'Đã thay bằng Thích Ca Phật Đài', undo: true })]
];
/* SCR-APP-33. Vẽ trước theo FR-ATP2-98, backend chưa có. Vị trí chỉ dùng khi app đang mở. Nơi, giờ, phút đi bộ là mẫu: [tên, a tham quan hoặc d ăn uống, phút đi bộ, mở tới (rỗng là chưa rõ), ảnh, icon, toạ độ trên nền, loại, giá] */
const NEAR33 = [['Công viên Bãi Trước', 'a', 4, 'cả ngày', 'vungtau', 'landscape', [140, 282], 'Tham quan', ''], ['Quán bánh khọt Sao Biển', 'd', 6, 'tới 21:00', 'banhkhot', 'restaurant', [186, 268], 'Quán ăn', '80.000 đ mỗi người'], ['Cà phê sách Gió Biển', 'd', 8, 'tới 22:00', '', 'restaurant', [204, 318], 'Quán cà phê', '45.000 đ mỗi người'], ['Chợ Vũng Tàu', 'a', 12, 'tới 18:00', '', 'shopping', [212, 236], 'Mua sắm', ''], ['Bạch Dinh', 'a', 14, 'tới 17:00', '', 'culture', [106, 212], 'Văn hoá, lịch sử', '15.000 đ mỗi người'], ['Hải đăng Vũng Tàu', 'a', 22, '', 'haidang', 'camera', [173, 366], 'Chụp ảnh', '10.000 đ mỗi người']];
const ME33 = [162, 306], Z33 = 1.4, at33 = ([x, y]) => `left:${180 + (x - 160) * Z33}px;top:${178 + (y - 288) * Z33}px`;
const ASK33 = {
  off: ['pin', 'Xem nơi gần bạn nhé?', 'Bật vị trí để app tìm nơi hay quanh bạn. App chỉ dùng vị trí khi đang mở.', 'Bật vị trí', 'Để sau'],
  deny: ['pin', 'App chưa có quyền vị trí', 'Mở cài đặt máy, chọn Quyền, rồi cho phép Vị trí khi dùng app.', 'Mở cài đặt máy', 'Để sau'],
  none: ['explore', 'Quanh đây chưa có nơi nào', 'App chưa có địa điểm nào trong 2 km quanh bạn.', 'Về lịch trình', '']
};
const G33 = [];
const list33 = s => NEAR33.filter(x => !s.f || x[1] === s.f);
const body33 = s => {
  if (ASK33[s.ask]) { const [i, t, d, a, b] = ASK33[s.ask]; return `<div class="ask33"><div class="big29">${mascot(s.ask === 'off' ? 'hi' : s.ask === 'deny' ? 'oops' : 'think')}<h3>${t}</h3><p>${d}</p></div><button type="button" class="btn primary block" data-g33="${s.ask}">${a}</button>${b ? `<button type="button" class="btn text block">${b}</button>` : ''}</div>`; }
  return `<h3>${s.load ? 'Đang tìm quanh bạn' : 'Gần bạn'}</h3><div class="chips26" role="radiogroup" aria-label="Loại địa điểm">${[['', 'Tất cả'], ['a', 'Tham quan'], ['d', 'Ăn uống']].map(([k, t]) => `<button type="button" role="radio" data-f33="${k}" aria-checked="${k === s.f}">${t}</button>`).join('')}</div>
<div class="roll33">${s.load ? `<div role="status" aria-label="Đang tìm quanh bạn">${Array.from({ length: 4 }, () => `<div class="bone26">${bone('72px', 72, 18)}<div>${bone('70%', 20)}${bone('45%', 16)}</div></div>`).join('')}</div>` : `<ul>${list33(s).map(([n, , m, o, p, i], k) => `<li><button type="button" data-near="${n}"><span class="th ${p ? '' : 'no'}" ${p ? pic(p) : ''}>${p ? '' : icon(i, 'd', 'duo')}<u>${k + 1}</u></span><span class="tx"><b>${n}</b><span class="go33">${icon('walk')}${m} phút đi bộ</span><span class="${o ? 'open33' : ''}">${o ? `Đang mở, ${o}` : 'Chưa rõ giờ mở cửa'}</span></span>${icon('arrowRight', 'b')}</button></li>`).join('')}</ul>`}</div>`;
};
const page33 = s => { const on = !ASK33[s.ask]; return `<div class="map33"><div class="base21" style="transform:translate(${180 - 160 * Z33}px,${178 - 288 * Z33}px) scale(${Z33})">${sea}</div>${on ? `<span class="me33" style="${at33(ME33)}" role="img" aria-label="Vị trí của bạn"></span>${s.load ? '' : list33(s).map((x, k) => `<button type="button" class="pin21" data-near="${x[0]}" style="--c:var(--color-primary);${at33(x[6])}" aria-label="${x[0]}, ${x[2]} phút đi bộ"><i>${k + 1}</i></button>`).join('')}` : ''}<button type="button" class="c" aria-label="Quay lại">${icon('back')}</button><small>© Mapbox © OpenStreetMap</small></div><div class="b33 ${on ? '' : 'asking'}">${body33(s)}</div>${s.snack ? `<div class="snackbar snack20" role="status"><span>${s.snack}</span></div>` : ''}`; };
const trip33 = (o = {}) => { const s = { f: '', ask: '', days: DAY20, at: 1, ...o }; G33.push(s); return `<div class="view ui page near33" data-g="${G33.length - 1}"><div class="root33">${page33(s)}</div>${sysbar}${homebar}</div>`; };
const NEARBY = [
  ['', trip33()],
  ['Chưa bật vị trí', trip33({ ask: 'off' })],
  ['Máy đang chặn quyền', trip33({ ask: 'deny' })],
  ['Quanh đây chưa có nơi nào', trip33({ ask: 'none' })],
  ['Đang tìm', trip33({ load: true })],
  ['Nút Gần tôi khi đang đi', trip20({ at: 1, today: 1, near: true, sub: 'Ngày 2 trên 3', days: mark(DAY20, { day: 1, 0: { st: 'done' }, 1: { st: 'next' } }) })]
];
/* SCR-APP-34. Vẽ trước theo FR-ATP2-100, backend chưa có. Chỉ hiện tên và ảnh đại diện. Người đầu danh sách là chủ chuyến, tiếp theo xếp theo lúc tham gia; chủ chuyến rời thì quyền chuyển cho người vào sớm nhất */
const PAL = { me: [USERNAME, '', ''], n: ['Ngọc Trâm', 'N', 'var(--sun-400)'], t: ['Quốc Tuấn', 'T', 'var(--blue-100)'], h: ['Thu Hà', 'H', '#CDEBD6'] };
const face = (k, c = '') => `<span class="face34 ${c}" ${PAL[k][1] ? `style="background:${PAL[k][2]}"` : ''} aria-hidden="true">${PAL[k][1] || AVATAR}</span>`;
const P34 = [];
const DLG34 = {
  kick: s => [`Mời ${PAL[s.who][0]} ra khỏi chuyến?`, 'Khoản chi đã ghi vẫn giữ. Người này không vào lại được bằng đường dẫn cũ.', 'Mời ra'],
  leave: s => ['Rời chuyến đi này?', s.list[0] === 'me' && s.list[1] ? `${PAL[s.list[1]][0]} sẽ là chủ chuyến. Khoản chi bạn đã ghi vẫn giữ.` : 'Khoản chi bạn đã ghi vẫn giữ. Muốn vào lại thì nhờ bạn bè mời.', 'Rời chuyến']
};
const sheet34 = s => { const own = s.list[0] === 'me', solo = s.list.length < 2, g = s.ask && DLG34[s.ask](s); return `<div class="dim" data-p34="shut"></div><div class="sheet low s34" role="dialog" aria-modal="true" aria-label="Đi cùng nhau" tabindex="-1"><button type="button" class="c" data-p34="shut" aria-label="Đóng">${icon('close')}</button>
${solo ? `<div class="big29">${mascot('hi')}<h3>Rủ bạn bè đi cùng nhé?</h3><p>Mọi người cùng xem, cùng sửa lịch và ghi chi tiêu.</p></div>` : `<h3>Đi cùng nhau</h3><p>${s.list.length} người trong chuyến này</p><ul>${s.list.map((k, i) => `<li>${face(k)}<span><b>${PAL[k][0]}</b>${k === 'me' ? (i ? 'Bạn' : 'Bạn, chủ chuyến') : i ? '' : 'Chủ chuyến'}</span>${own && k !== 'me' ? `<button type="button" class="btn text red25" data-p34="kick" data-who="${k}" aria-label="Mời ${PAL[k][0]} ra khỏi chuyến">Mời ra</button>` : ''}</li>`).join('')}</ul>`}
<button type="button" class="btn primary block" data-p34="invite">${icon('share')}Mời bạn cùng đi</button>${solo ? '' : '<button type="button" class="btn text block red25" data-p34="leave">Rời chuyến</button>'}</div>
${g ? `<div class="dim two34"></div><div class="dialog jdlg ask34" role="alertdialog" aria-labelledby="k34"><h3 id="k34">${g[0]}</h3><p>${g[1]}</p><div class="acts"><button type="button" class="btn text" data-p34="no">Để sau</button><button type="button" class="btn destructive" data-p34="yes">${g[2]}</button></div></div>` : ''}${s.share ? `<div class="dim two34" data-p34="unshare"></div><div class="sheet low os34" role="dialog" aria-label="Chia sẻ, của điện thoại"><h4>Chia sẻ</h4><p>Đi Vũng Tàu cùng mình nhé! T6, 18/12 đến CN, 20/12. Bấm vào đây để tham gia: <u>đường dẫn mời</u></p><div>${[['copy', 'Sao chép'], ['chat', 'Tin nhắn'], ['mail', 'Email'], ['more', 'Khác']].map(([i, t]) => `<button type="button" data-p34="unshare"><i>${icon(i)}</i>${t}</button>`).join('')}</div></div>` : ''}${s.note ? `<div class="snackbar snack34" role="status"><span>${s.note}</span></div>` : ''}`; };
const open34 = (o = {}) => { const s = { list: ['me', 'n', 't'], ...o }; P34.push(s); return `<div class="o24 o34" data-p="p${P34.length - 1}">${sheet34(s)}</div>`; };
const team20 = (o = {}) => trip20({ soon: true, sub: 'T6, 18/12 đến CN, 20/12, 3 người', ...o });
const TEAM = [
  ['', team20({ over: open34() })],
  ['Bạn là thành viên', team20({ mates: 3, sub: 'T6, 18/12 đến CN, 20/12, 4 người', over: open34({ list: ['n', 'me', 't', 'h'] }) })],
  ['Đi một mình', trip20({ sub: 'T6, 18/12 đến CN, 20/12, 1 người', over: open34({ list: ['me'] }) })],
  ['Gửi lời mời', team20({ over: open34({ share: true }) })],
  ['Hỏi lại khi mời ra', team20({ over: open34({ ask: 'kick', who: 't' }) })],
  ['Chủ chuyến muốn rời', team20({ over: open34({ ask: 'leave' }) })]
];
/* SCR-APP-49. Vẽ trước theo FR-ATP2-100, backend chưa có. Người xem là bạn được mời, người mời là Minh Anh. Chỉ có phần tóm tắt của chuyến, chưa thấy lịch */
const BAD49 = {
  dead: ['oops', 'Lời mời không dùng được nữa', 'Đường dẫn đã hết hạn hoặc đã bị thu lại. Nhờ bạn của bạn gửi lại nhé.'],
  full: ['think', 'Chuyến đi đã đủ người', 'Chuyến này có 4 người và đã đủ chỗ. Nhờ Minh Anh tăng số người rồi mở lại lời mời.']
};
const invite = ({ st = '', guest = false } = {}) => {
  const bad = BAD49[st];
  return `<div class="view ui page in49 ${bad ? 'bad49' : ''}" data-st="${st}">${sysbar}<div class="ph49 ${st === 'dead' || st === 'load' ? 'no' : ''}" ${st === 'dead' || st === 'load' ? '' : pic('vungtau')}></div><div class="b49">${st === 'load' ? `<span class="skel who49"></span><div role="status" aria-label="Đang mở lời mời">${bone('240px', 30)}${bone('200px', 20)}${bone('160px', 20)}</div>` : bad ? `<div class="big29">${mascot(bad[0])}<h3>${bad[1]}</h3><p>${bad[2]}</p></div><button type="button" class="btn primary block">Về Trang chủ</button>` : `<span class="who49">${AVATAR}</span><h3>${USERNAME} rủ bạn<br>đi Vũng Tàu</h3><ul><li>${icon('calendar', 'd', 'duo')}T6, 18/12 đến CN, 20/12</li><li><span class="f49">${face('me')}${face('n')}${face('t')}</span>3 người tham gia</li></ul><p>Mọi người trong chuyến sẽ thấy tên và ảnh đại diện của bạn.</p><button type="button" class="btn primary block" data-j49="${guest ? 'login' : 'join'}">${guest ? 'Đăng nhập để tham gia' : 'Tham gia'}</button><button type="button" class="btn text block">Để sau</button>`}</div>${homebar}</div>`;
};
const INVITE = [
  ['', invite()],
  ['Chưa đăng nhập', invite({ guest: true })],
  ['Vừa tham gia', team20({ mates: 3, sub: 'T6, 18/12 đến CN, 20/12, 4 người', snack: 'Bạn đã vào chuyến đi' })],
  ['Lời mời không dùng được', invite({ st: 'dead' })],
  ['Chuyến đi đã đủ người', invite({ st: 'full' })],
  ['Đang mở lời mời', invite({ st: 'load' })]
];
/* SCR-APP-23. Vẽ trước theo FR-ATP2-99, backend chưa có. Số liệu là mẫu, tổng và "ai nợ ai" app tự tính từ danh sách khoản chi, dùng chung cho SCR-APP-50, 35.
 * Khoản: [tên, nhóm, số tiền, người trả, ngày 0..2], mới nhất ở trên */
const KIND23 = { food: ['restaurant', 'Ăn uống'], bed: ['hotel', 'Nơi ở'], move: ['car', 'Đi lại'], tick: ['ticket', 'Vé'], other: ['star', 'Khác'] };
const SPENT = [['Bánh khọt', 'food', 240000, 'n', 1], ['Cà phê sáng', 'food', 135000, 'me', 1], ['Taxi', 'move', 90000, 't', 1], ['Ăn tối hải sản', 'food', 575000, 'n', 0], ['Vé tham quan', 'tick', 100000, 'me', 0], ['Khách sạn', 'bed', 1200000, 'me', 0]];
const spent23 = s => s.items.reduce((t, x) => t + x[2], 0);
/* Mỗi người: [đã trả, phần phải chịu]. Khoản chia đều cho người trong chuyến lúc ghi (phần tử thứ sáu của khoản; không có thì là cả nhóm hiện tại). gone là người đã rời */
const part23 = s => Object.fromEntries([...s.team, ...(s.gone || [])].map(k => [k, [s.items.filter(x => x[3] === k).reduce((t, x) => t + x[2], 0), s.items.reduce((t, x) => { const w = x[5] || s.team; return w.includes(k) ? t + x[2] / w.length : t; }, 0)]]));
const due23 = s => Object.fromEntries(Object.entries(part23(s)).map(([k, [a, b]]) => [k, Math.round(a - b)]));
const C23 = [];
const row23 = (s, x, i) => `<li><button type="button" data-item="${i}"><i>${icon(KIND23[x[1]][0], 'd', 'duo')}</i><span><b>${x[0]}</b>${s.team.length > 1 ? (x[3] === 'me' ? 'Bạn trả' : `${PAL[x[3]][0]} trả`) : KIND23[x[1]][1]}</span><strong>${dong(x[2])}</strong></button></li>`;
const page23 = s => {
  const sum = spent23(s), gap = s.budget - sum, rate = sum / s.budget, hot = rate >= .8, d = due23(s).me || 0, days = [...new Set(s.items.map(x => x[4]))].sort((a, b) => b - a);
  return `<div class="top21"><button type="button" class="c" aria-label="Quay lại">${icon('back')}</button><div class="seg20" role="tablist" aria-label="Xem chuyến đi theo">${['Theo ngày', 'Bản đồ', 'Chi phí'].map((t, k) => `<button type="button" role="tab" aria-selected="${k === 2}">${t}</button>`).join('')}</div></div>
<div class="roll22 roll23"><div class="two23" role="tablist" aria-label="Chi phí"><button type="button" role="tab" aria-selected="false" data-plan23>Dự tính</button><button type="button" role="tab" aria-selected="true">Đã chi</button></div>
${s.items.length ? `<section class="sum23 ${hot ? 'warn' : ''}"><p>Đã chi</p><b>${dong(sum)}</b><div class="bar23" role="img" aria-label="Đã dùng ${Math.round(rate * 100)}% ngân sách"><i style="width:${Math.min(100, rate * 100)}%"></i></div><p class="say23">${hot ? icon('warning', 'f') : ''}<span>${gap < 0 ? `Đã vượt ${dong(-gap)}` : hot ? `Đã dùng ${Math.round(rate * 100)}%, còn ${dong(gap)}` : `Còn ${dong(gap)} trên ${dong(s.budget)}`}</span></p></section>
${s.team.length > 1 ? `<button type="button" class="fold20 owe23" data-owe><i>${icon('group', 'd', 'duo')}</i><span><b>${d > 0 ? `Bạn được trả ${dong(d)}` : d < 0 ? `Bạn còn nợ ${dong(-d)}` : 'Mọi người đã đều nhau'}</b>Xem ai nợ ai</span>${icon('arrowRight', 'b')}</button>` : ''}
${days.map(k => `<h4>${s.today === k ? 'Hôm nay' : `Ngày ${k + 1}`}, ${DAY20[k].d}</h4><ul class="list23">${s.items.map((x, i) => x[4] === k ? row23(s, x, i) : '').join('')}</ul>`).join('')}` : `<div class="big29 nil23">${mascot('hi')}<h3>Chưa ghi khoản nào</h3><p>Ghi lại mỗi lần chi để biết còn bao nhiêu tiền.</p></div>`}</div>
<div class="foot22"><button type="button" class="btn primary block edit22" data-add23>${icon('add', 'b')}Thêm khoản chi</button></div>${s.snack ? `<div class="snackbar snack20 snack23" role="status"><span>${s.snack}</span>${s.undo ? '<button type="button" data-undo23>Hoàn tác</button>' : ''}</div>` : ''}`;
};
const trip23 = (o = {}) => { const s = { items: SPENT, team: ['me', 'n', 't'], budget: 5000000, today: 1, ...o }; C23.push(s); return `<div class="view ui page cost22 ex23" data-x="${C23.length - 1}"><div class="root22 root23">${page23(s)}</div>${sysbar}${homebar}${s.over || ''}</div>`; };
const SPEND = [
  ['', trip23()],
  ['Đi một mình', trip23({ team: ['me'], items: SPENT.map(x => [...x.slice(0, 3), 'me', x[4]]) })],
  ['Chưa ghi khoản nào', trip23({ items: [] })],
  ['Sắp hết ngân sách', trip23({ budget: 2850000 })],
  ['Vượt ngân sách', trip23({ budget: 2000000 })]
];
/* SCR-APP-50. Vẽ trước theo FR-ATP2-99, 104, backend chưa có. Chỉ số tiền là bắt buộc; không đặt tên thì lấy tên nhóm. Bàn phím số là của điện thoại, vẽ để minh hoạ và bấm thử */
const E50 = [];
const pay50 = s => s.team.length < 2 ? '' : s.m ? `Chia đều cho ${s.team.length} người, mỗi người ${dong(Math.round(s.m / s.team.length))}` : `Chia đều cho ${s.team.length} người`;
const sheet50 = s => `<div class="dim" data-e50="shut"></div><div class="sheet low s50 ${s.pad ? 'pad' : ''}" role="dialog" aria-modal="true" aria-label="${s.i == null ? 'Thêm khoản chi' : 'Sửa khoản chi'}" tabindex="-1"><button type="button" class="c" data-e50="shut" aria-label="Đóng">${icon('close')}</button><h3>${s.i == null ? 'Bạn vừa chi bao nhiêu?' : 'Sửa khoản chi'}</h3>
<label class="m50 ${s.miss ? 'bad' : ''}"><input inputmode="numeric" autocomplete="off" aria-label="Số tiền" placeholder="0" value="${s.m ? dong(s.m).slice(0, -2) : ''}"><span>đ</span></label><p class="er50" role="alert">${s.miss ? 'Nhập số tiền đã chi.' : ''}</p>
<h4>Chi cho việc gì?</h4><div class="cat50" role="radiogroup" aria-label="Nhóm">${Object.entries(KIND23).map(([k, [i, t]]) => `<button type="button" role="radio" data-k50="${k}" aria-checked="${k === s.k}"><i>${icon(i, 'd', 'duo')}</i>${t}</button>`).join('')}</div>
${s.team.length > 1 ? `<h4>Ai trả?</h4><div class="by50" role="radiogroup" aria-label="Ai trả">${s.team.map(k => `<button type="button" role="radio" data-b50="${k}" aria-checked="${k === s.by}">${face(k)}${k === 'me' ? 'Bạn' : PAL[k][0].split(' ').pop()}</button>`).join('')}</div><p class="eq50">${pay50(s)}</p>` : ''}
<h4>Ngày nào?</h4><div class="day50" role="radiogroup" aria-label="Ngày">${DAY20.map((d, k) => k > s.today ? '' : `<button type="button" role="radio" data-d50="${k}" aria-checked="${k === s.day}">${k === s.today ? 'Hôm nay' : d.d}</button>`).join('')}</div>
<label class="t50"><span>Tên khoản, không bắt buộc</span><input type="text" autocomplete="off" maxlength="60" placeholder="${KIND23[s.k][1]}" value="${s.t.replace(/"/g, '&quot;')}"></label>
<div class="f50"><button type="button" class="btn primary block" data-e50="save">Lưu</button>${s.i == null ? '' : '<button type="button" class="btn text block red25" data-e50="del">Xoá khoản này</button>'}</div></div>${s.pad ? `<div class="pad50" role="group" aria-label="Bàn phím số của điện thoại">${['1', '2', '3', '4', '5', '6', '7', '8', '9', '000', '0', 'del'].map(n => `<button type="button" data-n50="${n}" aria-label="${n === 'del' ? 'Xoá một số' : n}">${n === 'del' ? icon('back') : n}</button>`).join('')}</div>` : ''}`;
const open50 = (o = {}) => { const s = { m: 0, k: 'food', by: 'me', day: 1, t: '', i: null, team: ['me', 'n', 't'], today: 1, ...o }; E50.push(s); return `<div class="o24 o50" data-z50="${E50.length - 1}">${sheet50(s)}</div>`; };
const NEW50 = [['Ăn uống', 'food', 180000, 'me', 1], ...SPENT];
const ITEM = [
  ['', trip23({ over: open50({ pad: true }) })],
  ['Đã điền xong', trip23({ over: open50({ m: 180000 }) })],
  ['Chưa nhập số tiền', trip23({ over: open50({ miss: true }) })],
  ['Sửa một khoản', trip23({ over: open50({ i: 0, m: 240000, by: 'n', t: 'Bánh khọt' }) })],
  ['Đi một mình', trip23({ team: ['me'], items: SPENT.map(x => [...x.slice(0, 3), 'me', x[4]]), over: open50({ team: ['me'], m: 180000 }) })],
  ['Vừa lưu', trip23({ items: NEW50, snack: 'Đã ghi 180.000 đ' })],
  ['Vừa xoá', trip23({ items: SPENT.slice(1), snack: 'Đã xoá Bánh khọt', undo: true })]
];
/* SCR-APP-35. Vẽ trước theo FR-ATP2-104, backend chưa có. Người nợ nhiều nhất trả người được trả nhiều nhất trước, nên số lần chuyển luôn ít hơn số người; lệch dưới 2 đ do làm tròn thì bỏ qua */
const settle = s => { const d = due23(s), r = []; for (let i = 0; i < 20; i++) { const k = Object.keys(d).sort((a, b) => d[a] - d[b]), lo = k[0], hi = k.at(-1), n = Math.min(-d[lo], d[hi]); if (n < 2) break; r.push([lo, hi, n]); d[lo] += n; d[hi] -= n; } return r.sort((a, b) => (b.includes('me') - a.includes('me')) || b[2] - a[2]); };
const who35 = (k, cap) => k === 'me' ? (cap ? 'Bạn' : 'bạn') : PAL[k][0];
const W35 = [];
const sheet35 = (s, h) => { const d = due23(h).me || 0, l = settle(h), p = part23(h); return `<div class="dim" data-w35="shut"></div><div class="sheet low s35" role="dialog" aria-modal="true" aria-label="Ai nợ ai" tabindex="-1"><button type="button" class="c" data-w35="shut" aria-label="Đóng">${icon('close')}</button>
${l.length ? `<div class="top35"><p>${d > 1 ? 'Bạn được trả' : d < -1 ? 'Bạn còn nợ' : 'Phần của bạn đã đủ'}</p>${Math.abs(d) > 1 ? `<b class="${d > 0 ? 'good' : 'owe'}">${dong(Math.abs(d))}</b>` : ''}</div><ul class="pay35">${l.map(([a, b, n]) => `<li class="${a === 'me' || b === 'me' ? 'mine' : ''}"><span class="duo35">${face(a)}${icon('arrowRight', 'b')}${face(b)}</span><span class="tx35">${who35(a, 1)} trả ${who35(b)}${(h.gone || []).includes(a) ? '<small>Đã rời chuyến</small>' : ''}<b>${dong(n)}</b></span></li>`).join('')}</ul>
<button type="button" class="how35" data-w35="how" aria-expanded="${!!s.how}">Cách tính${icon('arrowDown', 'b', 'chev')}</button>${s.how ? `<ul class="sum35">${Object.entries(p).map(([k, [a, b]]) => `<li>${face(k)}<span><b>${who35(k, 1)}</b>Đã trả ${dong(Math.round(a))}<br>Phần phải chịu ${dong(Math.round(b))}</span></li>`).join('')}</ul>` : ''}` : `<div class="big29">${mascot('happy')}<h3>Mọi người đã đều nhau</h3><p>Không ai còn nợ ai.</p></div>`}
<p class="src31">Khoản chi được chia đều. App không chuyển tiền, mọi người tự trả cho nhau.</p></div>`; };
const open35 = (h, o = {}) => { W35.push(o); return `<div class="o24 o35" data-w="w${W35.length - 1}">${sheet35(o, h)}</div>`; };
const split35 = (o, p) => { const h = { items: SPENT, team: ['me', 'n', 't'], ...o }; return trip23({ ...h, over: open35(h, p) }); };
const turn35 = SPENT.map(x => [...x.slice(0, 3), x[3] === 'me' ? 't' : x[3] === 't' ? 'me' : x[3], x[4]]), even35 = [['Khách sạn', 'bed', 900000, 'me', 0], ['Ăn tối hải sản', 'food', 900000, 'n', 0], ['Vé tham quan', 'tick', 900000, 't', 0]], left35 = SPENT.map(x => x[4] ? x : [...x, ['me', 'n', 't', 'h']]);
const DEBT = [
  ['', split35()],
  ['Bạn còn nợ', split35({ items: turn35 })],
  ['Xem cách tính', split35({}, { how: true })],
  ['Mọi người đã đều nhau', split35({ items: even35 })],
  ['Có người đã rời chuyến', split35({ items: left35, gone: ['h'] })]
];
/* SCR-APP-36. Vẽ trước theo BRD, backend chưa có. Mới lưu ở trước. Mỗi nơi: [tên, điểm đến, ảnh, icon, loại, sao người dùng đã chấm (0 là chưa), không còn trong dữ liệu] */
const KEPT = [['Tượng Chúa Kitô Vua', 'Vũng Tàu', 'tuongchua', 'culture', 'Văn hoá, lịch sử', 5], ['Biển Mỹ Khê', 'Đà Nẵng', 'mykhe', 'beach', 'Biển', 0], ['Phố cổ Hội An', 'Hội An', 'hoianst', 'culture', 'Văn hoá, lịch sử', 4], ['Đại Nội Huế', 'Huế', 'hue', 'culture', 'Văn hoá, lịch sử', 0], ['Quán bánh khọt Sao Biển', 'Vũng Tàu', 'banhkhot', 'restaurant', 'Quán ăn', 5], ['Bạch Dinh', 'Vũng Tàu', '', 'culture', 'Văn hoá, lịch sử', 0], ['Bán đảo Sơn Trà', 'Đà Nẵng', 'sontra', 'nature', 'Thiên nhiên', 0]];
const K36 = [];
const page36 = s => { const at = [...new Set(s.list.map(x => x[1]))], l = s.list.filter(x => !s.f || x[1] === s.f); return `<header class="hd36"><button type="button" class="c" aria-label="Quay lại">${icon('back')}</button><h3>Nơi đã lưu</h3></header>
${s.load ? `<div class="grid36" role="status" aria-label="Đang tải nơi đã lưu">${bone('100%', 204, 26).repeat(6)}</div>` : !s.list.length ? `<div class="nil36"><div class="big29">${mascot('hi')}<h3>Chưa lưu nơi nào</h3><p>Thấy nơi hay thì bấm dấu ${icon('bookmark', 'f')} để giữ lại cho chuyến sau.</p></div><button type="button" class="btn primary block">Khám phá nơi mới</button></div>` : `${at.length > 1 ? `<div class="chips26" role="radiogroup" aria-label="Điểm đến">${['', ...at].map(k => `<button type="button" role="radio" data-f36="${k}" aria-checked="${k === s.f}">${k || 'Tất cả'}</button>`).join('')}</div>` : ''}
<div class="roll36"><ul class="grid36">${l.map(([n, d, p, i, , r, dead]) => `<li class="${dead ? 'dead' : ''}"><button type="button" class="pic36 ${p ? '' : 'no'}" ${p ? pic(p) : ''} data-open36="${n}" ${dead ? 'disabled' : ''}>${p ? '' : icon(i, 'd', 'duo')}<span><b>${n}</b>${dead ? 'Không còn trong dữ liệu' : `${d}${r ? `<em aria-label="Bạn chấm ${r} sao">${icon('star', 'f')}${r}</em>` : ''}`}</span></button><button type="button" class="mark36" data-off36="${n}" aria-label="Bỏ lưu ${n}">${icon('bookmark', 'f')}</button></li>`).join('')}</ul></div>`}${s.snack ? `<div class="snackbar snack20" role="status"><span>${s.snack}</span>${s.undo ? '<button type="button" data-undo36>Hoàn tác</button>' : ''}</div>` : ''}`; };
const trip36 = (o = {}) => { const s = { list: KEPT, f: '', days: DAY20, at: 0, ...o }; K36.push(s); return `<div class="view ui page sv36" data-k="${K36.length - 1}"><div class="root36">${page36(s)}</div>${sysbar}${homebar}</div>`; };
const SAVED36 = [
  ['', trip36()],
  ['Vừa bỏ lưu', trip36({ list: KEPT.slice(1), snack: 'Đã bỏ lưu Tượng Chúa Kitô Vua', undo: true })],
  ['Có nơi không còn nữa', trip36({ list: KEPT.map(x => x[0] === 'Phố cổ Hội An' ? ['Nhà cổ ven sông', 'Hội An', 'hoian', 'culture', '', 0, 1] : x) })],
  ['Chưa lưu nơi nào', trip36({ list: [] })],
  ['Đang tải', trip36({ load: true })]
];
/* SCR-APP-37, bảng tin kiểu OnDetour theo Sang chốt 13/12. Backend chưa có; theo dõi, tim, bình luận, check-in chưa có trong BRD. Mới đăng ở trước. Bài check-in có sao; bài lịch trình có trip: [số ngày, tổng chi phí] */
const WHO37 = { 'Hoài An': 'var(--sun-400)', 'Gia Bảo': 'var(--blue-100)', 'Mai Phương': '#CDEBD6', 'Lan Chi': '#FFD9CC', 'Đức Huy': '#E3DBFF' };
const POSTS = [
  { n: 'Bánh khọt Sao Biển', d: ['Vũng Tàu'], k: 'eat', ph: ['banhkhot', 'baisau', 'haidang'], r: 5, who: 'Hoài An', t: '2 giờ trước', say: 'Bánh nóng giòn, nên đi trước 11 giờ.', like: 24, talk: 2 },
  { n: 'Đà Lạt đi chậm', d: ['Đà Lạt'], k: 'trip', ph: ['dalat'], trip: [3, 5400000], who: 'Lan Chi', t: '5 giờ trước', say: 'Ba ngày, mỗi ngày chỉ hai nơi.', like: 41, talk: 2 },
  { n: 'Biển Mỹ Khê', d: ['Đà Nẵng'], k: 'see', ph: ['mykhe', 'sontra', 'danang'], r: 4, who: 'Gia Bảo', t: 'Hôm qua', say: 'Sáng sớm vắng, nước trong.', like: 18, talk: 1 },
  { n: 'Phố cổ Hội An', d: ['Hội An'], k: 'see', ph: ['hoianst', 'hoian', 'miquang'], r: 5, who: 'Mai Phương', t: 'Hôm qua', say: 'Chiều tối lên đèn đẹp nhất.', like: 57, talk: 1 },
  { n: 'Huế cho cả nhà', d: ['Huế'], k: 'trip', ph: ['hue'], trip: [3, 7500000], who: 'Đức Huy', t: '2 ngày trước', say: 'Đi cùng ông bà, không phải vội.', like: 33, talk: 1 }
];
const KIND37 = [['', 'Tất cả', ''], ['trip', 'Lịch trình', 'map'], ['eat', 'Ăn uống', 'restaurant'], ['see', 'Tham quan', 'landscape']], AT37 = { 'Vũng Tàu': 'vungtau', 'Đà Nẵng': 'danang', 'Hội An': 'hoian', 'Huế': 'hue', 'Đà Lạt': 'dalat', 'Hà Tiên': 'hatien' };
const K37 = [], av37 = w => w === USERNAME ? `<i class="av37 me38">${AVATAR}</i>` : `<i class="av37" style="background:${WHO37[w]}" aria-hidden="true">${w.split(' ').pop()[0]}</i>`;
const fol37 = (s, w) => `<button type="button" class="fol37" data-fol37="${w}" aria-pressed="${s.fol.has(w)}" aria-label="${s.fol.has(w) ? 'Đang theo dõi' : 'Theo dõi'} ${w}">${s.fol.has(w) ? 'Đang theo dõi' : 'Theo dõi'}</button>`;
const post37 = (s, p) => { const on = s.like.has(p.n), kept = s.keep.has(p.n); return `<li class="post37"><div class="by37">${av37(p.who)}<span><b>${p.who}</b>${p.t}</span>${s.mine.has(p.who) || p.who === USERNAME ? '' : fol37(s, p.who)}</div>
<button type="button" class="ph37 ${p.trip ? 'one' : ''}" data-post37="${p.n}" aria-label="Xem bài ${p.n}">${p.ph.map(x => `<i ${pic(x)}></i>`).join('')}${p.trip ? `<span><b>${p.n}</b>${p.trip[0]} ngày, ${cost(p.trip[1])}</span>` : ''}</button>
${p.trip ? '' : `<p class="at37"><span><b>${p.n}</b>${p.d[0]}</span><em aria-label="Chấm ${p.r} sao">${icon('star', 'f')}${p.r}</em></p>`}${p.say ? `<p class="say37">${p.say}</p>` : ''}
<div class="do37"><button type="button" class="${on ? 'on' : ''}" data-like37="${p.n}" aria-pressed="${on}" aria-label="Thích, ${p.like + on} lượt">${icon('heart', on ? 'f' : 'r')}${p.like + on}</button><button type="button" data-talk37 aria-label="Bình luận, ${p.talk + (s.said?.[p.n]?.length || 0)}">${icon('chat')}${p.talk + (s.said?.[p.n]?.length || 0)}</button><button type="button" data-send37 aria-label="Gửi cho bạn bè">${icon('send')}</button><button type="button" class="kp37 ${kept ? 'on' : ''}" data-keep37="${p.n}" aria-pressed="${kept}" aria-label="${kept ? 'Bỏ lưu' : 'Lưu'} ${p.n}">${icon('bookmark', kept ? 'f' : 'r')}</button></div></li>`; };
const low37 = s => !s.low ? '' : `<div class="o24 o37"><div class="dim" data-shut37></div><div class="low s37" role="dialog" aria-modal="true" aria-labelledby="h37">${s.low === 'at' ? `<h3 id="h37">Xem bài ở đâu?</h3><div class="to37" role="radiogroup" aria-labelledby="h37"><button type="button" role="radio" aria-checked="${!s.at}" data-at37=""><i class="all">${icon('explore', 'd', 'duo')}</i>Mọi nơi</button>${Object.entries(AT37).map(([n, p]) => `<button type="button" role="radio" aria-checked="${s.at === n}" data-at37="${n}"><i ${pic(p)}></i>${n}</button>`).join('')}</div>`
  : `<h3 id="h37">Bạn muốn chia sẻ gì?</h3><div class="pick37"><button type="button" data-new37="spot"><i>${icon('camera', 'd', 'duo')}</i><span><b>Một nơi vừa ghé</b>Chụp ảnh, chấm sao</span>${icon('arrowRight', 'b')}</button><button type="button" data-new37="trip"><i>${icon('map', 'd', 'duo')}</i><span><b>Cả chuyến đi</b>Lịch từng ngày, chi phí</span>${icon('arrowRight', 'b')}</button></div>`}</div></div>`;
const page37 = s => {
  const pals = [...s.mine], l = [...(s.extra || []), ...POSTS].filter(p => (s.tab === 'all' || s.mine.has(p.who)) && (!s.k || p.k === s.k) && (!s.at || p.d.includes(s.at)) && (!s.pal || p.who === s.pal) && !s.cut?.has(p.who));
  const give = `<button type="button" class="btn primary block" data-give37>${icon('add', 'b')}Chia sẻ</button>`, kind = KIND37.find(x => x[0] === s.k)[1].toLowerCase();
  const none = s.tab === 'pals' && !pals.length ? `<div class="roll37 meet37"><div class="big29">${mascot('hi')}<h3>Theo dõi vài người nhé</h3><p>Bài của họ sẽ hiện ở đây.</p></div><ul>${['Hoài An', 'Lan Chi', 'Đức Huy'].map(w => `<li>${av37(w)}<span><b>${w}</b>${POSTS.find(p => p.who === w).d[0]}</span>${fol37(s, w)}</li>`).join('')}</ul></div>`
    : `<div class="nil36 nil37"><div class="big29">${mascot('hi')}<h3>Chưa có bài${s.k ? ` ${kind}` : ''}${s.at ? ` ở ${nb(s.at)}` : ''}</h3>${s.locked || !s.at ? '' : '<p>Bạn từng tới đây? Chia sẻ cho người đi sau nhé.</p>'}</div></div>`;
  return `<header class="hd36 hd37"><button type="button" class="c" aria-label="Quay lại">${icon('back')}</button><div role="tablist" aria-label="Cộng đồng">${[['all', 'Dành cho bạn'], ['pals', 'Bạn bè']].map(([k, t]) => `<button type="button" role="tab" aria-selected="${s.tab === k}" data-tab37="${k}">${t}</button>`).join('')}</div></header>
${s.load ? `<div class="list37" role="status" aria-label="Đang tải bài đăng">${bone('100%', 470, 30).repeat(2)}</div>` : `${s.tab === 'pals' ? pals.length ? `<div class="pals37" role="radiogroup" aria-label="Người bạn theo dõi"><button type="button" role="radio" aria-checked="${!s.pal}" data-pal37=""><i class="av37 all">${icon('group', 'd', 'duo')}</i>Tất cả</button>${pals.map(w => `<button type="button" role="radio" aria-checked="${s.pal === w}" data-pal37="${w}">${av37(w)}${w}</button>`).join('')}</div>` : ''
  : `<div class="chips26 ch37"><button type="button" class="${s.at ? 'sun on' : ''}" data-low37="at" aria-haspopup="dialog" aria-label="Điểm đến: ${s.at || 'Mọi nơi'}">${icon('pin', 'f')}${s.at || 'Mọi nơi'}${icon('arrowDown', 'b')}</button><span role="radiogroup" aria-label="Loại bài">${KIND37.map(([k, t, i]) => `<button type="button" role="radio" data-k37="${k}" aria-checked="${k === s.k}">${i ? icon(i, 'b') : ''}${t}</button>`).join('')}</span></div>`}${s.locked ? `<p class="lock37" role="status">${icon('info', 'd', 'duo')}Tài khoản của bạn không đăng bài được nữa.</p>` : ''}
${l.length ? `<div class="roll37"><ul class="list37">${l.map(p => post37(s, p)).join('')}</ul></div>` : none}${s.locked ? '' : `<div class="give37">${give}</div>`}`}${s.snack ? `<div class="snackbar snack20" role="status"><span>${s.snack}</span>${s.undo ? '<button type="button" data-undo37>Hoàn tác</button>' : ''}</div>` : ''}${low37(s)}`;
};
/* mine: người đang theo dõi lúc mở tab, để bấm "Theo dõi" xong nút còn đó cho bấm lại */
const comm37 = (o = {}) => { const f = o.fol || ['Hoài An', 'Gia Bảo', 'Mai Phương'], s = { tab: 'all', k: '', at: '', pal: '', like: new Set(['Phố cổ Hội An']), keep: new Set(), ...o, fol: new Set(f), mine: new Set(f) }; K37.push(s); return `<div class="view ui page sv36 cm37" data-k="${K37.length - 1}"><div class="root36">${page37(s)}</div>${sysbar}${homebar}</div>`; };
const COMM37 = [
  ['', comm37()],
  null,
  ['Nơi chưa có bài nào', comm37({ at: 'Hà Tiên' })],
  ['Bị khoá đăng bài', comm37({ locked: true })],
  ['Đang tải', comm37({ load: true })],
  ['Bạn bè', comm37({ tab: 'pals' })],
  ['Chưa theo dõi ai', comm37({ tab: 'pals', fol: [] })],
  ['Chọn điểm đến', comm37({ low: 'at' })],
  ['Bấm Chia sẻ', comm37({ low: 'new' })]
];
/* SCR-APP-38. Mở từ SCR-APP-37, vẽ kiểu trang bài của OnDetour. Backend chưa có. marks: điểm người đăng chấm từng mặt; plan: lịch chụp lại lúc đăng, chỉ có giờ và nơi; avg: [sao trung bình, số người chấm] */
const MORE38 = {
  'Bánh khọt Sao Biển': { ic: 'restaurant', tag: 'Quán ăn', marks: [['Món ăn', 5], ['Giá cả', 5], ['Không gian', 4], ['Phục vụ', 5]], talks: [['Gia Bảo', '1 giờ trước', 'Quán này có chỗ để xe không bạn?'], ['Mai Phương', '40 phút trước', 'Mình ăn tuần trước, ngon thật.']] },
  'Biển Mỹ Khê': { ic: 'beach', tag: 'Biển', marks: [['Cảnh đẹp', 5], ['Sạch sẽ', 4], ['Dễ đi', 4]], talks: [['Lan Chi', 'Hôm qua', 'Đi lúc mấy giờ vậy bạn?']] },
  'Phố cổ Hội An': { ic: 'culture', tag: 'Văn hoá, lịch sử', marks: [['Cảnh đẹp', 5], ['Sạch sẽ', 5], ['Dễ đi', 4]], talks: [['Đức Huy', 'Hôm qua', 'Ảnh đẹp quá.']] },
  'Đà Lạt đi chậm': { avg: [4.6, 9], talks: [['Hoài An', '3 giờ trước', 'Lịch nhẹ, hợp đi với bố mẹ.'], ['Đức Huy', '2 giờ trước', 'Bạn thuê xe máy ở đâu?']], plan: [[['09:00', 'Hồ Xuân Hương', 'nature'], ['15:00', 'Ga Đà Lạt', 'train']], [['08:00', 'Đồi chè Cầu Đất', 'nature'], ['16:00', 'Vườn hoa thành phố', 'nature']], [['08:30', 'Chùa Linh Phước', 'culture'], ['11:00', 'Chợ Đà Lạt', 'shopping']]] },
  'Huế cho cả nhà': { avg: [4.2, 5], talks: [['Gia Bảo', 'Hôm qua', 'Đại Nội đi bộ nhiều không bạn?']], plan: [[['08:30', 'Đại Nội Huế', 'culture'], ['16:30', 'Cầu Trường Tiền', 'landscape']], [['08:30', 'Lăng Tự Đức', 'culture'], ['16:00', 'Đồi Vọng Cảnh', 'landscape']], [['08:00', 'Chùa Thiên Mụ', 'culture'], ['10:30', 'Chợ Đông Ba', 'shopping']]] }
};
const PIC38 = { nature: 'Thiên nhiên', train: 'Văn hoá, lịch sử', culture: 'Văn hoá, lịch sử', shopping: 'Mua sắm', landscape: 'Tham quan' }, P38 = [];
const num38 = n => n.toFixed(1).replace('.0', '').replace('.', ','), face38 = av37;
const talk38 = ([w, t, say], i, told) => `<li>${face38(w)}<div><p><b>${w}</b>${say}</p><small>${t}${told ? ', đã báo cáo' : ''}</small></div>${w === USERNAME || told ? '' : `<button type="button" class="rp41" data-rp41="${i}" aria-label="Báo cáo bình luận của ${w}">${icon('flag')}</button>`}</li>`;
const over38 = s => {
  const w = s.p.who;
  if (s.over === 'menu') return `<button type="button" class="veil38" data-x38="shut" aria-label="Đóng" tabindex="-1"></button><div class="menu38" role="menu" aria-label="Tuỳ chọn">${s.own ? `<button type="button" role="menuitem" class="red" data-x38="ask-drop">${icon('delete')}Gỡ bài</button>` : `<button type="button" role="menuitem" data-x38="report" ${s.told || s.f.flag?.has(s.p.n) ? 'disabled' : ''}>${icon('flag')}${s.told || s.f.flag?.has(s.p.n) ? 'Đã báo cáo bài' : 'Báo cáo bài'}</button><button type="button" role="menuitem" data-x38="ask-block">${icon('person')}Chặn ${w}</button>`}</div>`;
  if (s.over === 'block' || s.over === 'drop') { const b = s.over === 'block'; return `<div class="dim"></div><div class="dialog jdlg" role="alertdialog" aria-modal="true" aria-labelledby="q38"><h3 id="q38">${b ? `Chặn ${nb(w)}?` : 'Gỡ bài này?'}</h3><p>${b ? 'Bạn sẽ không thấy bài của người này.' : 'Bài và bình luận sẽ mất. Không lấy lại được.'}</p><div class="acts"><button type="button" class="btn text" data-x38="shut">${b ? 'Thôi' : 'Giữ lại'}</button><button type="button" class="btn destructive" data-x38="${s.over}">${b ? 'Chặn' : 'Gỡ bài'}</button></div></div>`; }
  if (s.over === 'send') return `<div class="dim" data-x38="shut"></div><div class="low s37" role="dialog" aria-modal="true" aria-labelledby="q38"><h3 id="q38">Gửi cho ai?</h3><ul class="to38">${[...s.f.fol].map(q => `<li>${av37(q)}<b>${q}</b><button type="button" data-to38="${q}" ${s.sent.has(q) ? 'disabled' : ''}>${s.sent.has(q) ? `${icon('check', 'b')}Đã gửi` : 'Gửi'}</button></li>`).join('')}</ul><button type="button" class="out38" data-x38="out">${icon('share', 'b')}Gửi qua ứng dụng khác</button></div>`;
  return '';
};
const page38 = s => {
  const p = s.p, m = MORE38[p.n], on = s.f.like.has(p.n), kept = s.f.keep.has(p.n), n = m.avg && (s.star ? (m.avg[0] * m.avg[1] + s.star) / (m.avg[1] + 1) : m.avg[0]), many = p.ph.length > 1, tk = s.talks.map((t, i) => [t, i]).filter(([t]) => !s.f.cut?.has(t[0]));
  const bk = `<button type="button" class="c" data-x38="back" aria-label="Quay lại">${icon('back')}</button>`;
  if (s.gone) { const own = s.gone === 'own'; return `${sysbar}<header class="hd36">${bk}</header><div class="nil36 nil37"><div class="big29">${mascot(own ? 'happy' : 'oops')}<h3>${own ? 'Đã gỡ bài' : 'Bài này không còn nữa'}</h3><p>${own ? 'Không ai thấy bài này nữa.' : 'Người đăng đã gỡ, hoặc bài vi phạm quy định.'}</p></div><button type="button" class="btn primary block" data-x38="back">Về Cộng đồng</button></div>${homebar}`; }
  if (s.load) return `${sysbar}<header class="tb38">${bk}</header><div class="roll38" role="status" aria-label="Đang tải bài">${bone('100%', 350, 0)}<div class="in38">${bone('70%', 30)}${bone('40%', 20)}${bone('100%', 76, 24)}${bone('100%', 60, 24)}</div></div>${homebar}`;
  return `${sysbar}<header class="tb38">${bk}<b class="nm38" aria-hidden="true">${p.n}</b><button type="button" class="c ${kept ? 'on' : ''}" data-x38="keep" aria-pressed="${kept}" aria-label="${kept ? 'Bỏ lưu' : 'Lưu'}">${icon('bookmark', kept ? 'f' : 'r')}</button><button type="button" class="c" data-x38="menu" aria-haspopup="menu" aria-expanded="${s.over === 'menu'}" aria-label="Tuỳ chọn">${icon('more', 'b')}</button></header>
<div class="roll38"><div class="hero38" ${many ? `role="group" tabindex="0" aria-label="${p.ph.length} ảnh, vuốt ngang để xem"` : ''}>${p.ph.map(x => `<i ${pic(x)}></i>`).join('')}</div>${many ? `<div class="dot38" aria-hidden="true">${p.ph.map((_, i) => `<i class="${i ? '' : 'on'}"></i>`).join('')}</div>` : ''}
<div class="in38"><div class="tt38"><h3>${p.n}</h3>${p.trip ? `<p>${p.trip[0]} ngày, ${cost(p.trip[1])}</p>` : `<button type="button" data-spot38="${p.n}">${icon('pin', 'f')}${p.d[0]}${icon('arrowRight', 'b')}</button>`}${n || p.r ? `<em aria-label="${num38(n || p.r)} sao">${icon('star', 'f')}${num38(n || p.r)}</em>` : ''}</div>
<div class="who38">${face38(p.who)}<span><b>${s.own ? 'Bạn' : p.who}</b>${p.t}</span>${s.own || s.was ? '' : fol37(s.f, p.who).replace('data-fol37', 'data-fol38')}</div>${p.say ? `<p class="say38">${p.say}</p>` : ''}
${m.marks ? `<dl class="mk38">${m.marks.map(([t, k]) => `<div><dt>${t}</dt><dd>${icon('star', 'f')}${k}</dd></div>`).join('')}</dl>` : ''}
${m.plan ? `<section class="pl38"><div class="dy38" role="tablist" aria-label="Các ngày">${m.plan.map((_, i) => `<button type="button" role="tab" aria-selected="${i === s.day}" data-day38="${i}">Ngày ${i + 1}</button>`).join('')}</div><ol>${m.plan[s.day].map(([t, q, i]) => `<li><button type="button" data-spot38="${q}" data-ic="${i}"><time>${t}</time><i>${icon(i, 'd', 'duo')}</i><b>${q}</b>${icon('arrowRight', 'b')}</button></li>`).join('')}</ol></section>
${s.own ? `<p class="avg38">${m.avg ? `${m.avg[1]} người đã chấm bài của bạn` : 'Chưa có đánh giá'}</p>` : `<section class="rt38"><h4>${s.star ? `Bạn chấm ${s.star} sao` : 'Bạn thấy lịch này thế nào?'}</h4><div role="radiogroup" aria-label="Chấm sao">${[1, 2, 3, 4, 5].map(i => `<button type="button" role="radio" aria-checked="${i === s.star}" class="${i <= s.star ? 'on' : ''}" data-star38="${i}" aria-label="${i} sao">${icon('star', 'f')}</button>`).join('')}</div></section>`}` : ''}
<section class="tk38"><h4>${tk.length ? `${tk.length} bình luận` : 'Chưa có bình luận'}</h4>${tk.length ? `<ul>${tk.map(([t, i]) => talk38(t, i, s.f.flag?.has(`${p.n}|${i}`))).join('')}</ul>` : '<p>Hỏi hoặc khen một câu nhé.</p>'}</section></div></div>
<form class="sayf38"><input type="text" maxlength="300" placeholder="Viết bình luận" aria-label="Viết bình luận" value="${s.txt}"><button type="submit" class="go38" aria-label="Đăng bình luận">${icon('arrowUp', 'b')}</button><button type="button" class="${on ? 'on' : ''}" data-x38="like" aria-pressed="${on}" aria-label="Thích, ${p.like + on} lượt">${icon('heart', on ? 'f' : 'r')}${p.like + on}</button><button type="button" data-x38="send" aria-label="Gửi cho bạn bè">${icon('send')}</button></form>${s.kb ? KEYS : ''}${s.snack ? `<div class="snackbar snack20" role="status"><span>${s.snack}</span>${s.undo ? '<button type="button" data-x38="undo">Hoàn tác</button>' : ''}</div>` : ''}${homebar}${over38(s)}`;
};
/* f: thích, lưu, theo dõi dùng chung với bảng tin; was: đã theo dõi từ trước thì không hiện nút */
const layer38 = (n, f, o = {}) => { const p = { ...[...(f.extra || []), ...POSTS].find(x => x.n === n), ...(o.own ? { who: USERNAME } : {}) }, s = { p, f, was: f.fol.has(p.who), talks: [...MORE38[n].talks, ...(f.said?.[n] || [])], day: 0, star: 0, txt: '', over: '', sent: new Set(), days: DAY20, at: 0, ...o }; P38.push(s); return `<div class="b38 ${s.txt ? 'typing' : ''}" data-p="${P38.length - 1}">${page38(s)}</div>`; };
const at38 = (n, o) => `<div class="view ui page sv38">${layer38(n, { like: new Set(), keep: new Set(), fol: new Set(['Hoài An', 'Gia Bảo', 'Mai Phương']) }, o)}</div>`;
const POST38 = [
  ['', at38('Bánh khọt Sao Biển')],
  ['Bài lịch trình', at38('Đà Lạt đi chậm')],
  ['Đang viết bình luận', at38('Bánh khọt Sao Biển', { kb: true, txt: 'Quán mở tới mấy giờ bạn?' })],
  ['Tuỳ chọn', at38('Bánh khọt Sao Biển', { over: 'menu' })],
  ['Hỏi lại trước khi chặn', at38('Bánh khọt Sao Biển', { over: 'block' })],
  ['Gửi cho bạn bè', at38('Bánh khọt Sao Biển', { over: 'send', sent: new Set(['Hoài An']) })],
  ['Bài của mình', at38('Huế cho cả nhà', { own: true, over: 'menu' })],
  ['Hỏi lại trước khi gỡ', at38('Huế cho cả nhà', { own: true, over: 'drop' })],
  ['Bài không còn nữa', at38('Bánh khọt Sao Biển', { gone: 'yes' })],
  ['Đang tải', at38('Bánh khọt Sao Biển', { load: true })]
];
/* SCR-APP-39. Mở từ "Cả chuyến đi" ở SCR-APP-37. Hai bước: chọn chuyến, viết bài. Đăng xong mở SCR-APP-38. Chỉ chuyến đã có lịch mới hiện. Mỗi chuyến: [tên, các điểm đến, ngày, số ngày, chi phí ước tính, ảnh chọn được, lịch, đã đi] */
const TRIP39 = {
  ha: ['Hội An', ['Hội An'], '12/09/2026', 2, 3100000, ['hoianst', 'hoian', 'miquang'], [[['09:00', 'Phố cổ Hội An', 'culture'], ['18:30', 'Thả đèn sông Hoài', 'landscape']], [['08:00', 'Làng rau Trà Quế', 'nature'], ['11:00', 'Chợ Hội An', 'shopping']]], 1],
  hcm: ['TP.HCM', ['TP.HCM'], '10/10/2026', 2, 2800000, ['hcm'], [[['09:00', 'Dinh Độc Lập', 'culture'], ['15:00', 'Bưu điện Thành phố', 'culture']], [['08:30', 'Chợ Bến Thành', 'shopping'], ['10:30', 'Phố đi bộ Nguyễn Huệ', 'landscape']]], 1],
  vt: ['Vũng Tàu', ['Vũng Tàu'], '18/12/2026', 3, 3960000, ['honba', 'haidang', 'tuongchua', 'baisau'], [[['08:30', 'Hải đăng Vũng Tàu', 'landscape'], ['16:00', 'Bãi Sau', 'landscape']], [['08:00', 'Tượng Chúa Kitô Vua', 'culture'], ['15:30', 'Bạch Dinh', 'culture']], [['08:30', 'Hồ Mây Park', 'nature'], ['11:00', 'Bãi Trước', 'landscape']]], 0]
};
const D39 = [], esc39 = t => t.replace(/[&<>"]/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' })[c]), name39 = k => `${TRIP39[k][0]} ${TRIP39[k][3]} ngày`;
const see39 = `<div class="dim" data-x39="shut"></div><div class="low s37" role="dialog" aria-modal="true" aria-labelledby="q39"><h3 id="q39">Mọi người thấy gì?</h3>${[['Có trong bài', 'check', ['Tên bạn, ảnh, tên bài', 'Giờ và nơi trong lịch', 'Chi phí ước tính']], ['Không có trong bài', 'close', ['Email của bạn', 'Người đi cùng', 'Ngân sách, khoản đã chi']]].map(([t, i, l]) => `<div class="see39 ${i === 'check' ? 'yes' : 'no'}"><h4>${t}</h4><ul>${l.map(x => `<li>${icon(i, 'b')}${x}</li>`).join('')}</ul></div>`).join('')}<button type="button" class="btn primary block" data-x39="shut">Đã hiểu</button></div>`;
const quit39 = `<div class="dim"></div><div class="dialog jdlg" role="alertdialog" aria-modal="true" aria-labelledby="q39"><h3 id="q39">Bỏ bài đang viết?</h3><p>Tên bài và cảm nhận sẽ mất.</p><div class="acts"><button type="button" class="btn text" data-x39="shut">Viết tiếp</button><button type="button" class="btn destructive" data-x39="quit">Bỏ bài</button></div></div>`;
const page39 = s => {
  const t = TRIP39[s.k], top = h => `${sysbar}<header class="hd36 hd39"><button type="button" class="c" data-x39="back" aria-label="Quay lại">${icon('back')}</button><h3>${h}</h3></header>`, ks = s.none ? [] : Object.keys(TRIP39), end = `${homebar}${s.over === 'see' ? see39 : s.over === 'quit' ? quit39 : ''}`;
  if (s.load) return `${top('Chọn chuyến')}<div class="roll39" role="status" aria-label="Đang tải chuyến đi"><div class="ls39">${bone('100%', 178, 28).repeat(4)}</div></div>${end}`;
  if (!ks.length) return `${top('Chọn chuyến')}<div class="nil36 nil37"><div class="big29">${mascot('hi')}<h3>Chưa có chuyến để đăng</h3><p>Chuyến có lịch trình rồi mới đăng được.</p></div><button type="button" class="btn primary block">Tạo chuyến đi</button></div>${end}`;
  if (!s.k || s.step === 1) return `${top('Chọn chuyến')}<div class="roll39"><ul class="ls39">${ks.map(k => { const x = TRIP39[k]; return `<li><button type="button" class="tr39" ${pic(x[5][0])} data-k39="${k}"><span><b>${x[0]}</b>${x[7] ? 'Đã đi' : 'Sắp đi'} ${x[2]}, ${x[3]} ngày</span>${icon('arrowRight', 'b')}</button></li>`; }).join('')}</ul></div>${end}`;
  return `${top('Viết bài')}<form class="fm39" novalidate><div class="roll39"><div class="cv39" ${pic(s.ph)}><span><b>${esc39(s.name) || 'Tên bài'}</b>${t[3]} ngày, ${cost(t[4])}</span></div>
<div class="th39" role="radiogroup" aria-label="Ảnh bìa">${t[5].map((x, i) => `<button type="button" role="radio" aria-checked="${x === s.ph}" aria-label="Ảnh ${i + 1}" data-ph39="${x}" ${pic(x)}></button>`).join('')}<button type="button" class="add" data-x39="photo" aria-label="Thêm ảnh từ điện thoại">${icon('camera', 'd', 'duo')}</button></div>
<label class="fd39 ${s.miss ? 'bad' : ''}"><span>Tên bài</span><input type="text" name="name" maxlength="60" value="${esc39(s.name)}" ${s.miss ? 'aria-invalid="true" aria-describedby="e39"' : ''}></label>${s.miss ? `<p class="er39" id="e39" role="alert">${icon('error', 'f')}Đặt tên cho bài nhé.</p>` : ''}
<label class="fd39"><span>Cảm nhận, không bắt buộc</span><textarea name="say" rows="2" maxlength="300" placeholder="Điều bạn thích nhất ở chuyến này">${esc39(s.say)}</textarea></label>
<button type="button" class="who39" data-x39="see" aria-haspopup="dialog">${icon('eye', 'd', 'duo')}<span>Mọi người thấy gì?</span>${icon('arrowRight', 'b')}</button></div>
<div class="give37"><button type="submit" class="btn primary block ${s.busy ? 'busy' : ''}" ${s.busy ? 'aria-disabled="true"' : ''}>${s.busy ? '<span class="spin39" aria-hidden="true"></span>Đang đăng' : 'Đăng bài'}</button></div></form>${end}`;
};
const layer39 = (o = {}) => { const s = { step: o.k ? 2 : 1, k: '', say: '', over: '', ...o }; if (s.k) { s.name ??= name39(s.k); s.ph ??= TRIP39[s.k][5][0]; } D39.push(s); return `<div class="b39" data-d="${D39.length - 1}">${page39(s)}</div>`; };
/* Đưa bài vừa viết vào bảng tin rồi trả về mã bài. Mockup dùng tên làm mã nên bỏ ký tự HTML */
const put39 = (s, f) => { const t = TRIP39[s.k]; let n = s.name.replace(/[&<>"]/g, '').trim() || name39(s.k); while (MORE38[n]) n += '\u00a0'; (f.extra ||= []).unshift({ n, d: t[1], k: 'trip', ph: [s.ph], trip: [t[3], t[4]], who: USERNAME, t: 'Vừa xong', say: esc39(s.say.trim()), like: 0, talk: 0 }); MORE38[n] = { talks: [], plan: t[6] }; return n; };
const at39 = o => `<div class="view ui page sv39">${layer39(o)}</div>`, SAY39 = 'Phố cổ lên đèn đẹp lắm. Nên ở lại một đêm.';
const done39 = () => { const f = { like: new Set(), keep: new Set(), fol: new Set(['Hoài An']) }; return `<div class="view ui page sv38">${layer38(put39({ k: 'ha', name: 'Hội An lên đèn', say: SAY39, ph: 'hoianst' }, f), f, { own: true, snack: 'Đã đăng lên Cộng đồng' })}</div>`; };
const PUB39 = [
  ['', at39()],
  ['Viết bài', at39({ k: 'ha', name: 'Hội An lên đèn', say: SAY39 })],
  ['Chưa có tên bài', at39({ k: 'ha', name: '', miss: true })],
  ['Mọi người thấy gì', at39({ k: 'ha', name: 'Hội An lên đèn', say: SAY39, over: 'see' })],
  ['Đang đăng', at39({ k: 'ha', name: 'Hội An lên đèn', say: SAY39, busy: true })],
  ['Đã đăng', done39()],
  ['Bỏ bài đang viết', at39({ k: 'ha', name: 'Hội An lên đèn', say: SAY39, step: 1, over: 'quit' })],
  ['Chưa có chuyến để đăng', at39({ none: true })],
  ['Đang tải', at39({ load: true })]
];
/* SCR-APP-40. Hỏi một lần cho mỗi tài khoản, trước nội dung đầu tiên: bài đăng hoặc bình luận. why: trip | spot | talk. Câu chữ là mẫu, cần duyệt pháp lý */
const G40 = [], RULE40 = [['camera', 'Ảnh và lời của bạn'], ['heart', 'Không xúc phạm ai'], ['shopping', 'Không quảng cáo, lừa đảo'], ['eyeOff', 'Không lộ thông tin người khác']];
const TERM40 = [['Nội dung của bạn', 'Chỉ đăng ảnh và lời do bạn tự làm, hoặc đã được phép dùng. Bạn chịu trách nhiệm về nội dung mình đăng.'], ['Không được đăng', ['Lời xúc phạm, đe doạ, phân biệt đối xử', 'Hình ảnh bạo lực hoặc khiêu dâm', 'Quảng cáo, lừa đảo, thông tin cố ý sai', 'Số điện thoại, địa chỉ, giấy tờ của người khác', 'Nội dung trái pháp luật Việt Nam']], ['Ai thấy bài của bạn', 'Mọi người dùng ứng dụng đều xem được. Bài hiện ngay khi bạn đăng. Bạn gỡ bài của mình lúc nào cũng được.'], ['Báo cáo và chặn', 'Gặp nội dung không phù hợp, bạn báo cáo bài hoặc chặn người đăng.'], ['Khi vi phạm', 'Bài vi phạm bị ẩn với mọi người, kể cả bạn, và không có thông báo. Người vi phạm có thể bị khoá quyền đăng. <b>Quyền đăng đã khoá thì không mở lại.</b>']];
const page40 = s => s.read
  ? `${sysbar}<header class="hd36"><button type="button" class="c" data-x40="unread" aria-label="Quay lại">${icon('back')}</button><h3>Điều khoản đăng bài</h3></header><div class="roll40" tabindex="0" role="region" aria-label="Điều khoản đăng bài">${TERM40.map(([h, t]) => `<section><h4>${h}</h4>${Array.isArray(t) ? `<ul>${t.map(x => `<li>${icon('close', 'b')}${x}</li>`).join('')}</ul>` : `<p>${t}</p>`}</section>`).join('')}</div>${homebar}`
  : `<div class="dim" data-x40="later"></div><div class="low s37 s40" role="dialog" aria-modal="true" aria-labelledby="q40"><h3 id="q40">Trước khi đăng</h3><ul>${RULE40.map(([i, t]) => `<li><i>${icon(i, 'd', 'duo')}</i>${t}</li>`).join('')}</ul><p class="ban40">Bài vi phạm sẽ bị gỡ. Bạn có thể mất quyền đăng vĩnh viễn.</p><button type="button" class="all40" data-x40="read">Đọc điều khoản đầy đủ${icon('arrowRight', 'b')}</button><button type="button" class="btn primary block" data-x40="ok" ${s.busy ? 'aria-disabled="true"' : ''}>${s.busy ? '<span class="spin39" aria-hidden="true"></span>Đang lưu' : s.why === 'talk' ? 'Đồng ý và gửi bình luận' : 'Đồng ý và tiếp tục'}</button><button type="button" class="btn text block" data-x40="later">Để sau</button></div>${homebar}`;
const layer40 = (o = {}) => { const s = { why: 'trip', ...o }; G40.push(s); return `<div class="b40 ${s.read ? 'read' : ''}" data-g="${G40.length - 1}">${page40(s)}</div>`; };
const on40 = (view, o) => view.replace(/<\/div>$/, `${layer40(o)}</div>`);
const TERMS40 = [
  ['', on40(comm37())],
  ['Đọc điều khoản đầy đủ', on40(comm37(), { read: true })],
  ['Đang lưu', on40(comm37(), { busy: true })],
  ['Trước bình luận đầu tiên', on40(at38('Bánh khọt Sao Biển', { txt: 'Quán mở tới mấy giờ bạn?' }), { why: 'talk' })]
];
/* SCR-APP-41. Mở từ SCR-APP-38: tuỳ chọn của bài hoặc cờ cạnh bình luận. Hai bước: chọn lý do, gửi. at: '' là bài, số là thứ tự bình luận. Danh sách lý do là đề xuất, BRD chưa liệt kê */
const R41 = [], TELL41 = ['Xúc phạm người khác', 'Bạo lực, khiêu dâm', 'Quảng cáo, lừa đảo', 'Lộ thông tin cá nhân', 'Thông tin sai', 'Lý do khác'];
const page41 = s => {
  const other = s.why === 'Lý do khác';
  return `<div class="dim" data-x41="shut"></div><div class="low s37 s41" role="dialog" aria-modal="true" aria-labelledby="q41">${!s.why
    ? `<h3 id="q41">${s.at === '' ? 'Bài' : 'Bình luận'} này có gì không ổn?</h3><ul>${TELL41.map(t => `<li><button type="button" data-why41="${t}">${t}${icon('arrowRight', 'b')}</button></li>`).join('')}</ul>`
    : `<header><button type="button" class="c" data-x41="back" aria-label="Chọn lý do khác">${icon('back')}</button><h3 id="q41">${s.why}</h3></header><form novalidate><label class="fd39 ${s.miss ? 'bad' : ''}"><span>${other ? 'Có chuyện gì vậy?' : 'Kể thêm, không bắt buộc'}</span><textarea name="more" rows="2" maxlength="300" ${s.miss ? 'aria-invalid="true" aria-describedby="e41"' : ''}>${esc39(s.more)}</textarea></label>${s.miss ? `<p class="er39" id="e41" role="alert">${icon('error', 'f')}Viết vài chữ giúp mình nhé.</p>` : ''}
<label class="cut41"><span><b>Chặn luôn ${s.who}</b>Ẩn bài và bình luận của họ</span><input type="checkbox" name="cut" ${s.cut ? 'checked' : ''}></label><button type="submit" class="btn primary block" ${s.busy ? 'aria-disabled="true"' : ''}>${s.busy ? '<span class="spin39" aria-hidden="true"></span>Đang gửi' : 'Gửi báo cáo'}</button><p class="hush41">${s.who} không biết ai đã báo cáo.</p></form>`}</div>${homebar}`;
};
const layer41 = o => { const s = { at: '', why: '', more: '', cut: false, ...o }; R41.push(s); return `<div class="b41" data-r="${R41.length - 1}">${page41(s)}</div>`; };
const on41 = o => at38('Bánh khọt Sao Biển').replace(/<\/div>$/, `${layer41({ who: 'Hoài An', ...o })}</div>`);
const REPORT41 = [
  ['', on41({})],
  ['Gửi báo cáo', on41({ why: 'Quảng cáo, lừa đảo' })],
  ['Lý do khác còn trống', on41({ why: 'Lý do khác', miss: true })],
  ['Đang gửi', on41({ why: 'Quảng cáo, lừa đảo', busy: true, cut: true })],
  ['Đã gửi', at38('Bánh khọt Sao Biển', { snack: 'Đã gửi báo cáo' })],
  ['Bài đã báo cáo', at38('Bánh khọt Sao Biển', { over: 'menu', told: true })],
  ['Báo cáo bình luận', on41({ at: '0', who: 'Gia Bảo' })]
];
/* SCR-APP-56. Mở từ "Một nơi vừa ghé" ở SCR-APP-37. Ba bước: chọn nơi, ảnh và cảm nhận, chấm sao. Máy ảnh và bảng chọn ảnh là của điện thoại, không vẽ. Mỗi nơi: [tên, điểm đến, biểu tượng, loại bài, nhãn, ảnh mẫu, đã có trong chuyến] */
const SPOT56 = [['Phố cổ Hội An', 'Hội An', 'culture', 'see', 'Văn hoá, lịch sử', ['hoianst', 'hoian'], 1], ['Mì Quảng Bếp Phố', 'Hội An', 'restaurant', 'eat', 'Quán ăn', ['miquang', 'hoian'], 1], ['Phố đi bộ Nguyễn Huệ', 'TP.HCM', 'landscape', 'see', 'Tham quan', ['hcm'], 1], ['Hải đăng Vũng Tàu', 'Vũng Tàu', 'landscape', 'see', 'Tham quan', ['haidang', 'nhinhaidang', 'baisau']], ['Bãi Sau', 'Vũng Tàu', 'beach', 'see', 'Biển', ['baisau', 'honba']], ['Biển Mỹ Khê', 'Đà Nẵng', 'beach', 'see', 'Biển', ['mykhe', 'danang']], ['Bánh khọt Sao Biển', 'Vũng Tàu', 'restaurant', 'eat', 'Quán ăn', ['banhkhot']]];
const D56 = [], SIDE56 = { eat: ['Món ăn', 'Giá cả', 'Không gian', 'Phục vụ'], see: ['Cảnh đẹp', 'Sạch sẽ', 'Dễ đi'] }, FEEL56 = ['', 'Không ưng', 'Tạm được', 'Ổn', 'Thích', 'Rất thích'];
const star56 = (n, name, cls = '') => `<div class="${cls}" role="radiogroup" aria-label="${name}">${[1, 2, 3, 4, 5].map(i => `<button type="button" role="radio" aria-checked="${i === n}" class="${i <= n ? 'on' : ''}" data-star56="${i}" data-side56="${cls ? '' : name}" aria-label="${name}, ${i} sao">${icon('star', 'f')}</button>`).join('')}</div>`;
const list56 = s => {
  const q = bare26(s.q.trim()), l = SPOT56.filter(p => q ? bare26(`${p[0]} ${p[1]}`).includes(q) : p[6]);
  return l.length ? `${q ? '' : '<h4>Trong chuyến đi của bạn</h4>'}<ul>${l.map(p => `<li><button type="button" data-spot56="${p[0]}"><i ${pic(p[5][0])}></i><span><b>${p[0]}</b>${p[1]}</span>${icon('arrowRight', 'b')}</button></li>`).join('')}</ul>`
    : `<div class="big29">${mascot('oops')}<h3>${q ? 'Chưa thấy nơi này' : 'Bạn vừa ghé đâu?'}</h3><p>${q ? 'Thử gõ tên ngắn hơn nhé.' : 'Gõ tên nơi đó vào ô tìm.'}</p></div>`;
};
const page56 = s => {
  const p = SPOT56.find(x => x[0] === s.n), top = (h, k) => `${sysbar}<header class="hd36 hd56"><button type="button" class="c" data-x56="back" aria-label="Quay lại">${icon('back')}</button><h3>${h}</h3><small aria-label="Bước ${k} trên 3">${k}/3</small></header>`;
  const end = `${homebar}${s.over ? `<div class="dim"></div><div class="dialog jdlg" role="alertdialog" aria-modal="true" aria-labelledby="q56"><h3 id="q56">Bỏ bài đang viết?</h3><p>Ảnh và cảm nhận sẽ mất.</p><div class="acts"><button type="button" class="btn text" data-x56="stay">Viết tiếp</button><button type="button" class="btn destructive" data-x56="quit">Bỏ bài</button></div></div>` : ''}`;
  if (s.step === 1) return `${top('Bạn vừa ghé đâu?', 1)}<div class="fsearch f56">${icon('search')}<input type="search" name="q" aria-label="Tìm nơi vừa ghé" placeholder="Tên quán, bãi biển, chùa" value="${esc39(s.q)}"><button type="button" class="iconbtn wipe" data-x56="wipe" aria-label="Xoá từ khoá" ${s.q ? '' : 'hidden'}>${icon('close', 'b')}</button></div><div class="roll56 ls56" ${s.load ? 'role="status" aria-label="Đang tải nơi đã ghé"' : ''}>${s.load ? bone('100%', 84, 26).repeat(4) : list56(s)}</div>${end}`;
  if (s.step === 2) return `${top(p[0], 2)}${s.ph.length ? `<div class="roll56"><div class="cv56" ${pic(s.ph[s.at])}><button type="button" class="c" data-x56="drop" aria-label="Bỏ ảnh ${s.at + 1}">${icon('delete')}</button></div><div class="th39" role="radiogroup" aria-label="Ảnh của bạn">${s.ph.map((x, i) => `<button type="button" role="radio" aria-checked="${i === s.at}" aria-label="Ảnh ${i + 1}" data-at56="${i}" ${pic(x)}></button>`).join('')}${s.ph.length < 5 ? `<button type="button" class="add" data-x56="photo" aria-label="Thêm ảnh">${icon('camera', 'd', 'duo')}</button>` : ''}</div>
<label class="fd39"><span>Cảm nhận, không bắt buộc</span><textarea name="say" rows="2" maxlength="300" placeholder="Có gì đáng nhớ ở đây?">${esc39(s.say)}</textarea></label></div><div class="give37"><button type="button" class="btn primary block" data-x56="next">Tiếp tục</button></div>`
    : `<div class="roll56 no56"><div class="big29">${mascot('hi')}<h3>Thêm một tấm ảnh nhé</h3><p>Tối đa 5 ảnh.</p></div></div><div class="give37 two56"><button type="button" class="btn primary block" data-x56="photo">${icon('camera', 'b')}Chụp ảnh</button><button type="button" class="btn tonal block" data-x56="photo">Chọn ảnh có sẵn</button></div>`}${end}`;
  return `${top('Bạn thấy sao?', 3)}<div class="roll56 st56"><div class="of56"><i ${pic(s.ph[0])}></i><b>${p[0]}</b></div>${star56(s.star, 'Chấm chung', 'all56')}<p class="say56 ${s.miss ? 'bad' : ''}" ${s.miss ? 'role="alert"' : 'aria-live="polite"'}>${s.miss ? `${icon('error', 'f')}Chấm sao trước nhé.` : FEEL56[s.star] || 'Bấm vào sao để chấm'}</p>${s.star ? `<section class="side56"><h4>Chấm thêm, không bắt buộc</h4>${SIDE56[p[3]].map(t => `<div><span>${t}</span>${star56(s.marks[t] || 0, t)}</div>`).join('')}</section>` : ''}</div><div class="give37"><button type="button" class="btn primary block" data-x56="post" ${s.busy ? 'aria-disabled="true"' : ''}>${s.busy ? '<span class="spin39" aria-hidden="true"></span>Đang đăng' : 'Đăng bài'}</button></div>${end}`;
};
const layer56 = (o = {}) => { D56.push({ step: 1, q: '', n: '', ph: [], at: 0, say: '', star: 0, marks: {}, ...o }); return `<div class="b56" data-c="${D56.length - 1}">${page56(D56[D56.length - 1])}</div>`; };
const put56 = (s, f) => { const p = SPOT56.find(x => x[0] === s.n), marks = SIDE56[p[3]].filter(t => s.marks[t]).map(t => [t, s.marks[t]]); let n = s.n; while (MORE38[n]) n += '\u00a0'; (f.extra ||= []).unshift({ n, d: [p[1]], k: p[3], ph: [...s.ph], r: s.star, who: USERNAME, t: 'Vừa xong', say: esc39(s.say.trim()), like: 0, talk: 0 }); MORE38[n] = { ic: p[2], tag: p[4], marks: marks.length ? marks : null, talks: [] }; return n; };
const at56 = o => `<div class="view ui page sv56">${layer56(o)}</div>`, MI56 = { n: 'Mì Quảng Bếp Phố', ph: ['miquang', 'hoian'], say: 'Nước dùng đậm, phần nhiều. Nên đi sớm kẻo đông.' }, MI56S = { ...MI56, star: 4, marks: { 'Món ăn': 5, 'Giá cả': 4 } };
const done56 = () => { const f = { like: new Set(), keep: new Set(), fol: new Set() }; return `<div class="view ui page sv38">${layer38(put56(MI56S, f), f, { own: true, snack: 'Đã đăng lên Cộng đồng' })}</div>`; };
const SPOTS56 = [
  ['', at56()],
  ['Đang tìm nơi', at56({ q: 'bien' })],
  ['Không tìm thấy nơi', at56({ q: 'quán cô Ba' })],
  ['Chưa có ảnh', at56({ step: 2, n: MI56.n })],
  ['Có ảnh và cảm nhận', at56({ step: 2, ...MI56 })],
  ['Chấm sao', at56({ step: 3, ...MI56 })],
  ['Chấm thêm từng mặt', at56({ step: 3, ...MI56S })],
  ['Chưa chấm sao', at56({ step: 3, ...MI56, miss: true })],
  ['Đang đăng', at56({ step: 3, ...MI56S, busy: true })],
  ['Đã đăng', done56()],
  ['Bỏ bài đang viết', at56({ ...MI56, over: true })],
  ['Đang tải', at56({ load: true })]
];
/* SCR-APP-42, sửa hồ sơ. Mỗi mục một bảng riêng, lưu ngay mục đó. Sở thích, đi lại, kiểu đi, ngân sách, tuổi theo `travel-profile`; tên và ảnh chờ backend (DQ-30) */
const WAY44 = [['Tiết kiệm', 'Chi ít, vẫn đủ vui'], ['Cân bằng', 'Vừa túi tiền, vừa thoải mái'], ['Thoải mái', 'Ưu tiên tiện nghi']];
const pick44 = (s, k, l) => `<ul class="pk44">${l.map(([t, d, i]) => `<li><button type="button" data-set44="${t}" aria-pressed="${s[k] === t}">${i ? `<i>${icon(i, 'd', 'duo')}</i>` : ''}<span><b>${t}</b>${d}</span>${s[k] === t ? icon('check', 'b') : ''}</button></li>`).join('')}</ul>${s[k] ? '<button type="button" class="btn text block" data-set44="">Bỏ chọn</button>' : ''}`;
const num44 = (s, name, unit, max) => `<label class="m50 ${s.miss ? 'bad' : ''}"><input name="val" inputmode="numeric" autocomplete="off" aria-label="${name}" maxlength="${max}" placeholder="0" value="${s.val}" ${s.miss ? 'aria-invalid="true" aria-describedby="e44"' : ''}><span>${unit}</span></label>`;
const miss44 = s => s.miss ? `<p class="er39" id="e44" role="alert">${icon('error', 'f')}${s.miss}</p>` : '';
const open44 = { name: 'Tên của bạn', face: 'Ảnh của bạn', like: 'Bạn thích gì?', go: 'Bạn hay đi lại bằng gì?', way: 'Bạn thích đi kiểu nào?', m: 'Ngân sách mỗi chuyến', age: 'Tuổi của bạn' };
const low44 = s => {
  const save = `<button type="submit" class="btn primary block" ${s.busy ? 'aria-disabled="true"' : ''}>${s.busy ? '<span class="spin39" aria-hidden="true"></span>Đang lưu' : 'Lưu'}</button>`, k = s.low;
  const body = k === 'name' ? `<label class="fd39 ${s.miss ? 'bad' : ''}"><span>Tên</span><input type="text" name="val" maxlength="40" autocomplete="name" value="${esc39(s.val)}" ${s.miss ? 'aria-invalid="true" aria-describedby="e44"' : ''}></label>${miss44(s)}<p class="nt44">Bạn đi cùng và Cộng đồng thấy tên này.</p>${save}`
    : k === 'face' ? `<ul class="pk44"><li><button type="button" data-face44="pick"><i>${icon('camera', 'd', 'duo')}</i><span><b>Chọn ảnh trong điện thoại</b></span></button></li>${s.ph ? `<li><button type="button" data-face44=""><i class="hat44">${AVATAR}</i><span><b>Dùng hình nón lá</b></span></button></li>` : ''}</ul>`
    : k === 'like' ? `<div class="lk44">${T12.like.map(([x, t]) => `<button type="button" data-like44="${x}" aria-pressed="${s.val.includes(x)}">${icon(x, 'd', 'duo')}${t}</button>`).join('')}</div>${save}`
    : k === 'go' ? pick44(s, 'go', T12.local.map(t => [t, '', GO44[t][0]]))
    : k === 'way' ? pick44(s, 'way', WAY44)
    : k === 'm' ? `${num44(s, 'Ngân sách mỗi chuyến', 'đ', 11)}${miss44(s)}<p class="nt44">Để trống nếu chưa chắc.</p>${save}`
    : `${num44(s, 'Tuổi', 'tuổi', 3)}${miss44(s)}<p class="nt44">Chỉ mình bạn thấy. Để trống cũng được.</p>${save}`;
  return `<div class="dim" data-x44="shut"></div><form class="low s37 s44" novalidate role="dialog" aria-modal="true" aria-labelledby="q44"><header><h3 id="q44">${open44[k]}</h3><button type="button" class="x44" data-x44="x" aria-label="Đóng">${icon('close')}</button></header>${body}</form>`;
};
const at42 = (me, set = true) => acct({ me, set });
const ACCOUNT = [
  ['', acct()],
  ['Email chưa xác minh', acct({ verify: true })],
  ['Người mới, chưa có tên', acct({ named: false, n: 0 })],
  ['Hỏi lại khi đăng xuất', acct({ set: true, end: true, over: aask })],
  ['Đang tải', acct({ load: true })],
  null,
  ['Giải thích trước khi xin quyền', acct({ set: true, over: pask('bell') })],
  ['Máy đang chặn quyền', acct({ set: true, off: true })],
  ['Đổi tên', at42({ low: 'name', val: USERNAME }, false)],
  ['Chưa nhập tên', acct({ named: false, n: 0, me: { low: 'name', miss: 'Nhập tên của bạn.' } })],
  ['Đổi ảnh', at42({ low: 'face', ph: 'palms' }, false)],
  ['Chọn sở thích', at42({ low: 'like', val: ['beach', 'restaurant', 'camera'] })],
  ['Chọn cách đi lại', at42({ low: 'go' })],
  ['Chọn kiểu đi', at42({ low: 'way' })],
  ['Nhập ngân sách', at42({ low: 'm', val: '5.000.000' })],
  ['Tuổi chưa hợp lệ', at42({ low: 'age', val: '12', miss: 'Tuổi chưa hợp lệ. Nhập từ 18 đến 120.' })],
  ['Đã lưu', at42({ like: ['beach', 'restaurant', 'camera'], snack: 'Đã lưu' })],
  ['Cài đặt', acct({ set: true })],
  ['Bản đồ nơi đã đi', acct({ big: true })],
  ['Chọn một nơi trên bản đồ', acct({ big: true, me: { at: 0 } })],
  ['Chuyến đi đã qua', acct({ end: true, me: { tab: 'trip' } })]
];
/* Màn đã thiết kế: mã màn → các trạng thái, trạng thái đầu là màn chính */
const DONE = {
  '01': [['', `<button type="button" class="view splash play" aria-label="Splash, bấm để xem lại chuyển động">${splash()}</button>`], ['Chờ quá 3 giây', `<div class="view splash">${splash(true)}</div>`]],
  '02': [['', `<div class="view ui intro play">${intro(1, art1, 'Kể chuyến đi bạn muốn', 'Chọn nơi đến, ngày đi, số người và ngân sách.')}</div>`]],
  '03': [['', `<div class="view ui intro play">${intro(2, art2, 'AI đề xuất, bạn so sánh', 'Tối đa ba phương án, có lịch từng ngày và chi phí.')}</div>`]],
  '04': [['', `<div class="view ui intro play">${intro(3, art3, 'Bạn chọn, bạn sửa', 'Đổi giờ, đổi nơi, đổi&nbsp;quán lúc nào cũng được.')}</div>`]],
  '05': LOGIN,
  '53': SIGNUP,
  '54': FORGOT,
  '55': VERIFY,
  '09': [['', legal()], ['Tab Quyền riêng tư', legal(1)], ['Đang tải', legal(0, true)]],
  '10': [['', gterms()], ['Cuối trang, đã đánh dấu', gterms({ end: true, agree: true })], ['Bấm nút khi chưa đánh dấu', gterms({ end: true, mood: 'oops', err: NEED })], ['Đang tải', gterms({ end: true, mood: 'think', agree: true, busy: true })]],
  '11': JOURNEY,
  '12': TRIP,
  '13': ROUND,
  '14': STAY,
  '16': WAIT,
  '17': FAILS,
  '18': LIMITS,
  '19': COMPARE,
  '20': ITIN,
  '21': MAPS,
  '22': COSTS,
  '23': SPEND,
  '24': PLACES24,
  '25': EDITS,
  '26': PICKS,
  '27': LEGS27,
  '28': CHANGE,
  '29': TUNE,
  '30': REPORT,
  '31': RAIN,
  '32': GONE,
  '33': NEARBY,
  '34': TEAM,
  '50': ITEM,
  '35': DEBT,
  '36': SAVED36,
  '37': COMM37,
  '38': POST38,
  '39': PUB39,
  '56': SPOTS56,
  '40': TERMS40,
  '41': REPORT41,
  '49': INVITE,
  '15': CHAT,
  '42': ACCOUNT,
  '51': [['', home.soon()], ['Người mới', home.fresh()], ['Có phương án chờ chọn', home.pick()], ['AI đang xếp lịch', home.making()], ['Đang đi', home.going()], ['Đang đi, hết lịch hôm nay', home.done()], ['Đang tải', home.load()], null, null, ['Sắp đi, mở lịch sắp tới', home.soon(true)], ['Đang đi, mở lịch hôm nay', home.going(true)]],
  '52': [['', explore()], ['Đang gõ tìm', finder('bai', true)], ['Không tìm thấy', finder('thủy cung')], ['Đang tải', explore({ load: true })], ['Khi có Đã lưu, Cộng đồng', explore({ later: true })], ['Thêm vào chuyến', explore({ sheet: addSheet('vungtau', 'Hồ Mây Park') })], ['Bản đồ', mapPage()], ['Mở một nhóm', setPage], ['Chưa có chuyến tới nơi đó', explore({ d: 'hanoi', sheet: addSheet('hanoi', 'Chùa Trấn Quốc') })], ['Đã thêm', asHad(explore({ snack: added(2) }), 'vungtau', 'Hồ Mây Park', 2)], ['Chọn nơi khác', explore({ sheet: Places.overlay('vungtau') })], ['Nơi chưa có ảnh', explore({ d: 'phuquoc' })]]
};
/* Mỗi khung một mã: khung chính là SCR-APP-51, các khung sau là 51b, 51c… Mã đã đặt thì không dùng lại: bỏ một khung thì thay bằng null để các khung sau giữ nguyên mã */
const code = (no, k) => `SCR-APP-${no}${k ? String.fromCharCode(97 + k) : ''}`;
const shot = ([no, name]) => `<div class="col ${(DONE[no] || []).length > 2 ? 'many' : ''}" style="--n:${Math.min((DONE[no] || []).length, 4)}" id="scr-app-${no}">${(DONE[no] || [['', '<div class="view todo"></div>']]).map((f, k) => f && `<figure class="shot ${k ? 'more' : ''}" ${k ? `id="${code(no, k).toLowerCase()}"` : ''}><figcaption><b>${code(no, k)}</b>${f[0] || name}</figcaption>${f[1]}</figure>`).filter(Boolean).join('')}</div>`;
document.getElementById('board').innerHTML = FLOWS.map(([t, l]) => `<section class="flow"><h2>${t}</h2><div class="row">${l.map(shot).join('')}</div></section>`).join('');
/* Nút con mắt đổi hiện hoặc ẩn mật khẩu */
document.addEventListener('click', e => { const b = e.target.closest('.seen'); if (!b) return; if (b.closest('.banner')) return b.closest('.banner').remove(); const i = b.previousElementSibling, show = i.type === 'password'; i.type = show ? 'text' : 'password'; b.innerHTML = icon(show ? 'eyeOff' : 'eye'); b.setAttribute('aria-label', show ? 'Ẩn mật khẩu' : 'Hiện mật khẩu'); });
document.addEventListener('click', e => { const v = e.target.closest('button.splash,[data-replay]')?.closest('.view'); if (v) { v.classList.remove('play'); void v.offsetWidth; v.classList.add('play'); } });
/* SCR-APP-09: đổi tab; mục lục cuộn trong khung máy, không cuộn cả artboard */
document.addEventListener('click', e => {
  const t = e.target.closest('.legal [role=tab]'), a = e.target.closest('.legal details a');
  if (t) { const v = t.closest('.view'); v.querySelectorAll('[role=tab]').forEach(b => b.setAttribute('aria-selected', b === t)); v.querySelectorAll('article').forEach(p => { p.hidden = p.id !== t.getAttribute('aria-controls'); }); v.querySelector('.scroll').scrollTop = 0; }
  if (a) { e.preventDefault(); const to = document.getElementById(a.hash.slice(1)), box = a.closest('.scroll'); box.scrollTop += to.getBoundingClientRect().top - box.getBoundingClientRect().top - 16; }
});
/* SCR-APP-10: các khung xem cuối trang mở sẵn ở cuối */
const toEnd = () => document.querySelectorAll('.gterms [data-end]').forEach(b => { b.scrollTop = b.scrollHeight; });
toEnd(); document.fonts.ready.then(toEnd);
/* Bấm nút khi chưa đánh dấu: cuộn tới ô đồng ý và báo; đánh dấu thì lỗi tự mất */
const setAgree = (v, err, agree) => { v.querySelector('.agree').outerHTML = gAgree({ id: `t${++nG}`, agree, err }); v.querySelector('.sign .mc').outerHTML = mascot(err ? 'oops' : 'hi'); };
document.addEventListener('click', e => {
  const b = e.target.closest('.gterms .go-on'), v = b?.closest('.view'); if (!b || b.classList.contains('busy') || v.querySelector('.agree input').checked) return;
  setAgree(v, NEED, false); const box = v.querySelector('.scroll');
  v.querySelector('.agree input').focus({ preventScroll: true });
  box.scrollTo({ top: box.scrollHeight, behavior: matchMedia('(prefers-reduced-motion:reduce)').matches ? 'auto' : 'smooth' });
});
document.addEventListener('change', e => { const v = e.target.closest('.gterms'); if (v && e.target.checked && v.querySelector('.agree.error')) { setAgree(v, '', true); v.querySelector('.agree input').focus({ preventScroll: true }); } });
/* SCR-APP-51b: banner tự chạy, chỉ khi đang thấy trên màn; tắt hiệu ứng thì đứng yên, vẫn vuốt được */
document.querySelectorAll('.promo').forEach(b => {
  const tr = b.querySelector('.track'), pp = b.querySelector('.pp'), calm = matchMedia('(prefers-reduced-motion:reduce)'), n = tr.children.length;
  let run = !calm.matches, seen = false;
  const at = () => Math.round(tr.scrollLeft / tr.clientWidth);
  const set = r => { run = r; pp.innerHTML = icon(r ? 'pause' : 'play', 'f'); pp.setAttribute('aria-label', r ? 'Dừng banner' : 'Chạy banner'); };
  set(run);
  pp.addEventListener('click', () => set(!run));
  ['pointerdown', 'wheel', 'focusin'].forEach(e => tr.addEventListener(e, () => set(false), { passive: true }));
  tr.addEventListener('scroll', () => { b.classList.toggle('lite', tr.children[at()].matches('.sun')); b.querySelectorAll('.pg i').forEach((d, k) => d.classList.toggle('on', k === at())); }, { passive: true });
  new IntersectionObserver(([e]) => { seen = e.isIntersecting; }, { threshold: .6 }).observe(tr);
  setInterval(() => { if (run && seen && !document.hidden) tr.scrollTo({ left: (at() + 1) % n * tr.clientWidth, behavior: calm.matches ? 'auto' : 'smooth' }); }, 5000);
});
document.addEventListener('click', e => e.target.closest('.camp .off')?.parentElement.remove());
/* Mũi tên xuống trên thanh Trợ lý AI: bấm thì mở hoặc đóng danh sách chuyến; chạm ra ngoài hoặc phím Esc thì đóng */
const setCombo = (c, on) => { c.classList.toggle('open', on); c.querySelector('.more').setAttribute('aria-expanded', on); };
document.addEventListener('click', e => {
  const b = e.target.closest('.combo .more'), v = e.target.closest('.view');
  if (b) { e.preventDefault(); const c = b.closest('.combo'); return setCombo(c, !c.classList.contains('open')); }
  if (v && !e.target.closest('.combo')) v.querySelectorAll('.combo.open').forEach(c => setCombo(c, false));
});
document.addEventListener('keydown', e => { const c = e.key === 'Escape' && e.target.closest('.combo.open'); if (c) { setCombo(c, false); c.querySelector('.more').focus(); } });
/* SCR-APP-15: nút "..." mở Chép, Báo cáo; chạm ra ngoài hoặc phím Esc thì đóng */
const closeDots = v => v.querySelectorAll('.dot3[aria-expanded=true]').forEach(b => b.setAttribute('aria-expanded', false));
document.addEventListener('click', e => { const v = e.target.closest('.chat'), b = e.target.closest('.dot3'); if (!v) return; const on = b && b.getAttribute('aria-expanded') === 'false'; closeDots(v); if (on) b.setAttribute('aria-expanded', true); });
document.addEventListener('keydown', e => { const v = e.key === 'Escape' && e.target.closest('.chat'), b = v && v.querySelector('.dot3[aria-expanded=true]'); if (b) { closeDots(v); b.focus(); } });
/* Cuộc trò chuyện luôn đứng ở câu mới nhất */
const chatEnd = () => document.querySelectorAll('.chat .scroll').forEach(b => { if (b.querySelector('.msg')) b.scrollTop = b.scrollHeight; });
chatEnd(); document.fonts.ready.then(chatEnd);
/* SCR-APP-52: tìm không dấu; đổi điểm đến; mở và đóng bảng thêm vào chuyến; ghim và thẻ trên bản đồ đi cùng nhau */
const seeAgain = v => {
  const q = v.querySelector('.fsearch input'), l = v.querySelector('.flist'); if (!l || !q) return;
  l.innerHTML = seeList(v.dataset.d, v.querySelector('.fcats [aria-pressed=true]').dataset.f, q.value.trim().length > 1 ? q.value : ''); v.querySelector('.fsearch .wipe').hidden = !q.value;
};
const shutSheet = v => v.querySelectorAll('.dim,.sheet.low').forEach(x => x.remove());
const putSheet = (v, n, day, to) => { shutSheet(v); v.querySelector('.fsnack')?.remove(); v.insertAdjacentHTML('beforeend', addSheet(v.dataset.d, n, day)); v.querySelector(to).focus({ preventScroll: true }); };
const seePlace = (v, d) => { v.dataset.d = d; const r = v.querySelector('.roll'); r.innerHTML = guide(d, !!v.querySelector('.doors')); r.scrollTop = 0; };
document.addEventListener('input', e => { const v = e.target.closest('.find'), o = v && e.target.closest('.one'); if (o) { const q = e.target.value.trim(); o.querySelector('.rg').hidden = !!q; o.querySelector('.sl').innerHTML = Places.list({ d: [v.dataset.d], q, r: '', one: 1 }); } else if (v) seeAgain(v); });
document.addEventListener('keydown', e => { const v = e.key === 'Escape' && e.target.closest('.find'); if (!v) return; const o = v.querySelector('.one'); if (o) { o.remove(); v.querySelector('.any').focus({ preventScroll: true }); } else shutSheet(v); });
document.addEventListener('click', e => {
  const v = e.target.closest('.find'), b = e.target.closest('button,.dim'); if (!v || !b) return;
  const q = v.querySelector('.fsearch input'), s = b.closest('.sheet');
  if (b.matches('.wipe')) { q.value = ''; q.focus(); seeAgain(v); }
  else if (b.matches('.fcats button')) { [...b.parentElement.children].forEach(x => x.setAttribute('aria-pressed', x === b)); seeAgain(v); }
  else if (b.matches('.any')) { v.insertAdjacentHTML('beforeend', Places.overlay(v.dataset.d)); v.querySelector('.sr input').focus({ preventScroll: true }); }
  else if (b.closest('.sr')) { const o = b.closest('.one'); if (b.dataset.d) { o.remove(); seePlace(v, b.dataset.d); v.querySelector('.any').focus({ preventScroll: true }); } else if ('shut' in b.dataset) { o.remove(); v.querySelector('.any')?.focus({ preventScroll: true }); } else if ('r' in b.dataset) { b.parentElement.querySelectorAll('button').forEach(x => x.setAttribute('aria-pressed', x === b)); o.querySelector('.sl').innerHTML = Places.list({ d: [v.dataset.d], q: '', r: b.dataset.r, one: 1 }); o.querySelector('.sl').scrollTop = 0; } }
  else if (b.matches('.other button')) { seePlace(v, b.dataset.d); }
  else if (b.matches('.plus,.plus-in')) putSheet(v, b.dataset.n, 2, '.sheet .btn');
  else if (b.matches('[data-day]')) putSheet(v, s.dataset.n, +b.dataset.day, '.sheet [aria-pressed=true]');
  else if (b.matches('.dim,.shut')) shutSheet(v);
  else if (b.matches('.add')) { const d = s.querySelector('[aria-pressed=true]').dataset.day, n = s.dataset.n, li = [...v.querySelectorAll('.see .plus')].find(x => x.dataset.n === n)?.parentElement; shutSheet(v); if (li) li.outerHTML = seeRow([...Array.from({ length: 7 }, (_, k) => SEE[v.dataset.d][1].find(y => y[1] === n)[k]), d]); v.insertAdjacentHTML('beforeend', added(d)); }
  else if (b.matches('.pinx')) { const r = v.querySelector('.peek'), k = [...v.querySelectorAll('.pinx')].indexOf(b); r.scrollTo({ left: r.children[k].offsetLeft - 16, behavior: matchMedia('(prefers-reduced-motion:reduce)').matches ? 'auto' : 'smooth' }); }
});
document.querySelectorAll('.peek').forEach(r => r.addEventListener('scroll', () => {
  const w = r.children[1].offsetLeft - r.children[0].offsetLeft, k = r.scrollLeft + r.clientWidth >= r.scrollWidth - 2 ? r.children.length - 1 : Math.round(r.scrollLeft / w);
  r.closest('.view').querySelectorAll('.pinx').forEach((p, i) => p.classList.toggle('on', i === k));
}, { passive: true }));
document.querySelectorAll('.guide .roll').forEach(r => r.addEventListener('scroll', () => r.closest('.view').classList.toggle('plainbar', r.scrollTop > 220), { passive: true }));

/* SCR-APP-11: mở tuỳ chọn, gạt trạng thái, hỏi lại rồi xoá; chạm ra ngoài hoặc phím Esc thì đóng */
const jshut = v => v.querySelectorAll('.dim,.sheet.low,.jdlg').forEach(x => x.remove());
const jshow = (v, html, to) => { jshut(v); v.querySelector('.fsnack')?.remove(); v.insertAdjacentHTML('beforeend', html); if (to) v.querySelector(to).focus({ preventScroll: true }); };
document.addEventListener('keydown', e => { const v = e.key === 'Escape' && e.target.closest('.trips'); if (v) jshut(v); });
document.addEventListener('click', e => {
  const v = e.target.closest('.trips'), b = e.target.closest('button,.dim'); if (!v || !b) return;
  if (b.matches('.jdots')) jshow(v, jsheet(b.dataset.id, v.dataset.m === 'team' && b.dataset.id === 'dl'), '.jact');
  else if (b.matches('.ask') && b.matches('.jact')) jshow(v, jask(b.dataset.id), '.keep');
  else if (b.matches('.dim,.keep')) jshut(v);
  else if (b.matches('.jseg button,.jgo')) {
    v.querySelector('.fsnack')?.remove(); v.dataset.on = b.dataset.g; const r = v.querySelector('.roll'), from = v.querySelector('.jseg').style.getPropertyValue('--k');
    r.innerHTML = jbody(v.dataset.m, v.dataset.out.split('|').filter(Boolean), b.dataset.g); r.scrollTop = 0;
    const s = v.querySelector('.jseg'), to = s.style.getPropertyValue('--k'); s.style.setProperty('--k', from); s.offsetWidth; s.style.setProperty('--k', to); s.querySelector('[aria-selected=true]').focus({ preventScroll: true });
  }
  else if (b.matches('.kill')) { const out = [...v.dataset.out.split('|').filter(Boolean), b.dataset.id]; v.dataset.out = out.join('|'); v.querySelector('.roll').innerHTML = jbody(v.dataset.m, out, v.dataset.on); jshow(v, jgone(b.dataset.id)); }
});

/* SCR-APP-42: hỏi lại trước khi đăng xuất, giải thích trước khi xin quyền */
const end42 = () => document.querySelectorAll('.acct.end .sr42,.acct.end .roll').forEach(r => { r.scrollTop = r.scrollHeight; }); end42();
const aShut = v => v.querySelectorAll('.dim,.jdlg').forEach(x => x.remove());
document.addEventListener('keydown', e => { const v = e.key === 'Escape' && e.target.closest('.acct'); if (v && v.querySelector('.jdlg')) { const k = v.querySelector('.jdlg').dataset.ask; aShut(v); (k ? v.querySelector(`.switch[data-k="${k}"]`) : v.querySelector('.aout')).focus({ preventScroll: true }); } });
document.addEventListener('click', e => {
  const v = e.target.closest('.acct'); if (!v || e.target.closest('.l44')) return;
  if (e.target.closest('.aout')) { aShut(v); v.insertAdjacentHTML('beforeend', aask); v.querySelector('.jdlg .text').focus({ preventScroll: true }); }
  else if (e.target.matches('.switch') && e.target.checked && !e.target.dataset.ok) { e.preventDefault(); aShut(v); v.insertAdjacentHTML('beforeend', pask(e.target.dataset.k)); v.querySelector('.jdlg .primary').focus({ preventScroll: true }); }
  else if (e.target.closest('.dim,.jdlg .btn')) {
    const k = v.querySelector('.jdlg').dataset.ask, yes = e.target.closest('.primary'); aShut(v);
    if (k && yes) { const s = v.querySelector(`.switch[data-k="${k}"]`); s.checked = true; s.dataset.ok = 1; }
  }
});
/* SCR-APP-16: khung chính tự đi qua bốn chặng một lần khi đang thấy trên màn; chạm vào phần ảnh để xem lại. Chỉ để duyệt mockup */
document.querySelectorAll('.wait16[data-run]').forEach(v => {
  let n = 0, t = 0;
  const show = () => {
    const d = document.createElement('div'); d.innerHTML = waiting({ step: n }); const w = d.firstChild, a = v.querySelector('.trek>span'), b = w.querySelector('.trek>span');
    v.querySelectorAll('.trek>svg path,.trek>svg circle').forEach((p, k) => p.setAttribute('class', w.querySelectorAll('.trek>svg path,.trek>svg circle')[k].getAttribute('class') || ''));
    a.style.cssText = b.style.cssText; if (n > 3 || !n) a.innerHTML = b.innerHTML;
    ['h3', '.whero>p', '.wbody'].forEach(q => { const o = v.querySelector(q), x = w.querySelector(q); if (o.innerHTML !== x.innerHTML) o.innerHTML = x.innerHTML; }); seeNow();
  };
  const play = () => { clearInterval(t); n = 0; show(); t = setInterval(() => { if (document.hidden) return; n += 1; show(); if (n > 3) clearInterval(t); }, 2600); };
  v.querySelector('.whero').addEventListener('click', play);
  const eye = new IntersectionObserver(([e]) => { if (e.isIntersecting) { eye.disconnect(); play(); } }, { threshold: .6 }); eye.observe(v);
});
/* Chữ lớn: bốn chặng cuộn riêng, chặng đang làm luôn thấy được */
const seeNow = () => document.querySelectorAll('.wait16 .now').forEach(l => { const o = l.parentElement; o.scrollTop = l.offsetTop - o.offsetTop - (o.clientHeight - l.offsetHeight) / 2; });
seeNow(); document.fonts.ready.then(seeNow);
/* SCR-APP-17: Thử lại chỉ gửi một lần; bản thật chuyển sang SCR-APP-16 */
document.addEventListener('click', e => { const b = e.target.closest('.fail17 [data-again]'); if (!b || b.dataset.busy) return; const t = b.textContent; b.dataset.busy = 1; b.textContent = 'Đang gửi…'; setTimeout(() => { b.textContent = t; delete b.dataset.busy; }, 1500); });
/* SCR-APP-18: khung chính đếm ngược khi đang thấy trên màn, về 0 thì đổi sang Tạo tiếp được rồi */
const countdown = () => document.querySelectorAll('.lim18[data-left]').forEach(b => {
  let n = +b.dataset.left, t = 0;
  const tick = () => { n -= 1; if (n <= 0) { clearInterval(t); b.innerHTML = limitIn('ready'); b.setAttribute('aria-label', LIM.ready[1]); return; } b.querySelector('.clock').textContent = mmss(n); b.querySelector('.on').style.strokeDashoffset = 60 - Math.min(n, 60); };
  const eye = new IntersectionObserver(([e]) => { if (e.isIntersecting) { eye.disconnect(); t = setInterval(() => { if (!document.hidden) tick(); }, 1000); } }, { threshold: .9 }); eye.observe(b);
});
addEventListener('load', countdown); // chờ bieu-mau.js điền xong các khung
/* SCR-APP-19: đổi lịch bằng nút giá, vuốt ngang trên thẻ hoặc phím mũi tên; mở và đóng tuỳ chọn, chạm ra ngoài hoặc phím Esc thì đóng */
const shut19 = v => v.querySelectorAll('.menu19').forEach(m => { m.previousElementSibling.setAttribute('aria-expanded', false); m.remove(); });
const turn19 = (v, to, focus) => { const c = C19[v.dataset.c], t = [...v.querySelectorAll('.tabs19 button')], was = t.findIndex(b => b.getAttribute('aria-selected') === 'true'); if (to === was || !c.list[to] || !t.length) return; t.forEach((b, k) => b.setAttribute('aria-selected', k === to)); v.querySelector('.plan19').outerHTML = planCard(c, to); v.querySelector('.plan19').classList.add(to > was ? 'fromR' : 'fromL'); if (focus) t[to].focus(); };
const at19 = v => [...v.querySelectorAll('.tabs19 button')].findIndex(b => b.getAttribute('aria-selected') === 'true');
document.addEventListener('click', e => { const v = e.target.closest('.cmp19'); if (!v) return; const t = e.target.closest('.tabs19 button'), b = e.target.closest('.dots'), was = b && b.getAttribute('aria-expanded') === 'true'; shut19(v); if (t) turn19(v, +t.dataset.k); if (b && !was) { b.setAttribute('aria-expanded', true); b.insertAdjacentHTML('afterend', menu19); } });
document.addEventListener('keydown', e => { const v = e.target.closest?.('.cmp19'); if (!v) return; if (e.key === 'Escape') { const b = v.querySelector('.dots[aria-expanded=true]'); shut19(v); b?.focus(); } if (e.target.closest('.tabs19') && /^Arrow(Left|Right)$/.test(e.key)) { e.preventDefault(); turn19(v, at19(v) + (e.key === 'ArrowRight' ? 1 : -1), true); } });
document.addEventListener('pointerdown', e => { const p = e.target.closest('.cmp19 .plan19'); if (!p || e.target.closest('button')) return; const v = p.closest('.view'), x = e.clientX; addEventListener('pointerup', u => { const d = u.clientX - x; if (Math.abs(d) > 40) turn19(v, at19(v) + (d < 0 ? 1 : -1)); }, { once: true }); });
/* SCR-APP-20: đổi ngày, mở và đóng tấm trượt; cuộn qua ảnh thì thanh trên thu nhỏ */
const draw20 = (v, focus) => { const s = I20[v.dataset.s], r = v.querySelector('.root20'), top = r.querySelector('.roll20').scrollTop, x = r.querySelector('.days20').scrollLeft; r.innerHTML = itin20(s); r.querySelector('.roll20').scrollTop = top; const d = r.querySelector('.days20'), on = d.querySelector('[aria-selected=true]'); d.scrollLeft = x; if (on.offsetLeft - d.offsetLeft < x || on.offsetLeft - d.offsetLeft + on.offsetWidth > x + d.clientWidth) d.scrollLeft = on.offsetLeft - d.offsetLeft - 16; bar20(v); if (focus) r.querySelector(focus)?.focus({ preventScroll: true }); };
const bar20 = v => { const r = v.querySelector('.roll20'); if (r) v.classList.toggle('up', r.scrollTop > 112); };
document.addEventListener('scroll', e => { if (e.target.classList?.contains('roll20')) bar20(e.target.closest('.view')); }, true);
document.addEventListener('click', e => {
  const v = e.target.closest('.it20'), b = e.target.closest('button,[data-shut]'); if (!v || !b || !b.closest('.root20')) return; const s = I20[v.dataset.s], x = b.dataset;
  if (x.day) { s.at = +x.day; draw20(v, `[data-day="${x.day}"]`); }
  else if (x.fold) { s.open = s.from = x.fold; draw20(v, '.sh20'); }
  else if ('menu' in x) { s.open = s.from = 'menu'; draw20(v, '.sh20'); }
  else if ('shut' in x) { s.open = ''; draw20(v, s.from === 'menu' ? '[data-menu]' : `[data-fold="${s.from}"]`); }
});
document.addEventListener('keydown', e => { const v = e.target.closest?.('.it20'); if (e.key === 'Escape' && v?.querySelector('[data-shut]')) v.querySelector('[data-shut]').click(); });
document.querySelectorAll('.it20 .days20').forEach(d => { const on = d.querySelector('[aria-selected=true]'); if (on) d.scrollLeft = Math.max(0, on.offsetLeft - d.offsetLeft - 100); });
/* SCR-APP-21: ghim và thẻ đi cùng nhau; đổi ngày; kéo bản đồ; phóng to, thu nhỏ, về toàn tuyến */
const rail21 = (v, smooth) => { const s = M21[v.dataset.s], r = v.querySelector('.rail21'), c = r?.children[s.on]; if (c) { s.auto = Date.now(); r.scrollTo({ left: c.offsetLeft - (r.clientWidth - c.offsetWidth) / 2, behavior: smooth && !matchMedia('(prefers-reduced-motion:reduce)').matches ? 'smooth' : 'auto' }); } };
const land21 = v => { const s = M21[v.dataset.s]; v.querySelector('.base21').style.cssText = base21(s); v.querySelector('.pins21').innerHTML = pins21(s); };
const all21 = (v, focus) => { v.querySelector('.root21').innerHTML = map21(M21[v.dataset.s]); rail21(v); if (focus) v.querySelector(focus)?.focus({ preventScroll: true }); };
document.addEventListener('click', e => {
  const v = e.target.closest('.map21'), b = e.target.closest('button,[data-shut]'); if (!v || !b) return; const s = M21[v.dataset.s], x = b.dataset;
  if (x.day) { s.at = +x.day; s.on = 0; s.m = fit21(s); all21(v, `[data-day="${x.day}"]`); }
  else if (x.pin) { s.on = +x.pin; land21(v); v.querySelector(`[data-pin="${x.pin}"]`).focus({ preventScroll: true }); rail21(v, true); }
  else if (x.z) { const z = Math.max(.7, Math.min(3, s.m.z * x.z)), k = z / s.m.z; s.m = { z, x: 180 - (180 - s.m.x) * k, y: 345 - (345 - s.m.y) * k }; land21(v); }
  else if ('fit' in x) { s.m = fit21(s); land21(v); }
  else if ('lost' in x) { s.open = true; all21(v, '.sh20'); }
  else if ('shut' in x) { s.open = false; all21(v, '[data-lost]'); }
});
document.addEventListener('keydown', e => { const x = e.key === 'Escape' && e.target.closest?.('.map21')?.querySelector('[data-shut]'); if (x) x.click(); });
document.addEventListener('scroll', e => { const r = e.target; if (!r.classList?.contains('rail21')) return; const v = r.closest('.view'), s = M21[v.dataset.s]; if (Date.now() - (s.auto || 0) < 700) return; const i = [...r.children].reduce((m, c, k) => Math.abs(c.offsetLeft + c.offsetWidth / 2 - r.scrollLeft - r.clientWidth / 2) < m[1] ? [k, Math.abs(c.offsetLeft + c.offsetWidth / 2 - r.scrollLeft - r.clientWidth / 2)] : m, [0, 1e9])[0]; if (i !== s.on) { s.on = i; land21(v); } }, true);
document.addEventListener('pointerdown', e => { const l = e.target.closest('[data-land]'); if (!l || e.target.closest('button')) return; e.preventDefault(); const v = l.closest('.view'), s = M21[v.dataset.s], z = v.getBoundingClientRect().width / 360, a = [e.clientX, e.clientY], m = { ...s.m }; const move = q => { s.m = { z: m.z, x: m.x + (q.clientX - a[0]) / z, y: m.y + (q.clientY - a[1]) / z }; land21(v); }; addEventListener('pointermove', move); addEventListener('pointerup', () => removeEventListener('pointermove', move), { once: true }); });
document.querySelectorAll('.map21').forEach(v => rail21(v));
/* SCR-APP-22: mở và đóng một khoản; mỗi lúc mở một khoản */
document.addEventListener('click', e => { const b = e.target.closest('.cost22 [data-cat]'); if (!b) return; const v = b.closest('.view'), s = C22[v.dataset.s], r = v.querySelector('.root22'), t = r.querySelector('.roll22').scrollTop; s.open = s.open === b.dataset.cat ? '' : b.dataset.cat; r.innerHTML = cost22(s); r.classList.add('calm'); r.querySelector('.roll22').scrollTop = t; r.querySelector(`[data-cat="${b.dataset.cat}"]`).focus({ preventScroll: true }); });
/* Chỉ trong mockup: nút gạt Theo ngày, Bản đồ, Chi phí đưa tới cụm khung của màn đó */
document.addEventListener('click', e => { const b = e.target.closest('.seg20 button'); if (!b || b.getAttribute('aria-selected') === 'true') return; document.getElementById(`scr-app-${20 + [...b.parentElement.children].indexOf(b)}`)?.scrollIntoView({ behavior: matchMedia('(prefers-reduced-motion:reduce)').matches ? 'auto' : 'smooth' }); });
/* SCR-APP-24: mở giờ cả tuần, cố định, chấm sao, đóng. Bấm một hoạt động ở SCR-APP-20 hoặc thẻ ở SCR-APP-21 thì mở */
document.addEventListener('click', e => {
  const v = e.target.closest('.view'), o = e.target.closest('.o24'); if (!v) return;
  const card = e.target.closest('.act20 button, .card21'), fold = e.target.closest('.it20 .sh20 li button');
  if (!o && (card || fold)) {
    let s; const box = card || fold, n = box.querySelector('b').textContent.replace(/^\d+\. /, '');
    if (fold) s = { name: n, ic: 'restaurant' };
    else { const all = v.matches('.it20') ? I20[v.dataset.s] : M21[v.dataset.s], d = all.days.findIndex((x, k) => (all.at < 0 || k === all.at) && x.a.some(a => a[2] === n)), a = all.days[d].a.find(x => x[2] === n); s = { name: n, ph: a[3], ic: a[4], pin: !!a[5]?.pin, pre: v.matches('.pre'), trip: { d: all.days[d].d, wd: ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'].indexOf(all.days[d].d.slice(0, 2)), t: a[0], e: a[1] } }; }
    s.back = box; v.insertAdjacentHTML('beforeend', open24(s)); v.lastElementChild.querySelector('.p24').focus({ preventScroll: true }); return;
  }
  if (!o || o.matches('.o25,.o27,.o29,.o30,.o31,.o34,.o35,.o37,.o50')) return; const s = D24[o.dataset.p], b = e.target.closest('button,[data-close]'), x = b?.dataset; if (!x) return;
  if ('close' in x) { o.remove(); s.back?.isConnected && s.back.focus({ preventScroll: true }); return; }
  if ('edit' in x) return edit25(v, o, s);
  if ('week' in x) s.week = !s.week; else if ('hold' in x) { s.pin = !s.pin; s.note = s.pin ? 'Đã cố định. Tạo lại lịch vẫn giữ nguyên.' : 'Đã bỏ cố định.'; } else if (x.rate) s.rate = +x.rate; else return;
  const t = o.querySelector('.p24').scrollTop, f = 'week' in x ? '[data-week]' : 'hold' in x ? '[data-hold]' : `[data-rate="${x.rate}"]`; o.innerHTML = sheet24(s); const p = o.querySelector('.p24'); p.style.animation = 'none'; p.scrollTop = t; p.querySelector(f).focus({ preventScroll: true });
});
document.addEventListener('keydown', e => { const c = e.key === 'Escape' && e.target.closest?.('.o24')?.querySelector('[data-close]'); if (c) c.click(); });
/* SCR-APP-25: mở từ nút Sửa hoặc Thêm vào lịch của SCR-APP-24; lưu, xoá, hoàn tác đổi thật lịch của khung đang xem */
const host25 = v => v.querySelector('.b38') ? [P38[v.querySelector('.b38').dataset.p], () => draw38(v.querySelector('.b38'))] : v.matches('.it20') ? [I20[v.dataset.s], () => draw20(v)] : v.matches('.map21') ? [M21[v.dataset.s], () => all21(v)] : v.matches('.near33') ? [G33[v.dataset.g], () => draw33(v)] : v.matches('.sv36:not(.cm37)') ? [K36[v.dataset.k], () => draw36(v)] : [null, () => {}];
const legOf = (a, b) => DAY20.flatMap(d => d.g.map((g, k) => [d.a[k][2], d.a[k + 1][2], g])).find(x => x.includes(a) && x.includes(b))?.[2] || ['car', '10 phút', '2,5 km'];
const edit25 = (v, o, p) => {
  const [h] = host25(v), days = h?.days || DAY20, i = p.trip ? days.findIndex(d => d.d === p.trip.d) : Math.max(0, h?.at ?? 0), known = P24[p.name], add = !p.trip;
  const s = { days, at: i, was: i, name: p.name, ph: p.ph, ic: p.ic, pin: p.pin, add, ask: add && !known, from: p.trip ? toMin(p.trip.t) : 840, long: p.trip ? toMin(p.trip.e) - toMin(p.trip.t) : known ? 60 : null };
  if (p.swap) Object.assign(s, p.swap, { old: p.swap.old || p.swap.name, name: p.name, ph: p.ph, ic: p.ic, days });
  o.insertAdjacentHTML('afterend', open25(s)); o.remove(); v.querySelector('.o26')?.remove(); v.querySelector('.e25').focus({ preventScroll: true });
};
const tell20 = (v, h, draw, t, undo) => { h.snack = t; h.undo = undo; draw(); clearTimeout(h.bye); h.bye = setTimeout(() => { h.snack = ''; h.undo = null; if (v.isConnected) draw(); }, 6000); };
const save25 = (v, s, del) => {
  const [h, draw] = host25(v); if (!h) return; const old = h.days, name = s.name;
  const days = old.map(d => { const a = d.a.filter(x => x[2] !== name && x[2] !== s.old); return { ...d, a }; });
  const info = old.flatMap(d => d.a).find(x => x[2] === name) || [0, 0, name, P24[name]?.ph || s.ph || '', P24[name]?.ic || s.ic || 'landscape'], w = !del && clash25({ ...s, days });
  if (!del) days[s.at].a = [...days[s.at].a, [toHm(s.from), toHm(s.from + s.long), name, info[3], info[4], { ...(s.pin ? { pin: 1 } : {}), ...(w ? { warn: w } : {}) }]].sort((a, b) => a[0] < b[0] ? -1 : 1);
  /* Hoạt động kia đã dời hoặc xoá thì cảnh báo trùng giờ cũng hết */
  days.forEach(d => { d.a = d.a.map(a => { const w = a[5]?.warn, b = w?.[0] === 'over' && d.a.find(q => q[2] === w[1]); return w?.[0] === 'over' && !(b && toMin(a[0]) < toMin(b[1]) && toMin(a[1]) > toMin(b[0])) ? [...a.slice(0, 5), { ...a[5], warn: null }] : a; }); });
  if (h.m) h.moved = [...(h.moved || []), s.at, s.was];
  const legs = calc => days.forEach((d, k) => { d.g = d.a.slice(1).map((x, n) => calc && (k === s.at || k === s.was) ? 'calc' : legOf(d.a[n][2], x[2])); });
  legs(v.matches('.it20')); h.days = days; if (h.at >= 0) h.at = s.at; if (h.m) { h.on = 0; if (pts21(h).some(p => p.xy)) h.m = fit21(h); }
  tell20(v, h, draw, del ? `Đã xoá ${name}` : s.old ? `Đã đổi sang ${name}` : s.add ? 'Đã thêm vào lịch' : 'Đã lưu', del ? () => { h.days = old; tell20(v, h, draw, 'Đã hoàn tác'); } : null);
  setTimeout(() => { if (h.days === days) { legs(false); draw(); } }, 1200);
};
document.addEventListener('click', e => {
  const v = e.target.closest('.view'), o = e.target.closest('.o25'), b = e.target.closest('button,[data-close]'); if (!v || !b) return; const x = b.dataset;
  if ('undo' in x && v.matches('.it20')) { const h = I20[v.dataset.s]; if (typeof h.undo === 'function') h.undo(); return; }
  if (!o) return; const s = E25[o.dataset.e];
  if ('close' in x) return o.remove();
  if ('swap' in x) { o.insertAdjacentHTML('afterend', open26({ swap: s, days: s.days })); o.remove(); return v.querySelector('.pk26 input').focus({ preventScroll: true }); }
  if ('del' in x) { o.remove(); return save25(v, s, true); }
  if ('save' in x) { if (!s.long) { s.miss = true; } else { o.remove(); return save25(v, s); } }
  else if (x.d) s.at = +x.d; else if (x.long) { s.long = +x.long; s.miss = false; }
  else if (x.t === 'from') s.from = Math.max(300, Math.min(1425 - (s.long || 0), s.from + +x.by)); else if (x.t === 'to') s.long = Math.max(15, Math.min(1425 - s.from, s.long + +x.by)); else return;
  const f = x.d ? `[data-d="${x.d}"]` : x.long ? `[data-long="${x.long}"]` : x.t ? `[data-t="${x.t}"][data-by="${x.by}"]` : '[data-long]', q = o.querySelector('.e25').scrollTop; o.innerHTML = sheet25(s); const p = o.querySelector('.e25'); p.style.animation = 'none'; p.scrollTop = q; p.querySelector(f)?.focus({ preventScroll: true });
});
document.addEventListener('change', e => { const o = e.target.closest('.o25'); if (o && e.target.matches('.switch')) E25[o.dataset.e].pin = e.target.checked; });
/* SCR-APP-26: mở từ Thêm hoạt động (SCR-APP-20) hoặc Đổi nơi khác (SCR-APP-25); bấm một nơi thì xem SCR-APP-24 rồi mới thêm hoặc đổi */
document.addEventListener('click', e => {
  const v = e.target.closest('.view'), o = e.target.closest('.o26'), b = e.target.closest('button'); if (!v || !b) return;
  if (b.matches('.it20 .add20')) { const h = I20[v.dataset.s], many = h.days === MANY || h.days.some(d => d.to) ? ['hue', 'danang', 'hoian'] : null; v.insertAdjacentHTML('beforeend', open26({ days: h.days, many, at: many ? many[Math.min(2, Math.floor(h.at / 2) + (h.at % 2 && h.at > 2 ? 1 : 0))] : 'vungtau' })); return v.querySelector('.pk26 input').focus({ preventScroll: true }); }
  if (!o) return; const s = K26[o.dataset.k], x = b.dataset;
  if ('shut26' in x) { const w = s.swap; if (w && w.days) o.insertAdjacentHTML('afterend', open25(w)); o.remove(); return (v.querySelector('.e25') || v.querySelector('.add20'))?.focus({ preventScroll: true }); }
  if (x.pick) { const p = PICK[s.at][1].find(q => q[0] === x.pick); v.insertAdjacentHTML('beforeend', open24({ name: x.pick, ph: p?.[4], ic: p?.[5] || 'landscape', tag: p?.[2], cost: p?.[3], swap: s.swap, back: b })); return v.lastElementChild.querySelector('.p24').focus({ preventScroll: true }); }
  if ('f' in x) s.f = x.f; else if (x.at) { s.at = x.at; s.q = ''; } else return;
  o.innerHTML = page26(s); o.querySelector('.pk26').style.animation = 'none'; o.querySelector(x.at ? `[data-at="${x.at}"]` : `[data-f="${x.f}"]`).focus({ preventScroll: true });
});
document.addEventListener('input', e => { const o = e.target.closest('.o26'); if (!o) return; const s = K26[o.dataset.k]; s.q = e.target.value; o.querySelector('.hits26').innerHTML = list26(s); o.querySelector('.list26').scrollTop = 0; });
document.addEventListener('keydown', e => { const b = e.key === 'Escape' && e.target.closest?.('.o26')?.querySelector('[data-shut26]'); if (b) b.click(); });
/* SCR-APP-27: mở từ một chặng ở SCR-APP-20; đổi phương tiện thử ở khung 27f; đóng */
document.addEventListener('click', e => {
  const v = e.target.closest('.view'), o = e.target.closest('.o27'), b = e.target.closest('button,[data-close]'); if (!v || !b) return; const x = b.dataset;
  if (!o && x.leg && v.matches('.it20')) { const h = I20[v.dataset.s], d = h.days[h.at], k = +x.leg, far = x.leg === 'far', m = far && d.far[1].match(/^(.*), (.*) tới (.*)$/); v.insertAdjacentHTML('beforeend', open27({ ...(far ? { a: m[2], b: m[3], g: [d.far[0], d.far[2].replace(', ước tính', ''), ''], far } : { a: d.a[k][2], b: d.a[k + 1][2], out: d.a[k][1], arr: d.a[k + 1][0], g: d.g[k] }), back: b })); return v.lastElementChild.querySelector('.g27').focus({ preventScroll: true }); }
  if (!o) return; const s = L27[o.dataset.l];
  if ('close' in x) { o.remove(); if (s.back?.isConnected) s.back.focus({ preventScroll: true }); }
  else if (x.ride) { s.pick = x.ride; o.innerHTML = sheet27(s); o.querySelector('.g27').style.animation = 'none'; o.querySelector(`[data-ride="${x.ride}"]`).focus({ preventScroll: true }); }
});
/* SCR-APP-28: sửa từng mục rồi lưu. Ở mockup, tạo lại hoặc giữ lịch chỉ hiện câu báo; bản thật sang SCR-APP-16 hoặc SCR-APP-20 */
const put28 = (v, f) => { v.querySelector('.root28').innerHTML = page28(S28[v.dataset.s]); if (f) v.querySelector(f)?.focus({ preventScroll: true }); };
if (typeof mountDates === 'function') document.querySelectorAll('.ed28').forEach(v => { const s = S28[v.dataset.s], c = v.querySelector('.cal28'); mountDates(c, { host: v, from: s.a, to: s.b }); c.addEventListener('dates', () => { const [a, b] = [...c.querySelectorAll('.dr-f span')].map(x => x.textContent.split('/')).map(x => x.length === 3 ? new Date(+x[2], +x[1] - 1, +x[0]) : null); if (a && b && (+a !== +s.a || +b !== +s.b)) { s.a = a; s.b = b; put28(v); } }); });
document.addEventListener('click', e => {
  const m = e.target.closest('.acts20 button'); if (m && m.innerText.startsWith('Đổi thông tin')) return document.getElementById('scr-app-28')?.scrollIntoView();
  const v = e.target.closest('.ed28'), b = e.target.closest('button,[data-go]'); if (!v || !b || !b.closest('.root28')) return; const s = S28[v.dataset.s], x = b.dataset; s.said = '';
  if (x.row === 't') v.querySelector('.cal28 [data-side=from]').click();
  else if (x.row === 'n') { s.few = true; put28(v, '.f28'); } else if (x.row === 'd') { s.where = true; put28(v, '.sr input'); }
  else if (x.n) { s.n += +x.n; put28(v, `[data-n="${x.n}"]`); v.querySelector('.f28').style.animation = 'none'; }
  else if ('shut' in x) { s.where = false; put28(v, '[data-row=d]'); } else if (x.d) { s.d = x.d; s.where = false; put28(v, '[data-row=d]'); }
  else if (x.go === 'shut') { s.few = false; s.m = s.m || s.old.m; put28(v, '[data-row=n]'); } else if (x.go === 'stay') { s.ask = false; put28(v, '[data-go=save]'); }
  else if (x.go === 'save') { const r = diff28(s); if (r.some(q => q[3])) { s.ask = true; put28(v, '.a28'); } else if (r.length) { s.old = { d: s.d, a: s.a, b: s.b, n: s.n, m: s.m }; s.said = 'Đã tính lại chi phí'; put28(v); } }
  else if (x.go) { s.ask = s.busy = false; s.old = { d: s.d, a: s.a, b: s.b, n: s.n, m: s.m }; s.said = x.go === 'new' ? 'AI bắt đầu xếp lịch mới' : 'Đã lưu. Lịch cũ được giữ nguyên'; put28(v, '[data-go=save]'); }
});
document.addEventListener('input', e => { const v = e.target.closest('.ed28'); if (!v) return; const s = S28[v.dataset.s]; if (e.target.closest('.m28')) { s.m = Math.min(999999999, +e.target.value.replace(/\D/g, '')); e.target.value = s.m ? dong(s.m).slice(0, -2) : ''; } else if (e.target.closest('.sr')) { const q = { d: [s.d], q: e.target.value.trim(), r: '', one: 1 }; v.querySelector('.rg').hidden = !!q.q; v.querySelector('.sl').innerHTML = Places.list(q); } });
document.addEventListener('click', e => { const r = e.target.closest('.ed28 .rg button'); if (!r) return; const v = r.closest('.ed28'); v.querySelectorAll('.rg button').forEach(b => b.setAttribute('aria-pressed', b === r)); v.querySelector('.sl').innerHTML = Places.list({ d: [S28[v.dataset.s].d], q: '', r: r.dataset.r, one: 1 }); });
document.addEventListener('keydown', e => { const v = e.key === 'Escape' && e.target.closest?.('.ed28'), b = v && v.querySelector('.root28 [data-shut],.root28 .dim'); if (b) b.click(); });
/* SCR-APP-30: mở từ "Báo không phù hợp" ở SCR-APP-19; mỗi lịch báo được một lần */
const say30 = (v, t) => { v.querySelectorAll('.snack30').forEach(x => x.remove()); v.insertAdjacentHTML('beforeend', note30(t)); const n = v.lastElementChild; setTimeout(() => n.remove(), 5000); };
document.addEventListener('click', e => {
  const v = e.target.closest('.cmp19'), o = e.target.closest('.o30'), b = e.target.closest('button,[data-go30]'); if (!v || !b) return; const x = b.dataset;
  if (!o && b.closest('.menu19')) { const k = Math.max(0, at19(v)), was = (v.dataset.told || '').split(','); if (was.includes(String(k))) return say30(v, 'Bạn đã báo lịch này rồi.'); v.insertAdjacentHTML('beforeend', open30({ k })); return v.querySelector('.r30').focus({ preventScroll: true }); }
  if (!o) return; const s = R30[o.dataset.r];
  if (x.go30 === 'shut') { o.remove(); return v.querySelector('.dots')?.focus({ preventScroll: true }); }
  if (x.go30 === 'send') { if (s.busy) return; if (text30(s).length > MAX30) return o.querySelector('textarea').focus(); s.busy = true; b.textContent = 'Đang gửi…'; setTimeout(() => { if (!o.isConnected) return; o.remove(); v.dataset.told = [v.dataset.told, s.k ?? 0].filter(q => q !== undefined).join(','); say30(v, 'Cảm ơn bạn. Chúng tôi sẽ xem lại.'); v.querySelector('.dots')?.focus({ preventScroll: true }); }, 900); return; }
  if (x.why) { const k = +x.why; s.on = s.on.includes(k) ? s.on.filter(q => q !== k) : [...s.on, k].sort(); const t = o.querySelector('.r30').scrollTop; o.innerHTML = sheet30(s); const p = o.querySelector('.r30'); p.style.animation = 'none'; p.scrollTop = t; p.querySelector(`[data-why="${k}"]`).focus({ preventScroll: true }); }
}, true); // chạy trước đoạn đóng menu của SCR-APP-19
document.addEventListener('input', e => { const o = e.target.closest('.o30'); if (!o) return; const s = R30[o.dataset.r]; s.t = e.target.value; const d = document.createElement('div'); d.innerHTML = sheet30(s); ['.n30', '.txt30'].forEach(q => { o.querySelector(q).className = d.querySelector(q).className; }); o.querySelector('.n30').textContent = d.querySelector('.n30').textContent; });
document.addEventListener('keydown', e => { const b = e.key === 'Escape' && e.target.closest?.('.o30')?.querySelector('.dim'); if (b) b.click(); });
/* SCR-APP-29: mở từ "Tối ưu lịch trình" trong tuỳ chọn của SCR-APP-20m; chọn một kiểu thì chờ rồi ra kết quả; dùng lịch mới thì đổi thật lịch của khung */
document.addEventListener('click', e => {
  const v = e.target.closest('.it20'), o = e.target.closest('.o29'), b = e.target.closest('button,[data-o]'); if (!v || !b) return;
  if (!o) { if (b.dataset.tip) { const h = I20[v.dataset.s], k = h.tip; h.tip = ''; draw20(v); v.insertAdjacentHTML('beforeend', open29('done', k)); v.querySelector('[data-o=use]').focus({ preventScroll: true }); return; } if (b.closest('.acts20') && b.innerText.startsWith('Tối ưu')) { I20[v.dataset.s].open = ''; draw20(v); v.insertAdjacentHTML('beforeend', open29()); v.querySelector('.s29').focus({ preventScroll: true }); } return; }
  const s = O29[o.dataset.q], x = b.dataset, put = f => { o.innerHTML = sheet29(s); o.querySelector('.s29').style.animation = 'none'; (o.querySelector(f) || o.querySelector('.s29')).focus({ preventScroll: true }); };
  if (x.o === 'shut') { o.remove(); v.querySelector('[data-menu]')?.focus({ preventScroll: true }); }
  else if (x.o === 'go') { s.k = x.v; s.at = 'busy'; put(); setTimeout(() => { if (s.at !== 'busy') return; if (!o.isConnected) { if (v.isConnected) { I20[v.dataset.s].tip = s.k; draw20(v); } return; } s.at = 'done'; put('[data-o=use]'); }, 2200); }
  else if (x.o === 'use') { const h = I20[v.dataset.s]; h.days = BEST29[s.k].days; h.at = 0; o.remove(); tell20(v, h, () => draw20(v), 'Đã dùng lịch mới'); }
});
document.addEventListener('keydown', e => { const b = e.key === 'Escape' && e.target.closest?.('.o29')?.querySelector('.dim'); if (b) b.click(); });
/* SCR-APP-31: mở từ dải báo trong SCR-APP-20; Thay thì đổi thật lịch của khung, có Hoàn tác */
document.addEventListener('click', e => {
  const v = e.target.closest('.it20'), o = e.target.closest('.o31'), b = e.target.closest('button,[data-w31]'); if (!v || !b) return; const x = b.dataset, h = I20[v.dataset.s];
  if (!o) { if (x.swap31) { v.insertAdjacentHTML('beforeend', open31(x.swap31)); v.querySelector('.s31').focus({ preventScroll: true }); } return; }
  const s = N31[o.dataset.n31]; o.remove();
  const c = SWAP31[s.k], d = h.days.findIndex(q => q.a.some(a => a[2] === c.name)), a = d < 0 ? null : h.days[d].a.find(q => q[2] === c.name);
  if (x.w31 === 'del' && a) return save25(v, { name: c.name, at: d, was: d }, true);
  if (x.w31 === 'edit' && a) { const t = document.createElement('div'); v.append(t); return edit25(v, t, { name: c.name, ph: a[3], ic: a[4], trip: { d: h.days[d].d, t: a[0], e: a[1] } }); }
  if (x.w31 !== 'use') return v.querySelector('[data-swap31]')?.focus({ preventScroll: true });
  if (c.gone) h.at = d;
  const old = h.days, flag = h[s.k], n = SWAP31[s.k].list[+x.v][0]; h.days = put31(old, s.k, +x.v); h[s.k] = null; tell20(v, h, () => draw20(v), `Đã thay bằng ${n}`, () => { h.days = old; h[s.k] = flag; tell20(v, h, () => draw20(v), 'Đã hoàn tác'); });
});
document.addEventListener('keydown', e => { const b = e.key === 'Escape' && e.target.closest?.('.o31')?.querySelector('.dim'); if (b) b.click(); });
/* SCR-APP-33: lọc loại, bật vị trí, bấm một nơi thì mở SCR-APP-24 rồi thêm vào lịch được */
const draw33 = (v, f) => { const r = v.querySelector('.root33'), t = r.querySelector('.roll33')?.scrollTop || 0; r.innerHTML = page33(G33[v.dataset.g]); const q = r.querySelector('.roll33'); if (q) q.scrollTop = t; if (f) r.querySelector(f)?.focus({ preventScroll: true }); };
document.addEventListener('click', e => {
  if (e.target.closest('.near20')) return document.getElementById('scr-app-33')?.scrollIntoView();
  const v = e.target.closest('.near33'), b = e.target.closest('button'); if (!v || !b || !b.closest('.root33')) return; const s = G33[v.dataset.g], x = b.dataset;
  if ('f33' in x) { s.f = x.f33; v.querySelector('.roll33').scrollTop = 0; draw33(v, `[data-f33="${x.f33}"]`); }
  else if (x.g33 === 'off') { s.ask = ''; s.load = true; draw33(v); setTimeout(() => { s.load = false; draw33(v, '[data-near]'); }, 1400); }
  else if (x.near) { const p = NEAR33.find(q => q[0] === x.near); v.insertAdjacentHTML('beforeend', open24({ name: p[0], ph: p[4], ic: p[5], tag: p[7], cost: p[8], back: b })); v.querySelector('.p24').focus({ preventScroll: true }); }
});
/* SCR-APP-34: mở từ hàng ảnh người đi cùng ở SCR-APP-20m; mời, mời ra, rời chuyến */
document.addEventListener('click', e => {
  const v = e.target.closest('.it20'), o = e.target.closest('.o34'), b = e.target.closest('button,[data-p34]'); if (!v || !b) return; const x = b.dataset;
  if (!o) { if ('pals' in x) { v.insertAdjacentHTML('beforeend', open34()); v.querySelector('.s34').focus({ preventScroll: true }); } return; }
  const s = P34[+o.dataset.p.slice(1)], put = f => { o.innerHTML = sheet34(s); o.querySelector('.s34').style.animation = 'none'; (f && o.querySelector(f))?.focus({ preventScroll: true }); };
  if (x.p34 === 'shut') { o.remove(); v.querySelector('[data-pals]')?.focus({ preventScroll: true }); return; }
  s.note = '';
  if (x.p34 === 'kick' || x.p34 === 'leave') { s.ask = x.p34; s.who = x.who; put('[data-p34=no]'); }
  else if (x.p34 === 'no') { s.ask = ''; put('[data-p34=invite]'); }
  else if (x.p34 === 'yes') { if (s.ask === 'kick') { s.list = s.list.filter(k => k !== s.who); s.note = `Đã mời ${PAL[s.who][0]} ra khỏi chuyến`; s.ask = ''; put('[data-p34=invite]'); } else { o.remove(); tell20(v, I20[v.dataset.s], () => draw20(v), 'Bạn đã rời chuyến'); } }
  else if (x.p34 === 'invite') { s.share = true; put('.os34 button'); } else if (x.p34 === 'unshare') { s.share = false; if (b.innerText.includes('Sao chép')) s.note = 'Đã sao chép lời mời'; put('[data-p34=invite]'); }
});
document.addEventListener('keydown', e => { const o = e.key === 'Escape' && e.target.closest?.('.o34'); if (o) (o.querySelector('[data-p34=no]') || o.querySelector('[data-p34=unshare]') || o.querySelector('[data-p34=shut]')).click(); });
/* SCR-APP-49: Tham gia chỉ gửi một lần, xong thì vào thẳng Lịch trình */
document.addEventListener('click', e => { const b = e.target.closest('[data-j49=join]'); if (!b || b.dataset.busy) return; b.dataset.busy = 1; b.textContent = 'Đang vào chuyến…'; setTimeout(() => { const v = b.closest('.view'); if (v) v.outerHTML = team20({ mates: 3, sub: 'T6, 18/12 đến CN, 20/12, 4 người', snack: 'Bạn đã vào chuyến đi' }); }, 1200); });
/* SCR-APP-23: chỉ trong mockup, Dự tính đưa tới cụm khung SCR-APP-22 */
document.addEventListener('click', e => { if (e.target.closest('[data-plan23]')) document.getElementById('scr-app-22')?.scrollIntoView(); });
/* SCR-APP-50: thêm, sửa, xoá khoản chi; đổi thật danh sách và tổng của SCR-APP-23 */
const draw23 = v => { const r = v.querySelector('.root23'), t = r.querySelector('.roll23').scrollTop; r.innerHTML = page23(C23[v.dataset.x]); r.querySelector('.roll23').scrollTop = t; };
const tell23 = (v, t, undo) => { const h = C23[v.dataset.x]; h.snack = t; h.undo = undo; draw23(v); clearTimeout(h.bye); h.bye = setTimeout(() => { h.snack = ''; h.undo = null; if (v.isConnected) draw23(v); }, 6000); };
document.addEventListener('click', e => {
  const v = e.target.closest('.ex23'), o = e.target.closest('.o50'), b = e.target.closest('button,[data-e50]'); if (!v) return; const h = C23[v.dataset.x];
  if (!o) { if (!b) return; const x = b.dataset;
    if ('undo23' in x && typeof h.undo === 'function') return h.undo();
    if ('add23' in x) { v.insertAdjacentHTML('beforeend', open50({ team: h.team, day: h.today, today: h.today, pad: true })); v.querySelector('.s50').focus({ preventScroll: true }); }
    else if (x.item) { const [t, k, m, by, day] = h.items[x.item]; v.insertAdjacentHTML('beforeend', open50({ team: h.team, today: h.today, i: +x.item, t, k, m, by, day })); v.querySelector('.s50').focus({ preventScroll: true }); }
    return; }
  const s = E50[o.dataset.z50], put = f => { const q = o.querySelector('.s50').scrollTop; o.innerHTML = sheet50(s); const p = o.querySelector('.s50'); p.style.animation = 'none'; p.scrollTop = q; if (f) p.parentElement.querySelector(f)?.focus({ preventScroll: true }); };
  if (e.target.closest('.m50')) { if (!s.pad) { s.pad = true; put('.m50 input'); } return; }
  if (!b) return; const x = b.dataset;
  if (x.e50 === 'shut') { o.remove(); return v.querySelector('[data-add23]')?.focus({ preventScroll: true }); }
  if (x.n50) { s.m = x.n50 === 'del' ? Math.floor(s.m / 10) : +`${s.m}${x.n50}` > 999999999 ? s.m : +`${s.m}${x.n50}`; s.miss = false; return put(`[data-n50="${x.n50}"]`); }
  if (x.e50 === 'save') { if (!s.m) { s.miss = s.pad = true; return put('.m50 input'); } const it = [s.t.trim() || KIND23[s.k][1], s.k, s.m, s.by, s.day]; h.items = s.i == null ? [it, ...h.items] : h.items.map((q, i) => i === s.i ? it : q); o.remove(); return tell23(v, s.i == null ? `Đã ghi ${dong(s.m)}` : 'Đã lưu'); }
  if (x.e50 === 'del') { const old = h.items; h.items = old.filter((_, i) => i !== s.i); o.remove(); return tell23(v, `Đã xoá ${old[s.i][0]}`, () => { h.items = old; tell23(v, 'Đã hoàn tác'); }); }
  const f = x.k50 ? `[data-k50="${x.k50}"]` : x.b50 ? `[data-b50="${x.b50}"]` : x.d50 ? `[data-d50="${x.d50}"]` : ''; if (!f) return;
  if (x.k50) s.k = x.k50; if (x.b50) s.by = x.b50; if (x.d50) s.day = +x.d50; s.pad = false; put(f);
});
document.addEventListener('input', e => { const o = e.target.closest('.o50'); if (!o) return; const s = E50[o.dataset.z50]; if (e.target.closest('.t50')) { s.t = e.target.value; return; } s.m = Math.min(999999999, +e.target.value.replace(/\D/g, '')); e.target.value = s.m ? dong(s.m).slice(0, -2) : ''; s.miss = false; o.querySelector('.m50').classList.remove('bad'); o.querySelector('.er50').textContent = ''; const q = o.querySelector('.eq50'); if (q) q.textContent = pay50(s); });
document.addEventListener('keydown', e => { const b = e.key === 'Escape' && e.target.closest?.('.o50')?.querySelector('.dim'); if (b) b.click(); });
/* SCR-APP-35: mở từ "Xem ai nợ ai" ở SCR-APP-23, tính theo danh sách khoản chi đang có */
document.addEventListener('click', e => {
  const v = e.target.closest('.ex23'), o = e.target.closest('.o35'), b = e.target.closest('button,[data-w35]'); if (!v || !b) return; const h = C23[v.dataset.x];
  if (!o) { if ('owe' in b.dataset) { v.insertAdjacentHTML('beforeend', open35(h)); v.querySelector('.s35').focus({ preventScroll: true }); } return; }
  if (b.dataset.w35 === 'shut') { o.remove(); return v.querySelector('[data-owe]')?.focus({ preventScroll: true }); }
  const s = W35[+o.dataset.w.slice(1)]; s.how = !s.how; o.innerHTML = sheet35(s, h); const p = o.querySelector('.s35'); p.style.animation = 'none'; p.querySelector('.how35').focus({ preventScroll: true }); if (s.how) p.scrollTo({ top: p.querySelector('.how35').offsetTop - 20, behavior: matchMedia('(prefers-reduced-motion:reduce)').matches ? 'auto' : 'smooth' });
});
document.addEventListener('keydown', e => { const b = e.key === 'Escape' && e.target.closest?.('.o35')?.querySelector('.dim'); if (b) b.click(); });
/* SCR-APP-36: lọc theo điểm đến, bỏ lưu có hoàn tác, mở SCR-APP-24. Nơi không thuộc chuyến đang có thì mời tạo chuyến */
const draw36 = (v, f) => { const r = v.querySelector('.root36'), t = r.querySelector('.roll36')?.scrollTop || 0; r.innerHTML = page36(K36[v.dataset.k]); const q = r.querySelector('.roll36'); if (q) q.scrollTop = t; if (f) r.querySelector(f)?.focus({ preventScroll: true }); };
document.addEventListener('click', e => {
  const v = e.target.closest('.sv36:not(.cm37)'), b = e.target.closest('button'); if (!v || !b || !b.closest('.root36')) return; const s = K36[v.dataset.k], x = b.dataset;
  if ('f36' in x) { s.f = x.f36; v.querySelector('.roll36').scrollTop = 0; draw36(v, `[data-f36="${x.f36}"]`); }
  else if ('undo36' in x) { if (typeof s.undo === 'function') s.undo(); }
  else if (x.off36) { const old = s.list, f = s.f; s.list = old.filter(q => q[0] !== x.off36); if (!s.list.some(q => q[1] === s.f)) s.f = ''; tell20(v, s, () => draw36(v), `Đã bỏ lưu ${x.off36}`, () => { s.list = old; s.f = f; tell20(v, s, () => draw36(v), 'Đã lưu lại'); }); }
  else if (x.open36) { const p = s.list.find(q => q[0] === x.open36); v.insertAdjacentHTML('beforeend', open24({ name: p[0], ph: p[2], ic: p[3], tag: p[4], none: p[1] === 'Vũng Tàu' ? false : p[1], back: b })); v.querySelector('.p24').focus({ preventScroll: true }); }
});
/* SCR-APP-37: đổi tab, lọc, thích, lưu, theo dõi, hai bảng kéo. */
const draw37 = (v, f, top) => { const r = v.querySelector('.root36'), t = top ? 0 : r.querySelector('.roll37')?.scrollTop || 0, c = r.querySelector('.chips26,.pals37')?.scrollLeft || 0; r.innerHTML = page37(K37[v.dataset.k]); const q = r.querySelector('.roll37'), h = r.querySelector('.chips26,.pals37'); if (q) q.scrollTop = t; if (h) h.scrollLeft = c; if (f) r.querySelector(f)?.focus({ preventScroll: true }); };
const shut37 = v => { const s = K37[v.dataset.k], w = s.low; s.low = ''; draw37(v, w === 'at' ? '[data-low37]' : '[data-give37]'); };
document.addEventListener('click', e => {
  const v = e.target.closest('.cm37'), b = e.target.closest('button,[data-shut37]'); if (!v || !b || b.closest('.b38,.b39,.b40,.b56,.o24:not(.o37)')) return; const s = K37[v.dataset.k], x = b.dataset, flip = (set, k) => set.has(k) ? set.delete(k) : set.add(k);
  if ('shut37' in x) shut37(v);
  else if (x.tab37) { s.tab = x.tab37; s.pal = ''; s.mine = new Set(s.fol); draw37(v, `[data-tab37=${s.tab}]`, true); }
  else if ('k37' in x) { s.k = x.k37; draw37(v, `[data-k37="${s.k}"]`, true); }
  else if ('pal37' in x) { s.pal = x.pal37; draw37(v, `[data-pal37="${s.pal}"]`, true); }
  else if (x.low37) { s.low = x.low37; draw37(v, '.s37 [aria-checked=true]'); }
  else if ('at37' in x) { s.at = x.at37; s.low = ''; draw37(v, '[data-low37]', true); }
  else if ('give37' in x) { s.low = 'new'; draw37(v, '.s37 button'); }
  else if (x.like37) { flip(s.like, x.like37); draw37(v, `[data-like37="${x.like37}"]`); if (s.like.has(x.like37)) v.querySelector(`[data-like37="${x.like37}"]`).classList.add('pop'); }
  else if (x.fol37) { flip(s.fol, x.fol37); draw37(v, `[data-fol37="${x.fol37}"]`); }
  else if (x.keep37) { const k = x.keep37; flip(s.keep, k); const put = () => draw37(v); tell20(v, s, put, `${s.keep.has(k) ? 'Đã lưu' : 'Đã bỏ lưu'} ${k}`, () => { flip(s.keep, k); clearTimeout(s.bye); s.snack = ''; s.undo = null; put(); }); v.querySelector(`[data-keep37="${k}"]`)?.focus({ preventScroll: true }); }
  else if ('undo37' in x) s.undo?.();
  else if (x.new37) { const spot = x.new37 === 'spot'; s.low = ''; draw37(v); s.ok40 ? (spot ? open56 : open39)(v) : ask40(v, x.new37); }
  else if (x.post37 || 'talk37' in x || 'send37' in x) { const n = x.post37 || b.closest('li').querySelector('[data-post37]').dataset.post37; v.insertAdjacentHTML('beforeend', layer38(n, s, { own: s.extra?.some(p => p.n === n), ...('send37' in x ? { over: 'send' } : {}) })); const o = v.querySelector('.b38'); o.classList.add('in'); if ('talk37' in x) { const r = o.querySelector('.roll38'); r.scrollTop = r.scrollHeight; } o.querySelector('talk37' in x ? 'input' : 'send37' in x ? '.to38 button' : '.c').focus({ preventScroll: true }); }
});
document.addEventListener('keydown', e => { const v = e.target.closest?.('.cm37'); if (v && e.key === 'Escape' && K37[v.dataset.k].low) shut37(v); });
/* SCR-APP-38 */
const draw38 = (o, f) => {
  const t = o.querySelector('.roll38')?.scrollTop || 0, h = o.querySelector('.hero38')?.scrollLeft || 0, s = P38[o.dataset.p];
  s.txt = (o.querySelector('input')?.value ?? s.txt).replace(/"/g, '&quot;'); o.innerHTML = page38(s);
  const r = o.querySelector('.roll38'), q = o.querySelector('.hero38'); if (r) r.scrollTop = t; if (q) q.scrollLeft = h;
  o.classList.toggle('typing', !!s.txt); if (f) o.querySelector(f)?.focus({ preventScroll: true });
};
const back38 = (o, msg, undo) => {
  const v = o.closest('.view'); if (!v.matches('.cm37')) return false; const s = K37[v.dataset.k], n = P38[o.dataset.p].p.n; clearTimeout(P38[o.dataset.p].bye); o.remove();
  if (msg) tell20(v, s, () => draw37(v), msg, () => { undo(); clearTimeout(s.bye); s.snack = ''; s.undo = null; draw37(v); }); else draw37(v);
  (v.querySelector(`[data-post37="${n}"]`) || v.querySelector('.hd37 .c')).focus({ preventScroll: true }); return true;
};
/* Chặn người đăng thì về bảng tin, chặn người bình luận thì ở lại bài */
const cut38 = (o, w, msg) => {
  const s = P38[o.dataset.p], f = s.f, had = f.fol.has(w), mine = f.mine?.has(w); f.fol.delete(w); f.mine?.delete(w); (f.cut ||= new Set()).add(w);
  const undo = () => { f.cut.delete(w); if (had) f.fol.add(w); if (mine) f.mine.add(w); };
  if (w !== s.p.who || !back38(o, msg, undo)) { tell20(o, s, () => draw38(o), msg, () => { undo(); clearTimeout(s.bye); s.snack = ''; s.undo = null; draw38(o); }); o.querySelector('[data-x38=menu]').focus({ preventScroll: true }); }
};
const shut38 = o => { const s = P38[o.dataset.p], w = s.over; s.over = ''; draw38(o, `[data-x38=${w === 'send' ? 'send' : 'menu'}]`); };
document.addEventListener('click', e => {
  const o = e.target.closest('.b38'), b = e.target.closest('button,[data-x38]'); if (!o || !b) return;
  const s = P38[o.dataset.p], x = b.dataset, v = o.closest('.view'), flip = (set, k) => set.has(k) ? set.delete(k) : set.add(k), n = s.p.n, tell = (t, u) => tell20(o, s, () => draw38(o), t, u);
  if (x.day38) { s.day = +x.day38; draw38(o, `[data-day38="${s.day}"]`); }
  else if (x.star38) { s.star = +x.star38; draw38(o, `[data-star38="${s.star}"]`); }
  else if (x.fol38) { flip(s.f.fol, x.fol38); draw38(o, '[data-fol38]'); }
  else if (x.to38) { s.sent.add(x.to38); draw38(o, '.to38 button:not([disabled])'); if (!o.contains(document.activeElement)) o.querySelector('.out38').focus(); }
  else if (x.spot38) { const m = MORE38[n]; v.insertAdjacentHTML('beforeend', open24({ name: x.spot38, ph: m.plan ? '' : s.p.ph[0], ic: x.ic || m.ic, tag: m.plan ? PIC38[x.ic] : m.tag, none: s.p.d[0] === 'Vũng Tàu' ? false : s.p.d[0], back: b })); v.querySelector('.p24').focus({ preventScroll: true }); }
  else if (x.x38 === 'back') back38(o);
  else if (x.x38 === 'like') { flip(s.f.like, n); draw38(o, '[data-x38=like]'); if (s.f.like.has(n)) o.querySelector('[data-x38=like]').classList.add('pop'); }
  else if (x.x38 === 'keep') { flip(s.f.keep, n); tell(`${s.f.keep.has(n) ? 'Đã lưu' : 'Đã bỏ lưu'} ${n}`, () => { flip(s.f.keep, n); clearTimeout(s.bye); s.snack = ''; s.undo = null; draw38(o); }); o.querySelector('[data-x38=keep]').focus({ preventScroll: true }); }
  else if (x.x38 === 'undo') s.undo?.();
  else if (x.x38 === 'menu') { s.over = 'menu'; draw38(o, '.menu38 button'); }
  else if (x.x38 === 'send') { s.over = 'send'; draw38(o, '.to38 button:not([disabled])'); }
  else if (x.x38 === 'shut') shut38(o);
  else if (x.x38?.startsWith('ask-')) { s.over = x.x38.slice(4); draw38(o, '.jdlg [data-x38=shut]'); }
  else if (x.x38 === 'block') { s.over = ''; cut38(o, s.p.who, `Đã chặn ${s.p.who}`); }
  else if (x.x38 === 'report') { s.over = ''; draw38(o); open41(v, ''); }
  else if (x.rp41) open41(v, x.rp41);
  else if (x.x38 === 'drop') { s.over = ''; if (s.f.extra) s.f.extra = s.f.extra.filter(p => p.n !== n); s.gone = 'own'; draw38(o, '.btn'); }
});
document.addEventListener('submit', e => {
  const o = e.target.closest('.b38'); if (!o) return; e.preventDefault(); const s = P38[o.dataset.p], i = o.querySelector('input'), t = i.value.trim(); if (!t) return i.focus();
  const v = o.closest('.view'); if (v.matches('.cm37') && !s.f.ok40) { i.blur(); return ask40(v, 'talk'); }
  const one = [USERNAME, 'Vừa xong', t.replace(/[&<>]/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;' })[c])]; s.talks.push(one); ((s.f.said ||= {})[s.p.n] ||= []).push(one); i.value = ''; s.kb = false; draw38(o); const r = o.querySelector('.roll38'); r.scrollTop = r.scrollHeight;
});
document.addEventListener('input', e => { const o = e.target.closest('.b38'); if (o) o.classList.toggle('typing', !!e.target.value.trim()); });
document.addEventListener('keydown', e => { const o = e.target.closest?.('.b38'); if (o && e.key === 'Escape' && P38[o.dataset.p].over) shut38(o); });
document.addEventListener('scroll', e => {
  const t = e.target; if (t.classList?.contains('roll38')) t.closest('.b38').classList.toggle('up', t.scrollTop > 250);
  else if (t.classList?.contains('hero38')) { const k = Math.round(t.scrollLeft / t.clientWidth); t.parentNode.querySelectorAll('.dot38 i').forEach((d, i) => d.classList.toggle('on', i === k)); }
}, true);
/* SCR-APP-39. "Thêm ảnh từ điện thoại" là bảng chọn ảnh của điện thoại, không vẽ */
const draw39 = (o, f) => { const t = o.querySelector('.roll39')?.scrollTop || 0; o.innerHTML = page39(D39[o.dataset.d]); const r = o.querySelector('.roll39'); if (r) r.scrollTop = t; if (f) o.querySelector(f)?.focus({ preventScroll: true }); };
/* Đăng xong: đưa bài lên đầu bảng tin rồi mở bài */
const land38 = (o, put) => { const v = o.closest('.view'), f = v.matches('.cm37') ? K37[v.dataset.k] : { like: new Set(), keep: new Set(), fol: new Set() }, n = put(f); if (v.matches('.cm37')) { Object.assign(f, { tab: 'all', k: '', at: '', pal: '' }); draw37(v, '', true); } o.remove(); v.insertAdjacentHTML('beforeend', layer38(n, f, { own: true })); const p = v.querySelector('.b38'), q = P38[p.dataset.p]; tell20(p, q, () => draw38(p), 'Đã đăng lên Cộng đồng'); p.querySelector('.c').focus({ preventScroll: true }); };
const quitTo37 = o => { const v = o.closest('.view'); if (v.matches('.cm37')) { o.remove(); v.querySelector('[data-give37]')?.focus({ preventScroll: true }); } else { D39[o.dataset.d] = { step: 1, k: '', say: '', over: '' }; draw39(o, '.c'); } };
const shut39 = o => { const s = D39[o.dataset.d], w = s.over; s.over = ''; draw39(o, w === 'see' ? '[data-x39=see]' : '.c'); };
document.addEventListener('click', e => {
  const o = e.target.closest('.b39'), b = e.target.closest('button,[data-x39]'); if (!o || !b) return; const s = D39[o.dataset.d], x = b.dataset; if (s.busy) return;
  if (x.k39) { if (s.k !== x.k39) { if (!s.k || s.name === name39(s.k)) s.name = name39(x.k39); s.k = x.k39; s.ph = TRIP39[s.k][5][0]; } s.step = 2; draw39(o, '.c'); o.querySelector('.roll39').scrollTop = 0; }
  else if (x.ph39) { s.ph = x.ph39; draw39(o, `[data-ph39="${s.ph}"]`); }
  else if (x.x39 === 'back') { if (s.k && s.step === 2) { s.step = 1; s.miss = false; draw39(o, `[data-k39=${s.k}]`); } else if (s.k && (s.say.trim() || s.name !== name39(s.k))) { s.over = 'quit'; draw39(o, '.jdlg button'); } else quitTo37(o); }
  else if (x.x39 === 'see') { s.over = 'see'; draw39(o, '.low .btn'); }
  else if (x.x39 === 'shut') shut39(o);
  else if (x.x39 === 'quit') quitTo37(o);
});
document.addEventListener('input', e => { const o = e.target.closest('.b39'); if (!o) return; const s = D39[o.dataset.d]; s[e.target.name] = e.target.value; if (e.target.name === 'name') { o.querySelector('.cv39 b').textContent = s.name || 'Tên bài'; if (s.miss && s.name.trim()) { s.miss = false; e.target.removeAttribute('aria-invalid'); o.querySelector('.fd39').classList.remove('bad'); o.querySelector('.er39')?.remove(); } } });
document.addEventListener('submit', e => {
  const o = e.target.closest('.b39'); if (!o) return; e.preventDefault(); const s = D39[o.dataset.d], v = o.closest('.view'); if (s.busy) return;
  if (!s.name.trim()) { s.miss = true; return draw39(o, '[name=name]'); }
  s.busy = true; draw39(o); setTimeout(() => { if (!o.isConnected) return; land38(o, f => put39(s, f)); }, 1200);
});
document.addEventListener('keydown', e => { const o = e.target.closest?.('.b39'); if (o && e.key === 'Escape' && D39[o.dataset.d].over) shut39(o); });
/* SCR-APP-40. Đồng ý xong làm tiếp đúng việc đang dở; Để sau thì giữ nguyên bình luận đã gõ */
const open39 = v => { v.insertAdjacentHTML('beforeend', layer39()); const o = v.querySelector('.b39'); o.classList.add('in'); o.querySelector('.c').focus({ preventScroll: true }); };
const ask40 = (v, why) => { v.insertAdjacentHTML('beforeend', layer40({ why })); v.querySelector('.b40 [data-x40=ok]').focus({ preventScroll: true }); };
const draw40 = (o, f) => { const s = G40[o.dataset.g]; o.classList.toggle('read', !!s.read); o.innerHTML = page40(s); o.querySelector(f)?.focus({ preventScroll: true }); };
const later40 = o => { const v = o.closest('.view'), talk = G40[o.dataset.g].why === 'talk'; o.remove(); v.querySelector(talk ? '.sayf38 input' : '[data-give37]')?.focus({ preventScroll: true }); };
document.addEventListener('click', e => {
  const o = e.target.closest('.b40'), b = e.target.closest('[data-x40]'); if (!o || !b) return; const s = G40[o.dataset.g], x = b.dataset.x40, v = o.closest('.view'); if (s.busy) return;
  if (x === 'read') { s.read = true; draw40(o, '.c'); }
  else if (x === 'unread') { s.read = false; draw40(o, '[data-x40=read]'); }
  else if (x === 'later') later40(o);
  else if (x === 'ok') { s.busy = true; draw40(o, '[data-x40=ok]'); setTimeout(() => { if (!o.isConnected) return; o.remove(); if (v.matches('.cm37')) K37[v.dataset.k].ok40 = true; if (s.why === 'talk') v.querySelector('.sayf38').requestSubmit(); else (s.why === 'spot' ? open56 : open39)(v); }, 700); }
});
document.addEventListener('keydown', e => { const o = e.target.closest?.('.b40'); if (!o || e.key !== 'Escape') return; const s = G40[o.dataset.g]; if (s.busy) return; if (s.read) { s.read = false; draw40(o, '[data-x40=read]'); } else later40(o); });
/* SCR-APP-41 */
const open41 = (v, at) => { const s = P38[v.querySelector('.b38').dataset.p]; v.insertAdjacentHTML('beforeend', layer41({ at, who: at === '' ? s.p.who : s.talks[at][0] })); v.querySelector('.s41 li button').focus({ preventScroll: true }); };
const draw41 = (o, f) => { o.innerHTML = page41(R41[o.dataset.r]); o.querySelector(f)?.focus({ preventScroll: true }); };
const shut41 = o => { const v = o.closest('.view'), at = R41[o.dataset.r].at; o.remove(); v.querySelector(at === '' ? '[data-x38=menu]' : `[data-rp41="${at}"]`)?.focus({ preventScroll: true }); };
const back41 = o => { const s = R41[o.dataset.r], w = s.why; s.why = ''; s.miss = false; draw41(o, `[data-why41="${w}"]`); };
document.addEventListener('click', e => {
  const o = e.target.closest('.b41'), b = e.target.closest('[data-x41],[data-why41]'); if (!o || !b) return; const s = R41[o.dataset.r]; if (s.busy) return;
  if (b.dataset.why41) { s.why = b.dataset.why41; draw41(o, s.why === 'Lý do khác' ? 'textarea' : '[type=submit]'); }
  else if (b.dataset.x41 === 'back') back41(o);
  else shut41(o);
});
document.addEventListener('input', e => { const o = e.target.closest('.b41'); if (!o) return; const s = R41[o.dataset.r], t = e.target; if (t.name === 'cut') s.cut = t.checked; else { s.more = t.value; if (s.miss && s.more.trim()) { s.miss = false; t.removeAttribute('aria-invalid'); o.querySelector('.fd39').classList.remove('bad'); o.querySelector('.er39')?.remove(); } } });
document.addEventListener('submit', e => {
  const o = e.target.closest('.b41'); if (!o) return; e.preventDefault(); const s = R41[o.dataset.r], v = o.closest('.view'); if (s.busy) return;
  if (s.why === 'Lý do khác' && !s.more.trim()) { s.miss = true; return draw41(o, 'textarea'); }
  s.busy = true; draw41(o, '[type=submit]'); setTimeout(() => {
    if (!o.isConnected) return; o.remove(); const p = v.querySelector('.b38'), q = P38[p.dataset.p]; (q.f.flag ||= new Set()).add(s.at === '' ? q.p.n : `${q.p.n}|${s.at}`);
    if (s.cut) cut38(p, s.who, `Đã gửi báo cáo, đã chặn ${s.who}`); else { tell20(p, q, () => draw38(p), 'Đã gửi báo cáo'); p.querySelector('[data-x38=menu]').focus({ preventScroll: true }); }
  }, 900);
});
document.addEventListener('keydown', e => { const o = e.target.closest?.('.b41'); if (!o || e.key !== 'Escape') return; const s = R41[o.dataset.r]; if (!s.busy) s.why ? back41(o) : shut41(o); });
/* SCR-APP-56. Nút ảnh lấy lần lượt ảnh mẫu của nơi đó */
const open56 = v => { v.insertAdjacentHTML('beforeend', layer56()); const o = v.querySelector('.b56'); o.classList.add('in'); o.querySelector('.c').focus({ preventScroll: true }); };
const draw56 = (o, f, keep) => { const t = o.querySelector('.roll56')?.scrollTop || 0; o.innerHTML = page56(D56[o.dataset.c]); if (keep) o.querySelector('.roll56').scrollTop = t; if (f) o.querySelector(f)?.focus({ preventScroll: true }); };
const quit56 = o => { const v = o.closest('.view'); if (v.matches('.cm37')) { o.remove(); v.querySelector('[data-give37]')?.focus({ preventScroll: true }); } else { Object.assign(D56[o.dataset.c], { step: 1, q: '', n: '', ph: [], at: 0, say: '', star: 0, marks: {}, over: false }); draw56(o, '.c'); } };
document.addEventListener('click', e => {
  const o = e.target.closest('.b56'), b = e.target.closest('button'); if (!o || !b) return; const s = D56[o.dataset.c], x = b.dataset; if (s.busy || s.load && x.x56 !== 'back') return;
  if (x.spot56) { const p = n => SPOT56.find(q => q[0] === n)?.[3]; if (s.n && p(s.n) !== p(x.spot56)) s.marks = {}; s.n = x.spot56; s.step = 2; draw56(o, s.ph.length ? '[data-x56=next]' : '[data-x56=photo]'); }
  else if (x.at56) { s.at = +x.at56; draw56(o, `[data-at56="${s.at}"]`, true); }
  else if (x.star56) { if (x.side56) s.marks[x.side56] = +x.star56; else { s.star = +x.star56; s.miss = false; } draw56(o, `[data-side56="${x.side56}"][data-star56="${x.star56}"]`, true); }
  else if (x.x56 === 'photo') { const l = SPOT56.find(q => q[0] === s.n)[5]; s.ph.push(l[s.ph.length % l.length]); s.at = s.ph.length - 1; draw56(o, '[data-x56=next]', true); }
  else if (x.x56 === 'drop') { s.ph.splice(s.at, 1); s.at = Math.max(0, s.at - 1); draw56(o, s.ph.length ? '[data-x56=drop]' : '[data-x56=photo]', true); }
  else if (x.x56 === 'next') { s.step = 3; draw56(o, '[data-star56="1"]'); }
  else if (x.x56 === 'wipe') { s.q = ''; draw56(o, '[name=q]'); }
  else if (x.x56 === 'stay') { s.over = false; draw56(o, '.c'); }
  else if (x.x56 === 'quit') quit56(o);
  else if (x.x56 === 'back') { if (s.step > 1) { s.step--; s.miss = false; draw56(o, '.c'); } else if (s.ph.length || s.say.trim()) { s.over = true; draw56(o, '.jdlg button'); } else quit56(o); }
  else if (x.x56 === 'post') { if (!s.star) { s.miss = true; return draw56(o, '[data-star56="1"]', true); } s.busy = true; draw56(o, '[data-x56=post]', true); setTimeout(() => { if (o.isConnected) land38(o, f => put56(s, f)); }, 1200); }
});
document.addEventListener('input', e => { const o = e.target.closest('.b56'); if (!o) return; const s = D56[o.dataset.c]; s[e.target.name] = e.target.value; if (e.target.name === 'q') { o.querySelector('.ls56').innerHTML = list56(s); o.querySelector('.wipe').hidden = !s.q; } });
document.addEventListener('keydown', e => { const o = e.target.closest?.('.b56'); if (o && e.key === 'Escape' && D56[o.dataset.c].over) { D56[o.dataset.c].over = false; draw56(o, '.c'); } });
/* SCR-APP-42, sửa hồ sơ: bấm mục nào mở bảng của mục đó, lưu xong thì dòng vừa sửa đổi theo */
const draw44 = (v, f) => { v.querySelector('.l44').innerHTML = lay44(S44[v.dataset.h]); if (f) { const x = v.querySelector(f); x?.focus({ preventScroll: true }); if (x?.matches('input')) x.setSelectionRange(99, 99); } };
const show44 = (v, k) => { const s = S44[v.dataset.h]; s.low = k; s.miss = ''; s.snack = ''; s.val = k === 'like' ? [...s.like] : k === 'm' ? s.m ? dong(s.m).slice(0, -2) : '' : k === 'age' ? s.age || '' : s.name; s.was = String(s.val); draw44(v, '.s44 input,.s44 :not(header)>button'); };
const shut44 = v => { const s = S44[v.dataset.h], k = s.low; s.low = ''; s.miss = ''; draw44(v, `[data-low44=${k}]`); };
const keep44 = (v, k, val) => { const s = S44[v.dataset.h]; s[k] = val; s.low = ''; s.busy = false; if (k === 'name' || k === 'ph') v.querySelector('.awho').innerHTML = who44(s); else v.querySelector('.my44').outerHTML = likes(s); tell20(v, s, () => draw44(v), 'Đã lưu'); v.querySelector(`[data-low44=${k === 'ph' ? 'face' : k}]`).focus({ preventScroll: true }); };
document.addEventListener('click', e => {
  const v = e.target.closest('.acct'), b = e.target.closest('[data-low44],.l44 button,[data-x44]'); if (!v || !b) return; const s = S44[v.dataset.h], x = b.dataset; if (s.busy) return;
  if (x.low44) show44(v, x.low44);
  else if (x.x44) { if (x.x44 === 'x' || String(s.val) === s.was) shut44(v); } /* đang sửa dở thì bấm ra ngoài không đóng */
  else if ('set44' in x) keep44(v, s.low, x.set44);
  else if ('face44' in x) keep44(v, 'ph', x.face44 && 'palms');
  else if (x.like44) { const l = s.val, i = l.indexOf(x.like44); i < 0 ? l.push(x.like44) : l.splice(i, 1); b.setAttribute('aria-pressed', i < 0); }
});
document.addEventListener('input', e => { const t = e.target, f = t.closest('.s44'); if (!f) return; const s = S44[f.closest('.acct').dataset.h]; if (s.low !== 'name') { const n = t.value.replace(/\D/g, ''); t.value = s.low === 'm' && n ? dong(+n).slice(0, -2) : n; } s.val = t.value; if (s.miss) { s.miss = ''; t.removeAttribute('aria-invalid'); t.closest('label').classList.remove('bad'); f.querySelector('.er39')?.remove(); } });
document.addEventListener('submit', e => {
  if (!e.target.matches('.s44')) return; e.preventDefault(); const v = e.target.closest('.acct'), s = S44[v.dataset.h], k = s.low, n = +String(s.val).replace(/\D/g, ''); if (s.busy) return;
  s.miss = k === 'name' && !s.val.trim() ? 'Nhập tên của bạn.' : k === 'm' && s.val && !n ? 'Ngân sách phải lớn hơn 0.' : k === 'age' && s.val !== '' && (n < 18 || n > 120) ? 'Tuổi chưa hợp lệ. Nhập từ 18 đến 120.' : '';
  if (s.miss) return draw44(v, '.s44 input');
  const val = k === 'name' ? s.val.trim() : k === 'like' ? T12.like.map(x => x[0]).filter(x => s.val.includes(x)) : n; s.busy = true; draw44(v, '[type=submit]'); setTimeout(() => keep44(v, k, val), 700);
});
document.addEventListener('keydown', e => { const v = e.key === 'Escape' && e.target.closest?.('.s44')?.closest('.acct'); if (v && !S44[v.dataset.h].busy) shut44(v); });
/* SCR-APP-42: mở Cài đặt, mở bản đồ lớn, chọn nơi trên bản đồ, ô số và tab mở danh sách bên dưới */
const lift42 = (v, k) => { const l = v.querySelector(`[data-lv=${k}]`); l.hidden = false; l.classList.add('in'); l.querySelector('.c').focus({ preventScroll: true }); };
const drop42 = l => { const v = l.closest('.acct'); l.hidden = true; l.classList.remove('in'); v.querySelector(l.dataset.lv === 'set' ? '.gr42' : '.op42').focus({ preventScroll: true }); };
document.addEventListener('click', e => {
  const b = e.target.closest('.acct button'); if (!b || b.closest('.l44,.jdlg')) return; const v = b.closest('.acct'), s = S44[v.dataset.h], x = b.dataset;
  if ('set42' in x) lift42(v, 'set');
  else if ('big42' in x) { s.at = -1; v.querySelector('[data-lv=big]').innerHTML = big42(s); lift42(v, 'big'); }
  else if ('shut42' in x) drop42(b.closest('.lv42'));
  else if (x.pin42) { s.at = s.at === +x.pin42 ? -1 : +x.pin42; v.querySelector('[data-lv=big]').innerHTML = big42(s); v.querySelector(`[data-pin42="${x.pin42}"]`).focus({ preventScroll: true }); }
  else if (x.tab42 || x.tile42 === 'spot' || x.tile42 === 'trip') {
    const c = v.querySelector('.ck42'); s.tab = x.tab42 || x.tile42; c.innerHTML = list42(s);
    if (x.tab42) c.querySelector(`[data-tab42=${s.tab}]`).focus({ preventScroll: true }); else c.scrollIntoView({ block: 'start', behavior: 'smooth' });
  }
});
document.addEventListener('keydown', e => { const l = e.key === 'Escape' && !e.defaultPrevented && e.target.closest?.('.lv42'); if (l && !l.closest('.acct').querySelector('.jdlg,.s44')) drop42(l); });
