// Draws the App Store screenshots: each frame's art from brand/appstore/source with its
// caption (and frame 8's chips) in every store language from captions.json.
// Store round picks 1A 2A (owner, 20 Dec 2026): a PSST BACK widget frame first, captions
// 40% bigger, one set per language.
//
//   node scripts/screenshots/render.js            all frames, languages and sizes
//   node scripts/screenshots/render.js 1,8 tr     frames 1 and 8 in Turkish only
//
// English goes to brand/appstore, other languages to brand/appstore/<locale>/ (the release
// script uploads each folder to its language). Needs Playwright's Chromium and the network
// for the Japanese font (Noto Sans JP from Google Fonts).
const {chromium} = require('playwright');
const fs = require('fs');
const path = require('path');

const here = __dirname, shots = path.resolve(here, '../../brand/appstore');
const cap = JSON.parse(fs.readFileSync(path.join(here, 'captions.json'), 'utf8'));
const only = process.argv[2] && process.argv[2] !== 'all' ? process.argv[2].split(',') : null;
const langs = (process.argv[3] || Object.keys(cap.langs).join(',')).split(',');
const sizes = (process.argv[4] || '1320x2868,1284x2778').split(',');
// Frames on cream and yellow use purple type and a pink underline.
const ink = {'2-draw-them-a-doodle': [113, 63, 147], '4-doodle-invite': [113, 63, 147]};
const pink = {'2-draw-them-a-doodle': [230, 62, 140], '4-doodle-invite': [230, 62, 140]};

(async () => {
  const exe = fs.existsSync('/opt/pw-browsers/chromium') ? '/opt/pw-browsers/chromium' : undefined;
  const browser = await chromium.launch({executablePath: exe, args: ['--allow-file-access-from-files', '--disable-web-security']});
  const page = await browser.newPage();
  await page.goto('file://' + path.join(here, 'compose.html'));
  await page.waitForLoadState('networkidle');
  for (const lang of langs) {
    const L = cap.langs[lang];
    const dir = lang === 'en' ? shots : path.join(shots, lang);
    fs.mkdirSync(dir, {recursive: true});
    for (const [i, f] of cap.frames.entries()) {
      if (only && !only.includes(String(i + 1))) continue;
      for (const size of sizes) {
        const cfg = {
          src: 'file://' + path.join(shots, 'source', `${f.base}-${size}.png`), lang,
          head: L.c[i][0], sub: L.c[i][1],
          fg: f.fg || ink[f.base] || [255, 255, 255], line: f.line || pink[f.base] || [255, 217, 102],
          bg: f.bg, tag: f.tag, chips: f.chips ? L.chips : null, keepFrom: f.keepFrom, widget: f.widget,
          redrawMark: !!f.bg, pill: L.pill, from: L.from,
        };
        const url = await page.evaluate(c => compose(c), cfg);
        fs.writeFileSync(path.join(dir, `${i + 1}-${f.name}-${size}.png`), Buffer.from(url.split(',')[1], 'base64'));
      }
    }
  }
  await browser.close();
  console.log('Screenshots drawn.');
})();
