/* Bốn màn cấp đầu: Trang chủ, Khám phá, Hành trình, Tài khoản. Dùng chung cho trang design system và điện thoại chạy thử.
 * Cần nạp sau icons.js và mascot.js. Tên quán, giờ, số chuyến là dữ liệu minh hoạ. */
const AVATAR = '<svg viewBox="0 0 96 96" aria-hidden="true"><path fill="#BFDDFF" d="M0 0h96v96H0z"/><path fill="#0B2E5E" d="M27 40h42v24a8 8 0 0 1-8 8H35a8 8 0 0 1-8-8z"/><path fill="#0862D2" d="M12 96c2-18 16-25 36-25s34 7 36 25z"/><path fill="#F2BC92" d="M41 58h14v13a7 7 0 0 1-14 0z"/><ellipse cx="48" cy="48" rx="17" ry="18" fill="#FFD5B2"/><path fill="#FFC22E" d="M48 7c9 14 24 24 38 29 3 2 2 6-2 6H12c-4 0-5-4-2-6C24 31 39 21 48 7z"/><g fill="#0B2E5E"><circle cx="41" cy="50" r="2.300"/><circle cx="55" cy="50" r="2.300"/></g><path fill="none" stroke="#0B2E5E" stroke-width="2.400" stroke-linecap="round" d="M42 57c3 4 9 4 12 0"/></svg>';
const topScreens = base => {
  const bg = p => `style="background-image:url(${base}${p}.jpg)"`;
  const duo = n => icon(n, 'd', 'duo');
  const avatar = (c = '') => `<span class="tl-avatar ${c}">${AVATAR}</span>`;
  const head = (t, s) => `<div class="tl-bar"><b aria-hidden="true">${t}</b><button type="button" data-go="4" aria-label="Mở tài khoản">${avatar()}</button></div><div class="tl-head"><p>${s}</p><h3>${t}</h3></div>`;
  const ask = `<button type="button" class="tl-ask" data-go="2"><span class="tl-disc">${mascot('hi', 'inv still')}</span><span><b>Bạn muốn đi đâu tiếp?</b>AI gợi ý ba phương án</span></button>`;
  const hero = (foot = '') => `<button type="button" class="tl-trip" data-open="honba|Vũng Tàu cuối tuần"><span class="tl-ph" ${bg('honba')}><em>Còn 6 ngày</em><span class="tl-cap"><b>Vũng Tàu cuối tuần</b>T6, 18/12/2026 đến CN, 20/12/2026</span></span>${foot}</button>`;
  const first = `<span class="tl-next"><i ${bg('banhkhot')}></i><span><small>Điểm đầu tiên, 08:00</small><b>Quán bánh khọt</b></span></span>`;
  const row = (p, t, s, act = '') => `<${act ? 'button type="button" ' + act : 'div'} class="tl-row"><i ${bg(p)}></i><span><b>${t}</b>${s}</span>${act ? icon('arrowRight', 'r') : ''}</${act ? 'button' : 'div'}>`;
  /* Không có ảnh thì hiện khung theo loại địa điểm (FL2-20) */
  const tile = ([g, p, t, s], c = '') => `<article class="tl-tile ${c} ${PIC.has(p) ? '' : 'no'}" data-g="${g}" ${PIC.has(p) ? bg(p) : ''}>${PIC.has(p) ? '' : duo(p)}<span class="tl-cap"><b>${t}</b>${s}</span></article>`;
  const PIC = new Set(['tuongchua', 'haidang', 'baisau', 'vungtau', 'banhkhot']);
  const PLACE = [['Tham quan', 'vungtau', 'Bãi Trước', 'Đi dạo và ngắm hoàng hôn'], ['Tham quan', 'tuongchua', 'Tượng Chúa Kitô', 'Trên núi Nhỏ'], ['Tham quan', 'haidang', 'Hải đăng', 'Ngắm toàn thành phố'], ['Ăn uống', 'banhkhot', 'Bánh khọt', 'Món địa phương'], ['Tham quan', 'baisau', 'Bãi Sau', 'Bãi tắm dài'], ['Lưu trú', 'hotel', 'Khách sạn gần biển', 'Đi bộ ra Bãi Sau'], ['Giải trí', 'ticket', 'Chợ đêm', 'Ăn vặt, mua quà']];
  const sec = (t, go = '') => `<div class="tl-sec"><h4>${t}</h4>${go ? `<button type="button" data-go="${go}">Xem tất cả</button>` : ''}</div>`;
  const CAT = [['', 'explore', 'Tất cả'], ['Tham quan', 'landscape', 'Tham quan'], ['Ăn uống', 'restaurant', 'Ăn uống'], ['Lưu trú', 'hotel', 'Lưu trú'], ['Giải trí', 'ticket', 'Giải trí']];
  const SOON = [['hatien', 'Hà Tiên'], ['nhatrang', 'Nha Trang'], ['hcm', 'TP.HCM'], ['danang', 'Đà Nẵng'], ['hue', 'Huế']];
  /* Ba ảnh nơi có trong phương án, kèm tên để không phải đoán */
  const SPOT = { haidang: 'Hải đăng', baisau: 'Bãi Sau', tuongchua: 'Tượng Chúa Kitô', banhkhot: 'Bánh khọt', vungtau: 'Bãi Trước', honba: 'Hòn Bà' };
  const PLAN_PIC = { 'Tiết kiệm': ['haidang', 'baisau', 'tuongchua'], 'Vừa': ['vungtau', 'banhkhot', 'haidang'], 'Thoải mái': ['honba', 'banhkhot', 'tuongchua'] };
  const strip = n => { const l = PLAN_PIC[n] || PLAN_PIC['Vừa']; return `<span class="tl-strip" aria-hidden="true">${l.map(p => `<i ${bg(p)}></i>`).join('')}</span><span class="tl-spots">${l.map(p => SPOT[p]).join(', ')}</span>`; };
  const ideas = () => `${sec('Nên ghé ở Vũng Tàu', '1')}<div class="tl-rail">${[1, 2, 3, 4].map(i => tile(PLACE[i])).join('')}</div>`;
  /* Đang đi: điểm kế tiếp lấy theo giờ trong lịch, quãng đường tính từ điểm liền trước, không dùng vị trí điện thoại (GPS là M3) */
  const LATER = [['11:30', 'Quán hải sản gần chợ', 'Bữa trưa'], ['15:30', 'Bãi Trước', 'Đi dạo và ngắm hoàng hôn'], ['18:00', 'Quán lẩu cá đuối', 'Bữa tối']];
  const now = () => head('Ngày 2 ở Vũng Tàu', 'T7, 19/12/2026') + `<div class="tl-pad"><article class="tl-trip"><span class="tl-ph" ${bg('haidang')}><em>Tiếp theo, 09:30</em><span class="tl-cap"><b>Hải đăng Vũng Tàu</b>09:30 đến 11:00</span></span><div class="tl-go"><p>${icon('walk', 'r')}<span>12 phút đi bộ từ Quán bánh khọt, ước tính</span></p><p class="warn">${icon('warning', 'f')}<span>Chưa rõ giờ mở cửa, kiểm trước khi đi</span></p><div><button type="button" class="btn primary">Xem bản đồ</button><button type="button" class="btn tonal">Lịch hôm nay</button></div></div></article></div>${sec('Sau đó')}<div class="tl-pad"><ol class="tl-later">${LATER.map(([h, n, d]) => `<li><time>${h}</time><span><b>${n}</b>${d}</span></li>`).join('')}</ol></div>`;
  const fresh = () => head('Đi đâu đầu tiên?', 'Xin chào Minh Anh') + `<div class="tl-pad"><article class="tl-trip tl-new"><span class="tl-ph" ${bg('vungtau')}><span class="tl-cap"><b>Vũng Tàu</b>Biển, hải đăng và đồ ăn địa phương</span></span><div class="tl-go"><p>${mascot('hi', 'still')}<span>Cho biết ngày đi, số người và ngân sách. AI gợi ý ba phương án để bạn chọn.</span></p><button type="button" class="btn primary" data-go="2">Tạo chuyến đầu tiên</button></div></article></div>${ideas()}`;
  return {
    strip, now, fresh,
    avatar, head, ask, hero, first, row, tile: i => tile(PLACE[i]),
    home: () => head('Sắp đi Vũng Tàu rồi!', 'Xin chào Minh Anh') + `<div class="tl-pad">${ask}${hero(first)}</div>${ideas()}`,
    find: () => head('Vũng Tàu', 'Khám phá') + `<div class="tl-pad"><label class="tl-search">${icon('search', 'r')}<input type="search" aria-label="Tìm địa điểm" placeholder="Tìm địa điểm"></label></div><div class="tl-rail tl-cats">${CAT.map(([f, i, t], k) => `<button type="button" data-f="${f}" aria-pressed="${!k}"><i>${duo(i)}</i>${t}</button>`).join('')}</div><div class="tl-pad"><div class="tl-grid">${PLACE.map((p, i) => tile(p, i ? '' : 'wide')).join('')}</div><p class="tl-none" role="status" hidden>Không có địa điểm phù hợp. Thử từ khác hoặc chọn Tất cả.</p></div>${sec('Sắp mở')}<div class="tl-rail tl-soon">${SOON.map(([p, t]) => `<span><i ${bg(p)}></i>${t}</span>`).join('')}</div>`,
    trips: () => head('Hành trình', '1 chuyến sắp đi') + `<div class="tl-pad">${hero()}</div>${sec('Đang lên kế hoạch')}<div class="tl-pad">${row('tuongchua', 'Vũng Tàu cùng gia đình', 'Có ba phương án, chưa chọn', 'data-plans')}</div>${sec('Đã qua')}<div class="tl-pad">${row('baisau', 'Vũng Tàu cùng bạn bè', 'T7, 12/09/2026 đến CN, 13/09/2026')}</div>`,
    me: () => `<div class="tl-cover" ${bg('nhinhaidang')}></div><div class="tl-me">${avatar('lg')}<h3>Minh Anh</h3><p>Đăng nhập bằng số điện thoại</p></div><div class="tl-pad"><dl class="tl-stat">${[[1, 'Sắp đi'], [1, 'Nháp'], [1, 'Đã qua']].map(([n, t]) => `<div><dt>${t}</dt><dd>${n}</dd></div>`).join('')}</dl><button type="button" class="tl-row"><i>${duo('info')}</i><span><b>Thông tin ứng dụng</b>Phiên bản, nguồn dữ liệu, tác giả ảnh</span>${icon('arrowRight', 'r')}</button><button type="button" class="tl-out">Đăng xuất</button></div>`
  };
};
/* Cuộn thì thu tên màn vào thanh nhỏ */
document.addEventListener('scroll', e => e.target.querySelector(':scope > .tl-bar')?.classList.toggle('on', e.target.scrollTop > 40), true);
/* Lọc Khám phá theo nhóm và từ khoá, gõ không dấu cũng tìm được */
const plain = s => s.toLowerCase().normalize('NFD').replace(/[̀-ͯ]/g, '').replace(/đ/g, 'd');
const tlFilter = el => {
  const r = el.closest('.scr,.view'), f = r.querySelector('.tl-cats [aria-pressed=true]').dataset.f, q = plain(r.querySelector('.tl-search input').value.trim()); let n = 0;
  r.querySelectorAll('.tl-grid .tl-tile').forEach(x => { const on = (!f || x.dataset.g === f) && plain(x.textContent).includes(q); x.hidden = !on; n += on; });
  r.querySelector('.tl-none').hidden = n > 0;
};
document.addEventListener('input', e => { if (e.target.closest('.tl-search')) tlFilter(e.target); });
document.addEventListener('click', e => { const b = e.target.closest('.tl-cats button'); if (!b) return; [...b.parentElement.children].forEach(x => x.setAttribute('aria-pressed', x === b)); tlFilter(b); });
