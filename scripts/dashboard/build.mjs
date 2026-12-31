#!/usr/bin/env node
// Sinh dashboard nối API: route lấy từ `/v3/api-docs` của staging, route app gọi quét từ `lib/**/*_api.dart`
// và repository gọi thẳng `ApiClient`,
// mã F đọc từ `docs/progress/CHECKLIST-TINH-NANG.md`, phần ghi tay ở `data.mjs`.
//
//   node scripts/dashboard/build.mjs              # lấy api-docs theo config/staging.json, ghi build/dashboard/noi-api.html
//   node scripts/dashboard/build.mjs --open       # sinh xong mở trình duyệt
//   node scripts/dashboard/build.mjs --api-docs build/dashboard/api-docs.json   # dùng file có sẵn, không gọi mạng
//   node scripts/dashboard/build.mjs --check      # như trên, thoát mã 1 khi phần ghi tay chưa theo kịp phiếu, git, BLOCKERS
//   node scripts/dashboard/build.mjs --root ../travel-connect   # quét lib/ của thư mục khác (vd nhánh đang làm)
import fs from 'node:fs';
import path from 'node:path';
import { execFileSync, spawn } from 'node:child_process';
import { fileURLToPath } from 'node:url';
import { parseApiDocs, scanDartApi, mergeRoutes, parseChecklist, normPath, buildWork, auditWork, openBlockers, workIds } from './lib.mjs';
import { SCREENS, ROUTE_USE, JOBS, WAIT, QUESTIONS } from './data.mjs';

const here = path.dirname(fileURLToPath(import.meta.url));
const repo = path.resolve(here, '../..');
const args = process.argv.slice(2);
const opt = (name) => {
  const i = args.indexOf(name);
  return i >= 0 ? args[i + 1] : undefined;
};
const root = path.resolve(opt('--root') ?? repo);
const out = path.resolve(repo, opt('--out') ?? 'build/dashboard/noi-api.html');
const cache = path.join(path.dirname(out), 'api-docs.json');
const warn = [];

async function loadApiDocs() {
  const src = opt('--api-docs');
  if (src && !/^https?:/.test(src)) return { doc: JSON.parse(fs.readFileSync(path.resolve(src), 'utf8')), from: 'file' };
  let url = src;
  if (!url) {
    const cfg = path.join(root, 'config/staging.json');
    if (!fs.existsSync(cfg)) throw new Error('Không thấy config/staging.json; truyền --api-docs <url|file>.');
    url = JSON.parse(fs.readFileSync(cfg, 'utf8')).API_BASE_URL.replace(/\/$/, '') + '/v3/api-docs';
  }
  try {
    const res = await fetch(url, { signal: AbortSignal.timeout(60_000) });
    if (!res.ok) throw new Error(`HTTP ${res.status}`);
    const doc = await res.json();
    fs.mkdirSync(path.dirname(cache), { recursive: true });
    fs.writeFileSync(cache, JSON.stringify(doc));
    return { doc, from: 'staging' };
  } catch (e) {
    // Staging Railway hay ngủ: dùng bản lần trước, ghi rõ trên trang là bản cũ.
    if (!fs.existsSync(cache)) throw new Error(`Không lấy được api-docs (${e.message}) và chưa có bản lưu.`);
    warn.push(`Không lấy được api-docs (${e.message}), dùng bản lưu ${fs.statSync(cache).mtime.toISOString().slice(0, 16)}.`);
    return { doc: JSON.parse(fs.readFileSync(cache, 'utf8')), from: 'cache' };
  }
}

function dartFiles(dir, suffix) {
  const files = [];
  for (const e of fs.readdirSync(dir, { withFileTypes: true })) {
    const p = path.join(dir, e.name);
    if (e.isDirectory()) files.push(...dartFiles(p, suffix));
    else if (e.name.endsWith(suffix)) files.push(p);
  }
  return files;
}

function git(...a) {
  try {
    return execFileSync('git', ['-C', root, ...a], { encoding: 'utf8', maxBuffer: 64 << 20 }).trim();
  } catch {
    return '';
  }
}

const { doc, from } = await loadApiDocs();
const staging = parseApiDocs(doc);
const callers = dartFiles(path.join(root, 'lib'), '_repository.dart').map((f) => fs.readFileSync(f, 'utf8')).join('\n');
const calls = ['_api.dart', '_repository.dart'].flatMap((suffix) => dartFiles(path.join(root, 'lib'), suffix)).flatMap((f) =>
  scanDartApi(fs.readFileSync(f, 'utf8'), path.relative(root, f).replaceAll('\\', '/'), callers),
);
const routes = mergeRoutes(staging, calls, ROUTE_USE);
const checklist = fs.readFileSync(path.join(repo, 'docs/progress/CHECKLIST-TINH-NANG.md'), 'utf8');
const features = parseChecklist(checklist);

