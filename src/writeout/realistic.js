/* Writeout, realistic mode (Unlicense / CC0). The document lies on a wooden desk, the utensils wait in a drawer, and you use them with the mouse:
   drag one out of the drawer and drop it on the desk, or click it to pick it up, then drag across the text. Highlighters, a red pen, a pencil and a marker
   wrap the words in the same <mark> elements Writeout's own Annotator makes, so everything saves and exports as normal Keydown (#Y#words##, #R#words#_ ...).
   The eraser takes marks off again. Around the desk: sticky notes, a stapler, a coffee mug that leaves rings, a lamp for night time, a clock, a plant and a calendar. */
(function () {
    'use strict';
    const doc = document, KEY = 'wo-realistic', POSK = 'wo-real-pos', NOTEK = 'wo-real-notes', EXTRA = 'wo-real-extra';
    const store = { get(k, d) { try { const v = localStorage.getItem(k); return v == null ? d : JSON.parse(v); } catch (e) { return d; } }, set(k, v) { try { localStorage.setItem(k, JSON.stringify(v)); } catch (e) { /* no storage */ } } };
    let canvas = null, layer = null, drawer = null, tray = null, hint = null, on = false, equipped = null, drag = null, use = null, undo = [], ours = false, tickT = 0;
    const pos = store.get(POSK, {}), extra = store.get(EXTRA, { staple: false, night: false });
    // ---------- the utensils (horizontal drawings: the tip is at the left, the middle of the left edge) ----------
    const hlSvg = (c) => '<svg width="104" height="22" viewBox="0 0 104 22"><polygon points="0,7 24,3 24,19 0,15" fill="' + c + '"/><rect x="24" y="2" width="52" height="18" rx="3" fill="#f4f4f1" stroke="rgba(0,0,0,.28)"/><rect x="34" y="2" width="30" height="18" fill="' + c + '" opacity=".92"/><rect x="76" y="0" width="28" height="22" rx="5" fill="' + c + '"/><rect x="82" y="3" width="3" height="16" rx="1" fill="rgba(255,255,255,.4)"/></svg>';
    const penSvg = (c) => '<svg width="104" height="14" viewBox="0 0 104 14"><polygon points="0,7 18,4 18,10" fill="#d9d9d9"/><polygon points="0,7 6,5.7 6,8.3" fill="' + c + '"/><rect x="18" y="2" width="62" height="10" rx="4" fill="#2b2f36"/><rect x="40" y="2" width="8" height="10" fill="' + c + '"/><rect x="80" y="4" width="22" height="6" rx="3" fill="#b9bec6"/></svg>';
    const pencilSvg = '<svg width="110" height="14" viewBox="0 0 110 14"><polygon points="0,7 20,2 20,12" fill="#f0c98a"/><polygon points="0,7 6,5 6,9" fill="#444"/><rect x="20" y="1" width="62" height="12" fill="#f3c93c"/><rect x="20" y="4" width="62" height="2" fill="rgba(0,0,0,.18)"/><rect x="82" y="0" width="12" height="14" fill="#b8bec6"/><rect x="94" y="1" width="14" height="12" rx="4" fill="#f29aa8"/></svg>';
    const markerSvg = (c) => '<svg width="100" height="28" viewBox="0 0 100 28"><polygon points="0,10 22,5 22,23 0,18" fill="' + c + '"/><rect x="22" y="3" width="56" height="22" rx="4" fill="#f4f4f1" stroke="rgba(0,0,0,.28)"/><rect x="32" y="3" width="28" height="22" fill="' + c + '" opacity=".9"/><rect x="78" y="1" width="22" height="26" rx="6" fill="' + c + '"/></svg>';
    const eraserSvg = '<svg width="64" height="32" viewBox="0 0 64 32"><rect x="0" y="4" width="64" height="24" rx="5" fill="#f4a3b4"/><rect x="26" y="4" width="38" height="24" rx="5" fill="#3b6fd1"/><rect x="26" y="4" width="8" height="24" fill="#2a56ac"/><rect x="40" y="10" width="18" height="3" rx="1.5" fill="rgba(255,255,255,.7)"/></svg>';
    const padSvg = '<svg width="58" height="58" viewBox="0 0 58 58"><rect x="3" y="5" width="52" height="50" fill="#e0c94a"/><rect x="1" y="2" width="52" height="50" fill="#ffe66d" stroke="rgba(0,0,0,.2)"/><rect x="1" y="2" width="52" height="9" fill="rgba(0,0,0,.07)"/><path d="M10 24h34M10 32h26M10 40h30" stroke="rgba(120,90,0,.35)" stroke-width="2"/></svg>';
    const staplerSvg = '<svg width="96" height="44" viewBox="0 0 96 44"><path d="M4 28h88v10c0 3-2 5-5 5H9c-3 0-5-2-5-5z" fill="#2c3139"/><path d="M8 28V14c0-5 4-9 9-9h66c6 0 10 4 10 9v5L8 28z" fill="#c33a35"/><path d="M16 9h66" stroke="rgba(255,255,255,.45)" stroke-width="3" stroke-linecap="round"/><rect x="6" y="38" width="12" height="4" fill="#111"/></svg>';
    const mugSvg = '<svg width="64" height="60" viewBox="0 0 64 60"><path d="M46 18c14-2 14 22 0 22" fill="none" stroke="#e8e2d6" stroke-width="7" stroke-linecap="round"/><path d="M6 12h42v32c0 8-6 13-14 13H20C12 57 6 52 6 44z" fill="#f4efe4" stroke="rgba(0,0,0,.2)"/><ellipse cx="27" cy="13" rx="21" ry="5" fill="#5a3416"/><path d="M12 22v26" stroke="rgba(255,255,255,.7)" stroke-width="4" stroke-linecap="round"/></svg>';
    const ITEMS = [
        { id: 'hl-yellow', name: 'Yellow highlighter', kind: 'mark', cls: 'an-hl an-hl-yellow', sel: 'rgba(255,230,0,.6)', svg: hlSvg('#ffe600'), h: 22 },
        { id: 'hl-green', name: 'Green highlighter', kind: 'mark', cls: 'an-hl an-hl-green', sel: 'rgba(60,220,110,.55)', svg: hlSvg('#3ddc6e'), h: 22 },
        { id: 'hl-pink', name: 'Pink highlighter', kind: 'mark', cls: 'an-hl an-hl-pink', sel: 'rgba(255,100,190,.5)', svg: hlSvg('#ff5fb8'), h: 22 },
        { id: 'hl-cyan', name: 'Blue highlighter', kind: 'mark', cls: 'an-hl an-hl-cyan', sel: 'rgba(40,200,240,.5)', svg: hlSvg('#28c8f0'), h: 22 },
        { id: 'pen-red', name: 'Red pen (underlines)', kind: 'mark', cls: 'an-hl an-hl-red an-s-ul', sel: 'rgba(230,60,60,.28)', svg: penSvg('#e23b3b'), h: 14 },
        { id: 'pencil', name: 'Pencil', kind: 'mark', cls: 'an-hl an-hl-slate an-s-pc', sel: 'rgba(120,120,120,.28)', svg: pencilSvg, h: 14 },
        { id: 'marker', name: 'Fat marker', kind: 'mark', cls: 'an-hl an-hl-orange an-s-mk', sel: 'rgba(255,150,40,.5)', svg: markerSvg('#ff8a1f'), h: 28 },
        { id: 'eraser', name: 'Eraser', kind: 'erase', sel: 'rgba(255,120,150,.3)', svg: eraserSvg, h: 32 },
        { id: 'pad', name: 'Sticky notes', kind: 'pad', svg: padSvg, h: 58, still: true },
        { id: 'stapler', name: 'Stapler', kind: 'stapler', svg: staplerSvg, h: 44, still: true },
        { id: 'mug', name: 'Coffee mug', kind: 'mug', svg: mugSvg, h: 60, still: true },
    ];
    const byId = Object.fromEntries(ITEMS.map((i) => [i.id, i]));
    const el = (tag, cls, html, parent) => { const e = doc.createElement(tag); if (cls) e.className = cls; if (html != null) e.innerHTML = html; if (parent) parent.append(e); return e; };
    const say = (t, ms) => { if (!hint) return; hint.textContent = t; hint.classList.add('on'); clearTimeout(hint._t); hint._t = setTimeout(() => hint.classList.remove('on'), ms || 3200); };

    // ---------- building the desk ----------
    function build() {
        if (layer) return; canvas = doc.getElementById('wysiwyg-canvas'); if (!canvas) return;
        layer = el('div', null, null, doc.body); layer.id = 'wo-real-layer'; hint = el('div', null, '', doc.body); hint.id = 'wr-hint';
        el('div', null, '', doc.body).id = 'wr-night';
        drawer = el('div', null, '<div class="tray"></div><div class="front" title="Open or close the drawer"><span class="label">UTENSILS</span><span class="handle"></span></div>', layer); drawer.id = 'wr-drawer'; tray = drawer.querySelector('.tray');
        drawer.querySelector('.front').addEventListener('click', () => { drawer.classList.toggle('open'); if (drawer.classList.contains('open')) say('Drag a tool out onto the desk, or click it to pick it up and drag across the text'); });
        ITEMS.forEach((it, i) => { const node = el('div', 'wr-item', '<div class="rot" style="transform-origin:0 50%;transform:rotate(' + (it.still ? 0 : -18) + 'deg)">' + it.svg + '</div>', null); node.dataset.id = it.id; node.title = it.name; it.node = node; it.home = { x: 34 + (i % 6) * 118, y: 18 + Math.floor(i / 6) * 68 }; place(it); node.addEventListener('pointerdown', (e) => down(e, it)); });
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
        // saved sticky notes
        store.get(NOTEK, []).forEach(makeNote);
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
        const dr = drawer.getBoundingClientRect(), overDrawer = e.clientY > dr.top + 50 && e.clientX > dr.left && e.clientX < dr.right;
        if (overDrawer) { delete pos[it.id]; store.set(POSK, pos); place(it); }
        else { const r = n.getBoundingClientRect(); pos[it.id] = { x: Math.round(r.left), y: Math.round(r.top) }; store.set(POSK, pos); n.style.left = pos[it.id].x + 'px'; n.style.top = pos[it.id].y + 'px'; if (it.kind === 'mug' && overCanvas(e)) stain(e.clientX, e.clientY); }
    }
    const overCanvas = (e) => { const r = canvas.getBoundingClientRect(); return e.clientX >= r.left && e.clientX <= r.right && e.clientY >= r.top && e.clientY <= r.bottom; };
    function clicked(it, e) {
        if (it.kind === 'pad') { makeNote({ id: 'n' + Date.now(), x: Math.max(20, e.clientX + 40), y: Math.max(80, e.clientY - 200), text: '', r: Math.round(Math.random() * 8 - 4) }, true); store.set(NOTEK, notes()); return; }
        if (it.kind === 'stapler') { extra.staple = !extra.staple; store.set(EXTRA, extra); say(extra.staple ? 'Ka-chunk! Your pages are stapled' : 'Staple removed'); tick(); return; }
        if (it.kind === 'mug') { it.node.classList.remove('steam'); void it.node.offsetWidth; it.node.classList.add('steam'); say('Ahh, coffee! Drag the mug onto the paper to leave a ring'); return; }
        equip(it, e);
    }
    // ---------- holding a tool ----------
    function equip(it, e) { equipped = it; layer.append(it.node); it.node.classList.add('equipped'); it.node.style.position = 'fixed'; doc.body.classList.add('wo-tool'); doc.body.style.setProperty('--wo-sel', it.sel || 'rgba(255,230,0,.5)'); followHand(e); say(it.kind === 'erase' ? 'Drag across highlighted words, or click one, to erase it. Esc puts the eraser down' : 'Drag across the words to ' + (it.name.indexOf('pen') >= 0 ? 'underline' : 'mark') + ' them. Esc puts it down'); }
    function followHand(e) { const it = equipped; it.node.style.left = e.clientX - 3 + 'px'; it.node.style.top = e.clientY - it.h / 2 + 'px'; }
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
        const u = use; use = null; if (!u) return; const it = equipped, s = getSelection(); let range = null;
        if (s.rangeCount && !s.isCollapsed && canvas.contains(s.anchorNode)) range = s.getRangeAt(0).cloneRange();
        s.removeAllRanges();
        if (it.kind === 'erase') { snapshot(); let n = 0; if (range) n = erase(range); else { const t = doc.elementFromPoint(e.clientX, e.clientY), m = t && t.closest && t.closest('mark.an-hl'); if (m && canvas.contains(m)) { unwrap(m); n = 1; } } if (n) { fire(); say('Erased'); } else undo.pop(); return; }
        if (!range) return; snapshot(); const n = wrap(range, it.cls); if (n) fire(); else undo.pop();
    }
    function snapshot() { undo.push(canvas.innerHTML); if (undo.length > 30) undo.shift(); }
    function fire() { ours = true; try { canvas.dispatchEvent(new Event('input', { bubbles: true })); } finally { ours = false; } }
    function textNodes(range) { const root = range.commonAncestorContainer.nodeType === 1 ? range.commonAncestorContainer : range.commonAncestorContainer.parentNode, w = doc.createTreeWalker(root, NodeFilter.SHOW_TEXT), out = []; for (let n = w.nextNode(); n; n = w.nextNode()) if (range.intersectsNode(n) && n.nodeValue) out.push(n); return out; }
    function wrap(range, cls) {
        let count = 0;
        textNodes(range).forEach((tn) => {
            const blocked = tn.parentElement && tn.parentElement.closest('[contenteditable="false"], pre, code, .kdx');
            if (!tn.parentElement || (blocked && blocked !== canvas && canvas.contains(blocked))) return; // only things inside the page count
            let s = tn === range.startContainer ? range.startOffset : 0, e = tn === range.endContainer ? range.endOffset : tn.nodeValue.length; if (e <= s || !tn.nodeValue.slice(s, e).trim()) return;
            let t = tn; if (s > 0) t = tn.splitText(s); if (e - s < t.nodeValue.length) t.splitText(e - s);
            const m = doc.createElement('mark'); m.className = cls; t.parentNode.insertBefore(m, t); m.appendChild(t); count++;
        });
        canvas.normalize(); return count;
    }
    function unwrap(m) { const p = m.parentNode; while (m.firstChild) p.insertBefore(m.firstChild, m); p.removeChild(m); p.normalize(); }
    function erase(range) { let n = 0; Array.from(canvas.querySelectorAll('mark.an-hl')).forEach((m) => { if (range.intersectsNode(m)) { unwrap(m); n++; } }); return n; }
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
        if (!on || !layer) return; const sb = doc.querySelector('.canvas-scrollbox') || doc.body, sr = sb.getBoundingClientRect(), cr = canvas.getBoundingClientRect(), ml = cr.left - sr.left, mr = sr.right - cr.right;
        const put = (id, x, y, show) => { const n = doc.getElementById(id); if (!n) return; n.style.display = show ? '' : 'none'; n.style.left = x + 'px'; n.style.top = y + 'px'; };
        put('wr-clock', sr.left + (ml - 84) / 2, sr.top + 60, ml > 130); put('wr-plant', sr.left + (ml - 90) / 2, sr.bottom - 215, ml > 130);
        put('wr-lamp', cr.right + (mr - 92) / 2, sr.top + 50, mr > 130); put('wr-cal', cr.right + (mr - 76) / 2, sr.top + 230, mr > 130);
        const lamp = doc.getElementById('wr-lamp'); if (lamp) { const x = cr.right + mr / 2 + 20; doc.body.style.setProperty('--lx', Math.round(x / innerWidth * 100) + '%'); }
        const now = new Date(), hh = doc.getElementById('wr-hh'); if (hh) { doc.getElementById('wr-hh').setAttribute('transform', 'rotate(' + ((now.getHours() % 12) * 30 + now.getMinutes() / 2) + ' 42 42)'); doc.getElementById('wr-mh').setAttribute('transform', 'rotate(' + (now.getMinutes() * 6 + now.getSeconds() / 10) + ' 42 42)'); doc.getElementById('wr-sh').setAttribute('transform', 'rotate(' + now.getSeconds() * 6 + ' 42 42)'); }
        // staple and paper clip on the page
        let st = doc.getElementById('wr-staple'); if (extra.staple) { if (!st) { st = el('div', 'wr-staple', '', layer); st.id = 'wr-staple'; st.style.animation = 'wrStaple .35s ease'; } st.style.left = cr.left + 16 + 'px'; st.style.top = cr.top + 18 + 'px'; } else if (st) st.remove();
        let cl = doc.getElementById('wr-clip'); if (!cl) { cl = el('div', 'wr-clip', '<svg viewBox="0 0 22 60" width="22" height="60" fill="none" stroke="#b9c0c8" stroke-width="2.6" stroke-linecap="round"><path d="M6 40V12a5 5 0 0 1 10 0v36a8 8 0 0 1-16 0V16"/></svg>', layer); cl.id = 'wr-clip'; } cl.style.left = cr.right - 70 + 'px'; cl.style.top = cr.top - 8 + 'px';
    }
    function setMode(v) {
        v = !!v; if (v) build(); if (!canvas) return; on = v; doc.body.classList.toggle('wo-real', v); store.set(KEY, v); if (!v) { putDown(); doc.body.classList.remove('wo-night'); } else { applyNight(); clearInterval(tickT); tickT = setInterval(tick, 300); tick(); setTimeout(() => say('Realistic mode: open the drawer at the bottom for your utensils'), 400); }
        if (!v) clearInterval(tickT);
        const b = doc.getElementById('wo-real-toggle'); if (b) b.lastChild.textContent = v ? 'Exit desk' : 'Realistic';
    }
    function init() {
        if (doc.getElementById('wo-real-toggle')) return;
        const b = el('button', null, '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><rect x="3" y="10" width="18" height="4" rx="1"/><path d="M5 14v6M19 14v6M8 10V6h8v4"/></svg><span>Realistic</span>', doc.body); b.id = 'wo-real-toggle'; b.type = 'button'; b.title = 'Realistic mode: write on an office desk (Alt+R)';
        b.addEventListener('click', () => setMode(!on));
        doc.addEventListener('keydown', (e) => { if (e.altKey && e.key.toLowerCase() === 'r' && !e.ctrlKey && !e.metaKey) { e.preventDefault(); setMode(!on); } });
        if (store.get(KEY, false)) setMode(true);
    }
    window.WriteoutRealistic = { toggle: () => setMode(!on), set: setMode, isOn: () => on, wrap, unwrap };
    if (doc.readyState === 'loading') doc.addEventListener('DOMContentLoaded', init); else init();
})();
