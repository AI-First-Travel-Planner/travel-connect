/* AD-02 Hàng báo cáo. Nhiều người báo cùng một nội dung thì gộp một dòng. Xếp nội dung bị báo nhiều lượt lên trước, bằng nhau thì cái chờ lâu hơn lên trước. Người bị báo không biết ai báo */
const KIND02 = ['Bài check-in', 'Lịch trình chia sẻ', 'Bình luận', 'Tin nhắn', 'Người dùng'];
/* k: loại · t: nội dung tóm tắt · ph: ảnh · by: người đăng hoặc người bị báo · why: lý do được chọn nhiều nhất · n: số lượt báo · h: báo lần đầu cách đây mấy giờ · out: kết quả khi đã xử lý */
STATE.rep = () => ({ tab: 0, k: -1, l: [
  { id: 'r1', k: 0, t: 'Giảm 50% tour Bà Nà, nhắn Zalo 09xx để đặt', ph: 'danang', by: 'Tour Giá Rẻ ĐN', why: 'Quảng cáo, làm phiền', n: 7, h: 5 },
  { id: 'r2', k: 4, t: 'Ảnh đại diện và tên giống tài khoản Minh Anh', by: 'minh.anh.official', why: 'Giả làm người khác', n: 4, h: 20 },
  { id: 'r3', k: 2, t: 'Quán này dở tệ, chủ quán là …', by: 'Khách vãng lai 88', why: 'Nội dung xúc phạm hoặc phản cảm', n: 3, h: 9 },
  { id: 'r4', k: 1, t: 'Hội An 2 ngày: Chùa Cầu mở cửa 24 giờ, vào miễn phí', ph: 'hoianst', by: 'Quốc Huy', why: 'Thông tin sai về địa điểm', n: 2, h: 30 },
  { id: 'r5', k: 3, t: 'Tin nhắn trong nhóm chuyến Đà Lạt', by: 'Nam Phong', why: 'Không ghi lý do', n: 1, h: 2 },
  { id: 'r6', k: 0, t: 'Mì Quảng Bà Mua, tô đặc biệt 45k', ph: 'miquang', by: 'Minh Anh', why: 'Nội dung xúc phạm hoặc phản cảm', n: 1, h: 50 },
  { id: 'r7', k: 0, t: 'Bãi Sau lúc sáu giờ sáng', ph: 'baisau', by: 'Thu Hà', why: 'Quảng cáo, làm phiền', n: 1, h: 72, done: 1, out: 'Giữ nguyên', who: 'Thanh Tâm', at: 'Hôm qua 16:20' },
  { id: 'r8', k: 2, t: 'Vào link này nhận quà …', by: 'qua-tang-2026', why: 'Quảng cáo, làm phiền', n: 5, h: 80, done: 1, out: 'Đã ẩn, khoá tài khoản', who: 'Thanh Tâm', at: 'Hôm qua 09:05' },
] });
const ago02 = h => h < 24 ? `${h} giờ trước` : `${Math.floor(h / 24)} ngày trước`;
const list02 = r => r.l.filter(x => !!x.done === !!r.tab && (r.k < 0 || x.k === r.k)).sort((x, y) => r.tab ? 0 : y.n - x.n || y.h - x.h);
SCREEN.reports = S => {
  const r = S.rep, l = list02(r), wait = r.l.filter(x => !x.done).length;
  const head = r.tab ? '<th>Nội dung</th><th>Loại</th><th>Kết quả</th><th>Người xử lý</th><th>Lúc</th>' : '<th>Nội dung</th><th>Loại</th><th>Lý do nhiều nhất</th><th class="num">Lượt báo</th><th>Báo lần đầu</th>';
  const row = x => `<tr ${a('open', 'report', 'Chi tiết báo cáo', x.id)} tabindex="0"><td><span class="ct">${x.ph ? `<i style="background-image:url(photos/${x.ph}.jpg)"></i>` : `<i class="no">${I(x.k === 4 ? 'user' : x.k === 3 ? 'chat-circle' : 'quotes')}</i>`}<span><b>${esc(x.t)}</b>${esc(x.by)}</span></span></td><td>${KIND02[x.k]}</td>${r.tab ? `<td><span class="tag ${/khoá|ẩn/i.test(x.out) ? 'hid' : ''}">${x.out}</span></td><td>${x.who}</td><td>${x.at}</td>` : `<td>${x.why}</td><td class="num">${x.n >= 3 ? `<b class="hot">${I('warning', 1)}${x.n}</b>` : `<b>${x.n}</b>`}</td><td>${ago02(x.h)}</td>`}</tr>`;
  return shell(S, 'reports', `<header class="hd"><h1>Báo cáo</h1><p>Nội dung người dùng báo vi phạm. Mở từng báo cáo để ẩn nội dung, giữ nguyên hoặc khoá tài khoản.</p></header>
<div class="adtabs" role="tablist">${['Chờ xử lý', 'Đã xử lý'].map((t, i) => `<button type="button" role="tab" aria-selected="${i === r.tab}" ${a('tab02', i)}>${t}${i ? '' : ` <em>${wait}</em>`}</button>`).join('')}</div>
<div class="chips">${['Tất cả', ...KIND02].map((t, i) => `<button type="button" class="chip" aria-pressed="${i - 1 === r.k}" ${a('kind02', i - 1)}>${t}</button>`).join('')}</div>
${l.length ? `<table class="tb"><thead><tr>${head}</tr></thead><tbody>${l.map(row).join('')}</tbody></table>` : `<div class="empty">${LaCa.nv('chibi', r.tab ? 'hi' : 'happy', 'mc still')}<b>${r.tab ? 'Chưa có báo cáo nào được xử lý' : 'Không còn báo cáo chờ xử lý'}</b><p>${r.tab ? 'Báo cáo đã xử lý sẽ nằm ở đây.' : 'Báo cáo mới sẽ hiện ở đây.'}</p></div>`}`);
};
Object.assign(ACT, {
  tab02(app, i) { Object.assign(app.S.rep, { tab: i, k: -1 }); app.draw(); },
  kind02(app, k) { app.S.rep.k = k; app.draw(); },
});
MAN.push(['02', 'Hàng báo cáo', 'reports', [
  ['', 'Chờ xử lý'],
  ['b', 'Lọc theo loại: Tin nhắn', app => ACT.kind02(app, 3)],
  ['c', 'Đã xử lý', app => ACT.tab02(app, 1)],
  ['d', 'Không còn báo cáo chờ', app => { app.S.rep.l.forEach(x => { x.done = 1; x.out ??= 'Giữ nguyên'; x.who ??= 'Thanh Tâm'; x.at ??= 'Hôm nay 10:12'; }); app.draw(); }],
]]);
