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
div.libquick { z-index: 2147483640; }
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
    const P = { back: '<path d="M15 5l-7 7 7 7"/>', book: '<path d="M18 18c0 2.4.352 4-1.598 4H5.75c-.413 0-.75-.373-.75-.833V5.556C5 3 5.7 2 8.2 2h9.2c1.236 0 1.6.486 1.6 1.778V16.3c0 1.106-.282 1.584-1 1.7H7.25C5.925 18 5 19.25 5 20.5"/>', star: '<path d="M8.765 7.836a1.22 1.22 0 0 1-1.136.826c-1.59.042-3.175.2-4.741.473-.86.15-1.184 1.132-.573 1.73a34.5 34.5 0 0 0 3.79 3.216c.407.299.575.811.42 1.28a30 30 0 0 0-1.267 5.48c-.112.839.786 1.431 1.566 1.031a32 32 0 0 0 4.422-2.749c.438-.32 1.07-.32 1.507 0a31.7 31.7 0 0 0 4.422 2.749c.78.4 1.678-.192 1.567-1.032a30.3 30.3 0 0 0-1.267-5.478 1.14 1.14 0 0 1 .42-1.281 35 35 0 0 0 3.79-3.216c.61-.598.288-1.58-.573-1.73a32 32 0 0 0-4.741-.473 1.25 1.25 0 0 1-1.137-.826A30 30 0 0 0 12.95 2.54c-.4-.712-1.49-.73-1.898 0a30.3 30.3 0 0 0-2.286 5.295"/>', trash: '<path d="M4 6h16M8.923 6c0-5.313 6.154-5.313 6.154 0M13.6 10.367a26.8 26.8 0 0 1 0 6.537m-3.2-6.536a26.8 26.8 0 0 0 0 6.536M5.6 8.706s-.252 6.219.445 9.227C6.73 20.89 7.8 22 10.741 22h2.518c2.941 0 4.012-1.11 4.697-4.067.697-3.008.444-9.227.444-9.227"/>', send: '<path d="M22 2L11 13"/><path d="M22 2l-7 20-4-9-9-4z"/>', plus: '<path d="M12 5v14M5 12h14"/>', copy: '<rect x="9" y="9" width="12" height="12" rx="2"/><path d="M5 15V5a2 2 0 0 1 2-2h8"/>', sparkles: '<path d="M12 3l1.8 5.2L19 10l-5.2 1.8L12 17l-1.8-5.2L5 10l5.2-1.8z"/>', lightbulb: '<path d="M9 18h6M10 21h4M12 3a6 6 0 0 0-4 10.5c.7.7 1 1.5 1 2.5h6c0-1 .3-1.8 1-2.5A6 6 0 0 0 12 3z"/>', x: '<path d="M6 6l12 12M18 6L6 18"/>', check: '<path d="M5 12l5 5 9-11"/>' };
    UI.ico = (name, cls) => { const s = document.createElementNS('http://www.w3.org/2000/svg', 'svg'); s.setAttribute('viewBox', '0 0 24 24'); s.setAttribute('class', 'ic' + (cls ? ' ' + cls : '')); s.innerHTML = P[name] || '<circle cx="12" cy="12" r="2"/>'; return s; };
    let tt = 0; UI.toast = (text) => { document.querySelectorAll('.libuptoast').forEach((x) => x.remove()); const t = UI.h('div', { class: 'libuptoast', text }); document.body.append(t); clearTimeout(tt); tt = setTimeout(() => t.remove(), 2200); };
    UI.kd = (el, text) => { try { el.innerHTML = root.Keydown.render(String(text || '')); if (root.KeydownNext && root.KeydownNext.apply) { try { root.KeydownNext.apply(el, { editing: false }); } catch (e) { /* plain */ } } } catch (e) { el.textContent = text; el.style.whiteSpace = 'pre-wrap'; } return el; };
    UI.modal = (title, body) => { const box = UI.h('div', { class: 'libquick in', style: 'position:fixed;right:20px;bottom:20px;' }, body); document.body.append(box); return { close: () => box.remove(), box }; };
    // Keydown draws Lib's answers: load it once when Lib is first opened (it is cached by the browser)
    // the panel is dark, so it gets Dark Keydown too (lib-dark.css, every rule scoped to .libquick, loaded once)
    const ensureDark = () => { if (document.getElementById('lib-dark-kd')) return; const l = document.createElement('link'); l.id = 'lib-dark-kd'; l.rel = 'stylesheet'; l.href = (root.__LIBBASE || 'https://radii-office.com/lib/') + 'lib-dark.css?v=20261214b'; document.head.appendChild(l); };
    UI.libEnsureKeydown = (go) => {
        ensureDark();
        if (root.Keydown && root.Keydown.render) return go();
        const s = document.createElement('script'); s.src = (/^(www\\.)?radii-office\\.com$|^radii-office\\.pages\\.dev$/.test(location.hostname) ? '/' : 'https://radii-office.com/') + 'Keydown.js'; s.onload = go; s.onerror = () => UI.toast('Lib could not load Keydown!'); document.head.append(s);
    };
    const st = document.createElement('style'); st.id = 'lib-standalone-css'; st.textContent = ${JSON.stringify(BASE_CSS + '\n' + css)}; document.head.append(st);
    root.__LIBIMG = ${JSON.stringify(LIBIMG)};
})(typeof window !== 'undefined' ? window : globalThis);
`;
const catalogData = read('flowbin/kdcatalog.js');
const libwrite = read('flowbin/libwrite.js') + '\n' + read('flowbin/libskills.js') + '\n' + read('flowbin/libsheet.js');
fs.mkdirSync(path.join(root, 'lib'), { recursive: true }); fs.writeFileSync(path.join(root, 'lib/libsheet.js'), read('flowbin/libsheet.js'));   // lib/sheet.html runs it too
const kdUI = `(function (root) { 'use strict'; const FB = root.Flowbin; const K = FB.kdUI = FB.kdUI || {};\n${catalogSeg}\n})(typeof window !== 'undefined' ? window : globalThis);`;
// In the apps that have the Recall Keydown menu (Writeout, Phosphor...), Ctrl J belongs to that menu and Lib is a button: no Ctrl J handler here
const stripJ = (t) => t.split('\n').filter((l) => !(l.includes("addEventListener('keydown'") && l.includes("=== 'j'") && l.includes('UI.libQuick'))).join('\n');
let lib = stripJ(read('flowbin/lib.js')).split('brand/assets/lib-cyan.svg').join('\u0000LIBIMG\u0000');
lib = lib.replace(/'\u0000LIBIMG\u0000'/g, 'root.__LIBIMG').replace(/\u0000LIBIMG\u0000/g, '');
const tail = `
(function (root) { const UI = root.Flowbin.ui; const open = UI.libQuick; UI.libQuick = () => { if (document.querySelector('.libquick')) return open(); UI.libEnsureKeydown(() => open()); }; root.RadiiLib = { open: () => UI.libQuick() }; })(typeof window !== 'undefined' ? window : globalThis);
`;
const out = '/* Ask Lib, standalone (Unlicense / CC0). Built by scripts/build_lib_standalone.mjs: window.RadiiLib.open() opens the Ask Lib panel (apps give it a button; Ctrl J is the Recall menu). */\n' + SHIM + '\n' + libwrite + '\n' + catalogData + '\n' + kdUI + '\n' + lib + '\n' + tail;
fs.mkdirSync(path.join(root, 'lib'), { recursive: true }); fs.writeFileSync(path.join(root, 'lib/lib.js'), out);
console.log('lib/lib.js', out.length, 'bytes');
