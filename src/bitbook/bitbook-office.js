/* =====================================================================
   Bitbook's OneNote layout! A purple ribbon (Home with a Tags gallery,
   Insert, Skills, View), a page list, a OneNote-style page header with
   the note's title and date, page colors and rule lines, on top of
   Bitbook's own editor. Bitbook Classic stays one click away in Settings!
   Loaded after app.js, settings.js and office-shell.js!
   ===================================================================== */
(function () {
    'use strict';
    if (!window.OfficeShell || typeof canvas === 'undefined' || !canvas) return;
    const OS = window.OfficeShell;
    const ed = canvas;

    const PREF_KEY = 'bitbook_onenote_prefs';
    const PAGE_KEY = 'bitbook_onenote_pages';
    const prefs = Object.assign({ nav: true, pane: false, zoom: 1, full: false, lines: 'none', color: '', pages: true, margins: 'normal', numbers: true }, (function () {
        try { return JSON.parse(localStorage.getItem(PREF_KEY) || '{}') || {}; } catch (e) { return {}; }
    })());
    // the paper pages are on from the start, like Writeout (until someone turns them off on purpose)
    if (!prefs.pagesChosen) prefs.pages = true;
    prefs.pane = false; // the Format sidebar is gone from this layout (Protect and Note Info still open their own panel)
    // Per-note page looks + created dates (layout-only, never inside the note text)!
    let pageInfo = (function () { try { return JSON.parse(localStorage.getItem(PAGE_KEY) || '{}') || {}; } catch (e) { return {}; } })();
    function savePrefs() { try { localStorage.setItem(PREF_KEY, JSON.stringify(prefs)); } catch (e) {} }
    function savePages() { try { localStorage.setItem(PAGE_KEY, JSON.stringify(pageInfo)); } catch (e) {} }
    // --- Keydown: Un-format shows every tag as plain text, so formatting mistakes are easy to spot;
    // Re-format formats the whole page again and checks it for tags that could not be formatted! ---
    function kdCanvas() { return document.getElementById('wysiwyg-canvas'); }
    function kdAfterChange() {
        try { if (typeof kdHydrateInteractions === 'function') kdHydrateInteractions(); } catch (e) {}
        try { if (typeof autoSaveCanvasContent === 'function') autoSaveCanvasContent(); } catch (e) {}
        try { if (typeof kdRenderOutline === 'function') kdRenderOutline(); } catch (e) {}
    }
    function unformatDoc() {
        if (!window.kdDoc || !kdCanvas()) return;
        const n = kdDoc.unformat(kdCanvas());
        kdAfterChange();
        OS.toast(n ? 'Un-formatted ' + n + ' piece' + (n === 1 ? '' : 's') + '! Fix any mistakes, then press Re-format!' : 'There is no Keydown formatting on this page!');
    }
    function reformatDoc() {
        if (!window.kdDoc || !kdCanvas()) return;
        const r = kdDoc.reformat(kdCanvas());
        kdAfterChange();
        if (!r.problems.length) { OS.toast('Formatted the whole page, and every Keydown tag checks out!'); return; }
        OS.dialog('Keydown check', '<p class="os-dlg-text">' + r.problems.length + ' tag' + (r.problems.length === 1 ? ' could' : 's could') + ' not be formatted! They are underlined in red on the page. A closing tag may be missing or mistyped:</p><ul class="os-dlg-text" style="max-height:260px;overflow:auto;margin:0;padding-left:20px">' +
            r.problems.slice(0, 50).map(function (p) { return '<li><code>' + OS.esc(p.tag) + '</code> in “' + OS.esc(p.line) + '”</li>'; }).join('') + '</ul>', [{ label: 'Got it!', primary: true, value: true }]);
    }
    function office() { return document.body.classList.contains('os-office'); }
    function save() { try { if (typeof autoSaveCanvasContent === 'function') autoSaveCanvasContent(); } catch (e) {} }
    function tab() { try { return kdActiveTab(); } catch (e) { return null; } }
    function info(t) {
        t = t || tab();
        if (!t) return {};
        if (!pageInfo[t.id]) { pageInfo[t.id] = { created: new Date().toISOString() }; savePages(); }
        return pageInfo[t.id];
    }

    /* ---------- Selection helpers ---------- */
    function selNode() {
        const s = window.getSelection();
        if (!s || !s.rangeCount || !ed.contains(s.anchorNode)) return null;
        const n = s.anchorNode;
        return n.nodeType === 3 ? n.parentElement : n;
    }
    function selComputed() { return getComputedStyle(selNode() || ed); }
    function inTag(sel) {
        const n = selNode();
        return !!(n && n !== ed && n.closest && n.closest(sel) && ed.contains(n.closest(sel)));
    }
    function topBlock() {
        let n = selNode();
        if (!n || n === ed) return null;
        while (n && n.parentElement !== ed) n = n.parentElement;
        return n;
    }
    function hasSelection() {
        const s = window.getSelection();
        return !!(s && s.rangeCount && !s.isCollapsed && ed.contains(s.anchorNode));
    }
    function fmt(cmd) { if (typeof applyTextFormatting === 'function') applyTextFormatting(cmd); }

    /* ---------- Text actions (shared with Writeout's Word layout!) ---------- */
    const FONTS = (function () {
        const sel = document.querySelector('#format-text-controls [data-edit-action="fontName"]');
        const list = sel ? [].map.call(sel.options, function (o) { return o.value; }) : [];
        return list.length ? list : ['JetBrains Mono', 'Roboto', 'Space Grotesk', 'Comic Neue'];
    })();
    function currentFont() {
        const fam = selComputed().fontFamily.replace(/['"]+/g, '').toLowerCase();
        return FONTS.find(function (f) { return fam.indexOf(f.toLowerCase()) === 0; }) || FONTS.find(function (f) { return fam.indexOf(f.toLowerCase()) !== -1; }) || null;
    }
    function setFont(f) {
        try { document.execCommand('fontName', false, f); } catch (e) {}
        save();
    }
    function currentSize() { return Math.round(parseFloat(selComputed().fontSize)); }
    function setSize(px) { if (typeof fmtApplySizePx === 'function') fmtApplySizePx(px); save(); }
    function bumpSize(d) {
        const steps = [8, 9, 10, 11, 12, 14, 16, 18, 20, 24, 28, 32, 36, 48, 60, 72, 96];
        const cur = currentSize() || 16;
        let next = d > 0 ? steps.find(function (s) { return s > cur; }) : steps.slice().reverse().find(function (s) { return s < cur; });
        if (!next) next = d > 0 ? cur + 8 : Math.max(6, cur - 2);
        setSize(next);
    }
    function currentWeight() {
        const w0 = selComputed().fontWeight;
        const w = w0 === 'bold' ? 700 : w0 === 'normal' ? 400 : parseInt(w0, 10);
        return String(Math.min(900, Math.max(300, Math.round(w / 100) * 100)));
    }
    let lastColor = '#9333ea';
    const COLORS = ['#000000', '#334155', '#64748b', '#ffffff', '#dc2626', '#ea580c', '#d97706', '#ca8a04', '#16a34a', '#059669', '#0891b2', '#0284c7', '#2563eb', '#7c3aed', '#9333ea', '#db2777'];
    function applyColor(c) { lastColor = c; try { document.execCommand('foreColor', false, c); } catch (e) {} save(); }
    function moreColors() {
        const inp = document.createElement('input');
        inp.type = 'color';
        inp.value = lastColor;
        inp.style.cssText = 'position:fixed;left:-40px;top:0;opacity:0';
        document.body.appendChild(inp);
        inp.addEventListener('change', function () { OS.restoreSelection(); applyColor(inp.value); inp.remove(); });
        inp.addEventListener('blur', function () { setTimeout(function () { inp.remove(); }, 400); });
        inp.click();
    }
    function colorMenu() {
        return [{ header: 'Font Color' }, { swatches: COLORS.map(function (c) { return { color: c, title: c, run: function () { applyColor(c); } }; }) }, { sep: true },
            { label: 'Automatic (inherit)', icon: 'reset', run: function () { if (typeof fmtResetColor === 'function') fmtResetColor('foreColor'); save(); } },
            { label: 'More Colors…', icon: 'palette', run: moreColors }];
    }
    function swatchMenu(title, list, applyFn, swCls) {
        return [{ header: title }, { cols: 5, cls: 'bb-sw-grid', swatches: list.map(function (s) { return { cls: swCls + ' ' + s.cls, html: 'Aa', title: s.label, run: function () { applyFn(s.cls); save(); } }; }) }];
    }
    /* ---------- Gel Chips: the Bubble Chip's cousins. An icon grid of the styles; pick one to see its color variants
       (live previews), pick a color to apply it just like Gel Orbs and Gel Bubbles do! ---------- */
    const CHIP_SVG = function (inner) { return '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" width="26" height="26" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">' + inner + '</svg>'; };
    const CHIP_FAMILIES = [
        { id: 'pill', name: 'Gloss Pill', icon: CHIP_SVG('<rect x="2.5" y="7.5" width="19" height="9" rx="4.5"/><path d="M7 10.8h6" stroke-width="2"/>') },
        { id: 'flag', name: 'Gel Flag', icon: CHIP_SVG('<path d="M3 6.5h18l-3.2 5.5 3.2 5.5H3z"/><path d="M6.5 10h6" stroke-width="2"/>') },
        { id: 'tab', name: 'Gel Tab', icon: CHIP_SVG('<path d="M3 18.5v-9a3.5 3.5 0 0 1 3.5-3.5h11A3.5 3.5 0 0 1 21 9.5v9z"/><path d="M7 10h6" stroke-width="2"/>') },
        { id: 'drop', name: 'Gel Drop', icon: CHIP_SVG('<rect x="3" y="6" width="18" height="12" rx="5"/><ellipse cx="16.8" cy="14.6" rx="2" ry="1" stroke-width="1.5"/>') },
        { id: 'split', name: 'Gel Split', icon: CHIP_SVG('<rect x="3" y="4.5" width="15" height="11" rx="3"/><path d="M6.5 19.5H21V9"/>') },
        { id: 'lens', name: 'Gel Lens', icon: CHIP_SVG('<rect x="3" y="6" width="18" height="12" rx="6"/><path d="M10 8L7.5 16M14.5 8L12 16" stroke-width="1.5"/>') },
        { id: 'speech', name: 'Speech Bubble', icon: CHIP_SVG('<path d="M5.5 4.5h13a2.5 2.5 0 0 1 2.5 2.5v6.5a2.5 2.5 0 0 1-2.5 2.5H11l-4.5 4v-4h-1A2.5 2.5 0 0 1 3 13.5V7a2.5 2.5 0 0 1 2.5-2.5z"/>') },
        { id: 'logo', name: 'Logo Chip', icon: CHIP_SVG('<rect x="4" y="4" width="16" height="16" rx="5"/><path d="M8.2 9.5A4.2 4.2 0 0 1 12 7.4" stroke-width="2"/>') },
        { id: 'aero', name: 'Aero Chip', icon: CHIP_SVG('<rect x="2.5" y="7" width="19" height="10" rx="5"/><path d="M5.5 10.5h13" stroke-width="1.4" opacity=".7"/>') },
        { id: 'pop', name: 'Gel Pop', icon: CHIP_SVG('<rect x="2.5" y="7" width="19" height="10" rx="5"/><circle cx="7" cy="10.5" r="1.3"/><circle cx="16.5" cy="14" r="1"/>') },
        { id: 'keyline', name: 'Gel Keyline', icon: CHIP_SVG('<rect x="3" y="6.5" width="18" height="11" rx="2.5"/><rect x="5.2" y="8.7" width="13.6" height="6.6" rx="1.2" stroke-width="1.2"/>') },
        { id: 'leaf', name: 'Gel Leaf', icon: CHIP_SVG('<path d="M3 17.5V10a4 4 0 0 1 4-4h12.5v8a4 4 0 0 1-4 4z"/><path d="M6.5 14.5l5-4" stroke-width="1.4"/>') },
        { id: 'sachet', name: 'Gel Sachet', icon: CHIP_SVG('<rect x="2.5" y="6.5" width="19" height="11" rx="3.5"/><path d="M6 10.5h12" stroke-width="1.4" opacity=".7"/>') },
        { id: 'marble', name: 'Gel Marble', icon: CHIP_SVG('<rect x="2.5" y="7" width="19" height="10" rx="5"/><ellipse cx="12" cy="12" rx="5.5" ry="2" stroke-width="1.3"/>') },
        { id: 'sorbet', name: 'Gel Sorbet', icon: CHIP_SVG('<rect x="3" y="6" width="18" height="12" rx="3.5"/><path d="M5 15.5h14" stroke-width="1.3" opacity=".6"/>') },
        { id: 'aurora', name: 'Gel Aurora', icon: CHIP_SVG('<rect x="3" y="6" width="18" height="12" rx="3.5"/><path d="M5 16l5-6 4 3 5-5" stroke-width="1.4"/>') },
        { id: 'sweep', name: 'Gel Sweep', icon: CHIP_SVG('<rect x="3" y="6" width="18" height="12" rx="3.5"/><path d="M3 9v6" stroke-width="3.2"/>') },
        { id: 'stripey', name: 'Gel Stripey', icon: CHIP_SVG('<rect x="3" y="6" width="18" height="12" rx="3.5"/><path d="M8 18l5-12M13 18l5-12" stroke-width="1.3"/>') },
        { id: 'dotty', name: 'Gel Dotty', icon: CHIP_SVG('<rect x="3" y="6" width="18" height="12" rx="3.5"/><circle cx="8" cy="10" r=".9"/><circle cx="12" cy="14" r=".9"/><circle cx="16" cy="10" r=".9"/>') },
        { id: 'cushion', name: 'Gel Cushion', icon: CHIP_SVG('<rect x="2.5" y="5.5" width="19" height="13" rx="4.5"/><rect x="5" y="8" width="14" height="8" rx="2.5" stroke-width="1.2"/>') }
    ];
    const CHIP_COLORS = [['red', 'Red'], ['orange', 'Orange'], ['gold', 'Gold'], ['yellow', 'Yellow'], ['lime', 'Lime'], ['green', 'Green'], ['turquoise', 'Turquoise'], ['teal', 'Teal'], ['cyan', 'Cyan'], ['blue', 'Blue'], ['purple', 'Purple'], ['pink', 'Pink'], ['white', 'White'], ['fog', 'Fog'], ['slate', 'Slate'], ['black', 'Black']];
    OS.icons.chips = '<rect x="2" y="3" width="13" height="8" rx="4"/><path d="M6 11v3.2l3.2-3.2"/><rect x="9" y="13.5" width="13" height="7" rx="3.5"/>';
    function chipsMenu() {
        const wrap = document.createElement('div');
        wrap.className = 'bb-chipmenu';
        // (keeps the text selection in the note while you click around in the menu)
        wrap.addEventListener('mousedown', function (e) { e.preventDefault(); });
        function head(text, back) {
            const h = document.createElement('div');
            h.className = 'bb-chipmenu-head';
            if (back) {
                const b = document.createElement('button');
                b.type = 'button';
                b.className = 'bb-chipmenu-back';
                b.textContent = '‹ Styles';
                b.addEventListener('click', function (e) { e.stopPropagation(); showFamilies(); });
                h.appendChild(b);
            }
            const t = document.createElement('span');
            t.textContent = text;
            h.appendChild(t);
            wrap.appendChild(h);
        }
        function showFamilies() {
            wrap.innerHTML = '';
            head('Gel Chips');
            const grid = document.createElement('div');
            grid.className = 'bb-chip-fams';
            CHIP_FAMILIES.forEach(function (f) {
                const b = document.createElement('button');
                b.type = 'button';
                b.className = 'bb-chip-fam';
                b.title = f.name;
                b.innerHTML = f.icon + '<span>' + f.name + '</span>';
                b.addEventListener('click', function (e) { e.stopPropagation(); showColors(f); }); // (the button is replaced during the click, so the shell must not see it as a click outside the menu)
                grid.appendChild(b);
            });
            wrap.appendChild(grid);
        }
        function showColors(f) {
            wrap.innerHTML = '';
            head(f.name, true);
            const grid = document.createElement('div');
            grid.className = 'bb-chip-cols';
            CHIP_COLORS.forEach(function (c) {
                const cls = 'gel-' + f.id + '-chip gel-' + f.id + '-' + c[0];
                const b = document.createElement('button');
                b.type = 'button';
                b.className = 'bb-chip-col';
                b.title = f.name + ' ' + c[1];
                // the real chip, so you see exactly what you get
                const chip = document.createElement('span');
                chip.className = cls;
                chip.textContent = 'Aa';
                chip.style.margin = '0';
                b.appendChild(chip);
                const nm = document.createElement('small');
                nm.textContent = c[1];
                b.appendChild(nm);
                b.addEventListener('click', function () {
                    OS.closeMenu();
                    if (typeof fmtApplyAqua === 'function') fmtApplyAqua(cls);
                    save();
                });
                grid.appendChild(b);
            });
            wrap.appendChild(grid);
        }
        showFamilies();
        return [{ node: wrap }];
    }
    function setBlock(kind) {
        const map = { p: 'div', h1: 'h1', h2: 'h2', h3: 'h3', quote: 'blockquote', code: 'pre' };
        let blk = topBlock();
        if (blk && kind !== 'p' && blk.tagName === map[kind].toUpperCase()) kind = 'p';
        // Every line is its own box now, so the box itself changes tag (not a nested element)!
        if (window.KdBlockEditor && window.KdBlockEditor.setBlock(map[kind], { h1: 'header-1', h2: 'header-2', h3: 'header-3', quote: 'blockquote-list' }[kind])) {
            save();
            try { if (typeof kdRenderOutline === 'function') kdRenderOutline(); } catch (e) {}
            return;
        }
        try { document.execCommand('formatBlock', false, '<' + map[kind] + '>'); } catch (e) {}
        blk = topBlock();
        if (blk) {
            const cls = { h1: 'header-1', h2: 'header-2', h3: 'header-3', quote: 'blockquote-list' }[kind];
            blk.removeAttribute('class');
            if (cls) blk.className = cls;
        }
        save();
        try { kdRenderOutline(); } catch (e) {}
    }
    function blockKind() {
        const b = topBlock();
        if (!b) return 'p';
        return { H1: 'h1', H2: 'h2', H3: 'h3', BLOCKQUOTE: 'quote', PRE: 'code' }[b.tagName] || 'p';
    }
    function list(ordered) {
        if (window.KdBlockEditor && window.KdBlockEditor.toggleList(ordered)) { save(); return; }
        try { document.execCommand(ordered ? 'insertOrderedList' : 'insertUnorderedList'); } catch (e) {}
        const n = selNode();
        const l = n && n.closest && n.closest('ul, ol');
        if (l && ed.contains(l) && l.tagName === 'UL') l.classList.add('bulleted-list');
        save();
    }
    function align(a) { if (typeof fmtAlignBlocks === 'function') fmtAlignBlocks(a); }
    function currentAlign() { const t = selComputed().textAlign; return t === 'start' ? 'left' : t === 'end' ? 'right' : t; }
    function inlineCode() {
        if (!hasSelection()) { OS.toast('Select some text to turn into code!'); return; }
        const s = window.getSelection();
        const r = s.getRangeAt(0);
        const code = document.createElement('code');
        code.appendChild(r.extractContents());
        r.insertNode(code);
        const nr = document.createRange();
        nr.selectNodeContents(code);
        s.removeAllRanges();
        s.addRange(nr);
        save();
    }
    async function paste() {
        try {
            const t = await navigator.clipboard.readText();
            OS.restoreSelection();
            document.execCommand('insertText', false, t);
            save();
        } catch (e) { OS.toast('Press ⌘V (Ctrl+V) to paste: the browser blocks the Paste button here!'); }
    }
    async function insertLink() {
        const s = window.getSelection();
        const text = hasSelection() ? s.toString() : '';
        const range = s && s.rangeCount && ed.contains(s.anchorNode) ? s.getRangeAt(0).cloneRange() : null;
        let url = await OS.prompt('Insert Link', 'Address (URL)', 'https://', 'Insert');
        if (!url || url === 'https://') return;
        if (!/^(https?:|mailto:)/i.test(url)) url = 'https://' + url;
        ed.focus();
        if (range) { s.removeAllRanges(); s.addRange(range); }
        const a = document.createElement('a');
        a.href = url;
        a.target = '_blank';
        a.textContent = text || url;
        if (text && range) { range.deleteContents(); range.insertNode(a); save(); }
        else if (typeof fmtInsertNodeAtCaret === 'function') fmtInsertNodeAtCaret(a);
    }
    function insertKind(k) { if (typeof runInsertKind === 'function') runInsertKind(k); }
    function tagKind(k) { const it = document.querySelector('#tags-menu-popup [data-tag="' + k + '"]'); if (it) it.click(); }
    function skill(k) { const it = document.querySelector('#skills-menu-popup [data-skill="' + k + '"]'); if (it) it.click(); else OS.toast('That skill is not available here!'); }
    function newNote() { const b = document.getElementById('tabs-add-btn'); if (b) b.click(); setTimeout(function () { info(); renderHead(); focusTitle(); }, 30); }
    function focusTitle() { if (office()) ed.focus(); }

    /* ---------- Find ---------- */
    function textNodes() {
        const out = [];
        const w = document.createTreeWalker(ed, NodeFilter.SHOW_TEXT);
        let n;
        while ((n = w.nextNode())) out.push(n);
        return out;
    }
    function findDialog(withReplace) {
        const box = document.createElement('div');
        box.innerHTML = '<label class="os-field"><span>Find what</span><input class="os-dlg-input" id="bb-find-q" spellcheck="false"></label>' +
            '<label class="os-field"' + (withReplace ? '' : ' style="display:none"') + '><span>Replace with</span><input class="os-dlg-input" id="bb-find-r" spellcheck="false"></label>' +
            '<p class="os-dlg-text" id="bb-find-msg" style="color:var(--os-dim);font-size:12px">Type a word, then Find Next!</p>';
        let lastNode = null, lastEnd = 0;
        const msg = function (t) { box.querySelector('#bb-find-msg').textContent = t; };
        const findNext = function () {
            const q = box.querySelector('#bb-find-q').value.toLowerCase();
            if (!q) { msg('Type something to find first!'); return; }
            const nodes = textNodes();
            let start = lastNode ? Math.max(0, nodes.indexOf(lastNode)) : 0;
            for (let pass = 0; pass < 2; pass++) {
                for (let i = pass === 0 ? start : 0; i < nodes.length; i++) {
                    const from = (pass === 0 && nodes[i] === lastNode) ? lastEnd : 0;
                    const at = nodes[i].nodeValue.toLowerCase().indexOf(q, from);
                    if (at !== -1) {
                        lastNode = nodes[i];
                        lastEnd = at + q.length;
                        const r = document.createRange();
                        r.setStart(nodes[i], at);
                        r.setEnd(nodes[i], at + q.length);
                        const s = window.getSelection();
                        s.removeAllRanges();
                        s.addRange(r);
                        if (nodes[i].parentElement) nodes[i].parentElement.scrollIntoView({ block: 'center', behavior: 'smooth' });
                        msg('Found it! Press Find Next for the next one!');
                        return;
                    }
                }
                lastNode = null; lastEnd = 0;
            }
            msg('No matches!');
        };
        const replaceAll = function () {
            const q = box.querySelector('#bb-find-q').value;
            const rep = box.querySelector('#bb-find-r').value;
            if (!q) { msg('Type something to find first!'); return; }
            const re = new RegExp(q.replace(/[.*+?^${}()|[\]\\]/g, '\\$&'), 'gi');
            let count = 0;
            textNodes().forEach(function (n) { const nv = n.nodeValue.replace(re, function () { count++; return rep; }); if (nv !== n.nodeValue) n.nodeValue = nv; });
            save();
            msg(count ? 'Replaced ' + count + '!' : 'No matches!');
        };
        const btns = [{ label: 'Close', value: null }];
        if (withReplace) btns.push({ label: 'Replace All', keep: true, value: replaceAll });
        btns.push({ label: 'Find Next', primary: true, keep: true, value: findNext });
        OS.dialog(withReplace ? 'Find and Replace' : 'Find', box, btns);
    }

    /* ---------- Page look: colors + rule lines, per note! ---------- */
    const PAGE_COLORS = [['', 'No Color', '#ffffff'], ['#fff9db', 'Yellow', '#fff9db'], ['#e8f8e8', 'Green', '#e8f8e8'], ['#e3f2fd', 'Blue', '#e3f2fd'], ['#f3e8ff', 'Purple', '#f3e8ff'], ['#fde8f1', 'Pink', '#fde8f1'], ['#fff1e6', 'Peach', '#fff1e6'], ['#eef1f4', 'Gray', '#eef1f4']];
    const LINES = [['none', 'None'], ['rule', 'Rule Lines'], ['wide', 'Wide Rule Lines'], ['small', 'Small Grid'], ['large', 'Large Grid']];
    function pageLook() {
        const i = info();
        return { color: i.color != null ? i.color : prefs.color, lines: i.lines || prefs.lines };
    }
    function setPageLook(key, val) {
        const i = info();
        i[key] = val;
        savePages();
        applyPage();
    }
    function applyPage() {
        const look = pageLook();
        const scb = document.querySelector('.canvas-scrollbox');
        const lh = parseFloat(getComputedStyle(ed).lineHeight) || 27;
        const st = document.body.style;
        st.setProperty('--on-page', look.color || '#ffffff');
        st.setProperty('--on-lh', lh + 'px');
        const line = 'rgba(120, 140, 200, 0.35)';
        const L = {
            none: 'none',
            rule: 'repeating-linear-gradient(to bottom, transparent 0, transparent ' + (lh - 1) + 'px, ' + line + ' ' + (lh - 1) + 'px, ' + line + ' ' + lh + 'px)',
            wide: 'repeating-linear-gradient(to bottom, transparent 0, transparent ' + (lh * 2 - 1) + 'px, ' + line + ' ' + (lh * 2 - 1) + 'px, ' + line + ' ' + lh * 2 + 'px)',
            small: 'linear-gradient(' + line + ' 1px, transparent 1px), linear-gradient(90deg, ' + line + ' 1px, transparent 1px)',
            large: 'linear-gradient(' + line + ' 1px, transparent 1px), linear-gradient(90deg, ' + line + ' 1px, transparent 1px)'
        }[look.lines] || 'none';
        st.setProperty('--on-lines', L);
        st.setProperty('--on-lines-size', look.lines === 'small' ? '20px 20px' : look.lines === 'large' ? '44px 44px' : 'auto');
        document.body.classList.toggle('on-has-lines', look.lines !== 'none');
        if (scb) scb.classList.toggle('on-colored', !!look.color);
        OS.sync();
    }
    function pageColorMenu() {
        const cur = pageLook().color;
        return [{ header: 'Page Color' }].concat(PAGE_COLORS.map(function (c) {
            return { label: c[1], dot: c[2], checked: cur === c[0], run: function () { setPageLook('color', c[0]); } };
        }));
    }
    function linesMenu() {
        const cur = pageLook().lines;
        return [{ header: 'Rule Lines' }].concat(LINES.map(function (l) {
            return { label: l[1], icon: l[0] === 'none' ? 'x' : l[0].indexOf('grid') !== -1 || l[0] === 'small' || l[0] === 'large' ? 'grid' : 'lines', checked: cur === l[0], run: function () { setPageLook('lines', l[0]); } };
        })).concat([{ sep: true }, { label: 'Use this look for new pages', icon: 'check', run: function () { const lk = pageLook(); prefs.color = lk.color; prefs.lines = lk.lines; savePrefs(); OS.toast('New pages get this look!'); } }]);
    }

    /* ---------- The OneNote page header: title + date! ---------- */
    let head = null;
    function buildHead() {
        head = document.createElement('div');
        head.id = 'on-page-head';
        head.innerHTML = '<input id="on-title" spellcheck="true" placeholder="Untitled page" aria-label="Page title"><div id="on-date"></div>';
        const scb = ed.parentElement;
        scb.insertBefore(head, ed);
        const t = head.querySelector('#on-title');
        t.addEventListener('input', function () {
            const tb = tab();
            if (!tb) return;
            tb.name = t.value.substring(0, 60) || 'Untitled page';
            kdSaveTabs();
            clearTimeout(t._r);
            t._r = setTimeout(function () { kdRenderTabs(); OS.sync(); }, 150);
        });
        t.addEventListener('keydown', function (e) {
            if (e.key === 'Enter' || e.key === 'ArrowDown') {
                e.preventDefault();
                ed.focus();
                try { const r = document.createRange(); r.selectNodeContents(ed); r.collapse(true); const s = getSelection(); s.removeAllRanges(); s.addRange(r); } catch (err) {}
            }
        });
    }
    function renderHead() {
        if (!head) return;
        const tb = tab();
        const t = head.querySelector('#on-title');
        if (tb && document.activeElement !== t) t.value = tb.name || '';
        const d = new Date(info().created || Date.now());
        head.querySelector('#on-date').textContent = d.toLocaleDateString(undefined, { weekday: 'long', year: 'numeric', month: 'long', day: 'numeric' }) + '     ' + d.toLocaleTimeString(undefined, { hour: 'numeric', minute: '2-digit' });
        if (head._tabId !== (tb && tb.id)) {
            head._tabId = tb && tb.id;
            head.classList.remove('on-head-in');
            void head.offsetWidth;
            head.classList.add('on-head-in');
            applyPage();
        }
    }

    /* ---------- View ---------- */
    function setZoom(z) { prefs.zoom = Math.max(0.5, Math.min(2, Math.round(z * 100) / 100)); savePrefs(); applyView(); }
    function setFull(on) {
        prefs.full = !!on;
        savePrefs();
        applyView();
        if (on) OS.toast('Full Page View! Press Esc to bring everything back!');
    }
    function togglePane(group) {
        // the formatting part of the sidebar is gone; only Protect ('doc') and Note Info ('main') still open the panel
        if (group === 'doc' || group === 'main') {
            prefs.pane = !(prefs.pane && prefs.paneGroup === group);
            prefs.paneGroup = group;
            try { fmtSetGroup(group); } catch (e) {}
        } else prefs.pane = false;
        savePrefs();
        applyView();
    }
    function applyView() {
        const on = office();
        document.body.classList.toggle('bb-nav-off', !prefs.nav);
        document.body.classList.toggle('bb-pane-on', !!prefs.pane);
        document.body.classList.toggle('bb-full', on && !!prefs.full);
        const scb = document.querySelector('.canvas-scrollbox');
        if (scb) scb.style.zoom = on && prefs.zoom !== 1 && !printLayout() ? String(prefs.zoom) : '';
        document.body.classList.toggle('bb-preview', previewing);
        renderHead();
        applyPage();
        applyPagesView();
        OS.sync();
    }
    /* ---------- Pages (the same real pages and Print Layout as Writeout!) ----------
       A page is a page break (::pagebreak, Ctrl/Cmd+Enter); View > Pages shows the note as separate sheets, like Word's Print Layout. */
    const MARGINS = {
        normal: { label: 'Normal', hint: '1" all around', t: 96, b: 96, s: 96 },
        narrow: { label: 'Narrow', hint: '0.5" all around', t: 48, b: 48, s: 48 },
        moderate: { label: 'Moderate', hint: '1" top/bottom, 0.75" sides', t: 96, b: 96, s: 72 },
        wide: { label: 'Wide', hint: '1" top/bottom, 2" sides', t: 96, b: 96, s: 192 },
        bitbook: { label: 'Bitbook', hint: 'The snug OneNote padding', t: 30, b: 30, s: 48 }
    };
    let GAP = 28, printing = false, previewing = false;   // printing and Print Preview lay the pages edge to edge, at their real size
    function printLayout() { return printing || previewing; }
    let zoomer = null, pagebox = null, sheets = null, ruleStyle = null, pageCount = 1, sheetBg = '#ffffff';

    function pageDims() {
        let w = (typeof kdPageWidth === 'function' && kdPageWidth()) || 0;
        let h = (typeof kdPageHeight === 'function' && kdPageHeight()) || 1056;
        if (!w) {
            const land = typeof kdPageOrient !== 'undefined' && kdPageOrient === 'landscape';
            w = land ? 1056 : 816;
            h = land ? 816 : 1056;
        }
        return { w: w, h: h };
    }
    function pagesOn() { return office() && (prefs.pages || printLayout()) && !prefs.full; }

    function ensureWrap() {
        if (zoomer) return;
        const scb = ed.parentElement;
        zoomer = document.createElement('div');
        zoomer.id = 'bb-zoomer';
        pagebox = document.createElement('div');
        pagebox.id = 'bb-pagebox';
        sheets = document.createElement('div');
        sheets.id = 'bb-sheets';
        sheets.setAttribute('aria-hidden', 'true');
        scb.insertBefore(zoomer, head || ed);
        if (head) zoomer.appendChild(head);
        zoomer.appendChild(pagebox);
        pagebox.appendChild(sheets);
        pagebox.appendChild(ed);
        ruleStyle = document.createElement('style');
        ruleStyle.id = 'bb-page-rules';
        document.head.appendChild(ruleStyle);
    }
    // the sheets take the page color of the note 
    function captureSheetBg() {
        const had = document.body.classList.contains('bb-pages');
        if (had) document.body.classList.remove('bb-pages');
        const cs = getComputedStyle(ed);
        sheetBg = cs.backgroundImage && cs.backgroundImage !== 'none' ? cs.backgroundImage + ', ' + cs.backgroundColor : cs.backgroundColor;
        // (a page with no color of its own is white paper; the grey around the pages is the desk, never the paper)
        if (!sheetBg || sheetBg === 'rgba(0, 0, 0, 0)') sheetBg = '#ffffff';
        if (had) document.body.classList.add('bb-pages');
        if (zoomer) zoomer.style.setProperty('--bb-sheet-bg', sheetBg);
    }
    function applyPagesView() {
        ensureWrap();
        document.body.classList.toggle('bb-pages', pagesOn());
        document.body.classList.toggle('bb-numbers', !!prefs.numbers);
        const d = pageDims();
        const m = MARGINS[prefs.margins] || MARGINS.normal;
        const st = zoomer.style;
        st.setProperty('--bb-pw', d.w + 'px');
        st.setProperty('--bb-ph', d.h + 'px');
        st.setProperty('--bb-gap', GAP + 'px');
        st.setProperty('--bb-mt', m.t + 'px');
        st.setProperty('--bb-mb', m.b + 'px');
        st.setProperty('--bb-ms', m.s + 'px');
        st.setProperty('--bb-print-fs', getComputedStyle(ed).fontSize);
        captureSheetBg();
        paginate();
    }
    function paginate() {
        if (!ruleStyle) return;
        const sheet = ruleStyle.sheet;
        while (sheet.cssRules.length) sheet.deleteRule(0);
        if (!pagesOn()) {
            sheets.innerHTML = '';
            sheets._count = 0;
            zoomer.style.removeProperty('--bb-total-h');
            pageCount = Math.max(1, ed.querySelectorAll('.kd-pagebreak').length + 1);
            pageList();
            return;
        }
        // measure the text on its own: the last page count's height must not hold the note open (or pages could never go away)
        zoomer.style.removeProperty('--bb-total-h');
        const d = pageDims();
        const m = MARGINS[prefs.margins] || MARGINS.normal;
        const H = d.h, P = d.h + GAP;
        const box = ed.getBoundingClientRect();
        const ratio = (box.height / (ed.offsetHeight || 1)) || 1;
        const top0 = box.top;
        let idx = 0, lastBottom = m.t, forceTop = null;   // forceTop: where the line after a page break must start
        const kids = ed.children;
        for (let i = 0; i < kids.length; i++) {
            const kid = kids[i];
            idx++;
            const cs = getComputedStyle(kid);
            if (cs.position === 'absolute' || cs.position === 'fixed' || cs.display === 'none') continue;
            const isList = /^(UL|OL)$/.test(kid.tagName) && kid.children.length > 1;
            const r = kid.getBoundingClientRect();
            const t = (r.top - top0) / ratio;
            const b = (r.bottom - top0) / ratio;
            const h = b - t;
            const p = Math.max(0, Math.floor(t / P));
            const cTop = p * P + m.t;
            const cBottom = p * P + H - m.b;
            let target = null;
            if (forceTop !== null) {
                if (t < forceTop - 0.5) target = forceTop;
                forceTop = null;
            }
            if (target !== null) { /* decided by the page break above */ }
            else if (t > cBottom - 0.5) target = (p + 1) * P + m.t;
            else if (b > cBottom + 0.5 && h <= H - m.t - m.b && !isList) target = (p + 1) * P + m.t;   // (a list breaks between its items instead)
            else if (p > 0 && t < cTop - 0.5) target = cTop;
            if (target !== null) {
                const push = target - t;
                const prev = kid.previousElementSibling;
                const mt = parseFloat(cs.marginTop) || 0;
                const pmb = prev ? (parseFloat(getComputedStyle(prev).marginBottom) || 0) : 0;
                const base = prev ? Math.max(mt, pmb) : mt;
                sheet.insertRule('#wysiwyg-canvas > :nth-child(' + idx + ') { margin-top: ' + (base + push).toFixed(1) + 'px !important; }', sheet.cssRules.length);
                lastBottom = target + h;
            } else lastBottom = Math.max(lastBottom, b);
            // a list is placed item by item: only the item that would cross the page edge moves to the next page (the whole list used to jump, leaving a big gap)
            if (isList) {
                for (let j = 0; j < kid.children.length; j++) {
                    const li = kid.children[j];
                    const lcs = getComputedStyle(li);
                    if (lcs.display === 'none') continue;
                    const lr = li.getBoundingClientRect();
                    const lt = (lr.top - top0) / ratio, lb = (lr.bottom - top0) / ratio, lh = lb - lt;
                    const lp = Math.max(0, Math.floor(lt / P));
                    const lcTop = lp * P + m.t, lcBottom = lp * P + H - m.b;
                    let lTarget = null;
                    if (lt > lcBottom - 0.5) lTarget = (lp + 1) * P + m.t;
                    else if (lb > lcBottom + 0.5 && lh <= H - m.t - m.b) lTarget = (lp + 1) * P + m.t;
                    else if (lp > 0 && lt < lcTop - 0.5) lTarget = lcTop;
                    if (lTarget !== null) {
                        const lprev = li.previousElementSibling;
                        const lmt = parseFloat(lcs.marginTop) || 0;
                        const lpm = lprev ? (parseFloat(getComputedStyle(lprev).marginBottom) || 0) : (parseFloat(getComputedStyle(kid).marginTop) || 0);
                        sheet.insertRule('#wysiwyg-canvas > :nth-child(' + idx + ') > :nth-child(' + (j + 1) + ') { margin-top: ' + (Math.max(lmt, lpm) + (lTarget - lt)).toFixed(1) + 'px !important; }', sheet.cssRules.length);
                        lastBottom = lTarget + lh;
                    } else lastBottom = Math.max(lastBottom, lb);
                }
            }
            if (kid.classList && kid.classList.contains('kd-pagebreak')) forceTop = (Math.floor(((target !== null ? target : t) + 1) / P) + 1) * P + m.t;
        }
        const contentH = Math.max(lastBottom, (ed.scrollHeight || 0) - m.b - 2);
        pageCount = Math.max(1, Math.floor((contentH - 1) / P) + 1);
        zoomer.style.setProperty('--bb-total-h', (pageCount * P - GAP - (printLayout() ? 1 : 0)) + 'px');
        if (sheets.children.length !== pageCount || sheets._pitch !== P) {
            sheets._pitch = P;
            let html = '';
            for (let i = 0; i < pageCount; i++) html += '<div class="bb-sheet" style="top:' + (i * P) + 'px"><span class="bb-pnum">' + (i + 1) + '</span></div>';
            sheets.innerHTML = html;
            if (sheets._count && pageCount > sheets._count) { const last = sheets.lastElementChild; if (last) last.classList.add('bb-sheet-new'); }
            sheets._count = pageCount;
        }
        applyPageNumbers();
        pageList();
    }
    function currentPage() {
        const s = window.getSelection();
        if (!s || !s.rangeCount || !ed.contains(s.anchorNode)) return 1;
        if (pagesOn()) {
            let r = s.getRangeAt(0).getBoundingClientRect();
            if (!r || (!r.height && !r.top)) { const n = selNode(); if (n) r = n.getBoundingClientRect(); }
            const box = ed.getBoundingClientRect();
            const ratio = (box.height / (ed.offsetHeight || 1)) || 1;
            return Math.min(pageCount, Math.max(1, Math.floor(((r.top - box.top) / ratio) / (pageDims().h + GAP)) + 1));
        }
        let top = s.anchorNode, here = 1;
        while (top && top.parentNode !== ed) top = top.parentNode;
        for (let k = top && top.previousElementSibling; k; k = k.previousElementSibling) if (k.classList.contains('kd-pagebreak')) here++;
        return here;
    }
    // the Pages list in the side pane: every page of the note, click to jump there
    // Page number formats: ::pagenumbers{style|start} sets how the numbers look from the page it sits on (none for front matter, roman, letters, Greek)
    function pageLabel(fmt, n) {
        const up = /^upper-/.test(fmt), base = fmt.replace(/^upper-/, '');
        let s = '';
        if (base === 'none') return '';
        if (base === 'roman') {
            if (n < 1 || n > 3999) s = String(n);
            else { [['m', 1000], ['cm', 900], ['d', 500], ['cd', 400], ['c', 100], ['xc', 90], ['l', 50], ['xl', 40], ['x', 10], ['ix', 9], ['v', 5], ['iv', 4], ['i', 1]].forEach(function (r) { while (n >= r[1]) { s += r[0]; n -= r[1]; } }); }
        } else if (base === 'alpha' || base === 'greek') {
            const L = base === 'alpha' ? 'abcdefghijklmnopqrstuvwxyz' : 'αβγδεζηθικλμνξοπρστυφχψω';
            if (n < 1) s = String(n);
            else { while (n > 0) { n--; s = L.charAt(n % L.length) + s; n = Math.floor(n / L.length); } }
        } else s = String(n);
        return up ? s.toUpperCase() : s;
    }
    const PAGE_NUMBER_FORMATS = [['none', 'No page numbers (front matter)'], ['roman', 'Roman numerals (i, ii, iii)'], ['upper-roman', 'Roman numerals (I, II, III)'], ['alpha', 'Latin letters (a, b, c)'], ['upper-alpha', 'Latin letters (A, B, C)'], ['greek', 'Greek letters (α, β, γ)'], ['upper-greek', 'Greek letters (Α, Β, Γ)'], ['arabic', 'Numbers (1, 2, 3), starting again at 1']];
    function pageNumberMenu() {
        return PAGE_NUMBER_FORMATS.map(function (f) { return { label: f[1], run: function () { insertKind('pagenums:' + f[0]); if (f[0] !== 'none' && !prefs.numbers) { prefs.numbers = true; savePrefs(); applyView(); } paginateSoon(); OS.toast('Page numbers from this page: ' + f[1] + '!'); } }; });
    }
    function applyPageNumbers() {
        if (!sheets) return;
        const box = ed.getBoundingClientRect();
        const ratio = (box.height / (ed.offsetHeight || 1)) || 1;
        const P = pageDims().h + GAP;
        const marks = [];
        Array.from(ed.querySelectorAll('.kd-pagenums')).forEach(function (el) {
            const r = el.getBoundingClientRect();
            marks.push({ page: Math.max(0, Math.floor(((r.top - box.top) / ratio) / P)), fmt: el.getAttribute('data-fmt') || 'arabic', start: parseInt(el.getAttribute('data-start'), 10) || 1 });
        });
        marks.sort(function (a, b) { return a.page - b.page; });
        Array.from(sheets.children).forEach(function (sh, p) {
            let cur = { page: 0, fmt: 'arabic', start: 1 };
            marks.forEach(function (m) { if (m.page <= p) cur = m; });
            const span = sh.querySelector('.bb-pnum');
            if (span) span.textContent = pageLabel(cur.fmt, cur.start + (p - cur.page));
        });
    }
    function pageList() {
        const list = document.getElementById('doc-pages-list');
        if (!list) return;
        const breaks = ed.querySelectorAll('.kd-pagebreak').length;
        const n = pagesOn() ? Math.max(pageCount, breaks + 1) : breaks + 1;
        const here = Math.min(currentPage(), n);
        const key = n + ':' + here;
        if (list._key === key) return;
        list._key = key;
        list.innerHTML = '';
        for (let i = 1; i <= n; i++) {
            const row = document.createElement('div');
            row.className = 'tab-row';
            const b = document.createElement('button');
            b.type = 'button';
            b.className = 'outline-item' + (i === here ? ' active' : '');
            b.textContent = 'Page ' + i;
            b.title = 'Go to page ' + i;
            b.addEventListener('click', function () { goToPage(i); });
            row.appendChild(b);
            list.appendChild(row);
        }
    }
    function goToPage(i) {
        if (pagesOn() && sheets && sheets.children[i - 1]) { sheets.children[i - 1].scrollIntoView({ block: 'start', behavior: 'smooth' }); return; }
        const brs = ed.querySelectorAll('.kd-pagebreak');
        const target = i <= 1 ? ed.firstElementChild : (brs[i - 2] && brs[i - 2].nextElementSibling);
        if (target && target.scrollIntoView) target.scrollIntoView({ block: 'start', behavior: 'smooth' });
    }
    let paginateQueued = false;
    function paginateSoon() {
        if (paginateQueued) return;
        paginateQueued = true;
        requestAnimationFrame(function () { paginateQueued = false; if (office()) { paginate(); OS.sync(); } });
    }
    // New Page adds a real page: a page break at the caret, and what comes after it starts on a fresh sheet
    function newPage() {
        const line = typeof kdInsertPageBreak === 'function' ? kdInsertPageBreak() : null;
        save();
        paginateSoon();
        setTimeout(function () { paginate(); OS.sync(); try { if (line && line.scrollIntoView) line.scrollIntoView({ block: 'center', behavior: 'smooth' }); } catch (e) {} OS.toast('Page ' + currentPage() + '!'); }, 60);
    }
    function setPagesView(on) { prefs.pages = !!on; prefs.pagesChosen = true; savePrefs(); applyView(); OS.toast(on ? 'Pages: the note as separate sheets!' : 'Pages view off: one long page!'); }
    function setMargins(k) { prefs.margins = k; savePrefs(); applyView(); OS.toast(MARGINS[k].label + ' margins!'); }
    function sizeMenu() {
        return (typeof KD_PAGE_SIZES !== 'undefined' ? KD_PAGE_SIZES : []).map(function (s) {
            return { label: s.name, hint: s.w ? Math.round(s.w / 96 * 100) / 100 + '" × ' + Math.round(s.h / 96 * 100) / 100 + '"' : 'Letter-shaped pages', icon: 'size', checked: kdPageSizeId === s.id, run: function () { kdSetPageSize(s.id); applyView(); } };
        });
    }
    function orientMenu() {
        return ['portrait', 'landscape'].map(function (o) {
            return { label: o[0].toUpperCase() + o.slice(1), icon: 'orientation', checked: kdPageOrient === o, run: function () { kdSetOrient(o); applyView(); } };
        });
    }
    function marginsMenu() {
        return Object.keys(MARGINS).map(function (k) {
            return { label: MARGINS[k].label, hint: MARGINS[k].hint, icon: 'margins', checked: prefs.margins === k, run: function () { setMargins(k); } };
        });
    }
    window.BitbookPages = {
        pageCount: function () { return pageCount; },
        pageOf: function (el) {
            if (!pagesOn() || !el || !el.getBoundingClientRect) return 1;
            const r = el.getBoundingClientRect(), box = ed.getBoundingClientRect();
            const ratio = (box.height / (ed.offsetHeight || 1)) || 1;
            return Math.min(pageCount, Math.max(1, Math.floor(((r.top - box.top) / ratio) / (pageDims().h + GAP)) + 1));
        }
    };

    /* ---------- Stats ---------- */
    function stats() {
        const text = ed.innerText || '';
        return { words: (text.match(/[^\s]+/g) || []).length, chars: text.replace(/\n/g, '').length };
    }

    /* ---------- File screen ---------- */
    function greet() { const h = new Date().getHours(); return h < 12 ? 'Good morning' : h < 18 ? 'Good afternoon' : 'Good evening'; }
    const DL = [
        ['kn', '.KN note', 'Every note, tag and skill!', 'save'],
        ['docx', 'Word (.docx)', 'Opens in Microsoft Word!', 'file'],
        ['pdf', 'PDF', 'Via the print dialog!', 'print'],
        ['odt', 'OpenDocument (.odt)', 'For LibreOffice!', 'file'],
        ['txt', 'Plain Text (.txt)', 'Just the words!', 'page'],
        ['epub', 'EPUB e-book', 'For e-readers!', 'notebook'],
        ['jpeg', 'JPEG image', 'A snapshot of the note!', 'image'],
        ['svg', 'SVG image', 'A vector snapshot!', 'image'],
        ['web', 'Web page (.zip)', 'HTML + CSS!', 'web']
    ];
    function download(f) { if (typeof runDownloadFormat === 'function') runDownloadFormat(f); }
    function openFile() { const g = document.getElementById('file-loader-gate'); if (g) g.click(); }
    function openClassicSettings() { const b = document.getElementById('settings-trigger-btn'); if (b) b.click(); }
    async function newNotebook() {
        const any = (kdTabs || []).some(function (t) { return t.html && t.html.replace(/<[^>]*>/g, '').trim(); });
        if (any && !(await OS.confirm('New Notebook', 'Start a fresh notebook? Every page in this one will be cleared (download a .kn first to keep it)!', 'Start Fresh', true))) return;
        kdFreshTabs();
        ed.innerHTML = '';
        try { kdRenderTabs(); kdRenderOutline(); } catch (e) {}
        save();
        applyView();
        OS.toast('Fresh notebook, ready for notes!');
    }
    const backstage = [
        {
            id: 'home', label: 'Home', icon: 'home', render: function (b) {
                b.innerHTML = '<h1>' + greet() + '!</h1>';
                b.appendChild(OS.bsCards([
                    { label: 'New page', hint: 'Add a page to this note: the text after it starts on a fresh sheet!', icon: 'newDoc', run: newPage },
                    { label: 'New note', hint: 'A fresh note in this notebook!', icon: 'notebook', run: newNote },
                    { label: 'New notebook', hint: 'Start over with an empty notebook!', icon: 'notebook', run: newNotebook },
                    { label: 'Open a .kn file', hint: 'Import a Bitbook note!', icon: 'folder', run: openFile }
                ]));
                const s = stats();
                b.insertAdjacentHTML('beforeend', '<h2>This notebook</h2><div class="bb-bs-doc"><img src="favicon-96.png" alt=""><div><b>' + OS.esc((tab() || {}).name || 'Quick Note') + '</b><span>' + kdTabs.length + ' page' + (kdTabs.length === 1 ? '' : 's') + ' · ' + s.words.toLocaleString() + ' words on this page · saves automatically in this browser!</span></div></div>');
            }
        },
        { id: 'new', label: 'New', icon: 'newDoc', render: function (b) { b.innerHTML = '<h1>New</h1>'; b.appendChild(OS.bsCards([{ label: 'New note', hint: 'Keeps every other note!', icon: 'notebook', run: newNote }, { label: 'New notebook', hint: 'Clears every page!', icon: 'notebook', run: newNotebook }])); } },
        { id: 'open', label: 'Open', icon: 'folder', render: function (b) { b.innerHTML = '<h1>Open</h1>'; b.appendChild(OS.bsCards([{ label: 'Browse…', hint: 'Open a .kn or .kd file!', icon: 'folder', run: openFile }])); } },
        { id: 'export', label: 'Export', icon: 'export', render: function (b) { b.innerHTML = '<h1>Export</h1>'; b.appendChild(OS.bsCards(DL.map(function (d) { return { label: d[1], hint: d[2], icon: d[3], run: function () { download(d[0]); } }; }))); } },
        { id: 'print', label: 'Print', icon: 'print', action: function () { if (typeof printWriteoutPage === 'function') printWriteoutPage(); } },
        { id: 'info', label: 'Info', icon: 'info', render: function (b) { const s = stats(); b.innerHTML = '<h1>Info</h1><table class="bb-wc"><tr><td>Pages</td><td><b>' + kdTabs.length + '</b></td></tr><tr><td>Words (this page)</td><td><b>' + s.words + '</b></td></tr><tr><td>Characters (this page)</td><td><b>' + s.chars + '</b></td></tr><tr><td>Locked</td><td><b>' + (typeof kdDocPasswordHash !== 'undefined' && kdDocPasswordHash ? 'Yes!' : 'No') + '</b></td></tr></table>'; b.appendChild(OS.bsCards([{ label: 'Lock Notebook', hint: 'Set a password!', icon: 'lock', run: function () { togglePane('doc'); } }, { label: 'Note Info', hint: 'Jot info about this note!', icon: 'info', run: function () { togglePane('main'); } }])); } }
    ];
    function settingsExtra(b) {
        b.insertAdjacentHTML('beforeend', '<h2>Pages</h2>');
        const seg = function (opts, cur, pick) {
            const s = document.createElement('div');
            s.className = 'os-seg';
            opts.forEach(function (o) {
                const x = document.createElement('button');
                x.type = 'button';
                x.textContent = o[1];
                x.classList.toggle('on', o[0] === cur());
                x.addEventListener('click', function () { pick(o[0]); [].forEach.call(s.children, function (y, i) { y.classList.toggle('on', opts[i][0] === cur()); }); });
                s.appendChild(x);
            });
            return s;
        };
        const row = function (label, node) { const r = document.createElement('div'); r.className = 'os-set-row'; r.innerHTML = '<b>' + label + '</b>'; r.appendChild(node); return r; };
        b.appendChild(row('New page color', seg(PAGE_COLORS.map(function (c) { return [c[0], c[1]]; }), function () { return prefs.color; }, function (v) { prefs.color = v; savePrefs(); applyPage(); })));
        b.appendChild(row('New page lines', seg(LINES, function () { return prefs.lines; }, function (v) { prefs.lines = v; savePrefs(); applyPage(); })));
        b.insertAdjacentHTML('beforeend', '<h2>Bitbook</h2>');
        const o = document.createElement('div');
        o.className = 'os-opts';
        const WS = window.WriteoutSettings;
        if (WS) {
            o.appendChild(OS.optRow('Floating spheres', 'The drifting glass bubbles from Bitbook Classic!', function () { return !WS.ambientHidden(); }, function (v) { WS.setAmbientHidden(!v); }));
            if (WS.aeroUiMode) o.appendChild(OS.optRow('Frutiger Aero UI', 'Gel "Toolbar" skin on Bitbook\'s own buttons!', function () { return !!WS.aeroUiMode(); }, function (v) { WS.setAeroUi(v ? 'toolbar' : ''); }));
            o.appendChild(OS.optRow('Restore notes on start', 'Reopen your pages when Bitbook starts!', function () { return WS.restoreDocs(); }, function (v) { WS.setRestoreDocs(v); }));
        }
        b.appendChild(o);
        b.appendChild(OS.bsCards([{ label: 'More settings', hint: 'Favorites, note info and the rest of Bitbook Classic settings!', icon: 'palette', run: openClassicSettings }]));
    }

    /* ---------- Ribbon ---------- */
    const hl = typeof FMT_HIGHLIGHT_STYLES !== 'undefined' ? FMT_HIGHLIGHT_STYLES : [];
    const chips = typeof FMT_CHIP_STYLES !== 'undefined' ? FMT_CHIP_STYLES : [];
    const aqua = typeof FMT_AQUA_STYLES !== 'undefined' ? FMT_AQUA_STYLES : [];
    let lastHl = hl[0] ? hl[0].cls : '';
    const styleGallery = [
        { label: 'Heading 1', preview: '<i class="bb-gp bb-gp-h1">AaBb</i>', run: function () { setBlock('h1'); }, active: function () { return blockKind() === 'h1'; } },
        { label: 'Heading 2', preview: '<i class="bb-gp bb-gp-h2">AaBb</i>', run: function () { setBlock('h2'); }, active: function () { return blockKind() === 'h2'; } },
        { label: 'Heading 3', preview: '<i class="bb-gp bb-gp-h3">AaBb</i>', run: function () { setBlock('h3'); }, active: function () { return blockKind() === 'h3'; } },
        { label: 'Normal', preview: '<i class="bb-gp bb-gp-p">AaBb</i>', run: function () { setBlock('p'); }, active: function () { return blockKind() === 'p'; } },
        { label: 'Quote', preview: '<i class="bb-gp bb-gp-q">AaBb</i>', run: function () { setBlock('quote'); }, active: function () { return blockKind() === 'quote'; } },
        { label: 'Code', preview: '<i class="bb-gp bb-gp-c">AaBb</i>', run: function () { setBlock('code'); }, active: function () { return blockKind() === 'code'; } }
    ];
    const tagGallery = [
        { label: 'To Do', preview: '<i class="bb-tg bb-tg-todo">☐</i>', title: 'To Do: a checkbox you can tick!', run: function () { tagKind('checkbox'); } },
        { label: 'Important', preview: '<i class="bb-tg bb-tg-imp">★</i>', run: function () { tagKind('important'); } },
        { label: 'Idea', preview: '<i class="bb-tg bb-tg-idea">💡</i>', run: function () { tagKind('idea'); } },
        { label: 'Contact', preview: '<i class="bb-tg bb-tg-contact">☎</i>', run: function () { tagKind('contact'); } },
        { label: 'Person', preview: '<i class="bb-tg bb-tg-user">@</i>', title: 'Tag a person (@name)', run: function () { tagKind('user'); } },
        { label: 'Hashtag', preview: '<i class="bb-tg bb-tg-hash">#</i>', run: function () { tagKind('hashtag'); } },
        { label: 'Date', preview: '<i class="bb-tg bb-tg-date">📅</i>', run: function () { tagKind('date'); } },
        { label: 'Dropdown', preview: '<i class="bb-tg bb-tg-drop">▾</i>', title: 'A dropdown chip (To do / Doing / Done)', run: function () { tagKind('dropdown'); } }
    ];
    const SKILLS = [
        ['unichip', 'Uni-Chip', 'palette'], ['customchip', 'Custom\nChip', 'bubble'], ['uniquechip', 'Unique\nStyles', 'sparkle'], ['customcss', 'Custom\nCSS', 'css'],
        ['jumper', 'Jumper', 'jumper'], ['beepbox', 'BeepBox\nSong', 'music'], ['sprite', 'Pixel\nSprite', 'pixel'], ['emoji', 'Custom\nEmoji', 'sparkle'], ['capsule', 'Time\nCapsule', 'capsule'],
        ['flashcard', 'Flashcard', 'cards'], ['timer', 'Focus\nTimer', 'timer'], ['dice', 'Dice\nRoller', 'dice'], ['programs', 'Programs', 'code'], ['annotate', 'Highlight', 'annotate'], ['markup', 'Annotate', 'pen']
    ].filter(function (s) { return document.querySelector('#skills-menu-popup [data-skill="' + s[0] + '"]'); });

    const tabs = [
        {
            id: 'home', label: 'Home', groups: [
                { label: 'Clipboard', items: [
                    { big: true, icon: 'paste', label: 'Paste', run: paste },
                    { stack: [
                        { sm: true, icon: 'cut', label: 'Cut', run: function () { try { document.execCommand('cut'); } catch (e) {} save(); } },
                        { sm: true, icon: 'copy', label: 'Copy', run: function () { try { document.execCommand('copy'); } catch (e) {} } },
                        { sm: true, icon: 'clearFormat', label: 'Exit Formatting', run: function () { if (typeof fmtExitFormattingNow === 'function') fmtExitFormattingNow(); save(); } }
                    ] }
                ] },
                { label: 'Basic Text', items: [{ rows: [
                    [
                        { select: true, title: 'Font', width: 126, fontPreview: true, options: FONTS, get: currentFont, set: setFont },
                        { number: true, title: 'Font Size (px)', width: 50, min: 6, max: 200, get: currentSize, set: setSize },
                        { icon: 'growFont', title: 'Increase Font Size', run: function () { bumpSize(1); } },
                        { icon: 'shrinkFont', title: 'Decrease Font Size', run: function () { bumpSize(-1); } },
                        { select: true, title: 'Font Weight', width: 90, options: [['300', 'Light'], ['400', 'Normal'], ['500', 'Medium'], ['600', 'Semi Bold'], ['700', 'Bold'], ['800', 'Extra Bold'], ['900', 'Black']], get: currentWeight, set: function (v) { if (typeof fmtApplyWeight === 'function') fmtApplyWeight(v); save(); } }
                    ],
                    [
                        { glyph: 'B', glyphCls: 'b', title: 'Bold', kbd: '⌘B', run: function () { fmt('bold'); }, checked: function () { return inTag('b, strong'); } },
                        { glyph: 'I', glyphCls: 'it', title: 'Italic', kbd: '⌘I', run: function () { fmt('italic'); }, checked: function () { return inTag('i, em'); } },
                        { glyph: 'U', glyphCls: 'u', title: 'Underline', kbd: '⌘U', run: function () { fmt('underline'); }, checked: function () { return inTag('u'); } },
                        { glyph: 'ab', glyphCls: 's', title: 'Strikethrough', run: function () { fmt('strikethrough'); }, checked: function () { return inTag('s, strike, del'); } },
                        { icon: 'code', title: 'Inline Code', run: inlineCode, checked: function () { return inTag('code'); } },
                        { sep: true },
                        { icon: 'fontColor', title: 'Font Color', bar: function () { return lastColor; }, run: function () { applyColor(lastColor); }, menu: colorMenu },
                        { icon: 'orb', title: 'Gel Orbs', menu: function () { return swatchMenu('Gel Orbs', chips, fmtApplyChip, 'cp-swatch'); } },
                        { icon: 'bubble', title: 'Gel Bubbles', menu: function () { return swatchMenu('Gel Bubbles', aqua, fmtApplyAqua, 'aq-swatch'); } },
                        { icon: 'chips', title: 'Gel Chips: the Bubble Chip cousins (pills, flags, tabs, drops, splits, lenses, speech bubbles, logo and Aero chips)', menu: chipsMenu }
                    ]
                ] }] },
                { label: 'Paragraph', items: [{ rows: [
                    [
                        { icon: 'bullets', title: 'Bullets', run: function () { list(false); }, checked: function () { return inTag('ul'); } },
                        { icon: 'numbers', title: 'Numbering', run: function () { list(true); }, checked: function () { return inTag('ol'); } },
                        { icon: 'outdent', title: 'Decrease Indent', run: function () { if (typeof fmtIndentBlocks === 'function') fmtIndentBlocks(-1); } },
                        { icon: 'indent', title: 'Increase Indent', run: function () { if (typeof fmtIndentBlocks === 'function') fmtIndentBlocks(1); } }
                    ],
                    [
                        { icon: 'aLeft', title: 'Align Left', run: function () { align('left'); }, checked: function () { return currentAlign() === 'left'; } },
                        { icon: 'aCenter', title: 'Center', run: function () { align('center'); }, checked: function () { return currentAlign() === 'center'; } },
                        { icon: 'aRight', title: 'Align Right', run: function () { align('right'); }, checked: function () { return currentAlign() === 'right'; } },
                        { icon: 'aJustify', title: 'Justify', run: function () { align('justify'); }, checked: function () { return currentAlign() === 'justify'; } }
                    ]
                ] }] },
                { label: 'Styles', items: [{ gallery: true, cls: 'bb-style-gal', items: styleGallery }] },
                { label: 'Tags', items: [
                    { gallery: true, cls: 'bb-tag-gal', items: tagGallery },
                    { big: true, icon: 'sparkle', label: 'Keydown\nStyles', title: 'Every Keydown style, by category: pick one to style the selection!', menu: function (b) { return window.kdDoc ? kdDoc.styleMenu(OS, b, null) : null; } },
                    { big: true, icon: 'search', label: 'Recall\nKeydown', title: 'Search every Keydown style and its syntax: type #R#, a style name, anything! (Ctrl+J, or Ctrl+Alt+J; Ask Lib is a button inside)', run: function () { if (window.kdDoc && kdDoc.recall) kdDoc.recall(); } }
                ] },
                { label: 'Find', items: [{ stack: [
                    { sm: true, icon: 'search', label: 'Find', kbd: '⌘F', run: function () { findDialog(false); } },
                    { sm: true, icon: 'reset', label: 'Replace', run: function () { findDialog(true); } }
                ] }] }
            ]
        },
        {
            id: 'insert', label: 'Insert', groups: [
                { label: 'Pages', items: [
                    { big: true, icon: 'newDoc', label: 'New\nPage', title: 'Add a page to this note (Ctrl/Cmd+Enter): the text after it starts on a fresh sheet!', run: newPage },
                    { big: true, icon: 'notebook', label: 'New\nNote', title: 'Add another note to this notebook', run: newNote }
                ] },
                { label: 'Tables', items: [{ big: true, icon: 'table', label: 'Table', title: 'Insert a table, or bring one in from Imbuer!', run: function () { insertKind('table'); } }] },
                { label: 'Files', items: [
                    { big: true, icon: 'attach', label: 'File\nAttachment', run: function () { insertKind('file'); } },
                    { big: true, icon: 'image', label: 'Pictures', run: function () { insertKind('image'); } },
                    { big: true, icon: 'search', label: 'OpenDB\nImages', title: 'Pick a free CC0 picture from OpenDB!', run: function () { window.openOnlinePictures(); } },
                    { big: true, icon: 'pen', label: 'Inkpath', title: 'Add an Inkpath drawing (.kv file)!', run: function () { if (window.insertInkpathDrawing) window.insertInkpathDrawing(); } },
                    { big: true, icon: 'cube', label: '3D\nScene', title: 'Build a 3D scene in Zonerider and put it here! (Double-click it later to keep editing)', run: function () { if (window.insertZoneriderScene) window.insertZoneriderScene(); } },
                    { big: true, icon: 'bringFront', label: 'Image\non Top', title: 'Add image on top of document (from your computer or OpenDB)', menu: function () { return [{ label: 'Picture from your computer...', icon: 'image', run: function () { if (window.DocOverlay) window.DocOverlay.pickFile(); } }, { label: 'OpenDB image...', icon: 'search', run: function () { if (window.DocOverlay) window.DocOverlay.pickOpenDB(); } }]; } }
                ] },
                { label: 'Links', items: [{ big: true, icon: 'link', label: 'Link', run: insertLink }] },
                { label: 'Math', items: [{ big: true, icon: 'sigma', label: 'Equation', title: 'Insert LaTeX math! (Or type $x^2$ then Space, or $$...$$ then Space)', run: function () { if (window.kdMathInsert) window.kdMathInsert(true); }, menu: function () { return [{ label: 'Equation (centered)', icon: 'sigma', run: function () { window.kdMathInsert(true); } }, { label: 'Inline math', icon: 'sigma', run: function () { window.kdMathInsert(false); } }]; } }] },
                { label: 'Time Stamp', items: [{ stack: [
                    { sm: true, icon: 'calendar', label: 'Date', run: function () { insertKind('date'); } },
                    { sm: true, icon: 'clock', label: 'Date & Time', run: function () { insertKind('timestamp'); } },
                    { sm: true, icon: 'divider', label: 'Divider', title: 'Insert a divider line: pick a style!', menu: function () { return KD_DIVIDER_STYLES.map(function (d) { return { label: d[1], icon: 'divider', run: function () { insertKind('divider:' + d[0]); } }; }); } },
                    { sm: true, icon: 'table', label: 'Blank Space', title: 'Leave empty room to write in, for practice sheets: pick a style!', menu: function () { return [['box', 'Box'], ['dashed', 'Dashed box'], ['lines', 'Ruled lines'], ['grid', 'Grid'], ['dots', 'Dot grid']].map(function (d) { return { label: d[1], icon: 'table', run: function () { insertKind('blank:' + d[0]); } }; }); } }
                ] }] },
                { label: 'Symbols', items: [{ big: true, icon: 'symbol', label: 'Symbol', run: function () { insertKind('symbols'); } }] },
                { label: 'Lists', items: [
                    { big: true, icon: 'todo', label: 'To Do\nTag', run: function () { tagKind('checkbox'); } },
                    { big: true, icon: 'bullets', label: 'Bullets', run: function () { list(false); } }
                ] }
            ]
        },
        {
            id: 'skills', label: 'Skills', groups: [
                { label: 'Chips', items: SKILLS.slice(0, 4).map(function (s) { return { big: true, icon: s[2], label: s[1], run: function () { skill(s[0]); } }; }) },
                { label: 'Gadgets', items: SKILLS.slice(4).map(function (s) { return { big: true, icon: s[2], label: s[1], run: function () { skill(s[0]); } }; }) },
                { label: 'Keydown', items: [
                    { big: true, icon: 'code', label: 'Un-\nformat', title: 'Show every Keydown tag as plain text, so formatting mistakes are easy to spot!', run: unformatDoc },
                    { big: true, icon: 'check', label: 'Re-\nformat', title: 'Format the whole page again and check it for tags that could not be formatted!', run: reformatDoc }
                ] }
            ]
        },
        {
            id: 'view', label: 'View', groups: [
                { label: 'Editing', items: [
                    { big: true, icon: 'pen', label: 'Visual', title: 'Edit the formatted page!', run: function () { if (window.KdModes) KdModes.set('visual'); }, checked: function () { return !window.KdModes || KdModes.get() === 'visual'; } },
                    { big: true, icon: 'code', label: 'Source', title: 'Edit the page as Keydown text! Going back formats all of it!', run: function () { if (window.KdModes) KdModes.set('source'); }, checked: function () { return !!window.KdModes && KdModes.get() === 'source'; } },
                    { big: true, icon: 'codeTheme', label: 'Code\nTheme', title: 'Colors for Source mode: Monokai, Poolside or Poolside Light! Also: color chips and badges by their own color (off: one color for all)!', menu: function () { return window.KdModes && KdModes.themes ? KdModes.themes.map(function (t) { return { label: t[1], icon: 'codeTheme', checked: KdModes.codeTheme() === t[0], run: function () { KdModes.setCodeTheme(t[0]); } }; }).concat([{ sep: true }, { label: 'Color chips by their own color', icon: 'palette', checked: KdModes.chipColors(), run: function () { KdModes.setChipColors(!KdModes.chipColors()); } }]) : []; } },
                ] },
                { label: 'Views', items: [
                    { big: true, icon: 'pages', label: 'Pages\nView', title: 'Show the note as separate pages, like Word\'s Print Layout!', run: function () { setPagesView(!prefs.pages); }, checked: function () { return prefs.pages; } },
                    { big: true, icon: 'print', label: 'Print\nPreview', title: 'See the pages at the real size they will print: Letter paper, 100%, with every page margin!', run: function () { setPreview(!previewing); }, checked: function () { return previewing; } },
                    { big: true, icon: 'web', label: 'Color\nPreview', title: 'See the pages in black and white, or as people with color blindness see them!', menu: colorPreviewMenu },
                    { big: true, icon: 'pages', label: 'Page Number\nFormat', title: 'Front matter with no numbers, Roman numerals, letters or Greek letters: the numbers change from the page where you place it!', menu: pageNumberMenu },
                    { big: true, icon: 'fullscreen', label: 'Full Page\nView', title: 'Just the page (Esc to exit)!', run: function () { setFull(true); } }
                ] },
                { label: 'Page Layout', items: [
                    { big: true, icon: 'margins', label: 'Margins', menu: marginsMenu },
                    { big: true, icon: 'orientation', label: 'Orientation', menu: orientMenu },
                    { big: true, icon: 'size', label: 'Size', menu: sizeMenu }
                ] },
                { label: 'Page Setup', items: [
                    { big: true, icon: 'pageColor', label: 'Page\nColor', menu: pageColorMenu },
                    { big: true, icon: 'lines', label: 'Rule\nLines', menu: linesMenu },
                ] },
                { label: 'Show', items: [{ stack: [
                    { check: true, label: 'Page List', get: function () { return prefs.nav; }, set: function (v) { prefs.nav = v; savePrefs(); applyView(); } },
                    { check: true, label: 'Page Numbers', get: function () { return prefs.numbers; }, set: function (v) { prefs.numbers = v; savePrefs(); applyView(); } },
                    { check: true, label: 'Floating Spheres', get: function () { return window.WriteoutSettings ? !window.WriteoutSettings.ambientHidden() : true; }, set: function (v) { if (window.WriteoutSettings) window.WriteoutSettings.setAmbientHidden(!v); } }
                ] }] },
                { label: 'Zoom', items: [
                    { big: true, icon: 'zoom', label: 'Zoom', menu: function () { return [75, 90, 100, 125, 150].map(function (z) { return { label: z + '%', checked: Math.round(prefs.zoom * 100) === z, run: function () { setZoom(z / 100); } }; }); } },
                    { big: true, glyph: '100', label: '100%', run: function () { setZoom(1); } }
                ] },
                { label: 'Layout', items: [{ big: true, icon: 'layout', label: 'Layout', menu: function () { return [{ label: 'OneNote', checked: true, icon: 'layout', run: function () { OS.setLayout('office'); } }, { label: 'Bitbook Classic', icon: 'sparkle', run: function () { OS.setLayout('classic'); } }]; } }] }
            ]
        },
        {
            id: 'help', label: 'Help', groups: [
                { label: 'Help', items: [{ big: true, icon: 'help', label: 'Help\nDeck', run: function () { if (typeof openHelpDeck === 'function') openHelpDeck(); } }] },
                { label: 'BitLang', items: [{ big: true, icon: 'code', label: 'BitLang\nGuide', title: 'How to write programs and games in Bitbook!', run: function () { if (window.BitLang) window.BitLang.openDocs(); } }] }
            ]
        }
    ];

    /* ---------- Phone mode: the page list is a drawer that starts closed ---------- */
    // (tapping outside it, or picking something in it, closes it again; the ribbon's toggle opens it)
    function phoneDrawer() {
        if (!OS.isPhone() || !prefs.nav) return;
        prefs.nav = false;
        applyView();
    }
    document.addEventListener('click', function (e) {
        if (!OS.isPhone() || !prefs.nav || !office()) return;
        const side = document.getElementById('sidebar');
        if (!side || e.target.closest('#os-top, #os-status, .os-menu, .os-dlg')) return;
        if (side.contains(e.target) && !e.target.closest('button, a, li, [data-page], [data-note], .page-item, .note-item')) return;
        prefs.nav = false;
        applyView();
        OS.sync();
    }, true);

    /* ---------- Boot ---------- */
    buildHead();
    OS.init({
        app: 'Bitbook',
        officeName: 'OneNote',
        kind: 'onenote',
        key: 'bitbook',
        icon: 'favicon-96.png',
        officeHint: 'A purple ribbon, a page list, page titles with dates, tags and rule lines, like OneNote!',
        classicHint: 'The original Bitbook: purple glass sidebars, gel buttons and floating spheres!',
        classicToast: 'Bitbook Classic: purple glass and gel!',
        nova: true,
        theme: { accent: '#9333ea', 'accent-d': '#7e22ce', 'accent-l': '#f3e8ff', title: '#9333ea', gel1: '#d946ef', gel2: '#9333ea', 'gel-border': '#e9d5ff', 'gel-glow': 'rgba(147, 51, 234, 0.45)', glow: 'rgba(233, 213, 255, 0.9)', 'thumb-bg': '#1a0b2e' },
        editor: function () { return ed; },
        keepSelection: true,
        title: function () { const t = tab(); return t ? t.name : 'Quick Note'; },
        rename: function (name) { const t = tab(); if (t) { t.name = name.substring(0, 60); kdSaveTabs(); kdRenderTabs(); renderHead(); } },
        qat: [
            { icon: 'save', title: 'Download a copy (.kn)', run: function () { download('kn'); OS.flashSaved('Saved!'); } },
            { icon: 'undo', title: 'Undo (⌘Z)', run: function () { try { if (window.kdBlockUndo) window.kdBlockUndo(); else document.execCommand('undo'); } catch (e) {} } },
            { icon: 'redo', title: 'Redo (⌘⇧Z)', run: function () { try { if (window.kdBlockRedo) window.kdBlockRedo(); else document.execCommand('redo'); } catch (e) {} } },
            { icon: 'newDoc', title: 'New Page (Ctrl/Cmd+Enter)', run: newPage },
            { icon: 'notebook', title: 'New Note', run: newNote }
        ],
        tabs: tabs,
        backstage: backstage,
        settings: settingsExtra,
        status: function () {
            const s = stats();
            const i = kdTabs.indexOf(tab());
            return ['Page <b>' + currentPage() + '</b> of <b>' + pageCount + '</b>', 'Note <b>' + (i + 1) + '</b> of <b>' + kdTabs.length + '</b>', '<b>' + s.words.toLocaleString() + '</b> word' + (s.words === 1 ? '' : 's'), '<b>' + s.chars.toLocaleString() + '</b> characters'];
        },
        views: [
            { icon: 'navPane', title: 'Page List', run: function () { prefs.nav = !prefs.nav; savePrefs(); applyView(); }, active: function () { return prefs.nav; } },
            { icon: 'pages', title: 'Pages (Print Layout)', run: function () { setPagesView(!prefs.pages); }, active: function () { return prefs.pages; } },
            { icon: 'fullscreen', title: 'Full Page View', run: function () { setFull(!prefs.full); }, active: function () { return prefs.full; } }
        ],
        zoom: { get: function () { return prefs.zoom; }, set: setZoom, min: 50, max: 200 },
        searchExtra: function (q) {
            const out = [];
            try { kdTabs.forEach(function (t) { if (t.name.toLowerCase().indexOf(q) !== -1 || (t.html || '').replace(/<[^>]*>/g, ' ').toLowerCase().indexOf(q) !== -1) out.push({ label: 'Open page "' + t.name + '"', icon: 'page', where: 'Pages', it: { run: function () { kdActivateTab(t.id); renderHead(); } } }); }); } catch (e) {}
            return out.slice(0, 6);
        },
        onLayout: function () { applyView(); }
    });
    phoneDrawer();

    // Bitbook Classic's Settings gets the layout cards too!
    const classicBody = document.querySelector('#settings-modal-overlay .dialog-body-scroll');
    if (classicBody) {
        const h = document.createElement('h4');
        h.textContent = 'Layout — OneNote or Bitbook Classic';
        const cards = OS.layoutCards();
        cards.classList.add('bb-classic-cards');
        classicBody.insertBefore(cards, classicBody.firstChild);
        classicBody.insertBefore(h, cards);
        const sBtn = document.getElementById('settings-trigger-btn');
        if (sBtn) sBtn.addEventListener('click', OS.syncLayoutCards);
    }

    // Keep the page header fresh as notes switch!
    const tabsList = document.getElementById('doc-tabs-list');
    if (tabsList) tabsList.addEventListener('click', function () { setTimeout(renderHead, 20); });
    const addBtn = document.getElementById('tabs-add-btn');
    if (addBtn) addBtn.addEventListener('click', function () { setTimeout(function () { info(); renderHead(); if (office()) focusTitle(); }, 20); });
    new MutationObserver(function () { setTimeout(applyPage, 30); }).observe(ed, { attributes: true, attributeFilter: ['class'] });
    // Pages: re-measure whenever the note changes
    ed.addEventListener('input', paginateSoon);
    new MutationObserver(paginateSoon).observe(ed, { childList: true, subtree: true, characterData: true });
    new MutationObserver(function () { setTimeout(function () { captureSheetBg(); paginateSoon(); }, 30); }).observe(ed, { attributes: true, attributeFilter: ['class', 'style'] });
    ed.addEventListener('load', paginateSoon, true);
    window.addEventListener('resize', paginateSoon);
    // Printing: the page itself has no margin (so the browser prints no date, title or address in the corners), and the Page Layout
    // margins are padding that repeats on EVERY printed page (box-decoration-break: clone); the text flows from page to page by itself
    // and the on-screen page-break spacing is switched off while printing!
    // Firefox prints a tiled SVG background (the wavy, dashed, zigzag, scallop and arrows dividers) as tiny 72 dpi pictures. While printing in Firefox
    // each tile is drawn as repeated copies of its own vector shapes in an inline SVG instead (sharp at any printer resolution), then put back
    let printTiles = [];
    function printTilesOn() {
        printTilesOff();
        if (!/Firefox\//.test(navigator.userAgent)) return;
        Array.from(ed.querySelectorAll('.kd-div-line, .aero-liquid-divider')).forEach(function (el, n) {
            if (el.classList.contains('kd-rasted')) return;   // (already drawn as a high-resolution picture)
            const cs = getComputedStyle(el);
            const m = /^url\("data:image\/svg\+xml[;,]([^"]*)"\)$/.exec((cs.backgroundImage || '').trim());
            if (!m) return;
            let svg;
            try { svg = decodeURIComponent(m[1].replace(/^charset=utf-8,/i, '')); } catch (e) { return; }
            const root = /<svg\b([^>]*)>([\s\S]*)<\/svg>\s*$/i.exec(svg);
            if (!root) return;
            const attr = function (name) { const a = new RegExp('\\b' + name + "=['\"]([^'\"]*)['\"]").exec(root[1]); return a ? a[1] : ''; };
            let tw = parseFloat(attr('width')), th = parseFloat(attr('height'));
            const vb = attr('viewBox').split(/[\s,]+/).map(parseFloat);
            if (!(tw > 0)) tw = vb[2];
            if (!(th > 0)) th = vb[3];
            const sz = (cs.backgroundSize || '').split(' ').map(parseFloat);
            if (sz[0] > 0 && !/%/.test(cs.backgroundSize)) { th = sz[1] > 0 ? sz[1] : th * sz[0] / tw; tw = sz[0]; }
            if (!(tw > 0 && th > 0)) return;
            const W = el.clientWidth, H = el.clientHeight;
            if (!W || !H) return;
            const px = function (v, room) { v = String(v || '0'); return /%$/.test(v) ? (parseFloat(v) / 100) * room : parseFloat(v) || 0; };
            const rep = cs.backgroundRepeat || 'repeat';
            const x0 = px(cs.backgroundPositionX, W - tw), y0 = px(cs.backgroundPositionY, H - th);
            const repX = !/^no-repeat|^repeat-y/.test(rep), repY = !/^no-repeat|^repeat-x/.test(rep);
            const nx = repX ? Math.ceil(W / tw) + 1 : 1, ny = repY ? Math.ceil(H / th) + 1 : 1;
            const id = 'kdtile' + n;
            const inner = vb.length === 4 && vb[2] > 0 ? '<svg x="0" y="0" width="' + tw + '" height="' + th + '" viewBox="' + vb.join(' ') + '">' + root[2] + '</svg>' : root[2];
            let uses = '';
            for (let i = 0; i < nx; i++) for (let j = 0; j < ny; j++) {
                const ux = (repX ? (x0 % tw - (x0 % tw > 0 ? tw : 0)) : x0) + i * tw, uy = (repY ? (y0 % th - (y0 % th > 0 ? th : 0)) : y0) + j * th;
                uses += '<use href="#' + id + '" x="' + ux + '" y="' + uy + '"/>';
            }
            const holder = document.createElement('span');
            holder.className = 'kd-print-svg';
            holder.setAttribute('aria-hidden', 'true');
            holder.style.cssText = 'position:absolute;left:0;top:0;width:' + W + 'px;height:' + H + 'px;pointer-events:none;display:block;overflow:hidden';
            holder.innerHTML = '<svg xmlns="http://www.w3.org/2000/svg" width="' + W + '" height="' + H + '" viewBox="0 0 ' + W + ' ' + H + '"><defs><g id="' + id + '">' + inner + '</g></defs>' + uses + '</svg>';
            printTiles.push({ el: el, holder: holder, bg: el.style.backgroundImage, pos: el.style.position });
            if (cs.position === 'static') el.style.position = 'relative';
            el.insertBefore(holder, el.firstChild);
            el.style.backgroundImage = 'none';
        });
    }
    function printTilesOff() {
        printTiles.forEach(function (r) { r.holder.remove(); r.el.style.backgroundImage = r.bg; r.el.style.position = r.pos; });
        printTiles = [];
    }
    function printPageSize(on) {
        let st = document.getElementById('bb-print-page');
        if (!st) { st = document.createElement('style'); st.id = 'bb-print-page'; document.head.appendChild(st); }
        const d = pageDims(), m = MARGINS[prefs.margins] || MARGINS.normal;
        st.textContent = on ? '@media print { @page { size: ' + d.w + 'px ' + d.h + 'px; margin: 0; } }' : '';
    }
    // Firefox: the chips and divider lines are drawn ahead of time as high-resolution pictures (print-raster.js), a moment after the page changes
    (function () {
        if (!window.KdPrintRaster || !KdPrintRaster.active) return;
        let t = 0;
        const go = function () { clearTimeout(t); t = setTimeout(function () { try { KdPrintRaster.prepare(ed); } catch (e) {} }, 1200); };
        new MutationObserver(go).observe(ed, { childList: true, subtree: true, characterData: true, attributes: true, attributeFilter: ['class', 'style'] });
        setTimeout(go, 1500);
    })();
    // Page numbers on paper! The sheets (and the numbers written on them) are hidden when printing, so each page's number is
    // written into the printed flow instead: a layer of labels, one per page, each sitting (page number x page height) down from the top
    // (the pages are laid edge to edge with the margins repeated on each, so page i ends exactly i page heights down). It lives next to
    // the document, not inside it, so nothing is saved by accident, and it goes away after printing!
    function printNumbersOn() {
        printNumbersOff();
        if (!prefs.numbers || !pagesOn() || !sheets || !zoomer) return;
        // (the sheets already carry the right label for each page: read them as they are)
        const labels = Array.from(sheets.children).map(function (sh) { const sp = sh.querySelector('.bb-pnum'); return sp ? sp.textContent : ''; });
        if (!labels.length) return;
        const H = pageDims().h;
        const box = document.createElement('div');
        box.className = 'bb-print-nums';
        box.setAttribute('aria-hidden', 'true');
        labels.forEach(function (t, i) {
            if (!t) return;
            const sp = document.createElement('span');
            sp.textContent = t;
            sp.style.top = ((i + 1) * H) + 'px';
            box.appendChild(sp);
        });
        zoomer.appendChild(box);
        zoomer.style.setProperty('--bb-print-h', (labels.length * H - 1) + 'px');
        document.body.classList.add('bb-printnums');
    }
    function printNumbersOff() {
        Array.from(document.querySelectorAll('.bb-print-nums')).forEach(function (b) { b.remove(); });
        document.body.classList.remove('bb-printnums');
        if (zoomer) zoomer.style.removeProperty('--bb-print-h');
    }
    window.addEventListener('beforeprint', function () { try { if (window.KdPrintRaster && KdPrintRaster.active) KdPrintRaster.on(); } catch (e) { console.warn('print raster', e); } printPageSize(true); if (ruleStyle) ruleStyle.disabled = true; try { printTilesOn(); } catch (e) { console.warn('print tiles', e); } try { printNumbersOn(); } catch (e) { console.warn('print numbers', e); } });
    window.addEventListener('afterprint', function () { printPageSize(false); printTilesOff(); printNumbersOff(); if (ruleStyle) ruleStyle.disabled = false; paginateSoon(); });
    // Color previews: see the pages as a printout in black and white, or as people with color blindness see them (screen only, never printed)
    const COLOR_PREVIEWS = [['', 'Normal vision'], ['gray', 'Grayscale (a black and white printout)'], ['protan', 'Protanopia (no red)'], ['deutan', 'Deuteranopia (no green)'], ['tritan', 'Tritanopia (no blue)']];
    let colorPreview = '';
    function ensureColorDefs() {
        if (document.getElementById('kd-cb-defs')) return;
        const m = function (id, v) { return '<filter id="kd-cb-' + id + '" color-interpolation-filters="sRGB"><feColorMatrix type="matrix" values="' + v + '"/></filter>'; };
        const wrap = document.createElement('div');
        wrap.id = 'kd-cb-defs';
        wrap.setAttribute('aria-hidden', 'true');
        wrap.style.cssText = 'position:absolute;width:0;height:0;overflow:hidden';
        wrap.innerHTML = '<svg width="0" height="0" xmlns="http://www.w3.org/2000/svg"><defs>' +
            m('protan', '0.152286 1.052583 -0.204868 0 0  0.114503 0.786281 0.099216 0 0  -0.003882 -0.048116 1.051998 0 0  0 0 0 1 0') +
            m('deutan', '0.367322 0.860646 -0.227968 0 0  0.280085 0.672501 0.047413 0 0  -0.011820 0.042940 0.968881 0 0  0 0 0 1 0') +
            m('tritan', '1.255528 -0.076749 -0.178779 0 0  -0.078411 0.930809 0.147602 0 0  0.004733 0.691367 0.303900 0 0  0 0 0 1 0') +
            '</defs></svg>';
        document.body.appendChild(wrap);
    }
    function setColorPreview(v) {
        colorPreview = v || '';
        ensureColorDefs();
        if (zoomer) zoomer.style.filter = colorPreview === 'gray' ? 'grayscale(1)' : colorPreview ? 'url(#kd-cb-' + colorPreview + ')' : '';
        const l = COLOR_PREVIEWS.filter(function (c) { return c[0] === colorPreview; })[0];
        OS.toast(colorPreview ? 'Color preview: ' + l[1] + '!' : 'Normal colors again!');
    }
    function colorPreviewMenu() { return COLOR_PREVIEWS.map(function (c) { return { label: c[1], checked: colorPreview === c[0], run: function () { setColorPreview(c[0]); } }; }); }
    // Print Preview: the pages exactly as they will print (real paper size, 100%, no gaps)
    function setPreview(on) { previewing = !!on; GAP = (previewing || printing) ? 0 : 28; applyView(); OS.toast(previewing ? 'Print Preview: the pages at their real printed size!' : 'Print Preview off!'); }
    window.BitbookPreview = { set: setPreview };
    if (document.fonts && document.fonts.ready) document.fonts.ready.then(paginateSoon);
    const pagesAdd = document.getElementById('pages-add-btn');
    if (pagesAdd) pagesAdd.addEventListener('click', function () { newPage(); });
    document.addEventListener('selectionchange', function () { if (ed.contains((window.getSelection() || {}).anchorNode || null)) pageList(); });
    if (tabsList) tabsList.addEventListener('click', function () { setTimeout(paginateSoon, 30); });
    document.addEventListener('keydown', function (e) {
        if (!office()) return;
        if (e.key === 'Escape' && prefs.full) { setFull(false); return; }
        const mod = e.metaKey || e.ctrlKey;
        if (mod && !e.shiftKey && !e.altKey && e.key.toLowerCase() === 'f') { e.preventDefault(); findDialog(false); }
    });
    setInterval(function () { if (office()) renderHead(); }, 30000);
    applyView();
    window.BitbookOneNote = { applyView: applyView, prefs: prefs, renderHead: renderHead, paginate: paginate };
})();
