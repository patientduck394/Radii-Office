/* Tidepool paint: the costume editor (brush, eraser, line, box, circle, fill, text, color picker, center point) and the Sounds tab. */
(function () {
    'use strict';
    const $ = (s, r) => (r || document).querySelector(s);
    const PW = 960, PH = 720; // painting canvas pixels (twice the stage, so pictures stay sharp)
    let E = null, cv = null, ctx = null, st = null; // st = state of the open costume
    const TOOLS = [['brush', 'Brush'], ['eraser', 'Eraser'], ['line', 'Line'], ['rect', 'Box'], ['ellipse', 'Circle'], ['fill', 'Fill'], ['text', 'Text'], ['pick', 'Pick color'], ['center', 'Set center']];

    function show(Ed) {
        E = Ed; const pane = $('#costumesPane'), t = E.target;
        if (!pane._built) { build(pane); pane._built = true; }
        drawList();
        if (!t.costumes.length) { t.costumes.push({ name: 'costume1', src: blank(), w: 2, h: 2, cx: 1, cy: 1, res: 1 }); }
        open(Math.min(t.cur, t.costumes.length - 1));
    }
    function blank() { const c = document.createElement('canvas'); c.width = 2; c.height = 2; return c.toDataURL('image/png'); }
    function build(pane) {
        pane.innerHTML = '<div class="cl"><div id="costList"></div><div class="cladd"><button id="cNew" class="btn">Paint</button><button id="cUp" class="btn">Upload</button><button id="cLib" class="btn">Library</button></div></div><div class="pt"><div class="ptbar" id="ptbar"></div><div class="ptwrap"><canvas id="ptcv" width="' + PW + '" height="' + PH + '"></canvas></div><div class="ptfoot"><label>Name <input id="ptname" type="text" maxlength="30"></label><button id="ptundo" class="btn">Undo</button><button id="ptredo" class="btn">Redo</button><button id="ptflipx" class="btn">Flip left/right</button><button id="ptflipy" class="btn">Flip up/down</button><button id="ptclear" class="btn">Clear</button></div></div>';
        cv = $('#ptcv'); ctx = cv.getContext('2d', { willReadFrequently: true });
        const bar = $('#ptbar');
        bar.innerHTML = TOOLS.map((t) => '<button class="pttool" data-t="' + t[0] + '">' + t[1] + '</button>').join('') + '<span class="sep"></span><input id="ptcolor" type="color" value="#0ea5e9" aria-label="Color"><label class="sz">Size <input id="ptsize" type="range" min="1" max="60" value="8"></label><label class="chk"><input id="ptfill" type="checkbox" checked> Filled</label>';
        st = { tool: 'brush', color: '#0ea5e9', size: 8, filled: true, undo: [], redo: [], cur: -1, cx: PW / 2, cy: PH / 2 };
        bar.querySelectorAll('.pttool').forEach((b) => { b.onclick = () => { st.tool = b.dataset.t; bar.querySelectorAll('.pttool').forEach((x) => x.classList.toggle('on', x === b)); cv.style.cursor = st.tool === 'pick' ? 'copy' : 'crosshair'; }; });
        bar.querySelector('[data-t=brush]').classList.add('on');
        $('#ptcolor').oninput = (e) => { st.color = e.target.value; }; $('#ptsize').oninput = (e) => { st.size = +e.target.value; }; $('#ptfill').onchange = (e) => { st.filled = e.target.checked; };
        $('#ptundo').onclick = undo; $('#ptredo').onclick = redo; $('#ptclear').onclick = () => { snapshot(); ctx.clearRect(0, 0, PW, PH); commit(); };
        $('#ptflipx').onclick = () => flip(true); $('#ptflipy').onclick = () => flip(false);
        $('#ptname').oninput = (e) => { const c = E.target.costumes[st.cur]; if (c) { c.name = e.target.value || 'costume'; drawList(); E.changed(); } };
        $('#cNew').onclick = () => { E.pushUndo(); const t = E.target; let n = 1; while (t.costumes.some((c) => c.name === 'costume' + n)) n++; t.costumes.push({ name: 'costume' + n, src: blank(), w: 2, h: 2, cx: 1, cy: 1, res: 1 }); t.cur = t.costumes.length - 1; E.rt.preload(t); show(E); E.drawSprites(); };
        $('#cUp').onclick = () => { const inp = document.createElement('input'); inp.type = 'file'; inp.accept = 'image/*'; inp.multiple = true; inp.onchange = async () => { for (const f of inp.files) { try { const c = await E.readCostume(f); const t = E.target; let n = c.name, i = 2; while (t.costumes.some((q) => q.name === n)) n = c.name + i++; c.name = n; t.costumes.push(c); t.cur = t.costumes.length - 1; } catch (e) { alert(e.message); } } E.rt.preload(E.target).then(() => { show(E); E.drawSprites(); E.rt.render(); }); E.changed(); }; inp.click(); };
        $('#cLib').onclick = library;
        let down = null;
        const pos = (e) => { const r = cv.getBoundingClientRect(); return [(e.clientX - r.left) / r.width * PW, (e.clientY - r.top) / r.height * PH]; };
        cv.addEventListener('pointerdown', (e) => {
            const p = pos(e); cv.setPointerCapture(e.pointerId);
            if (st.tool === 'pick') { const d = ctx.getImageData(Math.round(p[0]), Math.round(p[1]), 1, 1).data; if (d[3]) { const hx = '#' + [d[0], d[1], d[2]].map((x) => x.toString(16).padStart(2, '0')).join(''); st.color = hx; $('#ptcolor').value = hx; } return; }
            if (st.tool === 'center') { st.cx = p[0]; st.cy = p[1]; overlay(); const c = E.target.costumes[st.cur]; if (c) { c._center = [p[0], p[1]]; commit(true); } return; }
            if (st.tool === 'fill') { snapshot(); flood(Math.round(p[0]), Math.round(p[1]), st.color); commit(); return; }
            if (st.tool === 'text') { const s = prompt('Text:'); if (s) { snapshot(); ctx.fillStyle = st.color; ctx.font = '700 ' + (st.size * 5 + 24) + 'px system-ui, sans-serif'; ctx.textBaseline = 'middle'; ctx.fillText(s, p[0], p[1]); commit(); } return; }
            snapshot(); down = { start: p, last: p, base: (['line', 'rect', 'ellipse'].includes(st.tool) ? ctx.getImageData(0, 0, PW, PH) : null) };
            if (st.tool === 'brush' || st.tool === 'eraser') dot(p);
        });
        cv.addEventListener('pointermove', (e) => {
            if (!down) return; const p = pos(e);
            if (st.tool === 'brush' || st.tool === 'eraser') { ctx.save(); styleFor(); ctx.beginPath(); ctx.moveTo(down.last[0], down.last[1]); ctx.lineTo(p[0], p[1]); ctx.stroke(); ctx.restore(); down.last = p; }
            else { ctx.putImageData(down.base, 0, 0); ctx.save(); styleFor(); shape(down.start, p, e.shiftKey); ctx.restore(); }
        });
        const up = () => { if (down) { down = null; commit(); } };
        cv.addEventListener('pointerup', up); cv.addEventListener('pointercancel', up);
        function dot(p) { ctx.save(); styleFor(); ctx.beginPath(); ctx.arc(p[0], p[1], st.size / 2, 0, 7); ctx.fillStyle = st.tool === 'eraser' ? '#000' : st.color; ctx.fill(); ctx.restore(); }
        function styleFor() { ctx.lineCap = 'round'; ctx.lineJoin = 'round'; ctx.lineWidth = st.size; ctx.strokeStyle = st.color; ctx.fillStyle = st.color; ctx.globalCompositeOperation = st.tool === 'eraser' ? 'destination-out' : 'source-over'; }
        function shape(a, b, shift) {
            let x0 = a[0], y0 = a[1], x1 = b[0], y1 = b[1];
            if (shift && st.tool !== 'line') { const m = Math.max(Math.abs(x1 - x0), Math.abs(y1 - y0)); x1 = x0 + Math.sign(x1 - x0 || 1) * m; y1 = y0 + Math.sign(y1 - y0 || 1) * m; }
            ctx.beginPath();
            if (st.tool === 'line') { ctx.moveTo(x0, y0); ctx.lineTo(x1, y1); ctx.stroke(); return; }
            if (st.tool === 'rect') ctx.rect(Math.min(x0, x1), Math.min(y0, y1), Math.abs(x1 - x0), Math.abs(y1 - y0)); else ctx.ellipse((x0 + x1) / 2, (y0 + y1) / 2, Math.abs(x1 - x0) / 2, Math.abs(y1 - y0) / 2, 0, 0, 7);
            if (st.filled) ctx.fill(); else ctx.stroke();
        }
    }
    function flood(sx, sy, hex) {
        const img = ctx.getImageData(0, 0, PW, PH), d = img.data, w = PW, h = PH;
        if (sx < 0 || sy < 0 || sx >= w || sy >= h) return;
        const n = parseInt(hex.slice(1), 16), fr = n >> 16, fg = (n >> 8) & 255, fb = n & 255;
        const i0 = (sy * w + sx) * 4, tr = d[i0], tg = d[i0 + 1], tb = d[i0 + 2], ta = d[i0 + 3];
        if (tr === fr && tg === fg && tb === fb && ta === 255) return;
        const same = (i) => Math.abs(d[i] - tr) + Math.abs(d[i + 1] - tg) + Math.abs(d[i + 2] - tb) + Math.abs(d[i + 3] - ta) < 40;
        const stack = [[sx, sy]];
        while (stack.length) {
            let [x, y] = stack.pop(); let i = (y * w + x) * 4;
            while (x >= 0 && same(i)) { x--; i -= 4; }
            x++; i += 4; let up = false, dn = false;
            while (x < w && same(i)) {
                d[i] = fr; d[i + 1] = fg; d[i + 2] = fb; d[i + 3] = 255;
                if (y > 0) { const k = i - w * 4, ok = same(k); if (ok && !up) { stack.push([x, y - 1]); up = true; } else if (!ok) up = false; }
                if (y < h - 1) { const k = i + w * 4, ok = same(k); if (ok && !dn) { stack.push([x, y + 1]); dn = true; } else if (!ok) dn = false; }
                x++; i += 4;
            }
        }
        ctx.putImageData(img, 0, 0);
    }
    function snapshot() { st.undo.push(ctx.getImageData(0, 0, PW, PH)); if (st.undo.length > 25) st.undo.shift(); st.redo = []; }
    function undo() { if (!st.undo.length) return; st.redo.push(ctx.getImageData(0, 0, PW, PH)); ctx.putImageData(st.undo.pop(), 0, 0); commit(); }
    function redo() { if (!st.redo.length) return; st.undo.push(ctx.getImageData(0, 0, PW, PH)); ctx.putImageData(st.redo.pop(), 0, 0); commit(); }
    function flip(h) { snapshot(); const c = document.createElement('canvas'); c.width = PW; c.height = PH; c.getContext('2d').drawImage(cv, 0, 0); ctx.clearRect(0, 0, PW, PH); ctx.save(); if (h) { ctx.translate(PW, 0); ctx.scale(-1, 1); st.cx = PW - st.cx; } else { ctx.translate(0, PH); ctx.scale(1, -1); st.cy = PH - st.cy; } ctx.drawImage(c, 0, 0); ctx.restore(); commit(); }

    let saveT = 0;
    function commit(noPush) { st.dirty = true; overlay(); clearTimeout(saveT); saveT = setTimeout(saveBack, 250); }
    // the picture is cut down to what was drawn; the center point is kept relative to it
    function saveBack() {
        const t = E.target, c = t.costumes[st.cur]; if (!c) return;
        st.dirty = false;
        if (t.isStage) { const o = document.createElement('canvas'); o.width = PW; o.height = PH; o.getContext('2d').drawImage(cv, 0, 0); c.src = o.toDataURL('image/png'); c.w = 480; c.h = 360; c.cx = 240; c.cy = 180; c.res = 2; c._img = null; c._p = null; E.rt.costumeImage(c).then(() => { E.rt.render(); E.drawSprites(); drawList(true); }); E.changed(); return; }
        const img = ctx.getImageData(0, 0, PW, PH), d = img.data; let x0 = PW, y0 = PH, x1 = -1, y1 = -1;
        for (let y = 0; y < PH; y++) for (let x = 0; x < PW; x++) if (d[(y * PW + x) * 4 + 3] > 0) { if (x < x0) x0 = x; if (x > x1) x1 = x; if (y < y0) y0 = y; if (y > y1) y1 = y; }
        if (x1 < 0) { c.src = blank(); c.w = 2; c.h = 2; c.cx = 1; c.cy = 1; c.res = 1; c._img = null; c._p = null; }
        else {
            const w = x1 - x0 + 1, h = y1 - y0 + 1, o = document.createElement('canvas'); o.width = w; o.height = h; o.getContext('2d').putImageData(ctx.getImageData(x0, y0, w, h), 0, 0);
            c.src = o.toDataURL('image/png'); c.w = w / 2; c.h = h / 2; c.cx = (st.cx - x0) / 2; c.cy = (st.cy - y0) / 2; c.res = 2; c._img = null; c._p = null;
        }
        E.rt.costumeImage(c).then(() => { E.rt.render(); E.drawSprites(); drawList(true); });
        E.changed();
    }
    function open(i) {
        const t = E.target; t.cur = i; const c = t.costumes[i]; st.cur = i; st.undo = []; st.redo = []; st.dirty = false;
        ctx.clearRect(0, 0, PW, PH); st.cx = PW / 2; st.cy = PH / 2;
        $('#ptname').value = c ? c.name : '';
        if (c) E.rt.costumeImage(c).then((im) => { // draw the costume with its center on the middle of the canvas
            const s = c.res || 1, w = (im.naturalWidth || c.w * s) , h = (im.naturalHeight || c.h * s);
            const k = t.isStage ? 2 : 2 / (c.res === 2 ? 1 : 1) * (c.res === 2 ? 1 : 1); // everything is drawn 2x
            const dw = c.w * 2, dh = c.h * 2; let dx = PW / 2 - c.cx * 2, dy = PH / 2 - c.cy * 2;
            if (t.isStage) { dx = 0; dy = 0; st.cx = PW / 2; st.cy = PH / 2; }
            ctx.drawImage(im, dx, dy, dw, dh); overlay(); drawList(true); E.rt.render();
        }).catch(() => { });
        overlay(); drawList(true);
    }
    function overlay() { /* the center point is shown by CSS crosshair lines positioned on the wrapper */ const w = $('.ptwrap'); let m = $('#ptcenter'); if (!m) { m = document.createElement('div'); m.id = 'ptcenter'; w.appendChild(m); } m.style.left = (st.cx / PW * 100) + '%'; m.style.top = (st.cy / PH * 100) + '%'; m.style.display = E.target.isStage ? 'none' : 'block'; }
    function drawList(soft) {
        const box = $('#costList'), t = E.target; box.innerHTML = '';
        t.costumes.forEach((c, i) => {
            const d = document.createElement('div'); d.className = 'citem' + (i === t.cur ? ' on' : ''); d.innerHTML = '<b>' + (i + 1) + '</b><div class="th"><img alt="" src="' + c.src + '"></div><span>' + E.esc(c.name) + '</span>';
            d.onclick = () => { if (i !== t.cur) { saveBackNow(); open(i); E.drawSprites(); E.rt.render(); } };
            d.oncontextmenu = (e) => { e.preventDefault(); E.ctxMenu(e, [['Duplicate', () => { E.pushUndo(); const n = E.clone(c); n.name = c.name + '2'; t.costumes.splice(i + 1, 0, n); E.rt.preload(t).then(() => { drawList(); E.drawSprites(); }); E.changed(); }], ['Delete', () => { if (t.costumes.length < 2) return; E.pushUndo(); t.costumes.splice(i, 1); t.cur = Math.max(0, Math.min(t.cur, t.costumes.length - 1)); open(t.cur); E.drawSprites(); E.rt.render(); E.changed(); }]]); };
            box.appendChild(d);
        });
    }
    function saveBackNow() { clearTimeout(saveT); if (st && st.dirty && st.cur >= 0 && E.target.costumes[st.cur]) saveBackSync(); }
    function saveBackSync() { saveBack(); }
    function library() {
        const t = E.target, body = document.createElement('div'); body.className = 'libgrid';
        const L = window.TidepoolLib;
        const items = t.isStage ? L.BACKDROPS.map((d) => [d[0], L.svgUri(d[1]), () => L.backdrop(d[0])]) : L.SPRITES.flatMap((d) => d[1].map((cd) => [cd[0], L.costumeOf(cd).src, () => L.costumeOf(cd)]));
        items.forEach((it) => { const b = document.createElement('button'); b.className = 'libitem' + (t.isStage ? ' wide' : ''); b.innerHTML = '<img alt="" src="' + it[1] + '"><span>' + E.esc(it[0]) + '</span>'; b.onclick = () => { back.remove(); E.pushUndo(); const c = it[2](); let n = c.name, i = 2; while (t.costumes.some((q) => q.name === n)) n = c.name + i++; c.name = n; t.costumes.push(c); t.cur = t.costumes.length - 1; E.rt.preload(t).then(() => { show(E); E.drawSprites(); E.rt.render(); }); E.changed(); }; body.appendChild(b); });
        const back = E.modal(t.isStage ? 'Choose a backdrop' : 'Choose a costume', body, [{ label: 'Close' }]);
    }

    /* ---------- sounds ---------- */
    function showSounds(Ed) {
        E = Ed; const pane = $('#soundsPane'), t = E.target;
        pane.innerHTML = '<div class="sdhead"><button id="sdLib" class="btn">Library</button><button id="sdUp" class="btn">Upload</button><button id="sdRec" class="btn">Record</button></div><div id="sdList"></div>';
        const list = $('#sdList');
        if (!t.sounds.length) list.innerHTML = '<p class="hint">No sounds yet. Pick some from the library, upload a file, or record your own!</p>';
        t.sounds.forEach((s, i) => {
            const row = document.createElement('div'); row.className = 'sditem';
            row.innerHTML = '<button class="btn play" aria-label="Play">' + E.ic('play') + '</button><input type="text" value="' + E.esc(s.name) + '" maxlength="30"><button class="btn del" aria-label="Delete">' + E.ic('trash') + '</button>';
            row.querySelector('.play').onclick = () => E.rt.soundBuffer(s).then((b) => E.rt.playBuffer(b, t)).catch(() => E.toast('That sound could not be played'));
            row.querySelector('input').oninput = (e) => { s.name = e.target.value || 'sound'; E.changed(); };
            row.querySelector('.del').onclick = () => { E.pushUndo(); t.sounds.splice(i, 1); showSounds(E); E.changed(); };
            list.appendChild(row);
        });
        $('#sdLib').onclick = () => { const body = document.createElement('div'); body.className = 'libgrid'; window.TidepoolLib.SOUNDS.forEach((d) => { const b = document.createElement('button'); b.className = 'libitem'; b.innerHTML = '<span class="snd">' + E.ic('sound') + '</span><span>' + d[0] + '</span>'; b.onclick = () => { back.remove(); E.pushUndo(); t.sounds.push(window.TidepoolLib.soundOf(d[0])); showSounds(E); E.changed(); }; body.appendChild(b); }); const back = E.modal('Choose a sound', body, [{ label: 'Close' }]); };
        $('#sdUp').onclick = () => { const inp = document.createElement('input'); inp.type = 'file'; inp.accept = 'audio/*'; inp.multiple = true; inp.onchange = async () => { for (const f of inp.files) { if (f.size > 8 * 1024 * 1024) { alert(f.name + ' is bigger than 8 MB'); continue; } const src = await new Promise((r) => { const fr = new FileReader(); fr.onload = () => r(fr.result); fr.readAsDataURL(f); }); E.pushUndo(); t.sounds.push({ name: f.name.replace(/\.[^.]+$/, '').slice(0, 24), src }); } showSounds(E); E.changed(); }; inp.click(); };
        $('#sdRec').onclick = record;
    }
    async function record() {
        const btn = $('#sdRec');
        if (record.rec) { record.rec.stop(); return; }
        try {
            const stream = await navigator.mediaDevices.getUserMedia({ audio: true }), rec = new MediaRecorder(stream), chunks = [];
            record.rec = rec; btn.textContent = 'Stop recording'; btn.classList.add('rec');
            rec.ondataavailable = (e) => chunks.push(e.data);
            rec.onstop = () => { stream.getTracks().forEach((x) => x.stop()); record.rec = null; btn.classList.remove('rec'); const blob = new Blob(chunks, { type: rec.mimeType }); const fr = new FileReader(); fr.onload = () => { E.pushUndo(); let n = 1; while (E.target.sounds.some((s) => s.name === 'recording' + n)) n++; E.target.sounds.push({ name: 'recording' + n, src: fr.result }); showSounds(E); E.changed(); }; fr.readAsDataURL(blob); };
            rec.start();
        } catch (e) { alert('The microphone could not be used: ' + e.message); }
    }
    window.TidepoolPaint = { show, showSounds };
})();
