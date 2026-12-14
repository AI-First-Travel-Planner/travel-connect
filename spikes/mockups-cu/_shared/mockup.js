/* Mockup afp-app — JS dùng chung. Spike, không merge.
 * Mỗi file nhóm màn gọi Mockup.init({ groups, frames, act, submit, onBlur }).
 * frame = { key, slug, name, base: () => state, presets: [[id, nhãn, patch]], view: (s, inst) => html }
 * Mỗi preset vẽ thành một khung riêng; act/submit/onBlur nhận inst ("<màn>--<preset>").
 */
(function(){
'use strict';

/* ---------- Thông điệp dùng chung (MASTER §6, nguyên văn) ---------- */
const MSG={
  NET:'Không có kết nối mạng. Kiểm tra kết nối rồi thử lại.',
  ERR:'Đã có lỗi xảy ra. Vui lòng thử lại.',
  SESSION:'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại. Dữ liệu đã lưu của bạn vẫn còn.',
  CONFLICT:'Dữ liệu này vừa được thay đổi trên thiết bị khác. Tải lại để xem bản mới nhất rồi sửa tiếp.',
  SAVING:'Đang lưu…', SAVED:'Đã lưu', SAVE_FAIL:'Chưa lưu được thay đổi.',
  ESTIMATE:'Chi phí ước tính, không phải giá đặt dịch vụ.',
  LOADING_LONG:'Đang tải, vui lòng chờ…'
};
/* Nhãn cố định (MASTER §7) — không diễn đạt lại */
const LABEL={
  UNKNOWN:'chưa xác định', NOT_INCLUDED:'chưa gồm', INCOMPLETE:'ước tính chưa đủ',
  UNSCHEDULED:'Gợi ý chưa xếp giờ', PER_ONE:'tạm tính 1 người', OPTION_1:'tính theo lựa chọn 1',
  GENERATING:'Đang tạo', UNLOCATED:'Không định vị được', NO_ROUTE:'Không có dữ liệu tuyến đường',
  ESTIMATE:'Ước tính'
};
const EMAIL_RE=/^[^\s@]+@[^\s@]+\.[^\s@]+$/;
const DEMO_REF='01JF8K2Q7M3X9T4B6N0C5D1E2F';

/* ---------- Định dạng (MASTER §8; cùng quy tắc lib/core/format/, TASK-001) ---------- */
function formatVnd(n){
  if(!Number.isInteger(n)||n<0) throw new Error('formatVnd: số nguyên ≥ 0');
  return String(n).replace(/\B(?=(\d{3})+(?!\d))/g,'.')+' đ';
}
function formatDate(iso){ const m=/^(\d{4})-(\d{2})-(\d{2})$/.exec(iso); if(!m) throw new Error('ngày sai dạng'); return `${m[3]}/${m[2]}/${m[1]}`; }
function formatDateWeekday(iso){
  const m=/^(\d{4})-(\d{2})-(\d{2})$/.exec(iso); if(!m) throw new Error('ngày sai dạng');
  const d=new Date(Date.UTC(+m[1],+m[2]-1,+m[3])).getUTCDay();
  return `${d===0?'CN':'T'+(d+1)}, ${formatDate(iso)}`;
}
const formatDayCount=n=>`${n} ngày`;

/* ---------- Icon (Material Symbols, đường SVG) ---------- */
const PATH={
  back:'M20 11H7.83l5.59-5.59L12 4l-8 8 8 8 1.41-1.41L7.83 13H20v-2z',
  close:'M19 6.41 17.59 5 12 10.59 6.41 5 5 6.41 10.59 12 5 17.59 6.41 19 12 13.41 17.59 19 19 17.59 13.41 12z',
  eye:'M12 4.5C7 4.5 2.73 7.61 1 12c1.73 4.39 6 7.5 11 7.5s9.27-3.11 11-7.5c-1.73-4.39-6-7.5-11-7.5zM12 17c-2.76 0-5-2.24-5-5s2.24-5 5-5 5 2.24 5 5-2.24 5-5 5zm0-8c-1.66 0-3 1.34-3 3s1.34 3 3 3 3-1.34 3-3-1.34-3-3-3z',
  eyeOff:'M12 7c2.76 0 5 2.24 5 5 0 .65-.13 1.26-.36 1.83l2.92 2.92c1.51-1.26 2.7-2.89 3.43-4.75-1.73-4.39-6-7.5-11-7.5-1.4 0-2.74.25-3.98.7l2.16 2.16C10.74 7.13 11.35 7 12 7zM2 4.27l2.28 2.28.46.46C3.08 8.3 1.78 10.02 1 12c1.73 4.39 6 7.5 11 7.5 1.55 0 3.03-.3 4.38-.84l.42.42L19.73 22 21 20.73 3.27 3 2 4.27zM7.53 9.8l1.55 1.55c-.05.21-.08.43-.08.65 0 1.66 1.34 3 3 3 .22 0 .44-.03.65-.08l1.55 1.55c-.67.33-1.41.53-2.2.53-2.76 0-5-2.24-5-5 0-.79.2-1.53.53-2.2zm4.31-.78 3.15 3.15.02-.16c0-1.66-1.34-3-3-3l-.17.01z',
  error:'M12 2C6.48 2 2 6.48 2 12s4.48 10 10 10 10-4.48 10-10S17.52 2 12 2zm1 15h-2v-2h2v2zm0-4h-2V7h2v6z',
  info:'M12 2C6.48 2 2 6.48 2 12s4.48 10 10 10 10-4.48 10-10S17.52 2 12 2zm1 15h-2v-6h2v6zm0-8h-2V7h2v2z',
  warning:'M1 21h22L12 2 1 21zm12-3h-2v-2h2v2zm0-4h-2v-4h2v4z',
  check:'M9 16.17 4.83 12l-1.42 1.41L9 19 21 7l-1.41-1.41z',
  mail:'M20 4H4c-1.1 0-1.99.9-1.99 2L2 18c0 1.1.9 2 2 2h16c1.1 0 2-.9 2-2V6c0-1.1-.9-2-2-2zm0 4-8 5-8-5V6l8 5 8-5v2z',
  openInNew:'M19 19H5V5h7V3H5c-1.11 0-2 .9-2 2v14c0 1.1.89 2 2 2h14c1.1 0 2-.9 2-2v-7h-2v7zM14 3v2h3.59l-9.83 9.83 1.41 1.41L19 6.41V10h2V3h-7z',
  more:'M12 8c1.1 0 2-.9 2-2s-.9-2-2-2-2 .9-2 2 .9 2 2 2zm0 2c-1.1 0-2 .9-2 2s.9 2 2 2 2-.9 2-2-.9-2-2-2zm0 6c-1.1 0-2 .9-2 2s.9 2 2 2 2-.9 2-2-.9-2-2-2z',
  cloudOff:'M19.35 10.04C18.67 6.59 15.64 4 12 4c-1.48 0-2.85.43-4.01 1.17l1.46 1.46C10.21 6.23 11.08 6 12 6c3.04 0 5.5 2.46 5.5 5.5v.5H19c1.66 0 3 1.34 3 3 0 1.13-.64 2.11-1.56 2.62l1.45 1.45C23.16 18.16 24 16.68 24 15c0-2.64-2.05-4.78-4.65-4.96zM3 5.27l2.75 2.74C2.56 8.15 0 10.77 0 14c0 3.31 2.69 6 6 6h11.73l2 2L21 20.73 4.27 4 3 5.27zM7.73 10l8 8H6c-2.21 0-4-1.79-4-4s1.79-4 4-4h1.73z',
  copy:'M16 1H4c-1.1 0-2 .9-2 2v14h2V3h12V1zm3 4H8c-1.1 0-2 .9-2 2v14c0 1.1.9 2 2 2h11c1.1 0 2-.9 2-2V7c0-1.1-.9-2-2-2zm0 16H8V7h11v14z',
  calendar:'M19 4h-1V2h-2v2H8V2H6v2H5c-1.11 0-1.99.9-1.99 2L3 20c0 1.1.89 2 2 2h14c1.1 0 2-.9 2-2V6c0-1.1-.9-2-2-2zm0 16H5V9h14v11z',
  schedule:'M11.99 2C6.47 2 2 6.48 2 12s4.47 10 9.99 10C17.52 22 22 17.52 22 12S17.52 2 11.99 2zM12 20c-4.42 0-8-3.58-8-8s3.58-8 8-8 8 3.58 8 8-3.58 8-8 8zm.5-13H11v6l5.25 3.15.75-1.23-4.5-2.67z',
  add:'M19 13h-6v6h-2v-6H5v-2h6V5h2v6h6v2z',
  remove:'M19 13H5v-2h14v2z',
  arrowUp:'M7.41 15.41 12 10.83l4.59 4.58L18 14l-6-6-6 6z',
  arrowDown:'M7.41 8.59 12 13.17l4.59-4.58L18 10l-6 6-6-6 1.41-1.41z',
  flag:'M14.4 6 14 4H5v17h2v-7h5.6l.4 2h7V6z',
  arrowRight:'M10 6 8.59 7.41 13.17 12l-4.58 4.59L10 18l6-6z',
  wallet:'M21 18v1c0 1.1-.9 2-2 2H5c-1.11 0-2-.9-2-2V5c0-1.1.89-2 2-2h14c1.1 0 2 .9 2 2v1h-9c-1.11 0-2 .9-2 2v8c0 1.1.89 2 2 2h9zm-9-2h10V8H12v8zm4-2.5c-.83 0-1.5-.67-1.5-1.5s.67-1.5 1.5-1.5 1.5.67 1.5 1.5-.67 1.5-1.5 1.5z',
  car:'M18.92 6.01C18.72 5.42 18.16 5 17.5 5h-11c-.66 0-1.21.42-1.42 1.01L3 12v8c0 .55.45 1 1 1h1c.55 0 1-.45 1-1v-1h12v1c0 .55.45 1 1 1h1c.55 0 1-.45 1-1v-8l-2.08-5.99zM6.5 16c-.83 0-1.5-.67-1.5-1.5S5.67 13 6.5 13s1.5.67 1.5 1.5S7.33 16 6.5 16zm11 0c-.83 0-1.5-.67-1.5-1.5s.67-1.5 1.5-1.5 1.5.67 1.5 1.5-.67 1.5-1.5 1.5zM5 11l1.5-4.5h11L19 11H5z',
  person:'M12 12c2.21 0 4-1.79 4-4s-1.79-4-4-4-4 1.79-4 4 1.79 4 4 4zm0 2c-2.67 0-8 1.34-8 4v2h16v-2c0-2.66-5.33-4-8-4z',
  luggage:'M20 6h-3V4c0-1.11-.89-2-2-2H9c-1.11 0-2 .89-2 2v2H4c-1.11 0-2 .89-2 2v11c0 1.11.89 2 2 2h16c1.11 0 2-.89 2-2V8c0-1.11-.89-2-2-2zM9 4h6v2H9V4zm11 15H4v-2h16v2zm0-5H4V8h3v2h2V8h6v2h2V8h3v6z',
  pin:'M12 2C8.13 2 5 5.13 5 9c0 5.25 7 13 7 13s7-7.75 7-13c0-3.87-3.13-7-7-7zm0 9.5c-1.38 0-2.5-1.12-2.5-2.5s1.12-2.5 2.5-2.5 2.5 1.12 2.5 2.5-1.12 2.5-2.5 2.5z',
  restaurant:'M11 9H9V2H7v7H5V2H3v7c0 2.12 1.66 3.84 3.75 3.97V22h2.5v-9.03C11.34 12.84 13 11.12 13 9V2h-2v7zm5-3v8h2.5v8H21V2c-2.76 0-5 2.24-5 4z',
  hotel:'M7 13c1.66 0 3-1.34 3-3S8.66 7 7 7s-3 1.34-3 3 1.34 3 3 3zm12-6h-8v7H3V5H1v15h2v-3h18v3h2v-9c0-2.21-1.79-4-4-4z',
  sparkle:'M19 9l1.25-2.75L23 5l-2.75-1.25L19 1l-1.25 2.75L15 5l2.75 1.25L19 9zm-7.5.5L9 4 6.5 9.5 1 12l5.5 2.5L9 20l2.5-5.5L17 12l-5.5-2.5zM19 15l-1.25 2.75L15 19l2.75 1.25L19 23l1.25-2.75L23 19l-2.75-1.25L19 15z'
};
const icon=n=>`<svg viewBox="0 0 24 24" aria-hidden="true" focusable="false"><path d="${PATH[n]}"/></svg>`;
/* Logo Google theo hướng dẫn thương hiệu Google (giữ màu gốc của Google, không phải token app) */
const GOOGLE='<svg class="g" viewBox="0 0 48 48" aria-hidden="true" focusable="false" style="fill:initial"><path fill="#EA4335" d="M24 9.5c3.54 0 6.71 1.22 9.21 3.6l6.85-6.85C35.9 2.38 30.47 0 24 0 14.62 0 6.51 5.38 2.56 13.22l7.98 6.19C12.43 13.72 17.74 9.5 24 9.5z"/><path fill="#4285F4" d="M46.98 24.55c0-1.57-.15-3.09-.38-4.55H24v9.02h12.94c-.58 2.96-2.26 5.48-4.78 7.18l7.73 6c4.51-4.18 7.09-10.36 7.09-17.65z"/><path fill="#FBBC05" d="M10.53 28.59c-.48-1.45-.76-2.99-.76-4.59s.27-3.14.76-4.59l-7.98-6.19C.92 16.46 0 20.12 0 24c0 3.88.92 7.54 2.56 10.78l7.97-6.19z"/><path fill="#34A853" d="M24 48c6.48 0 11.93-2.13 15.89-5.81l-7.73-6c-2.15 1.45-4.92 2.3-8.16 2.3-6.26 0-11.57-4.22-13.47-9.91l-7.98 6.19C6.51 42.62 14.62 48 24 48z"/></svg>';

const esc=v=>String(v==null?'':v).replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
const errHtml=t=>`<span class="err" role="alert">${icon('error')}<span>${esc(t)}</span></span>`;
const reduceMotion=()=>window.matchMedia('(prefers-reduced-motion: reduce)').matches;

/* ---------- Component (MASTER §4) ---------- */
function btn(o){
  const id=`${o.scr}-btn-${o.act}`;
  const inner=o.loading?'<span class="spinner" aria-hidden="true"></span><span>Đang xử lý…</span>':`${o.icon||''}<span>${o.label}</span>`;
  return `<button id="${id}" type="${o.submit?'submit':'button'}" class="btn btn-${o.variant}" data-act="${o.act}" data-scr="${o.scr}"${(o.loading||o.disabled)?' disabled':''}${o.loading?' aria-busy="true"':''}>${inner}</button>`;
}
function link(scr,act,label,disabled){
  return `<button id="${scr}-btn-${act}" type="button" class="link" data-act="${act}" data-scr="${scr}"${disabled?' disabled':''}>${label}</button>`;
}
function appbar(scr,title,kind,busy,trailing){
  const nav=kind?`<button id="${scr}-btn-nav" type="button" class="icon-btn" data-act="nav" data-scr="${scr}" aria-label="${kind==='back'?'Quay lại':'Đóng'}"${busy?' disabled':''}>${icon(kind)}</button>`:'';
  return `<header class="appbar">${nav}<h2>${title}</h2>${trailing||''}</header>`;
}
function descHtml(err,helper){ return (helper?`<span class="helper">${esc(helper)}</span>`:'')+(err?errHtml(err):''); }
function textField(scr,name,o){
  const id=`${scr}-${name}`, d=id+'-desc', err=o.error, isPw=o.type==='password';
  const type=isPw?(o.show?'text':'password'):o.type;
  return `<div class="field${err?' has-error':''}" data-field="${id}" data-helper="${esc(o.helper||'')}">
    <label class="field-label" for="${id}">${o.label}</label>
    <div class="field-box">
      <input id="${id}" type="${type}" value="${esc(o.value)}" data-scr="${scr}" data-name="${name}" autocomplete="${o.autocomplete||'off'}"${o.inputmode?` inputmode="${o.inputmode}"`:''} autocapitalize="off" spellcheck="false" aria-invalid="${!!err}" aria-describedby="${d}"${o.disabled?' disabled':''}>
      ${isPw?`<button type="button" class="icon-btn" data-act="togglePw" data-scr="${scr}" aria-label="${o.show?'Ẩn mật khẩu':'Hiện mật khẩu'}" aria-pressed="${!!o.show}">${icon(o.show?'eyeOff':'eye')}</button>`:''}
    </div>
    <div class="field-desc" id="${d}">${descHtml(err,o.helper)}</div>
  </div>`;
}
/* ConsentCheckbox — câu chữ theo auth-register (Layout 4) */
function consentBox(scr,s){
  const id=`${scr}-consent`, d=id+'-desc', err=s.errors.consent;
  return `<div class="consent${err?' has-error':''}" data-field="${id}" data-helper="">
    <label class="consent-row" for="${id}">
      <input type="checkbox" id="${id}" data-scr="${scr}" data-name="consent"${s.consent?' checked':''} aria-invalid="${!!err}" aria-describedby="${d}">
      <span class="consent-text">Tôi xác nhận đã đủ 18 tuổi và đồng ý với <a href="#" data-act="openTerms" data-scr="${scr}">Điều khoản sử dụng</a> và việc xử lý dữ liệu cá nhân theo <a href="#" data-act="openPrivacy" data-scr="${scr}">Chính sách quyền riêng tư</a>.</span>
    </label>
    <div class="field-desc" id="${d}">${err?errHtml(err):''}</div>
  </div>`;
}
function banner(kind,text,action){
  return `<div class="banner${kind==='warning'?' warning':''}" role="status">${icon(kind==='warning'?'warning':'info')}<div class="banner-body"><span>${esc(text)}</span>${action||''}</div></div>`;
}
function stateView(kind,o){
  o=o||{};
  if(kind==='loading') return `<div class="content" aria-busy="true" aria-label="Đang tải">${(o.blocks||[56,56,120]).map(h=>`<div class="skeleton" style="height:${h}px"></div>`).join('')}${o.long?`<p class="body-sm">${MSG.LOADING_LONG}</p>`:''}</div>`;
  if(kind==='error') return `<div class="stateview" role="alert">${icon('error')}<p class="body">${esc(o.text||MSG.ERR)}</p><p class="ref">Mã tham chiếu: ${DEMO_REF}</p>${btn({scr:o.scr,act:'retry',variant:'secondary',label:'Thử lại'})}</div>`;
  if(kind==='offline') return `<div class="stateview" role="alert">${icon('cloudOff')}<p class="body">${MSG.NET}</p>${btn({scr:o.scr,act:'retry',variant:'secondary',label:'Thử lại'})}</div>`;
  if(kind==='empty') return `<div class="stateview"><div class="placeholder" style="width:120px;height:96px">Minh hoạ<br>(chờ brand)</div><p class="body">${esc(o.text||'')}</p>${o.action||''}</div>`;
  return '';
}

/* ---------- Khung, trạng thái, sự kiện ----------
 * Mỗi trạng thái của mỗi màn là một khung riêng: inst = "<màn>--<trạng thái>".
 * S[inst] là state riêng của khung đó; view(s, inst) dùng inst làm tiền tố id và data-scr.
 */
const S={}; let CFG=null; let rendering=false;
const SEP='--';
const keyOf=inst=>String(inst).split(SEP)[0];
const presetOf=inst=>String(inst).split(SEP)[1];
const instId=(key,p)=>key+SEP+p;
const clone=o=>JSON.parse(JSON.stringify(o||{}));
const FR=inst=>CFG.frames.find(f=>f.key===keyOf(inst));

function render(scr,focusId){
  const host=document.getElementById('host-'+scr), slot=document.getElementById('snack-'+scr), s=S[scr];
  const active=focusId||(host.contains(document.activeElement)||slot.contains(document.activeElement)?document.activeElement.id:null);
  const top=host.scrollTop;
  rendering=true;
  host.innerHTML=FR(scr).view(s,scr);
  slot.innerHTML=s.snack?`<div class="snackbar" role="status"><span class="snack-text">${esc(s.snack.text)}${s.snack.ref?`<small>Mã tham chiếu: ${DEMO_REF}</small>`:''}</span>${s.snack.retry?`<button id="${scr}-btn-retry" type="button" class="snack-action" data-act="retry" data-scr="${scr}">Thử lại</button>`:''}</div>`:'';
  host.classList.toggle('has-snack',!!s.snack);
  host.scrollTop=top;
  if(active){const el=document.getElementById(active);if(el&&!el.disabled)el.focus({preventScroll:true});}
  rendering=false;
  if(CFG.afterRender) CFG.afterRender(scr,s);
}
/* Đặt khung về đúng trạng thái của nó; patch (tuỳ chọn) đè thêm, dùng khi luồng mang dữ liệu sang màn sau */
function setPreset(inst,patch){
  const f=FR(inst), p=f.presets.find(x=>x[0]===presetOf(inst))||f.presets[0];
  S[inst]=Object.assign(f.base(),clone(p[2]),clone(patch));
  render(inst);
}
function patchField(scr,name){
  const wrap=document.querySelector(`[data-field="${scr}-${name}"]`); if(!wrap)return;
  const err=S[scr].errors[name];
  wrap.classList.toggle('has-error',!!err);
  const input=document.getElementById(`${scr}-${name}`); if(input)input.setAttribute('aria-invalid',String(!!err));
  const d=wrap.querySelector('.field-desc'); if(d)d.innerHTML=descHtml(err,wrap.dataset.helper);
}
function focusFirstError(scr,order){ const n=order.find(k=>S[scr].errors[k]); if(n){const el=document.getElementById(`${scr}-${n}`);if(el)el.focus();} }
let toastTimer;
function toast(t){const el=document.getElementById('toast');el.textContent=t;el.classList.add('show');clearTimeout(toastTimer);toastTimer=setTimeout(()=>el.classList.remove('show'),4500);}
/* Nhảy tới khung <màn, trạng thái> (mặc định trạng thái đầu); patch: đặt lại khung đó kèm dữ liệu mang sang */
function go(key,preset,patch){
  const f=CFG.frames.find(x=>x.key===key); if(!f){toast(`→ ${key} (màn chưa vẽ)`);return;}
  const inst=instId(key,preset||f.presets[0][0]);
  if(patch) setPreset(inst,patch);
  const col=document.getElementById('col-'+inst); if(!col)return;
  col.scrollIntoView({behavior:reduceMotion()?'auto':'smooth',block:'center',inline:'center'});
  col.classList.add('highlight');setTimeout(()=>col.classList.remove('highlight'),1600);
}
const later=(fn,ms)=>setTimeout(fn,ms||1000);
const clean=o=>{Object.keys(o).forEach(k=>o[k]||delete o[k]);return o;};

/* cfg.groups = [{ title, desc?, screens: [key…] }] — cụm luồng; thiếu thì gộp một cụm */
function init(cfg){
  CFG=cfg;
  const fr=k=>cfg.frames.find(f=>f.key===k);
  const groups=cfg.groups||[{title:'Các màn',screens:cfg.frames.map(f=>f.key)}];
  const root=document.getElementById('frames');
  root.className='groups';
  /* Chỉ vẽ: tên cụm luồng · mã màn + tên màn · tên trạng thái trên mỗi khung */
  /* Mã màn SCR-NN đánh theo thứ tự xuất hiện trên trang; khung trạng thái SCR-NN.MM */
  const pad=n=>String(n).padStart(2,'0'); let scrNo=0;
  root.innerHTML=groups.map((g,gi)=>`<section class="group" id="grp-${gi+1}" aria-labelledby="grp-${gi+1}-h">
    <h2 class="group-title" id="grp-${gi+1}-h">${g.title}</h2>
    ${g.screens.map(k=>{const f=fr(k), code='SCR-'+pad(++scrNo);return `<div class="screen-row" id="row-${k}" title="${f.slug}">
      <h3 class="row-head"><span class="slug">${code}</span><span class="name">${f.name||''}</span></h3>
      <div class="strip" role="list" aria-label="${code} ${f.name||''}">${f.presets.map((p,i)=>{const inst=instId(k,p[0]);return `<div class="frame-col" role="listitem" id="col-${inst}">
        <div class="frame-head"><span class="code">${code}.${pad(i+1)}</span><span>${p[1]}</span></div>
        <div class="phone"><div class="statusbar" aria-hidden="true"><span>9:41</span><span>▾ ▴ ▮</span></div>
          <div class="host" id="host-${inst}"></div><div class="snack-slot" id="snack-${inst}" aria-live="polite"></div></div></div>`;}).join('')}</div></div>`;}).join('')}
  </section>`).join('');
  const nav=document.getElementById('group-nav');
  if(nav) nav.innerHTML=groups.map((g,gi)=>`<a href="#grp-${gi+1}">${gi+1}. ${g.title}</a>`).join('');

  document.addEventListener('click',e=>{
    const box=e.target.closest('.flow [data-go]');
    if(box){go(box.dataset.go);return;}
    const rs=e.target.closest('[data-reset]');
    if(rs){setPreset(rs.dataset.reset);return;}
    const el=e.target.closest('[data-act]'); if(!el)return;
    if(el.tagName==='A')e.preventDefault();
    if(el.disabled)return;
    const act=el.dataset.act; if(act==='submit'&&el.type==='submit')return; // form submit xử lý
    const fn=(cfg.act&&cfg.act[act])||BUILTIN[act]; /* fn(inst, el); màn = keyOf(inst) */
    if(fn) fn(el.dataset.scr,el); else toast(`(chưa nối hành động "${act}")`);
  });
  document.addEventListener('keydown',e=>{
    const box=e.target.closest&&e.target.closest('.flow [data-go]');
    if(box&&(e.key==='Enter'||e.key===' ')){e.preventDefault();go(box.dataset.go);}
  });
  document.addEventListener('submit',e=>{
    const f=e.target.closest('[data-form]'); if(!f)return; e.preventDefault();
    if(S[f.dataset.form].loading)return;
    cfg.submit[keyOf(f.dataset.form)](f.dataset.form);
  });
  document.addEventListener('input',e=>{
    const t=e.target; if(t.dataset&&t.dataset.scr&&t.dataset.name&&t.type!=='checkbox'&&S[t.dataset.scr]) S[t.dataset.scr][t.dataset.name]=t.value;
  });
  document.addEventListener('change',e=>{
    const t=e.target;
    if(t.type==='checkbox'&&t.dataset&&t.dataset.scr&&S[t.dataset.scr]){ const s=S[t.dataset.scr]; s[t.dataset.name]=t.checked; if(t.checked&&s.errors)delete s.errors[t.dataset.name]; patchField(t.dataset.scr,t.dataset.name); }
    if(t.id==='scale130') document.body.classList.toggle('scale-130',t.checked);
    if(t.id==='zoom75') document.body.classList.toggle('zoom-75',t.checked);
  });
  document.addEventListener('focusout',e=>{
    if(rendering||!cfg.onBlur)return; const t=e.target;
    if(t.dataset&&t.dataset.scr&&t.dataset.name&&t.type!=='checkbox') cfg.onBlur(t.dataset.scr,t.dataset.name);
  });
  cfg.frames.forEach(f=>f.presets.forEach(p=>setPreset(instId(f.key,p[0]))));
}
/* Hành động mặc định */
const BUILTIN={
  togglePw(scr,el){
    const s=S[scr]; s.showPw=!s.showPw;
    const input=document.getElementById(`${scr}-pw`); input.type=s.showPw?'text':'password';
    el.setAttribute('aria-label',s.showPw?'Ẩn mật khẩu':'Hiện mật khẩu'); el.setAttribute('aria-pressed',String(s.showPw));
    el.innerHTML=icon(s.showPw?'eyeOff':'eye');
  },
  retry(scr){ const s=S[scr]; s.snack=null; s.loading=null; if(s.view==='error'||s.view==='offline')s.view='default'; render(scr); }
};

window.Mockup={MSG,LABEL,EMAIL_RE,DEMO_REF,formatVnd,formatDate,formatDateWeekday,formatDayCount,
  icon,GOOGLE,esc,errHtml,btn,link,appbar,textField,consentBox,banner,stateView,descHtml,
  S,keyOf,presetOf,instId,render,setPreset,patchField,focusFirstError,toast,go,later,clean,init};
})();