// Phiếu và bug: tên lấy từ file, trạng thái lấy từ git nên không phải ghi tay.
function titles(dir, re) {
  if (!fs.existsSync(dir)) return [];
  return fs.readdirSync(dir).filter((f) => re.test(f)).map((f) => ({
    id: f.replace('.md', ''),
    title: fs.readFileSync(path.join(dir, f), 'utf8').split(/\r?\n/, 1)[0],
  }));
}
const tickets = titles(path.join(repo, 'specs/afp-app/docs/specs/tasks'), /^TASK-\d{3}\.md$/);
const mainLog = git('log', 'origin/main', '--format=%s%n%b');
const work = buildWork({
  tickets: [...tickets, ...titles(path.join(repo, 'docs/progress/bugs'), /^BUG-\d{3}\.md$/)],
  merged: mainLog.split('\n'),
  unmerged: git('log', '--branches', '--remotes', '--not', 'origin/main', '--format=%s').split('\n'),
  branches: git('for-each-ref', '--format=%(refname:short)', 'refs/heads', 'refs/remotes').split('\n'),
});
const audit = tickets.length && mainLog
  ? auditWork({
      work,
      jobs: JOBS,
      text: checklist + fs.readFileSync(path.join(here, 'data.mjs'), 'utf8'),
      blockers: openBlockers(fs.readFileSync(path.join(repo, 'docs/progress/BLOCKERS.md'), 'utf8')),
    })
  : ['Không đọc được phiếu ở specs/ hoặc origin/main; chạy `git submodule update --init specs` và `git fetch origin`.'];
const wipIds = new Set(work.filter((w) => w.st === 'wip').map((w) => w.id));
const jobs = JOBS.map((j) => (workIds(j.task).some((id) => wipIds.has(id)) ? { ...j, wip: 1, tst: 'Đang làm' } : j));

// Ghi tay lệch với staging thì báo để sửa data.mjs, không tự sửa.
const stagingKeys = new Set(staging.map((r) => `${r.m} ${normPath(r.p)}`));
const appKeys = new Set(calls.map((c) => `${c.m} ${c.p}`));
for (const k of Object.keys(ROUTE_USE)) {
  const [m, ...p] = k.split(' ');
  const nk = `${m} ${normPath(p.join(' '))}`;
  if (!stagingKeys.has(nk) && !appKeys.has(nk)) warn.push(`ROUTE_USE có "${k}" nhưng staging và app đều không có.`);
}
for (const j of JOBS) for (const k of j.rt) {
  const [m, ...p] = k.split(' ');
  if (!stagingKeys.has(`${m} ${normPath(p.join(' '))}`)) warn.push(`${j.id} "${j.t}" cần "${k}" nhưng staging chưa có.`);
}
const fresh = routes.filter((r) => r.fresh && r.st !== 'missing');
if (fresh.length) warn.push(`${fresh.length} route mới trên staging chưa gắn màn: ${fresh.map((r) => `${r.m} ${r.p}`).join(', ')}.`);

warn.push(...audit);

const now = new Date();
const pad = (n) => String(n).padStart(2, '0');
const branch = git('rev-parse', '--abbrev-ref', 'HEAD');
const sha = git('rev-parse', '--short', 'HEAD');
const dirty = git('status', '--porcelain', '--', 'lib') ? ' · lib có thay đổi chưa commit' : '';
const data = {
  meta: {
    time: `${pad(now.getHours())}:${pad(now.getMinutes())} ${pad(now.getDate())}/${pad(now.getMonth() + 1)}/${now.getFullYear()}`,
    stamp: `${now.getFullYear()}${pad(now.getMonth() + 1)}${pad(now.getDate())}`,
    git: `${branch} ${sha}${dirty}`,
    src: from === 'staging' ? `api-docs staging: ${staging.length} route` : `api-docs bản lưu: ${staging.length} route`,
    warn,
  },
  features,
  screens: SCREENS,
  routes,
  jobs,
  work,
  wait: WAIT,
  questions: QUESTIONS,
};

const tpl = fs.readFileSync(path.join(here, 'template.html'), 'utf8');
// `</` trong chuỗi JSON làm vỡ thẻ script.
const html = tpl.replace('/*__DATA__*/{}', JSON.stringify(data).replace(/<\//g, '<\\/'));
fs.mkdirSync(path.dirname(out), { recursive: true });
fs.writeFileSync(out, html);

const count = (st) => routes.filter((r) => r.st === st).length;
console.log(`Đã ghi ${path.relative(process.cwd(), out)}`);
console.log(`Route staging ${staging.length} · app đã gọi ${count('called')} · chưa gọi ${count('none')} · staging chưa có ${count('missing')}`);
console.log(`Mã F ${features.length} (xong ${features.filter((f) => f.done).length}) · màn ${SCREENS.length} · ${branch} ${sha}${dirty}`);
const by = (st) => work.filter((w) => w.st === st).length;
console.log(`Phiếu, bug ${work.length} (đã vào main ${by('done')} · đang làm ${by('wip')} · mới có phiếu ${by('todo')})`);
for (const w of warn) console.warn(`! ${w}`);
// `fresh`: route mới chưa gắn màn cũng là phần ghi tay chưa theo kịp.
if (args.includes('--check') && (audit.length || fresh.length)) process.exitCode = 1;

if (args.includes('--open')) {
  const cmd = process.platform === 'win32' ? ['cmd', ['/c', 'start', '', out]] : process.platform === 'darwin' ? ['open', [out]] : ['xdg-open', [out]];
  spawn(cmd[0], cmd[1], { detached: true, stdio: 'ignore' }).unref();
}
