// Builds lib/lib.js: Ask Lib as ONE script that any Radii Office app can load (Writeout, Bitbook, Phosphor...).
// It carries its own tiny DOM helpers, the chip catalog, Lib's brain and his cyan chat panel, and opens on Ctrl J (Cmd J).
// Insert writes into the page or message you were last typing in (a text box, Source mode or the visual document).
// Run: node scripts/build_lib_standalone.mjs
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const read = (p) => fs.readFileSync(path.join(root, p), 'utf8');
const libSvg = read('flowbin/brand/assets/lib-cyan.svg');
const LIBIMG = 'data:image/svg+xml;base64,' + Buffer.from(libSvg).toString('base64');
const kdedit = read('flowbin/kdedit.js');
const a = kdedit.indexOf('    // rainbow order for the color variations'); const b = kdedit.indexOf('    K.catalog = catalog; K.CORE = CORE; K.CORE_NAMES = CORE_NAMES;') + '    K.catalog = catalog; K.CORE = CORE; K.CORE_NAMES = CORE_NAMES;'.length;
if (a < 0 || b < a) throw new Error('catalog segment not found in kdedit.js');
const catalogSeg = kdedit.slice(a, b);
const style = read('flowbin/style.css');
const c1 = style.indexOf('/* Ask Lib */'); const c1e = style.indexOf('\n/* ', c1 + 5);
const c2 = style.indexOf('/* Lib in cyan'); const css = style.slice(c1, c1e) + '\n' + style.slice(c2);
const BASE_CSS = `
.libquick, .libchat { --panel: #10181c; --line: #25343b; --text: #e4f0f4; --muted: #8aa1ab; --accent: #22d3ee; --hover: rgba(255,255,255,.06); font: 14px/1.5 system-ui, -apple-system, 'Segoe UI', sans-serif; color: var(--text); box-sizing: border-box; text-align: left; }
.libquick *, .libquick *::before, .libquick *::after { box-sizing: border-box; }
.libquick .ic { width: 16px; height: 16px; fill: none; stroke: currentColor; stroke-width: 2; stroke-linecap: round; stroke-linejoin: round; flex: none; }
.libquick .btn { display: inline-flex; align-items: center; gap: 6px; border: 1px solid var(--line); background: rgba(255,255,255,.04); color: var(--text); border-radius: 999px; padding: 8px 15px; font: inherit; font-weight: 600; cursor: pointer; } .libquick .btn:hover { background: rgba(255,255,255,.1); } .libquick .btn.sm { padding: 4px 11px; font-size: 13px; }
.libquick .inp { width: 100%; padding: 8px 13px; border: 1px solid var(--line); border-radius: 999px; background: #0b1215; color: var(--text); font: inherit; } .libquick .inp:focus { outline: 2px solid rgba(34,211,238,.55); border-color: #22d3ee; }
.libquick .ibtn { display: inline-grid; place-items: center; width: 30px; height: 30px; border: 0; border-radius: 50%; background: none; color: var(--text); cursor: pointer; } .libquick .ibtn:hover { background: rgba(255,255,255,.1); }
.libquick .grow { flex: 1; } .libquick .muted { color: var(--muted); } .libquick .gbar { height: 8px; border-radius: 999px; background: rgba(255,255,255,.1); overflow: hidden; } .libquick .gbar i { display: block; height: 100%; width: 0; border-radius: 999px; background: #22d3ee; transition: width .15s; }
.libquick p { margin: 0 0 8px; } .libquick ul { padding-left: 20px; margin: 0 0 8px; } .libquick h1, .libquick h2, .libquick h3 { margin: 8px 0; }
@keyframes cpcPop { from { opacity: 0; transform: scale(.2) rotate(-40deg); } to { opacity: 1; transform: none; } }
.libquick { z-index: 2147483000; }
.libuptoast { position: fixed; left: 50%; bottom: 28px; transform: translateX(-50%); z-index: 2147483001; background: #04222a; color: #e6fbff; border: 1px solid #22d3ee; border-radius: 999px; padding: 8px 16px; font: 600 13px system-ui, sans-serif; box-shadow: 0 8px 24px rgba(0,0,0,.45); }
`;
const SHIM = `
(function (root) {
    'use strict';
    if (root.__libStandalone) return; root.__libStandalone = true;
    root.__LIBBASE = (document.currentScript && document.currentScript.src ? document.currentScript.src : '').replace(/[^/]*$/, '');   // where libwrite-model.json lives
    const FB = root.Flowbin = root.Flowbin || {}; FB.libStandalone = true; const UI = FB.ui = FB.ui || {};
    UI.h = function h(tag, attrs) {
        const el = document.createElement(tag);
        for (const [k, v] of Object.entries(attrs || {})) { if (v == null || v === false) continue; if (k === 'class') el.className = v; else if (k === 'text') el.textContent = v; else if (k === 'html') el.innerHTML = v; else if (k === 'style') el.style.cssText = v; else if (k.startsWith('on')) el.addEventListener(k.slice(2), v); else if (v === true) el.setAttribute(k, ''); else el.setAttribute(k, v); }
        const add = (c) => { if (Array.isArray(c)) c.forEach(add); else if (c != null && c !== false) el.append(c.nodeType ? c : document.createTextNode(String(c))); };
        Array.prototype.slice.call(arguments, 2).forEach(add); return el;
    };
    const P = { send: '<path d="M22 2L11 13"/><path d="M22 2l-7 20-4-9-9-4z"/>', plus: '<path d="M12 5v14M5 12h14"/>', copy: '<rect x="9" y="9" width="12" height="12" rx="2"/><path d="M5 15V5a2 2 0 0 1 2-2h8"/>', sparkles: '<path d="M12 3l1.8 5.2L19 10l-5.2 1.8L12 17l-1.8-5.2L5 10l5.2-1.8z"/>', lightbulb: '<path d="M9 18h6M10 21h4M12 3a6 6 0 0 0-4 10.5c.7.7 1 1.5 1 2.5h6c0-1 .3-1.8 1-2.5A6 6 0 0 0 12 3z"/>', x: '<path d="M6 6l12 12M18 6L6 18"/>', check: '<path d="M5 12l5 5 9-11"/>' };
    UI.ico = (name, cls) => { const s = document.createElementNS('http://www.w3.org/2000/svg', 'svg'); s.setAttribute('viewBox', '0 0 24 24'); s.setAttribute('class', 'ic' + (cls ? ' ' + cls : '')); s.innerHTML = P[name] || '<circle cx="12" cy="12" r="2"/>'; return s; };
    let tt = 0; UI.toast = (text) => { document.querySelectorAll('.libuptoast').forEach((x) => x.remove()); const t = UI.h('div', { class: 'libuptoast', text }); document.body.append(t); clearTimeout(tt); tt = setTimeout(() => t.remove(), 2200); };
    UI.kd = (el, text) => { try { el.innerHTML = root.Keydown.render(String(text || '')); if (root.KeydownNext && root.KeydownNext.apply) { try { root.KeydownNext.apply(el, { editing: false }); } catch (e) { /* plain */ } } } catch (e) { el.textContent = text; el.style.whiteSpace = 'pre-wrap'; } return el; };
    UI.modal = (title, body) => { const box = UI.h('div', { class: 'libquick in', style: 'position:fixed;right:20px;bottom:20px;' }, body); document.body.append(box); return { close: () => box.remove(), box }; };
    // Keydown draws Lib's answers: load it once when Lib is first opened (it is cached by the browser)
    // the panel is dark, so it gets Dark Keydown too (lib-dark.css, every rule scoped to .libquick, loaded once)
    const ensureDark = () => { if (document.getElementById('lib-dark-kd')) return; const l = document.createElement('link'); l.id = 'lib-dark-kd'; l.rel = 'stylesheet'; l.href = (root.__LIBBASE || 'https://radii-office.com/lib/') + 'lib-dark.css?v=20261209b'; document.head.appendChild(l); };
    UI.libEnsureKeydown = (go) => {
        ensureDark();
        if (root.Keydown && root.Keydown.render) return go();
        const s = document.createElement('script'); s.src = (location.hostname.endsWith('radii-office.com') || location.hostname.endsWith('radii-office.pages.dev') ? '/' : 'https://radii-office.com/') + 'Keydown.js'; s.onload = go; s.onerror = () => UI.toast('Lib could not load Keydown!'); document.head.append(s);
    };
    const st = document.createElement('style'); st.id = 'lib-standalone-css'; st.textContent = ${JSON.stringify(BASE_CSS + '\n' + css)}; document.head.append(st);
    root.__LIBIMG = ${JSON.stringify(LIBIMG)};
})(typeof window !== 'undefined' ? window : globalThis);
`;
const catalogData = read('flowbin/kdcatalog.js');
const libwrite = read('flowbin/libwrite.js') + '\n' + read('flowbin/libskills.js');
const kdUI = `(function (root) { 'use strict'; const FB = root.Flowbin; const K = FB.kdUI = FB.kdUI || {};\n${catalogSeg}\n})(typeof window !== 'undefined' ? window : globalThis);`;
let lib = read('flowbin/lib.js').split('brand/assets/lib-cyan.svg').join('\u0000LIBIMG\u0000');
lib = lib.replace(/'\u0000LIBIMG\u0000'/g, 'root.__LIBIMG').replace(/\u0000LIBIMG\u0000/g, '');
const tail = `
(function (root) { const UI = root.Flowbin.ui; const open = UI.libQuick; UI.libQuick = () => { if (document.querySelector('.libquick')) return open(); UI.libEnsureKeydown(() => open()); }; })(typeof window !== 'undefined' ? window : globalThis);
`;
const out = '/* Ask Lib, standalone (Unlicense / CC0). Built by scripts/build_lib_standalone.mjs: press Ctrl J (Cmd J) to ask Lib about Keydown. */\n' + SHIM + '\n' + libwrite + '\n' + catalogData + '\n' + kdUI + '\n' + lib + '\n' + tail;
fs.mkdirSync(path.join(root, 'lib'), { recursive: true }); fs.writeFileSync(path.join(root, 'lib/lib.js'), out);
console.log('lib/lib.js', out.length, 'bytes');
