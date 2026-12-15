/* AD-01 Đăng nhập quản trị. Địa chỉ riêng, không có lối đăng ký: tài khoản quản trị do chủ dự án tạo. Hai bước: email và mật khẩu, rồi mã 6 số từ ứng dụng xác thực */
STATE.au = () => ({ step: 0, e: '', p: '', code: '', er: '' });
SCREEN.login = S => {
  const u = S.au, two = u.step === 1;
  return `<div class="gate"><div class="card"><div class="brand"><i class="lg">${LaCa.dau('chibi')}</i><span><b>Travel Connect</b>Operation Portal</span></div><h1>${two ? 'Nhập mã xác thực' : 'Đăng nhập Operation Portal'}</h1><p>${two ? `Mở ứng dụng xác thực và nhập mã 6 số cho <b>${esc(u.e)}</b>.` : 'Chỉ dành cho nhóm vận hành và kiểm duyệt.'}</p>
${two ? `<label><small>Mã 6 số</small><input class="in code" data-f="code" inputmode="numeric" autocomplete="one-time-code" maxlength="6" value="${esc(u.code)}" aria-invalid="${!!u.er}"></label>` : `<label><small>Email</small><input class="in" data-f="e" type="email" autocomplete="username" value="${esc(u.e)}" aria-invalid="${!!u.er}"></label><label><small>Mật khẩu</small><input class="in" data-f="p" type="password" autocomplete="current-password" value="${esc(u.p)}" aria-invalid="${!!u.er}"></label>`}
${u.er ? `<p class="bad" role="alert">${I('warning-circle', 1)}${u.er}</p>` : ''}
<button type="button" class="btn primary block" ${a(two ? 'code01' : 'in01')}>${two ? 'Xác nhận' : 'Tiếp tục'}</button>${two ? `<button type="button" class="btn text block" ${a('back01')}>Dùng tài khoản khác</button>` : ''}</div><p class="foot">Quên mật khẩu hoặc mất ứng dụng xác thực: liên hệ chủ dự án để đặt lại.</p></div>`;
};
SCREEN.login.input = (app, e) => { if (e.matches('.in')) { app.S.au[e.dataset.f] = e.value; if (e.matches('.code')) e.value = app.S.au.code = e.value.replace(/\D/g, ''); } };
Object.assign(ACT, {
  in01(app) { const u = app.S.au; u.er = !u.e.trim() || !u.p ? 'Nhập email và mật khẩu.' : ''; if (!u.er) u.step = 1; app.draw(); },
  code01(app) { const u = app.S.au; u.er = u.code.length === 6 ? '' : 'Mã có 6 chữ số.'; if (u.er) return app.draw(); ACT.go(app, 'reports', 'Báo cáo'); },
  back01(app) { app.S.au = STATE.au(); app.draw(); },
});
MAN.push(['01', 'Đăng nhập Operation Portal', 'login', [
  ['', 'Email và mật khẩu', app => Object.assign(app.S.au, { e: 'tam@example.com', p: 'matkhau-dai' }) && app.draw()],
  ['b', 'Mã xác thực', app => { Object.assign(app.S.au, { e: 'tam@example.com', p: 'matkhau-dai' }); ACT.in01(app); app.S.au.code = '482193'; app.draw(); }],
]]);
