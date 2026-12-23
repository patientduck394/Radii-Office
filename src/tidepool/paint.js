/* Tidepool paint: a vector and bitmap costume editor with a tool bar on the left (one or two columns), plus the Sounds tab.
   Vector costumes keep their shapes (c.vec) and a crisp SVG picture (c.src); bitmap costumes are PNG pictures. */
(function () {
    'use strict';
    const $ = (s, r) => (r || document).querySelector(s);
    const PW = 960, PH = 720; // bitmap painting size: twice the stage, so pictures stay sharp
    const I = (n, s) => window.TPIcons.svg(n, s || 18);
    const esc = (s) => String(s).replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' })[c]);
    const clamp = (v, a, b) => Math.max(a, Math.min(b, v));
    let E = null, S = null, built = false;
    // choices that stay the same from costume to costume
    const P = { fill: '#0ea5e9', stroke: '#0b3b57', fillOn: true, strokeOn: true, sw: 6, fsize: 48, font: 'system-ui, sans-serif', vtool: 'select', rtool: 'brush', zoom: 1 };
    const FONTS = [['Sans', 'system-ui, sans-serif'], ['Serif', 'Georgia, serif'], ['Mono', 'ui-monospace, Menlo, monospace'], ['Rounded', '"Trebuchet MS", system-ui, sans-serif'], ['Handwriting', '"Comic Sans MS", "Marker Felt", cursive']];
    const VT = [['select', 'pointer', 'Select and move (V)', 'v'], ['reshape', 'spline', 'Reshape points (A)', 'a'], ['brush', 'paintbrush', 'Brush (B)', 'b'], ['eraser', 'eraser', 'Eraser: removes the shapes it touches (E)', 'e'], ['line', 'slash', 'Line (L)', 'l'], ['rect', 'square', 'Rectangle (R)', 'r'], ['ellipse', 'circle', 'Circle (O)', 'o'], ['poly', 'pentagon', 'Polygon: click points, double-click to finish (P)', 'p'], ['text', 'type', 'Text (T)', 't'], ['fill', 'droplet', 'Fill color (F)', 'f'], ['pick', 'pipette', 'Color picker (I)', 'i'], ['center', 'crosshair', 'Set the rotation center (C)', 'c'], ['hand', 'hand', 'Move the view (H)', 'h']];
    const RT = [['select', 'scan', 'Select an area (S)', 's'], ['brush', 'paintbrush', 'Brush (B)', 'b'], ['pencil', 'pencil', 'Pencil with hard edges (N)', 'n'], ['eraser', 'eraser', 'Eraser (E)', 'e'], ['line', 'slash', 'Line (L)', 'l'], ['rect', 'square', 'Rectangle (R)', 'r'], ['ellipse', 'circle', 'Circle (O)', 'o'], ['fill', 'droplet', 'Fill (F)', 'f'], ['text', 'type', 'Text (T)', 't'], ['pick', 'pipette', 'Color picker (I)', 'i'], ['center', 'crosshair', 'Set the rotation center (C)', 'c'], ['hand', 'hand', 'Move the view (H)', 'h']];

    /* ---------- small math: matrices [a b c d e f] ---------- */
    const ID = () => [1, 0, 0, 1, 0, 0];
    const mul = (m, n) => [m[0] * n[0] + m[2] * n[1], m[1] * n[0] + m[3] * n[1], m[0] * n[2] + m[2] * n[3], m[1] * n[2] + m[3] * n[3], m[0] * n[4] + m[2] * n[5] + m[4], m[1] * n[4] + m[3] * n[5] + m[5]];
    const ap = (m, x, y) => [m[0] * x + m[2] * y + m[4], m[1] * x + m[3] * y + m[5]];
    const inv = (m) => { const d = m[0] * m[3] - m[1] * m[2] || 1e-9; return [m[3] / d, -m[1] / d, -m[2] / d, m[0] / d, (m[2] * m[5] - m[3] * m[4]) / d, (m[1] * m[4] - m[0] * m[5]) / d]; };
    const T = (x, y) => [1, 0, 0, 1, x, y];
    const isId = (m) => m[0] === 1 && m[1] === 0 && m[2] === 0 && m[3] === 1 && m[4] === 0 && m[5] === 0;
    const rotM = (a) => [Math.cos(a), Math.sin(a), -Math.sin(a), Math.cos(a), 0, 0];
    const f3 = (n) => Math.round(n * 1000) / 1000;

    /* ---------- vector objects -> SVG text ---------- */
    function pathD(o) {
        const p = o.pts; if (!p.length) return '';
        if (!o.smooth || p.length < 3) return 'M' + p.map((q) => f3(q[0]) + ' ' + f3(q[1])).join('L') + (o.closed ? 'Z' : '');
        const n = p.length, at = (i) => o.closed ? p[(i + n) % n] : p[clamp(i, 0, n - 1)];
        let d = 'M' + f3(p[0][0]) + ' ' + f3(p[0][1]); const segs = o.closed ? n : n - 1;
        for (let i = 0; i < segs; i++) { const p0 = at(i - 1), p1 = at(i), p2 = at(i + 1), p3 = at(i + 2); d += 'C' + f3(p1[0] + (p2[0] - p0[0]) / 6) + ' ' + f3(p1[1] + (p2[1] - p0[1]) / 6) + ' ' + f3(p2[0] - (p3[0] - p1[0]) / 6) + ' ' + f3(p2[1] - (p3[1] - p1[1]) / 6) + ' ' + f3(p2[0]) + ' ' + f3(p2[1]); }
        return d + (o.closed ? 'Z' : '');
    }
    function paint(o, hit) {
        if (hit) return ' fill="none" stroke="rgba(0,0,0,0)" stroke-width="' + Math.max(o.sw || 0, 12) + '" pointer-events="stroke"';
        return ' fill="' + (o.fill || 'none') + '" stroke="' + (o.stroke || 'none') + '"' + (o.stroke ? ' stroke-width="' + (o.sw || 1) + '" stroke-linecap="round" stroke-linejoin="round"' : '');
    }
    function shape(o, hit) {
        const a = paint(o, hit);
        if (o.t === 'rect') return '<rect x="' + f3(o.x) + '" y="' + f3(o.y) + '" width="' + f3(o.w) + '" height="' + f3(o.h) + '" rx="' + (o.r || 0) + '"' + a + '/>';
        if (o.t === 'ellipse') return '<ellipse cx="' + f3(o.cx) + '" cy="' + f3(o.cy) + '" rx="' + f3(o.rx) + '" ry="' + f3(o.ry) + '"' + a + '/>';
        if (o.t === 'path') return '<path d="' + pathD(o) + '"' + a + '/>';
        if (o.t === 'image') return hit ? '' : '<image x="' + f3(o.x) + '" y="' + f3(o.y) + '" width="' + f3(o.w) + '" height="' + f3(o.h) + '" xlink:href="' + o.href + '" preserveAspectRatio="none"/>';
        if (o.t === 'text') { if (hit) return ''; const lines = String(o.s).split('\n'); return '<text x="' + f3(o.x) + '" y="' + f3(o.y) + '" font-size="' + o.size + '" font-family="' + esc(o.font) + '" font-weight="700"' + a + '>' + lines.map((l, i) => '<tspan x="' + f3(o.x) + '" dy="' + (i ? o.size * 1.15 : 0) + '">' + esc(l || ' ') + '</tspan>').join('') + '</text>'; }
        return '';
    }
    const objSvg = (o, live) => '<g' + (live ? ' data-id="' + o.id + '"' : '') + (isId(o.m) ? '' : ' transform="matrix(' + o.m.map(f3).join(' ') + ')"') + '>' + shape(o, false) + (live ? shape(o, true) : '') + '</g>';
    const svgDoc = (vb, w, h, body) => '<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" viewBox="' + vb.map(f3).join(' ') + '" width="' + f3(w) + '" height="' + f3(h) + '">' + body + '</svg>';
    const toUri = (svg) => 'data:image/svg+xml;charset=utf-8,' + encodeURIComponent(svg);
    const newId = () => 'o' + Math.random().toString(36).slice(2, 8);

    /* ---------- opening a costume ---------- */
    function show(Ed) {
        E = Ed; const pane = $('#costumesPane'), t = E.target;
        if (S) flush();
        if (!built) { build(pane); built = true; }
        if (!t.costumes.length) t.costumes.push(blankVec());
        drawList(); open(Math.min(t.cur, t.costumes.length - 1));
    }
    const blankSvg = () => toUri(svgDoc([0, 0, 2, 2], 2, 2, ''));
    function blankVec() { return { name: 'costume', src: blankSvg(), w: 2, h: 2, cx: 1, cy: 1, res: 1, kind: 'vector', vec: { objs: [], ox: 0, oy: 0 } }; }
    function uniqueName(t, base) { let n = base, i = 2; while (t.costumes.some((c) => c.name === n)) n = base + i++; return n; }

    function build(pane) {
        pane.innerHTML = '<div class="cl"><div id="costList"></div><div class="cladd"><button id="cNew" class="btn ptb">' + I('paintbrush', 16) + '<span>Paint</span></button><button id="cUp" class="btn ptb">' + I('upload', 16) + '<span>Upload</span></button><button id="cLib" class="btn ptb">' + I('images', 16) + '<span>Library</span></button></div></div>' +
            '<div class="pt"><div class="ptopts" id="ptopts"></div><div class="ptmain"><div class="pttools" id="pttools"></div><div class="ptview" id="ptview"><div class="ptbox" id="ptbox"><canvas id="ptcv" width="' + PW + '" height="' + PH + '"></canvas><canvas id="ptov" width="' + PW + '" height="' + PH + '"></canvas><svg id="ptsvg" xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" viewBox="-240 -180 480 360"><g id="ptcontent"></g><g id="ptui"></g></svg><div id="ptcenter"></div></div></div></div>' +
            '<div class="ptfoot"><label>Name <input id="ptname" type="text" maxlength="30"></label><span id="ptkind" class="ptkind"></span></div></div>';
        $('#cNew').onclick = () => { flush(); E.pushUndo(); const t = E.target; const c = blankVec(); c.name = uniqueName(t, 'costume'); t.costumes.push(c); t.cur = t.costumes.length - 1; E.rt.preload(t); show(E); E.drawSprites(); E.changed(); };
        $('#cUp').onclick = () => { const inp = document.createElement('input'); inp.type = 'file'; inp.accept = 'image/*'; inp.multiple = true; inp.onchange = async () => { flush(); for (const f of inp.files) { try { const c = await E.readCostume(f); const t = E.target; c.name = uniqueName(t, c.name); t.costumes.push(c); t.cur = t.costumes.length - 1; } catch (e) { alert(e.message); } } E.rt.preload(E.target).then(() => { show(E); E.drawSprites(); E.rt.render(); }); E.changed(); }; inp.click(); };
        $('#cLib').onclick = library;
        $('#ptname').oninput = (e) => { if (S) { S.c.name = e.target.value || 'costume'; drawList(); E.changed(); } };
        bindCanvas(); window.addEventListener('keydown', onKey, true);
        new ResizeObserver(() => fit()).observe($('#ptview'));
        $('#ptview').addEventListener('wheel', (e) => { if (e.ctrlKey) { e.preventDefault(); setZoom(P.zoom * (e.deltaY < 0 ? 1.15 : 0.87)); } }, { passive: false });
    }
    function fit() {
        const v = $('#ptview'); if (!v) return;
        const aw = v.clientWidth - 24, ah = v.clientHeight - 24; if (aw < 50 || ah < 50) return;
        const base = Math.min(aw, ah * 4 / 3); const box = $('#ptbox');
        box.style.width = Math.round(base * P.zoom) + 'px'; box.style.height = Math.round(base * P.zoom * 3 / 4) + 'px';
        v.classList.toggle('big', P.zoom > 1.001); if (S) drawUi();
    }
    function setZoom(z) { P.zoom = clamp(z, 0.5, 6); fit(); const zl = $('#ptzoom'); if (zl) zl.textContent = Math.round(P.zoom * 100) + '%'; }

    function open(i) {
        const t = E.target; t.cur = i; const c = t.costumes[i]; const kind = c.vec ? 'vector' : 'raster';
        S = { t, c, kind, tool: kind === 'vector' ? P.vtool : P.rtool, undo: [], redo: [], dirty: false, sel: [], doc: null, cx: PW / 2, cy: PH / 2, rs: null, poly: null };
        if (!tools(kind).some((x) => x[0] === S.tool)) S.tool = tools(kind)[0][0];
        $('#ptname').value = c.name;
        const cv = $('#ptcv'), ctx = cv.getContext('2d', { willReadFrequently: true }); S.ctx = ctx; ctx.clearRect(0, 0, PW, PH);
        if (kind === 'vector') { S.doc = JSON.parse(JSON.stringify(c.vec)); S.doc.objs.forEach((o) => { o.id = o.id || newId(); o.m = o.m || ID(); }); S.doc.ox = S.doc.ox || 0; S.doc.oy = S.doc.oy || 0; }
        else {
            E.rt.costumeImage(c).then((im) => { if (!S || S.c !== c) return; const dx = t.isStage ? 0 : PW / 2 - c.cx * 2, dy = t.isStage ? 0 : PH / 2 - c.cy * 2; ctx.drawImage(im, dx, dy, c.w * 2, c.h * 2); S.dirty = false; }).catch(() => { });
        }
        drawAllUi(); drawList(); setTimeout(fit, 0);
    }
    const tools = (kind) => (kind === 'vector' ? VT : RT).filter((x) => !(E.target.isStage && x[0] === 'center'));

    /* ---------- tool bar, options bar ---------- */
    function drawAllUi() {
        drawTools(); drawOpts(); const k = $('#ptkind'); k.innerHTML = I(S.kind === 'vector' ? 'spline' : 'image', 14) + (S.kind === 'vector' ? ' Vector' : ' Bitmap');
        $('#ptsvg').style.display = S.kind === 'vector' ? 'block' : 'none'; $('#ptcv').style.display = S.kind === 'vector' ? 'none' : 'block'; $('#ptov').style.display = S.kind === 'vector' ? 'none' : 'block';
        $('#ptview').dataset.tool = S.tool; if (S.kind === 'vector') renderVec(); else drawOverlay();
        fit(); setZoom(P.zoom); updateCenter();
    }
    function drawTools() {
        const box = $('#pttools'), cols = localStorage.getItem('tidepool_toolcols') === '2' ? 2 : 1; box.dataset.cols = cols; box.innerHTML = '';
        const tg = document.createElement('button'); tg.className = 'pttool colbtn'; tg.title = cols === 2 ? 'Show the tools in one column' : 'Show the tools in two columns'; tg.setAttribute('aria-label', tg.title); tg.innerHTML = I(cols === 2 ? 'list' : 'layout-grid', 18);
        tg.onclick = () => { localStorage.setItem('tidepool_toolcols', cols === 2 ? '1' : '2'); drawTools(); fit(); }; box.appendChild(tg);
        tools(S.kind).forEach((d) => { const b = document.createElement('button'); b.className = 'pttool' + (S.tool === d[0] ? ' on' : ''); b.dataset.t = d[0]; b.title = d[2]; b.setAttribute('aria-label', d[2]); b.innerHTML = I(d[1], 18); b.onclick = () => setTool(d[0]); box.appendChild(b); });
    }
    function setTool(t) {
        if (S.kind === 'raster') dropSel(); S.tool = t; if (S.kind === 'vector') P.vtool = t; else P.rtool = t; S.poly = null;
        document.querySelectorAll('.pttool[data-t]').forEach((b) => b.classList.toggle('on', b.dataset.t === t)); $('#ptview').dataset.tool = t; if (S.kind === 'vector') drawUi(); drawOpts();
    }
    function opt(icon, label, title, fn, id) { const b = document.createElement('button'); b.className = 'btn ptb'; b.title = title || label; b.setAttribute('aria-label', title || label); if (id) b.id = id; b.innerHTML = I(icon, 16) + (label ? '<span>' + label + '</span>' : ''); b.onclick = fn; return b; }
    function swatch(key, onKey, label) {
        const w = document.createElement('span'); w.className = 'sw'; const lab = document.createElement('small'); lab.textContent = label;
        const c = document.createElement('input'); c.type = 'color'; c.value = P[key]; c.setAttribute('aria-label', label + ' color');
        const no = document.createElement('button'); no.className = 'btn ptb nocolor' + (P[onKey] ? '' : ' on'); no.title = 'No ' + label.toLowerCase() + ' color'; no.setAttribute('aria-label', no.title); no.innerHTML = I('ban', 14);
        c.addEventListener('input', () => { P[key] = c.value; if (!P[onKey]) { P[onKey] = true; no.classList.remove('on'); } applyStyle(); }); c.addEventListener('change', () => { if (S) S._cu = 0; });
        no.onclick = () => { P[onKey] = !P[onKey]; no.classList.toggle('on', !P[onKey]); if (S) S._cu = 0; applyStyle(); };
        w.append(lab, c, no); return w;
    }
    function drawOpts() {
        const box = $('#ptopts'); box.innerHTML = ''; const v = S.kind === 'vector', tl = S.tool;
        box.appendChild(swatch('fill', 'fillOn', 'Fill')); box.appendChild(swatch('stroke', 'strokeOn', 'Outline'));
        const sz = document.createElement('label'); sz.className = 'sz'; sz.innerHTML = 'Width <input type="range" min="1" max="80" value="' + P.sw + '" aria-label="Width"><b>' + P.sw + '</b>';
        sz.querySelector('input').oninput = (e) => { P.sw = +e.target.value; sz.querySelector('b').textContent = P.sw; applyStyle(); }; sz.querySelector('input').onchange = () => { if (S) S._cu = 0; }; box.appendChild(sz);
        if (tl === 'text') {
            const f = document.createElement('select'); f.className = 'inp'; f.setAttribute('aria-label', 'Font'); FONTS.forEach((o) => { const x = document.createElement('option'); x.value = o[1]; x.textContent = o[0]; f.appendChild(x); }); f.value = P.font; f.onchange = () => { P.font = f.value; applyStyle(); }; box.appendChild(f);
            const n = document.createElement('input'); n.type = 'number'; n.min = 8; n.max = 400; n.value = P.fsize; n.className = 'inp num'; n.title = 'Text size'; n.setAttribute('aria-label', 'Text size'); n.oninput = () => { P.fsize = clamp(+n.value || 48, 8, 400); applyStyle(); }; box.appendChild(n);
        }
        const sep = () => { const s = document.createElement('span'); s.className = 'sep'; box.appendChild(s); };
        sep(); box.appendChild(opt('undo', 'Undo', 'Undo (Ctrl+Z)', undo)); box.appendChild(opt('redo', 'Redo', 'Redo (Ctrl+Y)', redo)); sep();
        const flipV = (fn) => { const b = opt('split', 'Flip', 'Flip up and down', fn); b.querySelector('svg').style.transform = 'rotate(90deg)'; return b; };
        if (v) {
            box.appendChild(opt('copy', 'Copy', 'Duplicate the selected shapes (Ctrl+D)', vDuplicate)); box.appendChild(opt('trash', '', 'Delete the selected shapes (Delete)', vDelete));
            box.appendChild(opt('arrow-up', 'Front', 'Bring to front', () => vOrder(1))); box.appendChild(opt('arrow-down', 'Back', 'Send to back', () => vOrder(-1)));
            box.appendChild(opt('split', 'Flip', 'Flip left and right', () => vFlip(true))); box.appendChild(flipV(() => vFlip(false)));
            box.appendChild(opt('spline', 'Smooth', 'Smooth or sharpen the selected line', vSmooth));
        } else {
            box.appendChild(opt('split', 'Flip', 'Flip left and right', () => rFlip(true))); box.appendChild(flipV(() => rFlip(false)));
            box.appendChild(opt('trash', 'Clear', 'Clear the whole picture', () => { dropSel(); rSnap(); S.ctx.clearRect(0, 0, PW, PH); rCommit(); }));
        }
        sep(); box.appendChild(opt(v ? 'image' : 'spline', v ? 'To bitmap' : 'To vector', v ? 'Turn this costume into a bitmap picture' : 'Turn this costume into a vector shape', convert));
        const z = document.createElement('span'); z.className = 'zoomrow'; z.append(opt('minus', '', 'Zoom out', () => setZoom(P.zoom / 1.25)), Object.assign(document.createElement('b'), { id: 'ptzoom', textContent: Math.round(P.zoom * 100) + '%' }), opt('plus', '', 'Zoom in', () => setZoom(P.zoom * 1.25)), opt('focus', '', 'Fit to window', () => setZoom(1))); box.appendChild(z);
    }
    // a change of color or width goes to the selected shapes too
    function applyStyle() {
        if (!S || S.kind !== 'vector') return;
        const sel = selObjs(); if (!sel.length) return;
        if (!S._cu) { vPush(); S._cu = 1; }
        sel.forEach((o) => {
            if (o.t === 'text') { o.fill = P.fillOn ? P.fill : null; o.size = P.fsize; o.font = P.font; if (P.strokeOn) { o.stroke = P.stroke; o.sw = P.sw; } else o.stroke = null; return; }
            if (o.t === 'image') return;
            const open = o.t === 'path' && !o.closed;
            o.fill = open ? null : (P.fillOn ? P.fill : null); o.stroke = P.strokeOn ? P.stroke : (open && P.fillOn ? P.fill : null); o.sw = P.sw;
        });
        renderVec(); vSaveSoon();
    }

    /* ---------- vector: drawing and selecting ---------- */
    const selObjs = () => S.doc.objs.filter((o) => S.sel.includes(o.id));
    const svgEl = () => $('#ptsvg');
    function k1() { return 480 / (svgEl().getBoundingClientRect().width || 480); } // stage units per screen pixel
    function sp(e) { const r = svgEl().getBoundingClientRect(); return [(e.clientX - r.left) / r.width * 480 - 240, (e.clientY - r.top) / r.height * 360 - 180]; }
    function renderVec() { $('#ptcontent').innerHTML = S.doc.objs.map((o) => objSvg(o, true)).join(''); drawUi(); }
    function lbox(o) { // the shape's box before its matrix is applied
        const g = $('#ptcontent').querySelector('[data-id="' + o.id + '"]'); const el = g && g.firstElementChild;
        try { const b = el.getBBox(); if (b.width || b.height) return [b.x, b.y, b.x + b.width, b.y + b.height]; } catch (e) { }
        if (o.t === 'path') { const xs = o.pts.map((p) => p[0]), ys = o.pts.map((p) => p[1]); return [Math.min(...xs), Math.min(...ys), Math.max(...xs), Math.max(...ys)]; }
        return [0, 0, 1, 1];
    }
    function corners(o) { const b = lbox(o); return [[b[0], b[1]], [b[2], b[1]], [b[2], b[3]], [b[0], b[3]]].map((p) => ap(o.m, p[0], p[1])); }
    function aabb(o) { const c = corners(o), xs = c.map((p) => p[0]), ys = c.map((p) => p[1]); return [Math.min(...xs), Math.min(...ys), Math.max(...xs), Math.max(...ys)]; }
    // the frame around the selection: one object keeps its own tilt, several use the screen axes
    function frame() {
        const sel = selObjs(); if (!sel.length) return null;
        const th = sel.length === 1 ? Math.atan2(sel[0].m[1], sel[0].m[0]) : 0, ex = [Math.cos(th), Math.sin(th)], ey = [-Math.sin(th), Math.cos(th)];
        let u0 = 1e9, u1 = -1e9, v0 = 1e9, v1 = -1e9;
        sel.forEach((o) => corners(o).forEach((p) => { const u = p[0] * ex[0] + p[1] * ex[1], v = p[0] * ey[0] + p[1] * ey[1]; u0 = Math.min(u0, u); u1 = Math.max(u1, u); v0 = Math.min(v0, v); v1 = Math.max(v1, v); }));
        return { th, ex, ey, u0, v0, w: u1 - u0, h: v1 - v0, at: (a, b) => [ex[0] * (u0 + a * (u1 - u0)) + ey[0] * (v0 + b * (v1 - v0)), ex[1] * (u0 + a * (u1 - u0)) + ey[1] * (v0 + b * (v1 - v0))] };
    }
    function drawUi() {
        const ui = $('#ptui'); if (!ui || !S || S.kind !== 'vector') return; const k = k1(), r = 5 * k; let h = '';
        const sel = selObjs();
        if (S.tool === 'reshape') {
            sel.forEach((o) => { if (o.t !== 'path') return; o.pts.forEach((p, i) => { const w = ap(o.m, p[0], p[1]); h += '<circle data-node="' + o.id + ':' + i + '" cx="' + w[0] + '" cy="' + w[1] + '" r="' + r * 1.1 + '" fill="#fff" stroke="#0891b2" stroke-width="' + 2 * k + '"/>'; }); });
        } else if (sel.length && S.tool === 'select') {
            const f = frame(), p = [f.at(0, 0), f.at(1, 0), f.at(1, 1), f.at(0, 1)]; h += '<polygon points="' + p.map((q) => q.join(',')).join(' ') + '" fill="none" stroke="#0891b2" stroke-width="' + 1.5 * k + '" stroke-dasharray="' + 5 * k + ' ' + 3 * k + '" pointer-events="none"/>';
            [[0, 0], [.5, 0], [1, 0], [1, .5], [1, 1], [.5, 1], [0, 1], [0, .5]].forEach((q) => { const w = f.at(q[0], q[1]); h += '<rect data-h="' + q.join(',') + '" x="' + (w[0] - r) + '" y="' + (w[1] - r) + '" width="' + 2 * r + '" height="' + 2 * r + '" rx="' + r * .3 + '" fill="#fff" stroke="#0891b2" stroke-width="' + 1.6 * k + '"/>'; });
            const top = f.at(.5, 0), rp = [top[0] - f.ey[0] * 26 * k, top[1] - f.ey[1] * 26 * k]; h += '<line x1="' + top[0] + '" y1="' + top[1] + '" x2="' + rp[0] + '" y2="' + rp[1] + '" stroke="#0891b2" stroke-width="' + 1.5 * k + '" pointer-events="none"/><circle data-h="rot" cx="' + rp[0] + '" cy="' + rp[1] + '" r="' + r * 1.2 + '" fill="#0891b2" stroke="#fff" stroke-width="' + 1.5 * k + '"/>';
        }
        if (S.marquee) { const m = S.marquee; h += '<rect x="' + Math.min(m[0], m[2]) + '" y="' + Math.min(m[1], m[3]) + '" width="' + Math.abs(m[2] - m[0]) + '" height="' + Math.abs(m[3] - m[1]) + '" fill="rgba(8,145,178,.12)" stroke="#0891b2" stroke-width="' + k + '" stroke-dasharray="' + 4 * k + ' ' + 3 * k + '" pointer-events="none"/>'; }
        if (S.poly) { const p = S.poly.pts.concat(S.poly.hover ? [S.poly.hover] : []); h += '<polyline points="' + p.map((q) => q.join(',')).join(' ') + '" fill="none" stroke="#0891b2" stroke-width="' + 2 * k + '" stroke-dasharray="' + 5 * k + ' ' + 3 * k + '" pointer-events="none"/>' + S.poly.pts.map((q, i) => '<circle cx="' + q[0] + '" cy="' + q[1] + '" r="' + (i ? 3 : 5) * k + '" fill="#fff" stroke="#0891b2" stroke-width="' + k + '" pointer-events="none"/>').join(''); }
        if (S.preview) h += S.preview;
        ui.innerHTML = h; updateCenter();
    }
    function updateCenter() {
        const m = $('#ptcenter'); if (!m || !S) return; const ox = S.kind === 'vector' ? S.doc.ox : (S.cx - PW / 2) / 2, oy = S.kind === 'vector' ? S.doc.oy : (S.cy - PH / 2) / 2;
        m.style.left = ((ox + 240) / 480 * 100) + '%'; m.style.top = ((oy + 180) / 360 * 100) + '%'; m.style.display = S.t.isStage ? 'none' : 'block';
    }
    function vPush() { S.undo.push(JSON.stringify(S.doc)); if (S.undo.length > 60) S.undo.shift(); S.redo = []; }
    function vDirty() { renderVec(); vSaveSoon(); }
    let saveT = 0; function vSaveSoon() { S.dirty = true; clearTimeout(saveT); saveT = setTimeout(flush, 300); }
    function newObj(o) { o.id = newId(); o.m = ID(); S.doc.objs.push(o); return o; }
    const strokeFor = () => P.strokeOn ? P.stroke : null;
    function hitObj(e) { const g = e.target.closest && e.target.closest('[data-id]'); return g ? S.doc.objs.find((o) => o.id === g.dataset.id) : null; }

    function bindCanvas() {
        const box = $('#ptbox'); let down = null;
        box.addEventListener('pointerdown', (e) => {
            if (!S || e.button > 0) return; if (S.tool === 'hand') { const v = $('#ptview'); down = { hand: true, x: e.clientX, y: e.clientY, sl: v.scrollLeft, st: v.scrollTop }; box.setPointerCapture(e.pointerId); return; }
            box.setPointerCapture(e.pointerId); down = S.kind === 'vector' ? vDown(e) : rDown(e);
        });
        box.addEventListener('pointermove', (e) => { if (!S) return; if (down && down.hand) { const v = $('#ptview'); v.scrollLeft = down.sl - (e.clientX - down.x); v.scrollTop = down.st - (e.clientY - down.y); return; } if (S.kind === 'vector') vMove(e, down); else rMove(e, down); });
        const up = (e) => { if (!S) return; const d = down; down = null; if (d && d.hand) return; if (S.kind === 'vector') vUp(e, d); else rUp(e, d); };
        box.addEventListener('pointerup', up); box.addEventListener('pointercancel', up);
        box.addEventListener('dblclick', (e) => { if (S && S.kind === 'vector') vDbl(e); });
    }
    function vDown(e) {
        const p = sp(e), tool = S.tool, k = k1(); S._cu = 0;
        if (tool === 'select' || tool === 'reshape') {
            const hd = e.target.closest('[data-h]'), nd = e.target.closest('[data-node]');
            if (hd) { const f = frame(), key = hd.dataset.h; vPush(); const orig = selObjs().map((o) => [o, o.m.slice()]); if (key === 'rot') { const c = f.at(.5, .5); return { type: 'rot', f, c, a0: Math.atan2(p[1] - c[1], p[0] - c[0]), orig }; } const q = key.split(',').map(Number); return { type: 'scale', f, u: q[0], v: q[1], A: f.at(1 - q[0], 1 - q[1]), orig }; }
            if (nd) { const [id, i] = nd.dataset.node.split(':'); const o = S.doc.objs.find((x) => x.id === id); vPush(); return { type: 'node', o, i: +i }; }
            const o = hitObj(e);
            if (tool === 'reshape') { if (o) { if (o.t !== 'path') toPath(o); S.sel = [o.id]; } else S.sel = []; drawUi(); return null; }
            if (o) { if (e.shiftKey) S.sel = S.sel.includes(o.id) ? S.sel.filter((x) => x !== o.id) : S.sel.concat(o.id); else if (!S.sel.includes(o.id)) S.sel = [o.id]; drawOptsSoon(); vPush(); drawUi(); return { type: 'move', p, orig: selObjs().map((x) => [x, x.m.slice()]), moved: false }; }
            if (!e.shiftKey) S.sel = []; S.marquee = [p[0], p[1], p[0], p[1]]; drawUi(); return { type: 'marquee' };
        }
        if (tool === 'brush') return { type: 'brush', pts: [p] };
        if (tool === 'line' || tool === 'rect' || tool === 'ellipse') return { type: 'shape', a: p };
        if (tool === 'eraser') { vPush(); const d = { type: 'erase', n: 0 }; eraseAt(e, d); return d; }
        if (tool === 'poly') { if (!S.poly) S.poly = { pts: [p], hover: null }; else { const f = S.poly.pts[0]; if (S.poly.pts.length > 2 && Math.hypot(p[0] - f[0], p[1] - f[1]) < 8 * k) { finishPoly(true); return null; } S.poly.pts.push(p); } drawUi(); return null; }
        if (tool === 'text') { const o = hitObj(e); askText(o && o.t === 'text' ? o.s : '', (s) => { vPush(); if (o && o.t === 'text') { o.s = s; } else { const n = newObj({ t: 'text', x: p[0], y: p[1], s, size: P.fsize, font: P.font, fill: P.fillOn ? P.fill : '#000000', stroke: null, sw: 1 }); S.sel = [n.id]; } vDirty(); }); return null; }
        if (tool === 'fill') { const o = hitObj(e); if (o && o.t !== 'image') { vPush(); const open = o.t === 'path' && !o.closed; if (open) o.stroke = P.fill; else o.fill = P.fill; vDirty(); } return null; }
        if (tool === 'pick') { const o = hitObj(e); if (o) { const c = o.fill || o.stroke; if (c) { P.fill = c; P.fillOn = true; drawOpts(); } } return null; }
        if (tool === 'center') { vPush(); S.doc.ox = p[0]; S.doc.oy = p[1]; updateCenter(); vSaveSoon(); return null; }
        return null;
    }
    let optT = 0; function drawOptsSoon() { clearTimeout(optT); optT = setTimeout(() => { const o = selObjs()[0]; if (o && o.t !== 'image') { if (o.fill) { P.fill = o.fill; P.fillOn = true; } else if (o.t !== 'path' || o.closed) P.fillOn = false; if (o.stroke) { P.stroke = o.stroke; P.strokeOn = true; } if (o.sw) P.sw = clamp(o.sw, 1, 80); drawOpts(); } }, 0); }
    function eraseAt(e, d) { const els = document.elementsFromPoint(e.clientX, e.clientY); for (const el of els) { const g = el.closest && el.closest('[data-id]'); if (g) { const i = S.doc.objs.findIndex((o) => o.id === g.dataset.id); if (i >= 0) { S.doc.objs.splice(i, 1); S.sel = S.sel.filter((x) => x !== g.dataset.id); d.n++; renderVec(); } break; } } }
    function vMove(e, d) {
        if (S.tool === 'poly' && S.poly) { S.poly.hover = sp(e); drawUi(); return; }
        if (!d) return; const p = sp(e), k = k1();
        if (d.type === 'move') { let dx = p[0] - d.p[0], dy = p[1] - d.p[1]; if (!d.moved && Math.hypot(dx, dy) < 3 * k) return; d.moved = true; if (e.shiftKey) { if (Math.abs(dx) > Math.abs(dy)) dy = 0; else dx = 0; } d.orig.forEach(([o, m]) => { o.m = mul(T(dx, dy), m); }); renderVec(); }
        else if (d.type === 'scale') { const f = d.f, A = d.A, O = f.at(0, 0); const pu = (p[0] - O[0]) * f.ex[0] + (p[1] - O[1]) * f.ex[1] + f.u0 * 0, pv = (p[0] - O[0]) * f.ey[0] + (p[1] - O[1]) * f.ey[1]; const au = (1 - d.u) * f.w, av = (1 - d.v) * f.h; let su = d.u === .5 ? 1 : (pu - au) / ((2 * d.u - 1) * f.w || 1), sv = d.v === .5 ? 1 : (pv - av) / ((2 * d.v - 1) * f.h || 1); if (e.shiftKey && d.u !== .5 && d.v !== .5) { const s = Math.max(Math.abs(su), Math.abs(sv)); su = Math.sign(su || 1) * s; sv = Math.sign(sv || 1) * s; } if (Math.abs(su) < .02) su = .02; if (Math.abs(sv) < .02) sv = .02; const R = rotM(f.th), W = mul(T(A[0], A[1]), mul(R, mul([su, 0, 0, sv, 0, 0], mul(inv(R), T(-A[0], -A[1]))))); d.orig.forEach(([o, m]) => { o.m = mul(W, m); }); renderVec(); }
        else if (d.type === 'rot') { let a = Math.atan2(p[1] - d.c[1], p[0] - d.c[0]) - d.a0; if (e.shiftKey) a = Math.round(a / (Math.PI / 12)) * Math.PI / 12; const R = rotM(a), W = mul(T(d.c[0], d.c[1]), mul(R, T(-d.c[0], -d.c[1]))); d.orig.forEach(([o, m]) => { o.m = mul(W, m); }); renderVec(); }
        else if (d.type === 'node') { const q = ap(inv(d.o.m), p[0], p[1]); d.o.pts[d.i] = [q[0], q[1]]; renderVec(); }
        else if (d.type === 'marquee') { S.marquee[2] = p[0]; S.marquee[3] = p[1]; drawUi(); }
        else if (d.type === 'brush') { const l = d.pts[d.pts.length - 1]; if (Math.hypot(p[0] - l[0], p[1] - l[1]) > 0.8 * k) { d.pts.push(p); S.preview = '<path d="M' + d.pts.map((q) => q.join(' ')).join('L') + '" fill="none" stroke="' + P.fill + '" stroke-width="' + P.sw + '" stroke-linecap="round" stroke-linejoin="round" pointer-events="none"/>'; drawUi(); } }
        else if (d.type === 'shape') { d.b = p; S.preview = shape(shapeObj(d, e.shiftKey), false); drawUi(); }
        else if (d.type === 'erase') eraseAt(e, d);
    }
    function boxOf(a, b, shift) { let x0 = a[0], y0 = a[1], x1 = b[0], y1 = b[1]; if (shift) { const m = Math.max(Math.abs(x1 - x0), Math.abs(y1 - y0)); x1 = x0 + (x1 >= x0 ? m : -m); y1 = y0 + (y1 >= y0 ? m : -m); } return [Math.min(x0, x1), Math.min(y0, y1), Math.abs(x1 - x0), Math.abs(y1 - y0)]; }
    function shapeObj(d, shift) {
        const t = S.tool, a = d.a, b = d.b || d.a;
        if (t === 'line') { let q = b; if (shift) { const dx = b[0] - a[0], dy = b[1] - a[1], ang = Math.round(Math.atan2(dy, dx) / (Math.PI / 4)) * Math.PI / 4, l = Math.hypot(dx, dy); q = [a[0] + Math.cos(ang) * l, a[1] + Math.sin(ang) * l]; } return { t: 'path', pts: [a, q], closed: false, smooth: false, fill: null, stroke: P.strokeOn ? P.stroke : P.fill, sw: P.sw }; }
        const bx = boxOf(a, b, shift), fill = P.fillOn ? P.fill : null, stroke = strokeFor();
        if (t === 'rect') return { t: 'rect', x: bx[0], y: bx[1], w: bx[2], h: bx[3], r: 0, fill, stroke, sw: P.sw };
        return { t: 'ellipse', cx: bx[0] + bx[2] / 2, cy: bx[1] + bx[3] / 2, rx: bx[2] / 2, ry: bx[3] / 2, fill, stroke, sw: P.sw };
    }
    function vUp(e, d) {
        if (!d) return; S.preview = '';
        if (d.type === 'marquee') { const m = S.marquee; S.marquee = null; const x0 = Math.min(m[0], m[2]), x1 = Math.max(m[0], m[2]), y0 = Math.min(m[1], m[3]), y1 = Math.max(m[1], m[3]); const hit = S.doc.objs.filter((o) => { const b = aabb(o); return b[0] <= x1 && b[2] >= x0 && b[1] <= y1 && b[3] >= y0; }).map((o) => o.id); S.sel = e.shiftKey ? [...new Set(S.sel.concat(hit))] : hit; drawUi(); drawOptsSoon(); return; }
        if (d.type === 'move') { if (!d.moved) { S.undo.pop(); } else vSaveSoon(); drawUi(); return; }
        if (d.type === 'scale' || d.type === 'rot' || d.type === 'node') { vDirty(); return; }
        if (d.type === 'brush') { if (d.pts.length < 2) d.pts.push([d.pts[0][0] + .01, d.pts[0][1]]); vPush(); const pts = simplify(d.pts, 0.9 * k1()); newObj({ t: 'path', pts, closed: false, smooth: true, fill: null, stroke: P.fill, sw: P.sw }); vDirty(); return; }
        if (d.type === 'shape') { if (!d.b || Math.hypot(d.b[0] - d.a[0], d.b[1] - d.a[1]) < 2) { drawUi(); return; } vPush(); const o = newObj(shapeObj(d, e.shiftKey)); S.sel = [o.id]; vDirty(); return; }
        if (d.type === 'erase') { if (d.n) vSaveSoon(); else S.undo.pop(); }
    }
    function vDbl(e) {
        if (S.tool === 'poly') { finishPoly(false); return; }
        if (S.tool === 'select') { const o = hitObj(e); if (o && o.t === 'text') askText(o.s, (s) => { vPush(); o.s = s; vDirty(); }); }
        if (S.tool === 'reshape') {
            const nd = e.target.closest('[data-node]'), o = selObjs()[0];
            if (nd) { const [id, i] = nd.dataset.node.split(':'); const ob = S.doc.objs.find((x) => x.id === id); if (ob.pts.length > 2) { vPush(); ob.pts.splice(+i, 1); vDirty(); } }
            else if (o && o.t === 'path') { const p = ap(inv(o.m), ...sp(e)); let best = 0, bd = 1e9; const n = o.pts.length, segs = o.closed ? n : n - 1; for (let i = 0; i < segs; i++) { const a = o.pts[i], b = o.pts[(i + 1) % n], dd = Math.hypot(p[0] - (a[0] + b[0]) / 2, p[1] - (a[1] + b[1]) / 2); if (dd < bd) { bd = dd; best = i; } } vPush(); o.pts.splice(best + 1, 0, [p[0], p[1]]); vDirty(); }
        }
    }
    function finishPoly(closed) {
        const pl = S.poly; S.poly = null; if (!pl || pl.pts.length < 2) { drawUi(); return; }
        const pts = pl.pts.slice(); if (!closed && pts.length > 2) { const l = pts[pts.length - 1], b = pts[pts.length - 2]; if (Math.hypot(l[0] - b[0], l[1] - b[1]) < 1) pts.pop(); }
        vPush(); const cl = closed || pts.length > 2; const o = newObj({ t: 'path', pts, closed: cl, smooth: false, fill: cl && P.fillOn ? P.fill : null, stroke: P.strokeOn ? P.stroke : (cl ? null : P.fill), sw: P.sw }); S.sel = [o.id]; vDirty();
    }
    function simplify(pts, tol) { // Ramer-Douglas-Peucker
        if (pts.length < 3) return pts; let max = 0, idx = 0; const a = pts[0], b = pts[pts.length - 1], dx = b[0] - a[0], dy = b[1] - a[1], len = Math.hypot(dx, dy) || 1e-9;
        for (let i = 1; i < pts.length - 1; i++) { const d = Math.abs(dy * pts[i][0] - dx * pts[i][1] + b[0] * a[1] - b[1] * a[0]) / len; if (d > max) { max = d; idx = i; } }
        if (max > tol) { const l = simplify(pts.slice(0, idx + 1), tol), r = simplify(pts.slice(idx), tol); return l.slice(0, -1).concat(r); } return [a, b];
    }
    function toPath(o) { // rectangles and circles become editable points
        const m = o.m; let pts, smooth = false;
        if (o.t === 'rect') pts = [[o.x, o.y], [o.x + o.w, o.y], [o.x + o.w, o.y + o.h], [o.x, o.y + o.h]];
        else if (o.t === 'ellipse') { smooth = true; pts = Array.from({ length: 8 }, (_, i) => [o.cx + Math.cos(i * Math.PI / 4) * o.rx, o.cy + Math.sin(i * Math.PI / 4) * o.ry]); }
        else return; vPush(); const keep = { id: o.id, fill: o.fill, stroke: o.stroke, sw: o.sw }; Object.keys(o).forEach((k) => delete o[k]); Object.assign(o, keep, { t: 'path', pts, closed: true, smooth, m }); vDirty();
    }
    function vDuplicate() { const sel = selObjs(); if (!sel.length) return; vPush(); S.sel = sel.map((o) => { const c = JSON.parse(JSON.stringify(o)); c.id = newId(); c.m = mul(T(10, 10), c.m); S.doc.objs.push(c); return c.id; }); vDirty(); }
    function vDelete() { if (!S.sel.length) return; vPush(); S.doc.objs = S.doc.objs.filter((o) => !S.sel.includes(o.id)); S.sel = []; vDirty(); }
    function vOrder(dir) { const sel = selObjs(); if (!sel.length) return; vPush(); const rest = S.doc.objs.filter((o) => !sel.includes(o)); S.doc.objs = dir > 0 ? rest.concat(sel) : sel.concat(rest); vDirty(); }
    function vFlip(h) { const sel = S.sel.length ? selObjs() : S.doc.objs; if (!sel.length) return; vPush(); let x0 = 1e9, x1 = -1e9, y0 = 1e9, y1 = -1e9; sel.forEach((o) => { const b = aabb(o); x0 = Math.min(x0, b[0]); x1 = Math.max(x1, b[2]); y0 = Math.min(y0, b[1]); y1 = Math.max(y1, b[3]); }); const cx = (x0 + x1) / 2, cy = (y0 + y1) / 2, W = h ? [-1, 0, 0, 1, 2 * cx, 0] : [1, 0, 0, -1, 0, 2 * cy]; sel.forEach((o) => { o.m = mul(W, o.m); }); vDirty(); }
    function vSmooth() { const sel = selObjs().filter((o) => o.t === 'path'); if (!sel.length) return E.toast('Pick a line or polygon first!'); vPush(); const to = !sel[0].smooth; sel.forEach((o) => { o.smooth = to; }); vDirty(); }

    /* ---------- saving ---------- */
    function flush() {
        clearTimeout(saveT); if (!S) return;
        if (S.kind === 'raster') { dropSel(true); if (S.dirty) saveRaster(); return; }
        if (S.dirty) saveVector();
    }
    function saveVector() {
        const c = S.c, t = S.t; S.dirty = false; const g = $('#ptcontent'); let bb = null;
        if (S.doc.objs.length) { try { const b = g.getBBox(); if (b.width || b.height) bb = b; } catch (e) { } }
        let vb, w, h, cx, cy; const body = S.doc.objs.map((o) => objSvg(o, false)).join('');
        if (t.isStage) { vb = [-240, -180, 480, 360]; w = 480; h = 360; cx = 240; cy = 180; }
        else if (!bb) { vb = [0, 0, 2, 2]; w = 2; h = 2; cx = 1; cy = 1; }
        else { const pad = Math.max(2, ...S.doc.objs.map((o) => (o.sw || 0) * Math.max(1, Math.hypot(o.m[0], o.m[1])) / 2 + 2)); vb = [bb.x - pad, bb.y - pad, bb.width + 2 * pad, bb.height + 2 * pad]; w = vb[2]; h = vb[3]; cx = S.doc.ox - vb[0]; cy = S.doc.oy - vb[1]; }
        c.kind = 'vector'; c.vec = JSON.parse(JSON.stringify(S.doc)); c.src = toUri(svgDoc(vb, w, h, body)); c.w = w; c.h = h; c.cx = cx; c.cy = cy; c.res = 1; c._img = null; c._p = null;
        E.rt.costumeImage(c).then(() => { E.rt.render(); E.drawSprites(); drawList(); }); E.changed();
    }

    /* ---------- bitmap ---------- */
    function rSnap() { S.undo.push({ d: S.ctx.getImageData(0, 0, PW, PH), cx: S.cx, cy: S.cy }); if (S.undo.length > 25) S.undo.shift(); S.redo = []; }
    function rCommit() { S.dirty = true; updateCenter(); clearTimeout(saveT); saveT = setTimeout(() => { if (S && S.kind === 'raster' && S.rs) return; flush(); }, 300); }
    function rp(e) { const r = $('#ptcv').getBoundingClientRect(); return [(e.clientX - r.left) / r.width * PW, (e.clientY - r.top) / r.height * PH]; }
    function rStyle(ctx, erase, color) { ctx.lineCap = 'round'; ctx.lineJoin = 'round'; ctx.lineWidth = Math.max(1, P.sw * 2); ctx.strokeStyle = color; ctx.fillStyle = color; ctx.globalCompositeOperation = erase ? 'destination-out' : 'source-over'; }
    function rDown(e) {
        const p = rp(e), tl = S.tool, ctx = S.ctx; S._cu = 0;
        if (tl === 'pick') { const d = ctx.getImageData(Math.round(clamp(p[0], 0, PW - 1)), Math.round(clamp(p[1], 0, PH - 1)), 1, 1).data; if (d[3]) { P.fill = '#' + [d[0], d[1], d[2]].map((x) => x.toString(16).padStart(2, '0')).join(''); P.fillOn = true; drawOpts(); } return null; }
        if (tl === 'center') { rSnap(); S.cx = p[0]; S.cy = p[1]; rCommit(); return null; }
        if (tl === 'fill') { rSnap(); flood(Math.round(p[0]), Math.round(p[1]), P.fill); rCommit(); return null; }
        if (tl === 'text') { askText('', (s) => { rSnap(); ctx.save(); ctx.fillStyle = P.fill; ctx.font = '700 ' + (P.fsize * 2) + 'px ' + P.font; ctx.textBaseline = 'alphabetic'; s.split('\n').forEach((l, i) => ctx.fillText(l, p[0], p[1] + i * P.fsize * 2.3)); ctx.restore(); rCommit(); }); return null; }
        if (tl === 'select') return rSelDown(p);
        rSnap(); const d = { type: tl, a: p, last: p, base: ['line', 'rect', 'ellipse'].includes(tl) ? ctx.getImageData(0, 0, PW, PH) : null };
        if (tl === 'brush' || tl === 'eraser') { ctx.save(); rStyle(ctx, tl === 'eraser', P.fill); ctx.beginPath(); ctx.arc(p[0], p[1], P.sw, 0, 7); ctx.fill(); ctx.restore(); }
        if (tl === 'pencil') pencil(p, p);
        return d;
    }
    function pencil(a, b) { const ctx = S.ctx, n = Math.max(1, Math.ceil(Math.hypot(b[0] - a[0], b[1] - a[1]))), s = Math.max(2, Math.round(P.sw)); ctx.save(); ctx.globalCompositeOperation = 'source-over'; ctx.fillStyle = P.fill; for (let i = 0; i <= n; i++) { const x = a[0] + (b[0] - a[0]) * i / n, y = a[1] + (b[1] - a[1]) * i / n; ctx.fillRect(Math.round(x - s / 2), Math.round(y - s / 2), s, s); } ctx.restore(); }
    function rMove(e, d) {
        if (!d) return; const p = rp(e), ctx = S.ctx;
        if (d.type === 'brush' || d.type === 'eraser') { ctx.save(); rStyle(ctx, d.type === 'eraser', P.fill); ctx.beginPath(); ctx.moveTo(d.last[0], d.last[1]); ctx.lineTo(p[0], p[1]); ctx.stroke(); ctx.restore(); d.last = p; }
        else if (d.type === 'pencil') { pencil(d.last, p); d.last = p; }
        else if (d.type === 'sel') {
            const rs = S.rs;
            if (rs && d.mode === 'move') { if (!rs.float) liftSel(); rs.fx = d.fx + (p[0] - d.a[0]); rs.fy = d.fy + (p[1] - d.a[1]); drawOverlay(); }
            else if (d.mode === 'new') { S.rs = { x: Math.min(d.a[0], p[0]), y: Math.min(d.a[1], p[1]), w: Math.abs(p[0] - d.a[0]), h: Math.abs(p[1] - d.a[1]), float: null }; S.rs.fx = S.rs.x; S.rs.fy = S.rs.y; drawOverlay(); }
        }
        else if (d.base) { ctx.putImageData(d.base, 0, 0); ctx.save(); const t = d.type; if (t === 'line') { rStyle(ctx, false, P.strokeOn ? P.stroke : P.fill); ctx.beginPath(); ctx.moveTo(d.a[0], d.a[1]); ctx.lineTo(p[0], p[1]); ctx.stroke(); } else { const bx = boxOf(d.a, p, e.shiftKey); ctx.beginPath(); if (t === 'rect') ctx.rect(bx[0], bx[1], bx[2], bx[3]); else ctx.ellipse(bx[0] + bx[2] / 2, bx[1] + bx[3] / 2, bx[2] / 2, bx[3] / 2, 0, 0, 7); if (P.fillOn) { ctx.fillStyle = P.fill; ctx.fill(); } if (P.strokeOn) { rStyle(ctx, false, P.stroke); ctx.stroke(); } } ctx.restore(); }
    }
    function rUp(e, d) {
        if (!d) return;
        if (d.type === 'sel') { if (d.mode === 'new' && (!S.rs || S.rs.w < 3 || S.rs.h < 3)) S.rs = null; drawOverlay(); return; }
        rCommit();
    }
    function rSelDown(p) {
        const rs = S.rs; if (rs && p[0] >= rs.fx && p[0] <= rs.fx + rs.w && p[1] >= rs.fy && p[1] <= rs.fy + rs.h) { if (!rs.float) rSnap(); return { type: 'sel', mode: 'move', a: p, fx: rs.fx, fy: rs.fy }; }
        dropSel(); return { type: 'sel', mode: 'new', a: p };
    }
    function liftSel() { const rs = S.rs; if (!rs || rs.float) return; const c = document.createElement('canvas'); c.width = Math.max(1, Math.round(rs.w)); c.height = Math.max(1, Math.round(rs.h)); c.getContext('2d').drawImage($('#ptcv'), Math.round(rs.x), Math.round(rs.y), c.width, c.height, 0, 0, c.width, c.height); S.ctx.clearRect(Math.round(rs.x), Math.round(rs.y), c.width, c.height); rs.float = c; rs.w = c.width; rs.h = c.height; }
    function dropSel(quiet) { const rs = S && S.rs; if (!rs) return; if (rs.float) { S.ctx.drawImage(rs.float, Math.round(rs.fx), Math.round(rs.fy)); S.dirty = true; } S.rs = null; drawOverlay(); if (!quiet && S.dirty) rCommit(); }
    function drawOverlay() {
        const ov = $('#ptov'), c = ov.getContext('2d'); c.clearRect(0, 0, PW, PH); const rs = S && S.rs; if (!rs) return;
        if (rs.float) c.drawImage(rs.float, Math.round(rs.fx), Math.round(rs.fy)); c.save(); c.lineWidth = 2; c.strokeStyle = '#0891b2'; c.setLineDash([10, 6]); c.strokeRect(rs.fx, rs.fy, rs.w, rs.h); c.restore();
    }
    function rFlip(h) {
        const rs = S.rs;
        if (rs) { if (!rs.float) { rSnap(); liftSel(); } const c = document.createElement('canvas'); c.width = rs.float.width; c.height = rs.float.height; const x = c.getContext('2d'); x.save(); if (h) { x.translate(c.width, 0); x.scale(-1, 1); } else { x.translate(0, c.height); x.scale(1, -1); } x.drawImage(rs.float, 0, 0); x.restore(); rs.float = c; drawOverlay(); return; }
        rSnap(); const c = document.createElement('canvas'); c.width = PW; c.height = PH; c.getContext('2d').drawImage($('#ptcv'), 0, 0); const ctx = S.ctx; ctx.clearRect(0, 0, PW, PH); ctx.save(); if (h) { ctx.translate(PW, 0); ctx.scale(-1, 1); S.cx = PW - S.cx; } else { ctx.translate(0, PH); ctx.scale(1, -1); S.cy = PH - S.cy; } ctx.drawImage(c, 0, 0); ctx.restore(); rCommit();
    }
    function flood(sx, sy, hex) {
        const ctx = S.ctx, img = ctx.getImageData(0, 0, PW, PH), d = img.data, w = PW, h = PH; if (sx < 0 || sy < 0 || sx >= w || sy >= h) return;
        const n = parseInt(hex.slice(1), 16), fr = n >> 16, fg = (n >> 8) & 255, fb = n & 255, i0 = (sy * w + sx) * 4, tr = d[i0], tg = d[i0 + 1], tb = d[i0 + 2], ta = d[i0 + 3];
        if (tr === fr && tg === fg && tb === fb && ta === 255) return;
        const same = (i) => Math.abs(d[i] - tr) + Math.abs(d[i + 1] - tg) + Math.abs(d[i + 2] - tb) + Math.abs(d[i + 3] - ta) < 40, stack = [[sx, sy]];
        while (stack.length) {
            let [x, y] = stack.pop(), i = (y * w + x) * 4; while (x >= 0 && same(i)) { x--; i -= 4; } x++; i += 4; let up = false, dn = false;
            while (x < w && same(i)) { d[i] = fr; d[i + 1] = fg; d[i + 2] = fb; d[i + 3] = 255; if (y > 0) { const k = i - w * 4, ok = same(k); if (ok && !up) { stack.push([x, y - 1]); up = true; } else if (!ok) up = false; } if (y < h - 1) { const k = i + w * 4, ok = same(k); if (ok && !dn) { stack.push([x, y + 1]); dn = true; } else if (!ok) dn = false; } x++; i += 4; }
        }
        ctx.putImageData(img, 0, 0);
    }
    function saveRaster() {
        const c = S.c, t = S.t; S.dirty = false; const ctx = S.ctx, cv = $('#ptcv'); delete c.vec; c.kind = 'raster';
        if (t.isStage) { const o = document.createElement('canvas'); o.width = PW; o.height = PH; o.getContext('2d').drawImage(cv, 0, 0); c.src = o.toDataURL('image/png'); c.w = 480; c.h = 360; c.cx = 240; c.cy = 180; c.res = 2; c._img = null; c._p = null; E.rt.costumeImage(c).then(() => { E.rt.render(); E.drawSprites(); drawList(); }); E.changed(); return; }
        const b = cropBox(); if (!b) { c.src = blankSvg(); c.w = 2; c.h = 2; c.cx = 1; c.cy = 1; c.res = 1; c._img = null; c._p = null; }
        else { const o = document.createElement('canvas'); o.width = b.w; o.height = b.h; o.getContext('2d').putImageData(ctx.getImageData(b.x, b.y, b.w, b.h), 0, 0); c.src = o.toDataURL('image/png'); c.w = b.w / 2; c.h = b.h / 2; c.cx = (S.cx - b.x) / 2; c.cy = (S.cy - b.y) / 2; c.res = 2; c._img = null; c._p = null; }
        E.rt.costumeImage(c).then(() => { E.rt.render(); E.drawSprites(); drawList(); }); E.changed();
    }
    function cropBox() { const d = S.ctx.getImageData(0, 0, PW, PH).data; let x0 = PW, y0 = PH, x1 = -1, y1 = -1; for (let y = 0; y < PH; y++) for (let x = 0; x < PW; x++) if (d[(y * PW + x) * 4 + 3] > 0) { if (x < x0) x0 = x; if (x > x1) x1 = x; if (y < y0) y0 = y; if (y > y1) y1 = y; } return x1 < 0 ? null : { x: x0, y: y0, w: x1 - x0 + 1, h: y1 - y0 + 1 }; }

    /* ---------- vector <-> bitmap ---------- */
    async function convert() {
        flush();
        if (S.kind === 'vector') { // draw the shapes onto the bitmap canvas
            const body = S.doc.objs.map((o) => objSvg(o, false)).join(''), uri = toUri(svgDoc([-240, -180, 480, 360], PW, PH, body)), ox = S.doc.ox, oy = S.doc.oy;
            const im = await new Promise((res, rej) => { const i = new Image(); i.onload = () => res(i); i.onerror = rej; i.src = uri; });
            const ctx = S.ctx; ctx.clearRect(0, 0, PW, PH); ctx.drawImage(im, 0, 0, PW, PH);
            S.kind = 'raster'; S.tool = P.rtool; S.undo = []; S.redo = []; S.cx = S.t.isStage ? PW / 2 : PW / 2 + ox * 2; S.cy = S.t.isStage ? PH / 2 : PH / 2 + oy * 2; S.doc = null; S.sel = []; S.dirty = true; saveRaster();
        } else {
            dropSel(true); const c = S.c, t = S.t; let obj, ox = 0, oy = 0;
            if (!S.dirty && /^data:image\/svg/.test(c.src) && !t.isStage) obj = { t: 'image', x: -c.cx, y: -c.cy, w: c.w, h: c.h, href: c.src };
            else if (t.isStage) { const o = document.createElement('canvas'); o.width = PW; o.height = PH; o.getContext('2d').drawImage($('#ptcv'), 0, 0); obj = { t: 'image', x: -240, y: -180, w: 480, h: 360, href: o.toDataURL('image/png') }; }
            else { const b = cropBox(); if (b) { const o = document.createElement('canvas'); o.width = b.w; o.height = b.h; o.getContext('2d').putImageData(S.ctx.getImageData(b.x, b.y, b.w, b.h), 0, 0); obj = { t: 'image', x: (b.x - PW / 2) / 2, y: (b.y - PH / 2) / 2, w: b.w / 2, h: b.h / 2, href: o.toDataURL('image/png') }; } ox = (S.cx - PW / 2) / 2; oy = (S.cy - PH / 2) / 2; }
            S.kind = 'vector'; S.tool = P.vtool; S.undo = []; S.redo = []; S.sel = []; S.doc = { objs: [], ox, oy }; if (obj) { obj.id = newId(); obj.m = ID(); S.doc.objs.push(obj); } S.ctx.clearRect(0, 0, PW, PH); drawAllUi(); saveVector();
        }
        drawAllUi(); drawList();
    }

    /* ---------- undo, keys, text ---------- */
    function undo() {
        if (!S) return;
        if (S.kind === 'vector') { if (!S.undo.length) return; S.redo.push(JSON.stringify(S.doc)); S.doc = JSON.parse(S.undo.pop()); S.sel = S.sel.filter((id) => S.doc.objs.some((o) => o.id === id)); vDirty(); return; }
        dropSel(true); if (!S.undo.length) return; const u = S.undo.pop(); S.redo.push({ d: S.ctx.getImageData(0, 0, PW, PH), cx: S.cx, cy: S.cy }); S.ctx.putImageData(u.d, 0, 0); S.cx = u.cx; S.cy = u.cy; rCommit();
    }
    function redo() {
        if (!S) return;
        if (S.kind === 'vector') { if (!S.redo.length) return; S.undo.push(JSON.stringify(S.doc)); S.doc = JSON.parse(S.redo.pop()); vDirty(); return; }
        dropSel(true); if (!S.redo.length) return; const u = S.redo.pop(); S.undo.push({ d: S.ctx.getImageData(0, 0, PW, PH), cx: S.cx, cy: S.cy }); S.ctx.putImageData(u.d, 0, 0); S.cx = u.cx; S.cy = u.cy; rCommit();
    }
    let clip = null;
    function onKey(e) {
        if (!S || !E || E.tab !== 'costumes' || document.querySelector('.modal-back') || /^(INPUT|TEXTAREA|SELECT)$/.test((e.target || {}).tagName || '')) return;
        const k = e.key.toLowerCase(), mod = e.ctrlKey || e.metaKey;
        if (mod) {
            if (k === 'z') { e.preventDefault(); e.stopImmediatePropagation(); e.shiftKey ? redo() : undo(); }
            else if (k === 'y') { e.preventDefault(); e.stopImmediatePropagation(); redo(); }
            else if (k === 'd' && S.kind === 'vector') { e.preventDefault(); vDuplicate(); }
            else if (k === 'a' && S.kind === 'vector') { e.preventDefault(); S.sel = S.doc.objs.map((o) => o.id); drawUi(); }
            else if (k === 'c' && S.kind === 'raster' && S.rs) { const rs = S.rs; if (!rs.float) { const c = document.createElement('canvas'); c.width = Math.round(rs.w); c.height = Math.round(rs.h); c.getContext('2d').drawImage($('#ptcv'), Math.round(rs.x), Math.round(rs.y), c.width, c.height, 0, 0, c.width, c.height); clip = c; } else clip = rs.float; }
            else if (k === 'v' && S.kind === 'raster' && clip) { e.preventDefault(); dropSel(); rSnap(); setTool('select'); S.rs = { x: 20, y: 20, fx: 20, fy: 20, w: clip.width, h: clip.height, float: clip }; drawOverlay(); }
            return;
        }
        if (k === 'delete' || k === 'backspace') { e.preventDefault(); if (S.kind === 'vector') { if (S.tool !== 'reshape') vDelete(); } else if (S.rs) { rSnap(); if (!S.rs.float) S.ctx.clearRect(Math.round(S.rs.x), Math.round(S.rs.y), Math.round(S.rs.w), Math.round(S.rs.h)); S.rs = null; drawOverlay(); rCommit(); } return; }
        if (k === 'escape') { if (S.poly) { S.poly = null; drawUi(); } else if (S.kind === 'vector') { S.sel = []; drawUi(); } else dropSel(); return; }
        if (k === 'enter' && S.poly) { finishPoly(false); return; }
        if (S.kind === 'vector' && S.sel.length && k.startsWith('arrow')) { e.preventDefault(); const st = e.shiftKey ? 10 : 1, d = { arrowleft: [-st, 0], arrowright: [st, 0], arrowup: [0, -st], arrowdown: [0, st] }[k]; vPush(); selObjs().forEach((o) => { o.m = mul(T(d[0], d[1]), o.m); }); vDirty(); return; }
        const t = tools(S.kind).find((x) => x[3] === k); if (t && !e.altKey) setTool(t[0]);
    }
    function askText(initial, cb) {
        const body = document.createElement('div'); body.className = 'form'; body.innerHTML = '<label>Text<textarea rows="3" maxlength="300" style="border:1px solid var(--line);border-radius:9px;padding:8px;font:inherit"></textarea></label>';
        const ta = body.querySelector('textarea'); ta.value = initial || '';
        E.modal('Add text', body, [{ label: 'Cancel' }, { label: 'OK', cls: 'pri', run: () => { const s = ta.value; if (!s.trim()) return false; cb(s); } }]);
        setTimeout(() => { ta.focus(); ta.select(); }, 30);
    }

    /* ---------- costume list and library ---------- */
    function drawList() {
        const box = $('#costList'), t = E.target; if (!box) return; box.innerHTML = '';
        t.costumes.forEach((c, i) => {
            const d = document.createElement('div'); d.className = 'citem' + (i === t.cur ? ' on' : ''); d.innerHTML = '<b>' + (i + 1) + '</b><div class="th"><img alt="" src="' + c.src + '"></div><span>' + esc(c.name) + '</span>';
            d.onclick = () => { if (i !== t.cur) { flush(); open(i); E.drawSprites(); E.rt.render(); } };
            d.oncontextmenu = (e) => { e.preventDefault(); E.ctxMenu(e, [['Duplicate', () => { flush(); E.pushUndo(); const n = E.clone(c); n.name = uniqueName(t, c.name); t.costumes.splice(i + 1, 0, n); E.rt.preload(t).then(() => { drawList(); E.drawSprites(); }); E.changed(); }], ['Delete', () => { if (t.costumes.length < 2) return; E.pushUndo(); S = null; t.costumes.splice(i, 1); t.cur = Math.max(0, Math.min(t.cur, t.costumes.length - 1)); open(t.cur); E.drawSprites(); E.rt.render(); E.changed(); }]]); };
            box.appendChild(d);
        });
    }
    function library() {
        flush(); const t = E.target, body = document.createElement('div'); body.className = 'libgrid'; const L = window.TidepoolLib;
        const items = t.isStage ? L.BACKDROPS.map((d) => [d[0], L.svgUri(d[1]), () => L.backdrop(d[0])]) : L.SPRITES.flatMap((d) => d[1].map((cd) => [cd[0], L.costumeOf(cd).src, () => L.costumeOf(cd)]));
        items.forEach((it) => { const b = document.createElement('button'); b.className = 'libitem' + (t.isStage ? ' wide' : ''); b.innerHTML = '<img alt="" src="' + it[1] + '"><span>' + esc(it[0]) + '</span>'; b.onclick = () => { back.remove(); E.pushUndo(); const c = it[2](); c.name = uniqueName(t, c.name); t.costumes.push(c); t.cur = t.costumes.length - 1; E.rt.preload(t).then(() => { show(E); E.drawSprites(); E.rt.render(); }); E.changed(); }; body.appendChild(b); });
        const back = E.modal(t.isStage ? 'Choose a backdrop' : 'Choose a costume', body, [{ label: 'Close' }]);
    }

    /* ---------- sounds ---------- */
    function showSounds(Ed) {
        E = Ed; const pane = $('#soundsPane'), t = E.target;
        pane.innerHTML = '<div class="sdhead"><button id="sdLib" class="btn ptb">' + I('images', 16) + '<span>Library</span></button><button id="sdUp" class="btn ptb">' + I('upload', 16) + '<span>Upload</span></button><button id="sdRec" class="btn ptb">' + I('mic', 16) + '<span>Record</span></button></div><div id="sdList"></div>';
        const list = $('#sdList');
        if (!t.sounds.length) list.innerHTML = '<p class="hint">No sounds yet. Pick some from the library, upload a file, or record your own!</p>';
        t.sounds.forEach((s, i) => {
            const row = document.createElement('div'); row.className = 'sditem';
            row.innerHTML = '<button class="btn play" aria-label="Play">' + I('play', 16) + '</button><input type="text" value="' + esc(s.name) + '" maxlength="30"><button class="btn del" aria-label="Delete">' + I('trash', 16) + '</button>';
            row.querySelector('.play').onclick = () => E.rt.soundBuffer(s).then((b) => E.rt.playBuffer(b, t)).catch(() => E.toast('That sound could not be played'));
            row.querySelector('input').oninput = (e) => { s.name = e.target.value || 'sound'; E.changed(); };
            row.querySelector('.del').onclick = () => { E.pushUndo(); t.sounds.splice(i, 1); showSounds(E); E.changed(); };
            list.appendChild(row);
        });
        $('#sdLib').onclick = () => { const body = document.createElement('div'); body.className = 'libgrid'; window.TidepoolLib.SOUNDS.forEach((d) => { const b = document.createElement('button'); b.className = 'libitem'; b.innerHTML = '<span class="snd">' + I('volume-2', 22) + '</span><span>' + d[0] + '</span>'; b.onclick = () => { back.remove(); E.pushUndo(); t.sounds.push(window.TidepoolLib.soundOf(d[0])); showSounds(E); E.changed(); }; body.appendChild(b); }); const back = E.modal('Choose a sound', body, [{ label: 'Close' }]); };
        $('#sdUp').onclick = () => { const inp = document.createElement('input'); inp.type = 'file'; inp.accept = 'audio/*'; inp.multiple = true; inp.onchange = async () => { for (const f of inp.files) { if (f.size > 8 * 1024 * 1024) { alert(f.name + ' is bigger than 8 MB'); continue; } const src = await new Promise((r) => { const fr = new FileReader(); fr.onload = () => r(fr.result); fr.readAsDataURL(f); }); E.pushUndo(); t.sounds.push({ name: f.name.replace(/\.[^.]+$/, '').slice(0, 24), src }); } showSounds(E); E.changed(); }; inp.click(); };
        $('#sdRec').onclick = record;
    }
    async function record() {
        const btn = $('#sdRec'); if (record.rec) { record.rec.stop(); return; }
        try {
            const stream = await navigator.mediaDevices.getUserMedia({ audio: true }), rec = new MediaRecorder(stream), chunks = []; record.rec = rec; btn.querySelector('span').textContent = 'Stop recording'; btn.classList.add('rec');
            rec.ondataavailable = (e) => chunks.push(e.data);
            rec.onstop = () => { stream.getTracks().forEach((x) => x.stop()); record.rec = null; btn.classList.remove('rec'); const fr = new FileReader(); fr.onload = () => { E.pushUndo(); let n = 1; while (E.target.sounds.some((s) => s.name === 'recording' + n)) n++; E.target.sounds.push({ name: 'recording' + n, src: fr.result }); showSounds(E); E.changed(); }; fr.readAsDataURL(new Blob(chunks, { type: rec.mimeType })); };
            rec.start();
        } catch (e) { alert('The microphone could not be used: ' + e.message); }
    }
    window.TidepoolPaint = { show, showSounds, flush, undo, redo, state: () => S, P, convert };
})();
