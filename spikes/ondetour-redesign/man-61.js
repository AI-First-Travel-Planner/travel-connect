/* RD-61 AI đang lên lịch trình. Rời màn thì AI vẫn làm tiếp, kết quả chờ ở Trang chủ. Mỗi lúc chỉ chạy một lượt */
STATE.jobs = () => [];
const PLACES = [['Đà Lạt', 'dalat'], ['Hội An', 'hoianst'], ['Vũng Tàu', 'vungtau'], ['Huế', 'hue'], ['Đà Nẵng', 'danang'], ['Nha Trang', 'nhatrang'], ['Hà Nội', 'hanoi'], ['Hà Tiên', 'hatien'], ['Hồ Chí Minh', 'hcm'], ['Sài Gòn', 'hcm']];
const where = q => PLACES.find(([n]) => q.toLowerCase().includes(n.toLowerCase()));
const jobName = j => [city11(j), j.d].filter(Boolean).join(', ');
const jobRow = (j, i) => `<button type="button" class="mini job ${j.done ? 'done' : ''}" ${a('seeJob', i)}><i ${j.done && where(j.q) ? IMG(where(j.q)[1]) : ''}>${j.done && where(j.q) ? '' : mascot(j.done ? 'happy' : 'think', 'inv')}</i><span><b>${jobName(j)}</b>${j.idle ? 'Chưa có lịch trình' : j.off && !j.fresh && j.done ? 'Lịch trình chưa khớp' : j.done && j.cur && !j.fresh ? 'Đã lưu lịch trình' : j.done ? 'Có 3 phương án, chọn một' : 'AI đang lên lịch trình'}</span>${I('caret-right')}</button>`;
/* Cảnh nền lặp sau mỗi 360px nên trôi liền mạch */
const hill = (c, d) => `<svg class="${c}" viewBox="0 0 720 300" aria-hidden="true"><path d="${d}"/><path d="${d}" transform="translate(360)"/></svg>`;
const SIGHTS = ['hoianst', 'mykhe', 'cham', 'dalat'];
const planBody = j => `<div class="say"><h1>${j.done ? 'Xong rồi!<br>Có 3 phương án' : 'AI đang<br>lên lịch trình'}</h1><p>${j.done ? 'Chọn một phương án, rồi chỉnh tiếp.' : 'Thường mất dưới một phút.'}</p></div>
${j.done ? `<div class="fan" aria-hidden="true">${[SIGHTS[1], SIGHTS[0], SIGHTS[3]].map(p => `<i ${IMG(p)}></i>`).join('')}</div>` : SIGHTS.map((p, i) => `<span class="sight" style="--n:${i}" aria-hidden="true"><i ${IMG(p)}></i></span>`).join('')}
<div class="walker">${mascot(j.done ? 'happy' : 'think', 'inv')}${j.done ? cheer() : ''}</div>
<div class="foot">${j.done ? `<button type="button" class="btn block see" ${a('options')}>Xem 3 phương án</button>` : ''}<button type="button" class="btn text block" ${a('go', 'home', 'Trang chủ')}>${j.done ? 'Để sau' : 'Về Trang chủ, xong sẽ báo'}</button></div>`;
SCREEN.plan = S => {
  const j = S.jobs[S.job];
  return `<div class="trip61 ${j.done ? 'done' : ''}"><span class="sun"></span>${hill('far', 'M0 300V150C50 150 70 60 120 60S190 130 230 130S290 90 310 100S340 150 360 150V300Z')}${hill('near', 'M0 300V120C60 120 80 170 150 160S240 70 290 80S330 120 360 120V300Z')}<span class="ground"></span><span class="road"></span><div class="act" role="status">${planBody(j)}</div></div>`;
};
SCREEN.plan.after = app => app.el.classList.add('blue');
const finish = (app, j) => {
  const k = keys11(app.S).find(k => app.S.jobs[k] === j);
  /* Chuyến đã bị xoá trong lúc chờ */
  if (k == null) return;
  j.done = true;
  /* Giữ nguyên cảnh nền để không bị giật, chỉ thay phần phía trước */
  const now = app.top().n === 'plan' && app.S.jobs[app.S.job] === j && app.el.querySelector('.trip61');
  if (now) { now.classList.add('done'); now.querySelector('.act').innerHTML = planBody(j); return; }
  /* Đang gõ ở Trang chủ thì chỉ thay đúng dòng này, không vẽ lại cả màn */
  const row = app.el.querySelector(`[data-a='${JSON.stringify(['seeJob', k])}']`);
  if (row) row.outerHTML = jobRow(j, k);
  app.toast(`${jobName(j)}: đã có 3 phương án`);
};
/* Đổi thông tin chuyến giữa chừng thì lượt cũ bị bỏ, kết quả của nó không tính nữa */
const runJob = (app, j) => { const run = j.run = (j.run || 0) + 1; if (!app.quiet) setTimeout(() => run === j.run && finish(app, j), 8000); };
Object.assign(ACT, {
  plan(app) {
    const { S } = app, { q, d, n, b } = S.home, run = keys11(S).find(k => !S.jobs[k].done);
    if (run != null) { ACT.seeJob(app, run); return app.toast('Chuyến này sắp xong. Bạn đợi một chút rồi lên chuyến tiếp nhé'); }
    const j = { q: q.trim(), d, n, b, done: false };
    S.jobs.push(j);
    Object.assign(S.home, { q: '', d: '', n: '', b: '' });
    ACT.seeJob(app, S.jobs.length - 1);
    runJob(app, j);
  },
  seeJob(app, i) { const j = app.S.jobs[i]; app.S.job = i; if (j.idle) return ACT.info31(app); if (j.done && j.cur && !j.fresh) { app.S.day = today11(j) < j.cur.days.length ? Math.max(0, today11(j)) : 0; return ACT.go(app, 'itinerary', 'Lịch trình ' + jobName(j)); } if (j.done) return ACT.options(app); app.stack.push({ n: 'plan' }); app.draw(); },
});
const ask = app => { ACT.idea(app, 0); ACT.plan(app); };
MAN.push(['61', 'AI đang lên lịch trình', 'home', [
  ['', 'Đang lên lịch', ask],
  ['b', 'Về Trang chủ trong lúc chờ', app => { ask(app); ACT.go(app, 'home'); }],
  ['c', 'Đã xong', app => { ask(app); app.S.jobs[0].done = true; app.draw(); }],
]]);
