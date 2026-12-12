/* Artboard màn app. Mỗi lần chỉ thiết kế một màn, chủ dự án duyệt rồi mới sang màn kế tiếp. Mã và tên màn theo design spec. */
const FLOWS = [
  ['Bắt đầu', [['01', 'Splash'], ['02', 'Hướng dẫn 1'], ['03', 'Hướng dẫn 2'], ['04', 'Hướng dẫn 3'], ['05', 'Đăng nhập'], ['53', 'Đăng ký'], ['54', 'Quên mật khẩu'], ['55', 'Xác minh email'], ['09', 'Điều khoản và chính sách'], ['10', 'Điều khoản khi vào bằng Google']]],
  ['Bốn màn chính', [['51', 'Trang chủ'], ['52', 'Khám phá'], ['11', 'Hành trình (Danh sách chuyến đi)'], ['42', 'Tài khoản']]],
  ['Tạo chuyến', [['12', 'Biểu mẫu chuyến đi'], ['13', 'Thứ tự điểm đến'], ['14', 'Nơi ở đã đặt'], ['16', 'Chờ tạo lịch trình'], ['17', 'Lỗi tạo lịch trình'], ['18', 'Giới hạn tạo lịch trình'], ['19', 'So sánh phương án']]],
  ['Chuyến đi', [['20', 'Lịch trình'], ['21', 'Bản đồ'], ['22', 'Chi phí'], ['24', 'Chi tiết hoạt động'], ['25', 'Sửa hoạt động'], ['26', 'Chọn địa điểm'], ['27', 'Chặng di chuyển'], ['28', 'Đổi thông tin chuyến'], ['30', 'Báo cáo nội dung']]],
  ['Chỉnh lịch với AI', [['15', 'Trò chuyện với AI'], ['29', 'Tối ưu lịch trình'], ['31', 'Hoạt động thay thế'], ['32', 'Thay địa điểm'], ['33', 'Gợi ý gần đây']]],
  ['Đi cùng nhau', [['34', 'Thành viên chuyến đi'], ['49', 'Lời mời chuyến đi'], ['23', 'Chi tiêu'], ['50', 'Khoản chi'], ['35', 'Chia chi phí']]],
  ['Cộng đồng', [['36', 'Địa điểm đã lưu'], ['37', 'Cộng đồng'], ['38', 'Bài đăng'], ['39', 'Đăng chuyến đi'], ['40', 'Điều khoản đăng bài'], ['41', 'Báo cáo bài đăng']]],
  ['Tài khoản và lỗi', [['44', 'Hồ sơ'], ['45', 'Liên kết tài khoản'], ['46', 'Quyền riêng tư'], ['47', 'Xoá tài khoản'], ['43', 'Thông tin ứng dụng'], ['48', 'Lỗi chung']]]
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
const art1 = `<div class="photo" style="background-image:url(../mockups/photos/vungtau.jpg)"></div><svg class="sky" viewBox="0 0 360 456" aria-hidden="true"><defs><mask id="t1" maskUnits="userSpaceOnUse" x="0" y="0" width="360" height="456"><path class="draw" pathLength="1" d="${TELLR}" fill="none" stroke="#fff" stroke-width="12"/></mask></defs><path mask="url(#t1)" d="${TELLR}" fill="none" stroke="var(--sun-400)" stroke-width="5" stroke-linecap="round" stroke-dasharray="2 13"/></svg>${TELL.map(([i, s, x, y], k) => `<span class="tell" style="left:${x}px;top:${y}px;--k:${k}">${icon(i, 'b')}${s}</span>`).join('')}${mascot('hi')}`;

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
const TL = topScreens('../mockups/photos/');
const NAVS = [['Trang chủ', 'home'], ['Khám phá', 'explore'], 0, ['Hành trình', 'luggage'], ['Tài khoản', 'person']];
const navbar = k => `<nav class="bottomnav" style="--i:${k}" aria-label="Điều hướng chính"><span class="bg" aria-hidden="true"><i></i><span><svg viewBox="0 0 120 60"><path d="M0 0H11.16A12 12 0 0 1 23.12 11.02A37 37 0 0 0 96.88 11.02A12 12 0 0 1 108.84 0H120V60H0Z"/></svg><i></i></span><i></i></span><span class="ind"></span>${NAVS.map((x, i) => x ? `<button type="button" ${i === k ? 'aria-current="page"' : ''}>${navIcon(x[1])}${x[0]}</button>` : `<button type="button" class="ai" aria-label="Tạo với AI"><span class="aidisc">${mascot('hi', 'inv still')}</span></button>`).join('')}</nav>`;
const main = (k, body, { at = '09:30' } = {}) => `<div class="view ui main"><span class="sys ink" aria-hidden="true">${at}<i></i></span><div class="roll">${body}</div>${navbar(k)}<span class="home dark" aria-hidden="true"></span></div>`;
const nb = t => t.replace(/ /g, '&nbsp;');
const pic = p => `style="background-image:url(../mockups/photos/${p}.jpg)"`;
const rail = (city = 'Vũng Tàu', list = ['Công viên Bãi Trước', 'Tượng Chúa Kitô Vua', 'Hải đăng Vũng Tàu']) => `<div class="tl-sec"><h4>Nơi tham quan ở ${nb(city)}</h4><button type="button">Xem tất cả</button></div><div class="tl-rail">${list.map(n => `<article class="tl-tile no">${icon('landscape', 'd', 'duo')}<span class="tl-cap"><b>${n}</b>Tham quan</span></article>`).join('')}</div>`;
const DN = ['Đà Nẵng', ['Cầu Rồng', 'Bán đảo Sơn Trà', 'Bãi biển Mỹ Khê']];
const draft = TL.row('danang', 'Đà Nẵng, Hội An', 'Có phương án, chưa chọn', 'data-plans');
/* Nơi trong lịch không có ảnh từ backend: ảnh trên thẻ là ảnh điểm đến và không ghi tên nơi đó lên ảnh */
const spot = (ic, small, name, desc = '') => `<div class="tl-next"><i>${icon(ic, 'd', 'duo')}</i><span><small>${small}</small><b>${name}</b>${desc}</span></div>`;
/* SCR-APP-51b, người mới: trợ lý AI, banner, Kiểu đi, Lịch trình gợi ý. Cả bốn đều mở Biểu mẫu chuyến đi, chỉ khác phần điền sẵn.
 * Ý tưởng là nội dung đặt sẵn trong app, không phải kết quả AI: không nón lá, không nét đứt, không ghi giá. Sở thích lấy từ tám nhóm của backend */
const IDEAS = [[['dalat'], 'Đà Lạt', 3, 'Thiên nhiên, chụp ảnh'], [['danang', 'hoian'], 'Đà Nẵng, Hội An', 4, 'Biển, ẩm thực'], [['hanoi'], 'Hà Nội', 2, 'Văn hoá, lịch sử'], [['vungtau'], 'Vũng Tàu', 2, 'Biển, nghỉ dưỡng']];
const ideas = `<div class="tl-sec"><h4>Lịch trình gợi ý</h4></div><div class="tl-rail">${IDEAS.map(([ps, n, d, t]) => `<button type="button" class="idea" aria-label="Dùng ý tưởng ${n} ${d} ngày, ${t}">${ps.map(p => `<i ${pic(p)}></i>`).join('')}<em>${d} ngày</em><span class="tl-cap"><b>${n}</b>${t}</span></button>`).join('')}</div>`;
/* Banner tự chạy 5 giây một tấm; vuốt, chạm hoặc bấm dừng thì thôi chạy. Nội dung đặt sẵn trong app, không phải quảng cáo */
const PROMO = [['vungtau', 'Cuối tuần đi biển?', 'Vũng Tàu, 2 ngày'], ['hoian', 'Ăn gì ở Hội An?', 'Lên một chuyến ẩm thực'], ['hanoi', 'Hai ngày ở Hà Nội', 'Văn hoá, lịch sử']];
const promo = `<section class="promo" aria-roledescription="băng chuyền" aria-label="Gợi ý cho bạn"><div class="track">${PROMO.map(([p, t, d], k) => `<button type="button" ${pic(p)} aria-label="${k + 1} trên ${PROMO.length}: ${t} ${d}"><span><b>${t}</b>${d}</span></button>`).join('')}</div><div class="ctl"><span class="pg" aria-hidden="true">${PROMO.map((_, k) => `<i class="${k ? '' : 'on'}"></i>`).join('')}</span><button type="button" class="pp" aria-label="Dừng banner">${icon('pause', 'f')}</button></div></section>`;
/* Tám nhóm sở thích của backend (`Interest`), bấm một nhóm thì biểu mẫu mở ra với nhóm đó đã chọn */
const KINDS = [['beach', 'Biển'], ['nature', 'Thiên nhiên'], ['restaurant', 'Ẩm thực'], ['culture', 'Văn hoá, lịch sử'], ['camera', 'Chụp ảnh'], ['shopping', 'Mua sắm'], ['fun', 'Vui chơi'], ['relax', 'Nghỉ dưỡng']];
const kinds = `<div class="tl-sec"><h4>Bạn thích kiểu đi nào?</h4></div><div class="kinds">${KINDS.map(([i, n]) => `<button type="button"><i>${icon(i, 'd', 'duo')}</i>${n}</button>`).join('')}</div>`;
/* Ô tìm: gõ thì app tìm trong sáu điểm đến và các ý tưởng có sẵn. Câu hỏi tự do cho AI chờ backend (M3) */
const seek = (v = '', { trips = false, open = false } = {}) => `<label class="seek ${v ? 'on' : ''}">${icon('search', 'b')}<input type="search" aria-label="${trips ? 'Tìm chuyến, nơi đi' : 'Tìm nơi muốn đi'}" placeholder="${trips ? 'Tìm chuyến, nơi đi' : 'Tìm nơi muốn đi'}" value="${v}">${v ? `<button type="button" class="iconbtn" aria-label="Xoá chữ đã gõ">${icon('close', 'b')}</button>` : trips ? `<button type="button" class="iconbtn more" aria-expanded="${open}" aria-label="Chuyến của bạn">${icon('arrowDown', 'b')}</button>` : `<span class="tl-disc">${mascot('hi', 'inv still')}</span>`}</label>`;
/* Lối vào trợ lý AI (SCR-APP-15): cả thẻ là một nút. Khi backend chưa có phần trò chuyện thì mở Biểu mẫu chuyến đi */
const asst = `<div class="tl-pad"><button type="button" class="asst" aria-label="Hỏi trợ lý AI: lên lịch, hỏi địa điểm"><svg class="sky" viewBox="0 0 328 148" preserveAspectRatio="none" aria-hidden="true"><circle class="glow" cx="66" cy="76" r="68"/><circle class="glow" cx="66" cy="76" r="46"/><path class="m1" d="M0 104C26 84 48 76 74 92C98 107 122 58 158 62C192 66 206 98 236 80C262 64 300 60 328 78V148H0Z"/><path class="m2" d="M0 124C36 106 78 110 118 120C166 132 214 102 258 110C290 116 308 124 328 118V148H0Z"/><ellipse class="m2" cx="66" cy="131" rx="24" ry="5"/></svg><svg class="skyway" viewBox="252 14 64 32" aria-hidden="true"><path class="way" d="M256 36C263 23 276 19 288 28"/><path class="flag" d="M297 19a9 9 0 0 1 9 9c0 7-9 15-9 15s-9-8-9-15a9 9 0 0 1 9-9Z"/><circle class="dot" cx="297" cy="28" r="3.200"/></svg>${mascot('hi', 'inv')}<span class="txt"><b>Trợ lý AI</b><span class="sub">Lên lịch, ${nb('hỏi địa điểm')}</span><span class="field"><span>Đi đâu, ${nb('ăn gì?')}</span><i>${icon('arrowRight', 'b')}</i></span></span></button></div>`;
const hit = (p, t, d) => `<button type="button" class="hit"><i ${pic(p)}></i><span><b>${t}</b>${d}</span>${icon('arrowRight')}</button>`;
/* Đã có chuyến: ô tìm có mũi tên, bấm thì sổ xuống các chuyến của mình. Tối đa ba chuyến, còn nữa thì có "Xem tất cả" */
const TRIP = { vt: ['vungtau', 'Vũng Tàu', 'Còn 6 ngày'], vtNow: ['vungtau', 'Vũng Tàu', 'Đang đi, ngày 2'], dn: ['danang', 'Đà Nẵng, Hội An', 'Có phương án, chưa chọn'], dnAi: ['danang', 'Đà Nẵng, Hội An', 'AI đang xếp lịch'], dl: ['dalat', 'Đà Lạt', 'Đã đi, 12/09/2026'] };
const combo = (list, open = false) => `<div class="tl-pad combo-pad"><div class="combo ${open ? 'open' : ''}">${seek('', { trips: true, open })}<div class="drop"><h4>Chuyến của bạn</h4>${list.map(t => hit(...TRIP[t])).join('')}<button type="button" class="hit new"><i>${icon('add', 'b')}</i><span><b>Tạo chuyến mới</b></span></button></div></div></div>`;
/* Tên mẫu. Backend chưa có tên người dùng; chưa có tên thì chỉ hiện lời chào */
const USERNAME = 'Minh Anh';
const home = {
  soon: open => main(0, TL.head(`Sắp đi ${nb('Vũng Tàu')} rồi!`, 'Chào buổi sáng', USERNAME) + combo(['vt', 'dn', 'dl'], open) + `<div class="tl-pad">${TL.hero(TL.first)}${draft}</div>` + rail()),
  fresh: () => main(0, TL.head('Bạn muốn đi đâu?', 'Chào buổi sáng', USERNAME) + asst + promo + kinds + ideas),
  pick: () => main(0, TL.head('Làm tiếp chuyến của bạn nhé', 'Chào buổi sáng', USERNAME) + combo(['dn']) + `<div class="tl-pad"><article class="tl-trip pend"><span class="tl-ph" ${pic('danang')}><span class="tl-cap"><b>Đà Nẵng, Hội An</b>T7, 09/01/2027 đến T3, 12/01/2027</span></span><div class="tl-go"><p>${HAT}<span>AI đã đề xuất phương án cho chuyến này. Bạn xem rồi chọn một.</span></p><button type="button" class="btn primary">Chọn phương án</button></div></article></div>` + rail(...DN)),
  making: () => main(0, TL.head('Đang lên lịch cho bạn', 'Chào buổi sáng', USERNAME) + combo(['dnAi']) + `<div class="tl-pad"><button type="button" class="tl-trip pend"><span class="tl-ph" ${pic('danang')}><span class="tl-cap"><b>Đà Nẵng, Hội An</b>T7, 09/01/2027 đến T3, 12/01/2027</span></span><span class="cook">${mascot('think')}<span><b>AI đang xếp lịch</b>Bước 3 trên 4. Bạn cứ làm việc khác, lịch vẫn được tạo tiếp.</span><span class="steps" role="progressbar" aria-label="Tiến độ xếp lịch" aria-valuemin="0" aria-valuemax="4" aria-valuenow="3"><i></i><i></i><i class="now"></i><i></i></span></span></button></div>` + rail(...DN)),
  going: () => main(0, TL.head(`Ngày 2 ở ${nb('Vũng Tàu')}`, 'T7, 19/12/2026', USERNAME) + combo(['vtNow', 'dn', 'dl']) + `<div class="tl-pad"><article class="tl-trip"><span class="tl-ph slim" ${pic('vungtau')}><em>Tiếp theo, 10:30</em></span>${spot('landscape', 'Tham quan, 10:30 đến 11:30', 'Tượng Chúa Kitô Vua')}<div class="tl-go flat"><p>${icon('car')}<span>9 phút, 2,1 km từ Hải đăng Vũng Tàu</span></p><p class="warn">${icon('warning', 'f')}<span>Chưa rõ giờ mở cửa, kiểm trước khi đi</span></p><div><button type="button" class="btn primary">Xem bản đồ</button><button type="button" class="btn tonal">Lịch hôm nay</button></div></div></article></div><div class="tl-sec"><h4>Sau đó</h4></div><div class="tl-pad"><ol class="after">${[['15:30', 'landscape', 'Công viên Bãi Trước', 'Tham quan'], ['18:00', 'landscape', 'Bãi Sau', 'Tham quan']].map(([t, i, n, d]) => `<li><time>${t}</time><i>${icon(i, 'd', 'duo')}</i><span><b>${n}</b>${d}</span></li>`).join('')}</ol></div>`),
  done: () => main(0, TL.head('Hôm nay đã xong', 'Chào buổi tối', USERNAME) + combo(['vtNow', 'dn', 'dl']) + `<div class="tl-pad"><article class="tl-trip"><span class="tl-ph slim" ${pic('vungtau')}><em>Ngày mai, 08:30</em></span>${spot('landscape', 'Điểm đầu tiên của ngày 3', 'Hòn Bà', 'Tham quan')}<div class="tl-go flat"><div><button type="button" class="btn primary">Xem lịch ngày mai</button></div></div></article><div class="rest">${mascot('sleep')}<p>Nghỉ ngơi nhé, mai mình đi tiếp.</p></div></div>`, { at: '20:15' }),
  load: () => main(0, `${TL.bar()}<div class="tl-head"><p><span>Chào buổi sáng</span><span class="skel" style="width:88px;height:16px;margin-top:4px"></span></p><div class="skel" style="width:220px;height:30px;margin-top:8px"></div></div><div class="tl-pad" role="status" aria-label="Đang tải"><div class="skel" style="height:64px;border-radius:32px"></div><div class="skel" style="height:296px;border-radius:24px"></div></div><div class="tl-sec"><div class="skel" style="width:190px;height:20px"></div></div><div class="tl-rail">${'<div class="skel" style="width:148px;height:184px;border-radius:20px"></div>'.repeat(3)}</div>`)
};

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
  '51': [['', home.soon()], ['Người mới', home.fresh()], ['Có phương án chờ chọn', home.pick()], ['AI đang xếp lịch', home.making()], ['Đang đi', home.going()], ['Đang đi, hết lịch hôm nay', home.done()], ['Đang tải', home.load()], null, ['Sắp đi, mở danh sách chuyến', home.soon(true)]]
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
  tr.addEventListener('scroll', () => b.querySelectorAll('.pg i').forEach((d, k) => d.classList.toggle('on', k === at())), { passive: true });
  new IntersectionObserver(([e]) => { seen = e.isIntersecting; }, { threshold: .6 }).observe(tr);
  setInterval(() => { if (run && seen && !document.hidden) tr.scrollTo({ left: (at() + 1) % n * tr.clientWidth, behavior: calm.matches ? 'auto' : 'smooth' }); }, 5000);
});
/* Ô tìm có mũi tên: bấm thì mở hoặc đóng danh sách chuyến; chạm ra ngoài hoặc phím Esc thì đóng */
const setCombo = (c, on) => { c.classList.toggle('open', on); c.querySelector('.more').setAttribute('aria-expanded', on); };
document.addEventListener('click', e => {
  const b = e.target.closest('.combo .more'), v = e.target.closest('.view');
  if (b) { e.preventDefault(); const c = b.closest('.combo'); return setCombo(c, !c.classList.contains('open')); }
  if (v && !e.target.closest('.combo')) v.querySelectorAll('.combo.open').forEach(c => setCombo(c, false));
});
document.addEventListener('keydown', e => { const c = e.key === 'Escape' && e.target.closest('.combo.open'); if (c) { setCombo(c, false); c.querySelector('.more').focus(); } });
