/* Writeout, realistic mode (Unlicense / CC0). Your document lies on a blotter on an office desk. The drawer holds YOUR utensils from the Utensils tab (the same
   pens with the same Keydown styles) plus an eraser: click one to pick it up, then drag across the text. The Supply Room hands out more pens and things for the
   desk (plants, a phone that rings, a fan, a globe, a calculator, a rubber stamp...), and you can put them back. */
(function () {
    'use strict';
    const doc = document, KEY = 'wo-realistic', POSK = 'wo-real-pos', NOTEK = 'wo-real-notes', EXTRA = 'wo-real-extra';
    const store = { get(k, d) { try { const v = localStorage.getItem(k); return v == null ? d : JSON.parse(v); } catch (e) { return d; } }, set(k, v) { try { localStorage.setItem(k, JSON.stringify(v)); } catch (e) { /* no storage */ } } };
    let canvas = null, layer = null, drawer = null, tray = null, hint = null, on = false, equipped = null, drag = null, use = null, undo = [], ours = false, tickT = 0;
    const pos = store.get(POSK, {}), extra = store.get(EXTRA, { staple: false, night: false });
    const eraserSvg = '<svg width="64" height="32" viewBox="0 0 64 32"><rect x="0" y="4" width="64" height="24" rx="5" fill="#f4a3b4"/><rect x="26" y="4" width="38" height="24" rx="5" fill="#3b6fd1"/><rect x="26" y="4" width="8" height="24" fill="#2a56ac"/><rect x="40" y="10" width="18" height="3" rx="1.5" fill="rgba(255,255,255,.7)"/></svg>';
    const padSvg = '<svg width="58" height="58" viewBox="0 0 58 58"><rect x="3" y="5" width="52" height="50" fill="#e0c94a"/><rect x="1" y="2" width="52" height="50" fill="#ffe66d" stroke="rgba(0,0,0,.2)"/><rect x="1" y="2" width="52" height="9" fill="rgba(0,0,0,.07)"/><path d="M10 24h34M10 32h26M10 40h30" stroke="rgba(120,90,0,.35)" stroke-width="2"/></svg>';
    const staplerSvg = '<svg width="96" height="44" viewBox="0 0 96 44"><path d="M4 28h88v10c0 3-2 5-5 5H9c-3 0-5-2-5-5z" fill="#2c3139"/><path d="M8 28V14c0-5 4-9 9-9h66c6 0 10 4 10 9v5L8 28z" fill="#c33a35"/><path d="M16 9h66" stroke="rgba(255,255,255,.45)" stroke-width="3" stroke-linecap="round"/><rect x="6" y="38" width="12" height="4" fill="#111"/></svg>';
    const mugSvg = '<svg width="64" height="60" viewBox="0 0 64 60"><path d="M46 18c14-2 14 22 0 22" fill="none" stroke="#e8e2d6" stroke-width="7" stroke-linecap="round"/><path d="M6 12h42v32c0 8-6 13-14 13H20C12 57 6 52 6 44z" fill="#f4efe4" stroke="rgba(0,0,0,.2)"/><ellipse cx="27" cy="13" rx="21" ry="5" fill="#5a3416"/><path d="M12 22v26" stroke="rgba(255,255,255,.7)" stroke-width="4" stroke-linecap="round"/></svg>';
    const ITEMS = [
        { id: 'eraser', name: 'Eraser', kind: 'erase', sel: 'rgba(255,120,150,.3)', svg: eraserSvg, h: 32 },
        { id: 'pad', name: 'Sticky notes', kind: 'pad', svg: padSvg, h: 58, still: true },
        { id: 'stapler', name: 'Stapler', kind: 'stapler', svg: staplerSvg, h: 44, still: true },
        { id: 'mug', name: 'Coffee mug', kind: 'mug', svg: mugSvg, h: 60, still: true },
    ];
    const U = () => window.WriteoutUtensils;
    const PENW = 92;   // a utensil drawing is upright, tip at (50%, 94%); in the drawer it lies on its side
    function syncPens() {
        if (!U()) return; U().ready();
        const list = U().list(), want = new Set(list.map((h) => 'pen-' + h.id));
        for (let i = ITEMS.length - 1; i >= 0; i--) if (ITEMS[i].kind === 'pen' && !want.has(ITEMS[i].id)) { if (equipped === ITEMS[i]) putDown(); ITEMS[i].node && ITEMS[i].node.remove(); delete byId[ITEMS[i].id]; ITEMS.splice(i, 1); }
        list.forEach((h, k) => {
            const id = 'pen-' + h.id, key = h.tool + h.tint + h.name; let it = byId[id];
            if (!it) { it = { id, kind: 'pen', pen: h.id }; ITEMS.splice(k, 0, it); byId[id] = it; }
            if (it.key !== key) { it.key = key; it.name = h.name; it.sel = 'color-mix(in srgb, ' + h.tint + ' 45%, transparent)'; it.svg = U().art(h.tool, h.tint, PENW); it.h = PENW; if (it.node) { it.node.remove(); it.node = null; } }
        });
    }
    function layoutDrawer() {
        syncPens(); let n = 0;
        ITEMS.forEach((it) => {
            if (!it.node) {
                const node = el('div', 'wr-item wr-kind-' + it.kind, '<div class="rot">' + it.svg + '</div><i></i>', null); node.dataset.id = it.id; node.title = it.name; node.querySelector('i').textContent = it.name; it.node = node; node.addEventListener('pointerdown', (e) => down(e, it));
            }
            it.home = { x: 26 + (n % 7) * 106, y: 16 + Math.floor(n / 7) * 104 }; n++;
            if (it !== equipped && !(drag && drag.it === it)) place(it);
        });
        tray.style.setProperty('--rows', Math.ceil(n / 7));
    }
    const byId = Object.fromEntries(ITEMS.map((i) => [i.id, i]));
    const el = (tag, cls, html, parent) => { const e = doc.createElement(tag); if (cls) e.className = cls; if (html != null) e.innerHTML = html; if (parent) parent.append(e); return e; };
    const say = (t, ms) => { if (!hint) return; hint.textContent = t; hint.classList.add('on'); clearTimeout(hint._t); hint._t = setTimeout(() => hint.classList.remove('on'), ms || 3200); };

    // ---------- building the desk ----------
    function build() {
        if (layer) return; canvas = doc.getElementById('wysiwyg-canvas'); if (!canvas) return;
        layer = el('div', null, null, doc.body); layer.id = 'wo-real-layer'; hint = el('div', null, '', doc.body); hint.id = 'wr-hint';
        el('div', null, '', doc.body).id = 'wr-night';
        drawer = el('div', null, '<div class="tray"></div><div class="front" title="Open or close the drawer"><span class="label">MY UTENSILS</span><span class="handle"></span><button type="button" class="wr-supply-btn">Supply Room</button></div>', layer); drawer.id = 'wr-drawer'; tray = drawer.querySelector('.tray');
        drawer.querySelector('.wr-supply-btn').addEventListener('click', (e) => { e.stopPropagation(); supplyRoom(); });
        drawer.querySelector('.front').addEventListener('click', () => { layoutDrawer(); drawer.classList.toggle('open'); if (drawer.classList.contains('open')) say('Drag a tool out onto the desk, or click it to pick it up and drag across the text'); });
        layoutDrawer();
        // furniture
        const mk = (id, html, onclick) => { const n = el('div', 'wr-item', html, layer); n.id = id; n.style.cursor = onclick ? 'pointer' : 'default'; if (onclick) n.addEventListener('click', onclick); return n; };
        mk('wr-lamp', '<svg width="92" height="150" viewBox="0 0 92 150"><ellipse cx="46" cy="140" rx="30" ry="7" fill="#2a2d33"/><rect x="40" y="108" width="12" height="32" fill="#3a3f47"/><path d="M46 110 24 52" stroke="#4a5059" stroke-width="7" stroke-linecap="round"/><path d="M24 52 60 22" stroke="#4a5059" stroke-width="7" stroke-linecap="round"/><path d="M46 8l40 26-26 24z" fill="#1f8a6d"/><path d="M46 8l12 8-4 34-26-16z" fill="#2fb28c"/><ellipse cx="70" cy="46" rx="9" ry="5" fill="#ffe9a8"/></svg>', () => { extra.night = !extra.night; store.set(EXTRA, extra); applyNight(); say(extra.night ? 'Lamp on: it is night in the office' : 'Lamp off'); });
        mk('wr-clock', '<svg width="84" height="84" viewBox="0 0 84 84"><circle cx="42" cy="42" r="38" fill="#f7f3e8" stroke="#3a2a1a" stroke-width="5"/><g stroke="#444" stroke-width="2.5" stroke-linecap="round">' + Array.from({ length: 12 }, (_, i) => '<line x1="42" y1="9" x2="42" y2="' + (i % 3 ? 13 : 16) + '" transform="rotate(' + i * 30 + ' 42 42)"/>').join('') + '</g><line id="wr-hh" x1="42" y1="42" x2="42" y2="24" stroke="#222" stroke-width="4" stroke-linecap="round"/><line id="wr-mh" x1="42" y1="42" x2="42" y2="14" stroke="#222" stroke-width="3" stroke-linecap="round"/><line id="wr-sh" x1="42" y1="48" x2="42" y2="12" stroke="#d33" stroke-width="1.5"/><circle cx="42" cy="42" r="3" fill="#d33"/></svg>');
        mk('wr-plant', '<svg width="90" height="130" viewBox="0 0 90 130"><g class="leaves"><path d="M45 80C20 70 14 44 22 22c20 8 28 30 23 58z" fill="#3f9d52"/><path d="M45 80C70 66 78 42 68 18c-20 10-27 34-23 62z" fill="#4db862"/><path d="M45 82C40 56 46 30 58 8c8 24 2 52-13 74z" fill="#2f8444"/></g><path d="M20 84h50l-6 40c-1 4-4 6-8 6H34c-4 0-7-2-8-6z" fill="#c9683a"/><rect x="16" y="78" width="58" height="10" rx="3" fill="#dd7a48"/></svg>');
        const d = new Date(); mk('wr-cal', '<svg width="76" height="88" viewBox="0 0 76 88"><rect x="2" y="8" width="72" height="78" rx="5" fill="#fffaf0" stroke="#d6cdb8"/><rect x="2" y="8" width="72" height="22" rx="5" fill="#d9483b"/><rect x="2" y="24" width="72" height="6" fill="#d9483b"/><text x="38" y="25" text-anchor="middle" font-size="13" font-weight="700" fill="#fff" font-family="system-ui">' + d.toLocaleString('en', { month: 'short' }).toUpperCase() + '</text><text x="38" y="66" text-anchor="middle" font-size="32" font-weight="800" fill="#333" font-family="system-ui">' + d.getDate() + '</text><circle cx="20" cy="8" r="4" fill="#555"/><circle cx="56" cy="8" r="4" fill="#555"/></svg>');
        // pointer work for tools and notes
        doc.addEventListener('pointermove', move, true); doc.addEventListener('pointerup', up, true);
        canvas.addEventListener('pointerdown', useDown, true);
        doc.addEventListener('keydown', keys, true); doc.addEventListener('contextmenu', (e) => { if (equipped) { e.preventDefault(); putDown(); } }, true);
        canvas.addEventListener('input', () => { if (!ours) { undo.length = 0; } });
        addEventListener('resize', tick); tick();
        // saved sticky notes, and whatever was taken from the Supply Room
        store.get(NOTEK, []).forEach(makeNote);
        drawSupplies();
    }
    function place(it) {
        const n = it.node, p = pos[it.id];
        if (p && !it.stash) { layer.append(n); n.style.cssText = 'position:fixed;left:' + p.x + 'px;top:' + p.y + 'px'; n.classList.remove('held'); it.onDesk = true; }
        else { tray.append(n); n.style.cssText = 'position:absolute;left:' + it.home.x + 'px;top:' + (it.home.y + 24) + 'px'; it.onDesk = false; }
    }
    // ---------- dragging things around ----------
    function down(e, it) {
        if (!on || equipped || e.button) return; e.preventDefault(); const n = it.node, r = n.getBoundingClientRect(); n.setPointerCapture && n.setPointerCapture(e.pointerId);
        drag = { it, sx: e.clientX, sy: e.clientY, ox: e.clientX - r.left, oy: e.clientY - r.top, moved: false };
    }
    function move(e) {
        if (equipped) { followHand(e); if (use) extend(e); return; }
        if (!drag) return; const d = drag, n = d.it.node;
        if (!d.moved && Math.hypot(e.clientX - d.sx, e.clientY - d.sy) > 5) { d.moved = true; const r = n.getBoundingClientRect(); layer.append(n); n.style.position = 'fixed'; n.style.left = r.left + 'px'; n.style.top = r.top + 'px'; n.classList.add('held'); }
        if (d.moved) { n.style.left = e.clientX - d.ox + 'px'; n.style.top = e.clientY - d.oy + 'px'; }
    }
    function up(e) {
        if (equipped) { if (use) finishUse(e); return; }
        if (!drag) return; const d = drag, it = d.it, n = it.node; drag = null; n.classList.remove('held');
        if (!d.moved) { clicked(it, e); return; }
        const dr = drawer.getBoundingClientRect(), overDrawer = it.kind !== 'desk' && e.clientY > dr.top + 50 && e.clientX > dr.left && e.clientX < dr.right;
        if (overDrawer) { delete pos[it.id]; store.set(POSK, pos); place(it); }
        else { const r = n.getBoundingClientRect(); pos[it.id] = { x: Math.round(r.left), y: Math.round(r.top) }; store.set(POSK, pos); n.style.left = pos[it.id].x + 'px'; n.style.top = pos[it.id].y + 'px'; if (it.kind === 'mug' && overCanvas(e)) stain(e.clientX, e.clientY); }
    }
    const overCanvas = (e) => { const r = canvas.getBoundingClientRect(); return e.clientX >= r.left && e.clientX <= r.right && e.clientY >= r.top && e.clientY <= r.bottom; };
    function clicked(it, e) {
        if (it.kind === 'desk') return useSupply(it, e);
        if (it.kind === 'pad') { makeNote({ id: 'n' + Date.now(), x: Math.max(20, e.clientX + 40), y: Math.max(80, e.clientY - 200), text: '', r: Math.round(Math.random() * 8 - 4) }, true); store.set(NOTEK, notes()); return; }
        if (it.kind === 'stapler') { extra.staple = !extra.staple; store.set(EXTRA, extra); say(extra.staple ? 'Ka-chunk! Your pages are stapled' : 'Staple removed'); tick(); return; }
        if (it.kind === 'mug') { it.node.classList.remove('steam'); void it.node.offsetWidth; it.node.classList.add('steam'); say('Ahh, coffee! Drag the mug onto the paper to leave a ring'); return; }
        equip(it, e);
    }
    // ---------- holding a tool ----------
    function equip(it, e) { if (U() && U().on()) U().toggle(); equipped = it; layer.append(it.node); it.node.classList.add('equipped'); it.node.style.position = 'fixed'; doc.body.classList.add('wo-tool'); doc.body.style.setProperty('--wo-sel', it.sel || 'rgba(255,230,0,.5)'); followHand(e); say(it.kind === 'erase' ? 'Drag across styled words, or click one, to erase the style. Esc puts the eraser down' : 'Drag across words to mark them with ' + it.name + '. Esc puts it down'); }
    function followHand(e) { const it = equipped, pen = it.kind === 'pen'; it.node.style.left = e.clientX - (pen ? PENW / 2 : 3) + 'px'; it.node.style.top = e.clientY - (pen ? PENW * .94 : it.h / 2) + 'px'; }
    function putDown() { if (!equipped) return; const it = equipped; equipped = null; use = null; it.node.classList.remove('equipped'); doc.body.classList.remove('wo-tool'); place(it); }
    function keys(e) {
        if (!on) return;
        if (e.key === 'Escape' && equipped) { e.preventDefault(); e.stopPropagation(); putDown(); return; }
        if ((e.metaKey || e.ctrlKey) && !e.shiftKey && e.key.toLowerCase() === 'z' && undo.length && !(e.target && e.target !== canvas && e.target.closest && e.target.closest('input,textarea'))) { e.preventDefault(); e.stopPropagation(); canvas.innerHTML = undo.pop(); fire(); }
    }
    // ---------- using it on the text ----------
    function caretAt(x, y) { let n = null, o = 0; if (doc.caretPositionFromPoint) { const p = doc.caretPositionFromPoint(x, y); if (p) { n = p.offsetNode; o = p.offset; } } else if (doc.caretRangeFromPoint) { const r = doc.caretRangeFromPoint(x, y); if (r) { n = r.startContainer; o = r.startOffset; } } return n && canvas.contains(n) ? { n, o } : null; }
    function useDown(e) { if (!on || !equipped || e.button) return; e.preventDefault(); e.stopPropagation(); const c = caretAt(e.clientX, e.clientY); use = { a: c, moved: false, x: e.clientX, y: e.clientY }; const s = getSelection(); if (c) s.collapse(c.n, c.o); }
    function extend(e) { if (!use || !use.a) return; const c = caretAt(e.clientX, e.clientY); if (!c) return; use.moved = true; use.b = c; getSelection().setBaseAndExtent(use.a.n, use.a.o, c.n, c.o); }
    function finishUse(e) {
        const u = use; use = null; if (!u || !U()) return; const it = equipped, s = getSelection();
        const erasing = it.kind === 'erase';
        if (s.isCollapsed && erasing) {   // a click on one styled word
            const t = doc.elementFromPoint(e.clientX, e.clientY), m = t && t !== canvas && canvas.contains(t) && t.closest('[spellcheck="false"], mark');
            if (m && canvas.contains(m)) { const r = doc.createRange(); r.selectNodeContents(m); s.removeAllRanges(); s.addRange(r); }
        }
        if (s.isCollapsed || !canvas.contains(s.anchorNode)) { s.removeAllRanges(); return; }
        snapshot(); const before = canvas.innerHTML;
        ours = true; try { U().applyWith(erasing ? 'eraser' : it.pen); } finally { ours = false; }
        s.removeAllRanges(); if (canvas.innerHTML === before) undo.pop(); else fire();
    }
    function snapshot() { undo.push(canvas.innerHTML); if (undo.length > 30) undo.shift(); }
    function fire() { ours = true; try { canvas.dispatchEvent(new Event('input', { bubbles: true })); } finally { ours = false; } }
    // ---------- the Supply Room: more pens for the drawer, and things for the desk ----------
    const SKEY = 'wo-real-supplies';
    const S = (w, h, body) => '<svg width="' + w + '" height="' + h + '" viewBox="0 0 ' + w + ' ' + h + '">' + body + '</svg>';
    const PEN_SUPPLIES = [['Red lacquer', 'gs', '#R.lacquer(text)'], ['Orange marker', 'fm', '#O.marker(text)'], ['Cyan glow pen', 'gl', '#C.glow(text)'], ['Yellow lasso', 'ls', '#Y.lasso(text)'], ['Purple halo', 'ha', '#PR.halo(text)'], ['Spotlight', 'gf', '#O.spotlight(text)'],
        ['Pink bubble wand', 'mw', '#PK.bubble(text)'], ['Dusk brush', 'cb', '#B.dusk(text)'], ['Prism quill', 'qu', '#TU.prism(text)'], ['Green accent', 'fp', '#G.accent(text)'], ['Blue bingo stamp', 'sm', '%bingo.B(text)'], ['Sea sponge', 'sg', '%sea.C(text)']];
    const DESK_SUPPLIES = [
        { id: 'cactus', name: 'Cactus', say: 'Careful, it is prickly!', svg: S(56, 76, '<path d="M24 50V14a6 6 0 0 1 12 0v36z" fill="#3f8f4f"/><path d="M24 34h-6a6 6 0 0 1-6-6v-8" fill="none" stroke="#3f8f4f" stroke-width="8" stroke-linecap="round"/><path d="M36 40h4a6 6 0 0 0 6-6v-5" fill="none" stroke="#3f8f4f" stroke-width="8" stroke-linecap="round"/><path d="M12 48h36l-4 24a4 4 0 0 1-4 3H20a4 4 0 0 1-4-3z" fill="#c9683a"/><rect x="10" y="44" width="40" height="8" rx="3" fill="#dd7a48"/>') },
        { id: 'phone', name: 'Desk phone', ring: true, say: 'Ring ring! It is the front office', svg: S(104, 68, '<path d="M14 26h76l10 34a5 5 0 0 1-5 6H9a5 5 0 0 1-5-6z" fill="#2b2f36"/><path d="M10 14c0-12 84-12 84 0v10c0 4-3 6-7 6h-9c-4 0-6-3-6-7v-4c-12-3-28-3-40 0v4c0 4-2 7-6 7h-9c-4 0-7-2-7-6z" fill="#15181d"/><g fill="#e8e8e8"><circle cx="40" cy="42" r="4"/><circle cx="52" cy="42" r="4"/><circle cx="64" cy="42" r="4"/><circle cx="40" cy="54" r="4"/><circle cx="52" cy="54" r="4"/><circle cx="64" cy="54" r="4"/></g>') },
        { id: 'fan', name: 'Desk fan', toggle: 'spin', say: 'Whirr', svg: S(84, 100, '<rect x="38" y="68" width="8" height="24" fill="#6b7280"/><ellipse cx="42" cy="94" rx="26" ry="6" fill="#4b5563"/><circle cx="42" cy="40" r="36" fill="#e5e7eb" stroke="#6b7280" stroke-width="4"/><g class="blades" style="transform-origin:42px 40px"><path d="M42 40c-4-22 16-30 20-20s-6 16-20 20zM42 40c21 7 18 28 7 28s-12-13-7-28zM42 40c-17 15-33 2-28-8s17-5 28 8z" fill="#60a5fa"/></g><circle cx="42" cy="40" r="6" fill="#374151"/><g stroke="#9ca3af" fill="none"><circle cx="42" cy="40" r="24"/><path d="M6 40h72M42 4v72"/></g>') },
        { id: 'globe', name: 'Globe', toggle: 'turn', say: 'Where to next?', svg: S(72, 92, '<circle cx="36" cy="36" r="28" fill="#3b82f6"/><g class="land" style="transform-origin:36px 36px"><path d="M20 22c8-8 18-6 16 2s-12 6-10 14-12 4-12-4 2-8 6-12zM44 38c8-2 14 2 10 10s-10 10-12 4-4-12 2-14z" fill="#4ade80"/></g><path d="M62 16a34 34 0 0 1-44 52" fill="none" stroke="#b8862f" stroke-width="5" stroke-linecap="round"/><rect x="32" y="68" width="8" height="14" fill="#8b5e34"/><ellipse cx="36" cy="84" rx="22" ry="6" fill="#8b5e34"/>') },
        { id: 'calc', name: 'Calculator', calc: true, say: '', svg: S(58, 78, '<rect x="2" y="2" width="54" height="74" rx="7" fill="#374151"/><rect x="8" y="8" width="42" height="18" rx="3" fill="#b7d8b0"/><g fill="#e5e7eb">' + [0, 1, 2].map((r) => [0, 1, 2, 3].map((c) => '<rect x="' + (8 + c * 11) + '" y="' + (32 + r * 13) + '" width="9" height="9" rx="2"' + (c === 3 ? ' fill="#f59e0b"' : '') + '/>').join('')).join('') + '</g>') },
        { id: 'stamp', name: 'Rubber stamp', stamp: true, say: 'Stamped APPROVED on your desk copy', svg: S(56, 70, '<rect x="20" y="4" width="16" height="30" rx="8" fill="#8b5e34"/><rect x="12" y="32" width="32" height="14" rx="4" fill="#a87647"/><rect x="4" y="46" width="48" height="14" rx="3" fill="#2b2f36"/><rect x="6" y="60" width="44" height="6" fill="#d9483b"/>') },
        { id: 'tape', name: 'Tape dispenser', say: 'Zzzip! A strip of tape', svg: S(92, 50, '<path d="M6 46h80l-6-22c-2-6-8-6-12-2L56 34H36A22 22 0 0 0 6 46z" fill="#1f2937"/><circle cx="34" cy="24" r="20" fill="rgba(255,240,180,.85)" stroke="#d6b84a" stroke-width="3"/><circle cx="34" cy="24" r="7" fill="#d9483b"/><path d="M74 20l12-4v8z" fill="#cbd5e1"/>') },
        { id: 'tray', name: 'Paper tray', say: 'In, out, and shake it all about', svg: S(110, 62, '<g fill="#fffdf4" stroke="#cfc8b4"><path d="M18 8h70l6 16H24z"/><path d="M12 14h70l6 16H18z"/></g><path d="M4 28h102l-6 14H10z" fill="#9ca3af"/><path d="M10 42h90v14a4 4 0 0 1-4 4H14a4 4 0 0 1-4-4z" fill="#6b7280"/><rect x="38" y="46" width="34" height="9" rx="2" fill="#f5e6c4"/>') },
        { id: 'photo', name: 'Photo frame', say: 'A very good day at the beach', svg: S(76, 66, '<path d="M50 56l12 8H30z" fill="#5c3b20"/><rect x="4" y="2" width="68" height="56" rx="4" fill="#8b5e34"/><rect x="10" y="8" width="56" height="44" fill="#bfe3ff"/><circle cx="52" cy="20" r="7" fill="#ffd54a"/><path d="M10 40c14-8 24 6 36 0s16-2 20-2v14H10z" fill="#3b9fd8"/><path d="M10 46c18-6 36 6 56-2v8H10z" fill="#f2d79b"/>') },
        { id: 'name', name: 'Name plate', name_: true, say: '', svg: S(140, 44, '<path d="M10 4h120l8 34H2z" fill="#d9b45a"/><path d="M14 9h112l5 24H9z" fill="#2b2f36"/><rect y="38" x="2" width="136" height="5" fill="#8a6a2a"/>') },
        { id: 'clips', name: 'Paper clip jar', say: 'So many paper clips', svg: S(48, 62, '<rect x="6" y="12" width="36" height="46" rx="8" fill="rgba(190,230,255,.55)" stroke="rgba(80,120,150,.6)" stroke-width="2"/><rect x="8" y="4" width="32" height="10" rx="3" fill="#b8bec6"/><g fill="none" stroke="#6b7280" stroke-width="2" stroke-linecap="round"><path d="M14 44v-12a4 4 0 0 1 8 0v14a6 6 0 0 1-12 0V36M28 52V38a4 4 0 0 1 8 0v12M22 24l10-6"/></g>') },
        { id: 'books', name: 'Books', say: 'Light reading', svg: S(96, 66, '<rect x="6" y="46" width="84" height="16" rx="2" fill="#2f6f4f"/><rect x="12" y="30" width="72" height="16" rx="2" fill="#b4432f"/><rect x="8" y="14" width="78" height="16" rx="2" fill="#2f55a4"/><g fill="#f5e6c4"><rect x="16" y="20" width="40" height="3"/><rect x="22" y="36" width="34" height="3"/><rect x="16" y="52" width="48" height="3"/></g>') },
    ];
    let room = null;
    const taken = () => store.get(SKEY, []);
    function drawSupplies() {
        const have = taken(); layer.querySelectorAll('.wr-supply').forEach((n) => { if (!have.includes(n.dataset.id)) n.remove(); });
        have.forEach((id, i) => {
            const d = DESK_SUPPLIES.find((x) => x.id === id); if (!d || layer.querySelector('.wr-supply[data-id="' + id + '"]')) return;
            const it = { id: 'sup-' + id, kind: 'desk', name: d.name, still: true, def: d };
            const node = el('div', 'wr-item wr-supply' + (extra['on-' + id] ? ' wr-' + d.toggle : ''), d.svg + (d.name_ ? '<span class="wr-plate" contenteditable="true" spellcheck="false">' + '</span>' : ''), layer); node.dataset.id = id; node.title = d.name; it.node = node; it.onDesk = true;
            const sb = (doc.querySelector('.canvas-scrollbox') || doc.body).getBoundingClientRect();
            const p = pos[it.id] || (pos[it.id] = { x: Math.round(i % 2 ? sb.right - 160 - (i % 6) * 8 : sb.left + 26 + (i % 6) * 8), y: Math.round(Math.max(sb.top + 90, innerHeight - (i % 2 ? 190 : 310) - Math.floor(i / 2) * 92)) });
            node.style.cssText = 'position:fixed;left:' + Math.min(p.x, innerWidth - 60) + 'px;top:' + Math.min(p.y, innerHeight - 60) + 'px';
            node.addEventListener('pointerdown', (e) => { if (e.target.closest('.wr-plate')) return; down(e, it); });
            const plate = node.querySelector('.wr-plate'); if (plate) { plate.textContent = store.get('wo-real-name', 'Your Name'); plate.addEventListener('input', () => store.set('wo-real-name', plate.textContent.slice(0, 24))); plate.addEventListener('keydown', (e) => { if (e.key === 'Enter') { e.preventDefault(); plate.blur(); } e.stopPropagation(); }); }
        });
    }
    function ringTone() {
        try { const A = window.AudioContext || window.webkitAudioContext, a = new A(); [0, .12, .24, .5, .62, .74].forEach((t, i) => { const o = a.createOscillator(), g = a.createGain(); o.frequency.value = i % 2 ? 480 : 440; g.gain.value = .05; o.connect(g); g.connect(a.destination); o.start(a.currentTime + t); o.stop(a.currentTime + t + .1); }); setTimeout(() => a.close(), 1400); } catch (e) { /* no sound */ }
    }
    function useSupply(it, e) {
        const d = it.def;
        if (d.calc) return calculator(it);
        if (d.toggle) { extra['on-' + d.id] = !extra['on-' + d.id]; store.set(EXTRA, extra); it.node.classList.toggle('wr-' + d.toggle, extra['on-' + d.id]); }
        if (d.ring) { it.node.classList.remove('wr-ring'); void it.node.offsetWidth; it.node.classList.add('wr-ring'); ringTone(); }
        if (d.stamp) { const r = canvas.getBoundingClientRect(), m = el('div', 'wr-stamp', 'APPROVED', layer); m.style.left = Math.max(r.left, r.right - 250 - Math.random() * 60) + 'px'; m.style.top = Math.max(90, r.top + 30 + Math.random() * 90) + 'px'; m.title = 'Click to peel it off'; m.onclick = () => m.remove(); }
        if (d.id === 'tape') { const t = el('div', 'wr-tape', '', layer); t.style.left = e.clientX - 140 + 'px'; t.style.top = e.clientY - 60 + 'px'; t.title = 'Click to peel it off'; t.onclick = () => t.remove(); }
        if (d.say) say(d.say);
    }
    function calculator(it) {
        const old = layer.querySelector('.wr-calc'); if (old) { old.remove(); return; }
        const box = el('div', 'wr-calc', '<output>0</output>', layer), out = box.firstChild, r = it.node.getBoundingClientRect(); let expr = '';
        box.style.left = Math.min(Math.max(10, r.left - 60), innerWidth - 190) + 'px'; box.style.top = Math.max(80, r.top - 250) + 'px';
        const run = (x) => { let i = 0; const num = () => { let m = /^-?\d*\.?\d+/.exec(x.slice(i)); if (!m) throw 0; i += m[0].length; return +m[0]; }; const term = () => { let v = num(); while (x[i] === '*' || x[i] === '/') { const o = x[i++], n = num(); v = o === '*' ? v * n : v / n; } return v; }; let v = term(); while (x[i] === '+' || x[i] === '-') { const o = x[i++], n = term(); v = o === '+' ? v + n : v - n; } if (i < x.length) throw 0; return v; };
        '789/456*123-0.=+C'.split('').forEach((k) => { const b = el('button', null, k === '*' ? '×' : k === '/' ? '÷' : k, box); b.type = 'button'; b.onclick = () => { if (k === 'C') expr = ''; else if (k === '=') { try { expr = String(Math.round(run(expr) * 1e9) / 1e9); } catch (e) { expr = ''; out.textContent = 'Error'; return; } } else expr += k; out.textContent = expr || '0'; }; });
    }
    function closeSupplies() { if (room) { room.remove(); room = null; } }
    function supplyRoom() {
        closeSupplies(); if (!U()) return; U().ready();
        room = el('div', 'wr-room', '<div class="wr-room-box" role="dialog" aria-label="Supply Room"><div class="wr-sign">SUPPLY ROOM</div><button type="button" class="wr-x" title="Close">×</button><h4>Pens for your drawer</h4><div class="wr-shelf" data-s="pens"></div><h4>Things for your desk</h4><div class="wr-shelf" data-s="desk"></div></div>', doc.body);
        room.addEventListener('pointerdown', (e) => { if (e.target === room) closeSupplies(); }); room.querySelector('.wr-x').onclick = closeSupplies;
        const card = (shelf, art, name, has, take, back) => { const b = el('button', 'wr-card' + (has ? ' has' : ''), '<span class="art">' + art + '</span><b></b><small>' + (has ? 'Put back' : 'Take') + '</small>', shelf); b.type = 'button'; b.querySelector('b').textContent = name; b.onclick = () => { if (has) back(); else take(); supplyRoom(); }; };
        const pens = room.querySelector('[data-s="pens"]'), can = new Set(U().syntaxes()), list = U().list();
        PEN_SUPPLIES.filter((p) => can.has(p[2])).forEach(([name, tool, syn]) => {
            const have = list.find((h) => h.name === name);
            const tint = { R: '#ef4444', O: '#f97316', C: '#22d3ee', Y: '#eab308', PR: '#a855f7', PK: '#ec4899', B: '#3b82f6', TU: '#2dd4bf', G: '#22c55e' }[(/[#%](?:\w+\.)?([A-Z]+)/.exec(syn) || [])[1]] || '#f97316';
            card(pens, U().art(tool, have ? have.tint : tint, 56), name, !!have, () => { U().add(name, tool, syn); layoutDrawer(); say(name + ' is in your drawer and in the Utensils tab'); }, () => { U().remove(have.id); layoutDrawer(); });
        });
        const desk = room.querySelector('[data-s="desk"]'), have = taken();
        DESK_SUPPLIES.forEach((d) => card(desk, d.svg, d.name, have.includes(d.id), () => { store.set(SKEY, taken().concat(d.id)); drawSupplies(); }, () => { store.set(SKEY, taken().filter((x) => x !== d.id)); delete pos['sup-' + d.id]; store.set(POSK, pos); drawSupplies(); }));
    }
    // ---------- the playful things ----------
    function stain(x, y) { const s = el('div', 'wr-stain', '', layer); s.style.left = x - 35 + 'px'; s.style.top = y - 20 + 'px'; s.style.transform = 'rotate(' + Math.random() * 360 + 'deg) scale(' + (0.85 + Math.random() * 0.3) + ')'; say('Oops, a coffee ring on the paper'); }
    const notes = () => Array.from(layer.querySelectorAll('.wr-note')).map((n) => ({ id: n.dataset.id, x: parseInt(n.style.left, 10), y: parseInt(n.style.top, 10), text: n.querySelector('.t').textContent, r: +n.dataset.r }));
    function makeNote(o, focus) {
        const n = el('div', 'wr-note', '<b title="Throw away">x</b><div class="t" contenteditable="true" spellcheck="false" style="outline:none;min-height:80px"></div>', layer); n.dataset.id = o.id; n.dataset.r = o.r || 0; n.style.left = o.x + 'px'; n.style.top = o.y + 'px'; n.style.setProperty('--r', (o.r || 0) + 'deg'); n.querySelector('.t').textContent = o.text || '';
        n.querySelector('b').onclick = () => { n.remove(); store.set(NOTEK, notes()); };
        n.querySelector('.t').addEventListener('input', () => store.set(NOTEK, notes()));
        let nd = null; n.addEventListener('pointerdown', (e) => { if (e.target.closest('.t') && e.offsetY > 18 || e.target.closest('b')) return; const r = n.getBoundingClientRect(); nd = { ox: e.clientX - r.left, oy: e.clientY - r.top }; n.setPointerCapture(e.pointerId); });
        n.addEventListener('pointermove', (e) => { if (!nd) return; n.style.left = e.clientX - nd.ox + 'px'; n.style.top = e.clientY - nd.oy + 'px'; });
        n.addEventListener('pointerup', () => { if (nd) { nd = null; store.set(NOTEK, notes()); } });
        if (focus) n.querySelector('.t').focus();
    }
    function applyNight() { doc.body.classList.toggle('wo-night', !!extra.night && on); }
    // the furniture sits in the desk margins beside the paper, and the clock keeps time
    function tick() {
        if (!on || !layer) return; const sb = doc.querySelector('.canvas-scrollbox') || doc.body, sr = sb.getBoundingClientRect(), cr = canvas.getBoundingClientRect(), ml = cr.left - 30 - sr.left, mr = sr.right - cr.right - 30;
        const put = (id, x, y, show) => { const n = doc.getElementById(id); if (!n) return; n.style.display = show ? '' : 'none'; n.style.left = x + 'px'; n.style.top = y + 'px'; };
        put('wr-clock', sr.left + (ml - 84) / 2, sr.top + 60, ml > 100); put('wr-plant', sr.left + (ml - 90) / 2, sr.bottom - 215, ml > 100);
        put('wr-lamp', cr.right + (mr - 92) / 2, sr.top + 50, mr > 100); put('wr-cal', cr.right + (mr - 76) / 2, sr.top + 230, mr > 100);
        const lamp = doc.getElementById('wr-lamp'); if (lamp) { const x = cr.right + mr / 2 + 20; doc.body.style.setProperty('--lx', Math.round(x / innerWidth * 100) + '%'); }
        const now = new Date(), hh = doc.getElementById('wr-hh'); if (hh) { doc.getElementById('wr-hh').setAttribute('transform', 'rotate(' + ((now.getHours() % 12) * 30 + now.getMinutes() / 2) + ' 42 42)'); doc.getElementById('wr-mh').setAttribute('transform', 'rotate(' + (now.getMinutes() * 6 + now.getSeconds() / 10) + ' 42 42)'); doc.getElementById('wr-sh').setAttribute('transform', 'rotate(' + now.getSeconds() * 6 + ' 42 42)'); }
        // staple and paper clip on the page
        let st = doc.getElementById('wr-staple'); if (extra.staple) { if (!st) { st = el('div', 'wr-staple', '', layer); st.id = 'wr-staple'; st.style.animation = 'wrStaple .35s ease'; } st.style.left = cr.left + 16 + 'px'; st.style.top = cr.top + 18 + 'px'; } else if (st) st.remove();
        let cl = doc.getElementById('wr-clip'); if (!cl) { cl = el('div', 'wr-clip', '<svg viewBox="0 0 22 60" width="22" height="60" fill="none" stroke="#b9c0c8" stroke-width="2.6" stroke-linecap="round"><path d="M6 40V12a5 5 0 0 1 10 0v36a8 8 0 0 1-16 0V16"/></svg>', layer); cl.id = 'wr-clip'; } cl.style.left = cr.right - 70 + 'px'; cl.style.top = cr.top - 8 + 'px';
    }
    function setMode(v) {
        v = !!v; if (v) build(); if (!canvas) return; on = v; doc.body.classList.toggle('wo-real', v); store.set(KEY, v); if (!v) { putDown(); closeSupplies(); doc.body.classList.remove('wo-night'); } else { layoutDrawer(); applyNight(); clearInterval(tickT); tickT = setInterval(tick, 300); tick(); setTimeout(() => say('Realistic mode: open the drawer at the bottom for your utensils'), 400); }
        if (!v) clearInterval(tickT);
        const b = doc.getElementById('wo-real-toggle'); if (b) b.lastChild.textContent = v ? 'Exit desk' : 'Realistic';
    }
    function init() {
        if (doc.getElementById('wo-real-toggle')) return;
        const b = el('button', null, '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><rect x="3" y="10" width="18" height="4" rx="1"/><path d="M5 14v6M19 14v6M8 10V6h8v4"/></svg><span>Realistic</span>', doc.body); b.id = 'wo-real-toggle'; b.type = 'button'; b.title = 'Realistic mode: write on an office desk (Alt+R)';
        const sb2 = el('button', null, 'Supply Room', doc.body); sb2.id = 'wo-supply-toggle'; sb2.type = 'button'; sb2.addEventListener('click', () => supplyRoom());
        b.addEventListener('click', () => setMode(!on));
        doc.addEventListener('keydown', (e) => { if (e.altKey && e.key.toLowerCase() === 'r' && !e.ctrlKey && !e.metaKey) { e.preventDefault(); setMode(!on); } });
        if (store.get(KEY, false)) setMode(true);
    }
    window.WriteoutRealistic = { toggle: () => setMode(!on), set: setMode, isOn: () => on, supplyRoom: () => { if (!on) setMode(true); supplyRoom(); } };
    if (doc.readyState === 'loading') doc.addEventListener('DOMContentLoaded', init); else init();
})();
