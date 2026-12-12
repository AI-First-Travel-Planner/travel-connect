/* Biểu mẫu chuyến đi (SCR-APP-12, FL2-06, FL2-07). tripForm(base) trả HTML, mountForm(el, { host, fill }) gắn xử lý.
 * Cần nạp sau icons.js và calendar.js. Biểu mẫu không điền sẵn giá trị; fill chỉ dùng cho màn mẫu. */
const FORM_DEST = [['vungtau', 'Vũng Tàu'], ['hanoi', 'Hà Nội'], ['danang', 'Đà Nẵng'], ['hoian', 'Hội An'], ['dalat', 'Đà Lạt'], ['hcm', 'TP.HCM']];
const tripForm = base => {
  const pick = (name, list, multi = '') => `<div class="tf-chips" data-pick="${name}" ${multi}>${list.map(([t, s]) => `<button type="button" aria-pressed="false">${t}${s ? `<small>${s}</small>` : ''}</button>`).join('')}</div>`;
  const hours = (id, t, a, b) => `<label>${t}<select data-h="${id}"><option>Chưa chọn</option>${Array.from({ length: (b - a) * 2 + 1 }, (_, i) => { const h = a + i / 2, x = `${String(Math.floor(h)).padStart(2, '0')}:${h % 1 ? '30' : '00'}`; return `<option>${x}</option>`; }).join('')}</select></label>`;
  const part = (k, t, body) => `<section data-part="${k}"><h4>${t}</h4>${body}<p class="tf-e" role="alert"></p></section>`;
  return `<div class="tf">${part('dest', 'Đi đâu', `<div class="tf-dest">${FORM_DEST.map(([p, t]) => `<button type="button" aria-pressed="false" data-t="${t}" style="background-image:url(${base}${p}.jpg)"><span><b>${t}</b></span></button>`).join('')}</div><p class="tf-help" data-order aria-live="polite"></p>`)}
  <section data-part="dates"><h4>Ngày nào</h4><div data-dates></div></section>
  ${part('money', 'Ngân sách cả chuyến', '<label class="tf-money"><input inputmode="numeric" aria-label="Ngân sách cả chuyến, đồng" placeholder="Nhập số tiền" data-money><span>đ</span></label><p class="tf-help" data-each aria-live="polite"></p>')}
  ${part('people', 'Mấy người', `<div class="tf-step"><button type="button" data-p="-1" aria-label="Bớt một người">${icon('remove', 'b')}</button><output data-n="0">Chưa chọn</output><button type="button" data-p="1" aria-label="Thêm một người">${icon('add', 'b')}</button></div><p class="tf-help">Không bắt buộc. Để trống thì chi phí tạm tính 1 người.</p>`)}
  <details><summary><span><b>Thêm lựa chọn</b>Không bắt buộc</span>${icon('arrowRight', 'r')}</summary>
    <h4>Sở thích</h4>${pick('like', [['Ẩm thực'], ['Thiên nhiên'], ['Biển'], ['Văn hoá và lịch sử'], ['Mua sắm'], ['Vui chơi giải trí'], ['Chụp ảnh'], ['Nghỉ dưỡng']], 'data-multi')}
    <h4>Giờ đi và giờ về</h4><div class="tf-hours">${hours('from', 'Giờ đi ngày đầu', 5, 22)}${hours('to', 'Giờ về ngày cuối', 5, 23)}</div>
    <h4>Đi lại trong thành phố</h4>${pick('local', [['Đi bộ'], ['Xe máy'], ['Taxi hoặc xe công nghệ'], ['Ô tô cá nhân']])}
    <div data-inter hidden><h4>Đi giữa các điểm đến</h4>${pick('inter', [['Máy bay'], ['Tàu hoả'], ['Xe khách'], ['Ô tô cá nhân']])}</div>
    <p class="tf-help">Để trống sở thích, phương tiện thì dùng theo Hồ sơ du lịch của bạn.</p>
  </details></div>`;
};
const mountForm = (el, { host = null, fill = false } = {}) => {
  const q = s => el.querySelector(s), all = s => [...el.querySelectorAll(s)], vnd = n => n.toLocaleString('vi-VN').replace(/,/g, '.');
  const dates = mountDates(q('[data-dates]'), fill ? { host, from: new Date(2026, 11, 18), to: new Date(2026, 11, 20) } : { host });
  const money = () => +q('[data-money]').value.replace(/\D/g, '');
  const people = () => +q('.tf-step output').dataset.n, order = [];
  const miss = () => ({ dest: !order.length ? 'Chọn từ 1 đến 5 điểm đến.' : dates.days() && order.length > dates.days() ? 'Số điểm đến không được nhiều hơn số ngày của chuyến đi.' : '', money: money() ? '' : 'Nhập ngân sách cả chuyến.' });
  const setPeople = n => { const o = q('.tf-step output'); o.dataset.n = n; o.textContent = n || 'Chưa chọn'; };
  const setDest = b => {
    const i = order.indexOf(b); if (i >= 0) order.splice(i, 1); else if (b && order.length < 5) order.push(b);
    all('.tf-dest button').forEach(x => { const k = order.indexOf(x); x.setAttribute('aria-pressed', k >= 0); x.dataset.n = k + 1; });
    q('[data-order]').textContent = order.length > 1 ? `Thứ tự: ${order.map(x => x.dataset.t).join(', ')}` : 'Chọn được 1 đến 5 nơi, theo thứ tự đi.';
    q('[data-inter]').hidden = order.length < 2;
  };
  const err = (k, t) => { const s = q(`[data-part=${k}]`); s.classList.toggle('bad', !!t); s.querySelector('.tf-e').textContent = t; };
  const sync = () => {
    const n = people(), d = dates.days(), m = money();
    q('[data-each]').textContent = n && d && m ? `Khoảng ${vnd(Math.floor(m / n / d / 1000) * 1000)} đ mỗi người mỗi ngày` : '';
    Object.entries(miss()).forEach(([k, t]) => { if (!t) err(k, ''); });
    el.dispatchEvent(new CustomEvent('tripform', { bubbles: true, detail: { ok: !!d && Object.values(miss()).every(t => !t) } }));
  };
  el.addEventListener('click', e => {
    const b = e.target.closest('button'); if (!b) return;
    if (b.dataset.p) { setPeople(Math.max(0, Math.min(20, people() + +b.dataset.p))); return sync(); }
    const g = b.closest('.tf-dest,.tf-chips'); if (!g) return;
    if (g.matches('.tf-dest')) setDest(b);
    else if ('multi' in g.dataset) b.setAttribute('aria-pressed', b.getAttribute('aria-pressed') !== 'true');
    else [...g.children].forEach(x => x.setAttribute('aria-pressed', x === b && b.getAttribute('aria-pressed') !== 'true'));
    sync();
  });
  el.addEventListener('input', e => {
    const t = e.target;
    if ('money' in t.dataset) { const n = money(); t.value = n ? vnd(n) : ''; }
    sync();
  });
  el.addEventListener('dates', sync);
  setDest();
  if (fill) { setDest(q('.tf-dest button')); setPeople(2); q('[data-money]').value = '5.000.000'; }
  sync();
  return {
    valid: quiet => {
      const m = miss(), okDates = dates.valid(); Object.entries(m).forEach(([k, t]) => err(k, t));
      const bad = ['dest', 'dates', 'money'].find(k => k === 'dates' ? !okDates : m[k]); if (!bad) return true; if (quiet) return false;
      const s = q(`[data-part=${bad}]`); s.scrollIntoView({ block: 'center', behavior: matchMedia('(prefers-reduced-motion:reduce)').matches ? 'auto' : 'smooth' }); s.querySelector('button:not(:disabled),input').focus({ preventScroll: true }); return false;
    }
  };
};
/* Nút tạo mờ đi khi còn thiếu, bấm vào thì chỉ ra ô thiếu đầu tiên */
document.addEventListener('tripform', e => e.target.closest('.phone')?.querySelector('[data-gen]')?.setAttribute('aria-disabled', !e.detail.ok));
