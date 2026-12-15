/* RD-74 Xoá tài khoản. OnDetour chỉ thấy lối vào, không mở. Hai bước và câu chữ theo page spec account-delete; không hỏi mật khẩu, không bắt gõ chữ xác nhận */
STATE.del74 = () => false;
/* Chuyến mình là Chủ chuyến mà có người đi cùng (R-13.5, Sang chốt 15/12): có Người sửa thì chuyến chuyển cho Người sửa vào chuyến sớm nhất, mình rời chuyến; không có Người sửa thì xoá chuyến, cả nhóm mất chuyến đó */
const lead74 = S => keys11(S).filter(k => !S.jobs[k].own && mem22(S.jobs[k]).length > 1);
const pass74 = S => lead74(S).filter(k => { const j = S.jobs[k]; return mem22(j).slice(1).some(n => acc13(j)[n] && role13(j, n) === 'edit'); });
SCREEN.erase = S => {
  const ks = keys11(S).filter(k => !S.jobs[k].own), go = pass74(S).length, lost = lead74(S).length - go, row = (ic, t, x) => `<div>${I(ic)}<span><b>${t}</b>${x}</span></div>`;
  return `<div class="c64 m11 st39 x74"><header>${ib('arrow-left', 'Quay lại', a('back'))}<h1>Xoá tài khoản</h1></header><div class="scroll" data-k="x74">
<p class="to74">Xoá vĩnh viễn tài khoản <b>${S.au.mail}</b></p>
<h2 class="sec">Dữ liệu bị xoá ngay</h2><div class="box11 li74">${row('user', 'Tài khoản và Hồ sơ du lịch', 'Đăng xuất khỏi mọi thiết bị')}${ks.length - go ? row('suitcase', ks.length ? `${ks.length - go} chuyến đi` : 'Mọi chuyến đi', `Cả lịch trình và phương án chờ chọn${lost ? `. ${lost} chuyến không có Người sửa nên người đi cùng cũng mất chuyến đó` : ''}`) : ''}${row('camera', 'Bài viết và ảnh', 'Những gì bạn đã đăng')}</div>
${go ? `<h2 class="sec">Chuyển cho người đi cùng</h2><div class="box11 li74">${row('users-three', `${go} chuyến đi`, 'Người sửa vào chuyến sớm nhất thành Chủ chuyến. Bạn rời khỏi chuyến, khoản chi bạn đã ghi vẫn giữ cho nhóm')}</div>` : ''}
<h2 class="sec">Dữ liệu xoá theo chu kỳ</h2><p class="nt39">Bản sao lưu và nhật ký hệ thống được xoá trong tối đa 30 ngày. Bản sao lưu chỉ dùng để phục hồi khi hệ thống gặp sự cố, không dùng để khôi phục tài khoản.</p>
<section class="vf39 wa74">${I('warning-circle', 1)}<p>Không thể khôi phục tài khoản sau khi xoá. Đăng ký lại cùng email sẽ là tài khoản mới, không có dữ liệu cũ.</p></section></div>
<footer class="ft31"><button type="button" class="btn destructive block" ${a('ask74')}>Xoá tài khoản</button><button type="button" class="btn text block" ${a('back')}>Giữ tài khoản</button></footer></div>`;
};
OVER.ask74 = S => `<section class="dialog dlg" role="alertdialog" aria-label="Xoá vĩnh viễn tài khoản?"><b>Xoá vĩnh viễn tài khoản?</b><p>${pass74(S).length ? 'Chuyến đi và lịch trình của bạn sẽ bị xoá ngay, trừ chuyến chuyển cho người đi cùng. Không khôi phục được.' : 'Mọi chuyến đi và lịch trình sẽ bị xoá ngay và không khôi phục được.'}</p><div class="acts"><button type="button" class="btn text" ${S.del74 ? 'disabled' : ''} ${a('close')}>Huỷ</button><button type="button" class="btn destructive" ${S.del74 ? 'disabled' : ''} ${a('ok74')}>${S.del74 ? 'Đang xoá…' : 'Xoá vĩnh viễn'}</button></div></section>`;
/* Xoá xong: đóng phiên, về màn chào. Email này đăng ký lại được, là tài khoản mới */
const wipe74 = app => { const { S } = app, acc = S.au.acc.filter(x => x.m !== S.au.mail); for (const k in S) delete S[k]; for (const k in STATE) S[k] = STATE[k](); Object.assign(S.au, { acc, mail: '' }); app.close(); app.stack = [{ n: 'welcome' }]; app.draw(); app.toast('Tài khoản của bạn đã được xoá.'); };
DO39.add('ok74');
Object.assign(ACT, {
  ask74(app) { app.open('ask74'); },
  /* Máy chủ xoá xong mới đóng phiên. Trong lúc chờ không đóng được hộp thoại */
  ok74(app) {
    const { S } = app; S.del74 = true; still58(app, 'ask74'); app.el.querySelector('.scrim').removeAttribute('data-a');
    setTimeout(() => wipe74(app), 1400);
  },
});
/* WB-03 Xoá tài khoản trên web, cho người không còn cài app (Google Play yêu cầu). Nhập email, mở liên kết trong email rồi xác nhận. Mọi email nhận cùng một câu, để không lộ email nào có tài khoản */
STATE.w74 = () => ({ st: '', e: '', er: '', m: '' });
SCREEN.web74 = S => {
  const w = S.w74, box = (ic, h, p) => `<div class="state">${I(ic, 1, 'ok72')}<b>${h}</b><p>${p}</p></div>`;
  const body = w.st === 'sent' ? box('envelope-simple', 'Kiểm tra hộp thư của bạn', `Nếu <b>${esc(w.e)}</b> có tài khoản, bạn sẽ nhận được email có liên kết xác nhận xoá trong vài phút. Liên kết dùng được trong 24 giờ.`) + `<button type="button" class="btn tonal block" ${a('box74')}>Mở hộp thư</button>`
    : w.st === 'ask' ? `<h1>Xoá vĩnh viễn tài khoản</h1><p>Tài khoản ${esc(hide72(w.m))}.</p><div class="box11 li74"><div>${I('user')}<span><b>Xoá ngay</b>Tài khoản, Hồ sơ du lịch, mọi chuyến đi, bài viết và ảnh. Đăng xuất khỏi mọi thiết bị.</span></div><div>${I('clock')}<span><b>Xoá trong tối đa 30 ngày</b>Bản sao lưu và nhật ký hệ thống.</span></div></div><div class="vf39 wa74">${I('warning-circle', 1)}<p>Không thể khôi phục tài khoản sau khi xoá. Chuyến đi bạn tạo có người đi cùng thì chuyển cho Người sửa vào chuyến sớm nhất; không có Người sửa thì cả nhóm mất chuyến đó.</p></div><button type="button" class="btn destructive block" ${a('ok74w')}>Xoá tài khoản</button>`
    : w.st === 'done' ? box('check-circle', 'Đã xoá tài khoản', 'Tài khoản và dữ liệu của bạn đã được xoá. Bản sao lưu sẽ được xoá trong tối đa 30 ngày.')
    : `<h1>Xoá tài khoản</h1><p>Nhập email bạn dùng để đăng nhập. Chúng tôi gửi liên kết xác nhận tới email đó. Bạn không cần cài ứng dụng.</p><div class="fm36 f71"><label><small>Email</small><span>${I('envelope-simple')}<input class="i74" type="email" autocomplete="email" inputmode="email" autocapitalize="none" spellcheck="false" value="${esc(w.e)}" aria-invalid="${!!w.er}" ${w.er ? 'aria-describedby="e74"' : ''}></span></label>${w.er ? `<p class="bad" id="e74">${w.er}</p>` : ''}</div><button type="button" class="btn primary block" ${a('send74')}>Gửi liên kết xác nhận</button><p class="nt74">Nếu bạn đăng nhập bằng Google, hãy nhập email Google đó.</p>`;
  return `<div class="c64 w47 w72"><header>${ib('x', 'Đóng', a('x74'))}<div><b>Xoá tài khoản</b><small>example.com/xoa-tai-khoan</small></div></header><div class="scroll" data-k="w74">${body}</div></div>`;
};
SCREEN.web74.input = (app, e) => { if (!e.matches('.i74')) return; const { w74 } = app.S; w74.e = e.value; if (w74.er) { w74.er = ''; e.setAttribute('aria-invalid', 'false'); app.el.querySelector('#e74')?.remove(); } };
OVER.box74 = () => sheet63('Hộp thư', '', `<article class="em72"><small>Travel Connect · 09:30</small><b>Xác nhận xoá tài khoản</b><p>Bạn vừa yêu cầu xoá tài khoản. Nếu không phải bạn, hãy bỏ qua email này, tài khoản vẫn giữ nguyên.</p><button type="button" class="btn destructive block" ${a('link74')}>Xác nhận xoá tài khoản</button></article>`, 's13');
Object.assign(ACT, {
  web74(app) { app.S.w74 = STATE.w74(); app.stack = [{ n: 'web74' }]; app.draw(); },
  x74(app) { app.stack = [{ n: 'welcome' }]; app.draw(); },
  send74(app) {
    const w = app.S.w74, e = w.e.trim();
    w.er = !e ? 'Nhập email.' : !MAIL71.test(e) ? 'Email không đúng định dạng.' : '';
    if (w.er) { app.draw(); if (!app.quiet) app.el.querySelector('.i74').focus(); return; }
    w.st = 'sent'; app.draw();
  },
  box74(app) { app.open('box74'); },
  link74(app) { const w = app.S.w74; app.close(); w.m = w.e.trim(); w.st = 'ask'; app.draw(); },
  ok74w(app) { const { S } = app, w = S.w74; S.au.acc = S.au.acc.filter(x => x.m !== w.m); w.st = 'done'; app.draw(); },
});
const web74 = f => app => { ACT.web74(app); f?.(app); };
const mail74 = app => { app.S.w74.e = MAIL39; ACT.send74(app); };
const on74 = f => app => { ACT.go(app, 'me'); ACT.go(app, 'settings', ''); ACT.go(app, 'erase', ''); f?.(app); };
MAN.push(['74', 'Xoá tài khoản', 'home', [
  ['', 'Dữ liệu nào bị xoá', on74()],
  ['b', 'Xác nhận lần hai', on74(app => ACT.ask74(app))],
  ['c', 'Đang xoá', on74(app => { app.S.del74 = true; ACT.ask74(app); })],
  ['d', 'Đã xoá', on74(wipe74)],
  ['e', 'Trang xoá tài khoản trên web', web74(app => { app.S.w74.e = MAIL39; app.draw(); })],
  ['f', 'Web: đã gửi liên kết xác nhận', web74(mail74)],
  ['g', 'Web: xác nhận xoá', web74(app => { mail74(app); ACT.link74(app); })],
  ['h', 'Web: đã xoá', web74(app => { mail74(app); ACT.link74(app); ACT.ok74w(app); })],
]]);
