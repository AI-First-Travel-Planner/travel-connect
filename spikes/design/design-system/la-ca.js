/* La Cà, nhân vật của app, dùng chung cho design system và bộ màn RD. Hình vẽ ở brand/mascot/mascots.js */
/* at: thuộc tính thêm cho thẻ svg, vd vị trí khi đặt La Cà trong một hình vẽ khác */
const mascot = (mood = 'hi', c = '', at = '') => LaCa.nv('chibi', mood, 'mc ' + c).replace('<svg ', `<svg ${at} `);
const replayMascot = el => { el.classList.add('still'); void el.getBoundingClientRect(); el.classList.remove('still'); };
/* Chấm màu bung ra một lần khi xong việc */
const cheer = () => `<span class="cheer" aria-hidden="true">${Array.from({ length: 12 }, (_, i) => `<i style="--a:${i * 30}deg;--r:${i % 2 ? 84 : 62}px"></i>`).join('')}</span>`;
