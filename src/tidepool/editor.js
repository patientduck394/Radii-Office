/* Tidepool editor: palette, script workspace with drag and drop, sprites, backdrops, variables, My Blocks, files. */
(function () {
    'use strict';
    const BL = window.TidepoolBlocks, LIB = window.TidepoolLib, RTc = window.TidepoolRuntime, U = RTc.util, OPS = BL.OPS, CATS = BL.CATS;
    const $ = (s, r) => (r || document).querySelector(s);
    const el = (tag, cls, html) => { const e = document.createElement(tag); if (cls) e.className = cls; if (html != null) e.innerHTML = html; return e; };
    const esc = (s) => String(s).replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' })[c]);
    const clone = (o) => JSON.parse(JSON.stringify(o, (k, v) => (k[0] === '_' ? undefined : v)));
    const ALIAS = { loop: 'repeat', calc: 'calculator', var: 'variable', sound: 'volume-2', full: 'fullscreen', small: 'minimize', brush: 'paintbrush', bolt: 'sparkles', dup: 'copy', search: 'radar', stop: 'square' };
    const ic = (n, s) => window.TPIcons.svg(ALIAS[n] || n, typeof s === 'number' ? s : 18);
    /* ---------- state ---------- */
    const E = { proj: null, S: null, rt: null, target: null, tab: 'code', undo: [], redo: [], zoom: 1, dirty: false, cat: 'motion', stageMode: 'normal' };
    window.TP = E;
    const uid = () => LIB.newId();
    function targets() { return E.proj.targets; }
    function realTargets() { return targets().filter((t) => !t._clone); }
    function sprites() { return realTargets().filter((t) => !t.isStage); }
    function procOf(id) { return E.proj.procs[id]; }
    function allBlocks(fn) { // visit every block of every target: fn(block, target)
        const visit = (b, t) => { for (; b; b = b.next) { fn(b, t); if (b.args) for (const k in b.args) { const v = b.args[k]; if (v && typeof v === 'object' && v.op) visit(v, t); } if (b.subs) for (const k in b.subs) if (b.subs[k]) visit(b.subs[k], t); } };
        realTargets().forEach((t) => t.scripts.forEach((s) => visit(s.b, t)));
    }
    function menuCtx() {
        const t = E.target, msgs = new Set(['message1']);
        allBlocks((b) => { if ((b.op === 'broadcast' || b.op === 'broadcast_wait' || b.op === 'when_broadcast') && b.args && typeof b.args.msg === 'string') msgs.add(b.args.msg); });
        const st = E.proj.targets[0];
        const vars = Object.keys(E.proj.vars).concat(t && !t.isStage ? Object.keys(t.vars) : []).concat(t && t.isStage ? [] : []);
        const lists = Object.keys(E.proj.lists).concat(t && !t.isStage ? Object.keys(t.lists) : []);
        return { sprites: sprites().map((s) => s.name), target: t ? t.name : null, backdrops: st.costumes.map((c) => c.name), messages: [...msgs], vars: [...new Set(vars)], lists: [...new Set(lists)], _t: t };
    }
    function menuOpts(key) {
        const c = menuCtx(); c.target = E.target; // menus read c.target.costumes etc.
        const f = BL.MENUS[key]; if (!f) return [];
        const mc = Object.assign({}, c, { target: E.target, sprites: c.sprites.map((n) => n) });
        // goto/touch/clone menus compare against the selected sprite
        if (['goto', 'touch', 'clonetarget'].includes(key)) { const own = E.target && !E.target.isStage ? E.target.name : null; return f({ sprites: c.sprites, target: own }).map((o) => o); }
        return f(mc);
    }

    /* ---------- undo ---------- */
    const snap = () => JSON.stringify({ sc: realTargets().map((t) => [t.id, t.scripts]), procs: E.proj.procs, vars: E.proj.vars, lists: E.proj.lists });
    function pushUndo() { E.undo.push(snap()); if (E.undo.length > 60) E.undo.shift(); E.redo = []; E.dirty = true; }
    function restore(s) { const d = JSON.parse(s); d.sc.forEach(([id, sc]) => { const t = realTargets().find((x) => x.id === id); if (t) t.scripts = sc; }); E.proj.procs = d.procs; E.proj.vars = d.vars; E.proj.lists = d.lists; E.rt.proj = E.proj; E.rt._defs = null; drawAll(); }
    function undo() { if (!E.undo.length) return; E.redo.push(snap()); restore(E.undo.pop()); }
    function redo() { if (!E.redo.length) return; E.undo.push(snap()); restore(E.redo.pop()); }
    function changed() { E.dirty = true; E.rt._defs = null; scheduleSave(); }

    /* ---------- block elements ---------- */
    function newBlock(op, extra) {
        const o = OPS[op], b = { id: uid(), op, args: {} };
        if (o && o.parts) o.parts.forEach((p) => { if (p.t === 'in' && p.type !== 'b' && !o.variable) { let d = p.def; if (p.type === 'n' && d !== '' && !isNaN(Number(d))) d = Number(d); b.args[p.name] = d; } });
        if (o && o.ext && o.parts) o.parts.forEach((p) => { if (p.t === 'in' && p.type === 'v') b.args[p.name] = menuCtx().vars[0] || ''; });
        if (o && o.kind === 'c') b.subs = {};
        if (op === 'when_backdrop') b.args.b = E.proj.targets[0].costumes[0].name;
        if (op === 'switch_backdrop') b.args.b = E.proj.targets[0].costumes[0].name;
        if (op === 'switch_costume' && E.target && E.target.costumes[0]) b.args.c = E.target.costumes[E.target.cur] ? E.target.costumes[E.target.cur].name : E.target.costumes[0].name;
        if (op === 'play_sound_until' || op === 'start_sound') b.args.s = E.target && E.target.sounds[0] ? E.target.sounds[0].name : '';
        if (op === 'set_var' || op === 'change_var' || op === 'show_var' || op === 'hide_var' || op === 'for_each') { const v = menuCtx().vars[0]; if (op !== 'for_each') b.args.var = v || ''; }
        if (['list_add', 'list_delete', 'list_delete_all', 'list_insert', 'list_replace', 'list_item', 'list_index', 'list_length', 'list_contains', 'show_list', 'hide_list', 'list_join', 'list_split'].includes(op)) b.args.list = menuCtx().lists[0] || '';
        return Object.assign(b, extra || {});
    }
    function partsOf(b) {
        const o = OPS[b.op];
        if (b.op === 'proc_call' || b.op === 'proc_def') {
            const p = procOf(b.procId); if (!p) return [{ t: 'text', v: 'missing block' }];
            const out = [];
            if (b.op === 'proc_def') out.push({ t: 'text', v: 'define ' + (p.kind === 'bool' ? 'boolean ' : p.kind === 'reporter' ? 'reporter ' : '') + p.name });
            else out.push({ t: 'text', v: p.name });
            p.params.forEach((q) => { if (b.op === 'proc_def') out.push({ t: 'chip', name: q.name, type: q.type }); else { out.push({ t: 'text', v: q.name }); out.push({ t: 'in', name: q.name, type: q.type === 'b' ? 'b' : q.type, def: q.type === 'n' ? '0' : '' }); } });
            return out;
        }
        return o.parts;
    }
    function kindOf(b) { if (b.op === 'proc_call') { const p = procOf(b.procId); return p && p.kind === 'reporter' ? 'rep' : p && p.kind === 'bool' ? 'bool' : 'stack'; } if (b.op === 'proc_def') return 'hat'; return OPS[b.op].kind; }
    function catOf(b) { return b.op === 'proc_call' || b.op === 'proc_def' || b.op === 'arg' ? 'myblocks' : OPS[b.op].cat; }
    const autosize = (inp) => { inp.style.width = 'calc(' + Math.max(2, String(inp.value).length) + 'ch + 18px)'; };
    function menuSelect(b, p, readonly) {
        const sel = el('select', 'in m'); const cur = b.args[p.name] == null ? p.def : b.args[p.name];
        const key = p.type === 'v' ? 'v' : p.type === 'l' ? 'l' : p.menu;
        let opts = menuOpts(key).slice();
        if (!opts.some((o) => String(o[0]) === String(cur))) opts.unshift([cur, cur === '' ? '(choose)' : cur]);
        opts.forEach((o) => { const op = el('option'); op.value = o[0]; op.textContent = o[1]; sel.appendChild(op); });
        sel.value = String(cur);
        if (readonly) sel.disabled = true;
        sel.addEventListener('pointerdown', (e) => e.stopPropagation());
        sel.addEventListener('change', () => {
            let v = sel.value;
            if (v === '__new__') { v = prompt('New message name:', 'message2'); if (!v) { sel.value = String(cur); return; } }
            pushUndo(); b.args[p.name] = v; changed(); if (v !== sel.value) drawScripts();
        });
        return sel;
    }
    function slotEl(b, p) {
        const v = b.args[p.name];
        if (v && typeof v === 'object' && v.op) { const w = el('span', 'slot filled'); w.appendChild(blockEl(v)); w.dataset.slot = p.name; w._b = b; return w; }
        const w = el('span', 'slot t-' + p.type); w.dataset.slot = p.name; w._b = b; w._p = p;
        if (p.type === 'b') return w;
        if (p.type === 'm' || p.type === 'v' || p.type === 'l') { if (b.op === 'var' || b.op === 'list_val' || b.op === 'arg') { w.className = 'slot'; return w; } w.appendChild(menuSelect(b, p)); return w; }
        if (p.type === 'c') { const c = el('input', 'in c'); c.type = 'color'; c.value = /^#[0-9a-f]{6}$/i.test(v) ? v : '#ff0000'; c.addEventListener('pointerdown', (e) => e.stopPropagation()); c.addEventListener('input', () => { b.args[p.name] = c.value; changed(); }); c.addEventListener('change', () => { pushUndo(); }); w.appendChild(c); return w; }
        const inp = el('input', 'in ' + p.type); inp.type = 'text'; inp.value = v == null ? '' : v; autosize(inp);
        inp.addEventListener('pointerdown', (e) => e.stopPropagation());
        inp.addEventListener('focus', () => { E._undoMark = snap(); });
        inp.addEventListener('input', () => { autosize(inp); b.args[p.name] = p.type === 'n' && inp.value.trim() !== '' && !isNaN(Number(inp.value)) ? Number(inp.value) : inp.value; changed(); });
        inp.addEventListener('change', () => { if (E._undoMark) { E.undo.push(E._undoMark); E.redo = []; E._undoMark = null; } });
        inp.addEventListener('keydown', (e) => { e.stopPropagation(); if (e.key === 'Enter') inp.blur(); });
        w.appendChild(inp); return w;
    }
    function rowEl(b, parts) {
        const row = el('div', 'row');
        parts.forEach((p) => {
            if (p.t === 'text') { if (p.v.trim() || p.v === ' ') row.appendChild(el('span', 'lbl', esc(p.v.trim()))); }
            else if (p.t === 'chip') { const c = el('span', 'argchip', esc(p.name)); c.dataset.arg = p.name; row.appendChild(c); }
            else row.appendChild(slotEl(b, p));
        });
        return row;
    }
    function blockEl(b) {
        const kind = kindOf(b), o = OPS[b.op], cat = catOf(b), box = el('div', 'blk k-' + kind + ' c-' + cat);
        box.dataset.id = b.id; box._b = b; box.style.setProperty('--c', CATS[cat].color);
        if (b.op === 'var' || b.op === 'list_val' || b.op === 'arg') { box.classList.add('c-' + (b.op === 'arg' ? 'myblocks' : 'data')); box.style.setProperty('--c', CATS[b.op === 'arg' ? 'myblocks' : 'data'].color); box.appendChild(el('div', 'row', '<span class="lbl">' + esc(b.args.name) + '</span>')); return box; }
        if (b.op === 'when_backdrop') { }
        box.appendChild(rowEl(b, partsOf(b)));
        if (kind === 'c') {
            const s1 = el('div', 'sub'); s1.dataset.sub = 'sub'; s1._b = b; if (b.subs && b.subs.sub) s1.appendChild(stackEl(b.subs.sub)); box.appendChild(s1);
            if (o.else) { box.appendChild(el('div', 'row elsebar', '<span class="lbl">else</span>')); const s2 = el('div', 'sub'); s2.dataset.sub = 'sub2'; s2._b = b; if (b.subs && b.subs.sub2) s2.appendChild(stackEl(b.subs.sub2)); box.appendChild(s2); }
            box.appendChild(el('div', 'cfoot'));
        }
        return box;
    }
    function stackEl(first) { const s = el('div', 'stack'); for (let b = first; b; b = b.next) s.appendChild(blockEl(b)); return s; }

    /* ---------- finding blocks in the model ---------- */
    function locate(block) {
        let found = null;
        const visit = (b, parent, key, t, sc) => {
            for (let prev = null; b; prev = b, b = b.next) {
                if (b === block) { found = prev ? { kind: 'next', parent: prev, t } : parent ? parent : { kind: 'top', script: sc, t }; return; }
                if (b.args) for (const k in b.args) { const v = b.args[k]; if (v && typeof v === 'object' && v.op) { if (v === block) { found = { kind: 'arg', parent: b, key: k, t }; return; } visit(v, null, null, t, sc); if (found) return; } }
                if (b.subs) for (const k in b.subs) if (b.subs[k]) { if (b.subs[k] === block) { found = { kind: 'sub', parent: b, key: k, t }; return; } visit(b.subs[k], null, null, t, sc); if (found) return; }
                if (found) return;
            }
        };
        for (const t of realTargets()) for (const sc of t.scripts) { if (sc.b === block) return { kind: 'top', script: sc, t }; visit(sc.b, null, null, t, sc); if (found) return found; }
        return found;
    }
    function detach(block) { // takes the block (and what follows it) out of the program
        const loc = locate(block); if (!loc) return;
        if (loc.kind === 'top') { loc.t.scripts.splice(loc.t.scripts.indexOf(loc.script), 1); }
        else if (loc.kind === 'next') { loc.parent.next = null; }
        else if (loc.kind === 'sub') { loc.parent.subs[loc.key] = null; }
        else if (loc.kind === 'arg') { const p = OPS[loc.parent.op] ? OPS[loc.parent.op].parts.find((q) => q.t === 'in' && q.name === loc.key) : null; loc.parent.args[loc.key] = loc.parent.op === 'proc_call' ? (procOf(loc.parent.procId).params.find((q) => q.name === loc.key).type === 'n' ? 0 : '') : p ? (p.type === 'n' && p.def !== '' ? Number(p.def) : p.def) : ''; }
        return loc;
    }
    const lastOf = (b) => { while (b.next) b = b.next; return b; };

    /* ---------- drawing the workspace ---------- */
    const WS = {};
    function drawScripts() {
        if (!WS.canvas) return;
        const t = E.target; WS.canvas.innerHTML = '';
        t.scripts.forEach((sc) => { const d = el('div', 'script'); d.style.left = sc.x + 'px'; d.style.top = sc.y + 'px'; d._sc = sc; d.appendChild(stackEl(sc.b)); WS.canvas.appendChild(d); });
        WS.canvas.style.transform = 'scale(' + E.zoom + ')';
        sizeCanvas();
    }
    function sizeCanvas() { let w = 0, h = 0; WS.canvas.querySelectorAll('.script').forEach((s) => { w = Math.max(w, s.offsetLeft + s.offsetWidth); h = Math.max(h, s.offsetTop + s.offsetHeight); }); WS.canvas.style.width = Math.max(w + 400, 1200) + 'px'; WS.canvas.style.height = Math.max(h + 400, 900) + 'px'; }

    /* ---------- palette ---------- */
    const STAGE_NO = new Set(['move', 'turn_r', 'turn_l', 'goto_xy', 'goto', 'glide', 'glide_to', 'point_dir', 'point_towards', 'change_x', 'set_x', 'change_y', 'set_y', 'bounce', 'rotstyle', 'x_pos', 'y_pos', 'direction', 'say', 'say_for', 'think', 'think_for', 'switch_costume', 'next_costume', 'change_size', 'set_size', 'show', 'hide', 'goto_layer', 'move_layers', 'costume_val', 'size_val', 'when_clicked', 'when_clone', 'create_clone', 'delete_clone', 'touching', 'touching_color', 'distance', 'set_drag', 'pen_stamp', 'pen_down', 'pen_up', 'pen_color', 'pen_change', 'pen_set', 'pen_size_change', 'pen_size_set']);
    function drawPalette() {
        const pal = WS.palette; pal.innerHTML = ''; const t = E.target;
        catOrder().forEach((cat) => {
            const sec = el('div', 'psec'); sec.dataset.cat = cat; sec.appendChild(el('h4', '', '<i style="background:' + CATS[cat].color + '"></i>' + CATS[cat].name));
            BL.PALETTE[cat].forEach((ent) => {
                if (ent === '--') { sec.appendChild(el('div', 'psep')); return; }
                if (ent === '@makevar') { const b = el('button', 'pbtn', 'Make a Variable'); b.onclick = () => makeVarDialog(false); sec.appendChild(b); return; }
                if (ent === '@makelist') { const b = el('button', 'pbtn', 'Make a List'); b.onclick = () => makeVarDialog(true); sec.appendChild(b); return; }
                if (ent === '@makeblock') { const b = el('button', 'pbtn', 'Make a Block'); b.onclick = () => makeBlockDialog(); sec.appendChild(b); return; }
                const ctx = menuCtx();
                if (ent === '@vars') { ctx.vars.forEach((n) => { const row = el('div', 'pvar'); const cb = el('input'); cb.type = 'checkbox'; cb.checked = !!(E.proj.monitors['v:' + n] || {}).visible; cb.onchange = () => { const k = 'v:' + n; const m = E.proj.monitors[k] || (E.proj.monitors[k] = { kind: 'v', name: n, x: 6, y: 6 + Object.keys(E.proj.monitors).length * 26 }); m.visible = cb.checked; E.S.reset(); changed(); }; row.appendChild(cb); row.appendChild(paletteBlock(newBlock('var', { args: { name: n } }), true)); row.oncontextmenu = (e) => { e.preventDefault(); ctxMenu(e, [['Delete the "' + n + '" variable', () => { pushUndo(); delete E.proj.vars[n]; (E.target.vars) && delete E.target.vars[n]; drawAll(); }]]); }; sec.appendChild(row); }); return; }
                if (ent === '@lists') { ctx.lists.forEach((n) => { const row = el('div', 'pvar'); const cb = el('input'); cb.type = 'checkbox'; cb.checked = !!(E.proj.monitors['l:' + n] || {}).visible; cb.onchange = () => { const k = 'l:' + n; const m = E.proj.monitors[k] || (E.proj.monitors[k] = { kind: 'l', name: n, x: 6, y: 6 + Object.keys(E.proj.monitors).length * 26 }); m.visible = cb.checked; E.S.reset(); changed(); }; row.appendChild(cb); row.appendChild(paletteBlock(newBlock('list_val', { args: { name: n } }), true)); row.oncontextmenu = (e) => { e.preventDefault(); ctxMenu(e, [['Delete the "' + n + '" list', () => { pushUndo(); delete E.proj.lists[n]; (E.target.lists) && delete E.target.lists[n]; drawAll(); }]]); }; sec.appendChild(row); }); return; }
                if (ent === '@procs') { Object.values(E.proj.procs).forEach((p) => { const b = { id: uid(), op: 'proc_call', procId: p.id, args: {} }; p.params.forEach((q) => { b.args[q.name] = q.type === 'n' ? 0 : ''; }); sec.appendChild(paletteBlock(b)); }); return; }
                if (t.isStage && STAGE_NO.has(ent)) return;
                if (ent === 'return' ) { /* only inside custom blocks, still offered */ }
                if (ent === 'ask' && false) return;
                sec.appendChild(paletteBlock(newBlock(ent)));
            });
            pal.appendChild(sec);
        });
        // hide categories that ended up empty
        pal.querySelectorAll('.psec').forEach((s) => { if (s.querySelectorAll('.blk,.pbtn').length === 0) s.classList.add('empty'); });
    }
    function paletteBlock(b, isVar) { const w = el('div', 'pblk' + (isVar ? ' isvar' : '')); w.appendChild(blockEl(b)); w._proto = b; return w; }

    /* ---------- drag and drop ---------- */
    let drag = null;
    function beginDrag(e, block, fromPalette, grabEl) {
        const rect = grabEl.getBoundingClientRect();
        drag = { block, fromPalette, startX: e.clientX, startY: e.clientY, ox: e.clientX - rect.left, oy: e.clientY - rect.top, moved: false, id: e.pointerId, proto: fromPalette ? clone(block) : null, grabEl, loc: null, target: null };
        window.addEventListener('pointermove', onDragMove); window.addEventListener('pointerup', onDragEnd); window.addEventListener('pointercancel', onDragEnd);
    }
    function startReal() {
        const d = drag; d.moved = true;
        pushUndo();
        if (d.fromPalette) { d.block = clone(d.proto); d.block.id = uid(); regen(d.block); }
        else { d.loc = detach(d.block); const t = E.target; drawScripts(); }
        const kind = kindOf(d.block);
        d.kind = kind;
        d.ghost = el('div', 'ghost'); d.ghost.appendChild(d.block.next || kindOf(d.block) === 'c' || true ? stackEl(d.block) : blockEl(d.block));
        d.ghost.style.setProperty('--z', E.zoom); document.body.appendChild(d.ghost);
        d.ind = el('div', 'dropind'); document.body.appendChild(d.ind);
        document.body.classList.add('dragging');
    }
    function regen(b) { b.id = uid(); if (b.args) for (const k in b.args) { const v = b.args[k]; if (v && typeof v === 'object' && v.op) regen(v); } if (b.subs) for (const k in b.subs) if (b.subs[k]) regen(b.subs[k]); if (b.next) regen(b.next); }
    function onDragMove(e) {
        const d = drag; if (!d || e.pointerId !== d.id) return;
        if (!d.moved) { if (Math.hypot(e.clientX - d.startX, e.clientY - d.startY) < 4) return; startReal(); }
        d.ghost.style.left = (e.clientX - d.ox) + 'px'; d.ghost.style.top = (e.clientY - d.oy) + 'px';
        const ov = overPalette(e); d.ghost.classList.toggle('del', ov);
        d.target = ov ? null : findTarget(e);
        showIndicator(d.target);
    }
    const overPalette = (e) => { const r = WS.palette.getBoundingClientRect(), r2 = $('#cats').getBoundingClientRect(); return (e.clientX >= r.left && e.clientX <= r.right && e.clientY >= r.top && e.clientY <= r.bottom) || (e.clientX >= r2.left && e.clientX <= r2.right && e.clientY >= r2.top && e.clientY <= r2.bottom); };
    function findTarget(e) {
        const d = drag, kind = d.kind, g = d.ghost.getBoundingClientRect(), wsr = WS.scroll.getBoundingClientRect();
        if (e.clientX < wsr.left || e.clientX > wsr.right || e.clientY < wsr.top || e.clientY > wsr.bottom) return null;
        if (kind === 'rep' || kind === 'bool') {
            let best = null, area = 1e9;
            WS.canvas.querySelectorAll('.slot').forEach((s) => {
                const p = s._p, ok = s.classList.contains('filled') || (p && (p.type === 'b' ? kind === 'bool' : (p.type === 'n' || p.type === 's' || p.type === 'c' ? true : false)));
                if (!ok) return; if (p && p.type === 'b' && kind !== 'bool') return;
                if (s.classList.contains('filled')) { const sp = s._b && OPS[s._b.op] && OPS[s._b.op].parts.find((q) => q.name === s.dataset.slot); if (sp && sp.type === 'b' && kind !== 'bool') return; if (!sp && s._b.op === 'proc_call') { const pp = procOf(s._b.procId).params.find((q) => q.name === s.dataset.slot); if (pp && pp.type === 'b' && kind !== 'bool') return; } }
                const r = s.getBoundingClientRect(); const pad = 8;
                if (e.clientX >= r.left - pad && e.clientX <= r.right + pad && e.clientY >= r.top - pad && e.clientY <= r.bottom + pad) { const a = r.width * r.height; if (a < area) { area = a; best = { type: 'slot', slot: s, rect: r }; } }
            });
            return best;
        }
        // stacks: find the nearest connection point
        const cands = [], dTop = d.block, dLast = lastOf(dTop), cap = OPS[dLast.op] && (OPS[dLast.op].kind === 'cap' || OPS[dLast.op].cap), isHat = kind === 'hat';
        WS.canvas.querySelectorAll('.blk').forEach((be) => {
            const b = be._b; if (!b) return; const k = kindOf(b); if (k === 'rep' || k === 'bool') return; if (be.closest('.slot')) return;
            const r = be.getBoundingClientRect(), own = ownRect(be);
            if (!isHat && k !== 'cap' && !(OPS[b.op] && OPS[b.op].cap)) cands.push({ type: 'below', b, x: r.left, y: own.bottom });
            if (k === 'c' && !isHat) be.querySelectorAll(':scope > .sub').forEach((s) => { const sr = s.getBoundingClientRect(); cands.push({ type: 'sub', b, key: s.dataset.sub, x: sr.left, y: sr.top }); });
            if (!cap && be.parentElement.parentElement && be.parentElement.parentElement.classList.contains('script') && be === be.parentElement.firstElementChild && k !== 'hat') cands.push({ type: 'above', b, x: r.left, y: r.top, bottomAnchor: true });
        });
        let best = null, bd = 48 * E.zoom;
        cands.forEach((c) => { const px = g.left, py = c.type === 'above' ? g.bottom : g.top; const dist = Math.hypot(px - c.x, py - c.y); if (dist < bd) { bd = dist; best = c; } });
        return best;
    }
    function ownRect(be) { // a block's own box, without the blocks that come after it (those are siblings, so the box already excludes them)
        return be.getBoundingClientRect();
    }
    function showIndicator(t) {
        const ind = drag.ind; document.querySelectorAll('.slot.hl').forEach((s) => s.classList.remove('hl'));
        if (!t) { ind.style.display = 'none'; return; }
        if (t.type === 'slot') { ind.style.display = 'none'; t.slot.classList.add('hl'); return; }
        ind.style.display = 'block'; ind.style.left = t.x + 'px'; ind.style.top = (t.y - 2) + 'px'; ind.style.width = '90px';
    }
    function onDragEnd(e) {
        const d = drag; if (!d || e.pointerId !== d.id) return;
        window.removeEventListener('pointermove', onDragMove); window.removeEventListener('pointerup', onDragEnd); window.removeEventListener('pointercancel', onDragEnd);
        drag = null; document.body.classList.remove('dragging');
        if (!d.moved) { // a click: run the stack
            if (!d.fromPalette) runScriptOf(d.block); else runLoose(d.block);
            return;
        }
        d.ghost.remove(); d.ind.remove(); document.querySelectorAll('.slot.hl').forEach((s) => s.classList.remove('hl'));
        const dropDel = overPalette(e);
        const t = E.target;
        if (dropDel) { drawAll(); changed(); return; }
        const tgt = d.target, wsr = WS.scroll.getBoundingClientRect();
        if (tgt && tgt.type === 'slot') {
            const s = tgt.slot, host = s._b, name = s.dataset.slot;
            const old = host.args[name];
            if (old && typeof old === 'object' && old.op) { t.scripts.push({ x: (e.clientX - wsr.left + WS.scroll.scrollLeft) / E.zoom + 30, y: (e.clientY - wsr.top + WS.scroll.scrollTop) / E.zoom + 30, b: old }); }
            host.args[name] = d.block;
        } else if (tgt && tgt.type === 'below') {
            const b = tgt.b, rest = b.next; b.next = d.block; const last = lastOf(d.block); if (rest) { if (OPS[last.op] && (OPS[last.op].kind === 'cap' || OPS[last.op].cap)) { t.scripts.push({ x: 40 + t.scripts.length * 10, y: 40, b: rest }); } else last.next = rest; }
        } else if (tgt && tgt.type === 'sub') {
            const b = tgt.b; b.subs = b.subs || {}; const rest = b.subs[tgt.key]; b.subs[tgt.key] = d.block; const last = lastOf(d.block); if (rest) { if (OPS[last.op] && (OPS[last.op].kind === 'cap' || OPS[last.op].cap)) t.scripts.push({ x: 60, y: 60, b: rest }); else last.next = rest; }
        } else if (tgt && tgt.type === 'above') {
            const top = tgt.b, sc = t.scripts.find((s) => s.b === top); if (sc) { lastOf(d.block).next = top; sc.b = d.block; sc.x = Math.min(sc.x, (e.clientX - d.ox - wsr.left + WS.scroll.scrollLeft) / E.zoom); }
        } else {
            const x = (e.clientX - d.ox - wsr.left + WS.scroll.scrollLeft) / E.zoom, y = (e.clientY - d.oy - wsr.top + WS.scroll.scrollTop) / E.zoom;
            if (e.clientX < wsr.left || e.clientY < wsr.top) { /* dropped somewhere odd: keep it where it came from if possible */ }
            t.scripts.push({ x: Math.max(8, x), y: Math.max(8, y), b: d.block });
        }
        E.rt._defs = null; drawScripts(); changed(); refreshProcState();
    }
    function refreshProcState() { }

    // arg chips in a "define" hat make new argument reporters
    function pointerDownWorkspace(e) {
        const chip = e.target.closest('.argchip'); if (chip) { e.preventDefault(); const b = { id: uid(), op: 'arg', args: { name: chip.dataset.arg } }; beginDrag(e, b, true, chip); drag.proto = b; return; }
        if (e.target.closest('input,select,textarea,button')) return;
        const be = e.target.closest('.blk'); if (!be || e.button > 0) return;
        // reporters inside slots are grabbed by themselves; stack blocks take what follows
        let node = be; const b = be._b; e.preventDefault(); e.stopPropagation();
        beginDrag(e, b, false, node);
    }
    function pointerDownPalette(e) {
        if (e.target.closest('input,select,button')) return;
        const pb = e.target.closest('.pblk'); if (!pb || e.button > 0) return;
        e.preventDefault(); beginDrag(e, pb._proto, true, pb.firstElementChild);
    }
    async function runScriptOf(block) {
        const loc = locate(block); if (!loc) return;
        let top = block; const t = loc.t;
        // find the top of the script this block belongs to
        const sc = t.scripts.find((s) => { for (let b = s.b; b; b = b.next) { if (b === block) return true; } return JSON.stringify(s.b).includes('"id":"' + block.id + '"'); });
        if (sc) top = sc.b; const kind = kindOf(top);
        E.rt.ac(); E.rt.start();
        if (kind === 'rep' || kind === 'bool') { const v = E.rt.reporter(top, { t, frames: [], warp: 0, t0: performance.now() }); bubbleAt(String(U.str(v)), top); return; }
        const body = kind === 'hat' ? top.next : top;
        E.rt.spawn(t, body, kind === 'hat' ? top : null);
    }
    function runLoose(block) { const t = E.target, kind = kindOf(block); E.rt.ac(); E.rt.start(); if (kind === 'rep' || kind === 'bool') { bubbleAt(String(U.str(E.rt.reporter(block, { t, frames: [], warp: 0, t0: performance.now() }))), null); } else if (kind !== 'hat') E.rt.spawn(t, block, null); }
    function bubbleAt(text, b) { const e = $('#toast'); e.textContent = text; e.classList.add('on'); clearTimeout(bubbleAt._t); bubbleAt._t = setTimeout(() => e.classList.remove('on'), 1800); }

    /* ---------- context menu ---------- */
    function ctxMenu(e, items) {
        closeCtx(); const m = el('div', 'ctx'); items.forEach((it) => { if (it === '-') { m.appendChild(el('div', 'sep')); return; } const b = el('button', '', esc(it[0])); b.onclick = () => { closeCtx(); it[1](); }; m.appendChild(b); });
        m.style.left = Math.min(e.clientX, innerWidth - 200) + 'px'; m.style.top = Math.min(e.clientY, innerHeight - items.length * 32 - 10) + 'px'; document.body.appendChild(m);
        setTimeout(() => { const h = (e) => { if (m.contains(e.target)) return; window.removeEventListener('pointerdown', h, true); closeCtx(); }; window.addEventListener('pointerdown', h, true); }, 0);
    }
    const closeCtx = () => { document.querySelectorAll('.ctx').forEach((x) => x.remove()); };
    function wsContext(e) {
        e.preventDefault(); const be = e.target.closest('.blk');
        if (be && !e.target.closest('.pblk') ) {
            const b = be._b;
            const items = [['Duplicate', () => duplicate(b)], ['Delete block', () => deleteOne(b)]];
            if (b.op === 'proc_def') items.unshift(['Edit this block', () => makeBlockDialog(procOf(b.procId))]);
            ctxMenu(e, items); return;
        }
        ctxMenu(e, [['Undo', undo], ['Redo', redo], '-', ['Clean up blocks', cleanUp]]);
    }
    function duplicate(b) { pushUndo(); const c = clone(b); regen(c); const loc = locate(b); const sc = loc && loc.t.scripts.find((s) => { return JSON.stringify(s.b).includes('"id":"' + b.id + '"'); }); const x = (sc ? sc.x : 40) + 40, y = (sc ? sc.y : 40) + 40; const cc = c; E.target.scripts.push({ x, y, b: cc }); drawScripts(); changed(); }
    function deleteOne(b) {
        pushUndo(); const loc = locate(b); if (!loc) return;
        const nxt = b.next; b.next = null;
        if (loc.kind === 'top') { if (nxt) loc.script.b = nxt; else loc.t.scripts.splice(loc.t.scripts.indexOf(loc.script), 1); }
        else if (loc.kind === 'next') loc.parent.next = nxt; else if (loc.kind === 'sub') loc.parent.subs[loc.key] = nxt; else if (loc.kind === 'arg') { loc.parent.args[loc.key] = ''; }
        drawScripts(); changed();
    }
    function cleanUp() { pushUndo(); let y = 20; E.target.scripts.sort((a, b) => a.y - b.y).forEach((sc) => { sc.x = 20; sc.y = y; const d = el('div', 'script'); d.appendChild(stackEl(sc.b)); d.style.cssText = 'position:absolute;visibility:hidden'; WS.canvas.appendChild(d); y += d.offsetHeight + 24; d.remove(); }); drawScripts(); changed(); }

    /* ---------- dialogs ---------- */
    function modal(title, body, buttons) {
        const back = el('div', 'modal-back'), m = el('div', 'modal'); m.appendChild(el('h3', '', esc(title))); m.appendChild(body);
        const bar = el('div', 'modal-bar'); (buttons || []).forEach((b) => { const x = el('button', 'btn ' + (b.cls || ''), esc(b.label)); x.onclick = () => { if (b.run && b.run() === false) return; back.remove(); }; bar.appendChild(x); }); m.appendChild(bar);
        back.appendChild(m); back.addEventListener('pointerdown', (e) => { if (e.target === back) back.remove(); }); document.body.appendChild(back);
        setTimeout(() => { const f = m.querySelector('input,select'); if (f) f.focus(); }, 0); return back;
    }
    function makeVarDialog(list) {
        const body = el('div', 'form'); body.innerHTML = '<label>' + (list ? 'List' : 'Variable') + ' name<input id="mv-name" type="text" maxlength="40"></label><label class="chk"><input type="radio" name="sc" value="all" checked> For all sprites</label><label class="chk"><input type="radio" name="sc" value="me"> For this sprite only</label>';
        if (E.target.isStage) body.querySelector('[value=me]').parentElement.style.display = 'none';
        modal('Make a ' + (list ? 'List' : 'Variable'), body, [{ label: 'Cancel' }, { label: 'OK', cls: 'pri', run: () => {
            const n = body.querySelector('#mv-name').value.trim(); if (!n) return false;
            const here = body.querySelector('[name=sc]:checked').value === 'me' ? E.target : E.proj, key = list ? 'lists' : 'vars';
            if (n in E.proj.vars || n in E.proj.lists) { alert('That name is already used!'); return false; }
            pushUndo(); here[key][n] = list ? [] : 0; drawAll(); changed();
        } }]);
    }
    function makeBlockDialog(existing) {
        const params = existing ? existing.params.map((p) => Object.assign({}, p)) : [];
        const body = el('div', 'form');
        const draw = () => {
            body.innerHTML = '<label>Block name<input id="mb-name" type="text" maxlength="40" value="' + esc(existing ? existing.name : '') + '"></label><div class="chips">' + params.map((p, i) => '<span class="pchip">' + esc(p.name) + ' <small>' + (p.type === 'n' ? 'number' : p.type === 'b' ? 'true/false' : 'text') + '</small><button data-i="' + i + '" aria-label="Remove">' + ic('x', 12) + '</button></span>').join('') + '</div><div class="addrow"><input id="mb-pn" type="text" placeholder="Input name" maxlength="20"><button class="btn" data-t="n">+ number</button><button class="btn" data-t="s">+ text</button><button class="btn" data-t="b">+ true/false</button></div><label>Kind <select id="mb-kind"><option value="stack">Does something (stack block)</option><option value="reporter">Gives a value (round)</option><option value="bool">Gives true / false</option></select></label><label class="chk"><input id="mb-warp" type="checkbox"> Run without screen refresh</label>';
            body.querySelector('#mb-kind').value = existing ? existing.kind : 'stack'; body.querySelector('#mb-warp').checked = existing ? !!existing.warp : true;
            body.querySelectorAll('.addrow button').forEach((b) => { b.onclick = () => { const n = body.querySelector('#mb-pn').value.trim().replace(/\s+/g, '_'); if (!n || params.some((p) => p.name === n)) return; const nm = body.querySelector('#mb-name').value, k = body.querySelector('#mb-kind').value, w = body.querySelector('#mb-warp').checked; params.push({ name: n, type: b.dataset.t }); draw(); body.querySelector('#mb-name').value = nm; body.querySelector('#mb-kind').value = k; body.querySelector('#mb-warp').checked = w; }; });
            body.querySelectorAll('.pchip button').forEach((b) => { b.onclick = () => { const nm = body.querySelector('#mb-name').value, k = body.querySelector('#mb-kind').value, w = body.querySelector('#mb-warp').checked; params.splice(+b.dataset.i, 1); draw(); body.querySelector('#mb-name').value = nm; body.querySelector('#mb-kind').value = k; body.querySelector('#mb-warp').checked = w; }; });
        };
        draw();
        modal(existing ? 'Edit the block' : 'Make a Block', body, [{ label: 'Cancel' }, { label: 'OK', cls: 'pri', run: () => {
            const n = body.querySelector('#mb-name').value.trim(); if (!n) return false;
            pushUndo();
            if (existing) { existing.name = n; existing.params = params; existing.kind = body.querySelector('#mb-kind').value; existing.warp = body.querySelector('#mb-warp').checked; // keep existing calls in step
                allBlocks((b) => { if (b.op === 'proc_call' && b.procId === existing.id) { const na = {}; params.forEach((p) => { na[p.name] = p.name in b.args ? b.args[p.name] : (p.type === 'n' ? 0 : ''); }); b.args = na; } }); }
            else { const id = 'p' + Math.random().toString(36).slice(2, 8); E.proj.procs[id] = { id, name: n, params, kind: body.querySelector('#mb-kind').value, warp: body.querySelector('#mb-warp').checked }; E.target.scripts.push({ x: 30 + E.target.scripts.length * 10, y: 30, b: { id: uid(), op: 'proc_def', procId: id, args: {} } }); }
            drawAll(); changed(); selectCat('myblocks');
        } }]);
    }

    /* ---------- sprites ---------- */
    function drawSprites() {
        const box = $('#sprites'); box.innerHTML = '';
        sprites().forEach((s) => {
            const tile = el('div', 'tile' + (E.target === s ? ' on' : '')); tile.dataset.id = s.id;
            const c = s.costumes[s.cur]; tile.innerHTML = '<div class="th">' + (c ? '<img alt="" src="' + c.src + '">' : '') + '</div><span>' + esc(s.name) + '</span>';
            tile.onclick = () => selectTarget(s);
            tile.oncontextmenu = (e) => { e.preventDefault(); ctxMenu(e, [['Duplicate', () => duplicateSprite(s)], ['Delete', () => deleteSprite(s)]]); };
            box.appendChild(tile);
        });
        const st = E.proj.targets[0], stt = $('#stagetile'); const sc = st.costumes[st.cur];
        stt.className = 'stagetile' + (E.target === st ? ' on' : ''); stt.innerHTML = '<div class="th">' + (sc ? '<img alt="" src="' + sc.src + '">' : '') + '</div><span>Stage</span><small>' + st.costumes.length + ' backdrop' + (st.costumes.length === 1 ? '' : 's') + '</small>';
        stt.onclick = () => selectTarget(st);
        drawProps();
    }
    function drawProps() {
        const t = E.target, box = $('#props'); if (t.isStage) { box.innerHTML = '<div class="pr-row"><b>Stage</b></div>'; return; }
        box.innerHTML = '<label>Sprite<input id="p-name" type="text" value="' + esc(t.name) + '"></label><label>x<input id="p-x" type="number" value="' + Math.round(t.x) + '"></label><label>y<input id="p-y" type="number" value="' + Math.round(t.y) + '"></label><label>Size<input id="p-size" type="number" value="' + Math.round(t.size) + '"></label><label>Direction<input id="p-dir" type="number" value="' + Math.round(t.dir) + '"></label><label class="chk"><input id="p-vis" type="checkbox"' + (t.visible ? ' checked' : '') + '> Show</label><label class="chk"><input id="p-drag" type="checkbox"' + (t.drag ? ' checked' : '') + '> Draggable</label>';
        const bind = (id, fn) => { const x = box.querySelector(id); x.addEventListener('input', () => { fn(x); E.rt.render(); E.dirty = true; scheduleSave(); }); };
        bind('#p-name', (x) => { const n = x.value.trim(); if (n && !sprites().some((s) => s !== t && s.name === n)) { const old = t.name; t.name = n; renameRefs(old, n); const tn = $('#sprites .tile.on span'); if (tn) tn.textContent = n; } });
        bind('#p-x', (x) => { t.x = Number(x.value) || 0; }); bind('#p-y', (x) => { t.y = Number(x.value) || 0; }); bind('#p-size', (x) => { t.size = Math.max(5, Math.min(540, Number(x.value) || 100)); }); bind('#p-dir', (x) => { t.dir = U.wrapDir(Number(x.value) || 0); });
        bind('#p-vis', (x) => { t.visible = x.checked; }); bind('#p-drag', (x) => { t.drag = x.checked; });
    }
    function renameRefs(a, b) { allBlocks((blk) => { if (blk.args) for (const k in blk.args) if (blk.args[k] === a && ['to', 'what', 'of', 'target'].includes(k)) blk.args[k] = b; }); }
    function selectTarget(t) { E.target = t; if (E.tab === 'sounds' && false) { } drawAll(); }
    function addSprite(name) { pushUndo(); const s = LIB.spriteNamed(name); let n = s.name, i = 2; while (sprites().some((q) => q.name === n)) n = s.name + i++; s.name = n; s.x = Math.round(Math.random() * 200 - 100); s.y = Math.round(Math.random() * 120 - 60); s.layer = Math.max(0, ...targets().map((q) => q.layer || 0)) + 1; E.proj.targets.push(s); E.rt._initTarget(s); E.rt.preload(s).then(() => { E.rt.render(); drawSprites(); }); E.target = s; drawAll(); changed(); }
    function deleteSprite(s) { if (!confirm('Delete the sprite "' + s.name + '"?')) return; pushUndo(); E.proj.targets = E.proj.targets.filter((t) => t !== s); E.rt.targets = E.proj.targets; E.target = E.proj.targets[1] || E.proj.targets[0]; drawAll(); changed(); }
    function duplicateSprite(s) { const c = clone(s); c.id = 's' + uid(); let n = s.name + '2', i = 3; while (sprites().some((q) => q.name === n)) n = s.name + i++; c.name = n; regenScripts(c); c.x += 20; c.y -= 20; E.proj.targets.push(c); E.rt._initTarget(c); E.rt.preload(c).then(() => { E.rt.render(); drawSprites(); }); E.target = c; drawAll(); changed(); }
    function regenScripts(t) { t.scripts.forEach((s) => regen(s.b)); }
    function spriteLibrary() {
        const body = el('div', 'libgrid');
        LIB.SPRITES.forEach((d) => { const c = LIB.costumeOf(d[1][0]); const b = el('button', 'libitem', '<img alt="" src="' + c.src + '"><span>' + esc(d[0]) + '</span>'); b.onclick = () => { back.remove(); addSprite(d[0]); }; body.appendChild(b); });
        const back = modal('Choose a sprite', body, [{ label: 'Close' }]);
    }
    function paintNewSprite() { pushUndo(); const s = LIB.spriteNamed('Ball', { name: 'Sprite' }); let n = 'Sprite', i = 2; while (sprites().some((q) => q.name === n)) n = 'Sprite' + i++; s.name = n; s.costumes = [blankVector('costume1')]; s.layer = Math.max(0, ...targets().map((q) => q.layer || 0)) + 1; E.proj.targets.push(s); E.rt._initTarget(s); E.rt.preload(s); E.target = s; E.tab = 'costumes'; drawAll(); changed(); }
    function blankVector(name) { return { name, src: 'data:image/svg+xml;charset=utf-8,' + encodeURIComponent('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 2 2" width="2" height="2"/>'), w: 2, h: 2, cx: 1, cy: 1, res: 1, kind: 'vector', vec: { objs: [], ox: 0, oy: 0 } }; }
    function blankPng() { const c = document.createElement('canvas'); c.width = 2; c.height = 2; return c.toDataURL('image/png'); }
    function uploadSprite() {
        const inp = el('input'); inp.type = 'file'; inp.accept = 'image/*'; inp.onchange = () => { const f = inp.files[0]; if (!f) return; readCostume(f).then((c) => { pushUndo(); const s = LIB.spriteNamed('Ball', { name: f.name.replace(/\.[^.]+$/, '').slice(0, 24) || 'Sprite' }); s.costumes = [c]; s.layer = Math.max(0, ...targets().map((q) => q.layer || 0)) + 1; let n = s.name, i = 2; while (sprites().some((q) => q.name === n)) n = s.name + i++; s.name = n; E.proj.targets.push(s); E.rt._initTarget(s); E.rt.preload(s).then(() => { E.rt.render(); drawSprites(); }); E.target = s; drawAll(); changed(); }); }; inp.click();
    }
    function readCostume(file) {
        return new Promise((res, rej) => { const r = new FileReader(); r.onload = () => { const src = r.result, im = new Image(); im.onload = () => { const big = Math.max(im.naturalWidth, im.naturalHeight); let w = im.naturalWidth || 64, h = im.naturalHeight || 64, out = src; if (file.type !== 'image/svg+xml' && big > 960) { const k = 960 / big, c = document.createElement('canvas'); c.width = Math.round(w * k); c.height = Math.round(h * k); c.getContext('2d').drawImage(im, 0, 0, c.width, c.height); out = c.toDataURL('image/png'); w = c.width; h = c.height; } const sc = Math.min(1, 480 / w, 360 / h); res({ name: file.name.replace(/\.[^.]+$/, '').slice(0, 24) || 'costume', src: out, w: w * sc, h: h * sc, cx: w * sc / 2, cy: h * sc / 2, res: 1 }); }; im.onerror = () => rej(new Error('That picture could not be read')); im.src = src; }; r.onerror = rej; r.readAsDataURL(file); });
    }
    function backdropLibrary() {
        const body = el('div', 'libgrid');
        LIB.BACKDROPS.forEach((d) => { const b = el('button', 'libitem wide', '<img alt="" src="' + LIB.svgUri(d[1]) + '"><span>' + esc(d[0]) + '</span>'); b.onclick = () => { back.remove(); const st = E.proj.targets[0]; pushUndo(); const c = LIB.backdrop(d[0]); let n = c.name, i = 2; while (st.costumes.some((q) => q.name === n)) n = d[0] + i++; c.name = n; st.costumes.push(c); st.cur = st.costumes.length - 1; E.rt.preload(st).then(() => { E.rt.render(); drawAll(); }); changed(); }; body.appendChild(b); });
        const back = modal('Choose a backdrop', body, [{ label: 'Close' }]);
    }

    /* ---------- tabs and categories ---------- */
    function selectCat(cat) { E.cat = cat; if (E.tab !== 'code') setTab('code'); const sec = WS.palette.querySelector('.psec[data-cat="' + cat + '"]'); if (sec) WS.palette.scrollTop = sec.offsetTop - WS.palette.offsetTop; drawCats(); }
    /* ---------- extensions ---------- */
    const catOrder = () => BL.ORDER.concat((E.proj.exts || []).filter((id) => CATS[id]));
    function usesExt(id) { let n = 0; allBlocks((b) => { if (OPS[b.op] && OPS[b.op].ext === id) n++; }); return n; }
    function removeExt(id) {
        const n = usesExt(id); if (n && !confirm('Blocks from ' + CATS[id].name + ' are used in this project (' + n + '). Remove the extension and those blocks?')) return;
        pushUndo(); if (n) { const kill = (b) => { for (let p = null, c = b; c; p = c, c = c.next) { /* handled below */ } }; realTargets().forEach((t) => { t.scripts = t.scripts.filter((sc) => !(OPS[sc.b.op] && OPS[sc.b.op].ext === id)); }); stripExt(id); }
        E.proj.exts = E.proj.exts.filter((x) => x !== id); if (E.cat === id) E.cat = 'motion'; drawAll(); changed();
    }
    function stripExt(id) { // take extension blocks out of the middle of scripts and out of slots
        const clean = (b) => { while (b && OPS[b.op] && OPS[b.op].ext === id) b = b.next; if (!b) return null; if (b.args) for (const k in b.args) { const v = b.args[k]; if (v && typeof v === 'object' && v.op && OPS[v.op] && OPS[v.op].ext === id) b.args[k] = ''; else if (v && typeof v === 'object' && v.op) b.args[k] = clean(v) || ''; } if (b.subs) for (const k in b.subs) b.subs[k] = clean(b.subs[k]); b.next = clean(b.next); return b; };
        realTargets().forEach((t) => { t.scripts = t.scripts.map((sc) => { sc.b = clean(sc.b); return sc; }).filter((sc) => sc.b); });
    }
    function addExt(id) { E.proj.exts = E.proj.exts || []; if (!E.proj.exts.includes(id)) { pushUndo(); E.proj.exts.push(id); changed(); } E.cat = id; drawAll(); setTimeout(() => selectCat(id), 0); }
    function extensionScreen() {
        closeCtx(); const old = $('#extscreen'); if (old) old.remove();
        const groups = ['All'].concat([...new Set(BL.EXTS.map((x) => x.group))]); let group = 'All';
        const back = el('div', 'extscreen'); back.id = 'extscreen'; back.setAttribute('role', 'dialog'); back.setAttribute('aria-label', 'Choose an Extension');
        const head = el('header', 'exthead', '<button class="extclose" aria-label="Close">' + ic('arrow-left', 20) + '</button><h2>Choose an Extension</h2>');
        const side = el('aside', 'extside'), grid = el('main', 'extgrid');
        const draw = () => {
            side.innerHTML = ''; groups.forEach((g) => { const n = g === 'All' ? BL.EXTS.length : BL.EXTS.filter((x) => x.group === g).length; const b = el('button', 'extgroup' + (g === group ? ' on' : ''), esc(g) + '<small>' + n + '</small>'); b.onclick = () => { group = g; draw(); }; side.appendChild(b); });
            grid.innerHTML = '';
            BL.EXTS.filter((x) => group === 'All' || x.group === group).forEach((x) => {
                const on = (E.proj.exts || []).includes(x.id);
                const c = el('button', 'extcard' + (on ? ' added' : ''), '<div class="exttile" style="--band:' + (x.band || x.dark) + ';--tile:' + x.color + '"><div class="extinner"><span class="extglyph' + (x.id === 'vectors' ? ' px' : '') + '">' + esc(x.glyph) + '</span></div></div><div class="exttext"><b>' + esc(x.name) + '</b><span>' + esc(x.desc) + '</span></div>' + (on ? '<em class="extbadge">' + ic('check', 14) + ' Added</em>' : ''));
                c.onclick = () => { back.remove(); addExt(x.id); toast(on ? x.name + ' is already added!' : 'Added ' + x.name + '!'); }; grid.appendChild(c);
            });
        };
        draw(); back.append(head, el('div', 'extbody'));
        back.querySelector('.extbody').append(side, grid); back.querySelector('.extclose').onclick = () => back.remove();
        back.addEventListener('keydown', (e) => { if (e.key === 'Escape') back.remove(); });
        $('#app').appendChild(back); back.tabIndex = -1; back.focus();
    }
    function drawCats() {
        const box = $('#cats'); box.innerHTML = '';
        catOrder().forEach((c) => { const b = el('button', 'cat' + (E.cat === c ? ' on' : '') + (CATS[c].ext ? ' ext' : ''), '<i style="background:' + CATS[c].color + '">' + ic(CATS[c].icon, 14) + '</i><span>' + CATS[c].name + '</span>'); b.onclick = () => selectCat(c); if (CATS[c].ext) b.oncontextmenu = (e) => { e.preventDefault(); ctxMenu(e, [['Remove the ' + CATS[c].name + ' extension', () => removeExt(c)]]); }; box.appendChild(b); });
        const ab = el('button', 'cat addext', '<i>' + ic('plus', 16) + '</i><span>Add Extension</span>'); ab.title = 'Add an extension'; ab.onclick = extensionScreen; box.appendChild(ab);
    }
    function setTab(t) { if (E.tab === 'costumes' && t !== 'costumes' && window.TidepoolPaint) window.TidepoolPaint.flush(); E.tab = t; document.querySelectorAll('.tabbtn').forEach((b) => b.classList.toggle('on', b.dataset.t === t)); document.querySelectorAll('.tabpane').forEach((p) => { p.hidden = p.dataset.t !== t; }); const cb = document.querySelector('.tabbtn[data-t=costumes] span'); if (cb) cb.textContent = E.target && E.target.isStage ? 'Backdrops' : 'Costumes'; if (t === 'costumes' && window.TidepoolPaint) window.TidepoolPaint.show(E); if (t === 'sounds' && window.TidepoolPaint) window.TidepoolPaint.showSounds(E); }
    function drawAll() { drawCats(); drawPalette(); drawScripts(); drawSprites(); E.S.reset(); E.rt.render(); setTab(E.tab); }

    /* ---------- project files ---------- */
    async function loadProject(p, keepName) {
        E.rt.stopAll();
        p.targets = p.targets || [LIB.stage()]; if (!p.targets[0].isStage) p.targets.unshift(LIB.stage());
        p.targets.forEach((t) => { (t.scripts || []).forEach((s) => ensureIds(s.b)); });
        p.exts = Array.isArray(p.exts) ? p.exts.filter((id) => CATS[id]) : [];
        const seen = (b) => { for (; b; b = b.next) { const o = OPS[b.op]; if (o && o.ext && !p.exts.includes(o.ext)) p.exts.push(o.ext); if (b.args) for (const k in b.args) { const v = b.args[k]; if (v && typeof v === 'object' && v.op) seen(v); } if (b.subs) for (const k in b.subs) seen(b.subs[k]); } };
        p.targets.forEach((t) => (t.scripts || []).forEach((s) => seen(s.b)));
        E.proj = p; E.undo = []; E.redo = []; await E.rt.load(p); E.target = p.targets[1] || p.targets[0]; E.tab = 'code'; $('#pname').value = p.name || 'Untitled'; drawAll(); E.dirty = false;
    }
    function ensureIds(b) { for (; b; b = b.next) { if (!b.id) b.id = uid(); if (b.args) for (const k in b.args) { const v = b.args[k]; if (v && typeof v === 'object' && v.op) ensureIds(v); } if (b.subs) for (const k in b.subs) ensureIds(b.subs[k]); } }
    function download(name, text, type) { const a = el('a'); a.href = URL.createObjectURL(new Blob([text], { type: type || 'application/json' })); a.download = name; document.body.appendChild(a); a.click(); setTimeout(() => { URL.revokeObjectURL(a.href); a.remove(); }, 500); }
    const safeName = () => (E.proj.name || 'project').replace(/[^\w\- ]+/g, '').trim() || 'project';
    function saveFile() { E.proj.name = $('#pname').value || 'Untitled'; download(safeName() + '.tide', E.rt.save()); E.dirty = false; }
    function openFile() { const inp = el('input'); inp.type = 'file'; inp.accept = '.tide,.json,application/json'; inp.onchange = async () => { const f = inp.files[0]; if (!f) return; try { const p = JSON.parse(await f.text()); if (!p.targets) throw new Error('not a Tidepool project'); await loadProject(p); toast('Opened ' + (p.name || f.name) + '!'); } catch (e) { alert('That file could not be opened: ' + e.message); } }; inp.click(); }
    async function exportPlayer() {
        E.proj.name = $('#pname').value || 'Untitled';
        const get = (f) => fetch(f).then((r) => r.text());
        const [rt, bl0, ex, ex2, st, css] = await Promise.all([get('runtime.js'), get('blocks.js'), get('extensions.js'), get('extensions2.js'), get('stage.js'), get('tidepool.css')]); const bl = bl0 + '\n' + ex + '\n' + ex2;
        const data = E.rt.save().replace(/</g, '\\u003c');
        const html = '<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>' + esc(E.proj.name) + '</title><style>' + css + '</style></head><body class="player"><div class="pbar"><button id="pg" aria-label="Green flag">&#9873;</button><button id="ps" aria-label="Stop">&#9632;</button><span>' + esc(E.proj.name) + '</span><em>Made with Tidepool</em></div><div id="stage"></div><script>' + rt.replace(/<\/script>/g, '<\\/script>') + '\n' + bl.replace(/<\/script>/g, '<\\/script>') + '\n' + st.replace(/<\/script>/g, '<\\/script>') + '\nconst S=TidepoolStage.create(document.getElementById("stage"),{captureKeys:true,dragMonitors:false});S.rt.load(' + data + ').then(()=>{S.reset();S.rt.start();});document.getElementById("pg").onclick=()=>{S.rt.green();S.canvas.focus();};document.getElementById("ps").onclick=()=>{S.rt.stopAll();};<\/script></body></html>';
        download(safeName() + '.html', html, 'text/html'); toast('Saved a player page you can open anywhere!');
    }
    let saveT = 0;
    function scheduleSave() { clearTimeout(saveT); saveT = setTimeout(() => { try { localStorage.setItem('tidepool_autosave', E.rt.save()); } catch (e) { } }, 1500); }
    function toast(m) { const e = $('#toast'); e.textContent = m; e.classList.add('on'); clearTimeout(toast._t); toast._t = setTimeout(() => e.classList.remove('on'), 2200); }
    E.toast = toast; E.drawAll = drawAll; E.drawSprites = drawSprites; E.changed = changed; E.pushUndo = pushUndo; E.modal = modal; E.ctxMenu = ctxMenu; E.readCostume = readCostume; E.ic = ic; E.esc = esc; E.el = el; E.clone = clone;

    /* ---------- menus and top bar ---------- */
    function menu(btn, items) { btn.onclick = (e) => { e.stopPropagation(); const r = btn.getBoundingClientRect(); ctxMenu({ clientX: r.left, clientY: r.bottom + 4 }, items()); }; }
    function setupTop() {
        menu($('#mFile'), () => [['New project', () => { if (!E.dirty || confirm('Start a new project? Unsaved changes will be lost.')) loadProject(LIB.blank()); }], ['Open from your computer...', openFile], ['Save to your computer', saveFile], '-', ['Save as a web page (player)', exportPlayer]]);
        menu($('#mExamples'), () => Object.keys(LIB.EXAMPLES).map((n) => [n, () => { if (!E.dirty || confirm('Open the example? Unsaved changes will be lost.')) loadProject(LIB.EXAMPLES[n]()); }]));
        menu($('#mSettings'), () => [[(E.rt.turbo ? 'Turn off' : 'Turn on') + ' turbo mode', () => { E.rt.turbo = !E.rt.turbo; E.proj.settings.turbo = E.rt.turbo; toast('Turbo mode ' + (E.rt.turbo ? 'on' : 'off') + '!'); }], ['Frame rate: ' + E.rt.fps + ' (switch to ' + (E.rt.fps === 30 ? 60 : 30) + ')', () => { E.rt.fps = E.rt.fps === 30 ? 60 : 30; E.proj.settings.fps = E.rt.fps; toast('Running at ' + E.rt.fps + ' frames a second!'); }], ['Clone limit: ' + E.rt.maxClones + ' (switch to ' + (E.rt.maxClones === 300 ? 1000 : 300) + ')', () => { E.rt.maxClones = E.rt.maxClones === 300 ? 1000 : 300; }]]);
        $('#bFlag').onclick = () => { E.rt.green(); E.S.canvas.focus(); };
        $('#bStop').onclick = () => { E.rt.stopAll(); E.S.drawMonitors(); };
        $('#bSize').onclick = () => { E.stageMode = E.stageMode === 'normal' ? 'small' : 'normal'; document.body.dataset.stage = E.stageMode; };
        $('#bFull').onclick = () => { const box = $('#stagewrap'); if (document.fullscreenElement) document.exitFullscreen(); else box.requestFullscreen && box.requestFullscreen(); };
        $('#pname').addEventListener('input', () => { E.proj.name = $('#pname').value; scheduleSave(); });
        $('#addSprite').onclick = (e) => { const r = e.currentTarget.getBoundingClientRect(); ctxMenu({ clientX: r.left - 120, clientY: r.top - 130 }, [['Choose a sprite', spriteLibrary], ['Paint', paintNewSprite], ['Upload a picture', uploadSprite], ['Surprise me', () => addSprite(LIB.SPRITES[Math.floor(Math.random() * LIB.SPRITES.length)][0])]]); };
        $('#addBackdrop').onclick = backdropLibrary;
        document.querySelectorAll('.tabbtn').forEach((b) => { b.onclick = () => setTab(b.dataset.t); });
        $('#zin').onclick = () => { E.zoom = Math.min(1.6, E.zoom + 0.15); drawScripts(); }; $('#zout').onclick = () => { E.zoom = Math.max(0.5, E.zoom - 0.15); drawScripts(); }; $('#zres').onclick = () => { E.zoom = 1; drawScripts(); };
        window.addEventListener('keydown', (e) => { if ((e.ctrlKey || e.metaKey) && !e.target.closest('input,textarea,select')) { const k = e.key.toLowerCase(); if (k === 'z') { e.preventDefault(); e.shiftKey ? redo() : undo(); } else if (k === 'y') { e.preventDefault(); redo(); } else if (k === 's') { e.preventDefault(); saveFile(); } } });
        window.addEventListener('beforeunload', (e) => { if (E.dirty) { try { localStorage.setItem('tidepool_autosave', E.rt.save()); } catch (x) { } } });
    }

    /* ---------- start ---------- */
    async function init() {
        const host = $('#stage');
        E.S = window.TidepoolStage.create(host, { onError: (err, th) => { console.error(err); toast('Oops: ' + (err && err.message ? err.message : err)); }, keysWhen: () => E.tab !== 'costumes' || true });
        E.rt = E.S.rt;
        WS.palette = $('#palette'); WS.scroll = $('#wsscroll'); WS.canvas = $('#wscanvas');
        WS.palette.addEventListener('pointerdown', pointerDownPalette); WS.canvas.addEventListener('pointerdown', pointerDownWorkspace); WS.scroll.addEventListener('contextmenu', wsContext);
        WS.palette.addEventListener('scroll', () => { let cur = catOrder()[0]; WS.palette.querySelectorAll('.psec').forEach((s) => { if (s.offsetTop - WS.palette.offsetTop <= WS.palette.scrollTop + 30 && !s.classList.contains('empty')) cur = s.dataset.cat; }); if (cur !== E.cat) { E.cat = cur; drawCats(); } });
        WS.scroll.addEventListener('wheel', (e) => { if (e.ctrlKey) { e.preventDefault(); E.zoom = Math.max(0.5, Math.min(1.6, E.zoom + (e.deltaY < 0 ? 0.1 : -0.1))); drawScripts(); } }, { passive: false });
        document.querySelectorAll('[data-ico]').forEach((e) => { e.innerHTML = window.TPIcons.svg(e.dataset.ico, +e.dataset.s || 18); if (e.dataset.fill) e.firstChild.style.fill = 'currentColor'; });
        setupTop();
        let proj = null; try { const s = localStorage.getItem('tidepool_autosave'); if (s && !/[?&]new/.test(location.search)) proj = JSON.parse(s); } catch (e) { }
        const ex = /[?&]example=([^&]+)/.exec(location.search); if (ex && LIB.EXAMPLES[decodeURIComponent(ex[1])]) proj = LIB.EXAMPLES[decodeURIComponent(ex[1])]();
        await loadProject(proj && proj.targets ? proj : LIB.EXAMPLES['Hello, tide!']());
        E.rt.start();
        window.addEventListener('resize', () => { });
    }
    window.addEventListener('DOMContentLoaded', init);
})();
