/* Pally Text to Path: turns text into ONE path whose parts are the letters (an "ultrapath": a combined path with many outlines, holes included).
   The text is drawn exactly like Pally draws it (any font, size, weight, spacing, wrapping and underline), every letter's outline is traced from that picture
   and fitted with smooth curves, and all the outlines become the parts of a single shape you can fill, stroke, resize and edit. The tracing code is Inkpath's
   own (the Inkpath Text to Path). Unlicense. */
(function () {
    'use strict';
    var P = window.Palette, X = window.PallyPro, PL = window.PL; if (!P || !PL) return;
    var toast = function (m) { if (X && X.toast) X.toast(m); };

    /* ---------- tracing: a picture of the text -> closed outlines -> smooth curves ---------- */
    function traceLoops(a, W, H) {
        const val = (x, y) => (x < 0 || y < 0 || x >= W || y >= H) ? 0 : a[y * W + x];
        // edges: T = top of the cell, R = right, B = bottom, L = left; a key names a grid edge
        const key = (t, x, y) => t + x + ',' + y;
        const pointOf = (k) => {
            const t = k[0], [x, y] = k.slice(1).split(',').map(Number);
            if (t === 'h') { const v0 = val(x, y), v1 = val(x + 1, y); const f = (0.5 - v0) / ((v1 - v0) || 1e-6); return [x + Math.max(0, Math.min(1, f)), y]; }
            const v0 = val(x, y), v1 = val(x, y + 1); const f = (0.5 - v0) / ((v1 - v0) || 1e-6);
            return [x, y + Math.max(0, Math.min(1, f))];
        };
        const next = new Map(); // start edge key -> end edge key
        const cross = (ax, ay, bx, by, cx, cy) => (bx - ax) * (cy - ay) - (by - ay) * (cx - ax);
        for (let y = -1; y < H; y++) {
            for (let x = -1; x < W; x++) {
                const tl = val(x, y) >= 0.5, tr = val(x + 1, y) >= 0.5, br = val(x + 1, y + 1) >= 0.5, bl = val(x, y + 1) >= 0.5;
                const n = (tl ? 1 : 0) + (tr ? 1 : 0) + (br ? 1 : 0) + (bl ? 1 : 0);
                if (n === 0 || n === 4) continue;
                const E = { T: [key('h', x, y), x + 0.5, y], R: [key('v', x + 1, y), x + 1, y + 0.5], B: [key('h', x, y + 1), x + 0.5, y + 1], L: [key('v', x, y), x, y + 0.5] };
                const add = (e1, e2, cx, cy, cornerInside) => {
                    // keep the inside on the right-hand side of the direction of travel
                    const p = E[e1], q = E[e2];
                    const cr = cross(p[1], p[2], q[1], q[2], cx, cy);
                    const insideRight = cr > 0;
                    if (insideRight === cornerInside) next.set(p[0], q[0]); else next.set(q[0], p[0]);
                };
                const C = { tl: [x, y, tl], tr: [x + 1, y, tr], br: [x + 1, y + 1, br], bl: [x, y + 1, bl] };
                if ((tl && br && !tr && !bl) || (tr && bl && !tl && !br)) {
                    // a saddle: decide with the middle of the cell
                    const mid = (val(x, y) + val(x + 1, y) + val(x, y + 1) + val(x + 1, y + 1)) / 4 >= 0.5;
                    const around = { tl: ['T', 'L'], tr: ['T', 'R'], br: ['R', 'B'], bl: ['B', 'L'] };
                    ['tl', 'tr', 'br', 'bl'].forEach((c) => { if (C[c][2] === !mid) add(around[c][0], around[c][1], C[c][0], C[c][1], C[c][2]); });
                    continue;
                }
                // one or three corners differ: cut off the odd corner
                const odd = n === 1 ? ['tl', 'tr', 'br', 'bl'].find((c) => C[c][2]) : ['tl', 'tr', 'br', 'bl'].find((c) => !C[c][2]);
                const around = { tl: ['T', 'L'], tr: ['T', 'R'], br: ['R', 'B'], bl: ['B', 'L'] }[odd];
                if (n === 1 || n === 3) { add(around[0], around[1], C[odd][0], C[odd][1], C[odd][2]); continue; }
                // two corners differ: a straight cut
                const cut = tl && tr ? ['L', 'R'] : bl && br ? ['L', 'R'] : tl && bl ? ['T', 'B'] : ['T', 'B'];
                const ref = tl && tr ? C.tl : bl && br ? C.bl : tl && bl ? C.tl : C.tr;
                add(cut[0], cut[1], ref[0], ref[1], ref[2]);
            }
        }
        const loops = [];
        const seen = new Set();
        for (const start of next.keys()) {
            if (seen.has(start)) continue;
            const pts = [];
            let k = start, guard = 0;
            while (k && !seen.has(k) && guard++ < 4000000) { seen.add(k); pts.push(pointOf(k)); k = next.get(k); }
            if (pts.length > 8) loops.push(pts.map((p) => ({ x: p[0], y: p[1] })));
        }
        return loops;
    }

    /* ---------- 3. simplify and fit smooth curves (Schneider's algorithm) ---------- */
    const sub = (a, b) => ({ x: a.x - b.x, y: a.y - b.y });
    const add = (a, b) => ({ x: a.x + b.x, y: a.y + b.y });
    const mul = (a, s) => ({ x: a.x * s, y: a.y * s });
    const dot = (a, b) => a.x * b.x + a.y * b.y;
    const len = (a) => Math.hypot(a.x, a.y);
    const unit = (a) => { const l = len(a) || 1; return { x: a.x / l, y: a.y / l }; };

    function rdp(pts, eps, closed) {
        if (pts.length < 4) return pts;
        const keep = new Uint8Array(pts.length);
        const run = (i, j) => {
            let max = 0, at = -1;
            const a = pts[i], b = pts[j], dx = b.x - a.x, dy = b.y - a.y, l2 = dx * dx + dy * dy || 1e-9;
            for (let m = i + 1; m < j; m++) {
                let d;
                if (l2 < 1e-6) d = Math.hypot(pts[m].x - a.x, pts[m].y - a.y);
                else d = Math.abs((pts[m].x - a.x) * dy - (pts[m].y - a.y) * dx) / Math.sqrt(l2);
                if (d > max) { max = d; at = m; }
            }
            if (max > eps && at > 0) { keep[at] = 1; run(i, at); run(at, j); }
        };
        if (closed) {
            // split at the two farthest-apart points so both halves are open runs
            let far = 0, fd = -1;
            for (let m = 1; m < pts.length; m++) { const d = (pts[m].x - pts[0].x) ** 2 + (pts[m].y - pts[0].y) ** 2; if (d > fd) { fd = d; far = m; } }
            keep[0] = 1; keep[far] = 1;
            run(0, far);
            const tail = pts.slice(far).concat([pts[0]]);
            const kept2 = rdpOpen(tail, eps);
            const first = pts.filter((_, m) => keep[m]);
            return first.concat(kept2.slice(1, -1));
        }
        keep[0] = 1; keep[pts.length - 1] = 1;
        run(0, pts.length - 1);
        return pts.filter((_, m) => keep[m]);
    }
    function rdpOpen(pts, eps) { return rdp(pts, eps, false); }

    function bezAt(b, t) {
        const u = 1 - t;
        return {
            x: u * u * u * b[0].x + 3 * u * u * t * b[1].x + 3 * u * t * t * b[2].x + t * t * t * b[3].x,
            y: u * u * u * b[0].y + 3 * u * u * t * b[1].y + 3 * u * t * t * b[2].y + t * t * t * b[3].y,
        };
    }
    function bezDeriv(b, t, n) {
        // n = 1 or 2: first and second derivative
        const u = 1 - t;
        if (n === 1) return {
            x: 3 * u * u * (b[1].x - b[0].x) + 6 * u * t * (b[2].x - b[1].x) + 3 * t * t * (b[3].x - b[2].x),
            y: 3 * u * u * (b[1].y - b[0].y) + 6 * u * t * (b[2].y - b[1].y) + 3 * t * t * (b[3].y - b[2].y),
        };
        return {
            x: 6 * u * (b[2].x - 2 * b[1].x + b[0].x) + 6 * t * (b[3].x - 2 * b[2].x + b[1].x),
            y: 6 * u * (b[2].y - 2 * b[1].y + b[0].y) + 6 * t * (b[3].y - 2 * b[2].y + b[1].y),
        };
    }
    function chordParams(pts) {
        const u = [0];
        for (let i = 1; i < pts.length; i++) u.push(u[i - 1] + len(sub(pts[i], pts[i - 1])));
        const total = u[u.length - 1] || 1;
        return u.map((v) => v / total);
    }
    function generateBezier(pts, u, t1, t2) {
        const p0 = pts[0], p3 = pts[pts.length - 1];
        let c00 = 0, c01 = 0, c11 = 0, x0 = 0, x1 = 0;
        for (let i = 0; i < pts.length; i++) {
            const t = u[i], s = 1 - t;
            const b0 = s * s * s, b1 = 3 * t * s * s, b2 = 3 * t * t * s, b3 = t * t * t;
            const a1 = mul(t1, b1), a2 = mul(t2, b2);
            c00 += dot(a1, a1); c01 += dot(a1, a2); c11 += dot(a2, a2);
            const tmp = sub(pts[i], add(mul(p0, b0 + b1), mul(p3, b2 + b3)));
            x0 += dot(a1, tmp); x1 += dot(a2, tmp);
        }
        const det = c00 * c11 - c01 * c01;
        const seg = len(sub(p3, p0));
        let al = 0, ar = 0;
        if (Math.abs(det) > 1e-12) { al = (x0 * c11 - x1 * c01) / det; ar = (c00 * x1 - c01 * x0) / det; }
        const eps = 1e-6 * seg;
        if (al < eps || ar < eps) { al = ar = seg / 3; }
        return [p0, add(p0, mul(t1, al)), add(p3, mul(t2, ar)), p3];
    }
    function reparam(b, pts, u) {
        return u.map((t, i) => {
            const d = sub(bezAt(b, t), pts[i]), d1 = bezDeriv(b, t, 1), d2 = bezDeriv(b, t, 2);
            const num = dot(d, d1), den = dot(d1, d1) + dot(d, d2);
            return Math.abs(den) < 1e-9 ? t : Math.max(0, Math.min(1, t - num / den));
        });
    }
    function maxError(b, pts, u) {
        let max = 0, at = Math.floor(pts.length / 2);
        for (let i = 1; i < pts.length - 1; i++) {
            const d = sub(bezAt(b, u[i]), pts[i]); const e = dot(d, d);
            if (e > max) { max = e; at = i; }
        }
        return { max, at };
    }
    function fitCubic(pts, t1, t2, err, out) {
        if (pts.length === 2) {
            const d = len(sub(pts[1], pts[0])) / 3;
            out.push([pts[0], add(pts[0], mul(t1, d)), add(pts[1], mul(t2, d)), pts[1]]);
            return;
        }
        let u = chordParams(pts);
        let b = generateBezier(pts, u, t1, t2);
        let { max, at } = maxError(b, pts, u);
        if (max < err) { out.push(b); return; }
        if (max < err * 16) {
            for (let it = 0; it < 6; it++) {
                u = reparam(b, pts, u);
                b = generateBezier(pts, u, t1, t2);
                ({ max, at } = maxError(b, pts, u));
                if (max < err) { out.push(b); return; }
            }
        }
        at = Math.max(1, Math.min(pts.length - 2, at));
        const tc = unit(sub(pts[at - 1], pts[at + 1]));
        fitCubic(pts.slice(0, at + 1), t1, tc, err, out);
        fitCubic(pts.slice(at), mul(tc, -1), t2, err, out);
    }
    function fitRun(pts, err, t1o, t2o) {
        const n = pts.length;
        // a nearly straight run stays a straight line (no wobble on the sides of letters like # or H)
        if (!t1o && n >= 2) {
            const p0 = pts[0], p1 = pts[n - 1], dx = p1.x - p0.x, dy = p1.y - p0.y, L = Math.hypot(dx, dy);
            if (L > 1e-6) {
                let md = 0;
                for (let i = 1; i < n - 1; i++) md = Math.max(md, Math.abs((pts[i].x - p0.x) * dy - (pts[i].y - p0.y) * dx) / L);
                if (md < Math.sqrt(err) * 1.6 || md < L * 0.012) return [[p0, add(p0, mul({ x: dx, y: dy }, 1 / 3)), add(p0, mul({ x: dx, y: dy }, 2 / 3)), p1]];
            }
        }
        const look = (i, dir) => { const j = Math.max(0, Math.min(n - 1, i + dir * Math.min(4, n - 1))); return unit(sub(pts[j], pts[i])); };
        const t1 = t1o || look(0, 1), t2 = t2o || mul(look(n - 1, -1), 1);
        const out = [];
        fitCubic(pts, t1, t2, err, out);
        return out;
    }

    // a closed outline -> a list of cubic segments (the loop closes itself)
    function fitLoop(loop, eps, err) {
        let pts = rdp(loop, eps, true);
        if (pts.length < 3) return null;
        const n = pts.length;
        // corners: the outline turns sharply
        const corner = new Array(n).fill(false);
        const CORNER = Math.cos((38 * Math.PI) / 180);
        for (let i = 0; i < n; i++) {
            const p = pts[(i + n - 1) % n], c = pts[i], q = pts[(i + 1) % n];
            const v1 = sub(c, p), v2 = sub(q, c);
            if (len(v1) < 1e-6 || len(v2) < 1e-6) continue;
            if (dot(unit(v1), unit(v2)) < CORNER) corner[i] = true;
        }
        const cornerIdx = corner.map((c, i) => (c ? i : -1)).filter((i) => i >= 0);
        const segs = [];
        const closedPts = (from, to) => { // points from index "from" around to index "to" (inclusive), wrapping
            const r = []; let i = from;
            for (let g = 0; g <= n; g++) { r.push(pts[i]); if (i === to && g > 0) break; i = (i + 1) % n; }
            return r;
        };
        if (!cornerIdx.length) {
            // smooth loop: one run starting and ending at point 0
            const run = closedPts(0, 0);
            const tStart = unit(sub(pts[1], pts[n - 1]));
            const out = fitRun(run, err, tStart, mul(tStart, -1));
            return out;
        }
        for (let c = 0; c < cornerIdx.length; c++) {
            const a = cornerIdx[c], b = cornerIdx[(c + 1) % cornerIdx.length];
            const run = closedPts(a, b);
            if (run.length < 2) continue;
            segs.push(...fitRun(run, err));
        }
        return segs;
    }


    /* ---------- Pally part ---------- */
    var TEXT_KEYS = ['text', 'font', 'size', 'bold', 'italic', 'underline', 'align', 'ls', 'lh', 'upper', 'kd', 'wave'];
    // draw only this text (black on white) at a big scale, and read it back as coverage 0..1
    async function maskOf(e) {
        var size = Math.max(4, e.size || 24), pad = Math.ceil(size * 0.8), lines = String(e.text || '').split('\n').length + Math.ceil(String(e.text || '').length * size * 0.62 / Math.max(10, e.w));
        var W = Math.ceil(e.w + pad * 2), H = Math.ceil(Math.max(e.h, size * (e.lh || 1.2) * lines) + pad * 2);
        var k = Math.max(1, Math.min(16, 1100 / size)); while (W * k * H * k > 22e6 && k > 0.5) k *= 0.85;
        var t = { id: 'ttp', type: 'text', text: e.text, x: pad, y: pad, w: e.w, h: Math.max(e.h, H - pad * 2), rot: 0, opacity: 1, font: e.font, size: e.size, bold: e.bold, italic: e.italic, underline: e.underline, align: e.align, color: '#000000', ls: e.ls || 0, lh: e.lh || 1.2, upper: !!e.upper };
        var cv = await PL.renderPage({ id: 'ttp', w: W, h: H, bg: { t: 'solid', c: '#ffffff' }, els: [t] }, k, function () { return null; });
        var Wp = cv.width, Hp = cv.height, d = cv.getContext('2d', { willReadFrequently: true }).getImageData(0, 0, Wp, Hp).data, a = new Float32Array(Wp * Hp);
        for (var i = 0, n = Wp * Hp; i < n; i++) a[i] = 1 - d[i * 4] / 255;
        return { a: a, W: Wp, H: Hp, k: Wp / W, pad: pad };
    }
    // cubic segments -> Pally nodes [x, y, outX, outY, inX, inY], all in page units
    function nodesOf(segs) {
        var n = segs.length, out = [];
        for (var i = 0; i < n; i++) { var g = segs[i], pv = segs[(i - 1 + n) % n]; out.push({ x: g[0].x, y: g[0].y, ox: g[1].x, oy: g[1].y, ix: pv[2].x, iy: pv[2].y }); }
        return out;
    }
    function curveBox(nodes, box) {
        var n = nodes.length;
        for (var i = 0; i < n; i++) {
            var a = nodes[i], b = nodes[(i + 1) % n];
            for (var s = 0; s <= 8; s++) { var t = s / 8, u = 1 - t, x = u * u * u * a.x + 3 * u * u * t * a.ox + 3 * u * t * t * b.ix + t * t * t * b.x, y = u * u * u * a.y + 3 * u * u * t * a.oy + 3 * u * t * t * b.iy + t * t * t * b.y; box.x1 = Math.min(box.x1, x); box.y1 = Math.min(box.y1, y); box.x2 = Math.max(box.x2, x); box.y2 = Math.max(box.y2, y); }
        }
    }
    /* the element for one text: a combined path (many outlines) or a plain path when there is only one outline */
    async function ultrapathOf(e) {
        if (e.kd) throw new Error('Keydown text cannot be turned into a path. Pick plain text!');
        if (!String(e.text || '').trim()) throw new Error('There are no letters to turn into a path!');
        try { if (document.fonts && document.fonts.load) await document.fonts.load(PL.fontCss(e), String(e.text || 'A')); } catch (x) { /* the font may still be loading */ }
        var M = await maskOf(e), loops = traceLoops(M.a, M.W, M.H);
        if (!loops.length) throw new Error('Nothing could be traced from that text!');
        var gs = Math.max(1, (e.size || 24) * M.k / 220), eps = 0.9 * gs, err = 1.4 * gs, rad = ((e.rot || 0) * Math.PI) / 180, cs = Math.cos(rad), sn = Math.sin(rad), cx = e.x + e.w / 2, cy = e.y + e.h / 2;
        var place = function (p) {   // raster pixel -> the text's own box -> the page (with the text's rotation baked in)
            var x = e.x + p.x / M.k - M.pad, y = e.y + p.y / M.k - M.pad;
            if (rad) { var dx = x - cx, dy = y - cy; x = cx + dx * cs - dy * sn; y = cy + dx * sn + dy * cs; }
            return { x: x, y: y };
        };
        var parts = [];
        loops.forEach(function (l) { var segs = fitLoop(l, eps, err * err); if (segs && segs.length) parts.push(nodesOf(segs.map(function (g) { return g.map(place); }))); });
        if (!parts.length) throw new Error('Nothing could be traced from that text!');
        // left to right, like reading
        parts.sort(function (p, q) { return Math.min.apply(null, p.map(function (n) { return n.x; })) - Math.min.apply(null, q.map(function (n) { return n.x; })); });
        var box = { x1: 1e9, y1: 1e9, x2: -1e9, y2: -1e9 }; parts.forEach(function (p) { curveBox(p, box); });
        var w = Math.max(1, box.x2 - box.x1), h = Math.max(1, box.y2 - box.y1);
        var subs = parts.map(function (p) { return p.map(function (n) { return [(n.x - box.x1) / w, (n.y - box.y1) / h, (n.ox - n.x) / w, (n.oy - n.y) / h, (n.x - n.ix) / w, (n.y - n.iy) / h]; }); });
        var ne = JSON.parse(JSON.stringify(e)); TEXT_KEYS.forEach(function (k) { delete ne[k]; });
        Object.assign(ne, { id: PL.uid(), type: 'shape', x: box.x1, y: box.y1, w: w, h: h, rot: 0, flipX: false, flipY: false, open: false, radius: 0, fill: e.color || '#14161f', stroke: null, sw: 0, name: (e.name || 'Text') + ' path' });
        if (subs.length === 1) { ne.shape = 'path'; ne.pn = subs[0]; delete ne.subs; } else { ne.shape = 'compound'; ne.subs = subs; delete ne.pn; }
        return { el: ne, parts: subs.length };
    }

    // turns the selected text elements into paths (each text becomes one path with all its letters as parts)
    async function convert(list) {
        var d = P.doc(), pg = d.pages[d.cur], els = (list || (X && X.sels ? X.sels() : [])).filter(function (e) { return e && e.type === 'text'; });
        if (!els.length) { toast('Pick some text first!'); return false; }
        toast('Turning the text into a path...');
        var made = [], failed = '';
        for (var i = 0; i < els.length; i++) { try { made.push({ from: els[i], to: await ultrapathOf(els[i]) }); } catch (x) { failed = x.message || 'That text could not be turned into a path!'; } }
        if (!made.length) { toast(failed); return false; }
        made.forEach(function (m) { var at = pg.els.indexOf(m.from); if (at >= 0) pg.els[at] = m.to.el; });
        P.drawPage(); P.select(made.map(function (m) { return m.to.el.id; })); P.commit();
        var parts = made.reduce(function (s, m) { return s + m.to.parts; }, 0);
        toast(made.length === 1 ? 'Done! One path with ' + parts + ' part' + (parts === 1 ? '' : 's') + ' (the letters)!' : 'Done! ' + made.length + ' paths with ' + parts + ' parts in all!');
        return true;
    }
    window.PallyTextPath = { convert: convert, ultrapathOf: ultrapathOf };
})();
