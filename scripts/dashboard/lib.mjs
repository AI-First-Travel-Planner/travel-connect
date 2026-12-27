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
const FN_RE = /static\s+String\s+(\w+)\s*\([^)]*\)\s*=>\s*'([^']*)'\s*;/g;
// Lời gọi `_client.get(...)`, `_client.getEnvelope(...)`, `_client.postWithoutIdempotency(...)`…; bắt đối số đầu.
const CALL_RE = /_client\s*\.\s*(get|getEnvelope|post\w*|put|patch|delete)\s*(?:<[^>(]*>)?\s*\(\s*([A-Za-z_][\w.]*)/g;
const LOCAL_RE = /final\s+(\w+)\s*=\s*([A-Za-z_][\w.]*)\s*(?:\(|;)/g;

function templatesOf(src) {
  const t = new Map();
  for (const m of src.matchAll(CONST_RE)) t.set(m[1], m[2]);
  for (const m of src.matchAll(FN_RE)) t.set(m[1], m[2]);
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

/**
 * Route app gọi trong một file `*_api.dart`: `[{m, p, file}]`, `p` đã bỏ tiền tố, tham số là `{}`.
 * Đối số đầu là hằng của lớp Paths (`FeedPaths.like`), hằng cùng lớp (`path`) hoặc biến cục bộ `final path = …`.
 */
export function scanDartApi(src, file = '') {
  const names = templatesOf(src);
  const locals = new Map([...src.matchAll(LOCAL_RE)].map((m) => [m[1], m[2]]));
  const out = [];
  for (const m of src.matchAll(CALL_RE)) {
    let id = m[2];
    if (locals.has(id) && !names.has(id)) id = locals.get(id);
    const name = id.split('.').pop();
    if (!names.has(name)) continue;
    const full = resolveTemplate(names.get(name), names);
    if (!full.startsWith('/api/')) continue;
    out.push({ m: methodOf(m[1]), p: normPath(shortPath(full)), file });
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
