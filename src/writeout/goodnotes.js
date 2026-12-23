/* =====================================================================
   Notebook tools for Writeout's Ink Drawing, in the spirit of GoodNotes:
     Lasso        draw a loop around strokes, then move them, resize them (drag the corner dot), copy, recolor or delete them
     Shapes       Line, Arrow, Box and Circle, drawn with whatever ink and color is picked (Shift keeps them square / straight)
     Snap         hold still at the end of a stroke and it turns into a clean line, circle or box
     Laser        a red pointer that leaves a glowing trail and fades away (nothing is saved)
     Pen only     touches from a finger are ignored, so a resting palm never draws
     Paper        blank, lined, grid, dots or music staves, in six paper colors, saved with the document
     Colors       any color from a color picker, next to the 16 ready-made ones
   It plugs into annotate-ink.js (window.AnnotateInk.api) and shows its own strip above the Annotate bar.
   ===================================================================== */
(function () {
    'use strict';
    const NS = 'http://www.w3.org/2000/svg';
    const AI = () => window.AnnotateInk;
    const A = () => (AI() && AI().api) || null;

    const TOOLS = [
        ['pen', 'Pen', '<path d="M3 13l1-3 7-7 2 2-7 7z"/>'],
        ['lasso', 'Lasso', '<path d="M8 3c3.5 0 6 1.3 6 3.2S11.500 9.500 8 9.500 2 8.100 2 6.200 4.500 3 8 3z" stroke-dasharray="2 1.600"/><path d="M6 9.500c-.6 1.200-.2 2.500 1.200 3.300"/>'],
        ['line', 'Line', '<path d="M3 13L13 3"/>'],
        ['arrow', 'Arrow', '<path d="M3 13L13 3M7 3h6v6"/>'],
        ['rect', 'Box', '<rect x="3" y="4" width="10" height="8" rx="1"/>'],
        ['ellipse', 'Circle', '<ellipse cx="8" cy="8" rx="5.500" ry="4.500"/>'],
        ['laser', 'Laser', '<circle cx="8" cy="8" r="2.200" fill="currentColor"/><path d="M8 1.500v2M8 12.500v2M1.500 8h2M12.500 8h2"/>']
    ];
    const ico = (inner) => '<svg viewBox="0 0 16 16" width="16" height="16" fill="none" stroke="currentColor" stroke-width="1.500" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">' + inner + '</svg>';

    /* ---------- paper ---------- */
    const PAPERS = [['blank', 'Blank'], ['lined', 'Lined'], ['grid', 'Grid'], ['dots', 'Dots'], ['music', 'Music']];
    const SHEETS = [['white', 'White', '#ffffff', 'rgba(37,99,235,.22)', '#1f2430'], ['cream', 'Cream', '#fff7e0', 'rgba(146,98,20,.22)', '#2b2418'], ['legal', 'Legal pad', '#fff9b8', 'rgba(37,99,235,.28)', '#27250f'],
        ['blue', 'Light blue', '#e8f2ff', 'rgba(37,99,235,.24)', '#172033'], ['green', 'Light green', '#e9f6e9', 'rgba(22,101,52,.24)', '#14261a'], ['dark', 'Dark', '#1d2230', 'rgba(255,255,255,.16)', '#e8ecf5']];
    const svgUri = (w, h, body) => 'url("data:image/svg+xml,' + encodeURIComponent('<svg xmlns="http://www.w3.org/2000/svg" width="' + w + '" height="' + h + '">' + body + '</svg>') + '")';
    const PBG = {};
    function paperCss() {
        let css = '';
        for (const [pid] of PAPERS) for (const [sid, , bg, line, ink] of SHEETS) {
            let img = 'none', size = 'auto';
            if (pid === 'lined') { img = svgUri(32, 32, '<rect y="31" width="32" height="1" fill="' + line + '"/>'); }
            else if (pid === 'grid') { img = svgUri(28, 28, '<path d="M28 0H0v28" fill="none" stroke="' + line + '" stroke-width="1"/>'); }
            else if (pid === 'dots') { img = svgUri(28, 28, '<circle cx="14" cy="14" r="1.500" fill="' + line.replace(/[\d.]+\)$/, '.7)') + '"/>'); }
            else if (pid === 'music') { let b = ''; for (let i = 0; i < 5; i++) b += '<rect y="' + (14 + i * 9) + '" width="64" height="1" fill="' + line + '"/>'; img = svgUri(64, 96, b); }
            PBG[pid + ':' + sid] = img === 'none' ? bg : img + ', ' + bg;
            const sel = '#wysiwyg-canvas[data-paper="' + pid + ':' + sid + '"]';
            css += sel + ' { background-color: ' + bg + ' !important; background-image: ' + img + ' !important; background-attachment: local !important; color: ' + ink + ' !important; -webkit-print-color-adjust: exact; print-color-adjust: exact; }\n';
            if (sid === 'dark') css += sel + ' h1, ' + sel + ' h2, ' + sel + ' h3 { filter: brightness(1.25); }\n';
        }
        return css;
    }

    /* ---------- state ---------- */
    let tool = 'pen', penOnly = false, snapOn = true, sel = [], strip = null, ovl = null, drag = null, paperOpen = false, laserCv = null, laserPts = [], laserRaf = 0, active = false, barWatch = null;
    try { penOnly = localStorage.getItem('writeout_gn_penonly') === '1'; snapOn = localStorage.getItem('writeout_gn_snap') !== '0'; } catch (e) { }

    /* ---------- paths ---------- */
    const r1 = (n) => Math.round(n * 10) / 10;
    // change every point of an Annotate path (M, L and Q parts; the tiny relative "l" of a dot stays as it is)
    function xf(d, fn) {
        return String(d).replace(/([MLQ])([^MLQl]*)/g, (m, c, body) => {
            const n = body.trim().split(/\s+/).map(Number), out = [];
            for (let i = 0; i + 1 < n.length; i += 2) { const q = fn(n[i], n[i + 1]); out.push(r1(q[0]), r1(q[1])); }
            return c + out.join(' ');
        });
    }
    function ptsOf(d) {
        const out = [];
        String(d).replace(/([MLQ])([^MLQl]*)/g, (m, c, body) => { const n = body.trim().split(/\s+/).map(Number); for (let i = 0; i + 1 < n.length; i += 2) out.push([n[i], n[i + 1]]); return m; });
        return out;
    }
    const inPoly = (p, poly) => { let c = false; for (let i = 0, j = poly.length - 1; i < poly.length; j = i++) { const a = poly[i], b = poly[j]; if ((a[1] > p[1]) !== (b[1] > p[1]) && p[0] < (b[0] - a[0]) * (p[1] - a[1]) / (b[1] - a[1]) + a[0]) c = !c; } return c; };
    const dist = (a, b) => Math.hypot(a[0] - b[0], a[1] - b[1]);
    function bbox(list, idx) {
        let x0 = 1e9, y0 = 1e9, x1 = -1e9, y1 = -1e9;
        idx.forEach((i) => { const s = list[i]; if (!s) return; const pad = (s.w || 4) / 2 + 2; ptsOf(s.d).forEach((p) => { x0 = Math.min(x0, p[0] - pad); y0 = Math.min(y0, p[1] - pad); x1 = Math.max(x1, p[0] + pad); y1 = Math.max(y1, p[1] + pad); }); });
        return x1 < x0 ? null : { x0, y0, x1, y1 };
    }

    /* ---------- shapes ---------- */
    function shapePath(kind, a, b, shift) {
        let [x0, y0] = a, [x1, y1] = b;
        if (shift) {
            if (kind === 'line' || kind === 'arrow') { const ang = Math.round(Math.atan2(y1 - y0, x1 - x0) / (Math.PI / 4)) * (Math.PI / 4), L = dist(a, b); x1 = x0 + Math.cos(ang) * L; y1 = y0 + Math.sin(ang) * L; }
            else { const m = Math.max(Math.abs(x1 - x0), Math.abs(y1 - y0)); x1 = x0 + Math.sign(x1 - x0 || 1) * m; y1 = y0 + Math.sign(y1 - y0 || 1) * m; }
        }
        const R = (n) => r1(n);
        if (kind === 'line') return 'M' + R(x0) + ' ' + R(y0) + 'L' + R(x1) + ' ' + R(y1);
        if (kind === 'arrow') {
            const ang = Math.atan2(y1 - y0, x1 - x0), w = (A().get().w || 6), hl = Math.min(dist([x0, y0], [x1, y1]) * 0.6, 12 + w * 1.6);
            const h = (s) => [x1 - hl * Math.cos(ang + s), y1 - hl * Math.sin(ang + s)];
            const h1 = h(0.5), h2 = h(-0.5);
            return 'M' + R(x0) + ' ' + R(y0) + 'L' + R(x1) + ' ' + R(y1) + 'M' + R(h1[0]) + ' ' + R(h1[1]) + 'L' + R(x1) + ' ' + R(y1) + 'L' + R(h2[0]) + ' ' + R(h2[1]);
        }
        if (kind === 'rect') return 'M' + R(x0) + ' ' + R(y0) + 'L' + R(x1) + ' ' + R(y0) + 'L' + R(x1) + ' ' + R(y1) + 'L' + R(x0) + ' ' + R(y1) + 'L' + R(x0) + ' ' + R(y0);
        // ellipse
        const cx = (x0 + x1) / 2, cy = (y0 + y1) / 2, rx = Math.abs(x1 - x0) / 2, ry = Math.abs(y1 - y0) / 2;
        let d = '';
        for (let i = 0; i <= 56; i++) { const t = i / 56 * Math.PI * 2; d += (i ? 'L' : 'M') + R(cx + Math.cos(t) * rx) + ' ' + R(cy + Math.sin(t) * ry); }
        return d;
    }
    // hold still at the end of a stroke: a nearly straight stroke becomes a line, a closed one a circle or a box
    function snap(pts) {
        if (!snapOn || tool !== 'pen' || !pts || pts.length < 6) return null;
        let len = 0;
        for (let i = 1; i < pts.length; i++) len += dist(pts[i - 1], pts[i]);
        if (len < 30) return null;
        const a = pts[0], b = pts[pts.length - 1], chord = dist(a, b);
        if (chord > len * 0.6) {
            let dev = 0;
            pts.forEach((p) => { dev = Math.max(dev, Math.abs((b[0] - a[0]) * (a[1] - p[1]) - (a[0] - p[0]) * (b[1] - a[1])) / (chord || 1)); });
            if (dev <= chord * 0.07 + 2) {
                let e = b;
                const ang = Math.atan2(b[1] - a[1], b[0] - a[0]), q = Math.PI / 2, near = Math.round(ang / q) * q;
                if (Math.abs(ang - near) < 0.06) e = [a[0] + Math.cos(near) * chord, a[1] + Math.sin(near) * chord];
                return 'M' + r1(a[0]) + ' ' + r1(a[1]) + 'L' + r1(e[0]) + ' ' + r1(e[1]);
            }
            return null;
        }
        if (chord > len * 0.22) return null;
        let x0 = 1e9, y0 = 1e9, x1 = -1e9, y1 = -1e9;
        pts.forEach((p) => { x0 = Math.min(x0, p[0]); y0 = Math.min(y0, p[1]); x1 = Math.max(x1, p[0]); y1 = Math.max(y1, p[1]); });
        const w = x1 - x0, h = y1 - y0;
        if (w < 14 || h < 14) return null;
        const cx = (x0 + x1) / 2, cy = (y0 + y1) / 2;
        let eErr = 0, rErr = 0;
        pts.forEach((p) => {
            eErr += Math.abs(Math.hypot((p[0] - cx) / (w / 2), (p[1] - cy) / (h / 2)) - 1);
            rErr += Math.min(Math.abs(p[0] - x0), Math.abs(p[0] - x1), Math.abs(p[1] - y0), Math.abs(p[1] - y1)) / (Math.min(w, h) / 2);
        });
        eErr /= pts.length; rErr /= pts.length;
        if (eErr < 0.13 && eErr <= rErr) return shapePath('ellipse', [x0, y0], [x1, y1]);
        if (rErr < 0.09) return shapePath('rect', [x0, y0], [x1, y1]);
        return null;
    }

    /* ---------- the layer ---------- */
    const layerNow = () => { const a = A(); return a ? a.layerOf(false) : null; };
    const strokes = (layer) => AI().strokesOf(layer);
    function commit(layer, before, after) {
        const a = A();
        a.pushU(before);
        a.paint(layer, after);
        a.saved();
    }
    function drawOvl(poly) {
        const layer = layerNow();
        if (!layer) return;
        let g = layer.querySelector('.gn-ovl');
        if (g) g.remove();
        g = document.createElementNS(NS, 'g');
        g.setAttribute('class', 'gn-ovl');
        g.setAttribute('pointer-events', 'none');
        let h = '';
        if (poly && poly.length > 1) h += '<path d="M' + poly.map((p) => r1(p[0]) + ' ' + r1(p[1])).join('L') + 'Z" fill="rgba(124,58,237,.10)" stroke="#7c3aed" stroke-width="1.5" stroke-dasharray="5 4"/>';
        if (sel.length) {
            const bb = bbox(strokes(layer), sel);
            if (bb) h += '<rect x="' + bb.x0 + '" y="' + bb.y0 + '" width="' + (bb.x1 - bb.x0) + '" height="' + (bb.y1 - bb.y0) + '" fill="rgba(124,58,237,.06)" stroke="#7c3aed" stroke-width="1.5" stroke-dasharray="6 4"/><circle cx="' + bb.x1 + '" cy="' + bb.y1 + '" r="7" fill="#fff" stroke="#7c3aed" stroke-width="2.5"/>';
        }
        g.innerHTML = h;
        layer.appendChild(g);
    }
    const clearSel = () => { sel = []; const l = layerNow(); if (l) { const g = l.querySelector('.gn-ovl'); if (g) g.remove(); } buildStrip(); };
    function selTransform(fn) {
        const layer = layerNow();
        if (!layer || !sel.length) return;
        const before = strokes(layer), list = before.map((s) => Object.assign({}, s));
        sel.forEach((i) => { if (list[i]) list[i] = fn(list[i]); });
        commit(layer, before.slice(), list);
        drawOvl();
    }

    /* ---------- pointer handling ---------- */
    // called by annotate-ink.js at the start of every press on the page; true means "I handled it"
    function down(e, layer) {
        if (penOnly && e.pointerType === 'touch') return true;
        const a = A();
        if (tool === 'pen') { if (sel.length) clearSel(); return false; }
        const p = a.local(layer, e);
        try { layer.setPointerCapture(e.pointerId); } catch (err) { }
        if (tool === 'laser') { drag = { kind: 'laser' }; laserAdd(e); return true; }
        if (tool === 'lasso') {
            const list = strokes(layer);
            if (sel.length) {
                const bb = bbox(list, sel);
                if (bb && Math.hypot(p[0] - bb.x1, p[1] - bb.y1) < 16) { drag = { kind: 'scale', start: p, bb, base: list.map((s) => Object.assign({}, s)) }; return true; }
                if (bb && p[0] >= bb.x0 && p[0] <= bb.x1 && p[1] >= bb.y0 && p[1] <= bb.y1) { drag = { kind: 'move', start: p, base: list.map((s) => Object.assign({}, s)) }; return true; }
                clearSel();
            }
            drag = { kind: 'lasso', pts: [p] };
            return true;
        }
        // shapes
        const cur = a.get();
        const g = document.createElementNS(NS, 'g');
        g.setAttribute('class', 'ank-stroke gn-live');
        layer.appendChild(g);
        drag = { kind: 'shape', shape: tool, start: p, g, st: { t: cur.ink, c: cur.color, w: cur.w, d: '' } };
        return true;
    }
    function move(e) {
        if (!drag) return;
        const layer = layerNow(), a = A();
        if (!layer) return;
        if (drag.kind === 'laser') { laserAdd(e); return; }
        const p = a.local(layer, e);
        if (drag.kind === 'lasso') { const l = drag.pts[drag.pts.length - 1]; if (dist(l, p) > 3) { drag.pts.push(p); drawOvl(drag.pts); } return; }
        if (drag.kind === 'shape') { drag.st.d = shapePath(drag.shape, drag.start, p, e.shiftKey); drag.g.innerHTML = AI().strokeSvg(drag.st); return; }
        const gs = sel.map((i) => layer.querySelector('g.ank-stroke[data-i="' + i + '"]'));
        if (drag.kind === 'move') {
            drag.dx = p[0] - drag.start[0]; drag.dy = p[1] - drag.start[1];
            gs.forEach((g) => g && g.setAttribute('transform', 'translate(' + drag.dx + ' ' + drag.dy + ')'));
            const ov = layer.querySelector('.gn-ovl'); if (ov) ov.setAttribute('transform', 'translate(' + drag.dx + ' ' + drag.dy + ')');
        } else if (drag.kind === 'scale') {
            const bb = drag.bb, w0 = Math.max(10, bb.x1 - bb.x0), h0 = Math.max(10, bb.y1 - bb.y0);
            let k = Math.max(0.15, Math.min(8, Math.max((p[0] - bb.x0) / w0, (p[1] - bb.y0) / h0)));
            drag.k = k;
            gs.forEach((g) => g && g.setAttribute('transform', 'translate(' + bb.x0 + ' ' + bb.y0 + ') scale(' + k + ') translate(' + (-bb.x0) + ' ' + (-bb.y0) + ')'));
            const ov = layer.querySelector('.gn-ovl'); if (ov) ov.setAttribute('transform', 'translate(' + bb.x0 + ' ' + bb.y0 + ') scale(' + k + ') translate(' + (-bb.x0) + ' ' + (-bb.y0) + ')');
        }
    }
    function up(e) {
        if (!drag) return;
        const d = drag; drag = null;
        const layer = layerNow(), a = A();
        if (!layer) return;
        if (d.kind === 'laser') return;
        if (d.kind === 'lasso') {
            const poly = d.pts, list = strokes(layer);
            sel = [];
            if (poly.length > 3) list.forEach((s, i) => { const pp = ptsOf(s.d); if (!pp.length) return; const inside = pp.filter((q) => inPoly(q, poly)).length; if (inside / pp.length >= 0.6) sel.push(i); });
            drawOvl();
            buildStrip();
            return;
        }
        if (d.kind === 'shape') {
            d.g.remove();
            const end = a.local(layer, e);
            if (dist(d.start, end) < 4) return;
            d.st.d = shapePath(d.shape, d.start, end, e.shiftKey);
            const before = strokes(layer), list = before.slice();
            list.push(d.st);
            commit(layer, before, list);
            return;
        }
        if (d.kind === 'move' && (d.dx || d.dy)) {
            const dx = d.dx, dy = d.dy, before = d.base.map((s) => Object.assign({}, s)), list = d.base.map((s) => Object.assign({}, s));
            sel.forEach((i) => { list[i].d = xf(list[i].d, (x, y) => [x + dx, y + dy]); });
            commit(layer, before, list);
        } else if (d.kind === 'scale' && d.k && Math.abs(d.k - 1) > 0.01) {
            const k = d.k, ox = d.bb.x0, oy = d.bb.y0, before = d.base.map((s) => Object.assign({}, s)), list = d.base.map((s) => Object.assign({}, s));
            sel.forEach((i) => { list[i].d = xf(list[i].d, (x, y) => [ox + (x - ox) * k, oy + (y - oy) * k]); list[i].w = Math.max(0.5, Math.min(60, r1(list[i].w * Math.sqrt(k)))); });
            commit(layer, before, list);
        } else { layer.querySelectorAll('g.ank-stroke').forEach((g) => g.removeAttribute('transform')); }
        drawOvl();
    }
    document.addEventListener('pointermove', move, true);
    document.addEventListener('pointerup', up, true);
    document.addEventListener('pointercancel', up, true);

    /* ---------- selection actions ---------- */
    function del() {
        const layer = layerNow();
        if (!layer || !sel.length) return;
        const before = strokes(layer), list = before.filter((s, i) => sel.indexOf(i) < 0);
        sel = [];
        commit(layer, before, list);
        drawOvl(); buildStrip();
    }
    function dup() {
        const layer = layerNow();
        if (!layer || !sel.length) return;
        const before = strokes(layer), list = before.slice(), n = [];
        sel.forEach((i) => { const s = Object.assign({}, before[i]); s.d = xf(s.d, (x, y) => [x + 24, y + 24]); n.push(list.length); list.push(s); });
        sel = n;
        commit(layer, before, list);
        drawOvl();
    }
    function recolor() { const c = A().get().color; selTransform((s) => Object.assign({}, s, { c })); }
    function key(e) {
        if (!active || !sel.length || (e.target && e.target.closest && e.target.closest('.gn-bar'))) return false;
        const k = e.key, mod = e.metaKey || e.ctrlKey;
        if (k === 'Delete' || k === 'Backspace') { del(); return true; }
        if (k === 'Escape') { clearSel(); return true; }
        if (mod && (k === 'd' || k === 'D')) { dup(); return true; }
        return false;
    }

    /* ---------- the laser ---------- */
    function laserAdd(e) {
        if (!laserCv) {
            laserCv = document.createElement('canvas');
            laserCv.style.cssText = 'position:fixed;inset:0;width:100vw;height:100vh;z-index:2147483599;pointer-events:none';
            document.body.appendChild(laserCv);
        }
        laserPts.push({ x: e.clientX, y: e.clientY, t: performance.now() });
        if (!laserRaf) laserRaf = requestAnimationFrame(laserDraw);
    }
    function laserDraw(now) {
        laserRaf = 0;
        if (!laserCv) return;
        const dpr = window.devicePixelRatio || 1, W = window.innerWidth, H = window.innerHeight;
        if (laserCv.width !== W * dpr) { laserCv.width = W * dpr; laserCv.height = H * dpr; }
        const c = laserCv.getContext('2d');
        c.setTransform(dpr, 0, 0, dpr, 0, 0);
        c.clearRect(0, 0, W, H);
        laserPts = laserPts.filter((p) => now - p.t < 900);
        c.lineCap = 'round'; c.lineJoin = 'round';
        for (let i = 1; i < laserPts.length; i++) {
            const age = 1 - (now - laserPts[i].t) / 900;
            c.strokeStyle = 'rgba(255,40,40,' + (0.85 * Math.max(0, age)).toFixed(3) + ')'; c.shadowColor = '#ff2d2d'; c.shadowBlur = 14; c.lineWidth = 3 + 4 * Math.max(0, age);
            c.beginPath(); c.moveTo(laserPts[i - 1].x, laserPts[i - 1].y); c.lineTo(laserPts[i].x, laserPts[i].y); c.stroke();
        }
        if (laserPts.length) {
            const l = laserPts[laserPts.length - 1];
            if (now - l.t < 900) { c.shadowBlur = 18; c.fillStyle = 'rgba(255,60,60,' + Math.max(0, 1 - (now - l.t) / 900).toFixed(3) + ')'; c.beginPath(); c.arc(l.x, l.y, 6, 0, 7); c.fill(); }
            laserRaf = requestAnimationFrame(laserDraw);
        }
    }

    /* ---------- paper ---------- */
    const canvas = () => document.getElementById('wysiwyg-canvas');
    function currentPaper() { const l = (canvas() || document).querySelector('svg.an-ink-layer'); return (l && l.getAttribute('data-paper')) || ''; }
    function setPaper(v) {
        const a = A(), c = canvas();
        if (!a || !c) return;
        const layer = a.layerOf(true);
        if (!layer) return;
        if (!v || v === 'blank:white') { layer.removeAttribute('data-paper'); c.removeAttribute('data-paper'); }
        else { layer.setAttribute('data-paper', v); c.setAttribute('data-paper', v); }
        a.saved();
        buildStrip();
    }
    // keep the page's paper in step with the drawing layer (a document was opened, a tab was switched...)
    let syncT = 0;
    function syncPaper() {
        clearTimeout(syncT);
        syncT = setTimeout(() => {
            const c = canvas();
            if (!c) return;
            const v = currentPaper();
            if (v) c.setAttribute('data-paper', v); else c.removeAttribute('data-paper');
            if (!active) c.querySelectorAll('.gn-ovl').forEach((g) => g.remove());
        }, 60);
    }

    /* ---------- the strip ---------- */
    function css() {
        if (document.getElementById('gn-css')) return;
        const st = document.createElement('style');
        st.id = 'gn-css';
        st.textContent = paperCss() + `
.gn-bar { position: fixed; z-index: 2147483601; left: 50%; transform: translateX(-50%); display: flex; flex-wrap: wrap; align-items: center; justify-content: center; gap: 4px 8px; max-width: calc(100vw - 16px); box-sizing: border-box; padding: 6px 10px; border-radius: 14px; font: 600 12px system-ui, sans-serif; color: #3b0764; background: linear-gradient(180deg, rgba(255,255,255,.97), rgba(243,232,255,.95)); border: 1px solid rgba(147,51,234,.35); box-shadow: 0 8px 24px rgba(59,7,100,.22); }
.gn-bar[hidden] { display: none; }
.gn-bar .gn-sep { width: 1px; align-self: stretch; background: rgba(147,51,234,.25); }
.gn-b { display: inline-flex; align-items: center; gap: 5px; padding: 4px 8px; border-radius: 9px; border: 1px solid transparent; background: transparent; color: inherit; font: inherit; cursor: pointer; }
.gn-b:hover { background: rgba(216,180,254,.45); }
.gn-b.on { background: #fff; border-color: #a855f7; box-shadow: 0 1px 4px rgba(147,51,234,.3); }
.gn-b.dng { color: #b91c1c; }
.gn-color { width: 26px; height: 24px; padding: 0; border: 1px solid rgba(147,51,234,.35); border-radius: 7px; background: #fff; cursor: pointer; }
.gn-paper { position: absolute; left: 50%; bottom: calc(100% + 8px); transform: translateX(-50%); width: min(430px, calc(100vw - 24px)); box-sizing: border-box; padding: 10px; border-radius: 14px; background: #fff; border: 1px solid rgba(147,51,234,.35); box-shadow: 0 10px 30px rgba(59,7,100,.25); display: flex; flex-direction: column; gap: 8px; }
.gn-paper h5 { margin: 0; font-size: 11px; letter-spacing: .06em; text-transform: uppercase; color: #7e22ce; }
.gn-row { display: flex; flex-wrap: wrap; gap: 6px; }
.gn-pp { width: 72px; height: 54px; border-radius: 9px; border: 2px solid rgba(147,51,234,.25); cursor: pointer; display: flex; align-items: flex-end; justify-content: center; font: 700 11px system-ui, sans-serif; color: #3b0764; padding: 0 0 3px; background-color: #fff; }
.gn-pp.on, .gn-sw.on { border-color: #7c3aed; box-shadow: 0 0 0 2px rgba(124,58,237,.35); }
.gn-sw { width: 34px; height: 34px; border-radius: 50%; border: 2px solid rgba(0,0,0,.15); cursor: pointer; padding: 0; }
body.gn-penonly svg.an-ink-layer { touch-action: pan-y pinch-zoom; }
body.gn-tool-lasso svg.an-ink-layer, body.gn-tool-line svg.an-ink-layer, body.gn-tool-arrow svg.an-ink-layer, body.gn-tool-rect svg.an-ink-layer, body.gn-tool-ellipse svg.an-ink-layer { cursor: crosshair; }
body.gn-tool-laser svg.an-ink-layer { cursor: none; }
@media print { .gn-bar, canvas[style*="2147483599"] { display: none !important; } }
`;
        document.head.appendChild(st);
    }
    function pickTool(t) {
        tool = t;
        const a = A();
        if (a && t !== 'pen') a.setErase(false);
        if (t !== 'lasso') { sel = []; const l = layerNow(); if (l) { const g = l.querySelector('.gn-ovl'); if (g) g.remove(); } }
        document.body.className = document.body.className.replace(/\bgn-tool-\w+/g, '').trim();
        document.body.classList.add('gn-tool-' + t);
        buildStrip();
    }
    function buildStrip() {
        if (!active) return;
        if (!strip) {
            strip = document.createElement('div');
            strip.className = 'gn-bar';
            strip.setAttribute('role', 'toolbar');
            strip.setAttribute('aria-label', 'Notebook tools');
            document.body.appendChild(strip);
            strip.addEventListener('mousedown', (e) => { if (e.target.closest('button')) e.preventDefault(); });
            strip.addEventListener('input', (e) => { if (e.target.classList.contains('gn-color')) { const a = A(); if (a) a.set({ color: e.target.value }); } });
            strip.addEventListener('click', (e) => {
                const b = e.target.closest('button');
                if (!b) return;
                if (b.dataset.tool) return pickTool(b.dataset.tool);
                const act = b.dataset.act;
                if (act === 'del') return del();
                if (act === 'dup') return dup();
                if (act === 'recolor') return recolor();
                if (act === 'snap') { snapOn = !snapOn; try { localStorage.setItem('writeout_gn_snap', snapOn ? '1' : '0'); } catch (x) { } return buildStrip(); }
                if (act === 'penonly') { penOnly = !penOnly; document.body.classList.toggle('gn-penonly', penOnly); try { localStorage.setItem('writeout_gn_penonly', penOnly ? '1' : '0'); } catch (x) { } return buildStrip(); }
                if (act === 'paper') { paperOpen = !paperOpen; return buildStrip(); }
                if (b.dataset.pp || b.dataset.sheet) {
                    const cur = (currentPaper() || 'blank:white').split(':');
                    const v = (b.dataset.pp || cur[0]) + ':' + (b.dataset.sheet || cur[1]);
                    return setPaper(v);
                }
            });
        }
        const cur = (currentPaper() || 'blank:white').split(':');
        const a = A();
        strip.hidden = false;
        strip.innerHTML = '<span class="gn-group" style="display:flex;gap:2px">' + TOOLS.map((t) => '<button type="button" class="gn-b' + (tool === t[0] ? ' on' : '') + '" data-tool="' + t[0] + '" title="' + (t[0] === 'pen' ? 'Pen: draw freely' : t[0] === 'lasso' ? 'Lasso: loop strokes to move, resize, copy, recolor or delete them' : t[0] === 'laser' ? 'Laser pointer: a fading red trail that is not saved' : t[1] + ': drag to draw it (hold Shift to keep it straight or square)') + '">' + ico(t[2]) + t[1] + '</button>').join('') + '</span>' +
            (sel.length ? '<span class="gn-sep"></span><span style="display:flex;gap:2px"><button type="button" class="gn-b" data-act="dup" title="Copy the selected strokes (Ctrl+D)">Duplicate</button><button type="button" class="gn-b" data-act="recolor" title="Paint the selected strokes in the pen color">Recolor</button><button type="button" class="gn-b dng" data-act="del" title="Delete the selected strokes (Delete)">Delete</button></span>' : '') +
            '<span class="gn-sep"></span><span style="display:flex;gap:2px;align-items:center">' +
            '<input type="color" class="gn-color" value="' + (/^#[0-9a-f]{6}$/i.test(a && a.get().color) ? a.get().color : '#7c3aed') + '" title="Any color">' +
            '<button type="button" class="gn-b' + (snapOn ? ' on' : '') + '" data-act="snap" title="Hold still at the end of a stroke to turn it into a clean line, circle or box">Snap</button>' +
            '<button type="button" class="gn-b' + (penOnly ? ' on' : '') + '" data-act="penonly" title="Ignore finger touches so a resting palm does not draw">Pen only</button>' +
            '<button type="button" class="gn-b' + (paperOpen ? ' on' : '') + '" data-act="paper" title="Page paper: lined, grid, dots, music, and paper colors">Paper &#9662;</button></span>' +
            (paperOpen ? '<div class="gn-paper"><h5>Paper</h5><div class="gn-row">' + PAPERS.map((p) => '<button type="button" class="gn-pp' + (cur[0] === p[0] ? ' on' : '') + '" data-pp="' + p[0] + '" style="background-image:' + (p[0] === 'blank' ? 'none' : paperThumb(p[0])) + '">' + p[1] + '</button>').join('') + '</div><h5>Paper color</h5><div class="gn-row">' + SHEETS.map((s) => '<button type="button" class="gn-sw' + (cur[1] === s[0] ? ' on' : '') + '" data-sheet="' + s[0] + '" title="' + s[1] + '" style="background:' + s[2] + '"></button>').join('') + '</div></div>' : '');
        place();
    }
    function paperThumb(pid) {
        const line = 'rgba(37,99,235,.35)';
        if (pid === 'lined') return svgUri(72, 14, '<rect y="13" width="72" height="1" fill="' + line + '"/>');
        if (pid === 'grid') return svgUri(12, 12, '<path d="M12 0H0v12" fill="none" stroke="' + line + '"/>');
        if (pid === 'dots') return svgUri(12, 12, '<circle cx="6" cy="6" r="1" fill="rgba(37,99,235,.6)"/>');
        let b = ''; for (let i = 0; i < 5; i++) b += '<rect y="' + (3 + i * 3) + '" width="40" height="1" fill="' + line + '"/>'; return svgUri(40, 24, b);
    }
    // sit right above the Annotate bar, wherever that is
    function place() {
        const a = A(), bar = a && a.bar();
        if (!strip || !bar) return;
        const r = bar.getBoundingClientRect();
        strip.style.bottom = Math.max(8, window.innerHeight - r.top + 8) + 'px';
    }
    window.addEventListener('resize', () => { if (active) place(); });

    function started() {
        active = true;
        css();
        document.body.classList.toggle('gn-penonly', penOnly);
        tool = 'pen';
        setTimeout(() => {
            buildStrip();
            const bar = A() && A().bar();
            if (bar && !bar.dataset.gnWatch) {
                bar.dataset.gnWatch = '1';
                new MutationObserver(() => { if (active) place(); }).observe(bar, { childList: true });
                // choosing an ink or the eraser means "back to the pen"
                bar.addEventListener('click', (e) => { const b = e.target.closest('button'); if (b && (b.dataset.ink || b.dataset.act === 'erase') && tool !== 'pen') pickTool('pen'); }, true);
            }
        }, 0);
    }
    function stopped() {
        active = false; sel = []; drag = null; paperOpen = false;
        const l = layerNow(); if (l) { const g = l.querySelector('.gn-ovl'); if (g) g.remove(); }
        if (strip) strip.hidden = true;
        document.body.className = document.body.className.replace(/\bgn-tool-\w+/g, '').trim();
        document.body.classList.remove('gn-penonly');
        laserPts = [];
        if (laserCv) { laserCv.remove(); laserCv = null; }
    }
    function changed() { sel = []; const l = layerNow(); if (l) { const g = l.querySelector('.gn-ovl'); if (g) g.remove(); } buildStrip(); }

    // the page sheets of Print Layout take this as their background (writeout-office.js asks for it)
    const sheetBg = () => { const v = currentPaper(); return v && PBG[v] ? PBG[v] : ''; };
    window.GoodNotes = { sheetBg, down, snap, key, started, stopped, changed, setPaper, currentPaper, PAPERS, SHEETS, xf, ptsOf };

    function wire() {
        css();
        const c = canvas();
        if (c) { new MutationObserver(syncPaper).observe(c, { childList: true, subtree: true }); syncPaper(); }
    }
    if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', wire); else wire();
})();
