/* Flowbin work management screens (Unlicense / CC0): Spaces, Everything, My work, Dashboards, Goals, Sprints, Time and Workload,
   plus the task extras in the row window (timer, subtasks, dependencies) and the time tracker pill in the sidebar. Data lives in clickup.js. */
(function (root) {
    'use strict';
    const FB = root.Flowbin; const UI = FB.ui; const h = UI.h, ico = UI.ico; const CU = FB.clickup;
    const lc = (s) => String(s || '').toLowerCase();
    const HEX = { red: '#f87171', orange: '#ff8a1f', blue: '#60a5fa', gray: '#8c8c8c', green: '#6fd42f', purple: '#a78bfa', yellow: '#facc15', pink: '#f472b6', cyan: '#22d3ee' };
    const bun = (text, sub) => h('div', { class: 'empty' }, h('img', { class: 'bunmark', src: 'brand/assets/bun-orange.svg', width: 84, height: 69, alt: 'Bun' }), h('p', { text }), sub ? h('p', { class: 'muted', text: sub }) : null);
    const head = (title, sub, actions) => h('div', { class: 'scrhead' }, h('div', {}, h('h1', { text: title }), sub ? h('p', { class: 'muted', text: sub }) : null), h('div', { class: 'row gap wrap' }, actions || []));
    const av = (name) => h('span', { class: 'av cuav', title: name || 'Unassigned', text: name ? String(name)[0].toUpperCase() : '?' });
    const colorOf = (db, pname, v) => { const p = FB.propBy(db, pname); const o = p && p.options && p.options.find((x) => lc(x.name) === lc(v)); return o ? o.color : 'gray'; };
    const dueChip = (d) => { if (!d) return null; const t = FB.today(); const cls = d < t ? ' late' : d === t ? ' today' : ''; return h('span', { class: 'cudue' + cls }, ico('calendar-days'), new Date(d + 'T12:00:00').toLocaleDateString(undefined, { month: 'short', day: 'numeric' })); };
    const priChip = (db, v) => v ? h('span', { class: 'chip cupri c-' + colorOf(db, 'Priority', v) }, ico('flag'), v) : null;
    const open = (db, r) => (UI.peekRow ? UI.peekRow(db, r.id) : UI.go('#/p/' + db.id));
    const toggleDone = (db, r) => { const st = CU.statusProp(db); if (!st) return; const done = CU.isDone(db, r); const reopen = (st.options.find((o) => !/^(done|complete|completed|closed)$/i.test(o.name)) || st.options[0]).name; FB.updateRow(db.id, r.id, { Status: done ? reopen : (st.options.find((o) => /^done$/i.test(o.name)) || st.options[st.options.length - 1]).name }); };
    const listChip = (db) => h('a', { class: 'culist', href: '#/p/' + db.id, onclick: (e) => e.stopPropagation() }, ico('list-checks'), db.title);
    const live = (el, kinds, fn) => { const off = FB.subscribe((k) => { if (!el.isConnected) { off(); return; } if (kinds.includes(k)) { clearTimeout(el._t); el._t = setTimeout(() => { if (el.isConnected) fn(); }, 80); } }); };
    const ROWK = ['db-rows', 'db-edit', 'page-new', 'page-edit', 'page-trash', 'restore', 'settings', 'remote-page'];

    // a line for one task, used by Everything, My work, dashboards and sprints
    function taskLine(t, o) {
        o = o || {}; const { db, r } = t; const done = CU.isDone(db, r); const run = CU.timer() && CU.timer().row === r.id;
        const est = Number(CU.cell(db, 'Estimate', r)) || 0, trk = Number(CU.cell(db, 'Tracked', r)) || 0; const subs = (CU.cell(db, 'Subtasks', r) || []).length;
        const blockers = (CU.cell(db, 'Blocked by', r) || []).map((id) => db.rows.find((x) => x.id === id)).filter((x) => x && !CU.isDone(db, x)).length;
        return h('div', { class: 'cutask' + (done ? ' done' : ''), onclick: (e) => { if (!e.target.closest('button,a')) open(db, r); } },
            h('button', { class: 'lcheck' + (done ? ' on' : ''), role: 'checkbox', 'aria-checked': String(done), 'aria-label': 'Mark as done', onclick: () => toggleDone(db, r) }, ico('check')),
            h('span', { class: 'cut' }, FB.rowTitle(db, r) || 'Untitled'),
            blockers ? h('span', { class: 'chip c-red', title: 'Waiting for another task' }, ico('lock'), 'Blocked') : null,
            subs ? h('span', { class: 'chip c-gray', title: 'Subtasks' }, ico('list'), String(subs)) : null,
            o.noList ? null : listChip(db), priChip(db, CU.cell(db, 'Priority', r)), dueChip(CU.cell(db, 'Due', r)),
            est || trk ? h('span', { class: 'cuhrs', title: 'Tracked / estimate' }, ico('clock'), (trk ? trk : 0) + (est ? ' / ' + est : '') + ' h') : null,
            av(CU.cell(db, 'Assignee', r)),
            h('button', { class: 'ibtn cutimer' + (run ? ' on' : ''), title: run ? 'Stop the timer' : 'Start the timer', 'aria-label': 'Timer', onclick: () => { if (run) { CU.stop(); } else CU.start(db.id, r.id); FB.changed('settings'); } }, ico(run ? 'pause' : 'play')));
    }

    // ---------- task picker ----------
    UI.pickTask = (title, cb) => {
        const inp = h('input', { class: 'inp', placeholder: 'Find a task...', 'aria-label': 'Find a task' }); const box = h('div', { class: 'pickbox' });
        let m; const draw = () => { box.textContent = ''; const q = lc(inp.value); const l = CU.allTasks().filter((t) => !CU.isDone(t.db, t.r) && (!q || lc(FB.rowTitle(t.db, t.r)).includes(q))).slice(0, 40); if (!l.length) box.append(h('p', { class: 'muted', text: 'No open tasks match.' })); l.forEach((t) => box.append(h('button', { class: 'mitem', onclick: () => { m.close(); cb(t); } }, ico('list-checks'), h('span', { text: FB.rowTitle(t.db, t.r) }), h('small', { text: t.db.title })))); };
        inp.addEventListener('input', draw); m = UI.modal(title, h('div', {}, inp, box)); draw();
    };

    // ---------- Spaces ----------
    function spacesView() {
        const el = h('div', { class: 'screen spaces' });
        const draw = () => {
            el.textContent = ''; const sp = CU.spaces();
            el.append(head('Spaces', 'Spaces hold folders and lists of tasks, like teams or areas of your life.', [h('button', { class: 'btn pri', onclick: newSpace }, ico('plus'), 'New space')]));
            if (!sp.length) el.append(bun('No spaces yet.', 'Make one from a template: Software team, Marketing, Personal or blank.'));
            el.append(h('div', { class: 'spgrid' }, sp.map((s) => {
                const lists = CU.listsIn(s.id); const folders = FB.children(s.id).filter((c) => c.folder); const openN = lists.reduce((n, db) => n + db.rows.filter((r) => !CU.isDone(db, r)).length, 0);
                const hex = CU.SPACE_HEX[(s.space || {}).color] || HEX.green;
                return h('article', { class: 'spcard', style: '--sp:' + hex },
                    h('a', { class: 'sphead', href: '#/p/' + s.id }, h('span', { class: 'sptile' }, UI.pageIcon ? UI.pageIcon(s) : ico('folder')), h('b', { text: s.title })),
                    h('p', { class: 'muted sm', text: folders.length + (folders.length === 1 ? ' folder' : ' folders') + ' · ' + lists.length + (lists.length === 1 ? ' list' : ' lists') + ' · ' + openN + ' open tasks' }),
                    h('div', { class: 'splists' }, folders.map((f) => h('div', { class: 'spfold' }, h('small', { text: f.title }), FB.children(f.id).filter((c) => c.kind === 'tasks').map((l) => h('a', { class: 'spl', href: '#/p/' + l.id }, ico('list-checks'), l.title)))), FB.children(s.id).filter((c) => c.kind === 'tasks').map((l) => h('a', { class: 'spl', href: '#/p/' + l.id }, ico('list-checks'), l.title))),
                    h('div', { class: 'row gap' }, h('button', { class: 'btn sm', onclick: async () => { const n = await UI.ask('New list', 'List name', 'New list', 'Create'); if (n && n.trim()) { const l = CU.createList(n.trim(), s.id, []); UI.go('#/p/' + l.id); } } }, ico('plus'), 'List'), h('button', { class: 'btn sm', onclick: async () => { const n = await UI.ask('New folder', 'Folder name', 'New folder', 'Create'); if (n && n.trim()) { const f = FB.createPage({ title: n.trim(), icon: 'folder', parent: s.id, body: '' }); f.folder = true; FB.changed('page-edit', f.id); } } }, ico('folder'), 'Folder')));
            })));
            const loose = CU.lists().filter((db) => !FB.pathOf(db.id).some((p) => p.space));
            if (loose.length) el.append(h('h3', { class: 'cuh3', text: 'Lists outside a space' }), h('div', { class: 'splists loose' }, loose.map((l) => h('a', { class: 'spl', href: '#/p/' + l.id }, ico('list-checks'), l.title))));
        };
        const newSpace = () => {
            const name = h('input', { class: 'inp', placeholder: 'Space name', value: '', 'aria-label': 'Space name' }); let color = 'green'; let tmpl = 'Software team';
            const sw = h('div', { class: 'swrow' }, CU.SPACE_COLORS.map((c) => h('button', { class: 'sw' + (c === color ? ' on' : ''), style: 'background:' + CU.SPACE_HEX[c], title: c, 'aria-label': c, onclick: (e) => { color = c; sw.querySelectorAll('.sw').forEach((x) => x.classList.toggle('on', x === e.currentTarget)); } })));
            const ts = h('div', { class: 'tmpl' }, Object.keys(CU.SPACE_TEMPLATES).map((k) => h('button', { class: 'tplb' + (k === tmpl ? ' on' : ''), onclick: (e) => { tmpl = k; ts.querySelectorAll('.tplb').forEach((x) => x.classList.toggle('on', x === e.currentTarget)); } }, ico(CU.SPACE_TEMPLATES[k].icon), k)));
            UI.modal('New space', h('div', { class: 'form' }, name, h('label', { class: 'muted sm', text: 'Color' }), sw, h('label', { class: 'muted sm', text: 'Start from' }), ts), { footer: (close) => [h('button', { class: 'btn', onclick: close }, 'Cancel'), h('button', { class: 'btn pri', onclick: () => { const r = CU.createSpace(name.value.trim() || tmpl, color, tmpl); close(); UI.toast('Made the space ' + r.space.title + '!'); UI.go('#/spaces'); } }, 'Create space')] });
        };
        draw(); live(el, ROWK, draw); return el;
    }

    // ---------- Everything / My work ----------
    const ev = { q: '', who: 'all', pri: 'all', st: 'open', list: 'all', group: 'list' };
    function everythingView(mine) {
        const el = h('div', { class: 'screen everything' }); if (mine) ev.who = 'me';
        const bar = h('div', { class: 'cubar' }), out = h('div', { class: 'cuout' });
        const sel = (label, key, opts) => h('select', { class: 'sel sm', 'aria-label': label, onchange: (e) => { ev[key] = e.target.value; draw(); } }, opts.map(([v, t]) => h('option', { value: v, selected: ev[key] === v, text: t })));
        const draw = () => {
            const all = CU.allTasks(); const who = [...new Set(all.map((t) => CU.cell(t.db, 'Assignee', t.r)).filter(Boolean))];
            bar.textContent = '';
            bar.append(h('input', { class: 'inp sm', placeholder: 'Search tasks...', value: ev.q, 'aria-label': 'Search tasks', oninput: (e) => { ev.q = e.target.value; list(); } }),
                sel('Assignee', 'who', [['all', 'Everyone'], ['me', 'Me'], ['none', 'Unassigned']].concat(who.map((w) => [w, w]))), sel('Priority', 'pri', [['all', 'Any priority']].concat(CU.PRIORITIES.map(([n]) => [n, n]))), sel('Status', 'st', [['open', 'Open'], ['done', 'Done'], ['all', 'All']]), sel('List', 'list', [['all', 'All lists']].concat(CU.lists().map((d) => [d.id, d.title]))), sel('Group by', 'group', [['list', 'Group: list'], ['status', 'Group: status'], ['assignee', 'Group: assignee'], ['priority', 'Group: priority'], ['due', 'Group: due date'], ['none', 'No grouping']]));
            list();
        };
        const keyOf = (t) => { const { db, r } = t; switch (ev.group) { case 'list': return db.title; case 'status': return CU.cell(db, 'Status', r) || 'No status'; case 'assignee': return CU.cell(db, 'Assignee', r) || 'Unassigned'; case 'priority': return CU.cell(db, 'Priority', r) || 'No priority'; case 'due': { const d = CU.cell(db, 'Due', r); if (!d) return 'No date'; const t0 = FB.today(); return d < t0 ? 'Overdue' : d === t0 ? 'Today' : d <= FB.parseDate('+7d') ? 'Next 7 days' : 'Later'; } default: return ''; } };
        const list = () => {
            out.textContent = ''; const me = lc(CU.me());
            let l = CU.allTasks().filter((t) => {
                const done = CU.isDone(t.db, t.r); if (ev.st === 'open' && done) return false; if (ev.st === 'done' && !done) return false; if (ev.list !== 'all' && t.db.id !== ev.list) return false;
                const a = CU.cell(t.db, 'Assignee', t.r) || ''; if (ev.who === 'me' && lc(a) !== me && lc(a) !== 'me' && !(UI.myTeamNames ? UI.myTeamNames() : []).includes(lc(a))) return false; if (ev.who === 'none' && a) return false; if (!['all', 'me', 'none'].includes(ev.who) && a !== ev.who) return false;
                if (ev.pri !== 'all' && CU.cell(t.db, 'Priority', t.r) !== ev.pri) return false; if (ev.q && !lc(FB.rowTitle(t.db, t.r)).includes(lc(ev.q))) return false; return true;
            });
            const rank = (t) => { const p = CU.cell(t.db, 'Priority', t.r); const i = CU.PRIORITIES.findIndex(([n]) => n === p); return i < 0 ? 9 : i; };
            l.sort((a, b) => (CU.cell(a.db, 'Due', a.r) || '9999').localeCompare(CU.cell(b.db, 'Due', b.r) || '9999') || rank(a) - rank(b));
            if (!l.length) { out.append(bun(mine ? 'Nothing assigned to you.' : 'No tasks match.', 'Assign tasks to ' + CU.me() + ' or change the filters.')); return; }
            const groups = new Map(); l.forEach((t) => { const k = keyOf(t); if (!groups.has(k)) groups.set(k, []); groups.get(k).push(t); });
            out.append(h('p', { class: 'muted sm', text: l.length + (l.length === 1 ? ' task' : ' tasks') }));
            [...groups.entries()].forEach(([k, ts]) => out.append(h('section', { class: 'card cugroup' }, k ? h('h3', {}, k, h('small', { text: ' ' + ts.length })) : null, ts.slice(0, 200).map((t) => taskLine(t, { noList: ev.group === 'list' })))));
        };
        el.append(head(mine ? 'My work' : 'Everything', mine ? 'Tasks assigned to you across every list.' : 'Every task from every list in one place.', [h('button', { class: 'btn', onclick: () => UI.go(mine ? '#/everything' : '#/mywork') }, ico(mine ? 'layout-grid' : 'user'), mine ? 'See everything' : 'My work')]), bar, out);
        draw(); live(el, ROWK, list); return el;
    }

    // ---------- Dashboards ----------
    let dashId = null;
    function matchFilter(t, f) { const d = CU.cell(t.db, 'Due', t.r); const done = CU.isDone(t.db, t.r); const t0 = FB.today(); switch (f) { case 'open': return !done; case 'done': return done; case 'overdue': return !done && d && d < t0; case 'week': return !done && d && d >= t0 && d <= FB.parseDate('+7d'); case 'today': return !done && d && d <= t0; case 'nodate': return !done && !d; default: return true; } }
    function widgetTasks(w) { let l = CU.allTasks(); if (w.list && w.list !== 'all') l = l.filter((t) => t.db.id === w.list); return w.filter ? l.filter((t) => matchFilter(t, w.filter)) : l; }
    function groupCount(l, by) { const m = new Map(); l.forEach((t) => { let k = by === 'List' ? t.db.title : CU.cell(t.db, by, t.r); if (Array.isArray(k)) k = k[0]; k = k || 'None'; m.set(k, (m.get(k) || 0) + 1); }); return [...m.entries()].sort((a, b) => b[1] - a[1]); }
    const PAL = ['#6fd42f', '#ff8a1f', '#22d3ee', '#a78bfa', '#f472b6', '#facc15', '#60a5fa', '#f87171', '#8c8c8c'];
    function widgetBody(w) {
        const l = widgetTasks(w);
        if (w.type === 'count') { const n = w.sum ? l.reduce((s, t) => s + (Number(CU.cell(t.db, w.sum, t.r)) || 0), 0) : l.length; return h('div', { class: 'wnum' }, h('b', { text: String(Math.round(n * 100) / 100) }), h('small', { text: w.sum ? w.sum : l.length === 1 ? 'task' : 'tasks' })); }
        if (w.type === 'bar') { const g = groupCount(l, w.by || 'Status'); const max = Math.max(1, ...g.map((x) => x[1])); return g.length ? h('div', { class: 'wbars' }, g.slice(0, 10).map(([k, n], i) => h('div', { class: 'wbar' }, h('span', { class: 'wl', text: k }), h('span', { class: 'wt' }, h('i', { style: 'width:' + Math.round(n / max * 100) + '%;background:' + PAL[i % PAL.length] })), h('span', { class: 'wn', text: String(n) })))) : h('p', { class: 'muted sm', text: 'No tasks yet.' }); }
        if (w.type === 'donut') { const g = groupCount(l, w.by || 'Priority'); const tot = g.reduce((s, x) => s + x[1], 0) || 1; let acc = 0; const stops = g.map(([, n], i) => { const a = acc / tot * 360; acc += n; return PAL[i % PAL.length] + ' ' + a + 'deg ' + (acc / tot * 360) + 'deg'; }).join(','); return h('div', { class: 'wdonut' }, h('div', { class: 'ring', style: 'background:conic-gradient(' + (g.length ? stops : '#262626 0 360deg') + ')' }, h('span', { text: String(tot) })), h('ul', {}, g.slice(0, 8).map(([k, n], i) => h('li', {}, h('i', { style: 'background:' + PAL[i % PAL.length] }), k, h('small', { text: ' ' + n }))))); }
        if (w.type === 'list') { const s = l.slice().sort((a, b) => (CU.cell(a.db, 'Due', a.r) || '9').localeCompare(CU.cell(b.db, 'Due', b.r) || '9')).slice(0, 8); return s.length ? h('div', {}, s.map((t) => taskLine(t, { noList: true }))) : h('p', { class: 'muted sm', text: 'Nothing here. Nice!' }); }
        if (w.type === 'progress') { const all = widgetTasks(Object.assign({}, w, { filter: '' })); const done = all.filter((t) => CU.isDone(t.db, t.r)).length; const pct = all.length ? Math.round(done / all.length * 100) : 0; return h('div', { class: 'wprog' }, h('b', { text: pct + '%' }), h('div', { class: 'gbar' }, h('i', { style: 'width:' + pct + '%' })), h('small', { text: done + ' of ' + all.length + ' done' })); }
        if (w.type === 'time') { const days = []; for (let i = 6; i >= 0; i--) { const d = new Date(); d.setDate(d.getDate() - i); days.push(FB.iso(d)); } const by = new Map(days.map((d) => [d, 0])); CU.log().forEach((e) => { const d = FB.iso(new Date(e.start)); if (by.has(d)) by.set(d, by.get(d) + e.ms); }); const mx = Math.max(3600000, ...by.values()); const tot = [...by.values()].reduce((s, x) => s + x, 0); return h('div', {}, h('div', { class: 'wcols' }, days.map((d) => h('div', { class: 'wc', title: CU.hours(by.get(d)) + ' h' }, h('i', { style: 'height:' + Math.round(by.get(d) / mx * 100) + '%' }), h('small', { text: new Date(d + 'T12:00:00').toLocaleDateString(undefined, { weekday: 'short' }).slice(0, 2) })))), h('p', { class: 'muted sm', text: CU.hours(tot) + ' hours tracked in the last 7 days' })); }
        if (w.type === 'workload') { const g = new Map(); l.filter((t) => !CU.isDone(t.db, t.r)).forEach((t) => { const a = CU.cell(t.db, 'Assignee', t.r) || 'Unassigned'; g.set(a, (g.get(a) || 0) + (Number(CU.cell(t.db, 'Estimate', t.r)) || 0)); }); const mx = Math.max(1, ...g.values()); return g.size ? h('div', { class: 'wbars' }, [...g.entries()].map(([k, n], i) => h('div', { class: 'wbar' }, h('span', { class: 'wl', text: k }), h('span', { class: 'wt' }, h('i', { style: 'width:' + Math.round(n / mx * 100) + '%;background:' + PAL[i % PAL.length] })), h('span', { class: 'wn', text: n + ' h' })))) : h('p', { class: 'muted sm', text: 'Add estimates to see the workload.' }); }
        return h('p', { class: 'muted', text: 'Unknown widget' });
    }
    function widgetDialog(d, w, done) {
        const isNew = !w; w = w ? Object.assign({}, w) : { id: FB.uid('w'), type: 'count', title: 'New widget', filter: 'open', by: 'Status' };
        const f = (label, node) => h('label', { class: 'frow' }, h('span', { text: label }), node);
        const sel = (key, opts) => h('select', { class: 'sel', onchange: (e) => { w[key] = e.target.value; } }, opts.map(([v, t]) => h('option', { value: v, selected: w[key] === v, text: t })));
        const title = h('input', { class: 'inp', value: w.title, 'aria-label': 'Title', oninput: (e) => { w.title = e.target.value; } });
        UI.modal(isNew ? 'Add a widget' : 'Edit the widget', h('div', { class: 'form' }, f('Title', title),
            f('Type', sel('type', [['count', 'Number'], ['bar', 'Bar chart'], ['donut', 'Donut chart'], ['list', 'Task list'], ['progress', 'Progress'], ['workload', 'Workload (hours per person)'], ['time', 'Time tracked']])),
            f('Show', sel('filter', [['', 'All tasks'], ['open', 'Open'], ['overdue', 'Overdue'], ['today', 'Due today or earlier'], ['week', 'Due in 7 days'], ['nodate', 'No due date'], ['done', 'Done']])),
            f('Group by (charts)', sel('by', [['Status', 'Status'], ['Priority', 'Priority'], ['Assignee', 'Assignee'], ['Sprint', 'Sprint'], ['List', 'List'], ['Tags', 'Tag']])),
            f('Add up (numbers)', sel('sum', [['', 'Count tasks'], ['Estimate', 'Estimate hours'], ['Points', 'Story points'], ['Tracked', 'Tracked hours']])),
            f('List', sel('list', [['all', 'All lists']].concat(CU.lists().map((x) => [x.id, x.title])))),
            f('Wide', h('input', { type: 'checkbox', checked: !!w.wide, onchange: (e) => { w.wide = e.target.checked; } }))),
        { footer: (close) => [h('button', { class: 'btn', onclick: close }, 'Cancel'), h('button', { class: 'btn pri', onclick: () => { done(w); close(); } }, isNew ? 'Add widget' : 'Save')] });
    }
    function dashView() {
        const el = h('div', { class: 'screen dash' });
        const draw = () => {
            el.textContent = ''; const all = CU.dashboards(); let d = all.find((x) => x.id === dashId) || all[0]; dashId = d.id; const save = () => { CU.saveDash(all); };
            el.append(head('Dashboards', 'Charts and numbers for your tasks, time and people.', [h('button', { class: 'btn', onclick: async () => { const n = await UI.ask('New dashboard', 'Name', 'Team dashboard', 'Create'); if (n && n.trim()) { const nd = { id: FB.uid('d'), name: n.trim(), widgets: [] }; all.push(nd); dashId = nd.id; save(); } } }, ico('plus'), 'New dashboard'), h('button', { class: 'btn pri', onclick: () => widgetDialog(d, null, (w) => { d.widgets.push(w); save(); }) }, ico('plus'), 'Add widget')]));
            el.append(h('div', { class: 'vtabs' }, all.map((x) => h('button', { class: 'vtab' + (x.id === d.id ? ' on' : ''), onclick: () => { dashId = x.id; draw(); } }, x.name)), h('button', { class: 'ibtn', title: 'Rename or delete this dashboard', 'aria-label': 'Dashboard options', onclick: (e) => UI.menu(e.currentTarget, [{ label: 'Rename', icon: 'pencil', onclick: async () => { const n = await UI.ask('Rename dashboard', 'Name', d.name); if (n && n.trim()) { d.name = n.trim(); save(); } } }, { label: 'Delete', icon: 'trash', danger: true, disabled: all.length < 2, onclick: () => { const i = all.indexOf(d); all.splice(i, 1); dashId = null; save(); } }]) }, ico('ellipsis'))));
            if (!d.widgets.length) { el.append(bun('This dashboard is empty.', 'Add a widget to start.')); return; }
            el.append(h('div', { class: 'wgrid' }, d.widgets.map((w, i) => h('section', { class: 'card widget' + (w.wide ? ' wide' : '') + ' w-' + w.type }, h('div', { class: 'wh' }, h('b', { text: w.title }), h('span', { class: 'grow' }), h('button', { class: 'ibtn', title: 'Widget options', 'aria-label': 'Widget options', onclick: (e) => UI.menu(e.currentTarget, [{ label: 'Edit', icon: 'pencil', onclick: () => widgetDialog(d, w, (nw) => { d.widgets[i] = nw; save(); }) }, { label: 'Move earlier', icon: 'arrow-left', disabled: i === 0, onclick: () => { d.widgets.splice(i - 1, 0, d.widgets.splice(i, 1)[0]); save(); } }, { label: 'Move later', icon: 'arrow-right', disabled: i === d.widgets.length - 1, onclick: () => { d.widgets.splice(i + 1, 0, d.widgets.splice(i, 1)[0]); save(); } }, { label: 'Remove', icon: 'trash', danger: true, onclick: () => { d.widgets.splice(i, 1); save(); } }]) }, ico('ellipsis'))), widgetBody(w)))));
        };
        draw(); live(el, ROWK, draw); return el;
    }

    // ---------- Goals ----------
    function goalDialog(g, done) {
        const isNew = !g; g = g ? Object.assign({}, g) : { id: FB.uid('g'), name: '', kind: 'number', target: 100, current: 0, unit: '', due: '', color: 'green', list: (CU.lists()[0] || {}).id };
        const inp = (key, type, ph) => h('input', { class: 'inp', type: type || 'text', placeholder: ph || '', value: g[key] == null ? '' : g[key], oninput: (e) => { g[key] = type === 'number' ? Number(e.target.value) : e.target.value; } });
        const kind = h('select', { class: 'sel', onchange: (e) => { g.kind = e.target.value; ex.style.display = g.kind === 'tasks' ? 'none' : ''; lst.style.display = g.kind === 'tasks' ? '' : 'none'; } }, [['number', 'A number to reach'], ['tasks', 'Finish all tasks in a list']].map(([v, t]) => h('option', { value: v, selected: g.kind === v, text: t })));
        const ex = h('div', { class: 'form' }, h('label', { class: 'frow' }, h('span', { text: 'Target' }), inp('target', 'number')), h('label', { class: 'frow' }, h('span', { text: 'Now' }), inp('current', 'number')), h('label', { class: 'frow' }, h('span', { text: 'Unit' }), inp('unit', 'text', 'for example $, sales, km')));
        const lst = h('label', { class: 'frow', style: g.kind === 'tasks' ? '' : 'display:none' }, h('span', { text: 'List' }), h('select', { class: 'sel', onchange: (e) => { g.list = e.target.value; } }, CU.lists().map((d) => h('option', { value: d.id, selected: g.list === d.id, text: d.title }))));
        ex.style.display = g.kind === 'tasks' ? 'none' : '';
        UI.modal(isNew ? 'New goal' : 'Edit the goal', h('div', { class: 'form' }, h('label', { class: 'frow' }, h('span', { text: 'Goal' }), inp('name', 'text', 'Reach 100 customers')), h('label', { class: 'frow' }, h('span', { text: 'Type' }), kind), ex, lst, h('label', { class: 'frow' }, h('span', { text: 'Due date' }), inp('due', 'date'))),
            { footer: (close) => [h('button', { class: 'btn', onclick: close }, 'Cancel'), h('button', { class: 'btn pri', onclick: () => { if (!String(g.name).trim()) return UI.toast('Give the goal a name.', { bad: true }); done(g); close(); } }, isNew ? 'Create goal' : 'Save')] });
    }
    function goalsView() {
        const el = h('div', { class: 'screen goals' });
        const draw = () => {
            el.textContent = ''; const all = CU.goals().slice(); const save = () => CU.saveGoals(all);
            el.append(head('Goals', 'Set targets and watch the progress.', [h('button', { class: 'btn pri', onclick: () => goalDialog(null, (g) => { all.push(g); save(); }) }, ico('plus'), 'New goal')]));
            if (!all.length) { el.append(bun('No goals yet.', 'Try: finish the launch list, or reach 100 customers.')); return; }
            el.append(h('div', { class: 'ggrid' }, all.map((g, i) => { const p = CU.goalProgress(g); const days = g.due ? Math.ceil((new Date(g.due + 'T12:00:00') - new Date(FB.today() + 'T12:00:00')) / 86400000) : null; return h('article', { class: 'card goal' + (p.pct >= 100 ? ' met' : '') },
                h('div', { class: 'wh' }, ico(g.kind === 'tasks' ? 'list-checks' : 'target'), h('b', { text: g.name }), h('span', { class: 'grow' }), h('button', { class: 'ibtn', 'aria-label': 'Goal options', onclick: (e) => UI.menu(e.currentTarget, [{ label: 'Edit', icon: 'pencil', onclick: () => goalDialog(g, (ng) => { all[i] = ng; save(); }) }, { label: 'Delete', icon: 'trash', danger: true, onclick: () => { all.splice(i, 1); save(); } }]) }, ico('ellipsis'))),
                h('div', { class: 'gpct' }, h('b', { text: p.pct + '%' }), h('small', { text: g.kind === 'tasks' ? p.cur + ' of ' + p.target + ' tasks' : p.cur + ' of ' + p.target + (g.unit ? ' ' + g.unit : '') })), h('div', { class: 'gbar' }, h('i', { style: 'width:' + p.pct + '%' })),
                h('div', { class: 'row gap' }, g.kind === 'number' ? [h('button', { class: 'btn sm', onclick: () => { g.current = (Number(g.current) || 0) - 1; all[i] = g; save(); } }, '-1'), h('button', { class: 'btn sm', onclick: () => { g.current = (Number(g.current) || 0) + 1; all[i] = g; save(); } }, '+1'), h('button', { class: 'btn sm', onclick: async () => { const v = await UI.ask('Update the goal', 'New value', String(g.current || 0), 'Save'); if (v != null && v !== '' && !isNaN(Number(v))) { g.current = Number(v); all[i] = g; save(); } } }, 'Set...')] : h('a', { class: 'btn sm', href: '#/p/' + g.list }, 'Open the list'), h('span', { class: 'grow' }), days != null ? h('small', { class: 'muted', text: p.pct >= 100 ? 'Reached!' : days < 0 ? Math.abs(days) + ' days late' : days + ' days left' }) : null)); })));
        };
        draw(); live(el, ROWK, draw); return el;
    }

    // ---------- Sprints ----------
    let spSel = null;
    function sprintsView() {
        const el = h('div', { class: 'screen sprints' });
        const draw = () => {
            el.textContent = ''; const sprints = CU.sprints(); const cur = sprints.find((s) => s.id === spSel) || CU.activeSprint(); if (cur) spSel = cur.id;
            el.append(head('Sprints', 'Plan work in time boxes, track story points and watch the burndown.', [h('button', { class: 'btn pri', onclick: async () => { const n = await UI.ask('New sprint', 'Name', 'Sprint ' + (sprints.length + 1), 'Create'); if (n && n.trim()) { const last = sprints[sprints.length - 1]; const sp = CU.addSprint({ name: n.trim(), start: last ? FB.iso(new Date(new Date(last.end + 'T12:00:00').getTime() + 86400000)) : FB.today() }); spSel = sp.id; FB.changed('settings'); } } }, ico('plus'), 'New sprint')]));
            if (!sprints.length) { el.append(bun('No sprints yet.', 'Create one, then give tasks a Sprint and Points.')); return; }
            el.append(h('div', { class: 'vtabs' }, sprints.slice().reverse().map((s) => h('button', { class: 'vtab' + (s.id === cur.id ? ' on' : ''), onclick: () => { spSel = s.id; draw(); } }, s.name))));
            const tasks = CU.sprintTasks(cur.name); const pts = tasks.reduce((s, t) => s + CU.points(t), 0); const donePts = tasks.filter((t) => CU.isDone(t.db, t.r)).reduce((s, t) => s + CU.points(t), 0);
            const t0 = FB.today(); const left = Math.max(0, Math.ceil((new Date(cur.end + 'T12:00:00') - new Date(t0 + 'T12:00:00')) / 86400000));
            el.append(h('div', { class: 'sphead2 card' }, h('div', {}, h('h2', { text: cur.name }), h('p', { class: 'muted', text: cur.start + ' to ' + cur.end + (t0 <= cur.end ? ' · ' + left + ' days left' : ' · finished') + (cur.goal ? ' · ' + cur.goal : '') })), h('div', { class: 'spstats' }, h('div', {}, h('b', { text: String(tasks.length) }), h('small', { text: 'tasks' })), h('div', {}, h('b', { text: donePts + ' / ' + pts }), h('small', { text: 'points done' })), h('div', {}, h('b', { text: pts ? Math.round(donePts / pts * 100) + '%' : '0%' }), h('small', { text: 'complete' }))),
                h('div', { class: 'row gap' }, h('button', { class: 'btn sm', onclick: () => addToSprint(cur) }, ico('plus'), 'Add tasks'), h('button', { class: 'btn sm', onclick: async () => { const g = await UI.ask('Sprint goal', 'Goal', cur.goal || ''); if (g != null) { const l = sprints.slice(); l.find((x) => x.id === cur.id).goal = g; CU.saveSprints(l); } } }, ico('target'), 'Goal'), h('button', { class: 'btn sm', onclick: () => finishSprint(cur) }, ico('check'), 'Finish sprint'))));
            el.append(burndown(cur, tasks, pts));
            const sts = ['To do', 'In progress', 'Review', 'Done']; const names = []; CU.lists().forEach((db) => { const sp = CU.statusProp(db); if (sp) sp.options.forEach((o) => { if (!names.some((n) => lc(n) === lc(o.name))) names.push(o.name); }); }); if (!names.length) names.push(...sts);
            el.append(h('div', { class: 'spboard' }, names.map((n) => { const col = tasks.filter((t) => lc(CU.cell(t.db, 'Status', t.r)) === lc(n)); return h('div', { class: 'bcol' }, h('h4', {}, n, h('small', { text: ' ' + col.length + ' · ' + col.reduce((s, t) => s + CU.points(t), 0) + ' pts' })), col.map((t) => taskLine(t))); })));
            const prev = sprints.filter((s) => s.id !== cur.id && s.end < t0).slice(-6); if (prev.length) { const vals = prev.map((s) => [s.name, CU.sprintTasks(s.name).filter((t) => CU.isDone(t.db, t.r)).reduce((a, t) => a + CU.points(t), 0)]); const mx = Math.max(1, ...vals.map((v) => v[1])); el.append(h('section', { class: 'card' }, h('h3', { text: 'Velocity' }), h('div', { class: 'wcols vel' }, vals.map(([n, v]) => h('div', { class: 'wc', title: v + ' points' }, h('b', { text: String(v) }), h('i', { style: 'height:' + Math.round(v / mx * 100) + '%' }), h('small', { text: n.slice(0, 10) })))))); }
        };
        function burndown(sp, tasks, total) {
            const days = []; const s = new Date(sp.start + 'T12:00:00'), e = new Date(sp.end + 'T12:00:00'); for (let d = new Date(s); d <= e && days.length < 60; d.setDate(d.getDate() + 1)) days.push(FB.iso(d));
            const W = 640, H = 200, P = 30; const n = Math.max(1, days.length - 1); const mx = Math.max(1, total); const X = (i) => P + (W - P * 2) * i / n, Y = (v) => H - P - (H - P * 2) * v / mx; const t0 = FB.today();
            const closed = (d) => tasks.filter((t) => { const c = CU.cell(t.db, 'Closed', t.r); return c && c <= d; }).reduce((a, t) => a + CU.points(t), 0);
            let actual = days.map((d, i) => d <= t0 ? [X(i), Y(total - closed(d))] : null).filter(Boolean); if (actual.length === 1) actual = [[X(0), Y(total)], actual[0]]; const ideal = days.map((d, i) => [X(i), Y(total * (1 - i / n))]);
            const ns = 'http://www.w3.org/2000/svg'; const svg = document.createElementNS(ns, 'svg'); svg.setAttribute('viewBox', '0 0 ' + W + ' ' + H); svg.setAttribute('class', 'burn'); svg.setAttribute('role', 'img'); svg.setAttribute('aria-label', 'Burndown chart');
            const line = (pts, cls) => { const p = document.createElementNS(ns, 'polyline'); p.setAttribute('points', pts.map((x) => x.join(',')).join(' ')); p.setAttribute('class', cls); p.setAttribute('fill', 'none'); svg.append(p); };
            line(ideal, 'ideal'); if (actual.length) line(actual, 'actual'); const t = document.createElementNS(ns, 'text'); t.setAttribute('x', P); t.setAttribute('y', 16); t.setAttribute('class', 'lbl'); t.textContent = total + ' points at the start'; svg.append(t);
            return h('section', { class: 'card' }, h('h3', { text: 'Burndown' }), total ? svg : h('p', { class: 'muted sm', text: 'Give tasks Points to draw the burndown.' }), h('p', { class: 'muted sm' }, h('span', { class: 'lgd ideal' }), 'Ideal  ', h('span', { class: 'lgd actual' }), 'Actual'));
        }
        function addToSprint(sp) {
            const l = CU.allTasks().filter((t) => !CU.isDone(t.db, t.r) && !CU.cell(t.db, 'Sprint', t.r)); const picked = new Set();
            const body = h('div', { class: 'pickbox' }, l.length ? l.slice(0, 80).map((t) => h('label', { class: 'mitem' }, h('input', { type: 'checkbox', onchange: (e) => { e.target.checked ? picked.add(t.r.id) : picked.delete(t.r.id); } }), h('span', { text: FB.rowTitle(t.db, t.r) }), h('small', { text: t.db.title }))) : h('p', { class: 'muted', text: 'Every open task already has a sprint.' }));
            UI.modal('Add tasks to ' + sp.name, body, { footer: (close) => [h('button', { class: 'btn', onclick: close }, 'Cancel'), h('button', { class: 'btn pri', onclick: () => { l.filter((t) => picked.has(t.r.id)).forEach((t) => FB.updateRow(t.db.id, t.r.id, { Sprint: sp.name }, true)); FB.changed('db-rows'); close(); UI.toast('Added ' + picked.size + ' tasks.'); } }, 'Add')] });
        }
        function finishSprint(sp) {
            const open = CU.sprintTasks(sp.name).filter((t) => !CU.isDone(t.db, t.r)); const sprints = CU.sprints(); const next = sprints[sprints.findIndex((s) => s.id === sp.id) + 1];
            UI.confirm('Finish ' + sp.name + '?', open.length ? open.length + ' unfinished tasks will ' + (next ? 'move to ' + next.name : 'go back to the backlog') + '.' : 'Every task is done. Great sprint!', 'Finish sprint').then((ok) => { if (!ok) return; open.forEach((t) => FB.updateRow(t.db.id, t.r.id, { Sprint: next ? next.name : '' }, true)); FB.changed('db-rows'); UI.toast(sp.name + ' is finished!'); });
        }
        draw(); live(el, ROWK, draw); return el;
    }

    // ---------- Time ----------
    let wkOff = 0;
    const monday = (off) => { const d = new Date(); d.setHours(12, 0, 0, 0); d.setDate(d.getDate() - ((d.getDay() + 6) % 7) + off * 7); return d; };
    function timeView() {
        const el = h('div', { class: 'screen timev' });
        const draw = () => {
            el.textContent = ''; const m = monday(wkOff); const days = Array.from({ length: 7 }, (_, i) => { const d = new Date(m); d.setDate(d.getDate() + i); return FB.iso(d); });
            const log = CU.log().filter((e) => days.includes(FB.iso(new Date(e.start)))); const t = CU.timer();
            el.append(head('Time', 'Track the time you spend on tasks and see it by day.', [t ? h('button', { class: 'btn pri', onclick: () => { CU.stop(); FB.changed('settings'); } }, ico('pause'), 'Stop timer') : h('button', { class: 'btn pri', onclick: () => UI.pickTask('Start the timer on...', (x) => { CU.start(x.db.id, x.r.id); FB.changed('settings'); }) }, ico('play'), 'Start timer'), h('button', { class: 'btn', onclick: () => UI.pickTask('Add time to...', (x) => manual(x)) }, ico('plus'), 'Add time'), h('button', { class: 'btn', onclick: exportCsv }, ico('download'), 'Export CSV')]));
            el.append(h('div', { class: 'row gap wknav' }, h('button', { class: 'btn sm', onclick: () => { wkOff--; draw(); } }, ico('arrow-left')), h('b', { text: new Date(days[0] + 'T12:00:00').toLocaleDateString(undefined, { month: 'short', day: 'numeric' }) + ' to ' + new Date(days[6] + 'T12:00:00').toLocaleDateString(undefined, { month: 'short', day: 'numeric' }) }), h('button', { class: 'btn sm', onclick: () => { wkOff++; draw(); } }, ico('arrow-right')), wkOff ? h('button', { class: 'btn sm', onclick: () => { wkOff = 0; draw(); } }, 'This week') : null));
            const rows = new Map(); log.forEach((e) => { const k = e.db + ':' + e.row; if (!rows.has(k)) rows.set(k, { title: e.title, db: e.db, row: e.row, d: Array(7).fill(0) }); rows.get(k).d[days.indexOf(FB.iso(new Date(e.start)))] += e.ms; });
            if (!rows.size) el.append(bun('No time tracked this week.', 'Press play on any task.')); else {
                const tot = Array(7).fill(0); const trs = [...rows.values()].map((r) => { r.d.forEach((v, i) => { tot[i] += v; }); return h('tr', {}, h('td', { class: 'tt', text: r.title }), r.d.map((v) => h('td', { text: v ? CU.hours(v) + '' : '' })), h('td', { class: 'sum', text: CU.hours(r.d.reduce((a, b) => a + b, 0)) + ' h' })); });
                el.append(h('table', { class: 'ftable timetbl' }, h('thead', {}, h('tr', {}, h('th', { text: 'Task' }), days.map((d) => h('th', { text: new Date(d + 'T12:00:00').toLocaleDateString(undefined, { weekday: 'short', day: 'numeric' }) })), h('th', { text: 'Total' }))), h('tbody', {}, trs), h('tfoot', {}, h('tr', {}, h('td', { text: 'Total' }), tot.map((v) => h('td', { text: v ? CU.hours(v) + '' : '' })), h('td', { class: 'sum', text: CU.hours(tot.reduce((a, b) => a + b, 0)) + ' h' })))));
                el.append(h('section', { class: 'card' }, h('h3', { text: 'Entries' }), log.slice(0, 60).map((e) => h('div', { class: 'cuentry' }, h('b', { text: e.title }), h('span', { class: 'muted sm', text: new Date(e.start).toLocaleString(undefined, { weekday: 'short', hour: '2-digit', minute: '2-digit' }) + (e.note ? ' · ' + e.note : '') }), h('span', { class: 'grow' }), h('span', { text: CU.fmt(e.ms) }), h('button', { class: 'ibtn', 'aria-label': 'Delete entry', onclick: () => CU.deleteEntry(e.id) }, ico('trash'))))));
            }
        };
        const manual = (x) => { const hrs = h('input', { class: 'inp', type: 'number', step: '0.25', min: '0', value: '1', 'aria-label': 'Hours' }), day = h('input', { class: 'inp', type: 'date', value: FB.today(), 'aria-label': 'Day' }), note = h('input', { class: 'inp', placeholder: 'Note (optional)', 'aria-label': 'Note' }); UI.modal('Add time to ' + FB.rowTitle(x.db, x.r), h('div', { class: 'form' }, h('label', { class: 'frow' }, h('span', { text: 'Hours' }), hrs), h('label', { class: 'frow' }, h('span', { text: 'Day' }), day), note), { footer: (close) => [h('button', { class: 'btn', onclick: close }, 'Cancel'), h('button', { class: 'btn pri', onclick: () => { if (CU.addManual(x.db.id, x.r.id, hrs.value, day.value, note.value)) { close(); FB.changed('settings'); } } }, 'Add time')] }); };
        const exportCsv = () => { const q = (s) => '"' + String(s == null ? '' : s).replace(/"/g, '""') + '"'; const lines = ['Task,Start,End,Hours,Person,Note'].concat(CU.log().map((e) => [q(e.title), new Date(e.start).toISOString(), new Date(e.end).toISOString(), CU.hours(e.ms), q(e.by), q(e.note)].join(','))); UI.saveToDisk('time-entries.csv', lines.join('\n'), 'text/csv'); };
        draw(); live(el, ['settings', 'db-rows', 'restore'], draw); return el;
    }

    // ---------- Workload ----------
    let wlOff = 0;
    function workloadView() {
        const el = h('div', { class: 'screen workload' });
        const draw = () => {
            el.textContent = ''; const cap = Number(FB.settings().capacity) || 40; const m = monday(wlOff); const weeks = Array.from({ length: 4 }, (_, i) => { const d = new Date(m); d.setDate(d.getDate() + i * 7); return d; });
            const wkIdx = (iso) => { const t = new Date(iso + 'T12:00:00').getTime(); return weeks.findIndex((w) => t >= w.getTime() - 43200000 && t < w.getTime() + 7 * 86400000 - 43200000); };
            const people = new Map(); const add = (who, wi, hrs, t) => { if (wi < 0) return; if (!people.has(who)) people.set(who, weeks.map(() => ({ h: 0, t: [] }))); const c = people.get(who)[wi]; c.h += hrs; c.t.push(t); };
            CU.allTasks().filter((t) => !CU.isDone(t.db, t.r)).forEach((t) => { const est = Number(CU.cell(t.db, 'Estimate', t.r)) || 0; const due = CU.cell(t.db, 'Due', t.r); if (!est || !due) return; const who = CU.cell(t.db, 'Assignee', t.r) || 'Unassigned'; const st = CU.cell(t.db, 'Start', t.r); if (st && st < due) { const days = []; for (let d = new Date(st + 'T12:00:00'), e = new Date(due + 'T12:00:00'); d <= e && days.length < 90; d.setDate(d.getDate() + 1)) if (d.getDay() % 6) days.push(FB.iso(d)); days.forEach((d) => add(who, wkIdx(d), est / days.length, t)); } else add(who, wkIdx(due), est, t); });
            el.append(head('Workload', 'Estimated hours per person per week. A task counts on its due date, or is spread between its start and due dates.', [h('label', { class: 'row gap muted sm' }, 'Hours per week', h('input', { class: 'inp sm', type: 'number', min: '1', value: String(cap), style: 'width:80px', 'aria-label': 'Hours per week', onchange: (e) => FB.setSetting('capacity', Number(e.target.value) || 40) }))]));
            el.append(h('div', { class: 'row gap wknav' }, h('button', { class: 'btn sm', onclick: () => { wlOff--; draw(); } }, ico('arrow-left')), h('b', { text: weeks[0].toLocaleDateString(undefined, { month: 'short', day: 'numeric' }) + ' to ' + new Date(weeks[3].getTime() + 6 * 86400000).toLocaleDateString(undefined, { month: 'short', day: 'numeric' }) }), h('button', { class: 'btn sm', onclick: () => { wlOff++; draw(); } }, ico('arrow-right')), wlOff ? h('button', { class: 'btn sm', onclick: () => { wlOff = 0; draw(); } }, 'This week') : null));
            if (!people.size) { el.append(bun('Nothing to plan yet.', 'Give open tasks an Assignee, a Due date and an Estimate.')); return; }
            el.append(h('div', { class: 'wlgrid', style: '--cols:' + weeks.length }, h('div', { class: 'wlh' }), weeks.map((w) => h('div', { class: 'wlh', text: w.toLocaleDateString(undefined, { month: 'short', day: 'numeric' }) })), [...people.entries()].map(([who, cells]) => [h('div', { class: 'wlp' }, av(who === 'Unassigned' ? '' : who), who), cells.map((c) => { const pct = Math.min(100, Math.round(c.h / cap * 100)); const over = c.h > cap; return h('button', { class: 'wlc' + (over ? ' over' : ''), title: c.t.length + ' tasks', onclick: (e) => { if (c.t.length) UI.menu(e.currentTarget, c.t.slice(0, 12).map((t) => ({ label: FB.rowTitle(t.db, t.r), icon: 'list-checks', onclick: () => open(t.db, t.r) }))); } }, h('i', { style: 'width:' + pct + '%' }), h('span', { text: c.h ? Math.round(c.h * 10) / 10 + ' h' : '' })); })])));
        };
        draw(); live(el, ROWK, draw); return el;
    }

    // ---------- routes ----------
    UI.extraRoutes = { spaces: spacesView, everything: () => everythingView(false), mywork: () => everythingView(true), dash: dashView, goals: goalsView, sprints: sprintsView, time: timeView, workload: workloadView };
    UI.extraTitles = { spaces: 'Spaces', everything: 'Everything', mywork: 'My work', dash: 'Dashboards', goals: 'Goals', sprints: 'Sprints', time: 'Time', workload: 'Workload' };

    // ---------- the time tracker pill in the sidebar ----------
    let tick = null;
    UI.trackPill = () => {
        const t = CU.timer();
        const b = h('button', { class: 'syncpill trackpill' + (t ? ' on' : ''), title: t ? 'Stop the timer' : 'Time tracker', onclick: (e) => { if (t) { UI.menu(e.currentTarget, [{ label: 'Stop and save', icon: 'pause', onclick: () => { const x = CU.stop(); FB.changed('settings'); if (x) UI.toast('Saved ' + CU.fmt(x.ms) + ' on ' + x.title + '.'); } }, { label: 'Discard', icon: 'trash', danger: true, onclick: () => { CU.setTimer(null); FB.changed('settings'); } }, { label: 'Open the timesheet', icon: 'clock', onclick: () => UI.go('#/time') }]); } else UI.pickTask('Start the timer on...', (x) => { CU.start(x.db.id, x.r.id); FB.changed('settings'); }); } }, ico(t ? 'pause' : 'play'), h('span', { class: 'tt', text: t ? CU.fmt(Date.now() - t.start) + ' ' + CU.titleOf(t.db, t.row) : 'Track time' }));
        clearInterval(tick); if (t) tick = setInterval(() => { const x = document.querySelector('.trackpill .tt'); const c = CU.timer(); if (!x || !c) { clearInterval(tick); return; } x.textContent = CU.fmt(Date.now() - c.start) + ' ' + CU.titleOf(c.db, c.row); }, 1000);
        return b;
    };

    // ---------- extras in the task window: timer, subtasks, dependencies ----------
    UI.peekHide = (db, p) => db.kind === 'tasks' && (p.name === 'Subtasks' || p.name === 'Blocked by');
    UI.peekExtras = (db, row) => {
        if (db.kind !== 'tasks') return null; CU.upgrade(db);
        const box = h('div', { class: 'cupeek' });
        const rel = (name) => FB.propBy(db, name);
        const draw = () => {
            box.textContent = ''; const t = CU.timer(); const run = t && t.row === row.id;
            const est = Number(CU.cell(db, 'Estimate', row)) || 0, trk = Number(CU.cell(db, 'Tracked', row)) || 0;
            box.append(h('div', { class: 'cutime' }, h('button', { class: 'btn sm' + (run ? ' pri' : ''), onclick: () => { if (run) CU.stop(); else CU.start(db.id, row.id); FB.changed('settings'); draw(); } }, ico(run ? 'pause' : 'play'), run ? 'Stop timer' : 'Start timer'), h('span', { class: 'muted sm', text: trk + ' h tracked' + (est ? ' of ' + est + ' h estimated' : '') }), est ? h('div', { class: 'gbar sm' }, h('i', { style: 'width:' + Math.min(100, Math.round(trk / est * 100)) + '%' })) : null));
            const sp = rel('Subtasks'); const subs = ((sp && row.cells[sp.id]) || []).map((id) => db.rows.find((x) => x.id === id)).filter(Boolean);
            const addSub = h('input', { class: 'inp sm', placeholder: 'Add a subtask and press Enter', 'aria-label': 'Add a subtask', onkeydown: (e) => { if (e.key === 'Enter' && e.target.value.trim()) { const n = FB.addRows(db.id, [{ Name: e.target.value.trim(), Assignee: CU.cell(db, 'Assignee', row) || '', Due: CU.cell(db, 'Due', row) || '' }], true)[0]; baseSet(sp, subs.map((x) => x.id).concat(n.id)); FB.changed('db-rows', db.id); draw(); } } });
            box.append(h('div', { class: 'cusec' }, h('h4', {}, 'Subtasks', h('small', { text: ' ' + subs.filter((x) => CU.isDone(db, x)).length + ' / ' + subs.length })), subs.map((x) => h('div', { class: 'cusub' + (CU.isDone(db, x) ? ' done' : '') }, h('button', { class: 'lcheck' + (CU.isDone(db, x) ? ' on' : ''), 'aria-label': 'Done', onclick: () => { toggleDone(db, x); draw(); } }, ico('check')), h('span', { text: FB.rowTitle(db, x) }), h('button', { class: 'ibtn', title: 'Remove from subtasks', 'aria-label': 'Remove subtask', onclick: () => { baseSet(sp, subs.filter((y) => y !== x).map((y) => y.id)); draw(); } }, ico('x')))), addSub));
            const bp = rel('Blocked by'); const bl = ((bp && row.cells[bp.id]) || []).map((id) => db.rows.find((x) => x.id === id)).filter(Boolean);
            const others = db.rows.filter((x) => x.id !== row.id && !bl.includes(x));
            const pick = h('select', { class: 'sel sm', 'aria-label': 'Add a dependency', onchange: (e) => { if (e.target.value) { baseSet(bp, bl.map((x) => x.id).concat(e.target.value)); draw(); } } }, [h('option', { value: '', text: 'Waiting on... (pick a task)' })].concat(others.slice(0, 200).map((x) => h('option', { value: x.id, text: FB.rowTitle(db, x) }))));
            box.append(h('div', { class: 'cusec' }, h('h4', {}, 'Dependencies', bl.some((x) => !CU.isDone(db, x)) ? h('span', { class: 'chip c-red', text: 'Blocked' }) : null), bl.map((x) => h('div', { class: 'cusub' + (CU.isDone(db, x) ? ' done' : '') }, ico(CU.isDone(db, x) ? 'check' : 'lock'), h('span', { text: 'Waiting on ' + FB.rowTitle(db, x) }), h('button', { class: 'ibtn', 'aria-label': 'Remove dependency', onclick: () => { baseSet(bp, bl.filter((y) => y !== x).map((y) => y.id)); draw(); } }, ico('x')))), pick));
        };
        const baseSet = (p, ids) => { if (!p) return; row.cells[p.id] = ids; row.updated = Date.now(); db.updated = Date.now(); FB.changed('db-rows', db.id); };
        draw(); return box;
    };
})(typeof window !== 'undefined' ? window : globalThis);
