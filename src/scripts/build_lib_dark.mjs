// Builds lib/lib-dark.css: the Dark Keydown sheet (flowbin/keydown-dark.css) with every selector scoped under .libquick,
// so the standalone Ask Lib panel (Writeout, Phosphor...) is dark inside while the host page keeps its own look.
// Run after build_flowbin_dark.mjs: node scripts/build_lib_dark.mjs
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const css = fs.readFileSync(path.join(root, 'flowbin/keydown-dark.css'), 'utf8');
const SCOPE = '.libquick';
// split a selector list at top-level commas
const splitSel = (s) => { const out = []; let d = 0, cur = '', q = ''; for (const ch of s) { if (q) { cur += ch; if (ch === q) q = ''; continue; } if (ch === '"' || ch === "'") { q = ch; cur += ch; continue; } if (ch === '(' || ch === '[') d++; if (ch === ')' || ch === ']') d--; if (ch === ',' && d === 0) { out.push(cur); cur = ''; } else cur += ch; } if (cur.trim()) out.push(cur); return out; };
const scopeSel = (sel) => splitSel(sel).map((p) => { p = p.trim(); if (!p) return ''; if (/^(html|body|:root)\b/.test(p)) return SCOPE + p.replace(/^(html|body|:root)/, ''); return SCOPE + ' ' + p; }).filter(Boolean).join(', ');
// walk the sheet: returns the scoped text
function walk(text) {
  let out = '', i = 0; const n = text.length;
  while (i < n) {
    // skip whitespace and comments
    if (/\s/.test(text[i])) { out += text[i++]; continue; }
    if (text.startsWith('/*', i)) { const e = text.indexOf('*/', i + 2); i = e < 0 ? n : e + 2; continue; }
    // read the prelude up to { or ;
    let j = i, depth = 0, q = ''; while (j < n) { const ch = text[j]; if (q) { if (ch === q) q = ''; } else if (ch === '"' || ch === "'") q = ch; else if (ch === '(' || ch === '[') depth++; else if (ch === ')' || ch === ']') depth--; else if ((ch === '{' || ch === ';') && depth === 0) break; j++; }
    const prelude = text.slice(i, j).trim();
    if (text[j] === ';') { if (!/^@charset/i.test(prelude)) out += prelude + ';'; i = j + 1; continue; }
    // find the matching }
    let k = j + 1, d = 1, q2 = ''; while (k < n && d > 0) { const ch = text[k]; if (q2) { if (ch === q2) q2 = ''; } else if (ch === '"' || ch === "'") q2 = ch; else if (ch === '{') d++; else if (ch === '}') d--; k++; }
    const body = text.slice(j + 1, k - 1);
    if (prelude.startsWith('@')) {
      if (/^@charset/i.test(prelude)) { /* dropped */ } else if (/^@(media|supports|layer|container)/i.test(prelude)) out += prelude + '{' + walk(body) + '}';
      else out += prelude + '{' + body + '}';   // @keyframes, @font-face, @property: copied as they are
    } else { const s = scopeSel(prelude); if (s) out += s + '{' + body + '}'; }
    i = k;
  }
  return out;
}
const scoped = walk(css);
fs.mkdirSync(path.join(root, 'lib'), { recursive: true });
fs.writeFileSync(path.join(root, 'lib/lib-dark.css'), '/* Dark Keydown for the standalone Ask Lib panel (every selector starts with .libquick). Built by scripts/build_lib_dark.mjs. */\n' + scoped);
console.log('lib/lib-dark.css', css.length, '->', scoped.length, 'bytes');
