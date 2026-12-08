import { chromium } from 'playwright-core';
import fs from 'node:fs';
const b = await chromium.launch({ executablePath: '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome' });
const p = await (await b.newContext()).newPage();
await p.goto('file:///Users/patientduck394/Desktop/Web%20Projects/radii-office%20deployment/flowbin/app.html'); await p.waitForTimeout(2500);
const raw = await p.evaluate(() => { const d = document.createElement('div'); d.innerHTML = Keydown.guide(); return [...d.querySelectorAll('.kd-guide-group')].map((g) => ({ t: g.querySelector('.kd-guide-title').textContent, rows: [...g.querySelectorAll('.kd-guide-row code')].map((c) => c.textContent) })); });
const SKIP = /^(Lines|Basics|Unique Styles|Annotate styles by name|Style Packs|Applets|Effects|Dev \/|Text FX|Blocks|Code, blanks)/; const SINGLE = [[/^Text FX/, 'Text effects'], [/^Effects/, 'Text effects'], [/^Applets/, 'Applets'], [/^Dev \//, 'Dev and journal'], [/^Style Packs/, 'Style packs']];
const cat = (name, code) => {
  if (/^Gel (Highlights|Underlines|Strikes|Boxes|Selects)|^Corner Brackets|^Color Inks/.test(name)) return 'Annotate pens';
  if (/^(Gel Orbs|Bubble Chips|Gel Stones)/.test(name)) return 'Orbs and bubbles';
  if (/Jelly|Wobble|Gummy/.test(name) || code.startsWith('#/')) return 'Jelly';
  if (/Mark Chips|Marker|Crop|Stamp|Squiggle/.test(name)) return 'Aero marks';
  if (code.startsWith('++')) return 'Aero chips';
  if (/^(Gel Series)|^Gel (Speech|Tickets|Arrows|Dogears|Keycaps|Beacons)/.test(name)) return 'Tickets, tags and keys';
  if (/^Gel (Flags|Tabs|Drops|Splits|Lenses|Labels|Aqua)/.test(name)) return 'Gel shapes';
  if (code.startsWith('#') && /[,;]/.test(code.slice(1, 3))) return 'Gel finishes';
  if (code.startsWith('#')) return 'Gel and glass';
  return 'More chips';
};
const out = [];
for (const g of raw) {
  const sg = SINGLE.find(([re]) => re.test(g.t)); if (sg) { for (const c of g.rows.filter((x) => /text/.test(x) && x.length < 30)) out.push([c.replace(/text.*$/, '').trim(), sg[1], [c]]); continue; }
  if (g.t.startsWith('Unique Styles')) { for (const c of g.rows) { const m = /^@([a-z0-9]+)-1@text@$/.exec(c); if (m) out.push([m[1], 'Unique styles', Array.from({ length: 12 }, (_, i) => '@' + m[1] + '-' + (i + 1) + '@text@')]); } continue; }
  if (g.t.startsWith('Blocks')) { out.push(['__blocks', 'Blocks', g.rows.slice(0, 40)]); continue; }
  if (SKIP.test(g.t)) continue; const name = g.t.replace(/\s*\(.*$/, '').trim() || g.t; if (!name) continue;
  let rows = g.rows.filter((c) => /text/.test(c) && c.length < 40 && !/Demo/.test(c)); if (rows.length < 4) continue; if (rows.length > 32) rows = rows.slice(0, 16);
  out.push([name, cat(name, rows[0]), rows]);
}
const cats = [...new Set(out.map((x) => x[1]))]; const counts = Object.fromEntries(cats.map((c) => [c, out.filter((x) => x[1] === c).length]));
console.log(out.length, JSON.stringify(counts));
const js = '/* Flowbin Keydown chip catalog (Unlicense / CC0): [style name, category, one code per color variation]. Made by scripts/build_flowbin_kdcatalog.mjs from Keydown.guide(). */\nwindow.FBKDCAT = ' + JSON.stringify(out) + ';\n';
fs.writeFileSync('/Users/patientduck394/Desktop/Web Projects/radii-office deployment/flowbin/kdcatalog.js', js); console.log(js.length);
process.exit(0);
