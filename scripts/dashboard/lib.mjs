// Hàm thuần cho bộ sinh dashboard: đọc api-docs, quét đường dẫn app gọi, đọc checklist mã F.
// Không đọc file, không gọi mạng ở đây để test được bằng chuỗi.

export const API_PREFIX = '/api/app/v1/';
const METHODS = ['get', 'post', 'put', 'patch', 'delete'];

/** `{tripId}` và `{}` coi như nhau khi so khớp. */
export const normPath = (p) => p.replace(/\{[^}]*\}/g, '{}').replace(/\/+$/, '');

/** Bỏ tiền tố `/api/app/v1/`; route ngoài tiền tố giữ nguyên. */
export const shortPath = (p) => (p.startsWith(API_PREFIX) ? p.slice(API_PREFIX.length) : p.replace(/^\//, ''));

/** Danh sách `{m, p}` từ OpenAPI `paths`, `p` đã bỏ tiền tố. */
export function parseApiDocs(doc) {
  const out = [];
  for (const [path, ops] of Object.entries(doc.paths || {})) {
    if (!path.startsWith(API_PREFIX)) continue;
    for (const m of Object.keys(ops)) {
      if (METHODS.includes(m)) out.push({ m: m.toUpperCase(), p: shortPath(path) });
    }
  }
  return out.sort((a, b) => a.p.localeCompare(b.p) || a.m.localeCompare(b.m));
}

// `static const name = '...';` và `static String name(...) => '...';` trong lớp Paths của từng file `*_api.dart`.
const CONST_RE = /static\s+const\s+(\w+)\s*=\s*'([^']*)'\s*;/g;
// Hằng trỏ sang hằng khác: `static const list = _base;`.
const ALIAS_RE = /static\s+const\s+(\w+)\s*=\s*([A-Za-z_]\w*)\s*;/g;
const FN_RE = /static\s+String\s+(\w+)\s*\(([^)]*)\)\s*=>\s*'([^']*)'\s*;/g;
// Lời gọi `_client.get(...)`, `_client.getEnvelope(...)`, `_client.postWithoutIdempotency(...)`…; bắt đối số đầu:
// chuỗi viết thẳng, hoặc tên kèm đối số của nó.
const CALL_RE = /_client\s*\.\s*(get|getEnvelope|post\w*|put|patch|delete)\s*(?:<[^>(]*>)?\s*\(\s*(?:'([^']*)'|([A-Za-z_][\w.]*)(?:\(([^()]*)\))?)/g;
// Method nhận sẵn đường dẫn: `set(String path, bool on)`, `_page<T>(String path, …)`; đường dẫn thật nằm ở nơi gọi,
// trong cùng file hoặc ở repository.
const PATH_ARG_RE = /(\w+)\s*(?:<[^>(]*>)?\s*\(\s*String\s+path\b/g;
const LOCAL_RE = /final\s+(\w+)\s*=\s*([A-Za-z_][\w.]*)\s*(?:\(([^()]*)\)|\(|;)/g;

function templatesOf(src) {
  const t = new Map();
  for (const m of src.matchAll(CONST_RE)) t.set(m[1], m[2]);
  for (const m of src.matchAll(FN_RE)) t.set(m[1], m[3]);
  for (const m of src.matchAll(ALIAS_RE)) if (t.has(m[2])) t.set(m[1], `$${m[2]}`);
  return t;
}

/** Thay `$name`, `${name(...)}` bằng mẫu đã biết; biến khác thành `{}`. */
export function resolveTemplate(tpl, names, depth = 0) {
  if (depth > 8) return tpl;
  const sub = (name) => (names.has(name) ? resolveTemplate(names.get(name), names, depth + 1) : '{}');
  return tpl
    .replace(/\$\{(\w+)\([^}]*\)\}/g, (_, n) => sub(n))
    .replace(/\$\{[^}]*\}/g, '{}')
    .replace(/\$(\w+)/g, (_, n) => sub(n));
}

function methodOf(call) {
  if (call.startsWith('get')) return 'GET';
  if (call.startsWith('post')) return 'POST';
  return call.toUpperCase();
}

/** Điền đối số là chuỗi cố định (`'accept'`) vào mẫu; đối số khác để nguyên cho `resolveTemplate`. */
function fillLiterals(tpl, params, args) {
  params.forEach((param, i) => {
    const literal = args[i]?.trim().match(/^'([^'$]*)'$/);
    if (literal) tpl = tpl.replace(new RegExp(`\\$${param}\\b`, 'g'), () => literal[1]);
  });
  return tpl;
}

/**
 * Route app gọi trong một file `*_api.dart`: `[{m, p, file}]`, `p` đã bỏ tiền tố, tham số là `{}`.
 * Đối số đầu là hằng của lớp Paths (`FeedPaths.like`), hằng cùng lớp (`path`), chuỗi viết thẳng (`'$_posts/$id'`)
 * hoặc biến cục bộ `final path = …`.
 * Method nhận tham số `String path` thì tìm `method(XxxPaths.name` trong chính file và trong `callers` (mã repository).
 */
export function scanDartApi(src, file = '', callers = '') {
  const names = templatesOf(src);
  const params = new Map([...src.matchAll(FN_RE)].map((m) => [m[1], m[2].split(',').map((a) => a.trim().split(/\s+/).pop())]));
  const locals = [...src.matchAll(LOCAL_RE)];
  const pathArgs = [...src.matchAll(PATH_ARG_RE)];
  const out = [];
  const addTemplate = (method, tpl) => {
    const full = resolveTemplate(tpl, names);
    if (full.startsWith('/api/')) out.push({ m: methodOf(method), p: normPath(shortPath(full)), file });
  };
  const add = (method, ref, args = '') => {
    const name = ref.split('.').pop();
    if (names.has(name)) addTemplate(method, fillLiterals(names.get(name), params.get(name) ?? [], args.split(',')));
  };
  for (const m of src.matchAll(CALL_RE)) {
    const [, method, literal, id, args] = m;
    if (literal != null) {
      addTemplate(method, literal);
      continue;
    }
    // Khai báo gần nhất phía trên lời gọi: biến cục bộ hay tham số `String path`.
    const local = names.has(id) ? undefined : locals.filter((l) => l[1] === id && l.index < m.index).pop();
    const owner = id === 'path' && !names.has(id) ? pathArgs.filter((a) => a.index < m.index).pop() : undefined;
    if (owner && (!local || owner.index > local.index)) {
      const call = new RegExp(`\\b${owner[1]}(?:<[^>(]*>)?\\(\\s*(\\w+Paths)\\.(\\w+)(?:\\(([^()]*)\\))?`, 'g');
      for (const c of `${src}\n${callers}`.matchAll(call)) {
        if (new RegExp(`class\\s+${c[1]}\\b`).test(src)) add(method, c[2], c[3]);
      }
    } else if (local) {
      add(method, local[2], local[3]);
    } else {
      add(method, id, args);
    }
  }
  return out;
}

/** Gộp route staging với route app gọi. Route app gọi mà staging không có ⇒ `missing`. */
export function mergeRoutes(staging, appCalls, annotations = {}) {
  const called = new Map(appCalls.map((c) => [`${c.m} ${c.p}`, c]));
  const seen = new Set();
  const rows = staging.map((r) => {
    const k = `${r.m} ${normPath(r.p)}`;
    seen.add(k);
    const use = annotations[`${r.m} ${r.p}`];
    return { m: r.m, p: r.p, dom: r.p.split('/')[0], st: called.has(k) ? 'called' : 'none', use: use ?? '', fresh: use == null };
  });
  for (const [k, c] of called) {
    if (seen.has(k)) continue;
    const key = Object.keys(annotations).find((a) => `${a.split(' ')[0]} ${normPath(a.split(' ').slice(1).join(' '))}` === k);
    rows.push({ m: c.m, p: key ? key.split(' ').slice(1).join(' ') : c.p, dom: c.p.split('/')[0], st: 'missing', use: key ? annotations[key] : c.file, fresh: !key });
  }
  return rows;
}

/** Mã F trong `docs/progress/CHECKLIST-TINH-NANG.md`: `- [x] **F-01** tên · Must · ghi chú`. */
export function parseChecklist(md) {
  let sec = '';
  const out = [];
  for (const l of md.split(/\r?\n/)) {
    const h = l.match(/^## \d+\. (.+)$/);
    if (h) {
      sec = h[1].replace(/\s*\(FL-.*\)$/, '');
      continue;
    }
    const m = l.match(/^- \[( |x)\] \*\*(F-\d+)\*\* (.+)$/);
    if (!m) continue;
    const parts = m[3].split(' · ');
    const name = parts.shift();
    const mo = /^(Must|Should|Could)$/.test(parts[0] || '') ? parts.shift() : '';
    out.push({ id: m[2], name, mo, done: m[1] === 'x', note: parts.join(' · '), sec });
  }
  return out;
}

const pad3 = (n) => String(n).padStart(3, '0');

/** Mã TASK, BUG trong một đoạn chữ: hiểu `TASK-011, 103`, `TASK-031 → 086` và khoảng `TASK-089 đến 094`. */
export function workIds(s) {
  const out = [];
  for (const m of String(s).matchAll(/(TASK|BUG)-(\d{3})(?!\d)((?:\s*(?:,|→|đến)\s*(?:\1-)?\d{3}(?!\d))*)/g)) {
    let last = Number(m[2]);
    out.push(`${m[1]}-${m[2]}`);
    for (const t of m[3].matchAll(/(,|→|đến)\s*(?:(?:TASK|BUG)-)?(\d{3})/g)) {
      const n = Number(t[2]);
      if (t[1] === 'đến') for (let i = last + 1; i < n; i++) out.push(`${m[1]}-${pad3(i)}`);
      out.push(`${m[1]}-${pad3(n)}`);
      last = n;
    }
  }
  return [...new Set(out)];
}

/** Việc mà một dòng commit hoặc tiêu đề PR giao: `feat(TASK-…)` và `fix(BUG-…)`. */
export function workOfCommit(line) {
  const m = line.trim().match(/^(?:\(\w+\)\s*)?(feat|fix)\(([^)]*)\)/);
  if (!m) return [];
  return workIds(m[2]).filter((id) => id.startsWith(m[1] === 'feat' ? 'TASK' : 'BUG'));
}

/** Trạng thái từng phiếu, bug lấy từ git: `done` đã vào main · `wip` có commit hoặc nhánh code chưa merge · `todo` mới có phiếu. */
export function buildWork({ tickets, merged, unmerged, branches }) {
  const done = new Set(merged.flatMap(workOfCommit));
  const wip = new Set(unmerged.flatMap(workOfCommit));
  for (const b of branches) {
    const m = b.match(/\/(?:feat\/task|fix\/bug)-(\d{3})(?!\d)/);
    if (m) wip.add(`${b.includes('/fix/') ? 'BUG' : 'TASK'}-${m[1]}`);
  }
  const uniq = (re, s) => [...new Set(s.match(re) ?? [])];
  return tickets
    .map(({ id, title }) => {
      const name = title.replace(/^#\s*/, '').replace(id, '').replace(/^[\s:—-]+/, '').trim();
      return { id, name, st: done.has(id) ? 'done' : wip.has(id) ? 'wip' : 'todo', rd: uniq(/RD-\d+/g, name), f: uniq(/F-\d{2}/g, name) };
    })
    .sort((a, b) => b.id.slice(0, 1).localeCompare(a.id.slice(0, 1)) || a.id.localeCompare(b.id));
}

/** Mã các dòng còn mở trong bảng BLOCKERS.md. */
export const openBlockers = (md) =>
  md.split(/\r?\n/).filter((l) => /^\|\s*B-\d+/.test(l) && !/\|\s*Đóng[^|]*\|\s*$/.test(l)).map((l) => l.match(/B-\d+/)[0]);

/** Chỗ phần ghi tay ([text]: checklist và data.mjs) chưa theo kịp phiếu, git và BLOCKERS. */
export function auditWork({ work, jobs, text, blockers }) {
  const st = new Map(work.map((w) => [w.id, w.st]));
  const noted = new Set(workIds(text));
  const out = work.filter((w) => w.id.startsWith('TASK') && !noted.has(w.id)).map((w) => `${w.id} chưa có trên checklist hoặc data.mjs.`);
  for (const j of jobs) {
    const ids = workIds(j.task);
    if (ids.length && ids.every((id) => st.get(id) === 'done')) out.push(`${j.id} "${j.t}" đã vào main hết (${ids.join(', ')}), gỡ khỏi JOBS và cập nhật màn, mã F.`);
    for (const id of ids) if (!st.has(id)) out.push(`${j.id} "${j.t}" nhắc ${id} nhưng không có phiếu.`);
  }
  const has = new Set(text.match(/B-\d+/g) ?? []);
  for (const b of blockers) if (!has.has(b)) out.push(`${b} đang mở ở BLOCKERS.md nhưng chưa có trên checklist hoặc data.mjs.`);
  return out;
}
