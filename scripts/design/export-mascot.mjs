// Xuất 12 ảnh PNG của La Cà từ spikes/design/brand/mascot/mascots.js cho app Flutter.
// 5 tâm trạng (cả người) · 6 tư thế · 1 đầu; mỗi ảnh 3 cỡ 1x, 2.0x, 3.0x, nền trong suốt.
// Chạy: node scripts/design/export-mascot.mjs   (cần Chrome hoặc Edge; đổi đường dẫn bằng biến CHROME)
import { readFileSync, writeFileSync, mkdirSync, existsSync, mkdtempSync, rmSync } from 'node:fs';
import { execFileSync } from 'node:child_process';
import { tmpdir } from 'node:os';
import { join, resolve, dirname } from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';
import vm from 'node:vm';

const ROOT = resolve(dirname(fileURLToPath(import.meta.url)), '../..');
const SRC = join(ROOT, 'spikes/design/brand/mascot/mascots.js');
const OUT = join(ROOT, 'assets/mascot');
const SCALES = { '': 1, '2.0x': 2, '3.0x': 3 };

// mascots.js chỉ chạm DOM ở một chỗ: chèn khối <defs> màu dùng chung vào <body>
let shared = '';
const ctx = { window: {}, document: { body: { insertAdjacentHTML: (_, html) => { shared += html; } } } };
vm.runInNewContext(readFileSync(SRC, 'utf8'), ctx);
const LaCa = ctx.window.LaCa;
const defs = shared.match(/<defs>[\s\S]*<\/defs>/)?.[0];
if (!LaCa || !defs) throw new Error('Không đọc được LaCa hoặc khối <defs> trong mascots.js');

// Bề ngang theo dp: cả người và tư thế lấy cỡ lớn nhất DESIGN.md (204dp), đầu 48dp
const ITEMS = [
  ...['hi', 'think', 'happy', 'oops', 'sleep'].map(m => [`la_ca_${m}`, LaCa.nv('chibi', m), 204]),
  ...Object.keys(LaCa.DANG).map(p => [`la_ca_${p}`, LaCa.lc(p), 204]),
  ['la_ca_dau', LaCa.dau('chibi'), 48],
];
if (ITEMS.length !== 12) throw new Error(`Cần 12 ảnh, đọc được ${ITEMS.length}`);

const CHROME = process.env.CHROME || [
  'C:/Program Files/Google/Chrome/Application/chrome.exe',
  'C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe',
  '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome',
  '/usr/bin/google-chrome',
].find(existsSync);
if (!CHROME) throw new Error('Không thấy Chrome/Edge; đặt biến CHROME trỏ tới trình duyệt');

const work = mkdtempSync(join(tmpdir(), 'la-ca-'));
try {
  for (const dir of Object.keys(SCALES)) mkdirSync(join(OUT, dir), { recursive: true });
  for (const [name, svg, w] of ITEMS) {
    const [, , vw, vh] = svg.match(/viewBox="([^"]+)"/)[1].split(/\s+/).map(Number);
    const h = Math.round((w * vh) / vw);
    // Chỉ lấy luật CSS ảnh hưởng hình tĩnh (.nv .l); bỏ chuyển động để ảnh đứng yên
    const page = `<!DOCTYPE html><html><head><meta charset="utf-8"><style>
html,body{margin:0;background:transparent;overflow:hidden}
svg.nv{display:block;width:${w}px;height:${h}px}
.nv .l{fill:none;stroke-width:5;stroke-linecap:round;stroke-linejoin:round}
</style></head><body><svg width="0" height="0" style="position:absolute">${defs}</svg>${svg}</body></html>`;
    const html = join(work, `${name}.html`);
    writeFileSync(html, page);
    for (const [dir, s] of Object.entries(SCALES)) {
      const png = join(OUT, dir, `${name}.png`);
      execFileSync(CHROME, [
        '--headless=new', '--disable-gpu', '--hide-scrollbars', '--no-first-run',
        `--user-data-dir=${join(work, 'profile')}`,
        '--default-background-color=00000000',
        `--force-device-scale-factor=${s}`, `--window-size=${w},${h}`,
        `--screenshot=${png}`, pathToFileURL(html).href,
      ], { stdio: 'ignore' });
      if (!existsSync(png)) throw new Error(`Chrome không xuất được ${png}`);
    }
    console.log(`${name}.png  ${w}x${h}dp`);
  }
} finally {
  rmSync(work, { recursive: true, force: true });
}
