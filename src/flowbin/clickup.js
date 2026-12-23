/* Flowbin work management (Unlicense / CC0): the data side of the ClickUp-style features.
   Spaces, folders and lists made of task databases; richer task fields (priority flags, start date, estimate, points, sprint, tags, subtasks,
   dependencies, tracked time, closed date); a time tracker; sprints and goals; dashboards. The screens live in clickup-ui.js. */
(function (root) {
    'use strict';
    const FB = root.Flowbin; const CU = FB.clickup = {};
    const PRI = [['Urgent', 'red'], ['High', 'orange'], ['Normal', 'blue'], ['Low', 'gray']];
    const STATUSES = [['To do', 'gray'], ['In progress', 'blue'], ['Review', 'purple'], ['Done', 'green']];
    CU.PRIORITIES = PRI;
    const FIELDS = [['Start', 'date'], ['Estimate', 'number'], ['Points', 'number'], ['Sprint', 'select'], ['Tags', 'multi'], ['Tracked', 'number'], ['Closed', 'date']];
    const lc = (s) => String(s || '').toLowerCase();

    // ---------- task lists ----------
    CU.lists = () => Object.values(FB.pages()).filter((p) => p.type === 'database' && p.kind === 'tasks' && !p.trashed);
    CU.me = () => { const u = FB.cloud && FB.cloud.user; return u ? (u.display || u.username) : 'You'; };
    CU.statusProp = (db) => FB.propBy(db, 'Status');
    CU.isDone = (db, r) => { const p = CU.statusProp(db); if (!p) return false; const v = r.cells[p.id]; return /^(done|complete|completed|closed)$/i.test(String(v || '')); };
    CU.cell = (db, name, r) => { const p = FB.propBy(db, name); return p ? r.cells[p.id] : undefined; };
    // every task of every list, as { db, r }
    CU.allTasks = () => { const out = []; CU.lists().forEach((db) => db.rows.forEach((r) => out.push({ db, r }))); return out; };

    // gives a task database the ClickUp fields (safe to call again)
    CU.upgrade = (db) => {
        if (!db || db.type !== 'database') return db; let changed = false;
        const add = (o) => { if (!FB.propBy(db, o.name)) { try { FB.addProp(db.id, o); changed = true; } catch (e) { /* exists */ } } };
        const pri = FB.propBy(db, 'Priority');
        if (!pri) add({ name: 'Priority', type: 'select', options: PRI.map(([name, color]) => ({ name, color })) });
        else if (pri.type === 'select') { for (const [name, color] of PRI) if (!pri.options.some((o) => lc(o.name) === lc(name))) { pri.options.push({ name, color }); changed = true; } }
        if (!FB.propBy(db, 'Assignee')) add({ name: 'Assignee', type: 'select', options: [] });
        FIELDS.forEach(([name, type]) => add({ name, type, options: type === 'select' || type === 'multi' ? [] : undefined }));
        add({ name: 'Subtasks', type: 'relation', db: db.id }); add({ name: 'Blocked by', type: 'relation', db: db.id });
        if (changed) FB.changed('db-edit', db.id);
        return db;
    };
    CU.upgradeAll = () => CU.lists().forEach(CU.upgrade);

    // a Closed date is stamped when a task reaches Done and cleared when it is reopened
    const baseUpdate = FB.updateRow; let stamping = false;
    FB.updateRow = function (dbId, rowId, set, quiet) {
        const r = baseUpdate.apply(this, arguments);
        if (!stamping && set && Object.keys(set).some((k) => lc(k) === 'status')) {
            try { const db = FB.get(dbId); const cp = db && db.kind === 'tasks' ? FB.propBy(db, 'Closed') : null; if (cp) { const done = CU.isDone(db, r); const has = !!r.cells[cp.id]; if (done && !has) { stamping = true; baseUpdate(dbId, rowId, { Closed: FB.today() }, true); } else if (!done && has) { stamping = true; baseUpdate(dbId, rowId, { Closed: '' }, true); } } } catch (e) { /* the status change itself already worked */ } finally { stamping = false; }
        }
        return r;
    };

    // ---------- spaces, folders and lists ----------
    const LIST_PROPS = () => [{ name: 'Name', type: 'title' }, { name: 'Status', type: 'status', options: STATUSES.map(([name, color]) => ({ name, color })) }, { name: 'Assignee', type: 'select', options: [] }, { name: 'Priority', type: 'select', options: PRI.map(([name, color]) => ({ name, color })) }, { name: 'Due', type: 'date' }];
    CU.createList = (name, parent, rows) => {
        const db = FB.createDatabase({ title: name, icon: 'list-checks', kind: 'tasks', parent: parent || null, properties: LIST_PROPS() });
        CU.upgrade(db); const st = FB.propBy(db, 'Status'); const bd = db.views.find((v) => v.type === 'board'); if (bd && st) bd.group = st.id;
        if (rows && rows.length) FB.addRows(db.id, rows, true);
        const due = FB.propBy(db, 'Due'); if (due) db.views[0].sorts = [{ prop: 'Due', dir: 'asc' }];
        FB.changed('db-edit', db.id); return db;
    };
    CU.SPACE_COLORS = ['green', 'orange', 'cyan', 'purple', 'pink', 'yellow', 'blue', 'red'];
    CU.SPACE_HEX = { green: '#6fd42f', orange: '#ff8a1f', cyan: '#22d3ee', purple: '#a78bfa', pink: '#f472b6', yellow: '#facc15', blue: '#60a5fa', red: '#f87171' };
    const sample = (names) => names.map((n, i) => ({ Name: n, Status: i === 0 ? 'In progress' : 'To do', Priority: ['High', 'Normal', 'Low'][i % 3], Due: '+' + (i * 2 + 1) + 'd' }));
    CU.SPACE_TEMPLATES = {
        'Software team': { icon: 'rocket', folders: [['Sprints', [['Sprint backlog', ['Plan the first sprint', 'Set up the repository', 'Write the release notes']], ['Current sprint', []]]], ['Product', [['Roadmap', ['Define the next milestone']], ['Bugs', []]]]], lists: [] },
        'Marketing': { icon: 'target', folders: [['Campaigns', [['Campaign tasks', ['Write the launch post', 'Design the banner', 'Schedule the newsletter']], ['Content calendar', []]]]], lists: [['Requests', ['Review the brand kit']]] },
        'Personal': { icon: 'home', folders: [], lists: [['Inbox', ['Plan the week', 'Call the dentist']], ['Today', []], ['Someday', []]] },
        'Blank space': { icon: 'folder', folders: [], lists: [['List', ['My first task']]] }
    };
    CU.createSpace = (name, color, tmpl) => {
        const t = CU.SPACE_TEMPLATES[tmpl] || CU.SPACE_TEMPLATES['Blank space'];
        const sp = FB.createPage({ title: name || 'New space', icon: t.icon, parent: null, body: '' });
        sp.space = { color: color || 'green' }; const made = [];
        const mkList = (title, parent, tasks) => { const db = CU.createList(title, parent, sample(tasks || [])); made.push(db); return db; };
        (t.folders || []).forEach(([fname, lists]) => { const f = FB.createPage({ title: fname, icon: 'folder', parent: sp.id, body: '' }); f.folder = true; lists.forEach(([ln, tasks]) => mkList(ln, f.id, tasks)); });
        (t.lists || []).forEach(([ln, tasks]) => mkList(ln, sp.id, tasks));
        sp.body = '# ' + sp.title + '\n\nThis space holds your folders and lists.\n\n' + made.map((d) => '- [[' + d.title + ']]').join('\n') + '\n';
        FB.changed('page-edit', sp.id); return { space: sp, lists: made };
    };
    CU.spaces = () => Object.values(FB.pages()).filter((p) => p.space && !p.trashed).sort((a, b) => (a.pos || 0) - (b.pos || 0));
    CU.listsIn = (id) => FB.descendants(id).map((x) => FB.get(x)).filter((p) => p && p.type === 'database' && p.kind === 'tasks' && !p.trashed);

    // ---------- time tracking ----------
    const S = () => FB.settings();
    const TK = () => 'flowbin_timer_' + (FB.storageKey ? FB.storageKey() : 'x');
    CU.timer = () => { try { return JSON.parse(localStorage.getItem(TK()) || 'null'); } catch (e) { return null; } };
    CU.setTimer = (t) => { try { if (t) localStorage.setItem(TK(), JSON.stringify(t)); else localStorage.removeItem(TK()); } catch (e) { /* no storage */ } };
    CU.log = () => (S().timeLog || []).slice().sort((a, b) => b.start - a.start);
    const pushLog = (e) => { const l = (S().timeLog || []).slice(); l.push(e); FB.setSetting('timeLog', l.slice(-3000)); };
    const addTracked = (dbId, rowId, ms) => { try { const db = FB.get(dbId); if (!db || !FB.propBy(db, 'Tracked')) return; const r = db.rows.find((x) => x.id === rowId); if (!r) return; const cur = Number(CU.cell(db, 'Tracked', r)) || 0; baseUpdate(dbId, rowId, { Tracked: Math.round((cur + ms / 3600000) * 100) / 100 }, true); } catch (e) { /* the task was deleted */ } };
    CU.titleOf = (dbId, rowId) => { const db = FB.get(dbId); const r = db && db.rows && db.rows.find((x) => x.id === rowId); return r ? FB.rowTitle(db, r) : 'Deleted task'; };
    CU.stop = () => {
        const t = CU.timer(); if (!t) return null; const end = Date.now(); const ms = end - t.start; CU.setTimer(null);
        if (ms < 1000) return null;
        const e = { id: FB.uid('t'), db: t.db, row: t.row, title: CU.titleOf(t.db, t.row), start: t.start, end, ms, by: CU.me() }; pushLog(e); addTracked(t.db, t.row, ms); FB.changed('db-rows', t.db); return e;
    };
    CU.start = (dbId, rowId) => { CU.stop(); const db = FB.get(dbId); if (db) CU.upgrade(db); CU.setTimer({ db: dbId, row: rowId, start: Date.now() }); };
    CU.addManual = (dbId, rowId, hours, dayIso, note) => { const ms = Math.round(Number(hours) * 3600000); if (!ms || ms < 0) return null; const start = new Date((dayIso || FB.today()) + 'T09:00:00').getTime(); const e = { id: FB.uid('t'), db: dbId, row: rowId, title: CU.titleOf(dbId, rowId), start, end: start + ms, ms, by: CU.me(), note: note || '' }; pushLog(e); addTracked(dbId, rowId, ms); FB.changed('db-rows', dbId); return e; };
    CU.deleteEntry = (id) => { const l = (S().timeLog || []).filter((e) => e.id !== id); FB.setSetting('timeLog', l); };
    CU.fmt = (ms) => { const s = Math.floor(ms / 1000); const hh = Math.floor(s / 3600), mm = Math.floor(s % 3600 / 60), ss = s % 60; return (hh ? hh + ':' + String(mm).padStart(2, '0') : mm) + ':' + String(ss).padStart(2, '0'); };
    CU.hours = (ms) => Math.round(ms / 36000) / 100;

    // ---------- sprints ----------
    CU.sprints = () => (S().sprints || []).slice().sort((a, b) => (a.start || '').localeCompare(b.start || ''));
    CU.saveSprints = (l) => FB.setSetting('sprints', l);
    CU.addSprint = (o) => {
        const l = CU.sprints(); const n = l.length + 1; const start = o && o.start || FB.today(); const d = new Date(start + 'T12:00:00'); d.setDate(d.getDate() + 13);
        const sp = { id: FB.uid('sp'), name: (o && o.name) || 'Sprint ' + n, start, end: (o && o.end) || FB.iso(d), goal: (o && o.goal) || '' };
        l.push(sp); CU.saveSprints(l); CU.lists().forEach((db) => { const p = FB.propBy(db, 'Sprint'); if (p && !p.options.some((x) => x.name === sp.name)) p.options.push({ name: sp.name, color: 'blue' }); }); return sp;
    };
    CU.activeSprint = () => { const t = FB.today(); const l = CU.sprints(); return l.find((s) => s.start <= t && t <= s.end) || l[l.length - 1] || null; };
    CU.sprintTasks = (name) => CU.allTasks().filter(({ db, r }) => lc(CU.cell(db, 'Sprint', r)) === lc(name));
    CU.points = ({ db, r }) => Number(CU.cell(db, 'Points', r)) || 0;

    // ---------- goals ----------
    CU.goals = () => S().goals || [];
    CU.saveGoals = (l) => FB.setSetting('goals', l);
    CU.goalProgress = (g) => {
        if (g.kind === 'tasks') { const db = FB.get(g.list); if (!db || !db.rows) return { cur: 0, target: 0, pct: 0 }; const total = db.rows.length; const done = db.rows.filter((r) => CU.isDone(db, r)).length; return { cur: done, target: total, pct: total ? Math.round(done / total * 100) : 0 }; }
        const target = Number(g.target) || 0, cur = Number(g.current) || 0; return { cur, target, pct: target ? Math.max(0, Math.min(100, Math.round(cur / target * 100))) : 0 };
    };

    // ---------- dashboards ----------
    CU.dashboards = () => { const s = S(); if (!s.dash || !s.dash.length) { s.dash = [{ id: FB.uid('d'), name: 'Overview', widgets: [{ id: FB.uid('w'), type: 'count', title: 'Open tasks', filter: 'open' }, { id: FB.uid('w'), type: 'count', title: 'Overdue', filter: 'overdue' }, { id: FB.uid('w'), type: 'count', title: 'Due this week', filter: 'week' }, { id: FB.uid('w'), type: 'count', title: 'Done', filter: 'done' }, { id: FB.uid('w'), type: 'bar', title: 'Tasks by status', by: 'Status', wide: true }, { id: FB.uid('w'), type: 'donut', title: 'By priority', by: 'Priority' }, { id: FB.uid('w'), type: 'list', title: 'Overdue tasks', filter: 'overdue', wide: true }, { id: FB.uid('w'), type: 'bar', title: 'Open tasks per person', by: 'Assignee', filter: 'open' }, { id: FB.uid('w'), type: 'time', title: 'Time tracked this week', wide: true }] }]; } return s.dash; };
    CU.saveDash = (l) => FB.setSetting('dash', l);

    // the first run: bring older task lists up to date
    FB.subscribe((k) => { if (k === 'restore') { try { CU.upgradeAll(); } catch (e) { /* later */ } } });
    setTimeout(() => { try { CU.upgradeAll(); } catch (e) { /* later */ } }, 0);
})(typeof window !== 'undefined' ? window : globalThis);
