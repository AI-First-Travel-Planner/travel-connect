/* Biểu mẫu chuyến đi (SCR-APP-12, FL2-06, FL2-07). tripForm(base) trả HTML, mountForm(el, { host, fill }) gắn xử lý.
 * Cần nạp sau icons.js và calendar.js. Biểu mẫu không điền sẵn giá trị; fill chỉ dùng cho màn mẫu. */
const FORM_DEST = [['vungtau', 'Vũng Tàu', 1], ['hatien', 'Hà Tiên'], ['nhatrang', 'Nha Trang'], ['hcm', 'TP.HCM'], ['danang', 'Đà Nẵng'], ['hue', 'Huế']];
const tripForm = base => {
  const pick = (name, list, multi = '') => `<div class="tf-chips" data-pick="${name}" ${multi}>${list.map(([t, s]) => `<button type="button" aria-pressed="false">${t}${s ? `<small>${s}</small>` : ''}</button>`).join('')}</div>`;
  const hours = (id, t, a, b, v) => `<label>${t}<select data-h="${id}">${Array.from({ length: (b - a) * 2 + 1 }, (_, i) => { const h = a + i / 2, x = `${String(Math.floor(h)).padStart(2, '0')}:${h % 1 ? '30' : '00'}`; return `<option ${x === v ? 'selected' : ''}>${x}</option>`; }).join('')}</select></label>`;
  const part = (k, t, body) => `<section data-part="${k}"><h4>${t}</h4>${body}<p class="tf-e" role="alert"></p></section>`;
  return `<div class="tf">${part('dest', 'Đi đâu', `<div class="tf-dest">${FORM_DEST.map(([p, t, on]) => `<button type="button" aria-pressed="false" ${on ? '' : 'disabled'} style="background-image:url(${base}${p}.jpg)"><span><b>${t}</b>${on ? 'Đang mở' : 'Sắp mở'}</span></button>`).join('')}</div>`)}
  <section data-part="dates"><h4>Ngày nào</h4><div data-dates></div></section>
  ${part('people', 'Mấy người', `<div class="tf-seg" role="group" aria-label="Số người">${[1, 2, 3, 4, '5+'].map(n => `<button type="button" aria-pressed="false" data-n="${n}" aria-label="${n === '5+' ? 'Từ 5 người' : n + ' người'}">${n}</button>`).join('')}</div><label class="tf-more" hidden>Số người<input inputmode="numeric" maxlength="2" data-many></label>`)}
  ${part('money', 'Ngân sách cả chuyến', '<label class="tf-money"><input inputmode="numeric" aria-label="Ngân sách cả chuyến, đồng" placeholder="Nhập số tiền" data-money><span>đ</span></label><p class="tf-help" data-each aria-live="polite">Gồm vé, ăn uống và nơi ở.</p>')}
  <details><summary><span><b>Thêm lựa chọn</b>Không bắt buộc</span>${icon('arrowRight', 'r')}</summary>
    <h4>Sở thích</h4>${pick('like', [['Thiên nhiên và biển'], ['Văn hoá và lịch sử'], ['Ẩm thực'], ['Mua sắm'], ['Nghỉ dưỡng'], ['Vui chơi giải trí']], 'data-multi')}
    <h4>Mật độ mỗi ngày</h4>${pick('pace', [['Thư thái', '2 đến 3 hoạt động'], ['Vừa', '4 đến 5'], ['Dày', 'từ 6']])}
    <h4>Giờ đi chơi mỗi ngày</h4><div class="tf-hours">${hours('from', 'Bắt đầu', 5, 12, '07:00')}${hours('to', 'Kết thúc', 13, 23, '21:00')}</div>
    <h4>Thông tin khác</h4>${[['hotel', 'Nơi ở đã đặt'], ['group', 'Thành phần nhóm'], ['car', 'Nơi xuất phát và phương tiện'], ['edit', 'Yêu cầu đặc biệt']].map(([i, t]) => `<button type="button" class="tf-row">${icon(i, 'd', 'duo')}<span>${t}</span><em>Thêm</em></button>`).join('')}
  </details></div>`;
};
const mountForm = (el, { host = null, fill = false } = {}) => {
  const q = s => el.querySelector(s), all = s => [...el.querySelectorAll(s)], vnd = n => n.toLocaleString('vi-VN').replace(/,/g, '.');
  const dates = mountDates(q('[data-dates]'), fill ? { host, from: new Date(2026, 11, 18), to: new Date(2026, 11, 20) } : { host });
  const money = () => +q('[data-money]').value.replace(/\D/g, '');
  const people = () => { const n = q('.tf-seg [aria-pressed=true]')?.dataset.n; return n === '5+' ? +q('[data-many]').value || 0 : +n || 0; };
  const miss = () => ({ dest: q('.tf-dest [aria-pressed=true]') ? '' : 'Chọn điểm đến.', people: people() ? '' : 'Chọn số người.', money: money() ? '' : 'Nhập ngân sách cả chuyến.' });
  const err = (k, t) => { const s = q(`[data-part=${k}]`); s.classList.toggle('bad', !!t); s.querySelector('.tf-e').textContent = t; };
  const sync = () => {
    const n = people(), d = dates.days(), m = money();
    q('[data-each]').textContent = n && d && m ? `Khoảng ${vnd(Math.floor(m / n / d / 1000) * 1000)} đ mỗi người mỗi ngày, gồm vé, ăn uống và nơi ở.` : 'Gồm vé, ăn uống và nơi ở.';
    Object.entries(miss()).forEach(([k, t]) => { if (!t) err(k, ''); });
    el.dispatchEvent(new CustomEvent('tripform', { bubbles: true, detail: { ok: !!d && Object.values(miss()).every(t => !t) } }));
  };
  el.addEventListener('click', e => {
    const b = e.target.closest('button'); if (!b) return;
    const g = b.closest('.tf-dest,.tf-seg,.tf-chips'); if (!g) return;
    if ('multi' in g.dataset) b.setAttribute('aria-pressed', b.getAttribute('aria-pressed') !== 'true');
    else [...g.children].forEach(x => x.setAttribute('aria-pressed', x === b && (!g.matches('.tf-chips') || b.getAttribute('aria-pressed') !== 'true')));
    if (g.matches('.tf-seg')) { const many = b.dataset.n === '5+'; q('.tf-more').hidden = !many; if (many) q('[data-many]').focus(); }
    sync();
  });
  el.addEventListener('input', e => {
    const t = e.target;
    if ('money' in t.dataset) { const n = money(); t.value = n ? vnd(n) : ''; }
    if ('many' in t.dataset) t.value = t.value.replace(/\D/g, '');
    sync();
  });
  el.addEventListener('dates', sync);
  if (fill) { q('.tf-dest button').setAttribute('aria-pressed', true); q('.tf-seg [data-n="2"]').setAttribute('aria-pressed', true); q('[data-money]').value = '5.000.000'; }
  sync();
  return {
    valid: () => {
      const m = miss(), okDates = dates.valid(); Object.entries(m).forEach(([k, t]) => err(k, t));
      const bad = ['dest', 'dates', 'people', 'money'].find(k => k === 'dates' ? !okDates : m[k]); if (!bad) return true;
      const s = q(`[data-part=${bad}]`); s.scrollIntoView({ block: 'center', behavior: matchMedia('(prefers-reduced-motion:reduce)').matches ? 'auto' : 'smooth' }); s.querySelector('button:not(:disabled),input').focus({ preventScroll: true }); return false;
    }
  };
};
/* Nút tạo mờ đi khi còn thiếu, bấm vào thì chỉ ra ô thiếu đầu tiên */
document.addEventListener('tripform', e => e.target.closest('.phone')?.querySelector('[data-gen]')?.setAttribute('aria-disabled', !e.detail.ok));
