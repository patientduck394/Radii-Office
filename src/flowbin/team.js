/* Flowbin team rooms (Unlicense / CC0): chat rooms and whiteboards.
   A chat room is a page of type "chat"; every message is its own small synced item (m:), so people and agents can talk at the same time.
   A whiteboard is a page of type "board"; every drawn object is its own synced item (o:), so many people can draw on it together. */
(function (root) {
    'use strict';
    const FB = root.Flowbin; const UI = FB.ui; const h = UI.h, ico = UI.ico;
    const C = () => FB.cloud;
    const SVGNS = 'http://www.w3.org/2000/svg';
    function sv(tag, attrs) {
        const el = document.createElementNS(SVGNS, tag);
        for (const [k, v] of Object.entries(attrs || {})) { if (v == null || v === false) continue; if (k === 'text') el.textContent = v; else if (k.startsWith('on')) el.addEventListener(k.slice(2), v); else el.setAttribute(k, v); }
        for (let i = 2; i < arguments.length; i++) { const c = arguments[i]; if (c) el.append(c); }
        return el;
    }
    const svk = (tag, attrs, kids) => { const el = sv(tag, attrs); (kids || []).forEach((k) => k && el.append(k)); return el; };
    const me = () => { const u = C().user; return u ? { k: 'user', n: u.display || u.username, u: u.username } : { k: 'user', n: 'You', u: '' }; };
    const mine = (by) => { const u = C().user; return u ? (by && by.u ? by.u === u.username : by && by.n === (u.display || u.username)) : true; };
    const canWrite = () => !(C().readOnly && C().readOnly()) ;
    const canChat = () => !(C().canComment && !C().canComment());

    // ---------- creating rooms and boards ----------
    UI.newRoom = function (parent, go) { const p = FB.createPage({ type: 'chat', title: 'Team chat', icon: 'message-square', parent }); go('#/p/' + p.id); return p; };
    UI.newBoard = function (parent, go) { const p = FB.createPage({ type: 'board', title: 'Whiteboard', icon: 'pen', parent }); go('#/p/' + p.id); return p; };

    // ---------- unread counts for the sidebar ----------
    const readKey = (id) => 'flowbin_chatread_' + (C().wid || 'local') + '_' + id;
    const lastRead = (id) => { try { return parseInt(localStorage.getItem(readKey(id)) || '0', 10); } catch (e) { return 0; } };
    const markRead = (id) => { try { localStorage.setItem(readKey(id), String(Date.now())); } catch (e) { /* fine */ } };
    UI.chatUnread = (id) => { const t = lastRead(id); return FB.messagesOf(id).filter((m) => m.at > t && !mine(m.by)).length; };

    // ================= CHAT =================
    const REACT = ['heart', 'check', 'star', 'lightbulb', 'rocket'];
    function mentionNames() {
        const c = C(), out = [];
        if (c.mode === 'cloud') { for (const p of c.members.people) out.push([p.username, p.display, false]); for (const a of c.members.agents) out.push([a.slug, a.name, true]); }
        for (const t of (FB.settings().teams || [])) out.push([t.slug || String(t.name).toLowerCase().replace(/[^a-z0-9._-]+/g, ''), t.name + ' (team)', false]);
        return out;
    }
    function drawText(el, text) {
        UI.kd(el, text);
        // @mentions become chips (only in plain text, never inside code or links)
        const w = document.createTreeWalker(el, NodeFilter.SHOW_TEXT, { acceptNode: (n) => (/@[\w.-]+/.test(n.nodeValue) && !n.parentElement.closest('code,pre,a,.mention-chip') ? NodeFilter.FILTER_ACCEPT : NodeFilter.FILTER_REJECT) });
        const list = []; while (w.nextNode()) list.push(w.currentNode);
        for (const n of list) {
            const f = document.createDocumentFragment();
            n.nodeValue.split(/(@[\w.-]+)/).forEach((s) => f.append(/^@[\w.-]+$/.test(s) ? h('span', { class: 'mention-chip', text: s }) : document.createTextNode(s)));
            n.replaceWith(f);
        }
    }
    UI.chatRoom = function (p) {
        const pid = p.id; const el = h('div', { class: 'room' });
        let shown = 80;
        const list = h('div', { class: 'rmlist', role: 'log', 'aria-live': 'polite', 'aria-label': 'Messages' });
        const typing = h('div', { class: 'rmempty' });
        const ta = h('textarea', { class: 'inp rmin', rows: 1, placeholder: 'Message ' + (p.title || 'the room') + ' (Enter to send, Shift+Enter for a new line, @ to mention)', 'aria-label': 'Message' });
        const pop = h('div', { class: 'menu mention', style: 'display:none' }); let sel = 0, opts = [];
        const stuck = () => list.scrollHeight - list.scrollTop - list.clientHeight < 80;
        function msgEl(m, prev) {
            const own = mine(m.by); const group = prev && prev.by && m.by && prev.by.n === m.by.n && m.at - prev.at < 300000;
            const body = h('div', { class: 'rmtx' }); drawText(body, m.text);
            const rx = h('div', { class: 'rmrx' });
            for (const [name, who] of Object.entries(m.reactions || {})) { if (!who || !who.length) continue; const on = who.includes(me().n); rx.append(h('button', { class: 'rmchip' + (on ? ' on' : ''), title: who.join(', '), onclick: () => react(m, name) }, ico(name), h('span', { text: String(who.length) }))); }
            const tools = h('div', { class: 'rmtools' },
                canChat() ? h('button', { class: 'ibtn', title: 'React', 'aria-label': 'React', onclick: (e) => UI.menu(e.currentTarget, REACT.map((n) => ({ label: n, icon: n, onclick: () => react(m, n) }))) }, ico('heart')) : null,
                own && canChat() ? h('button', { class: 'ibtn', title: 'Edit', 'aria-label': 'Edit message', onclick: () => edit(m) }, ico('pencil')) : null,
                (own || (C().role === 'owner')) && canChat() ? h('button', { class: 'ibtn', title: 'Delete', 'aria-label': 'Delete message', onclick: async () => { if (await UI.confirm('Delete this message?', 'It disappears for everyone in the room.', 'Delete', true)) FB.deleteMessage(m.id); } }, ico('trash')) : null);
            return h('div', { class: 'rmmsg' + (group ? ' grp' : '') + (own ? ' own' : '') },
                group ? h('span', { class: 'av sm ghost' }) : UI.avatar(m.by.n, { agent: m.by.k === 'agent', sm: true }),
                h('div', { class: 'rmb' },
                    group ? null : h('div', { class: 'rmh' }, h('b', { text: m.by.n }), m.by.k === 'agent' ? h('span', { class: 'tagc c-green', text: 'agent' }) : null, h('time', { text: new Date(m.at).toLocaleString([], { hour: '2-digit', minute: '2-digit', month: 'short', day: 'numeric' }) }), m.edited ? h('small', { class: 'muted', text: 'edited' }) : null),
                    body, rx), tools);
        }
        function react(m, name) {
            const cur = FB.ws().messages[m.id]; if (!cur) return; const r = JSON.parse(JSON.stringify(cur.reactions || {})); const n = me().n; const l = r[name] || [];
            r[name] = l.includes(n) ? l.filter((x) => x !== n) : l.concat(n); if (!r[name].length) delete r[name]; FB.setMessage(m.id, { reactions: r });
        }
        async function edit(m) { const t = await UI.ask('Edit message', 'Message', m.text, 'Save'); if (t != null && t.trim()) FB.setMessage(m.id, { text: t.trim().slice(0, 4000), edited: true, mentions: (t.match(/@[\w.-]+/g) || []).map((x) => x.slice(1).toLowerCase()) }); }
        function draw(keepScroll) {
            const msgs = FB.messagesOf(pid); const was = stuck(), top = list.scrollTop, hh = list.scrollHeight;
            list.textContent = '';
            if (msgs.length > shown) list.append(h('button', { class: 'btn sm rmmore', onclick: () => { shown += 80; draw(true); } }, 'Show earlier messages'));
            let prev = null, day = '';
            for (const m of msgs.slice(-shown)) {
                const d = new Date(m.at).toDateString(); if (d !== day) { day = d; prev = null; list.append(h('div', { class: 'rmday' }, h('span', { text: d === new Date().toDateString() ? 'Today' : new Date(m.at).toLocaleDateString([], { weekday: 'long', month: 'long', day: 'numeric' }) }))); }
                list.append(msgEl(m, prev)); prev = m;
            }
            if (!msgs.length) list.append(h('div', { class: 'rmempty' }, ico('message-square'), h('b', { text: 'No messages yet' }), h('span', { text: 'Say hello! Everyone in this workspace, and any agent you have added, can talk here.' })));
            if (keepScroll && !was) list.scrollTop = top + (list.scrollHeight - hh); else if (was || !keepScroll) list.scrollTop = list.scrollHeight;
            markRead(pid); FB.emit('chat-read', pid);
        }
        const send = () => {
            const t = ta.value.trim(); if (!t) return;
            try { FB.sendMessage({ page: pid, text: t, by: me() }); ta.value = ''; grow(); pop.style.display = 'none'; } catch (e) { UI.toast(e.message, { bad: true }); }
        };
        const grow = () => { ta.style.height = 'auto'; ta.style.height = Math.min(160, ta.scrollHeight) + 'px'; };
        const names = mentionNames();
        const upd = () => {
            grow(); const pos = ta.selectionStart; const m = /(^|\s)@([\w.-]*)$/.exec(ta.value.slice(0, pos));
            if (!m || !names.length) { pop.style.display = 'none'; return; }
            const q = m[2].toLowerCase(); opts = names.filter((n) => n[0].includes(q) || n[1].toLowerCase().includes(q)).slice(0, 6); sel = Math.min(sel, Math.max(0, opts.length - 1));
            pop.textContent = ''; if (!opts.length) { pop.style.display = 'none'; return; }
            opts.forEach((o, i) => pop.append(h('button', { class: 'mi' + (i === sel ? ' on' : ''), onmousedown: (e) => { e.preventDefault(); pick(i); } }, UI.avatar(o[1], { agent: o[2], sm: true }), h('span', { text: o[1] }), h('small', { class: 'muted', text: '@' + o[0] }))));
            pop.style.display = '';
        };
        const pick = (i) => { const o = opts[i]; if (!o) return; const pos = ta.selectionStart; const before = ta.value.slice(0, pos).replace(/@[\w.-]*$/, '@' + o[0] + ' '); ta.value = before + ta.value.slice(pos); ta.setSelectionRange(before.length, before.length); pop.style.display = 'none'; ta.focus(); grow(); };
        ta.addEventListener('input', upd);
        ta.addEventListener('keydown', (e) => {
            if (pop.style.display !== 'none' && opts.length) {
                if (e.key === 'ArrowDown') { e.preventDefault(); sel = (sel + 1) % opts.length; upd(); return; }
                if (e.key === 'ArrowUp') { e.preventDefault(); sel = (sel + opts.length - 1) % opts.length; upd(); return; }
                if (e.key === 'Enter' || e.key === 'Tab') { e.preventDefault(); pick(sel); return; }
                if (e.key === 'Escape') { pop.style.display = 'none'; return; }
            }
            if (e.key === 'Enter' && !e.shiftKey && !e.isComposing) { e.preventDefault(); send(); }
        });
        el.append(list, canChat() ? h('div', { class: 'rmcomp' }, ta, pop, h('button', { class: 'btn pri rmsend', title: 'Send', 'aria-label': 'Send', onclick: send }, ico('send'))) : h('div', { class: 'rmempty small', text: 'You can read this room but not post in it.' }));
        draw();
        const off = FB.subscribe((k, info) => {
            if (!el.isConnected) { if (el._s) off(); return; } el._s = true;
            if (k === 'msg' && (!info || info === pid)) { clearTimeout(el._t); el._t = setTimeout(() => { if (el.isConnected) draw(true); }, 30); }
            else if (k === 'restore') draw();
        });
        setTimeout(() => { if (el.isConnected && canChat()) ta.focus(); }, 60);
        return el;
    };

    // ================= WHITEBOARD =================
    const INK = [['auto', 'Ink'], ['#ef4444', 'Red'], ['#ff8a1f', 'Orange'], ['#eab308', 'Yellow'], ['#6fd42f', 'Green'], ['#22d3ee', 'Cyan'], ['#3b82f6', 'Blue'], ['#a855f7', 'Purple'], ['#ec4899', 'Pink']];
    const NOTE = ['#fde68a', '#bbf7d0', '#bae6fd', '#fbcfe8', '#ddd6fe', '#fed7aa', '#e5e7eb'];
    const TOOLS = [['select', 'move', 'Select and move (V)'], ['hand', 'hand', 'Move the view (H or hold Space)'], ['pen', 'pen', 'Pen (P)'], ['marker', 'brush', 'Highlighter (M)'], ['rect', 'square', 'Rectangle (R)'], ['ellipse', 'circle', 'Ellipse (O)'], ['line', 'minus', 'Line (L)'], ['arrow', 'arrow-right', 'Arrow (A)'], ['text', 'type', 'Text (T)'], ['note', 'sticky-note', 'Sticky note (N)'], ['eraser', 'eraser', 'Eraser (E)']];
    const inkOf = (c) => (!c || c === 'auto' ? 'var(--bd-ink)' : c);
    const shapeBox = (s) => {
        if (s.t === 'pen' || s.t === 'marker') { const p = s.pts || []; let x0 = 1e9, y0 = 1e9, x1 = -1e9, y1 = -1e9; for (let i = 0; i < p.length; i += 2) { x0 = Math.min(x0, p[i]); x1 = Math.max(x1, p[i]); y0 = Math.min(y0, p[i + 1]); y1 = Math.max(y1, p[i + 1]); } if (x0 > x1) return { x: s.x, y: s.y, w: 1, h: 1 }; return { x: x0, y: y0, w: Math.max(1, x1 - x0), h: Math.max(1, y1 - y0) }; }
        if (s.t === 'line' || s.t === 'arrow') return { x: Math.min(s.x, s.x + s.w), y: Math.min(s.y, s.y + s.h), w: Math.abs(s.w) || 1, h: Math.abs(s.h) || 1 };
        return { x: s.x, y: s.y, w: s.w, h: s.h };
    };
    function moveShape(s, dx, dy) { if (s.t === 'pen' || s.t === 'marker') s.pts = s.pts.map((v, i) => Math.round((v + (i % 2 ? dy : dx)) * 10) / 10); else { s.x = Math.round((s.x + dx) * 10) / 10; s.y = Math.round((s.y + dy) * 10) / 10; } }

    UI.whiteboard = function (p) {
        const pid = p.id; const ro = !canWrite();
        const st = { tool: 'select', color: 'auto', size: 4, sel: null, view: { x: -40, y: -40, k: 1 }, undo: [], redo: [], drag: null, space: false };
        try { const v = JSON.parse(localStorage.getItem('flowbin_boardview_' + (C().wid || 'local') + '_' + pid) || 'null'); if (v && isFinite(v.k)) st.view = v; } catch (e) { /* default view */ }
        const saveView = () => { try { localStorage.setItem('flowbin_boardview_' + (C().wid || 'local') + '_' + pid, JSON.stringify(st.view)); } catch (e) { /* fine */ } };
        const wrap = h('div', { class: 'board' + (ro ? ' ro' : '') });
        const svg = sv('svg', { class: 'bdsvg', tabindex: '0', 'aria-label': 'Whiteboard: ' + (p.title || '') });
        const world = sv('g'); const hud = sv('g'); svg.append(sv('defs', {}, (() => { const m = sv('marker', { id: 'bdarrow', viewBox: '0 0 10 10', refX: '8', refY: '5', markerWidth: '5', markerHeight: '5', orient: 'auto-start-reverse', markerUnits: 'strokeWidth' }); m.append(sv('path', { d: 'M0 0L10 5L0 10z', fill: 'context-stroke' })); return m; })()), world, hud);
        const shapes = () => Object.values(FB.ws().shapes || {}).filter((s) => s.page === pid).sort((a, b) => (a.at || 0) - (b.at || 0) || (a.id < b.id ? -1 : 1));
        const get = (id) => (FB.ws().shapes || {})[id];
        const commit = () => { FB.changed('shape', pid); if (C().fast) C().fast(); };
        const size = () => { const r = svg.getBoundingClientRect(); return { w: r.width || 800, h: r.height || 600 }; };
        const applyView = () => { const z = size(); svg.setAttribute('viewBox', st.view.x + ' ' + st.view.y + ' ' + z.w / st.view.k + ' ' + z.h / st.view.k); };
        const toWorld = (ev) => { const r = svg.getBoundingClientRect(); return { x: st.view.x + (ev.clientX - r.left) / st.view.k, y: st.view.y + (ev.clientY - r.top) / st.view.k }; };
        const px = (n) => n / st.view.k;

        function shapeEl(s) {
            const c = inkOf(s.c), sw = s.s || 3; let g;
            if (s.t === 'pen' || s.t === 'marker') {
                const p = s.pts || []; let d = ''; for (let i = 0; i < p.length; i += 2) d += (i ? 'L' : 'M') + p[i] + ' ' + p[i + 1]; if (p.length === 2) d += 'l0.01 0';
                g = svk('g', {}, [sv('path', { d, fill: 'none', stroke: c, 'stroke-width': s.t === 'marker' ? sw * 4 : sw, 'stroke-linecap': 'round', 'stroke-linejoin': 'round', opacity: s.t === 'marker' ? '0.38' : null }), sv('path', { d, fill: 'none', stroke: 'transparent', 'stroke-width': Math.max(14, sw * 3), 'stroke-linecap': 'round', 'stroke-linejoin': 'round', class: 'bdhit' })]);
            } else if (s.t === 'line' || s.t === 'arrow') {
                g = svk('g', {}, [sv('line', { x1: s.x, y1: s.y, x2: s.x + s.w, y2: s.y + s.h, stroke: c, 'stroke-width': sw, 'stroke-linecap': 'round', 'marker-end': s.t === 'arrow' ? 'url(#bdarrow)' : null }), sv('line', { x1: s.x, y1: s.y, x2: s.x + s.w, y2: s.y + s.h, stroke: 'transparent', 'stroke-width': Math.max(14, sw * 3), class: 'bdhit' })]);
            } else if (s.t === 'rect') g = svk('g', {}, [sv('rect', { x: s.x, y: s.y, width: Math.abs(s.w), height: Math.abs(s.h), rx: 6, fill: s.fill || 'none', 'fill-opacity': s.fill ? '0.18' : null, stroke: c, 'stroke-width': sw, 'pointer-events': 'all', class: 'bdhit' })]);
            else if (s.t === 'ellipse') g = svk('g', {}, [sv('ellipse', { cx: s.x + s.w / 2, cy: s.y + s.h / 2, rx: Math.abs(s.w) / 2, ry: Math.abs(s.h) / 2, fill: s.fill || 'none', 'fill-opacity': s.fill ? '0.18' : null, stroke: c, 'stroke-width': sw, 'pointer-events': 'all', class: 'bdhit' })]);
            else { // text and sticky notes
                const note = s.t === 'note'; const fo = sv('foreignObject', { x: s.x, y: s.y, width: s.w, height: s.h, 'pointer-events': 'none' });
                const d = document.createElement('div'); d.className = 'bdtx' + (note ? ' note' : ''); d.style.cssText = 'width:100%;height:100%;font-size:' + (s.fs || (note ? 18 : 22)) + 'px;' + (note ? 'background:' + (s.fill || NOTE[0]) + ';color:#1f2937;' : 'color:' + c + ';'); UI.kd(d, s.text || ''); if (!s.text) d.classList.add('empty');
                fo.append(d); g = svk('g', {}, [sv('rect', { x: s.x, y: s.y, width: s.w, height: s.h, fill: 'transparent', 'pointer-events': 'all', class: 'bdhit' }), fo]);
            }
            g.setAttribute('data-id', s.id); g.setAttribute('class', 'bds'); return g;
        }
        function redraw() {
            world.textContent = ''; for (const s of shapes()) world.append(shapeEl(s));
            hud.textContent = ''; const s = st.sel && get(st.sel);
            if (s && !ro) {
                const b = shapeBox(s), pad = px(6); hud.append(sv('rect', { x: b.x - pad, y: b.y - pad, width: b.w + pad * 2, height: b.h + pad * 2, fill: 'none', stroke: '#6fd42f', 'stroke-width': px(1.5), 'stroke-dasharray': px(5) + ' ' + px(4), 'pointer-events': 'none' }));
                if (['rect', 'ellipse', 'note', 'text', 'line', 'arrow'].includes(s.t)) { const hx = s.t === 'line' || s.t === 'arrow' ? s.x + s.w : b.x + b.w, hy = s.t === 'line' || s.t === 'arrow' ? s.y + s.h : b.y + b.h; hud.append(sv('circle', { cx: hx, cy: hy, r: px(7), fill: '#6fd42f', stroke: '#fff', 'stroke-width': px(1.5), class: 'bdhandle', 'data-h': '1' })); }
            }
            wrap.classList.toggle('hassel', !!s);
            if (pal) paintPal();
        }
        const redrawSoon = () => { clearTimeout(redrawSoon.t); redrawSoon.t = setTimeout(() => { if (wrap.isConnected && !st.drag) redraw(); }, 30); };

        // ----- undo -----
        const push = (u, r) => { st.undo.push({ u, r }); if (st.undo.length > 80) st.undo.shift(); st.redo = []; };
        const doUndo = () => { const a = st.undo.pop(); if (!a) return; a.u(); st.redo.push(a); commit(); redraw(); };
        const doRedo = () => { const a = st.redo.pop(); if (!a) return; a.r(); st.undo.push(a); commit(); redraw(); };
        const addShape = (s) => { s.id = FB.uid('o'); s.page = pid; s.at = Date.now(); s.by = me().n; FB.ws().shapes = FB.ws().shapes || {}; FB.ws().shapes[s.id] = s; const copy = JSON.parse(JSON.stringify(s)); push(() => { delete FB.ws().shapes[copy.id]; if (st.sel === copy.id) st.sel = null; }, () => { FB.ws().shapes[copy.id] = JSON.parse(JSON.stringify(copy)); }); commit(); return s; };
        const delShape = (id) => { const s = get(id); if (!s) return; const copy = JSON.parse(JSON.stringify(s)); delete FB.ws().shapes[id]; if (st.sel === id) st.sel = null; push(() => { FB.ws().shapes[id] = JSON.parse(JSON.stringify(copy)); }, () => { delete FB.ws().shapes[id]; }); commit(); };
        const patchShape = (id, before, after) => { const s = get(id); if (!s) return; Object.assign(s, after); push(() => { const q = get(id); if (q) Object.assign(q, before); }, () => { const q = get(id); if (q) Object.assign(q, after); }); commit(); };

        // ----- the pointer -----
        const hitId = (t) => { const g = t && t.closest ? t.closest('.bds') : null; return g ? g.getAttribute('data-id') : null; };
        svg.addEventListener('pointerdown', (ev) => {
            if (ev.button === 2) return; svg.focus(); const w = toWorld(ev);
            const panning = st.tool === 'hand' || st.space || ev.button === 1;
            if (panning) { st.drag = { m: 'pan', sx: ev.clientX, sy: ev.clientY, vx: st.view.x, vy: st.view.y }; svg.setPointerCapture(ev.pointerId); ev.preventDefault(); return; }
            if (ro) { st.drag = { m: 'pan', sx: ev.clientX, sy: ev.clientY, vx: st.view.x, vy: st.view.y }; svg.setPointerCapture(ev.pointerId); return; }
            const id = hitId(ev.target);
            if (ev.target.getAttribute && ev.target.getAttribute('data-h') && st.sel) { const s = get(st.sel); st.drag = { m: 'size', id: s.id, before: JSON.parse(JSON.stringify(s)) }; svg.setPointerCapture(ev.pointerId); return; }
            if (st.tool === 'select') {
                if (id) { st.sel = id; const s = get(id); st.drag = { m: 'move', id, sx: w.x, sy: w.y, before: JSON.parse(JSON.stringify(s)), moved: false }; svg.setPointerCapture(ev.pointerId); redraw(); }
                else { st.sel = null; st.drag = { m: 'pan', sx: ev.clientX, sy: ev.clientY, vx: st.view.x, vy: st.view.y }; svg.setPointerCapture(ev.pointerId); redraw(); }
                return;
            }
            if (st.tool === 'eraser') { st.drag = { m: 'erase', gone: [] }; svg.setPointerCapture(ev.pointerId); if (id) eraseId(id); return; }
            const col = st.color;
            if (st.tool === 'pen' || st.tool === 'marker') { st.drag = { m: 'draw', pts: [w.x, w.y], el: sv('path', { fill: 'none', stroke: inkOf(col), 'stroke-width': st.tool === 'marker' ? st.size * 4 : st.size, 'stroke-linecap': 'round', 'stroke-linejoin': 'round', opacity: st.tool === 'marker' ? '0.38' : null }) }; hud.append(st.drag.el); }
            else if (st.tool === 'text' || st.tool === 'note') { const note = st.tool === 'note'; const s = addShape({ t: st.tool, x: Math.round(w.x - (note ? 90 : 0)), y: Math.round(w.y - (note ? 70 : 12)), w: note ? 180 : 240, h: note ? 140 : 56, c: col, fill: note ? (col === 'auto' ? NOTE[0] : null) || NOTE[0] : null, text: '' }); st.sel = s.id; setTool('select'); redraw(); editText(s.id); return; }
            else { st.drag = { m: 'shape', t: st.tool, x: w.x, y: w.y, el: null }; }
            svg.setPointerCapture(ev.pointerId);
        });
        function eraseId(id) { if (get(id)) delShape(id); redraw(); }
        svg.addEventListener('pointermove', (ev) => {
            const d = st.drag; if (!d) return; const w = toWorld(ev);
            if (d.m === 'pan') { st.view.x = d.vx - (ev.clientX - d.sx) / st.view.k; st.view.y = d.vy - (ev.clientY - d.sy) / st.view.k; applyView(); return; }
            if (d.m === 'move') { const s = get(d.id); if (!s) return; const dx = w.x - d.sx, dy = w.y - d.sy; if (!d.moved && Math.hypot(dx, dy) * st.view.k < 3) return; d.moved = true; Object.assign(s, JSON.parse(JSON.stringify(d.before))); moveShape(s, dx, dy); redrawNow(); return; }
            if (d.m === 'size') { const s = get(d.id); if (!s) return; if (s.t === 'line' || s.t === 'arrow') { s.w = Math.round((w.x - s.x) * 10) / 10; s.h = Math.round((w.y - s.y) * 10) / 10; } else { s.w = Math.max(30, Math.round(w.x - s.x)); s.h = Math.max(24, Math.round(w.y - s.y)); } redrawNow(); return; }
            if (d.m === 'erase') { const t = document.elementFromPoint(ev.clientX, ev.clientY); const id = hitId(t); if (id) eraseId(id); return; }
            if (d.m === 'draw') { const l = d.pts.length; if (Math.hypot(w.x - d.pts[l - 2], w.y - d.pts[l - 1]) * st.view.k < 2) return; d.pts.push(Math.round(w.x * 10) / 10, Math.round(w.y * 10) / 10); let dd = ''; for (let i = 0; i < d.pts.length; i += 2) dd += (i ? 'L' : 'M') + d.pts[i] + ' ' + d.pts[i + 1]; d.el.setAttribute('d', dd); return; }
            if (d.m === 'shape') {
                let x = w.x - d.x, y = w.y - d.y; if (ev.shiftKey && d.t !== 'line' && d.t !== 'arrow') { const m = Math.max(Math.abs(x), Math.abs(y)); x = Math.sign(x || 1) * m; y = Math.sign(y || 1) * m; }
                d.w = x; d.h = y; if (d.el) d.el.remove(); const tmp = { t: d.t, x: d.x, y: d.y, w: x, h: y, c: st.color, s: st.size };
                if (d.t === 'rect' || d.t === 'ellipse') { tmp.x = Math.min(d.x, d.x + x); tmp.y = Math.min(d.y, d.y + y); tmp.w = Math.abs(x); tmp.h = Math.abs(y); }
                d.el = shapeEl(tmp); d.el.style.pointerEvents = 'none'; hud.append(d.el);
            }
        });
        const redrawNow = () => redraw();
        const end = (ev) => {
            const d = st.drag; st.drag = null; if (!d) return; try { svg.releasePointerCapture(ev.pointerId); } catch (e) { /* done */ }
            if (d.m === 'pan') { saveView(); return; }
            if (d.m === 'move') { const s = get(d.id); if (s && d.moved) { const after = JSON.parse(JSON.stringify(s)); const before = d.before; Object.assign(s, before); patchShape(d.id, before, after); } redraw(); return; }
            if (d.m === 'size') { const s = get(d.id); if (s) { const after = JSON.parse(JSON.stringify(s)); Object.assign(s, d.before); patchShape(d.id, d.before, after); } redraw(); return; }
            if (d.m === 'draw') { d.el.remove(); if (d.pts.length >= 2) { const s = addShape({ t: st.tool === 'marker' ? 'marker' : 'pen', x: d.pts[0], y: d.pts[1], pts: d.pts, c: st.color, s: st.size }); void s; } redraw(); return; }
            if (d.m === 'shape') {
                if (d.el) d.el.remove(); if (Math.hypot(d.w || 0, d.h || 0) * st.view.k < 6) { redraw(); return; }
                const o = { t: d.t, c: st.color, s: st.size }; if (d.t === 'rect' || d.t === 'ellipse') { o.x = Math.round(Math.min(d.x, d.x + d.w)); o.y = Math.round(Math.min(d.y, d.y + d.h)); o.w = Math.round(Math.abs(d.w)); o.h = Math.round(Math.abs(d.h)); } else { o.x = Math.round(d.x); o.y = Math.round(d.y); o.w = Math.round(d.w); o.h = Math.round(d.h); }
                const s = addShape(o); st.sel = s.id; setTool('select'); redraw(); return;
            }
            if (d.m === 'erase') redraw();
        };
        svg.addEventListener('pointerup', end); svg.addEventListener('pointercancel', end);
        svg.addEventListener('dblclick', (ev) => { if (ro) return; const id = hitId(ev.target); const s = id && get(id); if (s && (s.t === 'text' || s.t === 'note')) editText(id); });
        svg.addEventListener('wheel', (ev) => {
            ev.preventDefault(); const r = svg.getBoundingClientRect();
            if (ev.ctrlKey || ev.metaKey) { const k0 = st.view.k, k1 = Math.max(0.1, Math.min(4, k0 * Math.exp(-ev.deltaY * 0.01))); const mx = st.view.x + (ev.clientX - r.left) / k0, my = st.view.y + (ev.clientY - r.top) / k0; st.view.k = k1; st.view.x = mx - (ev.clientX - r.left) / k1; st.view.y = my - (ev.clientY - r.top) / k1; }
            else { st.view.x += ev.deltaX / st.view.k; st.view.y += ev.deltaY / st.view.k; }
            applyView(); redraw(); clearTimeout(svg._sv); svg._sv = setTimeout(saveView, 300);
        }, { passive: false });

        // ----- editing text -----
        function editText(id) {
            const s = get(id); if (!s) return; const ta = h('textarea', { class: 'inp', rows: 6, 'aria-label': 'Text', placeholder: 'Type here (Keydown works)' }); ta.value = s.text || '';
            const m = UI.modal(s.t === 'note' ? 'Sticky note' : 'Text', ta, { footer: (close) => [h('button', { class: 'btn', onclick: close }, 'Cancel'), h('button', { class: 'btn pri', onclick: () => { const before = { text: s.text }; patchShape(id, before, { text: ta.value.slice(0, 2000) }); close(); redraw(); } }, 'Save')] });
            setTimeout(() => ta.focus(), 40); void m;
        }

        // ----- the toolbar -----
        function setTool(t) { st.tool = t; for (const b of bar.querySelectorAll('[data-tool]')) b.classList.toggle('on', b.dataset.tool === t); svg.style.cursor = t === 'hand' ? 'grab' : t === 'select' ? 'default' : 'crosshair'; }
        const bar = h('div', { class: 'bdbar' }, TOOLS.map(([t, ic, tip]) => h('button', { class: 'ibtn' + (t === 'select' ? ' on' : ''), 'data-tool': t, title: tip, 'aria-label': tip, disabled: ro && t !== 'select' && t !== 'hand' ? true : null, onclick: () => setTool(t) }, ico(ic))),
            h('span', { class: 'bdsep' }),
            h('button', { class: 'ibtn', title: 'Undo (Ctrl Z)', 'aria-label': 'Undo', disabled: ro || null, onclick: doUndo }, ico('undo')), h('button', { class: 'ibtn', title: 'Redo (Ctrl Shift Z)', 'aria-label': 'Redo', disabled: ro || null, onclick: doRedo }, ico('redo')),
            h('button', { class: 'ibtn', title: 'Delete the selected object (Delete)', 'aria-label': 'Delete selected', disabled: ro || null, onclick: () => { if (st.sel) { delShape(st.sel); redraw(); } } }, ico('trash')),
            h('span', { class: 'bdsep' }),
            h('button', { class: 'ibtn', title: 'Zoom out', 'aria-label': 'Zoom out', onclick: () => zoomBy(1 / 1.25) }, ico('minus')), h('button', { class: 'bdzoom', title: 'Reset the zoom', onclick: () => { st.view.k = 1; applyView(); redraw(); saveView(); } }, '100%'), h('button', { class: 'ibtn', title: 'Zoom in', 'aria-label': 'Zoom in', onclick: () => zoomBy(1.25) }, ico('plus')),
            h('button', { class: 'ibtn', title: 'Fit everything on screen', 'aria-label': 'Fit', onclick: fit }, ico('expand')),
            h('button', { class: 'ibtn', title: 'Save as a picture (SVG)', 'aria-label': 'Export', onclick: exportSvg }, ico('download')),
            ro ? null : h('button', { class: 'ibtn', title: 'Clear the whole board', 'aria-label': 'Clear board', onclick: async () => { if (!shapes().length) return; if (await UI.confirm('Clear the whole board?', 'Every object is removed for everyone. You can undo it right after.', 'Clear', true)) { const all = shapes().map((s) => JSON.parse(JSON.stringify(s))); for (const s of all) delete FB.ws().shapes[s.id]; st.sel = null; push(() => { for (const s of all) FB.ws().shapes[s.id] = JSON.parse(JSON.stringify(s)); }, () => { for (const s of all) delete FB.ws().shapes[s.id]; }); commit(); redraw(); } } }, ico('x')));
        let pal = null;
        const paintPal = () => { for (const b of pal.querySelectorAll('[data-c]')) b.classList.toggle('on', b.dataset.c === st.color); for (const b of pal.querySelectorAll('[data-s]')) b.classList.toggle('on', Number(b.dataset.s) === st.size); };
        pal = h('div', { class: 'bdpal' }, INK.map(([c, n]) => h('button', { class: 'bdsw', 'data-c': c, title: n, 'aria-label': n, style: c === 'auto' ? 'background:linear-gradient(135deg,#fff 50%,#111 50%)' : 'background:' + c, onclick: () => { st.color = c; const s = st.sel && get(st.sel); if (s && !ro) { patchShape(s.id, { c: s.c, fill: s.fill }, Object.assign({ c }, s.t === 'note' && c !== 'auto' ? { fill: c } : {})); } redraw(); } })),
            h('span', { class: 'bdsep' }), [2, 4, 8].map((n) => h('button', { class: 'bdsz', 'data-s': n, title: 'Thickness ' + n, 'aria-label': 'Thickness ' + n, onclick: () => { st.size = n; const s = st.sel && get(st.sel); if (s && !ro && s.s) patchShape(s.id, { s: s.s }, { s: n }); redraw(); } }, h('i', { style: 'height:' + n + 'px' }))),
            h('span', { class: 'bdsep' }), NOTE.slice(0, 5).map((c) => h('button', { class: 'bdsw note', title: 'Note color', 'aria-label': 'Note color', style: 'background:' + c, onclick: () => { const s = st.sel && get(st.sel); if (s && s.t === 'note') { patchShape(s.id, { fill: s.fill }, { fill: c }); redraw(); } else UI.toast('Select a sticky note first to change its color.'); } })));
        function zoomBy(f) { const z = size(); const cx = st.view.x + z.w / st.view.k / 2, cy = st.view.y + z.h / st.view.k / 2; st.view.k = Math.max(0.1, Math.min(4, st.view.k * f)); st.view.x = cx - z.w / st.view.k / 2; st.view.y = cy - z.h / st.view.k / 2; applyView(); redraw(); saveView(); }
        function fit() { const all = shapes(); const z = size(); if (!all.length) { st.view = { x: -40, y: -40, k: 1 }; } else { let x0 = 1e9, y0 = 1e9, x1 = -1e9, y1 = -1e9; for (const s of all) { const b = shapeBox(s); x0 = Math.min(x0, b.x); y0 = Math.min(y0, b.y); x1 = Math.max(x1, b.x + b.w); y1 = Math.max(y1, b.y + b.h); } const k = Math.max(0.1, Math.min(2, Math.min(z.w / (x1 - x0 + 120), z.h / (y1 - y0 + 120)))); st.view = { k, x: (x0 + x1) / 2 - z.w / k / 2, y: (y0 + y1) / 2 - z.h / k / 2 }; } applyView(); redraw(); saveView(); }
        function exportSvg() {
            const all = shapes(); if (!all.length) { UI.toast('The board is empty.'); return; }
            let x0 = 1e9, y0 = 1e9, x1 = -1e9, y1 = -1e9; for (const s of all) { const b = shapeBox(s); x0 = Math.min(x0, b.x); y0 = Math.min(y0, b.y); x1 = Math.max(x1, b.x + b.w); y1 = Math.max(y1, b.y + b.h); }
            const out = document.createElementNS(SVGNS, 'svg'); out.setAttribute('xmlns', SVGNS); out.setAttribute('viewBox', (x0 - 30) + ' ' + (y0 - 30) + ' ' + (x1 - x0 + 60) + ' ' + (y1 - y0 + 60)); out.setAttribute('width', Math.round(x1 - x0 + 60)); out.setAttribute('height', Math.round(y1 - y0 + 60));
            out.append(sv('rect', { x: x0 - 30, y: y0 - 30, width: x1 - x0 + 60, height: y1 - y0 + 60, fill: '#ffffff' }));
            const dark = getComputedStyle(wrap).getPropertyValue('--bd-ink').trim(); const g = document.createElementNS(SVGNS, 'g'); for (const s of all) g.append(shapeEl(s)); out.append(g);
            let text = new XMLSerializer().serializeToString(out).replace(/var\(--bd-ink\)/g, '#111827'); void dark;
            text = text.replace(/<foreignObject[\s\S]*?<\/foreignObject>/g, '');   // notes and text need a browser to draw; the picture keeps shapes, lines and pens
            UI.download((p.title || 'whiteboard').replace(/[^\w .-]+/g, '') + '.svg', text, 'image/svg+xml');
        }

        // ----- keys -----
        const keydown = (ev) => {
            if (!wrap.isConnected) { document.removeEventListener('keydown', keydown); document.removeEventListener('keyup', keyup); return; }
            if (/^(INPUT|TEXTAREA|SELECT)$/.test((document.activeElement || {}).tagName) || document.querySelector('.modal-back, .modal')) return;
            const k = ev.key.toLowerCase(), mod = ev.ctrlKey || ev.metaKey;
            if (k === ' ') { st.space = true; svg.style.cursor = 'grab'; ev.preventDefault(); return; }
            if (mod && k === 'z') { ev.preventDefault(); if (!ro) (ev.shiftKey ? doRedo : doUndo)(); return; }
            if (mod && k === 'y') { ev.preventDefault(); if (!ro) doRedo(); return; }
            if (mod && k === 'd' && st.sel && !ro) { ev.preventDefault(); const s = JSON.parse(JSON.stringify(get(st.sel))); delete s.id; moveShape(s, 24, 24); const n = addShape(s); st.sel = n.id; redraw(); return; }
            if (mod) return;
            if ((k === 'delete' || k === 'backspace') && st.sel && !ro) { ev.preventDefault(); delShape(st.sel); redraw(); return; }
            if (k === 'escape') { st.sel = null; setTool('select'); redraw(); return; }
            if (!ro) { const map = { v: 'select', h: 'hand', p: 'pen', m: 'marker', r: 'rect', o: 'ellipse', l: 'line', a: 'arrow', t: 'text', n: 'note', e: 'eraser' }; if (map[k]) { setTool(map[k]); return; } }
            if (st.sel && !ro && k.startsWith('arrow')) { ev.preventDefault(); const s = get(st.sel), step = ev.shiftKey ? 20 : 4; const before = JSON.parse(JSON.stringify(s)); moveShape(s, k === 'arrowleft' ? -step : k === 'arrowright' ? step : 0, k === 'arrowup' ? -step : k === 'arrowdown' ? step : 0); const after = JSON.parse(JSON.stringify(s)); Object.assign(s, before); patchShape(s.id, before, after); redraw(); }
        };
        const keyup = (ev) => { if (ev.key === ' ') { st.space = false; setTool(st.tool); } };
        document.addEventListener('keydown', keydown); document.addEventListener('keyup', keyup);

        wrap.append(bar, pal, svg, h('div', { class: 'bdhint' }, ro ? 'View only: drag to move around, Ctrl or Cmd + scroll to zoom.' : 'Pick a tool and draw. Scroll to move around, Ctrl or Cmd + scroll to zoom. Everyone on this board sees changes live.'));
        const off = FB.subscribe((k, info) => {
            if (!wrap.isConnected) { if (wrap._s) off(); return; } wrap._s = true;
            if (k === 'shape' && (!info || info === pid)) redrawSoon(); else if (k === 'restore') redraw();
        });
        const ro2 = typeof ResizeObserver !== 'undefined' ? new ResizeObserver(() => { if (wrap.isConnected) { applyView(); redraw(); } }) : null; if (ro2) ro2.observe(svg);
        setTimeout(() => { applyView(); redraw(); setTool('select'); if (!shapes().length) st.view = Object.assign(st.view, {}); }, 0);
        return wrap;
    };
})(typeof window !== 'undefined' ? window : globalThis);
