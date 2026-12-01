/* Writeout Utensils: digital highlighters that you make. A highlighter is a drawn tool (marker, brush, lasso, stamp...) paired with a KEYDOWN STYLE, like the chip #C#text#, the
   colon style #:C:text: or the bang style !!#C#text#. Highlight words with it and the style is applied to them while the tool animates across the text. The result is the same
   Keydown formatting you would get by typing the tags, so it saves, prints and converts to Keydown text as usual. While highlighting is on, selecting text shows a "ready to mark" look. */
(function () {
    'use strict';
    var ed = document.getElementById('wysiwyg-canvas');
    if (!ed) return;
    var OS = window.OfficeShell || null;
    var KEYS = 'writeout_utensils', LIST = 'writeout_highlighters';
    var TINTS = [['red', '#ef4444'], ['orange', '#f97316'], ['gold', '#ea9f08'], ['yellow', '#ead708'], ['lime', '#84cc16'], ['green', '#10b981'], ['turquoise', '#30e5cd'], ['teal', '#06b6d4'], ['cyan', '#30d3e5'], ['blue', '#3b82f6'], ['purple', '#a855f7'], ['pink', '#ec4899'], ['slate', '#9ca3af']];
    // tool id, name, how it moves, what it throws off
    var U = [
        ['ch', 'Chisel marker', 'sweep', ''], ['fm', 'Fat marker', 'sweep', ''], ['ft', 'Felt tip', 'zig', ''], ['pc', 'Pencil', 'zig', 'dust'], ['cr', 'Crayon', 'zig', 'crumb'],
        ['cl', 'Chalk', 'zig', 'chalk'], ['wc', 'Watercolor', 'brush', 'drip'], ['dr', 'Dry brush', 'brush', 'bristle'], ['nn', 'Neon tube', 'sweep', 'spark'], ['gl', 'Glow pen', 'sweep', 'ring'],
        ['ha', 'Halo', 'sweep', 'ring'], ['ls', 'Lasso', 'lasso', ''], ['gf', 'Spotlight', 'sweep', 'spark'], ['sm', 'Stamp', 'stamp', 'splat'], ['tp', 'Washi tape', 'sweep', ''], ['sb', 'Scribble pen', 'zig', '']
    ];
    var ERASER = ['er', 'Eraser', 'zig', 'crumb'];
    var ART = {   // upright tools, tip at the bottom center (32, 60): {c} is the chosen color, {e} its darker edge
        ch: '<rect x="24" y="3" width="16" height="35" rx="5" fill="#3b4252"/><rect x="24" y="3" width="16" height="11" rx="5" fill="{c}"/><path d="M26 38h12l-2 11-4 11-4-11z" fill="{c}" stroke="{e}" stroke-width="1.2"/>',
        fm: '<rect x="19" y="3" width="26" height="34" rx="7" fill="#3b4252"/><rect x="19" y="3" width="26" height="12" rx="7" fill="{c}"/><path d="M22 37h20l-3 13-7 10-7-10z" fill="{c}" stroke="{e}" stroke-width="1.2"/>',
        ft: '<rect x="28" y="3" width="8" height="40" rx="3" fill="#3b4252"/><rect x="28" y="3" width="8" height="10" rx="3" fill="{c}"/><path d="M28 43h8l-4 17z" fill="{c}" stroke="{e}" stroke-width="1"/>',
        pc: '<rect x="27" y="2" width="10" height="7" rx="2" fill="#f4a3b5"/><rect x="27" y="9" width="10" height="34" fill="#f2c744"/><rect x="31" y="9" width="2" height="34" fill="#d9a92c"/><path d="M27 43h10l-5 17z" fill="#ecd2a8"/><path d="M29.8 54h4.4L32 60z" fill="{c}"/>',
        cr: '<rect x="26" y="8" width="12" height="46" rx="2" fill="{c}" stroke="{e}" stroke-width="1.2"/><rect x="26" y="20" width="12" height="16" fill="#fff" opacity=".55"/><path d="M26 54h12l-2 6h-8z" fill="{c}" stroke="{e}" stroke-width="1.2"/>',
        cl: '<rect x="27" y="6" width="10" height="50" rx="2" fill="#f3f1ea"/><rect x="27" y="6" width="10" height="9" fill="{c}"/><path d="M27 56l3 3 2-1 3 2 2-4z" fill="#f3f1ea"/>',
        wc: '<rect x="29" y="2" width="6" height="32" rx="3" fill="#8a5a33"/><rect x="26.5" y="34" width="11" height="11" rx="2" fill="#b9bfca"/><path d="M26.5 45h11c0 8-3 12-5.5 15-2.5-3-5.5-7-5.5-15z" fill="{c}" stroke="{e}" stroke-width="1"/>',
        dr: '<rect x="29" y="2" width="6" height="30" rx="3" fill="#8a5a33"/><rect x="21" y="32" width="22" height="10" rx="2" fill="#b9bfca"/><path d="M21 42h22l-1 17h-20z" fill="{c}" stroke="{e}" stroke-width="1"/><path d="M26 44v14M32 44v15M38 44v14" stroke="{e}" stroke-width="1" opacity=".6"/>',
        nn: '<rect x="28" y="3" width="8" height="48" rx="4" fill="{c}" opacity=".9"/><rect x="30" y="5" width="2.5" height="44" rx="1.2" fill="#fff" opacity=".7"/><path d="M28 51h8l-4 9z" fill="#3b4252"/>',
        gl: '<rect x="27" y="3" width="10" height="42" rx="4" fill="#3b4252"/><rect x="27" y="3" width="10" height="12" rx="4" fill="{c}"/><path d="M27 45h10l-5 15z" fill="#d7dbe6"/><circle cx="32" cy="58" r="3.5" fill="{c}"/>',
        ha: '<rect x="28" y="3" width="8" height="40" rx="3" fill="#3b4252"/><rect x="28" y="3" width="8" height="10" rx="3" fill="{c}"/><path d="M28 43h8l-4 15z" fill="#d7dbe6"/><ellipse cx="32" cy="58" rx="12" ry="3.6" fill="none" stroke="{c}" stroke-width="2"/>',
        ls: '<ellipse cx="32" cy="22" rx="16" ry="14" fill="none" stroke="{c}" stroke-width="4"/><ellipse cx="32" cy="22" rx="16" ry="14" fill="none" stroke="{e}" stroke-width="1" stroke-dasharray="3 3"/><path d="M32 36c-4 8 4 14 0 24" fill="none" stroke="{c}" stroke-width="4" stroke-linecap="round"/>',
        gf: '<rect x="23" y="2" width="18" height="28" rx="4" fill="#4a5262"/><rect x="23" y="2" width="18" height="8" rx="4" fill="{c}"/><path d="M20 30h24l5 24h-34z" fill="#5d667a"/><path d="M17 54h30l-3 6H20z" fill="{c}" opacity=".9"/>',
        sm: '<circle cx="32" cy="11" r="9" fill="#8b5a2b"/><rect x="28" y="19" width="8" height="18" fill="#a2703a"/><rect x="14" y="37" width="36" height="13" rx="4" fill="#6b4423"/><rect x="14" y="50" width="36" height="9" rx="3" fill="{c}" stroke="{e}" stroke-width="1.2"/>',
        tp: '<circle cx="32" cy="26" r="22" fill="{c}" stroke="{e}" stroke-width="1.4"/><circle cx="32" cy="26" r="9" fill="#fff" opacity=".85"/><circle cx="32" cy="26" r="15" fill="none" stroke="#fff" stroke-opacity=".5" stroke-dasharray="2 3"/><path d="M28 47h12l-2 13h-8z" fill="{c}" stroke="{e}" stroke-width="1.2"/>',
        sb: '<rect x="27" y="2" width="10" height="42" rx="4" fill="#2e3340"/><rect x="35" y="6" width="3" height="14" rx="1.5" fill="#9aa3b5"/><path d="M27 44h10l-5 16z" fill="#8b93a5"/><circle cx="32" cy="59" r="2" fill="{c}"/>',
        er: '<rect x="17" y="14" width="30" height="40" rx="6" fill="#f4a3b5"/><rect x="17" y="14" width="30" height="14" rx="6" fill="#4f7cd1"/><rect x="17" y="40" width="30" height="14" rx="5" fill="#ee8aa2"/>'
    };
    var toolOf = function (id) { return id === 'er' ? ERASER : (U.filter(function (x) { return x[0] === id; })[0] || U[0]); };
    var el = function (t, c, h) { var e = document.createElement(t); if (c) e.className = c; if (h != null) e.innerHTML = h; return e; };
    var esc = function (s) { return String(s == null ? '' : s).replace(/[&<>"]/g, function (c) { return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]; }); };
    var save = function () { try { if (typeof autoSaveCanvasContent === 'function') autoSaveCanvasContent(); } catch (e) { } };
    // colors: the tool is tinted like the style it applies
    function rgbOf(c) { var m = /rgba?\(([\d.]+)[ ,]+([\d.]+)[ ,]+([\d.]+)(?:[ ,\/]+([\d.]+%?))?/.exec(c || ''); if (m) return [+m[1], +m[2], +m[3], m[4] == null ? 1 : (/%$/.test(m[4]) ? parseFloat(m[4]) / 100 : +m[4])]; m = /^#([0-9a-f]{6})$/i.exec(c || ''); return m ? [parseInt(m[1].slice(0, 2), 16), parseInt(m[1].slice(2, 4), 16), parseInt(m[1].slice(4, 6), 16), 1] : null; }
    var hex = function (r) { return '#' + r.slice(0, 3).map(function (v) { return ('0' + Math.round(Math.max(0, Math.min(255, v))).toString(16)).slice(-2); }).join(''); };
    function edgeOf(c) { var r = rgbOf(c); return r ? hex([r[0] * 0.72, r[1] * 0.72, r[2] * 0.72]) : '#555555'; }
    function art(id, tint, w) { var c = tint || '#3b82f6'; return '<svg viewBox="0 0 64 64" width="' + (w || 44) + '" height="' + (w || 44) + '" aria-hidden="true">' + ART[id].replace(/\{c\}/g, c).replace(/\{e\}/g, edgeOf(c)) + '</svg>'; }

    /* ---------- the highlighters you make ---------- */
    // { id, name, tool, tint, s: { syn, tag, cls, pre, post, sample } }  (s = the Keydown style it applies)
    var hls = [], st = Object.assign({ cur: '', speed: 1, anim: true }, (function () { try { return JSON.parse(localStorage.getItem(KEYS) || '{}') || {}; } catch (e) { return {}; } })());
    st.on = false;
    try { hls = (JSON.parse(localStorage.getItem(LIST) || '[]') || []).filter(function (h) { return h && h.id && h.s; }); } catch (e) { hls = []; }
    var keep = function () { try { localStorage.setItem(KEYS, JSON.stringify({ cur: st.cur, speed: st.speed, anim: st.anim })); localStorage.setItem(LIST, JSON.stringify(hls)); } catch (e) { } };
    var hlOf = function (id) { return hls.filter(function (h) { return h.id === id; })[0] || null; };
    var curHl = function () { return st.cur === 'eraser' ? null : (hlOf(st.cur) || hls[0] || null); };
    function tintNow() { var h = curHl(); return st.cur === 'eraser' ? '#f4a3b5' : (h && h.tint) || '#3b82f6'; }
    // what a style looks like: its real element (or the Keydown sample drawn by the converter)
    function sampleHtml(s, word) {
        var w = esc(word || 'Sample');
        try { if (s.tag && s.cls != null && s.cls !== '') return '<' + s.tag + ' class="' + esc(s.cls) + '" spellcheck="false">' + w + '</' + s.tag + '>'; } catch (e) { }
        try { if (window.kdDoc && s.pre != null) return window.kdDoc.inlineHtml(s.pre + (word || 'Sample') + s.post); } catch (e) { }
        return w;
    }
    // a style's own color: read it from the drawn sample (fill, else border, else text color)
    function autoTint(s) {
        var box = el('div'); box.style.cssText = 'position:fixed;left:-9999px;top:0;visibility:hidden'; box.innerHTML = sampleHtml(s); document.body.appendChild(box);
        var out = '#3b82f6';
        try {
            var t = box.querySelector('[class]') || box.firstElementChild;
            if (t) {
                var cs = getComputedStyle(t), cand = [rgbOf(cs.backgroundColor), parseFloat(cs.borderTopWidth) > 0 ? rgbOf(cs.borderTopColor) : null, rgbOf(cs.color)].filter(function (r) { return r && r[3] > 0.2; }), best = null, bs = -1;
                cand.forEach(function (r) { var sc = (Math.max(r[0], r[1], r[2]) - Math.min(r[0], r[1], r[2])) + Math.max(r[0], r[1], r[2]) * 0.15; if (sc > bs) { bs = sc; best = r; } });
                if (best) out = hex(best);
            }
        } catch (e) { }
        box.remove(); return out;
    }
    var starting = false;
    // a few starting highlighters, built from real Keydown styles (looked up by their syntax)
    function seed() {
        if (hls.length || starting || !window.kdDoc || !window.kdDoc.styleCategories) return;
        starting = true;
        var want = [['#C#text#', 'Cyan chip', 'ch'], ['#:C:text:', 'Cyan colon', 'fm'], ['!!#C#text#', 'Cyan bang', 'nn'], ['#PK#text#', 'Pink chip', 'cr'], ['#G#text#', 'Green chip', 'wc'], ['#B#text#', 'Blue chip', 'gl']];
        try {
            var all = []; window.kdDoc.styleCategories().forEach(function (c) { c.styles.forEach(function (x) { all.push(x); }); });
            want.forEach(function (w) {
                var x = all.filter(function (y) { return (y.open + 'text' + y.close) === w[0]; })[0];
                if (x) { var s = { syn: w[0], tag: x.tag, cls: x.cls, pre: x.open, post: x.close }; hls.push({ id: 'h' + Math.random().toString(36).slice(2, 8), name: w[1], tool: w[2], tint: autoTint(s), s: s }); }
            });
        } catch (e) { }
        starting = false;
        if (hls.length) { if (!st.cur) st.cur = hls[0].id; keep(); refresh(); }
    }

    /* ---------- the "ready to mark" look while you select ---------- */
    var prep = el('div', 'wu-prep'); prep.setAttribute('aria-hidden', 'true'); document.body.appendChild(prep);
    var prepRaf = 0;
    function lineRects(range) {
        var rs = [].slice.call(range.getClientRects()).filter(function (r) { return r.width > 1.5 && r.height > 4; }).sort(function (a, b) { return a.top - b.top || a.left - b.left; });
        var lines = [];
        rs.forEach(function (r) {
            var cy = r.top + r.height / 2, L = null;
            for (var i = 0; i < lines.length; i++) { if (Math.abs((lines[i].top + lines[i].bottom) / 2 - cy) < Math.min(lines[i].bottom - lines[i].top, r.height) * 0.6) { L = lines[i]; break; } }
            if (L) { L.left = Math.min(L.left, r.left); L.right = Math.max(L.right, r.right); L.top = Math.min(L.top, r.top); L.bottom = Math.max(L.bottom, r.bottom); } else lines.push({ left: r.left, right: r.right, top: r.top, bottom: r.bottom });
        });
        return lines;
    }
    function selRange() { var s = window.getSelection(); if (!s || !s.rangeCount || s.isCollapsed || !ed.contains(s.anchorNode) || !ed.contains(s.focusNode)) return null; return s.getRangeAt(0); }
    function drawPrep() {
        prepRaf = 0; prep.textContent = '';
        if (!st.on) return;
        var r = selRange(); if (!r) return;
        var tn = tintNow(), c = [tn, edgeOf(tn)];
        lineRects(r).forEach(function (l, i) {
            var b = el('i', 'wu-prep-bar'); b.style.cssText = 'left:' + (l.left - 2) + 'px;top:' + (l.top - 1) + 'px;width:' + (l.right - l.left + 4) + 'px;height:' + (l.bottom - l.top + 2) + 'px;--c:' + c[1] + ';--e:' + c[2] + ';animation-delay:' + (i * 40) + 'ms';
            prep.appendChild(b);
        });
    }
    var drawSoon = function () { if (!prepRaf) prepRaf = requestAnimationFrame(drawPrep); };
    document.addEventListener('selectionchange', function () { if (st.on) drawSoon(); });
    window.addEventListener('scroll', function () { if (st.on) drawSoon(); }, true);
    window.addEventListener('resize', function () { if (st.on) drawSoon(); });

    /* ---------- applying a Keydown style to the selection ---------- */
    var banned = function (n) { var e = n.nodeType === 1 ? n : n.parentNode; return !e || !e.closest || !!e.closest('.wo-toc, .wo-footnotes, .wo-fn-ref, .wo-merge, [contenteditable="false"]:not(#wysiwyg-canvas)'); };
    function textNodesIn(range) {
        var out = [], root = range.commonAncestorContainer.nodeType === 1 ? range.commonAncestorContainer : range.commonAncestorContainer.parentNode;
        var w = document.createTreeWalker(root, NodeFilter.SHOW_TEXT, { acceptNode: function (n) { return range.intersectsNode(n) && n.nodeValue.trim() && !banned(n) ? NodeFilter.FILTER_ACCEPT : NodeFilter.FILTER_REJECT; } });
        var n; while ((n = w.nextNode())) out.push(n);
        return out;
    }
    var hasStyle = function (e) { if (!e || e === ed || e.nodeType !== 1 || !e.classList) return false; return hls.some(function (h) { return h.s.cls && h.s.cls.split(/\s+/).every(function (c) { return e.classList.contains(c); }); }); };
    // style elements (one per text piece, so a selection over several lines or paragraphs works)
    function styleRange(range, s) {
        var made = [];
        textNodesIn(range).forEach(function (n) {
            var node = n, start = 0, end = n.nodeValue.length;
            if (n === range.startContainer) start = range.startOffset;
            if (n === range.endContainer) end = range.endOffset;
            if (end <= start) return;
            if (end < node.nodeValue.length) node.splitText(end);
            if (start > 0) node = node.splitText(start);
            var p = node.parentNode, old = hasStyle(p) && p.textContent === node.nodeValue ? p : null;
            var e = document.createElement(s.tag || 'span'); if (s.cls) e.className = s.cls; e.setAttribute('spellcheck', 'false');
            if (old) { old.parentNode.insertBefore(e, old); e.appendChild(node); old.remove(); } else { p.insertBefore(e, node); e.appendChild(node); }
            made.push(e);
        });
        return made;
    }
    // styles that are not a plain element (some Poolside and docs styles) are typed in as their tags and formatted like Recall does
    function typeStyle(range, s) {
        var sel = window.getSelection(); sel.removeAllRanges(); sel.addRange(range);
        var txt = range.toString();
        document.execCommand('insertText', false, s.pre + txt + s.post);
        try { if (window.kdDoc) window.kdDoc.formatLine(ed); } catch (e) { }
        return [];
    }
    function unstyle(range) {
        var out = [];
        [].slice.call(ed.querySelectorAll('[class]')).forEach(function (m) { if (hasStyle(m) && range.intersectsNode(m)) out.push(m); });
        return out;
    }
    function unwrap(m) { var p = m.parentNode; if (!p) return; while (m.firstChild) p.insertBefore(m.firstChild, m); m.remove(); p.normalize(); }

    /* ---------- the tool and its animation ---------- */
    var TILT = 28;
    function makeTool(u, tint) {
        var t = el('div', 'wu-tool wu-t-' + u[0]);
        t.innerHTML = art(u[0], tint, 64) + '<i class="wu-tip"></i>' + (u[0] === 'gf' ? '<i class="wu-beam"></i>' : '');
        document.body.appendChild(t); return t;
    }
    function tipPos(t) { var r = t.querySelector('.wu-tip').getBoundingClientRect(); return [r.left, r.top]; }
    function pose(x, y, rot, sc) { return 'translate(' + x.toFixed(1) + 'px,' + y.toFixed(1) + 'px) rotate(' + (rot == null ? TILT : rot) + 'deg) scale(' + (sc || 1) + ')'; }
    function path(kind, l, dur, u) {
        var h = l.bottom - l.top, cy = l.top + h * (u[0] === 'ch' || u[0] === 'fm' || u[0] === 'tp' ? 0.62 : u[0] === 'er' ? 0.55 : 0.78), x0 = l.left - 8, x1 = l.right + 4, w = x1 - x0, k = [], i, n;
        if (kind === 'sweep') { n = 6; for (i = 0; i <= n; i++) k.push({ transform: pose(x0 + w * i / n, cy + Math.sin(i * 1.7) * 1.6, TILT + Math.sin(i) * 2), offset: i / n }); }
        else if (kind === 'brush') { n = Math.max(6, Math.round(w / 26)); for (i = 0; i <= n; i++) k.push({ transform: pose(x0 + w * i / n, cy + Math.sin(i * 0.9) * 3.5, TILT + Math.sin(i * 0.9) * 9), offset: i / n }); }
        else if (kind === 'zig') { n = Math.max(6, Math.round(w / 14)); var a = Math.min(h * 0.34, 6); for (i = 0; i <= n; i++) k.push({ transform: pose(x0 + w * i / n, cy + (i % 2 ? -a : a), TILT + (i % 2 ? -4 : 4)), offset: i / n }); }
        else if (kind === 'lasso') { n = 28; var rx = w / 2 + 12, ry = h / 2 + 11, mx = (l.left + l.right) / 2, my = l.top + h / 2; for (i = 0; i <= n; i++) { var ang = Math.PI * 1.1 + (Math.PI * 2.3) * i / n; k.push({ transform: pose(mx + rx * Math.cos(ang), my + ry * Math.sin(ang), TILT + 18 * Math.sin(ang)), offset: i / n }); } }
        return k;
    }
    var clamp = function (v, a, b) { return Math.max(a, Math.min(b, v)); };
    function spawn(kind, x, y, c) {
        var p = el('i', 'wu-p wu-p-' + kind);
        var dx = (Math.random() - 0.5) * 26, dy;
        p.style.cssText = 'left:' + x + 'px;top:' + y + 'px;--c:' + c[1] + ';--dx:' + dx + 'px;';
        if (kind === 'drip') { dy = 24 + Math.random() * 22; p.style.setProperty('--dx', (Math.random() - 0.5) * 6 + 'px'); } else if (kind === 'spark' || kind === 'ring') dy = -16 - Math.random() * 16; else dy = 10 + Math.random() * 18;
        p.style.setProperty('--dy', dy + 'px'); document.body.appendChild(p);
        setTimeout(function () { p.remove(); }, 900);
    }
    var playing = 0;
    function perform(range, marks, u, erasing, tint) {
        var lines = lineRects(range), c = [tint, edgeOf(tint)], sp = st.speed || 1;
        if (!lines.length) return Promise.resolve();
        var anim = st.anim && !window.matchMedia('(prefers-reduced-motion: reduce)').matches;
        if (!anim) { marks.forEach(function (m) { m.classList.add('wu-settle'); }); return Promise.resolve(); }
        var tool = makeTool(u, tint), t = 0, plan = [];
        lines.forEach(function (l) {
            var w = l.right - l.left, dur = u[2] === 'stamp' ? 520 / sp : clamp(w / (0.8 * sp), 260 / sp, 1300 / sp);
            plan.push({ l: l, start: t, dur: dur }); t += dur + 90 / sp;
        });
        // each mark is uncovered as the tool passes it
        marks.forEach(function (m) {
            var r = m.getClientRects()[0]; if (!r) return;
            var cy = r.top + r.height / 2, best = plan[0];
            plan.forEach(function (p) { if (Math.abs((p.l.top + p.l.bottom) / 2 - cy) < Math.abs((best.l.top + best.l.bottom) / 2 - cy)) best = p; });
            var lw = Math.max(1, best.l.right - best.l.left), fr = clamp((r.left - best.l.left) / lw, 0, 1), fw = clamp(r.width / lw, 0.04, 1);
            if (erasing) { m.style.setProperty('--wu-d', Math.round(best.dur * fw) + 'ms'); m.style.setProperty('--wu-l', Math.round(best.start + best.dur * fr) + 'ms'); m.classList.add('wu-out'); return; }
            m.style.setProperty('--wu-d', Math.round(u[2] === 'stamp' ? 200 : best.dur * fw) + 'ms'); m.style.setProperty('--wu-l', Math.round(u[2] === 'stamp' ? best.start + 250 / sp : best.start + best.dur * fr) + 'ms');
            m.classList.add(u[2] === 'stamp' ? 'wu-pop' : 'wu-rev');
            m.addEventListener('animationend', function f(e) { if (e.target !== m) return; m.removeEventListener('animationend', f); m.classList.remove('wu-rev', 'wu-pop'); m.style.removeProperty('--wu-d'); m.style.removeProperty('--wu-l'); if (!m.getAttribute('style')) m.removeAttribute('style'); m.classList.add('wu-settle'); setTimeout(function () { m.classList.remove('wu-settle'); if (!m.getAttribute('class')) m.removeAttribute('class'); save(); }, 700); });
        });
        tool.style.setProperty('--c', c[1]);
        var i = 0;
        return new Promise(function (done) {
            function next() {
                if (i >= plan.length) { finish(); return; }
                var p = plan[i++], keys;
                if (u[2] === 'stamp') {
                    var cx = (p.l.left + p.l.right) / 2, cy = (p.l.top + p.l.bottom) / 2 + 6;
                    keys = [{ transform: pose(cx, cy - 90, -6, 1.15), offset: 0 }, { transform: pose(cx, cy - 90, -6, 1.15), offset: 0.15 }, { transform: pose(cx, cy, 0, 1), offset: 0.5 }, { transform: pose(cx, cy, 0, 0.94), offset: 0.62 }, { transform: pose(cx, cy - 40, -4, 1.08), offset: 1 }];
                    setTimeout(function () { for (var s = 0; s < 8; s++) spawn('splat', cx + (Math.random() - 0.5) * 40, cy, c); }, p.dur * 0.5);
                } else keys = path(u[2], p.l, p.dur, u);
                var a = tool.animate(keys, { duration: p.dur, easing: u[2] === 'lasso' ? 'ease-in-out' : 'linear', fill: 'forwards' });
                var iv = u[3] && u[2] !== 'stamp' ? setInterval(function () { var q = tipPos(tool); spawn(u[3], q[0], q[1], c); }, u[3] === 'ring' ? 130 : 45) : 0;
                a.onfinish = function () { if (iv) clearInterval(iv); setTimeout(next, 90 / sp); };
            }
            function finish() {
                var last = tool.getAnimations().slice(-1)[0], q = tipPos(tool);
                tool.animate([{ opacity: 1, transform: pose(q[0], q[1]) }, { opacity: 0, transform: pose(q[0] + 36, q[1] - 46, TILT + 22) }], { duration: 320, easing: 'ease-in', fill: 'forwards' }).onfinish = function () { tool.remove(); done(); };
            }
            // the tool arrives from the top corner of the first line
            var f = plan[0].l; tool.style.opacity = '0';
            tool.animate([{ opacity: 0, transform: pose(f.left - 60, f.top - 70, TILT + 20) }, { opacity: 1, transform: pose(f.left - 8, (f.top + f.bottom) / 2, TILT) }], { duration: 220 / sp, easing: 'cubic-bezier(.2,.9,.3,1)', fill: 'forwards' }).onfinish = function () { tool.style.opacity = ''; next(); };
        });
    }
    function applyNow() {
        if (!st.on || playing) return;
        var r = selRange(); if (!r) return;
        var erasing = st.cur === 'eraser', h = curHl();
        if (!erasing && !h) { OS && OS.toast && OS.toast('Make a highlighter first with New Highlighter!'); return; }
        var range = r.cloneRange(), u = erasing ? ERASER : toolOf(h.tool), tint = tintNow(), marks;
        if (erasing) { marks = unstyle(range); if (!marks.length) { OS && OS.toast && OS.toast('No highlighter styles there to erase!'); return; } }
        else marks = h.s.tag && h.s.cls != null && h.s.cls !== '' ? styleRange(range, h.s) : typeStyle(range, h.s);
        var lines = lineRects(range);
        window.getSelection().removeAllRanges(); prep.textContent = '';
        var quiet = !st.anim || (window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches);
        if (quiet || !lines.length) { if (erasing) marks.forEach(unwrap); save(); return; }
        playing++;
        perform(range, marks, u, erasing, tint).then(function () { if (erasing) marks.forEach(unwrap); playing--; save(); });
    }
    document.addEventListener('pointerup', function (e) {
        if (!st.on || (e.target.closest && e.target.closest('#os-ribbon, #tw-tray, #tw-pill, .wu-dock, .wu-dlg, .os-menu, .os-dlg'))) return;
        setTimeout(applyNow, 20);
    });
    document.addEventListener('keydown', function (e) {
        if (!st.on || (e.target.closest && e.target.closest('.wu-dlg'))) return;
        if (e.key === 'Escape') { setOn(false); return; }
        if ((e.key === 'Enter' || e.key === 'm' || e.key === 'M') && !e.metaKey && !e.ctrlKey && selRange()) { e.preventDefault(); applyNow(); }
    }, true);

    /* ---------- the highlighter maker ---------- */
    var dlg = null;
    function closeMaker() { if (!dlg) return; var d = dlg; dlg = null; document.removeEventListener('keydown', d._esc, true); d.classList.add('out'); setTimeout(function () { d.remove(); }, 200); }
    function entryToStyle(e) {
        var pre, post;
        if (e.open != null) { pre = e.open; post = e.close || ''; }
        else { var i = e.syn.indexOf('Text'); if (i < 0) i = e.syn.indexOf('text'); if (i < 0) return null; pre = e.syn.slice(0, i); post = e.syn.slice(i + 4); }
        return { syn: e.syn, tag: e.cls != null && e.tag ? e.tag : '', cls: e.cls != null && e.tag ? e.cls : '', pre: pre, post: post, sample: e.sample };
    }
    function openMaker(editId) {
        closeMaker();
        var cur = editId ? hlOf(editId) : null;
        var draft = cur ? JSON.parse(JSON.stringify(cur)) : { id: 'h' + Math.random().toString(36).slice(2, 8), name: '', tool: 'ch', tint: '', s: null };
        var autoOn = !draft.tint || !cur;
        var back = el('div', 'wu-dlg'), box = el('div', 'wu-dlg-box'); back.appendChild(box); document.body.appendChild(back); dlg = back;
        back._esc = function (e) { if (e.key === 'Escape') { e.stopPropagation(); closeMaker(); } };
        document.addEventListener('keydown', back._esc, true);
        back.addEventListener('mousedown', function (e) { if (e.target === back) closeMaker(); });
        box.innerHTML = '<h3>' + (cur ? 'Edit highlighter' : 'New highlighter') + '</h3><p class="wu-sub">A highlighter is a tool plus a Keydown style. Pick a tool, then the style it paints on your words!</p>' +
            '<label class="wu-lab">Name</label><input class="wu-in" id="wu-name" maxlength="30" placeholder="My cyan chip" spellcheck="false">' +
            '<label class="wu-lab">Tool</label><div class="wu-tools"></div>' +
            '<label class="wu-lab">Keydown style <span>(search by name, color or syntax, like #C#text# or #:C:text:)</span></label><input class="wu-in" id="wu-q" placeholder="Search styles..." spellcheck="false" autocomplete="off">' +
            '<div class="wu-res"><p class="wu-sub">Loading every Keydown style...</p></div><div class="wu-pick"></div>' +
            '<label class="wu-lab">Tool color</label><div class="wu-tints"></div>' +
            '<div class="wu-btns"><button type="button" class="wu-b" id="wu-cancel">Cancel</button><button type="button" class="wu-b pri" id="wu-save">Save highlighter</button></div>';
        var nameIn = box.querySelector('#wu-name'), q = box.querySelector('#wu-q'), res = box.querySelector('.wu-res'), pick = box.querySelector('.wu-pick');
        nameIn.value = draft.name;
        var toolsEl = box.querySelector('.wu-tools'), tintsEl = box.querySelector('.wu-tints');
        function paintTools() { toolsEl.innerHTML = ''; U.forEach(function (u) { var b = el('button', 'wu-tc' + (draft.tool === u[0] ? ' on' : ''), '<span>' + art(u[0], draft.tint || '#3b82f6', 38) + '</span><i>' + u[1] + '</i>'); b.type = 'button'; b.onclick = function () { draft.tool = u[0]; paintTools(); }; toolsEl.appendChild(b); }); }
        function paintTints() {
            tintsEl.innerHTML = ''; var a = el('button', 'wu-tt auto' + (autoOn ? ' on' : ''), 'Match style'); a.type = 'button'; a.onclick = function () { autoOn = true; if (draft.s) draft.tint = autoTint(draft.s); paintTints(); paintTools(); }; tintsEl.appendChild(a);
            TINTS.forEach(function (t) { var b = el('button', 'wu-tt' + (!autoOn && draft.tint === t[1] ? ' on' : '')); b.type = 'button'; b.title = t[0]; b.style.background = t[1]; b.onclick = function () { autoOn = false; draft.tint = t[1]; paintTints(); paintTools(); }; tintsEl.appendChild(b); });
        }
        function paintPick() { pick.innerHTML = draft.s ? '<span class="wu-sub">Chosen style:</span> <span class="wu-prev">' + sampleHtml(draft.s, 'Highlighted words') + '</span> <code>' + esc(draft.s.syn) + '</code>' : '<span class="wu-sub">No style chosen yet: click one above!</span>'; }
        var idx = null;
        function paintRes() {
            if (!idx) return;
            var words = q.value.toLowerCase().split(/\s+/).filter(Boolean), out = [];
            for (var i = 0; i < idx.length && out.length < 40; i++) { var e = idx[i]; if (!e.hay || e.src === 'docs' && !e.cls) continue; var ok = true; for (var k = 0; k < words.length; k++) if (e.hay.indexOf(words[k]) < 0) { ok = false; break; } if (ok && entryToStyle(e)) out.push(e); }
            res.innerHTML = '';
            if (!out.length) { res.innerHTML = '<p class="wu-sub">Nothing matches that, try another word!</p>'; return; }
            out.forEach(function (e) {
                var s = entryToStyle(e), b = el('button', 'wu-r' + (draft.s && draft.s.syn === s.syn ? ' on' : ''), '<span class="wu-rp">' + sampleHtml(s, 'Sample') + '</span><b>' + esc(e.name) + '</b><i>' + esc(e.cat || '') + '</i><code>' + esc(s.syn) + '</code>');
                b.type = 'button'; b.onclick = function () { draft.s = s; if (autoOn) draft.tint = autoTint(s); if (!nameIn.value.trim()) nameIn.value = e.name; paintRes(); paintPick(); paintTools(); paintTints(); };
                res.appendChild(b);
            });
        }
        q.addEventListener('input', paintRes);
        if (window.kdDoc && window.kdDoc.recallIndex) window.kdDoc.recallIndex(function (list) { idx = list || []; paintRes(); }); else res.innerHTML = '<p class="wu-sub">The style list is not available.</p>';
        box.querySelector('#wu-cancel').onclick = closeMaker;
        box.querySelector('#wu-save').onclick = function () {
            if (!draft.s) { OS && OS.toast && OS.toast('Pick a Keydown style first!'); return; }
            draft.name = (nameIn.value || '').trim().slice(0, 30) || 'My highlighter';
            if (!draft.tint) draft.tint = autoTint(draft.s);
            var i = hls.map(function (h) { return h.id; }).indexOf(draft.id);
            if (i >= 0) hls[i] = draft; else hls.push(draft);
            st.cur = draft.id; keep(); closeMaker(); refresh(); if (!st.on) setOn(true);
        };
        paintTools(); paintTints(); paintPick(); setTimeout(function () { nameIn.focus(); }, 60);
    }
    function removeHl(id) { hls = hls.filter(function (h) { return h.id !== id; }); if (st.cur === id) st.cur = hls[0] ? hls[0].id : ''; keep(); refresh(); }

    /* ---------- mode, cursor and the ribbon pieces ---------- */
    var curStyle = el('style'); curStyle.id = 'wu-cursor'; document.head.appendChild(curStyle);
    function paintMode() {
        var tn = tintNow(), tool = st.cur === 'eraser' ? 'er' : (curHl() || { tool: 'ch' }).tool;
        var svg = '<svg xmlns="http://www.w3.org/2000/svg" width="60" height="40" viewBox="-16 0 96 64"><g transform="rotate(' + TILT + ' 32 60)">' + ART[tool].replace(/\{c\}/g, tn).replace(/\{e\}/g, edgeOf(tn)) + '</g></svg>';
        curStyle.textContent = 'body.wu-on #wysiwyg-canvas{cursor:url("data:image/svg+xml,' + encodeURIComponent(svg) + '") 30 37, crosshair !important}body.wu-on{--wu-c:' + tn + ';--wu-e:' + edgeOf(tn) + '}';
    }
    var pickers = [], dock = null;
    function refresh() { pickers.forEach(function (p) { p(); }); if (st.on) paintMode(); }
    function buildDock() {
        dock = el('div', 'wu-dock'); document.body.appendChild(dock);
        pickers.push(paintDock); paintDock();
    }
    function paintDock() {
        if (!dock) return; dock.innerHTML = '';
        hls.forEach(function (h) {
            var b = el('button', 'wu-dk' + (st.cur === h.id ? ' on' : ''), '<span>' + art(h.tool, h.tint, 30) + '</span><em>' + sampleHtml(h.s, esc(h.name).slice(0, 14)) + '</em>'); b.type = 'button'; b.title = h.name + ': ' + h.s.syn;
            b.onclick = function () { st.cur = h.id; keep(); refresh(); }; dock.appendChild(b);
        });
        var add = el('button', 'wu-dk add', '+<em>New</em>'); add.type = 'button'; add.title = 'Make a new highlighter'; add.onclick = function () { openMaker(); }; dock.appendChild(add);
        var er = el('button', 'wu-dk' + (st.cur === 'eraser' ? ' on' : ''), '<span>' + art('er', '#f4a3b5', 30) + '</span><em>Eraser</em>'); er.type = 'button'; er.title = 'Select highlighted words to take their style away'; er.onclick = function () { st.cur = 'eraser'; keep(); refresh(); }; dock.appendChild(er);
        var done = el('button', 'wu-dk-done', 'Done'); done.type = 'button'; done.onclick = function () { setOn(false); }; dock.appendChild(done);
    }
    function dropDock() { if (!dock) return; var d = dock; dock = null; pickers = pickers.filter(function (p) { return p !== paintDock; }); d.classList.add('out'); setTimeout(function () { d.remove(); }, 220); }
    function setOn(v) {
        seed();
        if (v && !hls.length && !window.kdDoc) { OS && OS.toast && OS.toast('Keydown styles are still loading, try again in a moment!'); return; }
        st.on = !!v; document.body.classList.toggle('wu-on', st.on); prep.textContent = '';
        if (st.on && !dock) buildDock(); else if (!st.on) dropDock();
        if (st.on) { paintMode(); var h = curHl(); if (OS && OS.toast) OS.toast(h ? 'Select words to paint them with ' + h.name + '! Esc stops.' : 'Make a highlighter first!'); }
        refresh(); if (OS && OS.sync) OS.sync();
    }
    function buildPicker(c) {
        c.classList.add('wu-desk-row'); seed();
        var row = el('div', 'wu-cards'); c.appendChild(row);
        function paint() {
            row.innerHTML = '';
            hls.forEach(function (h) {
                var b = el('div', 'wu-card' + (st.cur === h.id ? ' on' : '')); b.setAttribute('role', 'button'); b.tabIndex = 0; b.title = h.name + ' (' + h.s.syn + ')';
                b.innerHTML = '<span class="wu-art">' + art(h.tool, h.tint, 40) + '</span><b>' + esc(h.name) + '</b><span class="wu-sam">' + sampleHtml(h.s, 'Sample') + '</span><u class="wu-edit" title="Edit">&#9998;</u><u class="wu-del" title="Delete">&times;</u>';
                b.addEventListener('click', function (e) {
                    if (e.target.closest('.wu-del')) { if (confirm('Delete the highlighter "' + h.name + '"?')) removeHl(h.id); return; }
                    if (e.target.closest('.wu-edit')) { openMaker(h.id); return; }
                    st.cur = h.id; keep(); refresh(); if (!st.on) setOn(true);
                    b.classList.remove('hi'); void b.offsetWidth; b.classList.add('hi');
                });
                row.appendChild(b);
            });
            var er = el('button', 'wu-card' + (st.cur === 'eraser' ? ' on' : ''), '<span class="wu-art">' + art('er', '#f4a3b5', 40) + '</span><b>Eraser</b><span class="wu-sam">takes styles off</span>'); er.type = 'button';
            er.onclick = function () { st.cur = 'eraser'; keep(); refresh(); if (!st.on) setOn(true); }; row.appendChild(er);
            if (!hls.length) row.insertBefore(el('p', 'wu-empty', 'No highlighters yet. Press New Highlighter to make one!'), row.firstChild);
        }
        pickers.push(paint); paint();
    }
    function buildMotion(c) {
        var w = el('div', 'wu-motion');
        var seg = el('div', 'wu-seg'); [['Slow', 0.6], ['Normal', 1], ['Fast', 1.8]].forEach(function (s) { var b = el('button', '', s[0]); b.type = 'button'; b.addEventListener('click', function () { st.speed = s[1]; keep(); refresh(); }); seg.appendChild(b); });
        var lab = el('label', 'wu-chk', '<input type="checkbox"><span>Animated tools</span>'); var cb = lab.querySelector('input'); cb.checked = !!st.anim; cb.addEventListener('change', function () { st.anim = cb.checked; keep(); });
        w.append(seg, lab); c.appendChild(w);
        pickers.push(function () { [].forEach.call(seg.children, function (b, i) { b.classList.toggle('on', [0.6, 1, 1.8][i] === st.speed); }); cb.checked = !!st.anim; });
    }
    window.WriteoutUtensils = { toggle: function () { setOn(!st.on); }, on: function () { return st.on; }, make: function () { openMaker(); }, buildPicker: buildPicker, buildMotion: buildMotion, state: st, list: function () { return hls.slice(); }, apply: applyNow };
})();
